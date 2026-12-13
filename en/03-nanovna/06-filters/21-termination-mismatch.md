---
book: nanovna
chapter: 6
id: 6-21
title: How Input and Output Matching (Other Than 50 Ω) Distorts a Filter
tier: 200
source: 自作
board: PF
device: H4
ja: a0d1767b6e8f7a3e1ebdb028b7c5bf88129b3b36
---

# 6-21 How Input and Output Matching (Other Than 50 Ω) Distorts a Filter

The values of an LC filter are calculated on the assumption that **a set resistance (here 50 Ω) is connected at its input and output**.
If the output impedance of the previous stage or the input impedance of the next stage is not 50 Ω,
the same filter parts give a different shape. Add resistors at both ends of the 5th-order Chebyshev (0.5 dB) low-pass of 6-5,
make what the filter sees **101 Ω** and **25.2 Ω**, and compare the shapes of S21.

The ceramic filter of 6-12 added resistors to connect a 330 Ω part to a 50 Ω VNA.
This exercise is the reverse: it looks at **what happens when a filter designed for 50 Ω is used at something other than 50 Ω**.

## Equations checked in this experiment

The VNA ports are 50 Ω. Adding resistors in front of them changes the impedance the filter sees.

| Set | Resistors added | What the filter sees | DC S21 (set by the resistors) |
| --- | --- | --- | --- |
| A | none (R1 and R2 are 0 Ω) | 50 Ω | 0 dB |
| B | 51 Ω in series (R1, R2) | 50 + 51 = **101 Ω** | 20 log(100 / 202) = −6.11 dB |
| C | 51 Ω in parallel (R3, R4) | 50 ∥ 51 = **25.2 Ω** | −5.94 dB |

The loss of the resistors does not depend on frequency. So for B and C, reading **the difference from the DC value**
gives the shape of the filter itself terminated in 101 Ω and 25.2 Ω.

How far the load is from 50 Ω is expressed by the reflection coefficient Γ (gamma): for 101 Ω,
Γ = (101 − 50) / (101 + 50) = 0.34; for 25.2 Ω, −0.33. A 0.5 dB Chebyshev already reflects with |Γ| of about 0.33
in its passband (S11 of −9.8 dB), so this reflection and the load's reflection go back and forth, adding and cancelling,
and **the ripple in the passband grows**.
As a rough guide, each end gives 20 log((1 + 0.34 × 0.33) / (1 − 0.34 × 0.33)) ≈ ±1 dB,
and both ends together give 2–4 dB between peak and valley.

## Parts

Four resistor positions are added at both ends of the filter of 6-5 and 6-11.

| Part | Value | Note |
| --- | --- | --- |
| C1 and C3 | 180 pF | same as 6-5 (CH characteristic) |
| C2 | 270 pF | same |
| L1 and L2 | 330 nH | same (axial) |
| R1 and R2 | 51 Ω (set B) / 0 Ω (sets A and C) | 1/4 W metal film. Replace 0 Ω with tinned wire |
| R3 and R4 | 51 Ω (inserted for set C only) | same. Not inserted for A and B |
| J1 and J2 | edge SMA | same as 6-11 |

The E24 value 51 Ω is used. Not being exactly 50 Ω does no harm, because the difference is read from the DC S21.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/21-termination-mismatch.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Chebyshev, end resistors R1, R2 series, R3, R4 shunt
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 3,2 5,2 51
  R3: resistor 6,2 6,4 51
  C1: capacitor 8,2 8,4 180p
  L1: inductor 9,2 11,2 330n
  C2: capacitor 12,2 12,4 270p
  L2: inductor 13,2 15,2 330n
  C3: capacitor 16,2 16,4 180p
  R4: resistor 18,2 18,4 51
  R2: resistor 19,2 21,2 51
  J2: sma 23,2 CH1
  G1: ground 2,3
  G2: ground 6,4
  G3: ground 8,4
  G4: ground 12,4
  G5: ground 16,4
  G6: ground 18,4
  G7: ground 23,3
wires:
  - J1.1 -- 3,2
  - 5,2 -- 6,2 -- 8,2 -- 9,2
  - 11,2 -- 12,2 -- 13,2
  - 15,2 -- 16,2 -- 18,2 -- 19,2
  - 21,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 23,3
notes:
  - text 12,5.5 center: Set B uses 51 Ω R1, R2, set C 51 Ω R3, R4 (rest 0 Ω or out)
```

</details>

- The figure draws every position. What is inserted for each set is as in the "Parts" table
- R3 and R4 go on the side nearer the SMA. The filter then sees "the 50 Ω VNA in parallel with 51 Ω"

## Wiring diagram

The board of 6-11 is extended by 7 columns, with positions for R1 and R3 and for R4 and R2 added at the ends. Seen from the component side.
R1 and R2 are swapped, so leave their pins long.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/21-termination-mismatch.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 33x10
  slots: on
title: Fig. 2 On a perfboard (with places for R1 to R4)
parts:
  J1: sma/female-edge e1 f0
  R1: resistor e2 e5 51
  R3: resistor e7 h7 51
  C1: capacitor f9 g9 180p
  L1: inductor e11 e15 330n
  C2: capacitor f17 g17 270p
  L2: inductor e19 e23 330n
  C3: capacitor f25 g25 180p
  R4: resistor e27 h27 51
  R2: resistor e29 e32 51
  J2: sma/female-edge e33 f34
wires:
  - e1 -- e2
  - e5 -- e7
  - e7 -- e9
  - e9 -- f9
  - e9 -- e11
  - e15 -- e17
  - e17 -- f17
  - e17 -- e19
  - e23 -- e25
  - e25 -- f25
  - e25 -- e27
  - e27 -- e29
  - e32 -- e33
  - f0 -- f2 black
  - f2 -- h2 black
  - h2 -- h7 black
  - h7 -- h9 black
  - h9 -- g9 black
  - h9 -- h17 black
  - h17 -- g17 black
  - h17 -- h25 black
  - h25 -- g25 black
  - h25 -- h27 black
  - h27 -- h32 black
  - f34 -- f32 black
  - f32 -- h32 black
```

</details>

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures it with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–50 MHz (same as 6-5 and 6-11) |
| Points | 301 |
| Calibration | SOLT, at the ends of the CH0 and CH1 cables (before the SMA of the board). The resistors are not included in the calibration |
| Display | S21 and S11 Log Mag |

All three screens use the same sweep and markers (1, 10.4, 28 and 35 MHz). 1 MHz is the reference in place of DC,
10.4 MHz is the valley of set B and 28 MHz is the valley of set C. Set A (the same shape as Fig. 3 of 6-11).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/21-termination-mismatch-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-50M 301
title: Fig. 3 Set A (50 Ω ends) — passband ripple 0.48 dB
dut:
  - shunt C 180p
  - series L 330n
  - shunt C 270p
  - series L 330n
  - shunt C 180p
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 1M
  - 10.4M
  - 28M
  - 35M
```

</details>

Set B (terminated in 101 Ω).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/21-termination-mismatch-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-50M 301
title: Fig. 4 Set B (101 Ω ends) — a valley 3.9 dB below DC
dut:
  - series R 51
  - shunt C 180p
  - series L 330n
  - shunt C 270p
  - series L 330n
  - shunt C 180p
  - series R 51
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 1M
  - 10.4M
  - 28M
  - 35M
```

</details>

Set C (terminated in 25.2 Ω).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/21-termination-mismatch-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-50M 301
title: Fig. 5 Set C (25.2 Ω) — shoulder sags, −3 dB at 29.2 MHz
dut:
  - shunt R 51
  - shunt C 180p
  - series L 330n
  - shunt C 270p
  - series L 330n
  - shunt C 180p
  - shunt R 51
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 1M
  - 10.4M
  - 28M
  - 35M
```

</details>

## Values to check

Calculated values (lossless LC and ideal resistors). Marker readings (S21 / S11).

| Marker | Set A (Fig. 3) | Set B (Fig. 4) | Set C (Fig. 5) |
| --- | --- | --- | --- |
| 1 (1 MHz) | −0.01 / −24.86 dB | −6.24 / −6.13 dB | −5.94 / −6.14 dB |
| 2 (10.4 MHz) | −0.46 / −9.95 dB | **−10.02** / −17.30 dB | −6.43 / −9.50 dB |
| 3 (28 MHz) | −0.01 / −25.56 dB | −8.16 / −12.72 dB | **−7.36** / −11.87 dB |
| 4 (35 MHz) | −10.45 / −0.41 dB | −18.12 / −6.62 dB | −18.39 / −7.23 dB |

Converted to the difference from the DC value (calculated values):

| Item | Set A (50 Ω) | Set B (101 Ω) | Set C (25.2 Ω) |
| --- | --- | --- | --- |
| DC S21 | 0 dB | −6.11 dB | −5.94 dB |
| Valley in the passband (difference from DC) | −0.48 dB (9.2 MHz) | **−3.92 dB** (10.45 MHz) | **−1.42 dB** (28 MHz) |
| Frequency where it last crosses −3 dB | 31.6 MHz | 32.3 MHz | 29.2 MHz |
| 35 MHz (difference from DC) | −10.45 dB | −12.01 dB | −12.46 dB |

- **When the load doubles (101 Ω), the 0.5 dB ripple widens to 3.9 dB**.
  "0.5 dB Chebyshev" is a name that holds only when terminated in 50 Ω
- **When the load is halved (25.2 Ω), the valley moves to the shoulder of the band (28 MHz)**, and the cutoff drops from 31.6 to 29.2 MHz.
  The same ratio of mismatch breaks the shape differently depending on whether it is higher or lower
- The attenuation in the stopband (35 MHz) only gets 1.5–2 dB deeper; it is the **passband** whose shape breaks
- S11 looks worse in sets B and C by the amount of the resistors (−6 dB at 1 MHz), and how well the filter is matched
  cannot be read from this screen. Read the difference of S21 from DC

What it shows:

- When a filter goes after a stage that is not 50 Ω (a transistor collector, a mixer output, an antenna),
  **redesign it for that resistance**, or put a matching network (the L network of 7-4) or a transformer in between
- To measure a filter designed for something other than 50 Ω on a VNA, match it with resistors as in 6-12, or convert the measured
  S-parameters by calculation to another reference impedance (scikit-rf in Chapter 10 does this).
  Set B, matched with series resistors, shows the shape in a 101 Ω system as it is, at the cost of 6 dB of loss

## Verification with LTspice

`sim/21-termination-mismatch.cir` runs the `dut:` model of the figures through an LTspice AC analysis (50 Ω source and 50 Ω termination; the default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 MHz | S21 / S11 | −0.01 dB / −24.86 dB | −0.01 dB / −24.86 dB | Agrees |
| Fig. 3 | 10.4 MHz | S21 / S11 | −0.46 dB / −9.95 dB | −0.46 dB / −9.95 dB | Agrees |
| Fig. 3 | 28 MHz | S21 / S11 | −0.01 dB / −25.56 dB | −0.01 dB / −25.56 dB | Agrees |
| Fig. 3 | 35 MHz | S21 / S11 | −10.45 dB / −0.41 dB | −10.45 dB / −0.41 dB | Agrees |
| Fig. 4 | 1 MHz | S21 / S11 | −6.24 dB / −6.13 dB | −6.24 dB / −6.13 dB | Agrees |
| Fig. 4 | 10.4 MHz | S21 / S11 | −10.02 dB / −17.30 dB | −10.02 dB / −17.30 dB | Agrees |
| Fig. 4 | 28 MHz | S21 / S11 | −8.16 dB / −12.72 dB | −8.16 dB / −12.72 dB | Agrees |
| Fig. 4 | 35 MHz | S21 / S11 | −18.12 dB / −6.62 dB | −18.12 dB / −6.62 dB | Agrees |
| Fig. 5 | 1 MHz | S21 / S11 | −5.94 dB / −6.14 dB | −5.94 dB / −6.14 dB | Agrees |
| Fig. 5 | 10.4 MHz | S21 / S11 | −6.43 dB / −9.50 dB | −6.43 dB / −9.50 dB | Agrees |
| Fig. 5 | 28 MHz | S21 / S11 | −7.36 dB / −11.87 dB | −7.36 dB / −11.87 dB | Agrees |
| Fig. 5 | 35 MHz | S21 / S11 | −18.39 dB / −7.23 dB | −18.39 dB / −7.23 dB | Agrees |

</details>

All 12 points agree with the figure readings.
The table of differences from DC (valley, −3 dB, 35 MHz) was read from the same model calculated every 1 kHz (arithmetic).

## Sources

Original work. The values of the 5th-order Chebyshev (0.5 dB) are from 6-5. The design assumption that both ends are terminated in the same resistance is from
[standard filter design tables](https://en.wikipedia.org/wiki/Prototype_filter).
