#include "player.h"
#include "debug.h"
#include "song.h"

// ---- Transport buttons ----
// The keyboard sends its transport buttons in the Mackie HUI format, as two control changes on channel 1:
//   CC 0x0F (15), value = zone:                   which group of buttons
//   CC 0x2F (47), value = 0x40 | port (pressed)   which button in that group
//                         0x00 | port (released)
// The keyboard tracks play/pause itself and sends a different button each press, alternating between
// these two, so both are taken as "toggle". That way the two can't get out of step: if the song ends
// while the keyboard still shows "playing", the next press just plays it again. Pressing it 4 times gave:
//   zone 0x0F port 0 pressed, released;  zone 0x0E port 3 pressed, released;  (repeat)
#define HUI_STATUS			0xB0	// Control change on channel 1
#define HUI_CC_ZONE			0x0F
#define HUI_CC_PORT			0x2F
#define HUI_PORT_PRESSED	0x40
#define HUI_PORT_MASK		0x0F

typedef struct {
	u8 zone;
	u8 port;
} HuiButton;

static const HuiButton play_pause_buttons[] = {
	{ .zone = 0x0F, .port = 0 },
	{ .zone = 0x0E, .port = 3 },
};
#define NUM_PLAY_PAUSE_BUTTONS (sizeof(play_pause_buttons) / sizeof(play_pause_buttons[0]))

static u8 hui_zone = 0xFF;			// Zone from the last CC 0x0F, 0xFF = none yet

int player_handle_transport(u32 midi_data) {
	// USB-MIDI word: (value << 24) | (CC << 16) | (status << 8) | cable/code index
	const u8 status	= (midi_data >> 8) & 0xFF;
	const u8 cc		= (midi_data >> 16) & 0xFF;
	const u8 value	= (midi_data >> 24) & 0xFF;

	if (status != HUI_STATUS) return 0;


	if (cc == HUI_CC_ZONE) {
		hui_zone = value;
		return 1;
	}
	if (cc != HUI_CC_PORT) return 0;

	const u8 port = value & HUI_PORT_MASK;
	if (!(value & HUI_PORT_PRESSED)) return 1;		// Ignore releases



	for (u32 i = 0; i < NUM_PLAY_PAUSE_BUTTONS; i++) {
		if (hui_zone == play_pause_buttons[i].zone && port == play_pause_buttons[i].port) {
			song_stop(); // Left button is actually stop
			return 1;
		}
	}
	if (hui_zone == 0x0E && port == 4) { // Stop playback or reset if paused
		song_pause_toggle(); // Middle button is play/pause
		return 1;
	}

	debug_messagepf("Transport button: zone %x port %x\r\n", hui_zone, port);	// Not assigned yet

	return 1;
}
