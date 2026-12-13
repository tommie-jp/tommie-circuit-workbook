---
book: nanovna
chapter: 2
id: 2-10
title: Screenshots and records
tier: 100
source: 自作 (操作は NanoVNA-D (DiSlord 版) のファームウェアと NanoVNA-Saver のソース)
board: —
device: H4
ja: da942de92c98194f9fd8df15bf540460587d1499
---

# 2-10 Screenshots and records

A measured screen is of no use later unless it is kept together with the settings at the time. A screen without "which calibration,
which range, how many points" can be neither compared nor measured again.
**Keep the screen (image), the numbers (Touchstone) and the settings (notes) as one set.** Using the series RLC of 2-6
as the example, decide how to keep them.

## Three ways to keep them

| Way | Action | What you get |
| --- | --- | --- |
| SD card on the unit | SD CARD → SCREENSHOT | an image of the screen (BMP; TIFF too, by setting) |
| | SD CARD → SAVE S1P / SAVE S2P | Touchstone (2-5) |
| | SD CARD → SAVE CALIBRATION | a calibration file |
| | SD CARD → AUTO NAME | saves without a name, by date and time and so on |
| NanoVNA-Saver | right-click a graph → Save image | a PNG of that graph |
| | Manage (serial field) → Screenshot | an image copied straight from the unit's screen |
| | Files ... | Touchstone export (2-5) |
| USB serial | the `capture` command | the pixels of the unit's screen (Saver's Screenshot uses this too) |

- On a unit without an SD card slot, keep them with Saver or over USB
- **An image cannot be turned back into numbers.** Always save the Touchstone file too. From Touchstone you can
  redraw later in other formats (Smith, R + jX and so on), and overlay it on a `vna` figure of this textbook
  with `data:` (2-5)

## What to write in the record

| Item | Example | Where to find it |
| --- | --- | --- |
| date and time | 2026-09-28 14:30 | clock |
| unit and firmware version | NanoVNA-H4, DiSlord version (version number) | CONFIG → VERSION (0-5) |
| calibration | slot 1, 25–125 MHz, 101 points, supplied kit, at the end of the CH0 cable | 1-1, 1-5, 1-6 |
| sweep | 25–125 MHz, 101 points, IF BANDWIDTH, averaging (N / D in Saver) | the field at the bottom of the screen, 2-9 |
| DUT | 22 Ω, 100 nH and 100 pF in series, at the end of the SMA | write it yourself |
| temperature | room temperature 24 °C | thermometer (1-9) |
| marker readings | 22.0 Ω + j0.0 Ω at 50.33 MHz | the marker table on the screen |
| files | `2-6-rlc-20260928.s1p`, `2-6-rlc-20260928.bmp` | the saved names |

Joining **the exercise number, the DUT and the date** in the file name tells you which exercise a measurement belongs to.
Put the image, the Touchstone file and the record in the same folder; do not scatter them.

## Schematic

The same DUT as 2-6.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/circuit/10-screenshot-records.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Measurement to record (R, L, C in series after CH0)
parts:
  M1:
    type: device
    at: 2,2
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  R1: resistor 4,1.88 5,1.88 22
  L1: inductor 6,1.88 7,1.88 100n
  C1: capacitor 8,1.88 8,3.88 100p
  G1: ground 8,3.88
wires:
  - M1.CH0 -| 4,1.88
  - 5,1.88 -- 6,1.88
  - 7,1.88 -- 8,1.88
```

</details>

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/perfboard/10-screenshot-records.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Series RLC on perfboard (same as 2-6)
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  R1: resistor c10 f10 22
  L1: inductor h10 l10 100n
  C1: capacitor n10 n7 100p
wires:
  - a10 -- c10
  - f10 -- h10
  - l10 -- n10
  - n7 -- GND black
  - 09 -- b9 black
  - b9 -- GND black
```

</details>

Use the board of 2-6 as it is. Connect the CH0 cable of the NanoVNA to J1. The NanoVNA output is 0 dBm or less, so the current through the perfboard is a few mA or less, within the range of the perfboard (200 mA per hole).

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 25 MHz–125 MHz (same as 2-6) |
| Points | 101 |
| Calibration | SOL at the end of the CH0 cable (1-1) |
| Display | S11 SWR, S11 Smith chart |

When `source` is written in `notes:`, a `vna` figure of this textbook prints **the settings themselves under the figure**
(range, points, DUT, traces, markers). A screenshot of the unit does not show the calibration or what
the DUT is, so the record table fills that in.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/10-screenshot-records.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 25M-125M 101
title: Fig. 3 Screen to record — SWR 2.27 at resonance, 50.33 MHz
dut:
  - series R 22
  - series L 100n
  - series C 100p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 50.33M
notes:
  - source
```

</details>

- The readings are SWR 2.27 and 22.0 Ω + j0.0 Ω at 50.33 MHz. This is the same point as in the table of 2-6, seen in
  different formats
- When the same DUT is measured again on a later day, write its Touchstone file in `data:` and overlay it on this figure. The gap between ideal and
  measured, or between before and now, is visible in one picture

## Values to check

| What to look at | Value | What it shows |
| --- | --- | --- |
| SWR at 50.33 MHz | 2.27 (calculated value) | the reflection is smallest at resonance (Γ (gamma) = 0.389, 2-6) |
| Z at 50.33 MHz | 22.0 Ω + j0.0 Ω (calculated value) | at resonance only R remains (2-6) |
| saved files | the `.s1p`, the image and the record | they can be compared later |
| fields of the record table | all filled in | the measurement can be repeated under the same conditions |

## Verification with LTspice

`sim/10-screenshot-records.cir` puts the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; a one-port `dut:` ends in a short or an open; the default series resistance LTspice gives a coil is fixed at 1 µΩ). This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 50.33 MHz | SWR | 2.27 | 2.27 | Agrees |
| same | 50.33 MHz | Z | 22.0 Ω + j0.0 Ω | 22.00 Ω + j0.00 Ω | Agrees |
| same | 50.33 MHz | S11 (Γ = 0.389) | — | −8.20 dB (0.389) | Agrees with the table of 2-6 |

</details>

## Sources

Original work. The menu names are from [NanoVNA-D (DiSlord version)](https://github.com/DiSlord/NanoVNA-D), and the
Saver operation from the source of [NanoVNA-Saver](https://github.com/NanoVNA-Saver/nanovna-saver).
