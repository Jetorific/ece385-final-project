#pragma once

/* Function prototypes */
BOOL MIDIProbe(BYTE address, DWORD flags);
BYTE MIDIPoll(BYTE* buf, WORD capacity, WORD *len);
BOOL MIDIEventHandler(BYTE addr, BYTE event, void *data, DWORD size);

