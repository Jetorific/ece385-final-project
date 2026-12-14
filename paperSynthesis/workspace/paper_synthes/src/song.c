#include "song.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "debug.h"
#include "xil_exception.h"

// The loader stores the first byte of each pair in bits [7:0] and the second in [15:8], so with
// the MicroBlaze being little-endian, byte n of the file is byte (n & 3) of the 32-bit word n/4.
// Reading whole words avoids relying on narrow (byte) reads through the BRAM controller.
// Where the track's events live, filled in by song_check() when the song is playable
static u32 song_track_start;	// first byte after the MTrk chunk header
static u32 song_track_end;		// one past the last byte of the track
static u16 song_division;		// ticks per quarter note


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
	if (division == 0) {
		debug_messagep("SD: time division is 0.\r\n");	// Would divide by zero in song_set_tempo()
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

	song_track_start = track_at + 8;
	song_track_end   = file_bytes;
	song_division    = division;
	debug_messagepf("SD: song OK, %d bytes.\r\n", file_bytes);
	return 1;
}


// ---------------------------------------------------------------------------------------------
// Playback
//
// Counter 1 of the AXI timer (counter 0 is the USB clock) counts down the wait until the next
// event. Its interrupt plays every event due at that time, then loads the next wait.
// The counter runs in auto-reload mode because XTmrCtr_InterruptHandler() turns a non-reloading
// counter off after the callback returns, which would cancel the wait the callback just started.
// ---------------------------------------------------------------------------------------------

#define SONG_TIMER_NUM		1
#define SONG_CYCLES_PER_US	(XPAR_TMRCTR_0_CLOCK_FREQ_HZ / 1000000u)
#define SONG_MIN_CYCLES		1000u		// 10 us: never let the counter expire before the ISR returns
#define SONG_DEFAULT_TEMPO	500000u		// microseconds per quarter note until a Set Tempo (120 BPM)

static XTmrCtr *song_timer;
static void (*song_send)(u32 usb_midi_packet);
static volatile int song_playing;	// Timer running and events being sent
static volatile int song_paused;	// Stopped partway, song_pos and the wait kept for song_resume()
static u32 song_paused_cycles;		// Rest of the timer's wait when it was paused
static u32 song_pos;				// offset of the next byte to read
static u8  song_running_status;
static u32 song_cycles_per_tick;
static u32 song_pending_ticks;		// wait not yet loaded into the timer (waits over ~42 s)
static u32 song_held[16][4];		// bitmap of notes currently on, per channel

static void song_timer_start(u32 cycles)
{
	if (cycles < SONG_MIN_CYCLES) cycles = SONG_MIN_CYCLES;
	XTmrCtr_Stop(song_timer, SONG_TIMER_NUM);
	XTmrCtr_SetResetValue(song_timer, SONG_TIMER_NUM, cycles - 2);	// down-count period is TLR + 2
	XTmrCtr_Start(song_timer, SONG_TIMER_NUM);						// loads TLR, then enables
}

static void song_set_tempo(u32 us_per_quarter)
{
	song_cycles_per_tick = us_per_quarter * SONG_CYCLES_PER_US / song_division;
	if (song_cycles_per_tick == 0) song_cycles_per_tick = 1;
}

// Load the timer with as much of the pending wait as fits in 32 bits of cycles
static void song_schedule(void)
{
	u32 max_ticks = 0xFFFFFFFFu / song_cycles_per_tick;
	u32 ticks = song_pending_ticks < max_ticks ? song_pending_ticks : max_ticks;
	song_pending_ticks -= ticks;
	song_timer_start(ticks * song_cycles_per_tick);
}

static u32 song_read_vlq(void)
{
	u32 value = 0;
	for (int i = 0; i < 4 && song_pos < song_track_end; i++) {
		u8 b = song_byte(song_pos++);
		value = (value << 7) | (b & 0x7F);
		if (!(b & 0x80)) break;
	}
	return value;
}

// Note-off every note still on, so nothing hangs when playback stops
static void song_release_notes(void)
{
	for (u32 ch = 0; ch < 16; ch++) {
		for (u32 w = 0; w < 4; w++) {
			u32 bits = song_held[ch][w];
			song_held[ch][w] = 0;
			for (u32 b = 0; bits; b++, bits >>= 1) {
				if (bits & 1)
					song_send((((w << 5) | b) << 16) | ((0x80 | ch) << 8) | 0x08);
			}
		}
	}
}

// Stop the timer and silence the song. Call with interrupts off or from the ISR.
static void song_finish(void)
{
	song_playing = 0;
	song_paused  = 0;
	XTmrCtr_Stop(song_timer, SONG_TIMER_NUM);
	song_release_notes();
}

// Play the event at song_pos. Returns 0 at End of Track or on bad data.
static int song_do_event(void)
{
	u8 status = song_byte(song_pos);

	if (status == 0xFF) {						// meta event
		u8 type = song_byte(song_pos + 1);
		song_pos += 2;
		u32 len = song_read_vlq();
		if (type == 0x2F) return 0;				// End of Track
		if (type == 0x51 && len == 3) {			// Set Tempo
			song_set_tempo(((u32)song_byte(song_pos) << 16) |
			               ((u32)song_byte(song_pos + 1) << 8) | song_byte(song_pos + 2));
		}
		song_pos += len;
		return 1;
	}
	if (status == 0xF0 || status == 0xF7) {	// SysEx: skip it
		song_pos++;
		song_pos += song_read_vlq();
		song_running_status = 0;
		return 1;
	}

	if (status & 0x80) {
		song_running_status = status;
		song_pos++;
	} else if (!song_running_status) {
		return 0;								// data byte with no status: not a valid file
	}
	u8 kind = song_running_status & 0xF0;
	u8 ch   = ((song_running_status & 0x0F) + 4) & 0x0F; // Add 4 to make user channels
	u8 d1   = song_byte(song_pos++) & 0x7F;		// Masked: indexes song_held below
	u8 d2   = 0;

	status = kind | ch;


	if (kind != 0xC0 && kind != 0xD0)
		d2 = song_byte(song_pos++) & 0x7F;

	if (kind == 0x90 && d2) {
		song_held[ch][d1 >> 5] |= 1u << (d1 & 31);
	} else if (kind == 0x80 || kind == 0x90) {
		song_held[ch][d1 >> 5] &= ~(1u << (d1 & 31));
	}

	// Same packing as USB-MIDI: velocity, note, status, code index (MS to LS)
	song_send(((u32)d2 << 24) | ((u32)d1 << 16) | ((u32)status << 8) | (kind >> 4));
	return 1;
}

// Play every event due now, then load the timer with the wait until the next one
static void song_advance(void)
{
	while (song_playing) {
		if (song_pos >= song_track_end || !song_do_event() || song_pos >= song_track_end) {
			song_finish();		// end of the song (runs in the ISR, so no printing)
			return;
		}
		u32 delta = song_read_vlq();
		if (delta) {
			song_pending_ticks = delta;
			song_schedule();
			return;
		}
	}
}

// Called by XTmrCtr_InterruptHandler(), which acknowledges the interrupt afterwards
static void song_timer_handler(void *ref, u8 counter)
{
	(void)ref;
	if (counter != SONG_TIMER_NUM) return;
	if (!song_playing) {
		XTmrCtr_Stop(song_timer, SONG_TIMER_NUM);
	} else if (song_pending_ticks) {
		song_schedule();
	} else {
		song_advance();
	}
}

void song_player_init(XTmrCtr *timer, void (*send)(u32 usb_midi_packet))
{
	song_timer = timer;
	song_send = send;
	song_playing = 0;
	song_paused = 0;
}

int song_is_playing(void)
{
	return song_playing;
}

int song_is_paused(void)
{
	return song_paused;
}

int song_play(void)
{
	song_stop();
	if (!song_check()) return 0;	// also finds the track

	// Set here rather than in song_player_init(): MAX3421E_init() re-initializes the timer,
	// which resets the handler.
	XTmrCtr_SetHandler(song_timer, song_timer_handler, NULL);
	XTmrCtr_SetOptions(song_timer, SONG_TIMER_NUM,
	                   XTC_INT_MODE_OPTION | XTC_AUTO_RELOAD_OPTION | XTC_DOWN_COUNT_OPTION);

	Xil_ExceptionDisable();
	for (u32 ch = 0; ch < 16; ch++)
		for (u32 w = 0; w < 4; w++)
			song_held[ch][w] = 0;
	song_pos = song_track_start;
	song_running_status = 0;
	song_pending_ticks = 0;
	song_set_tempo(SONG_DEFAULT_TEMPO);
	song_playing = 1;

	u32 delta = song_read_vlq();
	if (delta) {
		song_pending_ticks = delta;
		song_schedule();
	} else {
		song_advance();
	}
	Xil_ExceptionEnable();
	return 1;
}

void song_stop(void)
{
	Xil_ExceptionDisable();
	if (song_playing || song_paused) song_finish();
	Xil_ExceptionEnable();
}

void song_pause(void)
{
	Xil_ExceptionDisable();
	if (song_playing) {
		XTmrCtr_Stop(song_timer, SONG_TIMER_NUM);
		if (XTmrCtr_IsExpired(song_timer, SONG_TIMER_NUM)) {
			// The wait ran out just now and its interrupt is still pending: the counter has already
			// reloaded, so its value is not what's left. Play the due events right after resuming.
			song_paused_cycles = SONG_MIN_CYCLES;
		} else {
			song_paused_cycles = XTmrCtr_GetValue(song_timer, SONG_TIMER_NUM);	// Down-counting: cycles left
		}
		song_playing = 0;			// The pending interrupt, if any, sees this and does nothing
		song_paused  = 1;
		song_release_notes();		// Held notes would ring through the pause
	}
	Xil_ExceptionEnable();
}

void song_resume(void)
{
	Xil_ExceptionDisable();
	if (song_paused) {
		song_paused  = 0;
		song_playing = 1;
		song_timer_start(song_paused_cycles);	// Finishes the interrupted wait; song_pending_ticks is kept
	}
	Xil_ExceptionEnable();
}

void song_pause_toggle(void)
{
	if (song_is_playing()) {
		song_pause();
		debug_messagep("Song paused.\r\n");
	} else if (song_is_paused()) {
		song_resume();
		debug_messagep("Song resumed.\r\n");
	} else if (song_play()) {
		debug_messagep("Song playing.\r\n");
	}
}

void song_toggle(void)
{
	if (song_is_playing() || song_is_paused()) {
		song_stop();
		debug_messagep("Song stopped.\r\n");
	} else if (song_play()) {
		debug_messagep("Song playing.\r\n");
	}
}

song_state get_state() {
	if (song_playing) {
		return PLAY;
	} else if (song_paused) {
		return PAUSE;
	}
	return STOP;
}
