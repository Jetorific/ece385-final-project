#include "volume.h"

// The gain is 0xFFFF * 2^-e, with e = log2(1000) * (127 - value) / 127: -60 dB is a factor of 1/1000.
// e is split into a whole number of halvings (a shift) and a fraction f, and 2^-f is built bit by
// bit from f: each set bit k of f multiplies by 2^-(2^-k).

#define VOLUME_MIDI_MAX		127
#define LOG2_1000_Q16		653118u			// log2(1000) = 9.96578..., in Q16
#define Q31_ONE				0x80000000u

// 2^-(1/2), 2^-(1/4), ..., 2^-(1/65536) in Q31, for fraction bits 15 down to 0 of a Q16 exponent
static const u32 pow2_neg_frac_q31[16] = {
	0x5A82799A,	// 2^-(1/2)
	0x6BA27E65,	// 2^-(1/4)
	0x75606374,	// 2^-(1/8)
	0x7A92BE8B,	// 2^-(1/16)
	0x7D41D96E,	// 2^-(1/32)
	0x7E9F0606,	// 2^-(1/64)
	0x7F4F08AE,	// 2^-(1/128)
	0x7FA765AD,	// 2^-(1/256)
	0x7FD3AB29,	// 2^-(1/512)
	0x7FE9D3A9,	// 2^-(1/1024)
	0x7FF4E959,	// 2^-(1/2048)
	0x7FFA748E,	// 2^-(1/4096)
	0x7FFD3A3F,	// 2^-(1/8192)
	0x7FFE9D1E,	// 2^-(1/16384)
	0x7FFF4E8E,	// 2^-(1/32768)
	0x7FFFA747,	// 2^-(1/65536)
};

u16 volume_from_midi(u8 value)
{
	if (value == 0)
		return 0;									// Off, not just very quiet
	if (value > VOLUME_MIDI_MAX)
		value = VOLUME_MIDI_MAX;

	// Attenuation in halvings, Q16, rounded. Largest: 126 * 653118 = 82,292,868, fits in 32 bits.
	const u32 steps = VOLUME_MIDI_MAX - value;
	const u32 e_q16 = (steps * LOG2_1000_Q16 + VOLUME_MIDI_MAX / 2) / VOLUME_MIDI_MAX;
	const u32 whole = e_q16 >> 16;					// 0..9
	const u32 frac  = e_q16 & 0xFFFF;

	// 2^-frac in Q31, starting from 1.0
	u32 m = Q31_ONE;
	for (int i = 0; i < 16; i++) {
		if (frac & (0x8000u >> i))
			m = (u32)(((u64)m * pow2_neg_frac_q31[i] + (1u << 30)) >> 31);
	}

	// 0xFFFF * 2^-frac, then the whole halvings, rounded: one shift by 31 + whole (at most 40)
	const u32 shift = 31 + whole;
	return (u16)(((u64)0xFFFF * m + ((u64)1 << (shift - 1))) >> shift);
}
