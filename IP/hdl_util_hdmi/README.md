# hdl-util/hdmi (vendored)

HDMI 1.4a transmitter with audio, from https://github.com/hdl-util/hdmi
at commit 517e21413d90affef34584c535e366be85a6b4cb (2026-11-10), by Sameer Puri.
Dual licensed MIT / Apache-2.0: see LICENSE-MIT and LICENSE-APACHE.

Only `src/` is included. Used by `paper_synth_top.sv` (instance `hdmi_out`) for
640x480 video plus 48 kHz, 24-bit audio from the oscillator bank.

## Local changes

- `src/serializer.sv`, Xilinx (OSERDESE2) branch: the outputs `tmds` / `tmds_clock`
  are now driven from `tmds_plus_clock`. Upstream had the assignment reversed, which
  drives `tmds_plus_clock` twice and leaves the outputs undriven.
