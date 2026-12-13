---
book: nanovna
chapter: 2
id: 2-8
title: Assigning the 4 traces (S11 / S21 × format)
tier: 100
source: 自作 (既定の割り当てとメニューの名前は NanoVNA-D (DiSlord 版) のファームウェア)
board: —
device: H4
ja: 1f7d27640348316940cdda023337c6dd033d3e56
---

# 2-8 Assigning the 4 traces (S11 / S21 × format)

The NanoVNA screen has **4 traces**. For each one you decide "which measurement (S11 or S21)
to draw, and in which format". Changing the assignment to suit what you measure, and turning off the traces you do not use,
makes the screen easier to read. Try changing the assignment between a filter (2 ports) and an antenna (1 port).

## Traces and CHANNEL

| Word on the screen | Meaning |
| --- | --- |
| S11 (REFL) | the reflection that leaves CH0 and comes back to CH0 |
| S21 (THRU) | what leaves CH0, passes through the DUT and reaches CH1 |
| FORMAT | the format (LOGMAG, PHASE, SMITH, SWR, R, X, POLAR, LINEAR and so on; 2-1, 2-6) |

The default assignment (when the settings are reset):

| Trace | Color | CHANNEL | FORMAT |
| --- | --- | --- | --- |
| 1 | yellow | S11 (REFL) | LOGMAG |
| 2 | light blue | S21 (THRU) | LOGMAG |
| 3 | green | S11 (REFL) | SMITH |
| 4 | purple | S21 (THRU) | PHASE |

## How to change them

| # | Action | Content |
| --- | --- | --- |
| 1 | Choose a trace with DISPLAY → TRACE | the chosen trace is the target of the actions below. Pressing it again turns it off (display on/off) |
| 2 | Choose the format with DISPLAY → FORMAT S11 (REFL) or FORMAT S21 (THRU) | the CHANNEL of the chosen side and the format are set together |
| 3 | Switch between S11 (REFL) and S21 (THRU) with DISPLAY → CHANNEL | swaps S11 and S21 keeping the format (only for formats both have) |
| 4 | Adjust the scale and reference position with DISPLAY → SCALE | so that the change you want to see fills at least half of the grid |
| 5 | CONFIG → SAVE CONFIG, or save to a slot together with the calibration (1-6) | the assignment remains after power-off |

**Each format can draw only certain S parameters.** SWR, R (RESISTANCE), X (REACTANCE) and |Z| are
reflection (S11) only formats and are not in the FORMAT S21 (THRU) menu. SMITH can be shown for S21 too, but
a Smith chart of S21 draws the transmission coefficient and is read differently, so this textbook uses it only for S11.

## Schematic

The filter example is the same third-order LC low-pass as 2-2 (68 pF, 180 nH, 68 pF).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/circuit/08-four-traces.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Third-order LC low-pass between CH0 and CH1
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 4,4 68p
  L1: inductor 5,2 7,2 180n
  C2: capacitor 8,2 8,4 68p
  J2: sma 10,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 8,4
  G4: ground 10,3
wires:
  - J1.1 -- 4,2 -- 5,2
  - 7,2 -- 8,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 10,3
```

</details>

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/perfboard/08-four-traces.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Third-order LC low-pass on perfboard (two edge SMA)
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  C1: capacitor c10 c7 68p
  L1: inductor e10 i10 180n
  C2: capacitor m10 m7 68p
  J2: sma/female-edge x10 y9
wires:
  - a10 -- c10
  - c10 -- e10
  - i10 -- m10
  - m10 -- x10
  - c7 -- GND black
  - c7 -- m7 black
  - m7 -- o7 black
  - o7 -- o9 black
  - o9 -- y9 black
  - 09 -- b9 black
  - b9 -- GND black
```

</details>

Connect the CH0 cable to J1 and the CH1 cable to J2. C1 and C2 (68 pF) stand from the center conductor to GND. L1 (180 nH) lies across between C1 and C2.
The NanoVNA output is 0 dBm or less, so the current through the perfboard is a few mA or less, within the range of the perfboard (200 mA per hole).

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Fig. 3 (filter) | Fig. 4 (antenna) |
| --- | --- | --- |
| Range | 1 MHz–200 MHz | 100 MHz–180 MHz |
| Points | 201 | 161 |
| Calibration | SOLT (both S11 and S21) | SOL (only S11 is used, so no Thru is needed) |
| Traces | the default 4 as they are | 1 = S11 SWR, 2 = S11 X, 3 and 4 off |

**For a filter (2 ports) the default 4 traces are useful as they are.** Transmission (S21 LOGMAG),
reflection (S11 LOGMAG), matching (S11 SMITH) and phase (S21 PHASE) are all on one screen.
This figure draws all 4 in one picture to show the assignment of the 4 traces itself.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/08-four-traces-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-200M 201
title: Fig. 3 An LC low-pass on the default 4 traces
dut:
  - shunt C 68p
  - series L 180n
  - shunt C 68p
traces:
  - S11 logmag
  - S21 logmag
  - S11 smith
  - S21 phase
markers:
  - 30M
  - 69M
  - 150M
notes:
  - text 72M -40dB: At marker 2 both about −3 dB
```

</details>

- Traces with the same unit (S11 LOGMAG on trace 1 and S21 LOGMAG on trace 2) overlap in one frame.
  The unit draws all 4 overlaid on one grid, and the scale is set per trace with SCALE
- The colors follow the order written (yellow, light blue, green, purple), the same as traces 1–4 on the unit

**For an antenna (1 port) the S21 traces mean nothing** (nothing is connected to CH1).
Assign 2 traces to S11 SWR and X and turn off the other 2. The antenna is the same series-resonant
equivalent circuit as 2-1 (R 35 Ω, L 220 nH, C 6.2 pF, end shorted).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/08-four-traces-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100M-180M 161
title: Fig. 4 For an antenna, narrow to S11 SWR and X
dut:
  - series R 35
  - series L 220n
  - series C 6.2p
  - short
traces:
  - S11 swr
  - S11 x
markers:
  - 136M
notes:
  - text 124M 6: SWR dip and X = 0 at the same frequency
```

</details>

- The SWR dip (1.43) and the zero crossing of X (−0.8 Ω) come at the same 136 MHz. **Read the resonant frequency from X
  and how good the match is from SWR** (7-1)
- If the S21 traces are left on, only the noise of CH1 moves around the screen, adding things to read

## Example assignments by use

| What is measured | Trace 1 | Trace 2 | Trace 3 | Trace 4 |
| --- | --- | --- | --- | --- |
| filters, attenuators (Chapter 6) | S11 LOGMAG | S21 LOGMAG | S11 SMITH | S21 PHASE (default as it is) |
| antennas (Chapter 7) | S11 SWR | S11 X | S11 SMITH | off |
| part values (Chapter 4) | S11 R | S11 X | S11 SMITH | off |
| cables (Chapter 5) | S11 LINEAR with TDR (2-7) | S21 LOGMAG | off | off |

## Values to check

Fig. 3 (LC low-pass, calculated values). S21 and S11 LOGMAG are the same values as in the table of 2-2.

| Marker | Frequency | S11 LOGMAG | S21 LOGMAG | S11 (Smith) | S21 PHASE |
| --- | --- | --- | --- | --- | --- |
| 1 | 30 MHz | −15.91 dB | −0.11 dB | 37.7 Ω − j6.9 Ω | −56.10° |
| 2 | 69 MHz | −3.00 dB | −3.02 dB | 26.5 Ω − j69.0 Ω | −156.75° |
| 3 | 150 MHz | −0.02 dB | −24.05 dB | 0.1 Ω − j17.3 Ω | 128.26° |

Fig. 4 (equivalent circuit of the antenna, calculated values).

| Marker | Frequency | SWR | X |
| --- | --- | --- | --- |
| 1 | 136 MHz | 1.43 | −0.8 Ω |

## Verification with LTspice

`sim/08-four-traces.cir` puts the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; a one-port `dut:` ends in a short or an open; the default series resistance LTspice gives a coil is fixed at 1 µΩ). This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 30 MHz | S11 / S21 / Smith / S21 phase | −15.91 dB / −0.11 dB / 37.7 Ω − j6.9 Ω / −56.10° | −15.91 dB / −0.11 dB / 37.72 Ω − j6.92 Ω / −56.1° | Agrees |
| Fig. 3 | 69 MHz | same | −3.00 dB / −3.02 dB / 26.5 Ω − j69.0 Ω / −156.75° | −3.00 dB / −3.02 dB / 26.49 Ω − j69.02 Ω / −156.7° | Agrees |
| Fig. 3 | 150 MHz | same | −0.02 dB / −24.05 dB / 0.1 Ω − j17.3 Ω / 128.26° | −0.02 dB / −24.05 dB / 0.06 Ω − j17.34 Ω / 128.3° | Agrees |
| Fig. 4 | 136 MHz | SWR / X | 1.43 / −0.8 Ω | 1.43 / −0.76 Ω | Agrees |

</details>

## Sources

Original work. The default assignment and the menu names are those of the
[NanoVNA-D (DiSlord version)](https://github.com/DiSlord/NanoVNA-D) firmware.
