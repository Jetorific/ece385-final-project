#include "register_defs.h"
#include "debug.h"
#include "xil_io.h"

static u32 debug_shadow[DEBUG_COLS * DEBUG_ROWS / 4];

void debug_putc(u8 row, u8 col, char c, u8 invert) {
	u32 idx = row * DEBUG_COLS + col;
	u32 w = idx >> 2, sh = (idx & 3) * 8;
	u32 byte = (c & 0x7F) | (invert ? 0x80 : 0);
	debug_shadow[w] = (debug_shadow[w] & ~(0xFFu << sh)) | (byte << sh);
	Xil_Out32(CAM_BASE + CAM_DEBUG + 4 * w, debug_shadow[w]);
}

void debug_puts(u8 row, u8 col, const char * s, u8 invert) {
	while (*s && col < DEBUG_COLS) {
		debug_putc(row, col++, *s++, invert);
	}
}

void debug_clear_row(u8 row) {
	for (u8 col = 0; col < DEBUG_COLS; col++) {
		debug_putc(row, col, 0x00, 0);
	}
}

void debug_clear() {
	for (u8 row = 0; row < DEBUG_ROWS; row++) {
		debug_clear_row(row);
	}
}

void debug_message(const char * s) {
	u8 col = 0;
	while (col < DEBUG_COLS) {
		if (*s && (*s != '\r') && (*s != '\n')) {
			debug_putc(DEBUG_ROWS-1, col++, *s++, 0);
		} else {
			debug_putc(DEBUG_ROWS-1, col++, 0x00, 0);
		}
	}
}

void debug_messagep(const char * s) {
	debug_message(s);
	xil_printf(s);
}
