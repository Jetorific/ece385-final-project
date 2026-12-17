#include <stdio.h>
#include "platform.h"
#include "lw_usb/GenericMacros.h"
#include "lw_usb/GenericTypeDefs.h"
#include "lw_usb/MAX3421E.h"
#include "lw_usb/USB.h"
#include "lw_usb/usb_ch9.h"
#include "lw_usb/transfer.h"
#include "lw_usb/HID.h"
#include "lw_usb/MIDI.h"
#include "register_defs.h"
#include "OV7670.h"
#include "debug.h"
#include "xparameters.h"
#include <xgpio.h>
#include <xuartlite.h>
#include "xintc.h"
#include "midi_cc.h"
#include "song.h"
#include "envelope.h"
#include "player.h"
#include <xtmrctr.h>
#include "volume.h"

extern XTmrCtr Usb_timer;	// Free-running 100 MHz counter started by MAX3421E_init()

extern HID_DEVICE hid_device;
extern BYTE usb_error;				// set in transfer.c when USB_STATE_ERROR is entered
extern BYTE last_usb_task_state;	// state the error happened in

//static XGpio Gpio_hex;
static XGpio Gpio_midi;

// gpio_midi channel 2: SD card loader control
#define SD_GPIO_CHANNEL	2
#define SD_GPIO_RESET	0x1	// bit 0, output: hold SD loader in reset (active high)
#define SD_GPIO_DONE	0x2	// bit 1, input: SD loader finished filling the BRAM at 0xC0000000

// Pulse the SD loader reset to reload the BRAM from the SD card
void sd_restart(void)
{
	XGpio_DiscreteWrite(&Gpio_midi, SD_GPIO_CHANNEL, SD_GPIO_RESET);
	XGpio_DiscreteWrite(&Gpio_midi, SD_GPIO_CHANNEL, 0);
}

int sd_done(void)
{
	return (XGpio_DiscreteRead(&Gpio_midi, SD_GPIO_CHANNEL) & SD_GPIO_DONE) != 0;
}

// Wait for the SD loader to finish, up to timeout_ms. Needs Usb_timer running (after MAX3421E_init).
int sd_wait_done(u32 timeout_ms)
{
	u32 start = XTmrCtr_GetValue(&Usb_timer, 0);
	while (!sd_done()) {
		if (XTmrCtr_GetValue(&Usb_timer, 0) - start > timeout_ms * 100000u) {	// 100 MHz ticks
			debug_messagep("SD: loader did not finish. Check the card is inserted.\r\n");
			return 0;
		}
	}
	return 1;
}

static BYTE addr = 1; 				//hard-wired USB address
const char* const devclasses[] = { " Uninitialized", " HID Keyboard", " HID Mouse", " Mass storage", "MIDI Device" };

#define UART_BYTE_NUM 1
static XUartLite Uart;
static XIntc Intc;
static volatile int msg_ready = 0;
static u8 rx_buf[UART_BYTE_NUM];

static int16_t pixel_waveform_samples[NUM_COLS];
static Waveform pixel_waveform 	= { .samples = pixel_waveform_samples, .length = NUM_COLS};

static int16_t osc_waveform_samples[1024];
static Waveform osc_waveform 	= { .samples = osc_waveform_samples, .length = 1024};

void RecvHandler(void *ref, unsigned int bytes) {
    msg_ready = 1;
}

BYTE GetDriverandReport() {
	BYTE i;
	BYTE rcode;
	BYTE device = 0xFF;
	BYTE tmpbyte;

	DEV_RECORD* tpl_ptr;
	xil_printf("Reached USB_STATE_RUNNING (0x40)\r\n");
	for (i = 1; i < USB_NUMDEVICES; i++) {
		tpl_ptr = GetDevtable(i);
		if (tpl_ptr->epinfo != NULL) {
			xil_printf("Device: %d", i);
			xil_printf("%s \r\n", devclasses[tpl_ptr->devclass]);
			device = tpl_ptr->devclass;
		}
	}
	//Query rate and protocol
	rcode = XferGetIdle(addr, 0, hid_device.interface, 0, &tmpbyte);
	if (rcode) {   //error handling
		xil_printf("GetIdle Error. Error code: ");
		xil_printf("%x \r\n", rcode);
	} else {
		xil_printf("Update rate: ");
		xil_printf("%x \r\n", tmpbyte);
	}
	xil_printf("Protocol: ");
	rcode = XferGetProto(addr, 0, hid_device.interface, &tmpbyte);
	if (rcode) {   //error handling
		xil_printf("GetProto Error. Error code ");
		xil_printf("%x \r\n", rcode);
	} else {
		xil_printf("%d \r\n", tmpbyte);
	}
	return device;
}

void updateEnvelopeDisp(u8 channel);

void updateChannelDisp(u8 channel) {
	int is_user = channel > 3;
	if (is_user) {
		debug_puts(0, 2, "User", 1);
	} else {
		debug_puts(0, 2, "HRes", 0);
	}
	debug_puts(0, 7, "channel", 0);
	debug_putc(1, 2, '[', is_user);
	debug_putc(1, 3, '0' + channel - (is_user ? 4 : 0), is_user);
	debug_putc(1, 4, ']', is_user);
	updateEnvelopeDisp(channel);
}

// Writes s at (row, col), then spaces up to width characters, so a shorter line fully replaces a longer one
static void debug_puts_padded(u8 row, u8 col, const char * s, u8 width) {
	u8 i = 0;
	for (; s[i] && i < width; i++) {debug_putc(row, col + i, s[i], 0);}
	for (; i < width; i++) {debug_putc(row, col + i, ' ', 0);}
}

// Envelope of the given channel, under the channel display:
//   Envelope 1/4: Marimba
//   A 10ms  D 200ms  S 100%  R 500ms
#define ENV_DISP_WIDTH 40
void updateEnvelopeDisp(u8 channel) {
	const u8 sel = envelopeSelections[channel];
	const Envelope * env = &envelopeBank[sel];
	char line[DEBUG_BUF_SIZE];

	xil_sprintf(line, "Envelope %d/%d: %s", sel + 1, NUM_ENVELOPES, env->name);
	debug_puts_padded(2, 2, line, ENV_DISP_WIDTH);
	xil_sprintf(line, "A %dms  D %dms  S %d%%  R %dms", env->attack, env->decay, env->sustain, env->release);
//	debug_puts_padded(3, 2, line, ENV_DISP_WIDTH);
}

void printMIDI (u32 data)
{
	Xil_Out32(OSC_BASE + 0x00, data);
	// Keeping legacy GPIO at the moment for testing
	XGpio_DiscreteWrite (&Gpio_midi, 1, data);
}

static int print_waveforms = 0;
static u8 last_command;
static int realtime_mode = 0;
void parse_command(u8 rcv_char) {
	if (rcv_char == 'w') {
		u8 threshold = Xil_In32(CAM_BASE + CAM_THRESHOLD);
		threshold += 0x01;
		debug_messagepf("Set threshold to %02x\r\n", threshold);
		set_threshold(threshold);
	} else if (rcv_char == 'W') {
		u8 threshold = Xil_In32(CAM_BASE + CAM_THRESHOLD);
		threshold += 0x10;
		debug_messagepf("Set threshold to %02x\r\n", threshold);
		set_threshold(threshold);
	} else if (rcv_char == 's') {
		u8 threshold = Xil_In32(CAM_BASE + CAM_THRESHOLD);
		threshold -= 0x01;
		debug_messagepf("Set threshold to %02x\r\n", threshold);
		set_threshold(threshold);
	} else if (rcv_char == 'S') {
		u8 threshold = Xil_In32(CAM_BASE + CAM_THRESHOLD);
		threshold -= 0x10;
		debug_messagepf("Set threshold to %02x\r\n", threshold);
		set_threshold(threshold);
	} else if (rcv_char == ' ') {
		if (waveform_snapshot(&pixel_waveform, 0)) {
			if (print_waveforms) {
				waveform_print(&pixel_waveform);
			}
		} else {
			debug_messagep("Waveform capture failed.");
		}
	} else if (rcv_char == 'r') {
		waveform_resample(&pixel_waveform, &osc_waveform);
		if (print_waveforms) {
			waveform_print(&osc_waveform);
		}
	} else if (rcv_char >= 48 && rcv_char <= 51) {
		u8 channel = rcv_char - 48;
		if (!waveform_snapshot(&pixel_waveform, channel)) {return;};
		waveform_resample(&pixel_waveform, &osc_waveform);
		waveform_normalize(&osc_waveform);
		if (print_waveforms) {
			waveform_print(&osc_waveform);
		}
		waveform_write(&osc_waveform, channel);
	} else if (rcv_char == 'p') {
		print_waveforms ^= 0x1;
		print_waveforms &= 0x1;
		debug_messagep(print_waveforms ? "Waveform printing enabled.\r\n" : "Waveform printing disabled.\r\n");
	} else if (rcv_char == 'l') {
		realtime_mode ^= 0x1;
		realtime_mode &= 0x1;
	} else if (rcv_char == 'c') {
		debug_messagep("re-initializing OV7670...\r\n");
			OV7670_init();
	} else if (rcv_char == 'n') {
		debug_messagep("Normalizing resampled waveform.\r\n");
		waveform_normalize(&osc_waveform);
		if (print_waveforms) {
			waveform_print(&osc_waveform);
		}
	} else if (rcv_char == 'd') {
		debug_messagep("Reloading song from SD card...\r\n");
		song_stop();		// the reload overwrites the song memory
		sd_restart();
		if (sd_wait_done(3000))
			song_check();
	} else if (rcv_char == 'm') {
		song_toggle();
	} else if (rcv_char == '?') {
		xil_printf("'w/W': +thresh\r\n");
		xil_printf("'s/S': -thresh\r\n");
		xil_printf("SPACE: Snapshot waveform\r\n");
		xil_printf("'r': Resample waveform\r\n");
		xil_printf("0-3: Snapshot, resample, normalize, and record to channel\r\n");
		xil_printf("'p': Toggle waveform printing\r\n");
		xil_printf("'l': Toggle realtime mode\r\n");
		xil_printf("'c': Reinitialize camera\r\n");
		xil_printf("'n': Normalize resampled waveform\r\n");
		xil_printf("'d': Reload song from SD card and check it\r\n");
		xil_printf("'m': Play/stop the song from the SD card\r\n");
	}
	last_command = rcv_char;
}

static int sustain_notes = 0;
static int inject_channel = 1;
static u8 injected_channel = 0;
static u8 last_channel = 0;

void set_volume(u8 volume) {
	Xil_Out32(OSC_BASE + OSC_VOLUME, (u32)volume_from_midi(volume));
}

void updateCCParameters(int control_idx) {
	u8 value = midiCCBank[control_idx].value;
	switch (control_idx) {
		case 0:
			debug_messagef("Set threshold to %02x\r\n", value);
			set_threshold(value);
			break;
		case 1:
			debug_messagef("Set volume to %02x\r\n", value);
			set_volume(value);
			break;
		case 17:
			if (!value) break;
			debug_messagepf("Switched view to user channel 0.");
			injected_channel = 4;
			if (inject_channel) {updateChannelDisp(injected_channel);}
			set_channel(0);
			break;
		case 18:
			if (!value) break;
			debug_messagepf("Switched view to user channel 1.");
			injected_channel = 5;
			if (inject_channel) {updateChannelDisp(injected_channel);}
			set_channel(1);
			break;
		case 19:
			if (!value) break;
			debug_messagepf("Switched view to user channel 2.");
			injected_channel = 6;
			if (inject_channel) {updateChannelDisp(injected_channel);}
			set_channel(2);
			break;
		case 20:
			if (!value) break;
			debug_messagepf("Switched view to user channel 3.");
			injected_channel = 7;
			if (inject_channel) {updateChannelDisp(injected_channel);}
			set_channel(3);
			break;
		case 25:
			if (!value) break;
			injected_channel = 4;
			if (inject_channel) {updateChannelDisp(injected_channel);}
			parse_command('0');
			break;
		case 26:
			if (!value) break;
			injected_channel = 5;
			if (inject_channel) {updateChannelDisp(injected_channel);}
			parse_command('1');
			break;
		case 27:
			if (!value) break;
			injected_channel = 6;
			if (inject_channel) {updateChannelDisp(injected_channel);}
			parse_command('2');
			break;
		case 28:
			if (!value) break;
			injected_channel = 7;
			if (inject_channel) {updateChannelDisp(injected_channel);}
			parse_command('3');
			break;
		case 24:
			if (!value) break;
			parse_command('c');
			break;
		case 32:
			if (!value) break;
			for (int i = 0; i < 32; i++) {
				printMIDI(0x01009009 | (i << 16));
			}
			for (int i = 0; i < 32; i++) {
				printMIDI(0x01008008 | (i << 16));
			}
			break;
		case 31:
			if (!value) {sustain_notes = 0; break;}
			sustain_notes = 1;
			break;
		case 21:
			if (!value) {break;}
			if (++injected_channel > 7) {injected_channel = 0;}
			if (inject_channel) {
				updateChannelDisp(injected_channel);
				if (injected_channel > 3) {set_channel(injected_channel - 4);}
			}
			break;
		case 29:
			if (!value) {break;}
			if (injected_channel-- == 0) {injected_channel = 7;}
			if (inject_channel) {
				updateChannelDisp(injected_channel);
				if (injected_channel > 3) {set_channel(injected_channel - 4);}
			}
			break;
		case 22:
			if (!value) {break;}
			if (inject_channel) {
				if (++envelopeSelections[injected_channel] > NUM_ENVELOPES-1) {envelopeSelections[injected_channel] = 0;}
				adsr_write_s(envelopeBank[envelopeSelections[injected_channel]], injected_channel);
				updateEnvelopeDisp(injected_channel);
			}
			break;
		case 30:
			if (!value) {break;}
			if (inject_channel) {
				if (envelopeSelections[injected_channel]-- == 0) {envelopeSelections[injected_channel] = NUM_ENVELOPES-1;}
				adsr_write_s(envelopeBank[envelopeSelections[injected_channel]], injected_channel);
				updateEnvelopeDisp(injected_channel);
			}
			break;
	}
}

static int retkey_flag = 0;
void handle_UART_msg(u8 msg_buf[UART_BYTE_NUM]) {
	u8 rcv_char = msg_buf[0];
//	xil_printf("%x\r\n", rcv_char);
	if (!rcv_char) {
		return;
	} else if (rcv_char == 0xD) {
		if (!retkey_flag) {
			retkey_flag = 1;
			xil_printf("\r\n");
			return;
		} else {
			rcv_char = last_command;
		}
	} else {
		retkey_flag = 0;
	}

	parse_command(rcv_char);
}

song_state last_state;

void update_song_state(song_state new_state) {
	if (new_state != last_state) {
		switch (new_state) {
		    case PLAY:
		    	debug_puts_padded(3, 2, "PLAYING", 8);
		        break;
		    case PAUSE:
		    	debug_puts_padded(3, 2, "PAUSED", 8);

		    	break;
		    case STOP:
		    	debug_puts_padded(3, 2, "STOPPED", 8);

		    	break;
		    default:
		        // code
		}
		last_state = new_state;
	}
}

int main() {

    init_platform();
    debug_messagep("Hello World\r\n");

    envelopes_init();

    XGpio_Initialize(&Gpio_midi, XPAR_GPIO_MIDI_DEVICE_ID);
    XGpio_SetDataDirection(&Gpio_midi, SD_GPIO_CHANNEL, SD_GPIO_DONE); // reset bit = output, done bit = input

    // UART initialization (for debugging)
    XUartLite_Initialize(&Uart, XPAR_UARTLITE_0_DEVICE_ID);
	XIntc_Initialize(&Intc, XPAR_INTC_0_DEVICE_ID);
	XIntc_Connect(&Intc, XPAR_INTC_0_UARTLITE_0_VEC_ID,
				  (XInterruptHandler)XUartLite_InterruptHandler, &Uart);
	// Song playback: counter 1 of the AXI timer interrupts at each event's time
	song_player_init(&Usb_timer, printMIDI);
	XIntc_Connect(&Intc, XPAR_INTC_0_TMRCTR_0_VEC_ID,
				  (XInterruptHandler)XTmrCtr_InterruptHandler, &Usb_timer);
	XIntc_Start(&Intc, XIN_REAL_MODE);
	XIntc_Enable(&Intc, XPAR_INTC_0_UARTLITE_0_VEC_ID);
	XIntc_Enable(&Intc, XPAR_INTC_0_TMRCTR_0_VEC_ID);

	XUartLite_SetRecvHandler(&Uart, RecvHandler, &Uart);
	XUartLite_EnableInterrupt(&Uart);
	Xil_ExceptionInit();
	Xil_ExceptionRegisterHandler(XIL_EXCEPTION_ID_INT,
		(Xil_ExceptionHandler)XIntc_InterruptHandler, &Intc);
	Xil_ExceptionEnable();

	XUartLite_Recv(&Uart, rx_buf, UART_BYTE_NUM);

   	BYTE rcode;
//	BOOT_MOUSE_REPORT buf;		//USB mouse report
	BOOT_KBD_REPORT kbdbuf;
	BYTE MIDIbuf[64];			// Stores up to 64 bytes of MIDI messages
	WORD len;					// # of MIDI messages transmitted
	u32 midi_data; // Used for printing MIDI to GPIO

	BYTE runningdebugflag = 0;//flag to dump out a bunch of information when we first get to USB_STATE_RUNNING
	BYTE errorflag = 0; //flag once we get an error device so we don't keep dumping out state info
	BYTE device;

	debug_messagep("Initializing MAX3421E...\r\n");
	MAX3421E_init();
	debug_messagep("Initializing USB...\r\n");
	USB_init();
	debug_messagep("Initializing OV7670...\r\n");
	OV7670_init();
	debug_messagep("Camera initialized.");
	// The SD loader starts on its own at power-up, so it has usually finished by now
	if (sd_wait_done(3000))
		song_check();		// Prints first 16 bytes of file in SD card if readable

	while (1) {
		//A tick here means one loop through the USB main handler
//		xil_printf(".");
		if (msg_ready) {
			msg_ready = 0;
			handle_UART_msg(rx_buf);

			XUartLite_Recv(&Uart, rx_buf, UART_BYTE_NUM);   // re-arm
		}

		if (realtime_mode) {
			parse_command('0');
		}

		MAX3421E_Task();
		USB_Task();
		if (GetUsbTaskState() == USB_STATE_RUNNING) {
			if (!runningdebugflag) {
				runningdebugflag = 1;
				device = GetDriverandReport();
			} else if (device == 1) {
				//run keyboard debug polling
				rcode = kbdPoll(&kbdbuf);
				if (rcode == hrNAK) {
					continue; //NAK means no new data
				} else if (rcode) {
					xil_printf("Rcode: ");
					xil_printf("%x \r\n", rcode);
					continue;
				}
				xil_printf("keycodes: ");
				for (int i = 0; i < 6; i++) {
					xil_printf("%x ", kbdbuf.keycode[i]);
				}
				//Outputs the first 4 keycodes using the USB GPIO channel 1
//				printHex (kbdbuf.keycode[0] + (kbdbuf.keycode[1]<<8) + (kbdbuf.keycode[2]<<16) + + (kbdbuf.keycode[3]<<24), 1);
				//Modify to output the last 2 keycodes on channel 2.
				xil_printf("\r\n");
			} else if (device == 4) {
				rcode = MIDIPoll(MIDIbuf, sizeof(MIDIbuf), &len);
				if (rcode == hrNAK) {continue;}
				if (rcode) {
					debug_messagepf("MIDI poll error: %x\r\n", rcode);
				    continue;
				}

				for (WORD i = 0; i + 3 < len; i += 4) {
					BYTE code_index = MIDIbuf[i] & 0x0F; 	// Bitmask to get code index

					// velocity, note, status, idk (MS to LS)
					memcpy(&midi_data, &MIDIbuf[i], 4);
//					xil_printf("%08x\r\n", midi_data);
					if (code_index == 0xB) {
						if (player_handle_transport(midi_data)) {
							update_song_state(get_state());

							continue;
						}	// Play/pause etc., not sent to the synth
						int control_idx = handleCC(midi_data);
						if (control_idx == -1) {
							xil_printf("Unrecognized CC. %08x\r\n", midi_data);
						} else {
							updateCCParameters(control_idx);
						}
					}

					if (code_index < 0x8 || code_index > 0xE) {continue;} 	// Accept code indexes for events we're interested in (note on/off, control change, program change, pitch bend, etc.)
					if (sustain_notes && code_index == 0x8) {continue;}
					if (inject_channel) {midi_data = (midi_data & 0xFFFFF0FF) | (injected_channel << 8);}
					if (code_index == 0x9) {
						last_channel = (midi_data >> 8) & 0xF;
						updateChannelDisp(last_channel);
					}
					printMIDI(midi_data);
				};
//				xil_printf("\r\n");
			}
		} else if (GetUsbTaskState() == USB_STATE_ERROR) {
			if (!errorflag) {
				errorflag = 1;
				debug_messagepf("USB Error State: err=0x%x last_state=0x%x\r\n", usb_error, last_usb_task_state);
				//print out string descriptor here
			}
		} else //not in USB running state
		{
			printMIDI(0xBADBEEF5);
			debug_messagep("USB task state: ");
			debug_messagepf("%x\r\n", GetUsbTaskState());
			if (runningdebugflag) {	//previously running, reset USB hardware just to clear out any funky state, HS/FS etc
				runningdebugflag = 0;
				MAX3421E_init();
				USB_init();
			}
			errorflag = 0;
		}

	}
    cleanup_platform();
	return 0;
}
