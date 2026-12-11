#ifndef _MIDI_CC_H_
#define _MIDI_CC_H_

#define NUM_CONTROLS	34
#define SONG_PLAY_CC_IDX	33

typedef struct {
	const u8 CC;	// Control code
	const u8 chn;	// Channel
	u8 value;		// From 0 to 127
} MIDICC;

MIDICC midiCCBank[NUM_CONTROLS] = {
		// Sliders
		{ .CC = 33, .chn = 0xC, .value = 0 },	// 0
		{ .CC = 34, .chn = 0xC, .value = 0 },	// 1
		{ .CC = 35, .chn = 0xC, .value = 0 },	// 2
		{ .CC = 36, .chn = 0xC, .value = 0 },	// 3
		{ .CC = 37, .chn = 0xC, .value = 0 },	// 4
		{ .CC = 38, .chn = 0xC, .value = 0 },	// 5
		{ .CC = 39, .chn = 0xC, .value = 0 },	// 6
		{ .CC = 40, .chn = 0xC, .value = 0 },	// 7
		{ .CC = 41, .chn = 0xC, .value = 0 },	// 8

		// Knobs
		{ .CC = 44, .chn = 0xC, .value = 0 },	// 9
		{ .CC = 45, .chn = 0xC, .value = 0 },	// 10
		{ .CC = 46, .chn = 0xC, .value = 0 },	// 11
		{ .CC = 47, .chn = 0xC, .value = 0 },	// 12
		{ .CC = 62, .chn = 0xC, .value = 0 },	// 13
		{ .CC = 63, .chn = 0xC, .value = 0 },	// 14
		{ .CC = 75, .chn = 0xC, .value = 0 },	// 15
		{ .CC = 76, .chn = 0xC, .value = 0 },	// 16

		// Pads	(left to right, top to bottom)
		{ .CC = 20, .chn = 0xD, .value = 0 },	// 17	// First row
		{ .CC = 21, .chn = 0xD, .value = 0 },	// 18
		{ .CC = 22, .chn = 0xD, .value = 0 },	// 19
		{ .CC = 23, .chn = 0xD, .value = 0 },	// 20
		{ .CC = 24, .chn = 0xD, .value = 0 },	// 21
		{ .CC = 25, .chn = 0xD, .value = 0 },	// 22
		{ .CC = 26, .chn = 0xD, .value = 0 },	// 23
		{ .CC = 27, .chn = 0xD, .value = 0 },	// 24
		{ .CC = 28, .chn = 0xD, .value = 0 },	// 25	// Second row
		{ .CC = 29, .chn = 0xD, .value = 0 },	// 26
		{ .CC = 30, .chn = 0xD, .value = 0 },	// 27
		{ .CC = 31, .chn = 0xD, .value = 0 },	// 28
		{ .CC = 32, .chn = 0xD, .value = 0 },	// 29
		{ .CC = 33, .chn = 0xD, .value = 0 },	// 30
		{ .CC = 34, .chn = 0xD, .value = 0 },	// 31
		{ .CC = 35, .chn = 0xD, .value = 0 },	// 32

		// Song playback start/stop. TODO: set the button's CC and channel. CC 0xFF never
		// matches (CC numbers are 7-bit), so this does nothing until it is filled in.
		{ .CC = 0xFF, .chn = 0xF, .value = 0 },	// 33 = SONG_PLAY_CC_IDX

		// Buttons
		//  Record button has 2nd digit 5
		//  Left button has 2nd digit 1
		//  Right button has 2nd digit 2
		//  Loop button has 2nd digit 3
//		{ .CC = 0x2F, .chn = 0x0, .value = 0},	// 34	ALL BUTTONS UPDATE THIS
//		{ .CC = 0x76, .chn = 0xF, .value = 0}	// 35	Panic button}
};

int handleCC(u32 message) {
	const u8 chn	= (message >> 8) & 0xF;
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
