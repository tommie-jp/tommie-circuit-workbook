---
book: nanovna
chapter: 7
id: 7-2
title: Tuning a dipole (144 MHz)
tier: 50
source: 自作
board: —
device: H4
ja: b0b636dc27b71821e926df3a4608e86ef904f57c
---

# 7-2 Tuning a dipole (144 MHz)

Tune a half-wave dipole to 144 MHz (the 2 m band). **If it is too long, its resonant frequency
shifts low, and at the target frequency it looks inductive (+jX).** Follow the actual tuning process of trimming
the elements to raise the resonant frequency.

## Equations checked in this experiment

The resonant length of a half-wave dipole in free space is **l ≈ 143 / f[MHz] [m]** (a rough estimate that ignores
the shortening factor). For 144 MHz that is about 0.5 m per side and about 1 m in total. At resonance the feed-point impedance is
**about 70 Ω** (the theoretical value in free space; it moves somewhat with the height above ground and the thickness of the conductor).

Away from resonance, an inductive or capacitive reactance is added. **The longer the elements, the lower
their own resonant frequency**, so measured at the target frequency (above their own resonance) the dipole
looks inductive (+jX).

## Schematic

The dipole is represented as the equivalent circuit of its feed point (series R-L-C). No board is used;
the coax goes directly to the antenna feed point.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/02-dipole-144mhz.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Dipole feed point (series RLC equivalent circuit)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 70
  L1: inductor 6,2 8,2 500n
  C1: capacitor 8,2 10,2 2.58p
  G1: ground 2,3
  G2: ground 10,3
wires:
  - J1.1 -- 4,2
  - 10,2 -- 10,3
  - J1.2 -- 2,3
```

</details>

- R1 = 70 Ω is the radiation resistance; L1 and C1 represent the error in the element length (their own resonant frequency)
- Here L1 and C1 are chosen so that the dipole's own resonance is at 140 MHz (**the too-long state**)

## Sweep settings

The instrument is the VNA. The figures of this book are drawn with the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

This exercise has no wiring diagram — it measures the antenna itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 130 MHz–160 MHz |
| Points | 151 |
| Calibration | SOLT (right at the antenna) |
| Display | S11 Smith chart, SWR |

**Radio waves are emitted**: when you sweep with an antenna connected, the output of the NanoVNA goes out as radio waves.
The limit for a very-low-power radio station that needs no license is 500 µV/m at a distance of 3 m (322 MHz or below) and 35 µV/m
(322 MHz–10 GHz) (Article 6 of the Enforcement Regulations for the Radio Act). Even an output below 1 mW (0-3) can exceed this once it leaves
an antenna, so **sweep only while measuring, and do not keep sweeping with the antenna connected**.

The **screen you should see** before trimming (own resonance at 140 MHz, the too-long state).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/02-dipole-144mhz.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 130M-160M 151
title: Fig. 2 Too-long dipole — resonant at 140 MHz, +jX at 144 MHz
dut:
  - series R 70
  - series L 500n
  - series C 2.58p
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 140M
  - 144M
```

</details>

- At its own resonance (140 MHz) the Smith trace is on the real axis (r = 1.4, pure resistance of 70 Ω). At 144 MHz it
  moves up off the real axis (+jX) — **inductive is the sign of "too long"**
- The SWR is at its minimum of 1.40 at 140 MHz (what remains of 70 Ω against 50 Ω), and 1.69 at 144 MHz

## Values to check

Calculated values. With R = 70 Ω fixed and L = 500 nH fixed, only C is changed to move the resonant frequency
(this corresponds to "trimming the elements raises the resonance").

| State | Own resonance | Z at 144 MHz | SWR at 144 MHz |
| --- | --- | --- | --- |
| too long (as it is) | 140 MHz | 70 + j24.0 Ω | 1.69 |
| trimmed a little | 142 MHz | 70 + j12.5 Ω | 1.49 |
| just right | 144 MHz | 70 + j0 Ω | 1.40 |
| trimmed too much | 148 MHz | 70 − j25.5 Ω | 1.72 (opposite sign) |

- **The more you cut, the higher the resonant frequency. Go too far and it turns capacitive (−jX)**, so
  always cut a little at a time while checking the SWR (or the sign of X) before each cut
- Even with the resonance exactly at 144 MHz, the SWR only drops to 1.40 —
  the difference between the dipole's natural impedance (about 70 Ω) and the 50 Ω system remains
  (to bring it fully to 1.00, use the L network matching of 7-4)

## Verification with LTspice

`sim/02-dipole-144mhz.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 140 MHz | SWR | 1.40 | 1.40 | Agrees |
| Fig. 2 | 144 MHz | SWR | 1.69 | 1.69 | Agrees |

</details>

All 2 points agree with the figure readings.

## Sources

Original work. The rough equation for the resonant length of a half-wave dipole and the feed-point impedance of about 70 Ω are
standard values found in antenna engineering textbooks.
The field-strength limits for a very-low-power radio station (at a distance of 3 m, 500 µV/m at 322 MHz or below and 35 µV/m at 322 MHz–10 GHz) are
from [Article 6, Paragraph 1, Item 1 of the Enforcement Regulations for the Radio Act](https://laws.e-gov.go.jp/law/325M50080000014).
