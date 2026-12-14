#ifndef _DEBUG_H_
#define _DEBUG_H_H_

#include "xil_types.h"
#include "xil_sprintf.h"

#define CAM_DEBUG    0x1000
#define DEBUG_COLS   80
#define DEBUG_ROWS   30

// Formatted messages
#define DEBUG_BUF_SIZE 128
#define debug_messagef(...)                          \
    do {                                             \
        char _dbg_buf[DEBUG_BUF_SIZE];               \
        xil_sprintf(_dbg_buf, __VA_ARGS__);          \
        debug_message(_dbg_buf);                     \
    } while (0)

#define debug_messagepf(...)                         \
    do {                                             \
        char _dbg_buf[DEBUG_BUF_SIZE];               \
        xil_sprintf(_dbg_buf, __VA_ARGS__);          \
        debug_message(_dbg_buf);                     \
        xil_printf("%s", _dbg_buf);                  \
    } while (0)

// Write a character to the debug console
void debug_putc(u8 row, u8 col, char c, u8 invert);

// Write a string to the debug console from left to right
void debug_puts(u8 row, u8 col, const char * s, u8 invert);

// Clears all characters in a row
void debug_clear_row(u8 row);

// Clears all character registers
void debug_clear();

// Writes a message to the bottom left of the display
void debug_message(const char * s);

// Writes a message to the bottom left of the display and prints to console.
void debug_messagep(const char * s);

#endif // _DEBUG_H_
