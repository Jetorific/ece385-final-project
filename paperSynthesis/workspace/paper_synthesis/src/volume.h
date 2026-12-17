#ifndef _VOLUME_H_
#define _VOLUME_H_

#include "xil_types.h"

// Master volume factor for the oscillator bank's OSC_VOLUME register (Q1.15: 0x8000 = 1.0) from a
// MIDI value 0-127, on a dB scale:
//   127 -> 0xFFFF (full, ~2.0)
//   1..126 -> evenly spaced in dB, 60 dB * (127 - value) / 127 below full (1 is ~-59.5 dB)
//   0 -> 0 (off)
// Values above 127 are treated as 127. Fixed-point only.
u16 volume_from_midi(u8 value);

#endif // _VOLUME_H_
