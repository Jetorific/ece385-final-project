#include "envelope.h"
#include "xil_io.h"
#include "register_defs.h"

const Envelope envelopeBank[NUM_ENVELOPES] = {
		{ .name = "Vibraphone", .attack = 10, 	.decay = 1500, 	.sustain = 0, .release = 1500 	},		// Marimba
		{ .name = "Long attack", .attack = 1000, 	.decay = 1000, 	.sustain = 80, 	.release = 1000 },		// Long attack
		{ .name = "Long decay", .attack = 5, 		.decay = 1200, 	.sustain = 0, 	.release = 1200 },		// Short attack, long decay/release
		{ .name = "Short decay", .attack = 3, 		.decay = 300, 	.sustain = 50, 	.release = 300 	},		// Short attack, short decay/release
		// Piano: hammer strike, then the string rings away over ~7 s while held. Letting go drops the damper.
		{ .name = "Piano", .attack = 2, 		.decay = 7000, 	.sustain = 0, 	.release = 350 	},
		// Organ: pipes speak at full volume as long as the key is down and stop almost at once.
		//   The attack/release are a few ms rather than 0 so the start and end don't click.
		{ .name = "Organ", .attack = 8, 		.decay = 100, 	.sustain = 100, .release = 40 	},
		// Bass: punchy pluck that settles to a solid hold (35% = -9 dB, reached after ~230 ms), muted on release.
		{ .name = "Bass", .attack = 3, 		.decay = 2000, 	.sustain = 0, 	.release = 2000 	},
		// Brass: slower swell into a short accent, easing to 70% (-3 dB after ~80 ms), short tail.
		{ .name = "Brass", .attack = 70, 		.decay = 1500, 	.sustain = 70, 	.release = 180 	}
};

u8 envelopeSelections[8] = {
		0, 1, 2, 3,
		0, 1, 2, 3
};

// ---- Integer envelope math (no floating point, no 64-bit division: both pull in several KB of library code) ----
#define ADSR_TICKS_PER_MS  3125u                 // ADSR update rate: 100 MHz AXI clock / 32 oscillators = 3.125 MHz
#define ADSR_AMP_MAX       (1ULL << 39)          // Q1.39 1.0, matches adsr.sv MAX (envelope amplitude)
#define ADSR_SUSTAIN_MAX   0x80000000ULL         // Q1.31 1.0, sustain register format (hardware shifts it up to Q1.39)
#define ADSR_STEP_INSTANT  0xFFFFFFFFu           // same value as the AXI reset default
#define ADSR_MAX_MS        1000000u              // Keeps time_ms * ADSR_TICKS_PER_MS within 32 bits
#define ADSR_K_Q29         3708572876u           // round(3 * ln(10) * 2^29): c = 1 - e^(-K/n) = 1 - 10^(-3/n)

// 64 / 32-bit unsigned division by shift-and-subtract, in place of the library's __udivdi3
static u64 udiv64_32(u64 num, u32 den) {
	u64 quot = 0, rem = 0;
	for (int i = 63; i >= 0; i--) {
		rem = (rem << 1) | ((num >> i) & 1);
		if (rem >= den) {
			rem -= den;
			quot |= 1ULL << i;
		}
	}
	return quot;
}

// High 32 bits of a 32 x 32-bit product, built from 16-bit pieces so it needs no 64-bit multiply
static u32 mulhi32(u32 a, u32 b) {
	u32 a1 = a >> 16, a0 = a & 0xFFFF, b1 = b >> 16, b0 = b & 0xFFFF;
	u32 lo  = a0 * b0;
	u32 m1  = a1 * b0 + (lo >> 16);              // Can't overflow: at most (2^16-1)^2 + 2^16-1
	u32 m2  = a0 * b1 + (m1 & 0xFFFF);
	return a1 * b1 + (m1 >> 16) + (m2 >> 16);
}

// Decay/release coefficient for a dB-linear (exponential) fall.
// time_ms is the time to fall 60 dB from full scale, NOT the time to reach the sustain level.
// A decay reaches sustain after time_ms * (-sustain_dB / 60), e.g. sustain 10% (-20 dB) is reached at time_ms / 3.
// Each ADSR tick the hardware does amp -= amp * c, with c = m * 2^-s, and c = 1 - 10^(-3/n) for n ticks.
// Register format: [13:8] = s, [7:0] = m (128..255).
static u32 adsr_ms_to_decay_coeff(u32 time_ms) {
	// The hardware drops the low 16 bits of amp before multiplying, so s must be >= 16, and the fastest
	// possible fall is m=128, s=16 (c = 2^-9): ~3.5k ticks = ~1.1 ms to -60 dB. 0 ms comes out as that.
	if (time_ms == 0) return (16u << 8) | 128u;
	if (time_ms > ADSR_MAX_MS) time_ms = ADSR_MAX_MS;
	u32 n = time_ms * ADSR_TICKS_PER_MS;          // Ticks to fall 60 dB, >= 3125

	// x = K / n as q = x * 2^61. n >= 3125 keeps x <= 0.0023, so q < 2^53, and q >= 2^29 for any n
	u64 q = udiv64_32((u64)ADSR_K_Q29 << 32, n);

	// Normalize x = (M / 2^32) * 2^e with M in [2^31, 2^32), like frexp
	int bits = 64;
	while (!(q >> (bits - 1))) bits--;
	u32 M = (bits > 32) ? (u32)(q >> (bits - 32)) : (u32)(q << (32 - bits));
	int e = bits - 61;

	// c = 1 - e^-x = x * (1 - x/2 + x^2/6 - ...). x <= 0.0023, so the dropped terms are below 2^-20 of c
	u32 x_q40 = (u32)(q >> 21);                   // x * 2^40, < 2^32 because x <= 0.0023
	u32 x_q20 = x_q40 >> 20;                      // x * 2^20
	u32 g     = 0x80000000u - (x_q40 >> 10) + ((x_q20 * x_q20) >> 9) / 6;   // 1 - x/2 + x^2/6 in Q1.31

	u32 f = mulhi32(M, g);                        // c's mantissa in Q1.31, in [0.499, 1)
	if (f < 0x40000000u) {                        // Fell just below 0.5: renormalize
		f <<= 1;
		e--;
	}
	u32 m = (f + (1u << 22)) >> 23;               // Round to 8 bits (128..256)
	if (m == 256) {
		m = 128;
		e++;
	}
	int s = 8 - e;
	if (s < 16) s = 16;
	return ((u32)s << 8) | m;
}

// Attack step: amplitude_span / (time_ms in ADSR ticks), rounded; 0 ms -> instant
static u32 adsr_ms_to_step(u64 amplitude_span, u32 time_ms) {
	if (time_ms == 0) return ADSR_STEP_INSTANT;  // 2^39 / 2^32 = 128 ticks = ~41 us for a full swing
	if (time_ms > ADSR_MAX_MS) time_ms = ADSR_MAX_MS;
	u32 cycles = time_ms * ADSR_TICKS_PER_MS;
	u64 step   = udiv64_32(amplitude_span + cycles / 2, cycles); // Round to nearest so the time isn't always short
	if (step == 0 && amplitude_span) step = 1;   // slowest rate the accumulator supports
	if (step > ADSR_STEP_INSTANT) step = ADSR_STEP_INSTANT;
	return (u32)step;
}
// ---- End of integer envelope math ----

// Times in milliseconds, sustain in percent of full amplitude (0-100, linear amplitude).
//   attack_ms:  linear rise from 0 to full scale.
//   decay_ms:   time to fall 60 dB from full scale (dB-linear). It stops early at the sustain level,
//               which it reaches after decay_ms * (-sustain_dB / 60).
//   release_ms: time to fall 60 dB from full scale (dB-linear). The voice is freed at -60 dB, so a
//               release starting from sustain takes release_ms * (60 + sustain_dB) / 60.
void adsr_write(u32 attack_ms, u32 decay_ms, u32 sustain_pct, u32 release_ms, u8 channel) {
	if (sustain_pct > 100) sustain_pct = 100;
	u64 sustain_level = udiv64_32(ADSR_SUSTAIN_MAX * sustain_pct, 100);

	u32 attack_step   = adsr_ms_to_step(ADSR_AMP_MAX, attack_ms);
	u32 decay_coeff   = adsr_ms_to_decay_coeff(decay_ms);
	u32 release_coeff = adsr_ms_to_decay_coeff(release_ms);

	Xil_Out32(OSC_BASE + OSC_ENV_A + 4*channel, attack_step);
	Xil_Out32(OSC_BASE + OSC_ENV_D + 4*channel, decay_coeff);
	Xil_Out32(OSC_BASE + OSC_ENV_S + 4*channel, (u32)sustain_level);
	Xil_Out32(OSC_BASE + OSC_ENV_R + 4*channel, release_coeff);
}

void adsr_write_s(Envelope envelope, u8 channel) {
	adsr_write(envelope.attack, envelope.decay, envelope.sustain, envelope.release, channel);
}

void envelopes_init(void) {
	for (int i = 0; i < 8; i++) {
		adsr_write_s(envelopeBank[envelopeSelections[i]], i);
	}
}
