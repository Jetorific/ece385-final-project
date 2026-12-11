#ifndef _DEBUG_H_
#define _DEBUG_H_H_

#include "xil_types.h"

#define CAM_DEBUG    0x1000
#define DEBUG_COLS   80
#define DEBUG_ROWS   30

// Write a character to the debug console
void debug_putc(u8 row, u8 col, char c, u8 invert);

// Write a string to the debug console from left to right
void debug_puts(u8 row, u8 col, const char * s, u8 invert);

// Clears all characters in a row
void debug_clear_row(u8 row);

// Clears all character registers
void debug_clear();

// Writes a message to the bottom left of the display
void debug_message(const char * s, u8 invert);

#endif // _DEBUG_H_
