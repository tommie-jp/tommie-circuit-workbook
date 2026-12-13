---
book: nanovna
chapter: 0
id: 0-8
title: Measurement repeatability — measure the same thing 10 times
tier: 200
source: 自作
board: —
device: H4
ja: d5ee5cf746d225660763d4faf15463b323338439
---

# 0-8 Measurement repeatability — measure the same thing 10 times

Measure the same thing again and the reading is a little different each time. The differences have several sources, and **the remedy depends on
which is the largest** — for noise, averaging (2-9); for the connector, torque; for the cable, keep it still (both in 0-2);
for the calibration, the quality of the calibration (1-7). In this exercise you keep one source at a time and measure the same thing 10 times for each,
and work out the mean and the spread (standard deviation). 3-9 looked only at connecting and disconnecting SMA. Here the four are separated and compared.

## Four conditions

| Condition | What you do each time | What changes (source of the spread) |
| --- | --- | --- |
| A hands off | sweep 10 times with everything left connected | instrument noise (trace jitter) |
| B reconnect | disconnect the DUT, connect it again, tighten with the torque wrench | A + connector contact |
| C move the cable | bend the cable 90° and bring it back | A + cable bending |
| D recalibrate | redo the SOLT from the start | A + calibration differences from connecting and disconnecting the standards |

The spread of A is the floor under the other three. B, C and D should come out larger than A, and **what is left after taking A away** is
the size of that source. If the spreads are unrelated to each other, two standard deviations add and subtract as squares
(what is left of B = √(σ<sub>B</sub>² (σ is sigma) − σ<sub>A</sub>²)).

## What is measured

Use a commercial SMA 10 dB attenuator (its value is nearly flat, so the reading does not depend on the frequency).

- **S21**: put the attenuator between CH0 and CH1. The ideal is −10.00 dB
- **S11**: put the supplied Short on the end of the attenuator and connect it to CH0. The round trip drops 20 dB, so the ideal is
  a reflection of −20 dB (the same as a 40.9 Ω resistor). It serves as a sample of a **smallish reflection of known size**

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/circuit/08-repeatability.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Inside a 10 dB attenuator (T model) and the Short
parts:
  M1:
    type: device
    at: 2,2
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  J1: sma 4,2
  R1: resistor 5,2 7,2 26
  R2: resistor 7,2 7,4 35
  R3: resistor 7,2 9,2 26
  J2: sma 10,2
  G1: ground 4,3
  G2: ground 7,4
  G3: ground 10,3
wires:
  - M1.CH0 -- J1.1
  - J1.1 -- 5,2
  - 9,2 -- J2.1
  - J1.2 -- 4,3
  - J2.2 -- 10,3
notes:
  - text 7,5 blue center: inside a bought attenuator (theory 25.97 / 35.14 Ω)
  - text 10.6,2 blue left: to CH1 (S21) or Short (S11)
```

</details>

The values in the figure are the theoretical 25.97 Ω and 35.14 Ω, rounded (an equivalent circuit of the inside of a commercial product, not something to build).

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it measures a commercial attenuator and the supplied Short, and there is nothing to build on a board.

| Item | Value |
| --- | --- |
| Range | 1 MHz–900 MHz (up to 900 MHz, where the dynamic range of the H4 drops a step) |
| Points | 101 |
| Calibration | SOLT, at the ends of both cables. Only once, except in condition D |
| Averaging | off (averaging hides the spread of A) |
| Record | save each run as Touchstone (2-5). Put the condition and the run number in the name (`B-03.s2p`) |
| Display | S21 Log Mag, S11 Log Mag and Smith |

The **screen you should see** (ideal model). The 10 readings scatter above and below this line.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/vna/08-repeatability-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-900M 101
title: Fig. 2 10 dB attenuator S21 — ideal is flat −10.00 dB
dut:
  - series R 25.97
  - shunt R 35.14
  - series R 25.97
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 100M
  - 300M
  - 900M
notes:
  - text 400M -70dB: S11 −89 dB at the bottom edge (theoretical values)
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/vna/08-repeatability-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-900M 101
title: Fig. 3 Attenuator + Short S11, ideal −20 dB (40.9 Ω)
dut:
  - series R 25.97
  - shunt R 35.14
  - series R 25.97
  - short
traces:
  - S11 logmag
  - S11 smith
markers:
  - 100M
  - 300M
  - 900M
```

</details>

- The Smith point of Fig. 3 is a single point just left of the center (40.9 Ω). On the real instrument, the length of line inside the attenuator
  makes the point draw a small circle with frequency, and the 10 readings smear along that circle

## Putting the spread into numbers

From 10 readings x<sub>1</sub> to x<sub>10</sub> (dB) at one frequency, work out the mean and the standard deviation.

- mean m = (x<sub>1</sub> + … + x<sub>10</sub>) ÷ 10
- standard deviation σ = √(Σ (sigma, x<sub>i</sub> − m)² ÷ 9) (10 runs, so divide by 9)
- report **m ± 2σ** (the width that holds most of the 10 readings, rough guide)

To read Touchstone in Python, use scikit-rf from 10-2; `np.std(x, ddof=1)` is the standard deviation divided by 9.

### Record table

| Condition | m of S21 @ 300 MHz | σ | m of S11 @ 300 MHz | σ |
| --- | --- | --- | --- | --- |
| A hands off | | | | |
| B reconnect | | | | |
| C move the cable | | | | |
| D recalibrate | | | | |

## The smaller the reflection, the more it swings in dB

Suppose reconnecting and the like adds a small reflection of size ε (epsilon) to the reading **as a vector**. If the reading is |Γ (gamma)|,
the dB reading swings within 20 log<sub>10</sub>(1 ± ε / |Γ|). For the same ε, the smaller the reflection you read, the larger the swing.

| Value read | ε = −60 dB (0.001) | ε = −50 dB (0.0032) |
| --- | --- | --- |
| −10 dB (S21 of the 10 dB attenuator) | ±0.03 dB | ±0.09 dB |
| −20 dB (Fig. 3) | ±0.09 dB | +0.27 / −0.28 dB |
| −30 dB | +0.27 / −0.28 dB | +0.83 / −0.92 dB |
| −40 dB (a good Load) | +0.83 / −0.92 dB | +2.39 / −3.30 dB |

The values of ε (−50 dB and −60 dB) are **examples for comparison**. Your own ε can be read from the spread of the complex readings of S11
in condition B (the radius of the scatter of points on the Smith chart). **Telling a −40 dB Load apart as "−38 dB or −42 dB"
is impossible unless your tools have an ε smaller than −60 dB**.

## Values to check

| Item | Ideal (calculated value) | What to check on the real instrument |
| --- | --- | --- |
| S21 of Fig. 2 (100 / 300 / 900 MHz) | −10.00 dB | the mean of 10 runs is close to −10 dB, and σ goes A < B, C, D |
| S11 of Fig. 2 | −89.15 dB | on the real instrument it stops around −40 dB at the limit of the instrument and the standards (1-7) |
| S11 of Fig. 3 (100 / 300 / 900 MHz) | −19.99 dB (40.9 Ω) | mean and σ. σ comes out larger than for S21 (table above) |
| σ of condition A | — | the floor that sets the number of averages (2-9) |
| difference between σ of B and σ of A | — | whether it gets smaller when you keep to the connector torque (0-2) |

- At 900 MHz the dynamic range of the H4 is narrower than up to 300 MHz (70 dB → 60 dB). If σ comes out
  larger than at 300 MHz even in the same condition A, that is the raised noise floor
- **The condition with the largest σ sets the accuracy of the measurement**. Do not claim differences smaller than that

## Verification with LTspice

In `sim/08-repeatability.cir`, the `dut:` models of Fig. 2 and Fig. 3 were put through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. Fig. 3 ends in a short). This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 100 / 300 / 900 MHz | S21 | −10.00 dB | −9.999 dB (all three points) | Agrees |
| same | same | S11 | −89.15 dB | −89.15 dB | Agrees |
| Fig. 3 (end shorted) | same | S11 / Z | −19.99 dB / 40.9 Ω | −19.99 dB / 40.90 Ω | Agrees |

</details>

The spread table 20 log<sub>10</sub>(1 ± ε/|Γ|) is arithmetic (outside the scope of LTspice).

## Sources

Original work.

References: [Standard deviation (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/標準偏差), [scikit-rf Documentation](https://scikit-rf.readthedocs.io/en/latest/)
