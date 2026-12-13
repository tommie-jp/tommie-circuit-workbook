---
book: nanovna
chapter: 0
id: 0-5
title: Battery, charging and firmware updates
tier: 100
source: 自作 (ファームウェアの書き込みは NanoVNA-D (DiSlord 版) の README)
board: —
device: H4
ja: 8f554a5888e83fe1e2b60a239ce6af7f172a8368
---

# 0-5 Battery, charging and firmware updates

The NanoVNA-H4 has a built-in **single-cell lithium polymer battery** (1950 mAh),
which charges when you connect USB. The firmware can be rewritten over USB.
Both are preparation before measuring, and **an update can erase the calibration**, so at the end
measure a test piece (100 Ω) to confirm that the instrument measures as before.

## Battery and charging

| Item | Value | Note |
| --- | --- | --- |
| battery | single-cell lithium polymer, 1950 mAh | 4.2 V when full, 3.7 V nominal |
| charging | 5 V into USB Type-C (a PC or a USB AC adapter) | you may measure while charging |
| reading the voltage | the battery icon on the screen. The number is `Batt:` on the CONFIG → VERSION screen | the display is a rough guide. VBAT OFFSET corrects it |
| charging current | up to 1 A (shop specification) | charging from empty takes 2–3 hours (rough guide) |
| running time | 1950 mAh ÷ current drawn from the battery | measure the operating current with a USB current meter |

The shop specification gives the operating power as 200 mA (1 W) at USB 5 V. Drawing
the same 1 W from the 3.7 V battery is 1 W / 3.7 V ≈ 0.27 A, and the running time is
1950 mAh / 270 mA ≈ **7 hours** (rough guide. It changes with screen brightness and sweep speed, so
recalculate with the current measured on your own unit).

- Do not calibrate with a nearly flat battery. **Charge first, then calibrate, and calibrate and measure
  in one go** (a calibration is right only for the conditions at the time it was taken. Temperature and time are in 1-9)
- For long storage, leave the battery neither full nor empty, but about half charged.
  Left empty for months, a lithium polymer battery is damaged
- Do not use a swollen battery. If the case starts to lift, replace it

## Firmware update

The microcontroller (STM32) inside the H4 has a programming mode called **DFU**
(Device Firmware Update). DFU lives in the ROM of the microcontroller, so even if programming fails
you can enter DFU again and rewrite it.

| # | Step | Operation |
| --- | --- | --- |
| 1 | note the current version | CONFIG → VERSION. Write down the version and date (also in the record of 2-10) |
| 2 | note the calibration | write down the range and point count of the slot in use (1-6). With an SD card, SD CARD → SAVE CALIBRATION |
| 3 | charge | so the battery does not run out halfway |
| 4 | enter DFU | CONFIG → DFU → RESET AND ENTER DFU. Or **turn the power on while pressing the jog switch**. The screen shows the DFU display |
| 5 | program from the PC | `dfu-util -d 0483:df11 -a 0 -s 0x08000000:leave -D H4.bin` (H4.bin is the file distributed for the H4) |
| 6 | check that it starts | CONFIG → VERSION shows the new version |
| 7 | calibrate again | the 9 steps of 1-1. Save to a slot (1-6) |
| 8 | measure the test piece | the 100 Ω below. If the values match "Values to check", the update is finished |

- A line `Device's firmware is corrupt` may appear during programming.
  It is a fixed message shown before the DFU state is cleared; if `No error condition is present`
  follows, there is no problem
- **Use the file for the H4.** Do not write `H.bin`, meant for the NanoVNA-H (2.8 inch), to the H4
  (the screen size and the contents differ)
- Menu names and places change between versions. The menu names in this book are those of
  the DiSlord version (NanoVNA-D)

## Schematic

The test piece is one 100 Ω resistor (1/4 W metal film, E24) on the end of a male SMA, between the center conductor and
the shell. Cut the pins short.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/circuit/05-battery-firmware.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Connect the 100 Ω test piece to CH0
parts:
  M1:
    type: device
    at: 2,2
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  R1: resistor 5,1.88 5,3.88 100
  G1: ground 5,3.88
wires:
  - M1.CH0 -| 5,1.88
notes:
  - text 5.5,3.5 blue: test piece (on SMA)
```

</details>

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/perfboard/05-battery-firmware.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Test piece on perfboard (100 Ω on an edge SMA)
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  R1: resistor e10 e7 100
wires:
  - a10 -- e10
  - e7 -- GND black
  - 09 -- b9 black
  - b9 -- GND black
```

</details>

Connect the cable from CH0 of the NanoVNA to the thread (SMA) of J1. Mount R1 (100 Ω, a single E24 value) standing from the center conductor to GND.
The current through the perfboard is a few mA or less, because the NanoVNA output is 0 dBm or below, within the limits of the perfboard (200 mA per hole).

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–30 MHz (a low range where the inductance of the resistor pins has no effect) |
| Points | 101 |
| Calibration | SOLT again at CH0 after the update (1-1) |
| Display | S11 Log Mag, S11 Smith chart |

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/vna/05-battery-firmware.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-30M 101
title: Fig. 3 100 Ω piece after update, −9.54 dB (SWR 2.00)
dut:
  - series R 100
  - short
traces:
  - S11 logmag
  - S11 smith
markers:
  - 10M
notes:
  - text 15M -25dB: flat at −9.54 dB over the range
```

</details>

- The reflection coefficient of 100 Ω is Γ (gamma) = (100 − 50) / (100 + 50) = 1/3. 20 log₁₀(1/3) = **−9.54 dB**,
  SWR = (1 + 1/3) / (1 − 1/3) = **2.00**
- On the Smith chart it stays at one point on the real axis between the center and the right edge (100 Ω)
- Measure the same test piece before the update as well and note it, to compare before and after

## Values to check

| Measure | Value | What it shows |
| --- | --- | --- |
| S11 Log Mag at 10 MHz | −9.54 dB (calculated value) | the instrument measures correctly after the update and recalibration |
| SWR at 10 MHz | 2.00 (calculated value) | the same thing as the Log Mag, said as SWR |
| Z at 10 MHz (Smith reading) | 100.0 Ω + j0.0 Ω (calculated value) | the resistor value itself can be read |
| change of S11 over 1–30 MHz | flat (calculated value) | a resistor with short pins stays a resistor up to 30 MHz |
| version in VERSION | the version you wrote | the update worked |

**If the SWR is far from 2.00, suspect the calibration first** (whether the update erased the slots,
whether the calibration range matches). The 100 Ω value itself can be checked with a multimeter
(the same way as the 50 Ω of the Load, 1-8).

## Verification with LTspice

In `sim/05-battery-firmware.cir`, the `dut:` model of the figure was put through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (100 Ω test piece) | 10 MHz | S11 / SWR | −9.54 dB / 2.00 | −9.54 dB / 2.00 | Agrees |
| same | 10 MHz | R + jX | 100.0 Ω + j0.0 Ω | 100.00 Ω + j0.00 Ω | Agrees |
| same | 1 MHz and 30 MHz | S11 | flat | −9.54 dB (both) | Agrees |

</details>

For the battery, 1 W ÷ 3.7 V ≈ 0.27 A and 1950 mAh ÷ 270 mA ≈ 7.2 hours, which agrees with "about 7 hours" in the text (arithmetic). The DFU procedure is outside the scope of SPICE.

## Sources

Original work. How to enter DFU and how to write the `dfu-util` command are from
[the README of NanoVNA-D (the DiSlord version)](https://github.com/DiSlord/NanoVNA-D).
The battery capacity and the operating power (USB 5 V 200 mA, charging up to 1 A) are from the shop specification
([the NanoVNA-H4 page of R&L Electronics](https://www.randl.com/index.php?main_page=product_info&products_id=75145)).
