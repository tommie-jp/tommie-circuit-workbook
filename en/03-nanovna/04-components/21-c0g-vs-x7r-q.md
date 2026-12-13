---
book: nanovna
chapter: 4
id: 4-21
title: Capacitor Q and the dielectric (C0G vs X7R)
tier: 200
source: 自作
board: PF
device: H4
ja: cca277daa8f44a3a0e67b3078d9e5d978cac7aad
---

# 4-21 Capacitor Q and the dielectric (C0G vs X7R)

Two multilayer ceramic capacitors of the same 1000 pF (102) have very different losses depending on whether the dielectric is **C0G**
(temperature compensating, also called NP0) or **X7R** (high permittivity). The loss is given as the dissipation factor (DF, tan δ (delta)), and the
Q of the capacitor is its inverse, 1 / DF. Typical datasheet values are DF 0.1 % or less (Q 1000 or more) for C0G and DF 2.5 % or less (Q 40 or more) for X7R.

The X (reactance) of 1000 pF at 5 MHz is 31.6 Ω. The loss part (ESR) is about 0.03 Ω for C0G and 0.8 Ω for X7R, and
on the R scale of S11 both lie on 0 and cannot be told apart. So, as in 4-19, **resonance brings R out**.
Put the capacitor in series with a 1 µH coil, take the pair from the perfboard parallel fixture (3-2) to GND, and compare the depth of the dip at 5 MHz.

## Equations checked in this experiment

- Resonance f0 = 1 / (2π√(L·C)) (π, pi) = 1 / (2π√(1 µH·1000 pF)) = 5.033 MHz
- At resonance the Z of the branch = R (the sum of the coil's R and the capacitor's ESR). S21 = R / (R + 25), and conversely R = 25·\|S21\| / (1 − \|S21\|)
- ESR of the capacitor = DF / (2πf0·C) = DF × 31.6 Ω. Q = 1 / DF

**Read the difference**: the coil's R (about 0.63 Ω) is larger than that of either capacitor, and it is not known exactly.
Measure C0G and X7R swapped on the same coil, and take the **difference** in R as the difference between the ESR of X7R and C0G. The ESR of C0G is small, so the difference is almost the ESR of X7R.

| Part (model, rough guide) | Value | Loss | R at 5.033 MHz |
| --- | --- | --- | --- |
| L1 coil | 1 µH | Q 50 (assumption) | 0.632 Ω |
| C1 (C0G) | 1000 pF | DF 0.1 % (Q 1000) | 0.032 Ω |
| C1 (X7R) | 1000 pF | DF 2.5 % (Q 40) | 0.791 Ω |

The DF values are rough guides that apply the upper limit specified at 1 kHz to 5 MHz. The DF of a real part changes with frequency, voltage and temperature.
The coil's Q of 50 is also a rough guide for a small axial coil (it can be measured in 4-4).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/21-c0g-vs-x7r-q.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Coil and capacitor in series, parallel fixture to GND
parts:
  J1: sma 2,2 mirror CH0
  J2: sma 8,2 CH1
  L1: inductor 5,2.75 5,3.75 1u
  C1: capacitor 5,3.75 5,4.75 1000p
  G1: ground 2,3
  G2: ground 8,3
  G3: ground 5,5.25
wires:
  - J1.1 -- 5,2 -- J2.1
  - 5,2 -- 5,2.75
  - 5,4.75 -- 5,5.25
  - J1.2 -- 2,3
  - J2.2 -- 8,3
```

</details>

- C1 is swapped between C0G and X7R. L1 stays in place (to read the difference)
- Not drawn in the figure: the R of L1 and the ESR of C1. In the screen model they are written together in the ESR field

## Wiring diagram

In the parallel fixture of 3-2, put L1 and C1 in series in place of R1.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/21-c0g-vs-x7r-q.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 L1 and C1 in series in the perfboard parallel fixture
points:
  GND: b4
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  L1: inductor/axial h10 h7 1u
  C1: capacitor/ceramic k7 k4 1000p
wires:
  - a10 -- h10
  - h10 -- x10
  - h7 -- k7 yellow
  - 09 -- b9 black
  - b9 -- GND black
  - GND -- k4 black
  - k4 -- o4 black
  - o4 -- o9 black
  - o9 -- y9 black
```

</details>

- Row 10 runs straight from J1 (CH0) to J2 (CH1), and L1 goes down from h10. One yellow wire joins L1 and C1
- C1 is swapped, so solder it with about 5 mm of wire left so it is easy to remove. Keep the two wire ends the same length
  (at 5 MHz the few nH of the wires are negligible next to 1 µH)

## Parts

| Part | Value | Note |
| --- | --- | --- |
| L1 | 1 µH, small axial coil | E12 |
| C1 (first) | 1000 pF (102), C0G, leaded multilayer ceramic | E12 |
| C1 (second) | 1000 pF (102), X7R, leaded multilayer ceramic | E12. The capacitance tolerance is often ±10 % |
| J1, J2 | edge-mount SMA (female) | 2 |
| Board | 5×7 cm perfboard | the fixture of 3-2 |

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures it with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 2 MHz–8 MHz |
| Points | 401 |
| Calibration | SOLT, at the cable ends (just before they plug into the fixture's SMA connectors) |
| Display | Log Mag of S21 |

- The value is read at the one point at the bottom of the dip, so sweep again ±0.5 MHz around the dip with 101 points and read the lowest point
- In a low-frequency shunt measurement, current that flows through the cable shields between the GND of CH0 and CH1 can make the dip look shallower.
  Pass the CH1 cable through a ferrite core, compare, and check that the dip depth does not change (rough guide)

The screen you should see with C0G (ideal model, R = 0.664 Ω).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/21-c0g-vs-x7r-q-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 2M-8M 401
title: Fig. 3 C0G — −31.7 dB at 5.033 MHz (R = 0.66 Ω)
dut:
  - shunt C 1000p esr 0.664 esl 1u
traces:
  - S21 logmag
markers:
  - 5.033M
```

</details>

The screen after swapping to X7R (R = 1.423 Ω).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/21-c0g-vs-x7r-q-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 2M-8M 401
title: Fig. 4 X7R — the dip is only −25.4 dB (R = 1.42 Ω)
dut:
  - shunt C 1000p esr 1.423 esl 1u
traces:
  - S21 logmag
markers:
  - 5.033M
```

</details>

## Values to check

Calculated values (models in the table above).

| C1 | S21 dip (5.033 MHz) | R (from the dip) | ESR of C1 (from the difference) | Q of C1 |
| --- | --- | --- | --- | --- |
| C0G | −31.74 dB | 0.664 Ω | (reference, assumed 0.032 Ω) | 1000 |
| X7R | −25.38 dB | 1.423 Ω | 1.423 − 0.664 + 0.032 = 0.791 Ω | 40 |

What it shows:

- **The dip depths differ by 6.4 dB.** The ESR of X7R is larger than the coil's R and makes the dip shallower. Get R from each measured dip, take the difference, and you have the ESR of X7R
- The ESR of C0G (0.03 Ω) cannot be read with this method (it is buried in the coil's 0.63 Ω). To measure the Q of C0G, use a high-Q coil (air core or
  a toroid of T material, 4-14), and estimate the coil's R first with another capacitor
- **Used in a resonant circuit, X7R caps the Q at 40.** This is why C0G is used for the capacitors of filters, oscillator circuits and tuned circuits.
  Use X7R where the loss actually helps, as in decoupling (4-8), or where the capacitance need not be accurate
- Besides its ±10 % spread, the capacitance of X7R moves a lot with DC voltage and temperature. If the measured f0 is off from 5.033 MHz,
  work the capacitance back with C = 1 / ((2πf0)²·L) (find L first from the f0 with C0G)
- The DF measured with a 1 kHz LCR meter and the DF measured with a VNA at 5 MHz are not necessarily the same. The 0.791 Ω here is an estimate from the specified upper limit, and
  the purpose of the exercise is to measure the real value and compare

## Verification with LTspice

`sim/21-c0g-vs-x7r-q.cir` runs the `dut:` model of each figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination.
The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (C0G) | 5.033 MHz | S21 | −31.74 dB | −31.74 dB | Agrees |
| Fig. 4 (X7R) | 5.033 MHz | S21 | −25.38 dB | −25.38 dB | Agrees |

</details>

Both points agree. f0, ESR = DF × 31.6 Ω and the equation for working R back from the dip were checked by arithmetic.

## Sources

Original work. The DF values use the common specifications of multilayer ceramics (0.1 % or less for C0G, 2.5 % or less for X7R) as rough guides.

See also: [Ceramic capacitor (Wikipedia)](https://en.wikipedia.org/wiki/Ceramic_capacitor), [Dissipation factor (Wikipedia)](https://en.wikipedia.org/wiki/Dissipation_factor), [Q factor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Q値)
