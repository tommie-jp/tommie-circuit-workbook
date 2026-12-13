---
book: nanovna
chapter: 6
id: 6-5
title: Design and Measurement — Butterworth vs Chebyshev
tier: 50
source: 自作
board: PF
device: H4
ja: 55e6c50864e4e571732c152bd219d8d44907286d
---

# 6-5 Design and Measurement — Butterworth vs Chebyshev

Even with the same 5th order and the same 30 MHz cutoff, the **type** of filter changes the shape of the passband and of the cutoff.
Butterworth (maximally flat) has a flat passband but a gentle cutoff;
Chebyshev (equal ripple) allows a **slight ripple** in the passband in exchange for a steep cutoff.
Here a Chebyshev (0.5 dB ripple) is actually built, and the Butterworth is compared by calculation only.

## Equations checked in this experiment

The normalized constants of a 5th-order Chebyshev (0.5 dB ripple) are
g1 = g5 = 1.7058, g2 = g4 = 1.2296, g3 = 2.5409.
The Butterworth (the same idea as 6-1 and 6-4) has g1 = g5 = 0.618, g2 = g4 = 1.618, g3 = 2.000.

The equations for C and L are the same as in 6-1 (**C = g/(2π (π is pi) f_c R)**, **L = g R/(2π f_c)**).
Calculated values at f_c = 30 MHz, R = 50 Ω, and the values rounded to the E12 series:

| Type | C1 = C5 | L2 = L4 | C3 |
| --- | --- | --- | --- |
| Butterworth (calculated → rounded) | 65.6 pF → 68 pF | 429.2 nH → 390 nH | 212.2 pF → 220 pF |
| Chebyshev 0.5 dB (calculated → rounded) | 181.0 pF → 180 pF | 326.2 nH → 330 nH | 269.6 pF → 270 pF |

The Butterworth L was rounded to 390 nH of E12, not to 430 nH (E24). Because L is 10 % smaller,
the −3 dB point is 31.3 MHz, a little above the design value of 30 MHz (calculated value).

## Schematic

**The one to build is the Chebyshev**. The Butterworth is a reference for comparison (calculation only).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/05-design-vs-measured-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 5th-order Chebyshev 0.5 dB low-pass (to build)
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

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/05-design-vs-measured-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 5th-order Butterworth low-pass (calculated only)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 4,4 68p
  L1: inductor 5,2 7,2 390n
  C2: capacitor 8,2 8,4 220p
  L2: inductor 9,2 11,2 390n
  C3: capacitor 12,2 12,4 68p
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

- The shape of the circuit (5th-order π type) is the same. **Only the ratios of the values differ**. In the Chebyshev the C at both ends
  is large and differs little from the middle C (which is why the reflection ripples in the passband)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/05-design-vs-measured.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 26x10
  slots: on
title: Fig. 3 Built on perfboard (Chebyshev)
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

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–50 MHz |
| Points | 301 |
| Calibration | SOLT |
| Display | S21 Log Mag |

The **expected screen** of the Chebyshev (the one to build).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/05-design-vs-measured-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-50M 301
title: Fig. 4 Chebyshev 0.5 dB — −10.5 dB at 35 MHz, shade ≤30 MHz
dut:
  - shunt C 180p
  - series L 330n
  - shunt C 270p
  - series L 330n
  - shunt C 180p
traces:
  - S21 logmag
markers:
  - 10M
  - 28M
  - 30M
  - 35M
notes:
  - band 1M 30M
```

</details>

The **calculated-only screen** of the Butterworth (reference).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/05-design-vs-measured-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-50M 301
title: Fig. 5 Butterworth (calc) — −6.0 dB at 35 MHz, shade ≤30 MHz
dut:
  - shunt C 68p
  - series L 390n
  - shunt C 220p
  - series L 390n
  - shunt C 68p
traces:
  - S21 logmag
markers:
  - 10M
  - 28M
  - 30M
  - 35M
notes:
  - band 1M 30M
```

</details>

- The Chebyshev shows a **ripple of a little under 0.5 dB** in the passband (around 1–28 MHz)
  (−0.47 dB and −0.01 dB at markers 1 and 2. The rounding shifts the ripple valleys a little)
- At 35 MHz the Chebyshev is at −10.5 dB, the Butterworth at −6.0 dB. **With the same 5th order,
  the Chebyshev has the steeper cutoff**

## Values to check

Calculated values.

| Frequency | Butterworth S21 | Chebyshev S21 |
| --- | --- | --- |
| 10 MHz | −0.02 dB | −0.47 dB (ripple valley) |
| 20 MHz | −0.12 dB | −0.13 dB |
| 28 MHz | −1.29 dB | −0.01 dB (ripple peak) |
| 30 MHz (design cutoff) | −2.20 dB | −0.68 dB |
| 35 MHz | −6.01 dB | −10.45 dB |
| 40 MHz | −11.00 dB | −19.72 dB |
| 50 MHz | −20.64 dB | −32.76 dB |

- In the middle of the passband (28 MHz) the Chebyshev **comes back up to −0.01 dB** — this is the ripple peak
- Above 30 MHz the Chebyshev falls faster. **Allowing ripple makes the cutoff steeper by that much**:
  this is the design idea of the Chebyshev
- Comparing the measurement (Chebyshev) with the calculation (Butterworth) shows that with the same order and the same cutoff,
  the response changes only because the ratios of the part values differ

## Verification with LTspice

`sim/05-design-vs-measured.cir` runs the `dut:` models of the figures through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice puts on a coil is fixed at 1 µΩ).
This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 4 | 10 MHz | S21 | −0.47 dB | −0.47 dB | Agrees |
| Fig. 4 | 28 MHz | S21 | −0.01 dB | −0.01 dB | Agrees |
| Fig. 4 | 30 MHz | S21 | −0.68 dB | −0.68 dB | Agrees |
| Fig. 4 | 35 MHz | S21 | −10.45 dB | −10.45 dB | Agrees |
| Fig. 5 | 10 MHz | S21 | −0.02 dB | −0.02 dB | Agrees |
| Fig. 5 | 28 MHz | S21 | −1.29 dB | −1.29 dB | Agrees |
| Fig. 5 | 30 MHz | S21 | −2.20 dB | −2.20 dB | Agrees |
| Fig. 5 | 35 MHz | S21 | −6.01 dB | −6.01 dB | Agrees |

</details>

All 8 points agree with the figure readings.

## Sources

Original work. The g values of the 5th-order Butterworth and Chebyshev (0.5 dB) come from [standard filter design tables](https://en.wikipedia.org/wiki/Prototype_filter).
