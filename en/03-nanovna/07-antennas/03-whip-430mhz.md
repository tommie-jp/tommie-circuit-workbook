---
book: nanovna
chapter: 7
id: 7-3
title: Resonance of a whip (430 MHz)
tier: 50
source: 自作
board: —
device: H4
ja: e9760d7b46a8c35e41389aaaad0313740defe73d
---

# 7-3 Resonance of a whip (430 MHz)

Bring a quarter-wave whip (ground plane) for the 430 MHz band to resonance.
The idea is the same as for the dipole (7-2), but the feed-point impedance is low (about 36 Ω), and
because the wavelength is short, a small difference in the element length has a larger effect.

## Equations checked in this experiment

The resonant length of a quarter wave is **l ≈ 71.5 / f[MHz] [m]**. For 430 MHz that is about 16.6 cm.
The feed-point impedance of an ideal ground plane (radials at right angles to the feed point) is
**about 36 Ω** in theory, much lower than that of the dipole (70 Ω).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/03-whip-430mhz.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Whip feed point (series RLC equivalent circuit)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 36
  L1: inductor 6,2 8,2 80n
  C1: capacitor 8,2 10,2 1.75p
  G1: ground 2,3
  G2: ground 10,3
wires:
  - J1.1 -- 4,2
  - 10,2 -- 10,3
  - J1.2 -- 2,3
```

</details>

- R1 = 36 Ω is the radiation resistance. L1 and C1 are chosen so that the whip's own resonance is at 425 MHz (**a slightly
  too-long state**)

## Sweep settings

The instrument is the VNA. The figures of this book are drawn with the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

This exercise has no wiring diagram — it measures the antenna itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 400 MHz–460 MHz |
| Points | 121 |
| Calibration | SOLT |
| Display | S11 Smith chart, SWR |

**Radio waves are emitted**: when you sweep with an antenna connected, the output of the NanoVNA goes out as radio waves.
The limit for a very-low-power radio station that needs no license is 500 µV/m at a distance of 3 m (322 MHz or below) and 35 µV/m
(322 MHz–10 GHz) (Article 6 of the Enforcement Regulations for the Radio Act). Even an output below 1 mW (0-3) can exceed this once it leaves
an antenna, so **sweep only while measuring, and do not keep sweeping with the antenna connected**.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/03-whip-430mhz.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 400M-460M 121
title: Fig. 2 Slightly long whip — res. 425 MHz, +jX at 430 MHz
dut:
  - series R 36
  - series L 80n
  - series C 1.75p
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 425M
  - 430M
```

</details>

- The whip's own resonance (425 MHz) is on the real axis of the Smith chart (r = 0.72, 36 Ω). At 430 MHz the trace
  moves slightly to the +jX side (inductive) — still a little long
- The SWR is at its minimum of 1.39 at 425 MHz and 1.41 at 430 MHz. It changes faster than for the dipole
  (the wavelength is short, so the same difference in mm is a larger change in angle)

## Values to check

Calculated values. With R = 36 Ω fixed and L = 80 nH fixed, C is changed to see the difference in resonant frequency.

| State | Own resonance | Z at 430 MHz | SWR at 430 MHz |
| --- | --- | --- | --- |
| slightly long (as it is) | 425 MHz | 36 + j4.6 Ω | 1.41 |
| just right | 430 MHz | 36 + j0 Ω | 1.39 |
| slightly short | 435 MHz | 36 − j5.0 Ω | 1.42 (opposite sign) |

- The wavelength in the 430 MHz band is short, so **trimming by 1 mm moves the resonance by several MHz**.
  Cut a little at a time, more carefully than for the dipole (7-2, 144 MHz)
- Even with the resonance exactly on target, the SWR only drops to 1.39 (the difference between 36 Ω and 50 Ω).
  In practice the whip is often used as it is; to go further, use the L network matching of 7-4

## Verification with LTspice

`sim/03-whip-430mhz.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 425 MHz | SWR | 1.39 | 1.39 | Agrees |
| Fig. 2 | 430 MHz | SWR | 1.41 | 1.41 | Agrees |

</details>

All 2 points agree with the figure readings.

## Sources

Original work. The rough equation for the resonant length of a quarter-wave ground plane and the feed-point impedance of about 36 Ω are
standard values found in antenna engineering textbooks.
The field-strength limits for a very-low-power radio station (at a distance of 3 m, 500 µV/m at 322 MHz or below and 35 µV/m at 322 MHz–10 GHz) are
from [Article 6, Paragraph 1, Item 1 of the Enforcement Regulations for the Radio Act](https://laws.e-gov.go.jp/law/325M50080000014).
