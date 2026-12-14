#ifndef _SONG_H_
#define _SONG_H_

#include "xil_types.h"
#include "xparameters.h"
#include "xtmrctr.h"

// Song memory: the SD loader copies the start of the SD card (raw, no filesystem) into the BRAM
// behind axi_bram_ctrl_0 at boot, and the MicroBlaze reads it from there.
#ifdef XPAR_AXI_BRAM_CTRL_0_S_AXI_BASEADDR
#define SONG_BASE		XPAR_AXI_BRAM_CTRL_0_S_AXI_BASEADDR
#else
#define SONG_BASE		0xC0000000	// Platform not yet rebuilt from an XSA with the BRAM controller
#endif

// Bytes the loader copies: 2 * MAX_RAM_ADDRESS in sdcard_init.sv (16-bit words).
// The BRAM and the axi_bram_ctrl_0 address range must be at least this big.
#define SONG_MAX_BYTES	0x4000		// 16 KB, MAX_RAM_ADDRESS = 25'h02000

// Read one byte of the loaded file (file byte order, offset from the start of the card)
u8 song_byte(u32 offset);

// Check the loaded data is a format 0 Standard MIDI File that fits in SONG_MAX_BYTES and print
// its header over the UART. Returns 1 if it is playable, 0 otherwise.
int song_check(void);

// -- Playback --
// Events are timed by counter 1 of the AXI timer (counter 0 is the USB clock) and sent one
// at a time to send(), packed like a USB-MIDI packet: d2 << 24 | d1 << 16 | status << 8 | cin.
// Connect XTmrCtr_InterruptHandler with the same timer to XPAR_INTC_0_TMRCTR_0_VEC_ID.
// The timer must be initialized (MAX3421E_init()) before song_play().

void song_player_init(XTmrCtr *timer, void (*send)(u32 usb_midi_packet));

// Check the song and play it from the start. Returns 0 if the song is not playable.
int  song_play(void);
// Stop playback and note-off every note the song left on. Safe to call when not playing.
void song_stop(void);
// Stop if playing or paused, otherwise play from the start ('m' UART command)
void song_toggle(void);
// Pause, keeping the position. Notes the song is holding are released.
void song_pause(void);
// Continue from where song_pause() stopped
void song_resume(void);
// Pause if playing, resume if paused, play from the start if stopped (the keyboard's pause key)
void song_pause_toggle(void);
int  song_is_playing(void);
int  song_is_paused(void);

typedef enum {STOP, PAUSE, PLAY} song_state;

song_state get_state();


#endif // _SONG_H_
