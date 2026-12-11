#include "register_defs.h"
#include "OV7670.h"
#include "xiic_l.h"
#include "xil_printf.h"
#include "sleep.h"
#include "xil_io.h"
#include "debug.h"
#include <math.h>   // expm1, frexp, lround: link the "m" library (Vitis: C/C++ Build Settings > Linker > Libraries)

//#define COLOR_BAR_TEST

static inline int16_t clamp16(int64_t x) {
    if (x >  32767) return  32767;
    if (x < -32768) return -32768;
    return (int16_t)x;
}

#define ADSR_TICK_HZ       (100000000ULL / 32)   // ADSR update rate: AXI clock / NUM_OSCILLATORS (one voice updated per clock)
#define ADSR_AMP_MAX       (1ULL << 39)          // Q1.39 1.0, matches adsr.sv MAX (envelope amplitude)
#define ADSR_SUSTAIN_MAX   0x80000000ULL         // Q1.31 1.0, sustain register format (hardware shifts it up to Q1.39)
#define ADSR_STEP_INSTANT  0xFFFFFFFFu           // same value as the AXI reset default

#ifndef M_LN10
#define M_LN10 2.30258509299404568402            // Not defined by math.h under strict ANSI builds
#endif

// Decay/release coefficient for a dB-linear (exponential) fall.
// time_ms is the time to fall 60 dB from full scale, NOT the time to reach the sustain level.
// A decay reaches sustain after time_ms * (-sustain_dB / 60), e.g. sustain 10% (-20 dB) is reached at time_ms / 3.
// Each ADSR tick the hardware does amp -= amp * c, with c = m * 2^-s.
// Register format: [13:8] = s, [7:0] = m (128..255).
static u32 adsr_ms_to_decay_coeff(u32 time_ms) {
    double n = time_ms * 1e-3 * ADSR_TICK_HZ;    // ticks to fall 60 dB
    if (n < 1.0) n = 1.0;
    double c = -expm1(-3.0 * M_LN10 / n);       // c = 1 - 10^(-3/n), so (1-c)^n = 10^-3 (-60 dB)
    int e;
    double f = frexp(c, &e);                     // c = f * 2^e, f in [0.5, 1)
    u32 m = (u32)lround(f * 256.0);
    int s = 8 - e;
    if (m == 256) {
        m = 128;
        s--;
    }
    // The hardware drops the low 16 bits of amp before multiplying, so s must be >= 16.
    // Clamping s without adjusting m makes c smaller, so the fastest possible fall is
    // m=128, s=16 (c = 2^-9): ~3.5k ticks = ~1.1 ms to -60 dB. Anything shorter than
    // ~1.1 ms (including 0 ms) comes out at ~1.1 ms.
    if (s < 16) s = 16;
    return ((u32)s << 8) | m;
}


// Attack step: amplitude_span / (time_ms in ADSR ticks), rounded; 0 ms -> instant
static u32 adsr_ms_to_step(u64 amplitude_span, u32 time_ms) {
	if (time_ms == 0) return ADSR_STEP_INSTANT;  // 2^39 / 2^32 = 128 ticks = ~41 us for a full swing
	u64 cycles = (u64)time_ms * (ADSR_TICK_HZ / 1000);
	u64 step   = (amplitude_span + cycles / 2) / cycles; // Round to nearest to get closest time, amplitude_span / cycles would be floor(amplitude_span / cycles) and would always underestimate
	if (step == 0 && amplitude_span) step = 1;   // slowest rate the accumulator supports
	if (step > ADSR_STEP_INSTANT) step = ADSR_STEP_INSTANT;
	return (u32)step;
}

// Times in milliseconds, sustain in percent of full amplitude (0-100, linear amplitude).
//   attack_ms:  linear rise from 0 to full scale.
//   decay_ms:   time to fall 60 dB from full scale (dB-linear). It stops early at the sustain level,
//               which it reaches after decay_ms * (-sustain_dB / 60).
//   release_ms: time to fall 60 dB from full scale (dB-linear). The voice is freed at -60 dB, so a
//               release starting from sustain takes release_ms * (60 + sustain_dB) / 60.
void adsr_write(u32 attack_ms, u32 decay_ms, u32 sustain_pct, u32 release_ms, u8 channel) {
	if (sustain_pct > 100) sustain_pct = 100;
	u64 sustain_level = ADSR_SUSTAIN_MAX * sustain_pct / 100;

	u32 attack_step   = adsr_ms_to_step(ADSR_AMP_MAX, attack_ms);
	u32 decay_coeff   = adsr_ms_to_decay_coeff(decay_ms);
	u32 release_coeff = adsr_ms_to_decay_coeff(release_ms);

	Xil_Out32(OSC_BASE + OSC_ENV_A + 4*channel, attack_step);
	Xil_Out32(OSC_BASE + OSC_ENV_D + 4*channel, decay_coeff);
	Xil_Out32(OSC_BASE + OSC_ENV_S + 4*channel, (u32)sustain_level);
	Xil_Out32(OSC_BASE + OSC_ENV_R + 4*channel, release_coeff);
}

int16_t hermite_interp(int16_t val0, int16_t val1, int16_t val2, int16_t val3, u16 sample_offset) {
	// Algorithm adapted from Matt Tytel's talk at ADC21: https://youtu.be/qlinVx60778?t=1665
    const int64_t t = sample_offset;

    int32_t slope0 = ((int32_t)val2 - val0) >> 1;
    int32_t slope1 = ((int32_t)val3 - val1) >> 1;
    int32_t v      = (int32_t)val1 - val2;
    int32_t w      = slope0 + v;
    int32_t a      = w + v + slope1;
    int32_t b_neg  = w + a;

    int64_t stage1 = (((int64_t)a * t) >> 16) - b_neg;
    int64_t stage2 = ((stage1 * t) >> 16) + slope0;
    int64_t result = ((stage2 * t) >> 16) + val1;

    return clamp16(result);
}

// Memory map
// 0x000					midi_data
// 0x800	0x2000-0x3FFF	wavetables

int waveform_write(const Waveform * waveform, u8 channel) {
	if (waveform->wave_end - waveform->wave_start + 1 != 1024) {
		debug_messagep("Waveforms must be 1024 samples to be written to the oscillator bank.\r\n");
		return 0;
	}
	set_channel(channel);
	const int16_t * src_arr	= waveform->samples + waveform->wave_start;
	for (int i = 0; i < 512; i++) {
		int16_t sample0 = src_arr[i*2];
		int16_t sample1 = src_arr[i*2 + 1];
		u32 data		= ((u32)(u16)sample1 << 16) | (u16)sample0;

		Xil_Out32(OSC_BASE + OSC_WAVETABLE + OSC_WAVE_SIZE*channel + i*4, data);
	}
	debug_messagepf("Written waveform to channel %d.\r\n", channel);
	return 1;
}

void waveform_normalize(Waveform * const waveform) {
    const u16 nsamples = waveform->wave_end - waveform->wave_start + 1;
    int16_t * const src_arr = waveform->samples + waveform->wave_start;

    int64_t sum = 0;
    int16_t min = INT16_MAX;
    int16_t max = INT16_MIN;

    for (int i = 0; i < nsamples; i++) {
        const int16_t val = src_arr[i];
        sum += val;
        if (val < min) min = val;
        if (val > max) max = val;
    }

    const int32_t avg = (int32_t)(sum / nsamples);
    const int32_t pos_peak = (int32_t)max - avg;
    const int32_t neg_peak = avg - (int32_t)min;
    const int32_t peak = pos_peak > neg_peak ? pos_peak : neg_peak;

    for (uint32_t i = 0; i < nsamples; ++i) {
        const int32_t centered = (int32_t)src_arr[i] - avg;
        src_arr[i] = (peak == 0) ? 0 : (int16_t)((centered * (int32_t)INT16_MAX) / peak);
    }
}

void waveform_resample(const Waveform * src, Waveform * const dst) {
	const u16 src_nsamples 	= src->wave_end - src->wave_start + 1;
	const u16 dst_nsamples 	= dst->length;
	const int16_t * src_arr	= src->samples + src->wave_start;
	dst->wave_start 	= 0;
	dst->wave_end 		= dst_nsamples-1;


	for (int i = 0; i < dst_nsamples; i++) {
		// Calculate idx for src, and frac as the sample offset for interpolation
		u64 pos 		= ((u64)i * src_nsamples << 16) / dst_nsamples;
		u16 idx 		= pos >> 16;
		u16 frac 		= pos & 0xFFFF;

		// Indices for src (based from idx)
		u16 i0 			= (idx + src_nsamples - 1) % src_nsamples;
		u16 i1 			= idx;
		u16 i2 			= (idx + 1) % src_nsamples;
		u16 i3 			= (idx + 2) % src_nsamples;

		// Calculate new sample
		int16_t sample 	= hermite_interp(src_arr[i0], src_arr[i1], src_arr[i2], src_arr[i3], frac);
		dst->samples[i] = sample;
	}
}

void waveform_print(const Waveform * waveform) {
	int16_t avg_pos;
	int prev_zero = 0;
	debug_messagep("idx \tavg_pos\r\n");
	for (int i = waveform->wave_start; i < waveform->wave_end; i++) {
		avg_pos = waveform->samples[i];
		if (avg_pos) {
			prev_zero = 0;
			debug_messagepf("%03d \t%6d\r\n", i, avg_pos);
		} else {
			if (i == waveform->length-1) {
				debug_messagepf("%03d \t%6d\r\n", i, avg_pos);
			} else if (!prev_zero) {
				debug_messagepf("%03d \t%6d\r\n\t\t\t...\r\n", i, avg_pos);
			}
			prev_zero = 1;
		}
	}
	debug_messagepf("Start: %d \t\tEnd: %d\r\n", waveform->wave_start, waveform->wave_end);
}

static int num_repetitions = 0;

// Needs waveform->samples to have NUM_COLS elements
int waveform_snapshot(Waveform * const waveform, u8 channel) {
    u32 val, num_pixels, pos_sum;
    int16_t avg_pos;

    u16 wave_start = 15;
	u16 wave_end = NUM_COLS-1;

    // Wait for vsync to go high
    int vs = 0;
    int cycles = 0;
    do {
    	vs = Xil_In32(CAM_BASE + CAM_SYNC) & 0x1;
    	if (cycles++ % 1000000 == 0) {
    		xil_printf("Waiting for VS...\r\n");
    	}
    } while (vs != 1);
    debug_messagepf("VS: %d\t\tCycles: %d\r\nCapturing waveform.\r\n", vs, cycles);
    Xil_Out32(CAM_BASE + CAM_CAPTURE, 0x1);

    set_channel(channel);

    const u32 MAGIC_SCALING_FACTOR 	= 65536/NUM_ROWS;	// Scaling 	[0, NUM_ROWS-1] to 	[0, 65535]
    const u32 MAGIC_SHIFT			= 32768;			// Shifting [0, 65535] 		to 	[-32768, 32767]

//    int frame_count, previous_frame_count;
//    previous_frame_count = Xil_In32(CAM_BASE + CAM_FRAME_C);
    int previous_zero = 1;
    for (int i = 0; i < NUM_COLS; i++) {
    	if (i < wave_start) {waveform->samples[i] = 0; Xil_Out32(CAM_BASE + CAM_BRAM + 4*i, NUM_ROWS/2); continue;}
//    	frame_count = Xil_In32(CAM_BASE + CAM_FRAME_C);
//    	if (frame_count != previous_frame_count && i != 0) {
//    		xil_printf("Frame advanced during reading at column %d.\r\n", i);
//    		return 0;
//    	}
        val = Xil_In32(CAM_BASE + CAM_BRAM + (i * 4));
        num_pixels = (val >> 17) & 0x000001FF;	// 9 bits
        pos_sum = val & 0x0001FFFF;				// 17 bits
        if (i > wave_end) {
        	avg_pos = 0;
        	Xil_Out32(CAM_BASE + CAM_BRAM + 4*i, NUM_ROWS/2);
        } else if (num_pixels) {
        	if (previous_zero && wave_start == 15) {
        		wave_start = i;
        	}
        	// Need to rescale without losing information.
        	Xil_Out32(CAM_BASE + CAM_BRAM + 4*i, pos_sum / num_pixels);
            avg_pos = (int32_t)(MAGIC_SHIFT - pos_sum * MAGIC_SCALING_FACTOR / num_pixels);
            previous_zero = 0;
        } else {
        	Xil_Out32(CAM_BASE + CAM_BRAM + 4*i, NUM_ROWS/2);
        	avg_pos = 0;
        	if (!previous_zero) {
				if (wave_end == NUM_COLS-1) {
					wave_end = i;
				}
        	}
            previous_zero = 1;
        }
        waveform->samples[i] = avg_pos;

//        previous_frame_count = frame_count;
    }

    u16 nsamples = wave_end - wave_start + 1;
    debug_messagepf("Waveform captured with %d samples. \r\n", nsamples);
    Xil_Out32(CAM_BASE + CAM_CAPTURE, 0x0);
    if (nsamples < 100) {
    	debug_messagep("Not enough samples. Retrying in 100ms.");
    	num_repetitions++;
    	usleep(100000);
    	if (num_repetitions > 10) {
    		num_repetitions = 0;
    		return 0;
    	}
    	return waveform_snapshot(waveform, channel);
    }
    num_repetitions = 0;

    waveform->wave_start 	= wave_start;
    waveform->wave_end 		= wave_end;
    return 1;
}

int OV7670_init(void) {
    int st = XIic_DynInit(IIC_BASE);
    debug_messagepf("IIC init: %d (0 = success)\r\n", st);

    // NOTE: cam_status is not a direct mapping of the camera controller status register. 
    set_threshold(0x20);
    set_overlay(1);
    set_level_guide(1);

    cfg("COM7: soft reset, restores all registers to defaults", REG_COM7, COM7_RESET, 0x00);
    usleep(100000);

    u8 pid = 0, ver = 0;
    ov_read_to(REG_PID, &pid);
    ov_read_to(REG_VER, &ver);
    debug_messagepf("Product ID: %02x %02x (expect 76 73)\r\n", pid, ver);
    if (pid != 0x76 || ver != 0x73) return 0;

#ifdef COLOR_BAR_TEST
    cfg("COM7: RGB + color bar", REG_COM7, COM7_RGB | COM7_CBAR, 0x00);	// Skip readback (not settled immediately)
    usleep(20000);														// Wait 20ms
    u8 rb; ov_read_to(REG_COM7, &rb);									// Verify result
    xil_printf("COM7 readback: 0x%02x\r\n", rb);						//  ...
    cfg("COM15: RGB565, full range", REG_COM15, COM15_RGB565 | COM15_R00FF, 0xFF);
    cfg("CLKRC", REG_CLKRC, 0x01, 0xFF);
    static const u8 cm_rgb[6] = {0xB3, 0xB3, 0x00, 0x3D, 0xA7, 0xE4};
    for (int i = 0; i < 6; i++) {
    	cfg("CMATRIX", REG_CMATRIX_BASE + i, cm_rgb[i], 0x00);
    	usleep(20000);
    	ov_read_to(REG_CMATRIX_BASE + i, &rb);
    	xil_printf("...readback: 0x%02x\r\n", rb);
    }
    cfg("CMATRIX sign", REG_CMATRIX_SIGN, 0x9E, 0xFF);

    cfg("RGB444: off", REG_RGB444, 0x00, 0xFF);
    cfg("COM17: DSP color bar", REG_COM17, COM17_CBAR, 0xFF);
    cfg("COM8: disable AGC, AEC, and AWB", REG_COM8, COM8_FASTAEC | COM8_AECSTEP | COM8_BFILT, 0xFF);
//    cfg("BLUE: somethin", REG_BLUE, 0x40, 0xFF); sleep(3);
//    cfg("RED: somethin", REG_RED, 0x40, 0xFF); sleep(3);
    xil_printf("Color bars on, normal config skipped\r\n");
    probe_pixels(300, 4);
    return 1;
#endif

    ov_write(REG_COM7, COM7_FMT_VGA | COM7_YUV);   usleep(20000);   // absolute write, then settle
    ov_write(REG_CLKRC, 0x07);
    ov_write(REG_DBLV, DBLV_X4);

    ov_write(REG_COM10, 0x00);
	ov_write(REG_RGB444, 0x00);
	ov_write(REG_COM1, 0x00);

	ov_write(REG_COM15, COM15_R00FF);
	ov_write(REG_TSLB, 0x04);


	ov_write(0x4F, 0x80); ov_write(0x50, 0x80); ov_write(0x51, 0x00);
	ov_write(0x52, 0x22); ov_write(0x53, 0x5E); ov_write(0x54, 0x80);
	ov_write(0x58, 0x9E);

    ov_write(0xB0, 0x84);   // "magic" - one report says colors are wrong without it [121]
    ov_write(0x43, 0x0A); ov_write(0x44, 0xF0); ov_write(0x45, 0x34);
    ov_write(0x46, 0x58); ov_write(0x47, 0x28); ov_write(0x48, 0x3A);
    ov_write(0x59, 0x88); ov_write(0x5A, 0x88); ov_write(0x5B, 0x44);
    ov_write(0x5C, 0x67); ov_write(0x5D, 0x49); ov_write(0x5E, 0x0E);

    ov_write(REG_GFIX, 0x00); ov_write(0x6A, 0x40);	// Gain stuff
    ov_write(REG_COM13, COM13_GAMMA | COM13_UVSAT);

    debug_messagep("OV7670 configured.\r\n");
    return 1;
}


// Transmit n bytes to the camera, polled, with timeout. Returns 1 on success.
int sccb_tx(const u8 *d, int n) {
    // wait for bus idle
    int t = 0;
    while ((Xil_In32(IIC_BASE + IIC_SR) & SR_BB) && t++ < 5000) usleep(10);
    if (t >= 5000) { XIic_DynInit(IIC_BASE); return 0; }

    Xil_Out32(IIC_BASE + IIC_IISR, Xil_In32(IIC_BASE + IIC_IISR)); // clear flags
    Xil_Out32(IIC_BASE + IIC_TXFIFO, 0x100 | (OV_ADDR << 1));      // start + addr + W
    for (int i = 0; i < n; i++)
        Xil_Out32(IIC_BASE + IIC_TXFIFO, d[i] | (i == n - 1 ? 0x200 : 0));

    for (t = 0; t < 5000; t++) {
        u32 sr  = Xil_In32(IIC_BASE + IIC_SR);
        u32 isr = Xil_In32(IIC_BASE + IIC_IISR);
        if (isr & ISR_TXERR) { XIic_DynInit(IIC_BASE); return 0; }   // NACK
        if ((sr & SR_TXEMPTY) && !(sr & SR_BB)) return 1;            // done
        usleep(10);
    }
    XIic_DynInit(IIC_BASE);   // timeout: reset the core
    return 0;
}


// Flush receiving FIFO
void rx_flush(void) {
    while (!(Xil_In32(IIC_BASE + IIC_SR) & SR_RXEMPTY))
        (void)Xil_In32(IIC_BASE + IIC_RXFIFO);
}


// Single-byte SCCB read with timeout. Returns 1 on success.
int ov_read_to(u8 reg, u8 *out) {
	rx_flush(); // Empty the receiving FIFO
	Xil_Out32(IIC_BASE + IIC_IISR, Xil_In32(IIC_BASE + IIC_IISR));	// clear interrupt flags
    if (!sccb_tx(&reg, 1)) return 0;
    usleep(100);
    Xil_Out32(IIC_BASE + IIC_TXFIFO, 0x100 | (OV_ADDR << 1) | 1); 	// start + addr + R
    Xil_Out32(IIC_BASE + IIC_TXFIFO, 0x200 | 1);                  	// stop after 1 byte

    for (int i = 0; i < 5000; i++) {
    	// Wait for up to 50ms for a byte on the bus
        if (!(Xil_In32(IIC_BASE + IIC_SR) & SR_RXEMPTY)) {
            *out = (u8)Xil_In32(IIC_BASE + IIC_RXFIFO);

            // Wait up to 50ms for bus to go idle
            for (int j = 0; j < 5000; j++) {
            	if (!(Xil_In32(IIC_BASE + IIC_SR) & SR_BB)) {return 1;} // Success
            	usleep(10);
            }
            XIic_DynInit(IIC_BASE);	// Bus is stuck busy, so give up
            return 0;
        }
        usleep(10);
    }
    XIic_DynInit(IIC_BASE);
    return 0;
}


// Single-byte SCCB write with retries. Returns 1 on success.
int ov_write(u8 reg, u8 val) {
    u8 buf[2] = {reg, val};
    for (int attempt = 0; attempt < 5; attempt++) {
        int ok = sccb_tx(buf, 2);
        usleep(1000);
        if (ok) return 1;
        debug_messagepf("  retry %d: reg 0x%02x\r\n", attempt + 1, reg);
    }
    return 0;
}


// Write a register, then read it back and compare under a mask.
// mask = 0x00 skips the readback.
int cfg(const char *msg, u8 reg, u8 val, u8 mask) {
	debug_messagepf("%s [0x%02x <- 0x%02x]... ", msg, reg, val);
    if (!ov_write(reg, val)) { xil_printf("WRITE FAILED\r\n"); return 0; }
    if (mask) {
        u8 rb = 0;
        usleep(20000);
        if (!ov_read_to(reg, &rb))        { debug_messagep("READBACK FAILED\r\n"); return 0; }
        if ((rb & mask) != (val & mask))  { debug_messagepf("MISMATCH (read 0x%02x)\r\n", rb); return 0; }
    }
    debug_messagep("ok\r\n");
    return 1;
}


// Sets the threshold register in the camera controller IP.
void set_threshold(u8 threshold) {
    Xil_Out32(CAM_BASE + CAM_THRESHOLD, threshold);
}

// Sets the overlay register in the camera controller IP.
void set_overlay(u8 overlay) {
    Xil_Out32(CAM_BASE + CAM_OVERLAY, overlay);
}

// Sets the level guide register in the camera controller IP.
void set_level_guide(u8 level_guide) {
    Xil_Out32(CAM_BASE + CAM_LVL_GUIDE, level_guide);
}

// Sets the channel register in the camera controller IP.
void set_channel(u8 channel) {
	Xil_Out32(CAM_BASE + CAM_CHANNEL, channel);
}
