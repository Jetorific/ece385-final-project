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
| `paperSynthesis/` | Vivado project (`paperSynthesis.xpr`); top level and I²S interface in `paperSynthesis.srcs/sources_1/new/` |
| `paperSynthesis/workspace/paper_synthesis/src/` | MicroBlaze software (camera, waveform processing, envelopes, MIDI CC, song playback, USB MIDI) |
| `IP/oscillator_bank_1_0/` | Oscillator bank custom AXI IP (voice allocation, synthesis and envelope pipelines) |
| `IP/camera_controller_1_0/` | Camera controller custom AXI IP (capture, thresholding, display, debug text) |
| `IP/sdcard_init/` | SD card loader |
| `IP/design_source/` | VGA controller, font ROM, hex driver |
| `mem/` | Built-in wavetables and lookup tables |
| `scripts/` | Table generators, MIDI SMF1→SMF0 converter, free-list model |

## Credits

Lab 6/7 code from ECE 385, Zuofu Cheng's SD card loader, the RealDigital HDMI IP, OV7670 register definitions from Jonathan Corbet's Linux driver, C. A. Ryan's ADSR state machine, raczben's `xil_sprintf`, and Hermite interpolation from Matt Tytel's ADC21 talk. The report lists all sources and how we used AI.
