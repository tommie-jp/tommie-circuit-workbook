---
book: nanovna
chapter: 6
id: 6-1
title: LC Low-Pass (7th Order)
tier: 50
source: 自作
board: PF
device: H4
ja: 76ca14089c90a8953ccf3570b26f70b0d1a0a367
---

# 6-1 LC Low-Pass (7th Order)

A low-pass filter made only of coils and capacitors. The higher the order, the steeper the cutoff,
but the more parts it needs. Here a 7th-order Butterworth (maximally flat) response is built from real values
of the E12/E24 series, aiming at a cutoff frequency of 30 MHz.

## Equations checked in this experiment

The values of a 7th-order Butterworth LC ladder (π (pi) type, a shunt capacitor at each end) come from
the normalized constants g (g1 = g7 = 0.445, g2 = g6 = 1.247, g3 = g5 = 1.802, g4 = 2.000):

**C = g / (2π f_c R)**, **L = g R / (2π f_c)** (R = 50 Ω)

Calculated values (before rounding): C1 = C7 = 47.2 pF, L2 = L6 = 330.8 nH,
C3 = C5 = 191.2 pF, L4 = 530.5 nH. Rounded to the E12/E24 series they become
C1 = C7 = 47 pF, L2 = L6 = 330 nH, C3 = C5 = 200 pF, L4 = 560 nH.
200 pF is not in E12, so it is made from **two 100 pF in parallel**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/01-lc-lowpass.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 7th-order LC low-pass (C-L-C-L-C-L-C)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 4,4 47p
  L1: inductor 5,2 7,2 330n
  C2: capacitor 8,2 8,4 200p
  L2: inductor 9,2 11,2 560n
  C3: capacitor 12,2 12,4 200p
  L3: inductor 13,2 15,2 330n
  C4: capacitor 16,2 16,4 47p
  J2: sma 18,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 8,4
  G4: ground 12,4
  G5: ground 16,4
  G6: ground 18,3
wires:
  - J1.1 -- 4,2 -- 5,2
  - 7,2 -- 8,2 -- 9,2
  - 11,2 -- 12,2 -- 13,2
  - 15,2 -- 16,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 18,3
```

</details>

- A π type with a shunt capacitor (shunt C) at each end. The series elements are coils
- The subscripts in the equations are the g numbers (C1, L2, …, C7), not the part numbers of the figure. In the figure the 47 pF
  C1 and C4 are at the ends, the 200 pF (two 100 pF in parallel) C2 and C3 are inside, and the 330 nH L1 and L3 and
  the 560 nH L2 are in series. Because the order is odd, the elements at both ends are of the same kind (capacitors)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/01-lc-lowpass.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 34x10
  slots: on
title: Fig. 2 Built on perfboard (2 edge SMA connectors)
parts:
  J1: sma/female-edge e1 f0
  C1: capacitor e3 f3 47p
  L1: inductor e5 e9 330n
  C2a: capacitor e10 f10 100p
  C2b: capacitor e12 f12 100p
  L2: inductor e13 e18 560n
  C3a: capacitor e19 f19 100p
  C3b: capacitor e21 f21 100p
  L3: inductor e22 e26 330n
  C4: capacitor e28 f28 47p
  J2: sma/female-edge e34 f35
wires:
  - e1 -- e3
  - e3 -- e5
  - e9 -- e10
  - e10 -- e12
  - e12 -- e13
  - e18 -- e19
  - e19 -- e21
  - e21 -- e22
  - e26 -- e28
  - e28 -- e34
  - f0 -- f2 black
  - f2 -- h2 black
  - h2 -- h3 black
  - h3 -- f3 black
  - h3 -- h10 black
  - h10 -- f10 black
  - h10 -- h12 black
  - h12 -- f12 black
  - h12 -- h19 black
  - h19 -- f19 black
  - h19 -- h21 black
  - h21 -- f21 black
  - h21 -- h28 black
  - h28 -- f28 black
  - h28 -- h33 black
  - f35 -- f33 black
  - f33 -- h33 black
```

</details>

- Row e is the signal path. The lower pins (row f) of the six capacitors go down to the GND bus in row h
- C2 and C3 of the schematic (200 pF) are each two 100 pF in parallel (C2a and C2b, C3a and C3b)
- The coils are axial parts (`inductor`). 330 nH and 560 nH can be bought as ordinary color-coded inductors.
  Axial parts of these values (e.g. Bourns 78FR33K and 78FR56K) have a Q test frequency of 25 MHz and a minimum SRF of 335 MHz and 245 MHz,
  so they suit a 30 MHz filter. The operating frequency is at most 1/8 of the SRF, so the rise in value is at most 2 %. There is no advantage in SMD
  (a 330 nH chip has a higher SRF but an equal or lower Q, and does not fit a perfboard). The part shape for each band is in
  the table "Part shapes and frequency ranges" in ["Usable range of each board" in the circuits book](../../01-circuits/rules.md#usable-range-of-each-board-limits-used-in-this-textbook)
- To raise Q, hand-wind on a T37-2 (iron powder #2, A<sub>L</sub> 4.0 nH/turn². 4-14): 9 turns give 324 nH, 12 turns give 576 nH.
  In the fence write `T37-2 9t` for an `inductor/toroid`. The passband loss falls to about 1/3 (see "Comparison with parasitics included" below)
- Leaded ceramic 47 pF and 100 pF capacitors, even taking the ESL of the leads and body as about 5.6 nH (2 nH from 4-2 + 3.6 nH for two holes from 4-7),
  have an SRF of about 310 MHz and 210 MHz, which does not affect the passband

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–100 MHz |
| Points | 201 |
| Calibration | SOLT (Thru connects the two cables directly) |
| Display | S21 Log Mag, S11 Log Mag |

The **expected screen**, calculated with the rounded values (47p/330n/200p/560n).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/01-lc-lowpass.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-100M 201
title: Fig. 3 7th-order low-pass (E12/E24) — −3 dB at 28.4 MHz
dut:
  - shunt C 47p
  - series L 330n
  - shunt C 200p
  - series L 560n
  - shunt C 200p
  - series L 330n
  - shunt C 47p
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 20M
  - 28.4M
  - 40M
  - 100M
notes:
  - band 1M 28.4M
```

</details>

- Because the parts were rounded to the E12/E24 series, the actual cutoff (−3 dB) is **about 28.4 MHz**,
  a little below the design value of 30 MHz (calculated value)
- At marker 4 (100 MHz) it drops to −74 dB. The steepness is the proof of the order

## Values to check

Calculated values (ideal lumped elements, lossless coils).

| Frequency | S21 (calculated) | What it shows |
| --- | --- | --- |
| 1 MHz | about 0 dB | passband |
| 20 MHz | −0.06 dB | still almost flat |
| 28.4 MHz | −3.0 dB | actual cutoff (below 30 MHz because of the rounded values) |
| 40 MHz | −19.6 dB | steep fall (7th order) |
| 100 MHz | −74.4 dB | stopband. In a measurement it levels off because of coupling between the coils, the stray capacitance of the board and the SRF of the parts (4-2, 4-4) (on a perfboard −50 to −60 dB is a rough guide) |

In a measurement the passband S21 is not exactly 0 dB, because the Q of the coils is finite
(a small insertion loss appears, checked in 6-4). With axial parts of Q 40–50 it is about 0.5 dB, and the cutoff drops by 1–1.5 MHz
(the calculated values in "Comparison with parasitics included" below).

## Verification with LTspice

`sim/01-lc-lowpass.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice puts on a coil is fixed at 1 µΩ).
This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 20 MHz | S21 / S11 | −0.06 dB / −18.76 dB | −0.06 dB / −18.76 dB | Agrees |
| Fig. 3 | 28.4 MHz | S21 / S11 | −2.98 dB / −3.04 dB | −2.98 dB / −3.04 dB | Agrees |
| Fig. 3 | 40 MHz | S21 / S11 | −19.55 dB / −0.05 dB | −19.55 dB / −0.05 dB | Agrees |
| Fig. 3 | 100 MHz | S21 / S11 | −74.43 dB / 0.00 dB | −74.43 dB / 0.00 dB | Agrees |

All 4 points agree with the figure readings.

### Comparison with parasitics included

`sim/01-lc-lowpass-parasitic.cir` adds parasitics following the wiring of Fig. 2 and compares (calculated values, not a measurement):
the series resistance of the coils (from their Q at 30 MHz), a winding capacitance of 0.5 pF in each coil, an ESL of 5.6 nH for the leads and body of each capacitor,
and the GND bus in row h (7 nH/cm from 4-7).

| Condition | 20 MHz | 28.4 MHz | 40 MHz | −3 dB |
| --- | --- | --- | --- | --- |
| ideal (Fig. 3 readings) | −0.06 dB | −2.98 dB | −19.55 dB | 28.4 MHz |
| axial Q = 50, board of Fig. 2 | −0.54 dB | −4.6 dB | −22.3 dB | 27.0 MHz |
| same parts, solid GND plane | −0.57 dB | −3.9 dB | −20.6 dB | 27.4 MHz |
| hand-wound T37-2 Q = 150 (rough guide), board of Fig. 2 | −0.20 dB | −4.1 dB | −22.1 dB | 27.4 MHz |
| 2012 chip (Q = 40), copper-clad board | −0.70 dB | −4.0 dB | −20.5 dB | 27.3 MHz |

</details>

- What matters in a measurement is **the Q of the coils and the tolerance of the parts** (6-11), not the SRF. An insertion loss of about 0.5 dB appears in the passband,
  and the cutoff drops by 1–1.5 MHz
- Chip parts do not make it better. Raising Q by hand-winding cuts the loss to 1/3
- This model cannot evaluate the stopband. The floor of the real filter is set by coupling between the coils and the stray capacitance of the board

## Sources

Original work. The g values of the 7th-order Butterworth come from standard filter design tables.

See also: [Low-pass filter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ローパスフィルタ), [Butterworth filter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バターワースフィルタ)
