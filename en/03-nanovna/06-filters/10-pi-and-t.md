---
book: nanovna
chapter: 6
id: 6-10
title: π Type and T Type
tier: 100
source: 自作
board: PF
device: H4
ja: ae56ed325b0ec5132d577d7818d8688bcac84d12
---

# 6-10 π Type and T Type

A 3-element low-pass can be built two ways: the **π (pi) type** (C-L-C) with capacitors at both ends, and the
**T type** (L-C-L) with coils at both ends. Built from the same Butterworth equations,
their S21 (how the signal passes) is almost the same. The difference is **the impedance seen from the input
in the stopband** — the π type looks low (the capacitor drops it to ground), the T type looks high (the coil
blocks it). Build both as 3rd order with a 30 MHz cutoff and compare them with S21 and the Smith chart.

This exercise looks at S-parameters, so the AD3 and oscilloscope figures are not used (vna figures instead).

## Equations checked in this experiment

The g values of a 3rd-order Butterworth are g1 = g3 = 1, g2 = 2 (as in 6-2). With f_c = 30 MHz and R = 50 Ω,
**C = g / (2π f_c R)** and **L = g R / (2π f_c)** (the same equations as 6-1).

| Type | End elements (g = 1) | Middle element (g = 2) |
| --- | --- | --- |
| π type (C-L-C) | C = 106.1 pF → **100 pF** (E12) | L = 530.5 nH → **560 nH** (E12) |
| T type (L-C-L) | L = 265.3 nH → **270 nH** (E12) | C = 212.2 pF → **220 pF** (E12) |

With the rounded values the −3 dB point is 29.4 MHz for the π type and 29.1 MHz for the T type (calculated values).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/10-pi-and-t-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Pi type (C-L-C)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 4,4 100p
  L1: inductor 5,2 7,2 560n
  C2: capacitor 8,2 8,4 100p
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

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/10-pi-and-t-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 T type (L-C-L)
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 3,2 5,2 270n
  C1: capacitor 6,2 6,4 220p
  L2: inductor 7,2 9,2 270n
  J2: sma 10,2 CH1
  G1: ground 2,3
  G2: ground 6,4
  G3: ground 10,3
wires:
  - J1.1 -- 3,2
  - 5,2 -- 6,2 -- 7,2
  - 9,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 10,3
```

</details>

- The π type has 1 coil and 2 capacitors; the T type has 2 coils and 1 capacitor.
  Coils cost more and have more loss, so **for the same response the π type is chosen more often**

## Wiring diagram

Both are built on perfboards of the same size, with 2 edge SMA connectors (built like 6-1). Seen from the component side.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/10-pi-and-t-1.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 3 The π type built on perfboard
parts:
  J1: sma/female-edge a10 09
  C1: capacitor c10 c9 100p
  L1: inductor e10 i10 560n
  C2: capacitor k10 k9 100p
  J2: sma/female-edge x10 y9
wires:
  - a10 -- c10
  - c10 -- e10
  - i10 -- k10
  - k10 -- x10
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- c7 black
  - c7 -- c9 black
  - c7 -- k7 black
  - k7 -- k9 black
  - k7 -- m7 black
  - y9 -- m9 black
  - m9 -- m7 black
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/10-pi-and-t-2.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 4 The T type built on perfboard
parts:
  J1: sma/female-edge a10 09
  L1: inductor b10 f10 270n
  C1: capacitor g10 g8 220p
  L2: inductor h10 l10 270n
  J2: sma/female-edge x10 y9
wires:
  - a10 -- b10
  - f10 -- g10
  - g10 -- h10
  - l10 -- x10
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- g7 black
  - g7 -- g8 black
  - g7 -- m7 black
  - y9 -- m9 black
  - m9 -- m7 black
```

</details>

- Row 10 is the signal path and row 7 is the GND strip. In both, the lower pin of each capacitor drops to row 7
- The coils are axial parts (color coded). Both 560 nH and 270 nH are E12 values you can buy

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 1 MHz–100 MHz |
| Points | 199 (every 0.5 MHz) |
| Calibration | SOLT (Thru connects the 2 cables directly) |
| Display | S21 Log Mag and S11 Smith |

Use the same sweep and markers in both figures. The markers are the passband (10 MHz),
the cutoff (30 MHz) and the stopband (60 MHz and 100 MHz). The **expected screen** of the π type.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/10-pi-and-t-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-100M 199
title: Fig. 5 π type — stopband Smith lower left (low capacitive Z)
dut:
  - shunt C 100p
  - series L 560n
  - shunt C 100p
traces:
  - S21 logmag
  - S11 smith
markers:
  - 10M
  - 30M
  - 60M
  - 100M
```

</details>

The T type.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/10-pi-and-t-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-100M 199
title: Fig. 6 T — S21 as π, Smith upper right (high inductive Z)
dut:
  - series L 270n
  - shunt C 220p
  - series L 270n
traces:
  - S21 logmag
  - S11 smith
markers:
  - 10M
  - 30M
  - 60M
  - 100M
```

</details>

## Values to check

Calculated values (lossless).

| Frequency | π type S21 | T type S21 | π type input Z | T type input Z |
| --- | --- | --- | --- | --- |
| 10 MHz | −0.02 dB | −0.01 dB | 54.4 + j6.1 Ω | 47.0 − j3.3 Ω |
| 30 MHz | −3.23 dB | −3.41 dB | 51.0 − j106.2 Ω | 9.0 + j21.9 Ω |
| 60 MHz | −17.83 dB | −18.78 dB | 0.3 − j30.8 Ω | 0.7 + j88.5 Ω |
| 100 MHz | −30.91 dB | −32.01 dB | 0.0 − j16.7 Ω | 0.1 + j162.1 Ω |

- **S21 differs by less than 1 dB**. In the passband and above the cutoff alike, a π and a T
  of the same design pass the signal almost the same way
- The input Z is opposite in the stopband. The π type approaches 0 Ω as the frequency rises
  (toward the left end of the Smith chart), and the T type grows (toward the right end). Both reflect the signal back, but
  **the way they reflect (closer to a short or closer to an open) differs**

What it shows:

- Choose the type by **how it looks to the preceding stage in the stopband**. For example, in the harmonic filter at a
  transmitter's output (6-17), the π type is often used: it returns the harmonics to the transistor's output at a low Z
  close to a short. Conversely, some circuits choose the T type, which blocks the harmonics so they do not flow
- A filter that works by reflection (an LC ladder) **returns the stopband power to the input**, whatever its type.
  If the preceding stage dislikes reflections, insert an absorptive filter or
  an attenuator (3-5)
- As for the number and values of parts, the π has 2 Cs and the T has 2 Ls. You may choose whichever is easier to build
  from the parts you have

## Verification with LTspice

`sim/10-pi-and-t.cir` runs the `dut:` model of the figure through an LTspice AC analysis (50 Ω source and 50 Ω termination; the default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 5 | 10 MHz | S21 | −0.02 dB | −0.02 dB | Agrees |
| Fig. 5 | 30 MHz | S21 | −3.23 dB | −3.23 dB | Agrees |
| Fig. 5 | 60 MHz | S21 | −17.83 dB | −17.83 dB | Agrees |
| Fig. 5 | 100 MHz | S21 | −30.91 dB | −30.91 dB | Agrees |
| Fig. 6 | 10 MHz | S21 | −0.01 dB | −0.01 dB | Agrees |
| Fig. 6 | 30 MHz | S21 | −3.41 dB | −3.41 dB | Agrees |
| Fig. 6 | 60 MHz | S21 | −18.78 dB | −18.78 dB | Agrees |
| Fig. 6 | 100 MHz | S21 | −32.01 dB | −32.01 dB | Agrees |

</details>

All 8 points agree with the figure readings.

## Sources

Original work. The g values of the 3rd-order Butterworth come from [standard filter design tables](https://en.wikipedia.org/wiki/Prototype_filter).
