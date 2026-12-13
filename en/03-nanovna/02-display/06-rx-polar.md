---
book: nanovna
chapter: 2
id: 2-6
title: R + jX and the polar display
tier: 100
source: 自作
board: —
device: H4
ja: 92030a8ecdb51222adee74f60f52a76d0700c627
---

# 2-6 R + jX and the polar display

What the NanoVNA measures is one complex number, the reflection coefficient Γ (gamma, S11), and the screen formats are
just **different ways of showing it** (2-1). The two most used when examining parts are **R + jX**, which converts Γ
to an impedance, and the **polar display** (POLAR), which draws Γ as it is, by magnitude and angle.
Read the same points in both ways on a one-port DUT made of R, L and C in series.

## Equations

Z = R + jX = 50 × (1 + Γ) / (1 − Γ), and conversely Γ = (Z − 50) / (Z + 50)

| Reading | What it represents | Screen format |
| --- | --- | --- |
| R | the resistive component (the part that turns into heat) | S11 R (RESISTANCE) |
| X | the reactance. **Positive means inductive (the L side), negative means capacitive (the C side)** | S11 X (REACTANCE) |
| \|Γ\| ∠θ (θ is theta) | the size (0–1) and angle of the reflection | S11 POLAR |
| Smith | the Γ plane with R and X scales laid over it | S11 SMITH |

Once X is known, it can be converted to **the L or C that gives the same X** at that frequency (the equivalent L or C).

- If X > 0, L = X / (2πf (π is pi))
- If X < 0, C = 1 / (2πf × |X|)

In a series resonant circuit, these equivalent values change with frequency (they are not the values of the parts themselves).

## Schematic

The DUT is 22 Ω, 100 nH and 100 pF connected in series at the end of the SMA, with the far end taken to GND
(resonance 50.33 MHz).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/circuit/06-rx-polar.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 R, L, C in series at the end of CH0 (one port)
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

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/perfboard/06-rx-polar.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Series RLC on perfboard (after the edge SMA)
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

Connect the CH0 cable of the NanoVNA to J1. R1 (22 Ω), L1 (100 nH) and C1 (100 pF) go in series from the center conductor to GND.
L1 is a 100 nH chip or a small leaded part (cut its pins short). The NanoVNA output is 0 dBm or less, so the current through the perfboard is a few mA or less, within the range of the perfboard (200 mA per hole).

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 25 MHz–125 MHz |
| Points | 101 (every 1 MHz) |
| Calibration | Open / Short / Load at the end of the CH0 cable (1-1) |
| Display | Fig. 3 shows S11 R and X; Fig. 4 shows S11 polar and Smith |

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/06-rx-polar-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 25M-125M 101
title: Fig. 3 R stays 22 Ω, X goes − to + (0 at 50.33 MHz)
dut:
  - series R 22
  - series L 100n
  - series C 100p
  - short
traces:
  - S11 r
  - S11 x
markers:
  - 30M
  - 50.33M
  - 100M
```

</details>

Look at the same DUT, with the same sweep and markers, in the polar display and on the Smith chart.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/06-rx-polar-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 25M-125M 101
title: Fig. 4 Polar and Smith — 0.389∠180° at resonance
dut:
  - series R 22
  - series L 100n
  - series C 100p
  - short
traces:
  - S11 polar
  - S11 smith
markers:
  - 30M
  - 50.33M
  - 100M
```

</details>

- **R is 22 Ω at every frequency** (R in Fig. 3 is flat). The series L and C do not change R
- **X is −34.2 Ω (capacitive) at 30 MHz, 0 at 50.33 MHz and +46.9 Ω (inductive) at 100 MHz**,
  exactly the form X = 2πfL − 1 / (2πfC)
- In the polar display the point turns clockwise inside the circle. The resonance point has magnitude 0.389 and angle 180°
  (on the real axis to the left). Γ = (22 − 50) / (22 + 50) = −0.389, and **a negative real number has angle 180°**
- The Smith chart is the same row of points as the polar display with circles of the R and X scales laid over it. Marker 2 is where the
  R = 22 Ω circle meets the real axis (22.0 Ω + j0.0 Ω)

## Values to check

| Marker | Frequency | R + jX | Polar \|Γ\| ∠θ | Equivalent L or C |
| --- | --- | --- | --- | --- |
| 1 | 30 MHz | 22.0 Ω − j34.2 Ω | 0.555 ∠ −103.9° | C = 155.1 pF |
| 2 | 50.33 MHz | 22.0 Ω + j0.0 Ω | 0.389 ∠ 180° | (resonance: L and C cancel each other) |
| 3 | 100 MHz | 22.0 Ω + j46.9 Ω | 0.636 ∠ 87.7° | L = 74.7 nH |

(Calculated values. The equivalent L and C are calculated from X with the equations above.)

- The equivalent C at marker 1 (155.1 pF) is larger than C1 (100 pF). The +18.8 Ω of L1 cancels part of the
  reactance, so the capacitive X looks smaller (C looks larger)
- The equivalent L at marker 3 (74.7 nH) is smaller than L1 (100 nH). This time the −15.9 Ω of C1 cancels
- **To read the value of one part, read it at a frequency where the other parts have little effect** (the SRF and
  Q of a coil are in 4-4, capacitors in 4-2)

## Verification with LTspice

`sim/06-rx-polar.cir` puts the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; a one-port `dut:` ends in a short or an open; the default series resistance LTspice gives a coil is fixed at 1 µΩ). This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Marker | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| 1 | 30 MHz | R + jX | 22.0 Ω − j34.2 Ω | 22.00 Ω − j34.20 Ω | Agrees |
| 1 | 30 MHz | \|Γ\| ∠θ | 0.555 ∠ −103.9° | −5.12 dB (0.555), −103.9° | Agrees |
| 2 | 50.33 MHz | R + jX | 22.0 Ω + j0.0 Ω | 22.00 Ω + j0.00 Ω | Agrees |
| 2 | 50.33 MHz | \|Γ\| ∠θ | 0.389 ∠ 180° | −8.20 dB (0.389), 180.0° | Agrees |
| 3 | 100 MHz | R + jX | 22.0 Ω + j46.9 Ω | 22.00 Ω + j46.92 Ω | Agrees |
| 3 | 100 MHz | \|Γ\| ∠θ | 0.636 ∠ 87.7° | −3.93 dB (0.636), 87.7° | Agrees |

</details>

The equivalent L and C (C at 30 MHz = 1 / (2π × 30 MHz × 34.2 Ω) = 155.1 pF, L at 100 MHz = 46.9 Ω ÷ (2π × 100 MHz) = 74.7 nH) also agree by arithmetic.

## Sources

Original work.

See also: [Smith chart (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/スミスチャート), [S-parameters (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Sパラメータ)
