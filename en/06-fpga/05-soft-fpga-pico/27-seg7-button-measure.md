---
book: fpga
chapter: 5
id: 5-27
title: Checking the 7-segment display and push button — counting in the emulator, current and bounce on hardware
tier: 100
source: 自作
board: BB
device: PICO
ja: 280e442c89b12fa7618d33883289c3b4d5854f03
---

# 5-27 Checking the 7-segment display and push button — counting in the emulator, current and bounce on hardware

> [!WARNING]
> **This exercise has not been built on hardware.** Only the counting was checked in picoemu. The current is a calculated value, and the pin voltage, bounce and delay are **not measured**.
> The "measure and write" cells in "Values to check" are to be filled in after building it.

In 5-15, a circuit that counts 0–9 with one push button and shows it on a 7-segment LED display was put on the Soft-FPGA of the Pico 2.
This exercise keeps the same board and the same program (`seg515.uf2`), checks the counting in the emulator (picoemu),
and measures the current through the 7-segment display, the bounce of the button (contact bounce) and the delay from pressing until the display changes.

This exercise has no schematic, wiring diagram or figure of how the Analog Discovery 3 is connected. The board and the AD3 wires are the same as 5-15, and the figures of the previous exercise (Fig. 2 and Fig. 3 of 5-15) are not repeated.
What the Logic screen looks like is Fig. 4 of 5-15.

## Current of the 7-segment display

- The current is (3.3 − 2.0) / 330 ≈ 3.9 mA per segment (calculated value, with V<sub>F</sub> of the red 7-segment display taken as 2.0 V; check it in the datasheet of the part you use).
  Showing "8" lights 7 segments at once, and about 27 mA (calculated value) flows from COM to GND
- The Pico 2 GPIO outputs are set by default to a drive strength of 4 mA (RP2350 datasheet 9.6 Pads; `gpio_set_drive_strength` can change it to 2, 4, 8 or 12 mA).
  3.9 mA is nearly equal to that. **How far the pin voltage drops is to be measured and written** (table below)
- The current through the breadboard is about 27 mA (calculated value) when "8" is shown, within the rough guides of 200 mA per hole and 500 mA for the whole breadboard

## Instrument settings

Based on the Logic of "Instrument settings" in 5-15 (DIO0–DIO4, the COUNT bus, trigger on the falling edge of DIO0), change the time base and sampling for each thing measured.

| What to measure | Setting |
| --- | --- |
| From the falling edge of DIO0 until COUNT changes | 10 µs/div, sampling 10 MS/s. Put the cursors on both edges |
| Number of bounces and time until it settles | watch DIO0 at 1 ms/div |

## Values to check

**Not measured. Fill in the empty cells after measuring.** The numbers are not fixed in advance, by the rule of this book (the time for one clock is written after it is measured).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Times it advances by 2 or more for one press | measure and write (how many in 100 presses) | how much the button bounces. Debouncing is 6-3 |
| From the falling edge of DIO0 until COUNT changes | measure and write | the time for read → eval → write. Measured the same way as the delay of 5-3 |
| Number of bounces, and the time from the start of bouncing until it settles | measure and write | differs from button to button. The basis for the sampling time (20 ms) of 6-3 |
| COM current when "8" is shown | about 27 mA (calculated value). Measure and write | the current when 7 segments light at once |
| Voltage across a segment resistor (R1–R7) | measure and write | current = voltage / 330 Ω. Compare with the calculated 3.9 mA |
| Pin voltage (while lit) | measure and write | how far it drops from 3.3 V with the 4 mA drive strength setting |

Things worth looking at:

- Without debouncing, a press does not always count exactly one. **The circuit is written correctly, yet the count can drift**
- Whether "8" looks dimmer than "1" (if it does, the pin voltage is dropping)

## Verification by simulation (including items out of scope)

### Verification with the emulator (picoemu)

`seg515.uf2` of 5-15 was loaded into picoemu (version and steps in [5-2](02-counter-led.md#verification-with-the-emulator-picoemu)) and run, with the inputs given by `-script`.
The check is `python3 sim/picoemu-check.py --picoemu ./picoemu --uf2 <folder with the .uf2 files> 5-27`. picoemu is a functional model, and real time is out of scope.

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| Display at power-on | 0 | seg = 0x3F, count = 0 | Agrees |
| 11 presses (GP26 L for 5 ms) | 0 → 1 → … → 9 → 0 → 1 | advances by 1 at each press, 0 after 9, and 1 at the 11th | Agrees |
| Values of `seg` | 0x3F, 0x06, 0x5B, 0x4F, 0x66, 0x6D, 0x7D, 0x07, 0x7F, 0x6F | the readings of GP9–GP12 and GP16–GP18 are the same for all of 0–9 | Agrees |
| A bouncing press (L, H, L) | one press advances by 2 | count = 2 after one press | Agrees |
| Number of bounces, delay and current on hardware | measure and write | — | Out of scope (hardware) |

What could not be checked:

- The number and duration of bounces on hardware, the delay from input to output, the pin voltage and the COM current (hardware)

## Sources

Original work. The board and the program are from 5-15. The GPIO drive strength (2, 4, 8, 12 mA, 4 mA by default) is from 9.6 Pads of Raspberry Pi's
[RP2350 Datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf) and the DRIVE field of the GPIO registers of PADS_BANK0.
How to use the Logic of the AD3 is in 0-4.
