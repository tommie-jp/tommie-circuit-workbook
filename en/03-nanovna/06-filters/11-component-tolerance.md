---
book: nanovna
chapter: 6
id: 6-11
title: Effect of Component Tolerance
tier: 100
source: 自作
board: PF
device: H4
ja: 00fe49840ffa95b10edabb9d8e4a597711a276a2
---

# 6-11 Effect of Component Tolerance

Part values have a **tolerance**. A J capacitor is ±5 % and a K inductor is ±10 %.
Assume that not one part has exactly its design value. Taking the 5th-order Chebyshev
(0.5 dB) low-pass built in 6-5 as the example, calculate how much S21 and
S11 change when the parts drift to the edges of their tolerance, and check it on the real board.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures instead).

## Equations checked in this experiment

The frequency of an LC filter is set by **1/√(LC)**. When every L and C drifts
in the same direction, the cutoff **moves as a whole**: with C at +5 % and L at +10 %, it moves by
1/√(1.05 × 1.10) = 0.93 times. When the parts drift **in mixed directions**, on the other hand,
the cutoff hardly moves, but **the passband ripple and S11 (the match) break down**.

Parts (same as 6-5; the tolerances are assumptions):

| Part | Design value | Tolerance |
| --- | --- | --- |
| C1, C3 | 180 pF | ±5 % (J, ceramic CH characteristic) |
| C2 | 270 pF | ±5 % (J) |
| L1, L2 | 330 nH | ±10 % (K, axial with color code) |

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/11-component-tolerance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 5th-order Chebyshev 0.5 dB low-pass (same as 6-5)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 4,4 180p
  L1: inductor 5,2 7,2 330n
  C2: capacitor 8,2 8,4 270p
  L2: inductor 9,2 11,2 330n
  C3: capacitor 12,2 12,4 180p
  J2: sma 14,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 8,4
  G4: ground 12,4
  G5: ground 14,3
wires:
  - J1.1 -- 4,2 -- 5,2
  - 7,2 -- 8,2 -- 9,2
  - 11,2 -- 12,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 14,3
```

</details>

## Wiring diagram

The same perfboard as 6-5, seen from the component side. Because parts are swapped in and out for comparison,
**leave the pins of the Cs and Ls long when soldering so they are easy to swap** (the frequency is not high, so
a few mm of pin length makes no difference).

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/11-component-tolerance.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 26x10
  slots: on
title: Fig. 2 Building it on perfboard (same as 6-5)
parts:
  J1: sma/female-edge e1 f0
  C1: capacitor e3 f3 180p
  L1: inductor e5 e9 330n
  C2: capacitor e11 f11 270p
  L2: inductor e13 e17 330n
  C3: capacitor e19 f19 180p
  J2: sma/female-edge e26 f27
wires:
  - e1 -- e3
  - e3 -- e5
  - e9 -- e11
  - e11 -- e13
  - e17 -- e19
  - e19 -- e26
  - f0 -- f2 black
  - f2 -- h2 black
  - h2 -- h3 black
  - h3 -- f3 black
  - h3 -- h11 black
  - h11 -- f11 black
  - h11 -- h19 black
  - h19 -- f19 black
  - h19 -- h25 black
  - f27 -- f25 black
  - f25 -- h25 black
```

</details>

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 1 MHz–50 MHz (same as 6-5) |
| Points | 301 |
| Calibration | SOLT |
| Display | Log Mag of S21 and S11 |

All three screens use the same sweep and markers (10, 24.8, 28 and 35 MHz); only
the part values change. 24.8 MHz is where the passband of Fig. 5 drops the most. First, the design values (Fig. 4 of 6-5 with S11 added).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/11-component-tolerance-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-50M 301
title: Fig. 3 Design — −10.4 dB at 35 MHz, in-band S11 ≤ −9.8 dB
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
  - 10M
  - 24.8M
  - 28M
  - 35M
```

</details>

When every part drifts to the high edge (C +5 %, L +10 %):

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/11-component-tolerance-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-50M 301
title: Fig. 4 All high (C +5 %, L +10 %) — same shape, lower cutoff
dut:
  - shunt C 189p
  - series L 363n
  - shunt C 283.5p
  - series L 363n
  - shunt C 189p
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 10M
  - 24.8M
  - 28M
  - 35M
```

</details>

When the parts drift in mixed directions: of the 32 combinations of edges, the one that
spoils the passband the most (C1 and C3 +5 %, L1 +10 %, C2 −5 %, L2 −10 %).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/11-component-tolerance-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-50M 301
title: Fig. 5 Worst mixed drift — 1.1 dB ripple, S11 up to −6.5 dB
dut:
  - shunt C 189p
  - series L 363n
  - shunt C 256.5p
  - series L 297n
  - shunt C 189p
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 10M
  - 24.8M
  - 28M
  - 35M
```

</details>

## Values to check

Calculated values (lossless).

Marker readings (S21 / S11):

| Marker | Design values (Fig. 3) | All high (Fig. 4) | Mixed, worst (Fig. 5) |
| --- | --- | --- | --- |
| 1 (10 MHz) | −0.47 / −9.85 dB | −0.39 / −10.67 dB | −0.45 / −10.04 dB |
| 2 (24.8 MHz) | −0.45 / −10.07 dB | −0.19 / −13.79 dB | **−1.11 / −6.48 dB** |
| 3 (28 MHz) | −0.01 / −25.56 dB | **−0.84 / −7.53 dB** | −0.57 / −9.10 dB |
| 4 (35 MHz) | −10.45 / −0.41 dB | **−15.59** / −0.12 dB | −9.82 / −0.48 dB |

Values over the whole passband (1–28 MHz) and the −3 dB frequency (calculated values):

| Item | Design values | All high | Mixed, worst |
| --- | --- | --- | --- |
| −3 dB frequency | 31.6 MHz | 29.3 MHz | 32.0 MHz |
| Minimum passband S21 | −0.48 dB (9.2 MHz) | −0.84 dB (28 MHz) | **−1.11 dB** (24.8 MHz) |
| Maximum passband S11 | −9.8 dB | −7.5 dB | **−6.5 dB** |

Calculating 1000 times with the parts spread uniformly within their tolerance (calculated values):

| Item | 5 % set | Median | 95 % set |
| --- | --- | --- | --- |
| −3 dB frequency | 30.3 MHz | 31.6 MHz | 32.9 MHz |
| Minimum passband S21 | −0.74 dB | −0.55 dB | −0.43 dB |
| Maximum passband S11 | −10.3 dB | −9.3 dB | −8.0 dB |
| S21 at 35 MHz | −13.1 dB | −10.3 dB | −7.4 dB |

What it shows:

- **The cutoff moves by about ±4 %** (90 % of the 1000 runs fall within 30.3–32.9 MHz). The steeper
  the filter's cutoff, the more the stopband attenuation changes for the same drift (−7 to −13 dB at 35 MHz)
- **Drift in the same direction keeps the shape; mixed drift breaks it**. Fig. 4 is just Fig. 3
  shifted to the left, but in Fig. 5 the ripple and S11 get worse
- The remedy is to measure and select the parts one by one before building. Read the capacitors with the method of 4-2 and the inductors with that of 4-4,
  and **pair parts of the same value (C1 with C3, L1 with L2) with ones that are close to each other**.
  Just matching the parts in symmetric positions makes a breakdown like Fig. 5 unlikely
- When you repeat measurements, look at S11 as well as S21. The passband S11 is the yardstick
  most sensitive to part drift

## Verification with LTspice

`sim/11-component-tolerance.cir` puts the `dut:` model of the figure through an LTspice AC analysis (50 Ω source and 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 10 MHz | S21 / S11 | −0.47 dB / −9.85 dB | −0.47 dB / −9.85 dB | Agrees |
| Fig. 3 | 24.8 MHz | S21 / S11 | −0.45 dB / −10.07 dB | −0.45 dB / −10.07 dB | Agrees |
| Fig. 3 | 28 MHz | S21 / S11 | −0.01 dB / −25.56 dB | −0.01 dB / −25.56 dB | Agrees |
| Fig. 3 | 35 MHz | S21 / S11 | −10.45 dB / −0.41 dB | −10.45 dB / −0.41 dB | Agrees |
| Fig. 4 | 10 MHz | S21 / S11 | −0.39 dB / −10.67 dB | −0.39 dB / −10.67 dB | Agrees |
| Fig. 4 | 24.8 MHz | S21 / S11 | −0.19 dB / −13.79 dB | −0.19 dB / −13.79 dB | Agrees |
| Fig. 4 | 28 MHz | S21 / S11 | −0.84 dB / −7.53 dB | −0.84 dB / −7.53 dB | Agrees |
| Fig. 4 | 35 MHz | S21 / S11 | −15.59 dB / −0.12 dB | −15.59 dB / −0.12 dB | Agrees |
| Fig. 5 | 10 MHz | S21 / S11 | −0.45 dB / −10.04 dB | −0.45 dB / −10.04 dB | Agrees |
| Fig. 5 | 24.8 MHz | S21 / S11 | −1.11 dB / −6.48 dB | −1.11 dB / −6.48 dB | Agrees |
| Fig. 5 | 28 MHz | S21 / S11 | −0.57 dB / −9.10 dB | −0.57 dB / −9.10 dB | Agrees |
| Fig. 5 | 35 MHz | S21 / S11 | −9.82 dB / −0.48 dB | −9.82 dB / −0.48 dB | Agrees |

</details>

All 12 points agree with the figure readings.

The −3 dB frequency, the minimum passband S21, the maximum S11 and the S21 at 35 MHz in the tables were read again by sweeping the same 5th-order ladder as the figure's `dut:` finely over 1–50 MHz, and all agree with the text (design values 31.6 MHz, −0.48 dB, −9.8 dB; all high 29.3 MHz, −0.84 dB, −7.5 dB; worst set 32.0 MHz, −1.11 dB, −6.5 dB).
The 1000-run spread was recounted not with LTspice's .step but with a matrix calculation (uniform distributions, ±5 % for C and ±10 % for L). The −3 dB frequency is 30.4 / 31.6 / 32.9 MHz, the minimum S21 is −0.75 / −0.55 / −0.43 dB, the maximum S11 is −10.3 / −9.2 / −8.0 dB, and the S21 at 35 MHz is −13.1 / −10.4 / −7.5 dB (5 % / median / 95 %).
The random draws move these by about 0.1 dB, so they agree with the values in the text.

## Sources

Original work. The g values of the 5th-order Chebyshev (0.5 dB) come from [standard filter design tables](https://en.wikipedia.org/wiki/Prototype_filter).
