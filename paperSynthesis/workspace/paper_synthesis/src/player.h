#ifndef _PLAYER_H_
#define _PLAYER_H_

#include "xil_types.h"

// MIDI file player transport: play/pause state, controlled from the keyboard's transport buttons.
// The playback itself (parsing the song and sending its notes) is not written yet: it should check
// player_is_playing() each tick and only advance through the song while it returns 1.

// Starts or resumes playback from where it was paused.
void player_play(void);

// Pauses playback, keeping the position in the song.
void player_pause(void);

// Plays if paused, pauses if playing.
void player_toggle(void);

// 1 while the song is playing, 0 while paused.
int player_is_playing(void);

// Handles the keyboard's transport buttons. Pass every control change message (the 32-bit USB-MIDI word).
// Returns 1 if the message was a transport button message and has been used up, 0 if it should be
// handled as a normal control change.
int player_handle_transport(u32 midi_data);

#endif // _PLAYER_H_
