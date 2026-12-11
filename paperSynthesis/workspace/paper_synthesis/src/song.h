#ifndef _SONG_H_
#define _SONG_H_

#include "xil_types.h"
#include "xparameters.h"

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

#endif // _SONG_H_
