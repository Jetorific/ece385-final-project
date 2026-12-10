from pathlib import Path

# MIDI velocity (7-bit) -> 16-bit linear voltage gain lookup table.
#
# STRATEGY:
#  1. Map velocity to decibels: 127 = 0 dB (unity), each step down is DB_PER_STEP dB,
#     so dB = (velocity - 127) * DB_PER_STEP. Velocity 0 is -infinity dB (silence)
#     instead of -20 dB.
#  2. Convert dB to linear voltage gain: gain = 10^(dB/20).
#  3. Store gain as unsigned Q0.16 fixed point (gain * 2^16). Unity (1.0) does
#     not fit in 16 bits, so it is clamped to 0xFFFF (-0.00013 dB, negligible).
#     In hardware: scaled = (sample * gain) >>> 16.

GAIN_BITS = 16
FULL_SCALE = 2**GAIN_BITS        # value representing a gain of 1.0
MAX_CODE = 2**GAIN_BITS - 1
MIN_DB = -20.0                   # Minimum dB for velocity 1
DB_PER_STEP = MIN_DB / 126       # Tuned for MIN_DB at velocity 1

gains = []
for velocity in range(128):
    if velocity == 0:
        db = float("-inf")
        code = 0
    else:
        db = (velocity - 127) * DB_PER_STEP
        # gain = 10.0 ** (db / 20.0)
        gain = (velocity / 127) ** 2 # Try squared curve rather than linear dB curve
        code = min(round(gain * FULL_SCALE), MAX_CODE)
    gains.append(code)
    print(f"{velocity:3d}: {db:7.1f} dB -> 0x{code:04X} ({code / FULL_SCALE:.6f})")

    assert 0 <= code <= MAX_CODE, (velocity, code)

Path("mem/velocity_gain_128x16.mem").write_text(
    "".join(f"{code:04X}\n" for code in gains),
    encoding="ascii",
)
