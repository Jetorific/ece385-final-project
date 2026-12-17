# Paper Synthesizer

Draw a waveform on paper, point a camera at it, and play it from a MIDI keyboard. The Paper Synthesizer is a 32-voice wavetable synthesizer on an FPGA that turns a hand-drawn single-cycle waveform into a playable instrument.

This was our ECE 385 (Digital Systems Laboratory) final project at the University of Illinois Urbana-Champaign, by Jet Trommer and Michael Bauer. It placed 4th overall at the final project showcase.

**Full report:** [finalReport.pdf](finalReport.pdf). It covers the design, module descriptions, annotated simulations, and resource usage.

## How It Works

1. **Capture:** An OV7670 camera streams pixels into a custom camera controller. The controller thresholds each pixel by luminance and keeps per-column statistics in BRAM. The threshold is set by a slider on the MIDI keyboard.
2. **Trace:** Software on the MicroBlaze finds the waveform in each column, then resamples it to 1024 samples with Hermite interpolation and normalizes it. It then writes the result to one of four user wavetables.
3. **Play:** USB MIDI from the keyboard is read through the MAX3421E host controller. Songs can also be played from a MIDI file on an SD card. Notes go to a custom oscillator bank IP that allocates 32 voices with a hardware free-list. A time-multiplexed pipeline synthesizes all 32 voices with only a few DSP blocks. Each voice has a dB-linear ADSR envelope and velocity response.
4. **Output:** The mix crosses into the I²S clock domain through a toggle handshake and drives a PCM5102A DAC at about 96 kHz.
5. **Display:** An HDMI monitor shows the camera image with a threshold overlay, the traced waveforms, an audio oscilloscope, and on-screen debug text.

## Features

**Baseline**
- [x] MIDI input from a modern keyboard
- [x] Camera-based waveform capture
- [x] Wavetable synthesis from captured waveforms (4 user tables + 4 built-in tables)
- [x] Polyphony (32 voices)
- [x] Audio output at 96 kHz over I²S

**Additional (proposed)**
- [x] Live camera view and traced-waveform display
- [x] ADSR envelopes (8 presets, per-channel)
- [ ] LFOs and filters
- [ ] MIDI keyboard visualizer
- [ ] Chord interpreter

**Added along the way**
- [x] Audio oscilloscope on HDMI
- [x] On-screen debug text
- [x] SD card MIDI file playback with keyboard transport controls (play/pause/stop)
- [x] Keyboard sliders, knobs, and pads mapped through MIDI CC (threshold, volume, channel, envelope, capture)
- [x] dB-linear velocity sensitivity

## Hardware

- RealDigital Urbana board (Spartan-7 XC7S50)
- OV7670 camera
- PCM5102A I²S DAC
- MIDI keyboard (we used an M-Audio Oxygen 49 Pro) over USB
- HDMI monitor
- microSD card (optional, for song playback)

## Repository Layout

| Path | Contents |
| --- | --- |
| `finalReport.pdf` | Final project report |
| `LICENSE` | MIT License for our original work |
| `paperSynthesis/` | Vivado project (`paperSynthesis.xpr`); top level and I²S interface in `paperSynthesis.srcs/sources_1/new/` |
| `paperSynthesis/workspace/paper_synthesis/src/` | MicroBlaze software (camera, waveform processing, envelopes, MIDI CC, song playback, USB MIDI) |
| `IP/oscillator_bank_1_0/` | Oscillator bank custom AXI IP (voice allocation, synthesis and envelope pipelines) |
| `IP/camera_controller_1_0/` | Camera controller custom AXI IP (capture, thresholding, display, debug text) |
| `IP/sdcard_init/` | SD card loader |
| `IP/design_source/` | VGA controller, font ROM, hex driver |
| `mem/` | Built-in wavetables and lookup tables |
| `scripts/` | Table generators, MIDI SMF1→SMF0 converter, free-list model |

## Credits

We built on the following code and resources. Each keeps its original authors' rights and license.

**Course and third-party hardware**
- **ECE 385 (UIUC) lab code:** Lab 6/7 `vga_controller`, `font_rom`, and `hex_driver` (`IP/design_source/`), and the Lab 7 text-mode controller, adapted into `debug_text.sv`.
- **Zuofu Cheng's `sdcard_init.sv` and the XESS `SDCard.vhd` core** (`IP/sdcard_init/`), modified for SDHC cards and a 16 KB raw read.
- **RealDigital HDMI transmitter IP** (`IP/RD_hdmi_ip2020/`).
- **AMD/Xilinx IP:** MicroBlaze, AXI peripherals, Block Memory Generator, Clocking Wizard, and XPM CDC macros, generated in Vivado under AMD's license terms.

**Third-party software**
- **ECE 385 Lab 6 USB host library** (`lw_usb/`) for the MAX3421E. We added `MIDI.c`/`MIDI.h` for USB MIDI.
- **OV7670 register definitions** in `OV7670.h`, from Jonathan Corbet's Linux V4L2 driver ([`ov7670.c`](https://codebrowser.dev/linux/linux/drivers/media/i2c/ov7670.c.html)). Copyright 2006 One Laptop Per Child Association, Inc., and 2006–07 Jonathan Corbet. Licensed under GPL-2.0-only.
- **`xil_sprintf.c`** by [raczben](https://gist.github.com/raczben/a8b5410440b601ce6e7d64fd96b2d79d), adapted from Xilinx's `xil_printf()`.

**Algorithms and references**
- **ADSR envelope state machine** based on C. A. Ryan's [SystemVerilog Study Notes: ADSR Envelope Generator for Sound Synthesis](https://community.element14.com/technologies/fpga-group/b/blog/posts/systemverilog-study-notes-adsr-envelope-generator-for-sound-synthesis) (element14 Community).
- **Hermite interpolation** for waveform resampling, adapted from [Matt Tytel's ADC21 talk](https://youtu.be/qlinVx60778?t=1665).
- **MIDI specification:** [midimusic.github.io/tech/midispec.html](https://midimusic.github.io/tech/midispec.html) and Microchip's [Introduction to USB 2.0](https://mu.microchip.com/introduction-to-usb-20).

We used AI (Claude) for parts of the code, for checking our work, and for the report's simulations; see the AI Usage section of [finalReport.pdf](finalReport.pdf).

## License

Our original work in this repository is released under the [MIT License](LICENSE).

The third-party code and IP listed under [Credits](#credits) are **not** covered by the MIT License and remain under their own terms. In particular, the OV7670 register definitions in `OV7670.h` are GPL-2.0-only, so a MicroBlaze software build that includes them is subject to GPL-2.0.
