#include "song.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "debug.h"

// The loader stores the first byte of each pair in bits [7:0] and the second in [15:8], so with
// the MicroBlaze being little-endian, byte n of the file is byte (n & 3) of the 32-bit word n/4.
// Reading whole words avoids relying on narrow (byte) reads through the BRAM controller.
u8 song_byte(u32 offset)
{
	u32 word = Xil_In32(SONG_BASE + (offset & ~3u));
	return (u8)(word >> (8 * (offset & 3u)));
}

static u32 song_be32(u32 offset)
{
	return ((u32)song_byte(offset) << 24) | ((u32)song_byte(offset + 1) << 16) |
	       ((u32)song_byte(offset + 2) << 8) | (u32)song_byte(offset + 3);
}

static u16 song_be16(u32 offset)
{
	return (u16)((song_byte(offset) << 8) | song_byte(offset + 1));
}

static int song_tag(u32 offset, const char *tag)
{
	for (int i = 0; i < 4; i++)
		if (song_byte(offset + i) != (u8)tag[i]) return 0;
	return 1;
}

int song_check(void)
{
	xil_printf("SD song memory at 0x%08x, first 16 bytes:", SONG_BASE);
	for (u32 i = 0; i < 16; i++)
		xil_printf(" %02x", song_byte(i));
	xil_printf("\r\n");

	if (!song_tag(0, "MThd")) {
		debug_messagep("SD: no MThd at start of card. Check the dd write and SDHC setting.\r\n");
		return 0;
	}

	u32 header_len = song_be32(4);
	u16 format     = song_be16(8);
	u16 ntracks    = song_be16(10);
	u16 division   = song_be16(12);
	u32 track_at   = 8 + header_len;
	xil_printf("SD: MThd format %d, %d track(s), division %d%s\r\n", format, ntracks, division,
	           (division & 0x8000) ? " (SMPTE, not supported)" : " ticks/quarter");

	if (format != 0 || ntracks != 1) {
		debug_messagep("SD: not format 0. Convert with scripts/midi_smf1_to_smf0.py.\r\n");
		return 0;
	}
	if (division & 0x8000) {
		debug_messagep("SD: SMPTE time division is not supported.\r\n");
		return 0;
	}
	if (track_at + 8 > SONG_MAX_BYTES || !song_tag(track_at, "MTrk")) {
		debug_messagep("SD: MTrk chunk not found after the header.\r\n");
		return 0;
	}

	u32 track_len  = song_be32(track_at + 4);
	u32 file_bytes = track_at + 8 + track_len;
	xil_printf("SD: MTrk %d bytes, file %d of %d bytes\r\n", track_len, file_bytes, SONG_MAX_BYTES);

	if (file_bytes > SONG_MAX_BYTES) {
		debug_messagepf("SD: song is %d bytes, only %d are loaded.\r\n", file_bytes, SONG_MAX_BYTES);
		return 0;
	}

	debug_messagepf("SD: song OK, %d bytes.\r\n", file_bytes);
	return 1;
}
