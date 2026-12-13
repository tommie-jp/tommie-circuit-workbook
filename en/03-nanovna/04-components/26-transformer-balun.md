---
book: nanovna
chapter: 4
id: 4-26
title: S21 and balance of a transformer balun
tier: 200
source: 自作
board: PF
device: H4
ja: c34481e947876c706ef9dd9903f90950b0150bb4
---

# 4-26 S21 and balance of a transformer balun

A **balun** (balanced–unbalanced) is a part that connects an **unbalanced** line with one side at GND (coax) to a **balanced** pair of two wires
symmetric about GND (a dipole antenna, a parallel two-wire line). In the **transformer type**, the primary and secondary
windings are not connected at DC. If both ends of the secondary (B1, B2) of the 1:1 transformer of 4-10 are floated from GND,
it becomes a balun as it is.

How good a balun is depends on its **balance**. The signals on the two balanced wires (P and N) should ideally have **the same magnitude and
a phase difference of exactly 180°**. CH1 of the VNA can receive only one wire with one side at GND, so
**measure P and N one at a time and compare**:

- Method P: connect CH1 to P (B1), and take N (B2) to GND through 50 Ω
- Method N: connect CH1 to N (B2), and take P (B1) to GND through 50 Ω

In both measurements the balanced side is loaded by the 50 Ω of CH1 and the 50 Ω resistor, 100 Ω in total (as if connected
1:1 to a balanced 100 Ω). What matters is that **the load is the same** in both measurements, not a 50 Ω match.

The magnitude difference 20 log(\|S21<sub>P</sub>\| / \|S21<sub>N</sub>\|) is called the **amplitude imbalance**, and the deviation of the phase difference from
180° the **phase imbalance**. The cause of imbalance is the capacitance between windings: in the twisted pair, the starts of the windings (A1 and B1) and
the ends (A2 and B2) are next to each other, so the CH0 signal leaks through the capacitance more to the P side only.

The model used in this exercise has the same winding as 4-10 (8 turns of twisted pair on an FT37-43), with the following values (rough guides).

| Quantity | Value | Basis |
| --- | --- | --- |
| Magnetizing inductance | 22.4 µH | A<sub>L</sub> 350 nH/turn² × 8² (4-10) |
| Leakage inductance | 50 nH each (primary and secondary) | the estimate of 4-10 |
| Capacitance between windings | 5 pF each across A1–B1 and A2–B2 | an estimate that puts half of the capacitance of about 30 cm of twisted wire at each end |

This exercise looks at S parameters, so it has no AD3 figure and no oscilloscope figure (the figures are VNA screens).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/26-transformer-balun.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Balance of a transformer balun, method P
parts:
  J1: sma 2,2 mirror CH0
  T1: transformer 5,2
  J2: sma 9,2 CH1
  R1: resistor 7,3.5 7,5 50
  G1: ground 2,3
  G2: ground 4,3
  G3: ground 7,5
  G4: ground 9,3
wires:
  - J1.1 -| T1.A1
  - T1.A2 -| 4,3
  - T1.B1 |- J2.1
  - T1.B2 -| 7,3.5
  - J1.2 -- 2,3
  - J2.2 -- 9,3
notes:
  - text 6.5,1.3 center: P
  - text 6.5,2.9 center: N
```

</details>

- The secondary of T1 (B1, B2) is not connected to GND. B1 is P and B2 is N
- For method N, **swap** J2 (CH1) and R1 (B2 to CH1, B1 to R1)
- The 50 Ω of R1 is made from two 100 Ω in parallel (E24 has no 50 Ω)

## Wiring diagram

On the perfboard of 4-10, remove the GND of the secondary, and take B2 (k8) to GND through R1 and R2 (100 Ω in parallel).
The GND strip runs around row 4.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/26-transformer-balun.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Secondary of the 4-10 transformer floated (method P)
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  T1: transformer/toroid f10 f8 k10 k8 FT37-43 8t
  R1: resistor m8 m5 100
  R2: resistor o8 o5 100
wires:
  - a10 -- f10
  - k10 -- x10
  - k8 -- m8
  - m8 -- o8
  - f8 -- f4 black
  - m5 -- m4 black
  - o5 -- o4 black
  - 09 -- 04 black
  - 04 -- f4 black
  - f4 -- m4 black
  - m4 -- o4 black
  - o4 -- y4 black
  - y4 -- y9 black
```

</details>

- The winding starts (A1, B1) are on row 10 at the top, and the winding ends (A2, B2) on row 8 (the same as 4-10)
- To change to method N, remove the two wires k10–x10 and k8–m8, and reconnect them as k8–x10 and k10–m8.
  Run the reconnected wires so their lengths are the same for P and N (a length difference shows up directly as a phase difference)

## Parts

| Part | Value | Reason, caution |
| --- | --- | --- |
| T1 | 8 turns of twisted pair of 0.4 mm polyurethane wire on an FT37-43 | the same as 4-10. The two wire starts are A1 and B1 |
| R1, R2 | two 100 Ω (metal film) in parallel = 50 Ω | termination of one balanced side. Matches the 50 Ω of CH1 |
| J1, J2 | edge-mount SMA (female) | the same as 3-1 |

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures it with the same procedure.

| Item | Value |
| --- | --- |
| Range | 1 MHz–150 MHz |
| Points | 299 (every 0.5 MHz) |
| Calibration | SOLT. Open / Short / Load / Thru at the cable ends (the fixture's SMA connectors) |
| Display | Log Mag (1 dB/div) and phase of S21 |
| Procedure | sweep with method P and save to Touchstone (2-5), then reconnect the wires and save method N the same way. Put the two files side by side and read the difference |

The ideal screen for **method P**, without the winding capacitance. Ideally method N has the same magnitude, with the phase only shifted by 180°.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/26-transformer-balun.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-150M 299
title: Fig. 3 Method P (no capacitance) — S21 −3.5 dB in the band
dut:
  - series L 50n
  - shunt L 22.4u
  - series L 50n
  - series R 50
traces:
  - S21 logmag 1dB
  - S21 phase
markers:
  - 1M
  - 30M
  - 100M
```

</details>

The −3.5 dB is not a loss. Only half of the balanced 100 Ω (the P side or the N side) appears across CH1, so
\|S21\| = 2 × (2/3) × (1/2) = 2/3. The small drop at 1 MHz is due to the magnetizing inductance, and the drop at
100 MHz is due to the leakage inductance (the same as 4-10).

**Balance** — values calculated for the difference between methods P and N with the winding capacitance (5 pF each) included. This is not a VNA screen:
it is a quantity read from two Touchstone files, so it is shown as a graph.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/graph/26-transformer-balun.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Balance — 30 MHz 0.12 dB 5.4°, 100 MHz 1.40 dB 19.5°
x: Frequency Hz log 1M..150M
y:
  - Amplitude imbalance dB
  - Phase imbalance deg
lines:
  N minus P magnitude dB:
    - 1M 0.00
    - 3M 0.00
    - 10M 0.01
    - 30M 0.12
    - 50M 0.33
    - 70M 0.66
    - 100M 1.40
    - 150M 3.53
  Offset from 180° deg:
    - 1M 0.2
    - 3M 0.5
    - 10M 1.8
    - 30M 5.4
    - 50M 9.2
    - 70M 13.1
    - 100M 19.5
    - 150M 33.5
notes:
  - mark 30M
  - mark 100M
```

</details>

## Values to check

Calculated values. Fig. 3 is the ideal model (no capacitance), and Fig. 4 is the model with the winding capacitance (values from solving the same circuit as LTspice numerically).

| Frequency | S21 of Fig. 3 (ideal) | Phase of Fig. 3 | \|S21\| of P | \|S21\| of N | Amplitude imbalance | Phase imbalance |
| --- | --- | --- | --- | --- | --- | --- |
| 1 MHz | −3.77 dB | +13.1° | −3.77 dB | −3.77 dB | 0.00 dB | 0.2° |
| 30 MHz | −3.60 dB | −6.7° | −3.65 dB | −3.53 dB | 0.12 dB | 5.4° |
| 100 MHz | −4.23 dB | −22.6° | −4.99 dB | −3.59 dB | 1.40 dB | 19.5° |

What it shows:

- **At low frequencies the balance is almost perfect** (within 0.01 dB in amplitude and 2° in phase up to 10 MHz).
  In the transformer type the secondary floats from GND at both DC and RF, so the windings make P and N symmetrically
- **As the frequency rises, the P side gets smaller and the phase shifts.** The capacitance at the winding starts (A1–B1) leaks the CH0 signal
  directly to P, where it partly cancels the signal that went through the winding. On the winding-end side (A2–B2), A2 is at GND, so
  it only takes a little of N to GND, and the effect is asymmetric
- How much balance is enough depends on the use. For an antenna feed, a phase imbalance above 10° starts current flowing on the
  coax shield (common mode, stopped with the choke of 4-11). With this model the usable range is up to about 50 MHz
- Ways to reduce the capacitance include loosening the twist, fewer turns (the low end rises, 4-10), and a symmetric winding
  (splitting the secondary in the middle and sandwiching the primary). Each can be compared by how far it lowers the lines of Fig. 4

## Verification with LTspice

`sim/26-transformer-balun.cir` runs the ladder of the `dut:` of Fig. 3, and the circuits for methods P and N with coupled inductors (K, k = 22.4 / 22.45) plus the winding capacitance,
through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination). This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the figure or table | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 MHz | S21 / phase | −3.77 dB / +13.1° | −3.77 dB / 13.1° | Agrees |
| Fig. 3 | 30 MHz | S21 / phase | −3.60 dB / −6.7° | −3.60 dB / 6.7° | Agrees (magnitude) |
| Fig. 3 | 100 MHz | S21 / phase | −4.23 dB / −22.6° | −4.23 dB / 22.6° | Agrees (magnitude) |
| Fig. 4 | 30 MHz | \|S21\| of P / N | −3.65 dB / −3.53 dB | −3.65 dB / −3.53 dB | Agrees |
| Fig. 4 | 100 MHz | \|S21\| of P / N | −4.99 dB / −3.59 dB | −4.99 dB / −3.59 dB | Agrees |
| Fig. 4 | 30 MHz | phase of P / N | −4.9° / +169.6° | 4.9° / 169.6° | Agrees (magnitude) |
| Fig. 4 | 100 MHz | phase of P / N | −17.5° / +143.0° | 17.5° / 143.0° | Agrees (magnitude) |

</details>

The magnitudes (dB) agree in all 7 rows. The phase returned by the LTspice .meas was unsigned, so only the magnitude of the phase was compared, and
the sign was read from the values of the same circuit solved with nodal equations (left of the table). The imbalance of Fig. 4 was calculated from those values as
20 log(\|S21<sub>P</sub>\| / \|S21<sub>N</sub>\|) and ∠S21<sub>P</sub> − ∠S21<sub>N</sub> − 180°.

## Sources

Original work. The A<sub>L</sub> of the FT37-43 is the table value in the [43 material datasheet of the ferrite core manufacturer (Fair-Rite)](https://www.fair-rite.com/43-material-data-sheet/) (the same as 4-10).

See also: [Balun (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バラン), [Balun (Wikipedia)](https://en.wikipedia.org/wiki/Balun)
