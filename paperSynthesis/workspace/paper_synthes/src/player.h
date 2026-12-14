#ifndef _PLAYER_H_
#define _PLAYER_H_

#include "xil_types.h"

// The keyboard's transport buttons. The pause key plays, pauses and resumes the song from the SD card.

// Handles the keyboard's transport buttons. Pass every control change message (the 32-bit USB-MIDI word).
// Returns 1 if the message was a transport button message and has been used up, 0 if it should be
// handled as a normal control change.
int player_handle_transport(u32 midi_data);

#endif // _PLAYER_H_
