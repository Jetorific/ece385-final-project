#ifndef _MIDI_CC_H_
#define _MIDI_CC_H_

#define NUM_CONTROLS	17

typedef struct {
	const u8 CC;	// Control code
	const u8 chn;	// Channel
	u8 value;		// From 0 to 127
} MIDICC;

MIDICC midiCCBank[NUM_CONTROLS] = {
		// Sliders
		{ .CC = 33, .chn = 0xB, .value = 0 },	// 0
		{ .CC = 34, .chn = 0xB, .value = 0 },	// 1
		{ .CC = 35, .chn = 0xB, .value = 0 },	// 2
		{ .CC = 36, .chn = 0xB, .value = 0 },	// 3
		{ .CC = 37, .chn = 0xB, .value = 0 },	// 4
		{ .CC = 38, .chn = 0xB, .value = 0 },	// 5
		{ .CC = 39, .chn = 0xB, .value = 0 },	// 6
		{ .CC = 40, .chn = 0xB, .value = 0 },	// 7
		{ .CC = 41, .chn = 0xB, .value = 0 },	// 8

		// Knobs
		{ .CC = 44, .chn = 0xB, .value = 0 },	// 9
		{ .CC = 45, .chn = 0xB, .value = 0 },	// 10
		{ .CC = 46, .chn = 0xB, .value = 0 },	// 11
		{ .CC = 47, .chn = 0xB, .value = 0 },	// 12
		{ .CC = 62, .chn = 0xB, .value = 0 },	// 13
		{ .CC = 63, .chn = 0xB, .value = 0 },	// 14
		{ .CC = 75, .chn = 0xB, .value = 0 },	// 15
		{ .CC = 76, .chn = 0xB, .value = 0 }	// 16
};

int handleCC(u32 message) {
	const u8 chn	= (message >> 12) & 0xF;
	const u8 CC 	= (message >> 16) & 0xFF;
	const u8 value 	= (message >> 24) & 0xFF;

	int i;
	for (i = 0; i < NUM_CONTROLS; i++) {
		if (CC == midiCCBank[i].CC && chn == midiCCBank[i].chn) {
			midiCCBank[i].value = value;
			return i;
		}
	}
	return -1;
}

#endif // _MIDI_CC_H_
