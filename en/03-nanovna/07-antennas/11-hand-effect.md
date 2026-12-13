---
book: nanovna
chapter: 7
id: 7-11
title: Effect of a hand and nearby objects
tier: 100
source: 自作
board: —
device: H4
ja: 6044f3bad6ca34a33c884d7eec6c636c03b950c0
---

# 7-11 Effect of a hand and nearby objects

Take the dipole tuned exactly to 144 MHz in 7-6, **bring a hand near it**, and see how the SWR moves.
The human body is a dielectric that contains a lot of water (high relative permittivity, with loss as well), so when it comes near
the element, **the resonant frequency drops** and **R rises from the loss**. When you adjust an antenna,
know in numbers that your own hand, a desk or a wall changes the value you measure.

## Equations checked in this experiment

| Equation | Meaning |
| --- | --- |
| **f<sub>0</sub> = 1 / (2π√(LC)) (π is pi)** | resonance of the equivalent circuit. A nearby dielectric strengthens the electric field around the element and acts like an increase in C (f<sub>0</sub> drops) |
| **Δf<sub>0</sub> (Δ is delta) / f<sub>0</sub> ≈ −ΔC / (2C)** | when C rises by 1 %, f<sub>0</sub> drops by about 0.5 % |
| R rises | from the loss in the body. More power is not radiated |

## Schematic

The same series RLC **equivalent circuit** as 7-6. The effect of the hand is represented as **changes in the values of C1 and R1**.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/11-hand-effect.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Dipole feed point, the hand changes R1 and C1
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 l=$R_1$
  L1: inductor 6,2 8,2 500n
  C1: capacitor 8,2 10,2 l=$C_1$
  G1: ground 2,3
  G2: ground 10,3
wires:
  - J1.1 -- 4,2
  - 10,2 -- 10,3
  - J1.2 -- 2,3
```

</details>

| State | R1 | C1 | Resonance f<sub>0</sub> |
| --- | --- | --- | --- |
| hand away (as in 7-6) | 70 Ω | 2.44 pF | 144.1 MHz |
| hand about 5 cm from the tip of the element (assumption) | 80 Ω | 2.58 pF | 140.1 MHz |

The values with the hand near are an **assumption** (a rough guide in which the resonance drops by about 3 % and R rises by 10 Ω).
How much they change depends strongly on the size of the hand, the distance and where it comes near, so measure it yourself and fill in the table below.

## Sweep settings

The instrument is the VNA. The figures of this book are drawn with the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

This exercise has no wiring diagram — it measures the antenna and the effect of the hand themselves, and there is no circuit to put on a board.

Same settings as 7-6.

| Item | Value |
| --- | --- |
| Range | 120 MHz–170 MHz |
| Points | 251 |
| Calibration | SOLT (at the end of the coax connected to the dipole) |
| Display | S11 SWR, reactance X |

**Radio waves are emitted**: When you sweep with an antenna connected, the output of the NanoVNA is radiated as it is.
The limit for a very-low-power radio station, which needs no license, is 500 µV/m at a distance of 3 m (322 MHz or below) and 35 µV/m
(322 MHz–10 GHz) (Article 6 of the Enforcement Regulations for the Radio Act). Even an output below 1 mW (0-3) can exceed this once it
leaves an antenna, so **sweep only while you measure, and do not keep sweeping with the antenna connected**.

The **screen you should see** with the hand away.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/11-hand-effect-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 120M-170M 251
title: Fig. 2 Hand away — SWR 1.40 at 144 MHz, X nearly 0
dut:
  - series R 70
  - series L 500n
  - series C 2.44p
  - short
traces:
  - S11 swr
  - S11 x
markers:
  - 140M
  - 144M
```

</details>

The **screen you should see** with a hand near the tip of the element (same settings as Fig. 2; only R1 and C1 take the assumed values).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/11-hand-effect-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 120M-170M 251
title: Fig. 3 Hand near — dip down to 140 MHz, SWR 1.82 at 144 MHz
dut:
  - series R 80
  - series L 500n
  - series C 2.58p
  - short
traces:
  - S11 swr
  - S11 x
markers:
  - 140M
  - 144M
```

</details>

- The scale of the X frame is chosen automatically for each figure (the height of 0 differs between Fig. 2 and Fig. 3), so compare values with the table of readings
- The SWR dip **moves left** from 144 MHz to 140 MHz. The point where X crosses 0 moves by the same amount
- X at 144 MHz goes from nearly 0 in Fig. 2 to +24 Ω in Fig. 3 (inductive = the same look as "too long" in 7-2).
  **Cut it with the hand near, and it becomes an antenna that is too short once the hand is away**

## Values to check

Calculated values (equivalent circuit; the values with the hand are assumptions).

| State | Z at 140 MHz | SWR at 140 MHz | Z at 144 MHz | SWR at 144 MHz | Width with SWR 2 or less |
| --- | --- | --- | --- | --- | --- |
| hand away | 70 − j26.1 Ω | 1.73 | 70 − j0.6 Ω | 1.40 | 138.4–150.1 MHz |
| hand near | 80 − j0.8 Ω | 1.60 | 80 + j24.0 Ω | 1.82 | 134.9–145.5 MHz |

Table to fill in with your own measurements (frequency of the SWR dip and the SWR there):

| Object and distance | Dip frequency | Dip SWR | What it shows |
| --- | --- | --- | --- |
| nothing | | | reference |
| hand, 20 cm from the tip of the element | | | far away it hardly moves |
| hand, 5 cm | | | the resonance drops and the dip gets shallower |
| placed 30 cm above a wooden desk | | | effect of a dielectric |
| 30 cm from a metal shelf or window frame | | | metal changes both R and the resonance a lot (up or down, depending on orientation) |

- **Adjust with your hands and body away while you measure**. If you hold the NanoVNA in your hand right next to the feed point,
  the NanoVNA and your body also become objects around the antenna. Move away with 1–2 m of coax and calibrate at the end of the coax
- Movement when you grip the coax is a different phenomenon (common-mode current on the outer conductor). The balun of 7-8 stops that.
  The movement in this exercise comes from objects near the element itself, and a balun does not stop it
- Even with the assumed values, a 5.7 % increase in C1 lowers the resonance by 2.8 % (4 MHz) — one hand can move it by a third of the SWR 2 width of 7-6 (11.7 MHz)

## Verification with LTspice

`sim/11-hand-effect.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 140 MHz | SWR / X | 1.73 / −26.1 Ω | 1.73 / −26.1 Ω | Agrees |
| Fig. 2 | 144 MHz | SWR / X | 1.40 / −0.6 Ω | 1.40 / −0.579 Ω | Agrees |
| Fig. 3 | 140 MHz | SWR / X | 1.60 / −0.8 Ω | 1.60 / −0.805 Ω | Agrees |
| Fig. 3 | 144 MHz | SWR / X | 1.82 / 24.0 Ω | 1.82 / 24.0 Ω | Agrees |

</details>

All 4 points agree with the figure readings.

## Sources

Original work. That nearby dielectrics and conductors change the resonance and impedance of an antenna is general material found in antenna engineering
textbooks. The R and C values with the hand near are rough-guide assumptions set in this exercise.
The field-strength limits for a very-low-power radio station (at a distance of 3 m, 500 µV/m at 322 MHz or below and 35 µV/m at 322 MHz–10 GHz) follow
[Article 6, Paragraph 1, Item 1 of the Enforcement Regulations for the Radio Act](https://laws.e-gov.go.jp/law/325M50080000014).
