---
book: nanovna
chapter: 7
id: 7-7
title: Loop antenna
tier: 100
source: 自作
board: —
device: H4
ja: dd79d70175c87fc9e5642ef08ad4725081471ace
---

# 7-7 Loop antenna

Measure an antenna made of wire bent into a single loop. **A loop whose circumference is about one wavelength (a full-wave loop)**
resonates like a dipole (7-2), but its feed-point impedance is high, **about 120 Ω**, and
when connected directly to 50 Ω coax the SWR does not drop below 2.4. Here you build a full-wave loop for 430 MHz
and match it to 50 Ω by inserting **a quarter-wave length of 75 Ω coax (Q-match)**.

## Equations checked in this experiment

| Equation | Meaning |
| --- | --- |
| **circumference ≈ 306 / f[MHz] [m]** (about 1.02 wavelengths) | rough guide to the resonant length of a full-wave loop. 71 cm at 430 MHz (17.8 cm per side for a square) |
| feed-point R ≈ **120 Ω** (rough guide) | the free-space value. It moves between about 100 and 130 Ω with the shape, the wire thickness and nearby objects |
| **Z<sub>in</sub> = Z<sub>0</sub>² / Z<sub>L</sub>** | impedance transformation of a quarter-wave line (the λ/4 transformer of 5-8, λ is lambda). With Z<sub>0</sub> = 75 Ω and Z<sub>L</sub> = 120 Ω it is 46.9 Ω |
| **l = (λ/4) × vf** | the actual length of the coax. 11.5 cm at 430 MHz with vf 0.66 |

The ideal Z<sub>0</sub> is √(50 × 120) = 77.5 Ω, and the 75 Ω coax you can get (the TV coax of 5-6) is
close to it.

**Difference from a small loop**: a loop whose circumference is much shorter than the wavelength (a 10 cm diameter used at 7 MHz, for example)
has a radiation resistance of less than 1 mΩ, and the NanoVNA sees it as **just an inductor** (about 0.29 µH for a 10 cm
diameter and 1 mm wire, calculated). For reception it is tuned with a variable capacitor (the same idea as the bar antenna of 7-5).
The full-wave loop of this exercise is a different thing, a relative of the dipole.

## Schematic

The loop is represented by the equivalent circuit of its feed point (series R-L-C), with the 75 Ω coax T1 inserted before it.
**For the direct connection, remove T1 and go from J1 straight to R1**. No board is used.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/07-loop-antenna.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Full-wave loop feed point (model) and 75 Ω coax
parts:
  J1: sma 2,2 mirror CH0
  T1: tline 4,2 6,2 75
  R1: resistor 7,2 9,2 120
  L1: inductor 9,2 11,2 360n
  C1: capacitor 11,2 13,2 0.381p
  G1: ground 2,3
  G2: ground 13,3
wires:
  - J1.1 -- 4,2
  - 6,2 -- 7,2
  - 13,2 -- 13,3
  - J1.2 -- 2,3
```

</details>

- R1 = 120 Ω is the radiation resistance; L1 and C1 are values that place the resonance at 430 MHz (an **equivalent circuit**.
  Q = 2π f L / R ≈ 8.1, with π (pi), was chosen to be about the same as a dipole)
- T1 is **11.5 cm** of 75 Ω, vf 0.66 coax (a quarter wavelength at 430 MHz × vf).
  The shield is GND at both ends (the shield of J1 and one side of the loop)

Rough guide to building it:

| Item | Value |
| --- | --- |
| Loop | a square of 1–2 mm diameter copper wire, 17.8 cm per side (71 cm around). Cut the middle of the bottom side to make the feed point |
| Q-match | 11.5 cm of 75 Ω coax (vf 0.66). The length runs from the tip of the SMA center pin to the root of the loop |
| Feed | calibrate at the NanoVNA port (even with the Q-match inserted, SOLT at the SMA before it) |

A loop is a balanced antenna, so if current flows on the coax shield and the SWR moves each time you measure, insert the balun of 7-8.

## Sweep settings

The instrument is the VNA. The figures of this book are drawn with the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

This exercise has no wiring diagram — it measures the loop antenna and the coax Q-match themselves, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 380 MHz–480 MHz (centered on the 430 MHz resonance, about 2.5 times the width at SWR 2) |
| Points | 101 (every 1 MHz) |
| Calibration | SOLT (at this range and number of points) |
| Display | S11 SWR, Smith chart |

**Radio waves are emitted**: when you sweep with an antenna connected, the NanoVNA output goes out directly as radio waves.
The upper limit for a very-low-power radio station that needs no license is 500 µV/m at a distance of 3 m (322 MHz or below) and 35 µV/m
(322 MHz–10 GHz) (Article 6 of the Enforcement Regulations for the Radio Act). Even an output below 1 mW (0-3) can exceed this when it
leaves an antenna, so **sweep only while measuring, and do not keep sweeping with the antenna connected**.

The **screen you should see** with the direct connection.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/07-loop-antenna-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 380M-480M 101
title: Fig. 2 Direct — resonant at 430 MHz, yet SWR 2.40 (120 Ω)
dut:
  - series R 120
  - series L 360n
  - series C 0.381p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 410.7M
  - 430M
  - 449.7M
```

</details>

The **screen you should see** with 11.5 cm of 75 Ω coax inserted (same settings as Fig. 2).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/07-loop-antenna-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 380M-480M 101
title: Fig. 3 With the 75 Ω Q-match — SWR 1.07 at 430 MHz
dut:
  - line 75 11.5cm vf 0.66
  - series R 120
  - series L 360n
  - series C 0.381p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 410.7M
  - 430M
  - 449.7M
notes:
  - band 410.7M 449.7M: width at SWR 2
```

</details>

- In Fig. 2, at resonance (430 MHz) the Smith chart point lands on the real axis at r = 2.4 (120 Ω). The SWR dip is 2.40, and
  **it does not drop below 2 anywhere**
- In Fig. 3 the same point moves near the center of the Smith chart (46.9 Ω). The width at SWR 2 or below is 410.7–449.7 MHz

## Values to check

Calculated values (the equivalent circuit and a lossless 75 Ω line).

| Frequency | Z, direct | SWR, direct | Z after the Q-match | SWR after the Q-match |
| --- | --- | --- | --- | --- |
| 410.7 MHz | 120 − j88.1 Ω | 3.85 | 29.3 + j17.5 Ω | 2.00 |
| 430 MHz | 120 + j1.2 Ω | 2.40 | 46.9 − j0.5 Ω | 1.07 |
| 449.7 MHz | 120 + j88.3 Ω | 3.86 | 29.3 − j17.5 Ω | 2.00 |

- The minimum SWR with the direct connection is **2.40** (= 120 / 50). Even with the resonance exactly right, the R of the loop is too high
- With the Q-match, the SWR at 430 MHz is **1.07** (75² / 120 = 46.9 Ω). The width at SWR 2 or below is about 39 MHz
  (9 % of 430 MHz). What sets the width is **the reactance of the loop itself** (it opens to ±88 Ω away from
  resonance), and the effect of the line length departing from a quarter wavelength is small (even with a frequency-independent
  ideal transformer (Z<sub>in</sub> = 75² / Z<sub>L</sub>) the width is 36.2 MHz, calculated)
- If the line length is off by 1 cm, the quarter-wave point shifts by about 35 MHz (396 MHz for 12.5 cm). **Before cutting, measure the length
  from the tip of the SMA center pin**. If the coax has loss, the SWR looks a little better than calculated (the topic of 7-24)

## Verification with LTspice

`sim/07-loop-antenna.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 410.7 MHz | SWR | 3.85 | 3.85 | Agrees |
| Fig. 2 | 430 MHz | SWR | 2.40 | 2.40 | Agrees |
| Fig. 2 | 449.7 MHz | SWR | 3.86 | 3.86 | Agrees |
| Fig. 3 | 410.7 MHz | SWR | 2.00 | 2.00 | Agrees |
| Fig. 3 | 430 MHz | SWR | 1.07 | 1.07 | Agrees |
| Fig. 3 | 449.7 MHz | SWR | 2.00 | 2.00 | Agrees |

</details>

All 6 points agree with the figure readings.

## Sources

Original work. The rough guide to the circumference of a full-wave loop (about 1.02 wavelengths), its feed-point R (about 100–130 Ω)
and the impedance transformation of a quarter-wave line are standard material found in antenna engineering textbooks.
The inductance of the small loop is from the approximation for a circular loop, L ≈ µ₀ r (ln(8r/a) − 2).
The upper limit of field strength for very-low-power radio stations (at a distance of 3 m, 500 µV/m at 322 MHz or below and 35 µV/m at 322 MHz–10 GHz) is from
[Article 6, paragraph 1, item 1 of the Enforcement Regulations for the Radio Act](https://laws.e-gov.go.jp/law/325M50080000014).
