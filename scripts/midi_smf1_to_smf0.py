"""Convert a Standard MIDI File (format 1, or 0) into format 0 (one track).

All tracks are merged by absolute tick time into a single track so the
MicroBlaze can walk the events in order. No external packages needed.

The output is written to be easy to parse on the MicroBlaze:
  * every event carries its own status byte (no running status),
  * there is exactly one MTrk chunk, ending in a single End of Track meta.

Usage:
  python scripts/midi_smf1_to_smf0.py song.mid
  python scripts/midi_smf1_to_smf0.py song.mid -o song0.mid --strip
  python scripts/midi_smf1_to_smf0.py song.mid --strip --c-header src/song.h

--strip keeps only channel messages (note on/off, CC, program change, pitch
bend, aftertouch) and Set Tempo; other meta events and SysEx are dropped to
save memory.

--notes-only keeps only note on/off and Set Tempo, the smallest file the
oscillator bank can play (it ignores every other message).
"""

import argparse
import struct
import sys
from pathlib import Path

META_SET_TEMPO = 0x51
META_END_OF_TRACK = 0x2F

# Number of data bytes after a channel status byte, by high nibble.
CHANNEL_DATA_LEN = {0x80: 2, 0x90: 2, 0xA0: 2, 0xB0: 2, 0xC0: 1, 0xD0: 1, 0xE0: 2}


def read_vlq(data, pos):
    value = 0
    for _ in range(4):
        byte = data[pos]
        pos += 1
        value = (value << 7) | (byte & 0x7F)
        if not byte & 0x80:
            return value, pos
    raise ValueError(f"variable-length quantity longer than 4 bytes at offset {pos}")


def write_vlq(value):
    if value < 0 or value > 0x0FFFFFFF:
        raise ValueError(f"delta time {value} out of range")
    out = [value & 0x7F]
    value >>= 7
    while value:
        out.append((value & 0x7F) | 0x80)
        value >>= 7
    return bytes(reversed(out))


def read_chunks(data):
    pos = 0
    while pos + 8 <= len(data):
        chunk_id = data[pos:pos + 4]
        (length,) = struct.unpack(">I", data[pos + 4:pos + 8])
        body = data[pos + 8:pos + 8 + length]
        if len(body) != length:
            raise ValueError(f"chunk {chunk_id!r} at offset {pos} is truncated")
        yield chunk_id, body
        pos += 8 + length


def parse_track(track):
    """Return a list of (absolute_tick, raw_event_bytes) for one MTrk.

    raw_event_bytes is a complete event with its status byte, e.g.
    b'\\x90\\x3c\\x64', b'\\xff\\x51\\x03...', b'\\xf0<vlq len>...'.
    The End of Track meta is not returned.
    """
    events = []
    pos = 0
    tick = 0
    running_status = None
    while pos < len(track):
        delta, pos = read_vlq(track, pos)
        tick += delta
        status = track[pos]

        if status == 0xFF:  # meta event
            meta_type = track[pos + 1]
            length, data_start = read_vlq(track, pos + 2)
            end = data_start + length
            if meta_type == META_END_OF_TRACK:
                return events, tick
            events.append((tick, bytes(track[pos:end])))
            pos = end
            # Leave running status alone: some files rely on it surviving metas.
        elif status in (0xF0, 0xF7):  # sysex
            length, data_start = read_vlq(track, pos + 1)
            end = data_start + length
            events.append((tick, bytes(track[pos:end])))
            pos = end
            running_status = None
        else:
            if status & 0x80:
                pos += 1
                running_status = status
            elif running_status is None:
                raise ValueError(f"data byte 0x{status:02X} with no running status")
            kind = running_status & 0xF0
            if kind not in CHANNEL_DATA_LEN:
                raise ValueError(f"unsupported status byte 0x{running_status:02X}")
            n = CHANNEL_DATA_LEN[kind]
            events.append((tick, bytes([running_status]) + bytes(track[pos:pos + n])))
            pos += n
    # Track ran out without an End of Track meta; tolerate it.
    return events, tick


def keep_when_stripped(event, notes_only=False):
    status = event[0]
    if status < 0xF0:
        # The oscillator bank only acts on note on/off, so notes_only drops CC, program change,
        # pitch bend and aftertouch too.
        return not notes_only or (status & 0xF0) in (0x80, 0x90)
    return status == 0xFF and event[1] == META_SET_TEMPO


def convert(data, strip=False, notes_only=False):
    strip = strip or notes_only
    chunks = list(read_chunks(data))
    if not chunks or chunks[0][0] != b"MThd":
        raise ValueError("not a Standard MIDI File (missing MThd)")
    fmt, ntracks, division = struct.unpack(">HHH", chunks[0][1][:6])
    if fmt == 2:
        raise ValueError("format 2 (independent sequences) cannot be merged into format 0")

    tracks = [body for chunk_id, body in chunks[1:] if chunk_id == b"MTrk"]
    if len(tracks) != ntracks:
        print(f"warning: header says {ntracks} tracks, found {len(tracks)}", file=sys.stderr)

    merged = []  # (tick, track_index, order_within_track, event)
    end_tick = 0
    dropped = 0
    for t_index, track in enumerate(tracks):
        events, track_end = parse_track(track)
        end_tick = max(end_tick, track_end)
        for order, (tick, event) in enumerate(events):
            if strip and not keep_when_stripped(event, notes_only):
                dropped += 1
                continue
            merged.append((tick, t_index, order, event))

    # Sort by time; ties keep track order (tempo track first) and file order.
    merged.sort(key=lambda e: (e[0], e[1], e[2]))

    body = bytearray()
    last_tick = 0
    for tick, _, _, event in merged:
        body += write_vlq(tick - last_tick)
        body += event
        last_tick = tick
    end_tick = max(end_tick, last_tick)
    body += write_vlq(end_tick - last_tick) + b"\xff\x2f\x00"

    header = b"MThd" + struct.pack(">IHHH", 6, 0, 1, division)
    track_chunk = b"MTrk" + struct.pack(">I", len(body)) + bytes(body)
    stats = {
        "format_in": fmt,
        "tracks_in": len(tracks),
        "events_out": len(merged),
        "events_dropped": dropped,
        "division": division,
    }
    return header + track_chunk, stats


def c_header(data, name):
    guard = f"{name.upper()}_H"
    lines = [
        f"#ifndef {guard}",
        f"#define {guard}",
        "",
        f"/* SMF format 0, {len(data)} bytes. Generated by scripts/midi_smf1_to_smf0.py */",
        f"#define {name.upper()}_LEN {len(data)}",
        f"static const unsigned char {name}[{len(data)}] = {{",
    ]
    for i in range(0, len(data), 16):
        lines.append("    " + ", ".join(f"0x{b:02X}" for b in data[i:i + 16]) + ",")
    lines += ["};", "", f"#endif /* {guard} */", ""]
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("input", type=Path, help="input .mid (format 0 or 1)")
    parser.add_argument("-o", "--output", type=Path,
                        help="output .mid (default: <input>_smf0.mid)")
    parser.add_argument("--strip", action="store_true",
                        help="keep only channel messages and tempo changes")
    parser.add_argument("--notes-only", action="store_true",
                        help="like --strip, but also drop CC, program change, pitch bend and "
                             "aftertouch: keep only note on/off and tempo (the oscillator bank "
                             "ignores the rest)")
    parser.add_argument("--c-header", type=Path,
                        help="also write the result as a C byte array header")
    parser.add_argument("--array-name", default="midi_song",
                        help="C array name for --c-header (default: midi_song)")
    parser.add_argument("--sd-image", type=Path,
                        help="also write a copy padded with zeros to whole 512-byte sectors, "
                             "for writing raw to the SD card with dd")
    parser.add_argument("--max-bytes", type=int, default=0x4000,
                        help="bytes the SD loader copies at boot, 2 * MAX_RAM_ADDRESS in "
                             "sdcard_init.sv (default: 16384); warn if the song is bigger")
    args = parser.parse_args()

    out_path = args.output or args.input.with_name(args.input.stem + "_smf0.mid")
    smf0, stats = convert(args.input.read_bytes(), strip=args.strip, notes_only=args.notes_only)
    out_path.write_bytes(smf0)
    division = stats["division"]
    timing = f"{division} ticks/quarter" if division < 0x8000 else "SMPTE timing"
    dropped = f", {stats['events_dropped']} dropped" if stats["events_dropped"] else ""
    print(f"{args.input} (format {stats['format_in']}, {stats['tracks_in']} tracks) -> "
          f"{out_path}: {stats['events_out']} events{dropped}, {len(smf0)} bytes, {timing}")

    if len(smf0) > args.max_bytes:
        print(f"warning: {len(smf0)} bytes is more than the {args.max_bytes} bytes the SD loader "
              f"copies at boot; the end of the song will be cut off"
              + ("" if args.notes_only else " (try --notes-only)"), file=sys.stderr)

    if args.c_header:
        args.c_header.write_text(c_header(smf0, args.array_name), encoding="ascii")
        print(f"wrote {args.c_header}")

    if args.sd_image:
        padded = smf0 + bytes(-len(smf0) % 512)   # The player stops at the MTrk length, so zeros are ignored
        args.sd_image.write_bytes(padded)
        print(f"wrote {args.sd_image}: {len(padded) // 512} sectors ({len(padded)} bytes)")


if __name__ == "__main__":
    main()
