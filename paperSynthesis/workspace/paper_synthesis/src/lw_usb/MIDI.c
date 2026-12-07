#include <string.h>

#include "project_config.h"
#include "transfer.h"
#include "MIDI.h"
#include <xil_printf.h>	// must come after project_config.h (FALSE/TRUE enum vs xil_types.h macros)

#define BUF_BUFFER_SIZE 1024	// composite devices (audio + MIDI) can exceed 256 bytes
#define USB_CLASS_AUDIO 0x01
#define USB_SUBCLASS_MIDI_STREAMING 0x03

WORD read_word(const BYTE *p) {
    return p[0] | (p[1] << 8);
}

extern DEV_RECORD devtable[];

static BYTE buf[BUF_BUFFER_SIZE];
static EP_RECORD midi_ep[2];

BYTE midi_addr = 0;


BOOL MIDIProbe(BYTE address, DWORD flags) {
	BYTE rcode;
	BYTE config_value;
	BYTE midi_interface;
	BYTE found_endpoint;
	WORD total_length;
	BYTE* descriptor;
	BYTE* descriptor_end;

	(void)flags;

	xil_printf("MIDI: probing address %d\r\n", address);

	if (address == 0 || address >= USB_NUMDEVICES
			|| devtable[address].epinfo == NULL) {
		xil_printf("MIDI: FAIL bad address / no epinfo\r\n");
		return FALSE;
	}

	memset(buf, 0, sizeof(buf));

    // Read JUST configuration descriptor
	rcode = XferGetConfDescr(address, 0, 9, 0, buf);
	xil_printf("MIDI: conf header rcode=0x%x len=%d type=%d\r\n", rcode, buf[0], buf[1]);

    // Check that configuration description is correct length and type
	if (rcode != 0 || buf[0] != CONF_DESCR_LEN || buf[1] != USB_DESCRIPTOR_CONFIGURATION) {
		xil_printf("MIDI: FAIL reading config header\r\n");
		return FALSE;
	}

	total_length = read_word(buf + 2);
	xil_printf("MIDI: wTotalLength=%d (buffer=%d) numInterfaces=%d\r\n",
			total_length, sizeof(buf), buf[4]);

	if (total_length > sizeof(buf)) {
		xil_printf("MIDI: FAIL config descriptor larger than buffer\r\n");
		return FALSE;
	}

	memset(buf, 0, sizeof(buf));

    // Read entire configuration descriptor including interface and endpoint descriptors
	rcode = XferGetConfDescr(address, 0, total_length, 0, buf);
	xil_printf("MIDI: full config rcode=0x%x\r\n", rcode);
	if (rcode != 0 || buf[0] != CONF_DESCR_LEN || buf[1] != USB_DESCRIPTOR_CONFIGURATION) {
		xil_printf("MIDI: FAIL reading full config descriptor\r\n");
		return FALSE;
	}

	config_value = buf[5];
	midi_interface = FALSE;
	found_endpoint = FALSE;
	descriptor = buf + buf[0]; // Pointer to iterate over descriptors
	descriptor_end = buf + total_length; // Pointer to end of entire configuration descriptor

	while (descriptor < descriptor_end) {
		BYTE descriptor_length = descriptor[0];

		if (descriptor_length == 0) {	// malformed: would loop forever
			xil_printf("MIDI: FAIL zero-length descriptor at offset %d\r\n", descriptor - buf);
			return FALSE;
		}

		// Diagnostic dump of every descriptor
		if (descriptor[1] == USB_DESCRIPTOR_INTERFACE) {
			xil_printf("IF #%d alt=%d nEP=%d class=0x%x sub=0x%x proto=0x%x\r\n",
					descriptor[2], descriptor[3], descriptor[4],
					descriptor[5], descriptor[6], descriptor[7]);
		} else if (descriptor[1] == USB_DESCRIPTOR_ENDPOINT) {
			xil_printf("  EP addr=0x%x attr=0x%x maxpkt=%d interval=%d\r\n",
					descriptor[2], descriptor[3], read_word(descriptor + 4), descriptor[6]);
		} else {
			xil_printf("  desc type=0x%x len=%d\r\n", descriptor[1], descriptor_length);
		}

        // Interface descriptor
		if (descriptor[1] == USB_DESCRIPTOR_INTERFACE) {
			if (descriptor_length < INTR_DESCR_LEN) {
				xil_printf("MIDI: FAIL short interface descriptor\r\n");
				return FALSE;
			}
			midi_interface =
					descriptor[3] == 0
					&& descriptor[5] == USB_CLASS_AUDIO
					&& descriptor[6] == USB_SUBCLASS_MIDI_STREAMING;
			if (midi_interface) {
				xil_printf("  -> matched as MIDI streaming interface\r\n");
			}

        // Endpoint descriptor
		} else if (descriptor[1] == USB_DESCRIPTOR_ENDPOINT && midi_interface) {
			BYTE endpoint_address;

			if (descriptor_length < EP_DESCR_LEN) {
				xil_printf("MIDI: FAIL short endpoint descriptor\r\n");
				return FALSE;
			}

			endpoint_address = descriptor[2];
            // Check for IN, non-zero address, bulk transfer
			if ((endpoint_address & EP_DIR_IN) != 0
					&& (endpoint_address & 0x0f) != 0
					&& (descriptor[3] & bmUSB_TRANSFER_TYPE)
							== USB_TRANSFER_TYPE_BULK) {

				midi_ep[1].epAddr = endpoint_address;
				midi_ep[1].Attr = descriptor[3];
				midi_ep[1].MaxPktSize = read_word(descriptor + 4);
                
				if (midi_ep[1].MaxPktSize == 0) {
					xil_printf("MIDI: FAIL endpoint MaxPktSize is 0\r\n");
					return FALSE;
				}
				xil_printf("  -> using EP 0x%x as MIDI IN\r\n", endpoint_address);
				midi_ep[1].Interval = descriptor[6];
				midi_ep[1].sndToggle = bmSNDTOG0;
				midi_ep[1].rcvToggle = bmRCVTOG0;
				found_endpoint = TRUE;
				break;
			}
		}

		descriptor += descriptor_length;
	}

	if (!found_endpoint) {
		xil_printf("MIDI: FAIL no bulk IN endpoint on a MIDI streaming interface\r\n");
		return FALSE;
	}

	rcode = XferSetConf(address, 0, config_value);
	xil_printf("MIDI: SetConfiguration(%d) rcode=0x%x\r\n", config_value, rcode);
	if (rcode != 0) {
		return FALSE;
	}

    // Copy over control endpoint including MaxPktSize
	midi_ep[0] = devtable[address].epinfo[0];
	devtable[address].epinfo = midi_ep;

	// Only claim the device once the probe has fully succeeded
	midi_addr = address;
	devtable[address].devclass = MIDI_DRIVER;

	xil_printf("MIDI: probe OK\r\n");
	return TRUE;
}

BYTE MIDIPoll(BYTE* buf, WORD capacity, WORD *len) {
    return XferInPacket(midi_addr, 1, buf, capacity, len);
}

BOOL MIDIEventHandler(BYTE address, BYTE event, void *data, DWORD size) {
	return FALSE;
}
