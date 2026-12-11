#ifndef _ENVELOPE_H_
#define _ENVELOPE_H_

#include "xil_types.h"

typedef struct {
	const char * name;	// Shown on screen, keep under 20 characters
	u32 attack;		// Attack in milliseconds
	u32 decay;		// Decay in milliseconds
	u32 sustain;	// Sustain in %
	u32 release;	// Release in milliseconds
} Envelope;

#define NUM_ENVELOPES 	8

#define HRES0			0
#define HRES1			1
#define HRES2			2
#define HRES3			3
#define USER0			4
#define USER1			5
#define USER2			6
#define USER3			7

// Defined in envelope.c. A header only declares them: a definition here would be duplicated in
// every .c file that includes it, and the link fails with "multiple definition".
extern const Envelope envelopeBank[NUM_ENVELOPES];	// Envelope presets
extern u8 envelopeSelections[8];					// Preset index for each of the 8 instruments

// Writes an ADSR envelope to the oscillator bank.
void adsr_write_s(Envelope envelope, u8 channel);

// Writes an ADSR envelope to the oscillator bank.
void adsr_write(u32 attack, u32 decay, u32 sustain, u32 release, u8 channel);

// Initializes envelopes
void envelopes_init(void);

#endif // _ENVELOPE_H_
