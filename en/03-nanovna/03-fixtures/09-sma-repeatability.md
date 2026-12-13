---
book: nanovna
chapter: 3
id: 3-9
title: Repeatability of SMA Male / Female and Cables
tier: 100
source: 自作
board: PF
device: H4
ja: b78397c50391b4a945b4f19d937ba547fc39be5b
---

# 3-9 Repeatability of SMA Male / Female and Cables

Measure the same thing again and the reading differs a little each time. Most of the difference comes from **connecting and disconnecting the SMA** and
**bending the cable**. In this exercise, the homemade Load of 3-4 and the thru fixture of 3-6 (Fig. 2) are
connected and disconnected 10 times each, and you measure with your own tools how much the reading wanders. A difference smaller than
that wander means nothing even if you measure it.

This exercise looks at S-parameters, so the AD3 and oscilloscope figures are not used (vna figures instead).

## Male and female

| | Male (plug, SMA-P) | Female (jack, SMA-J) |
| --- | --- | --- |
| Center | Pin | Slotted socket that receives the pin |
| Thread | Rotating nut (internal thread) | External thread on the body |
| Examples in this book | Both ends of a cable | CH0 / CH1 of the NanoVNA, the edge SMA of a fixture (3-1 to 3-6) |

- They connect only as a male-female pair. To join two females (fixture to fixture), insert
  **a male-male adapter (SMA-P-P)**. The adapter adds its length and its own connect-disconnect wander,
  so if you add an adapter after calibration, set the port extension (3-7) again
- The slotted socket of a female spreads and does not come back if it is inserted at an angle or overtightened.
  The rough guide for its life is about 500 connections (check the product datasheet). **Leave adapters fitted on the calibration kit
  and on fixtures you use often**, so that the cheap adapter is the side that wears
- Tighten as in 0-2 (turn by hand, and use the torque wrench only at the end)

## Schematic

The first thing measured is the homemade Load of 3-4.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/circuit/09-sma-repeatability.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Homemade Load (two 100 Ω in parallel) on CH0
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 4,4 100
  R2: resistor 6,2 6,4 100
  G1: ground 2,3
  G2: ground 5,5
wires:
  - J1.1 -- 4,2 -- 6,2
  - 4,4 -- 6,4
  - 5,4 -- 5,5
  - J1.2 -- 2,3
```

</details>

The second thing measured is the thru fixture of 3-6 (the figure is Fig. 2 of 3-6, the full width of a 5×7 cm perfboard).

## Wiring diagram

The perfboard of the Load of 3-4 is used as it is.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/perfboard/09-sma-repeatability.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Homemade Load (same as 3-4)
points:
  GND: c7
parts:
  J1: sma/female-edge a10 011 09
  R1: resistor c10 c7 100
  R2: resistor e10 e7 100
wires:
  - a10 -- c10
  - c10 -- e10
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- c7 black
  - c7 -- e7 black
```

</details>

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | SOLT, at the cable end. **Do not move the cables after calibration** (bend them on purpose only in step 3) |
| Display | For the Load, Log Mag and Smith of S11; for the thru, phase of S21 and Log Mag of S11 |

**1. Homemade Load** — the screen you should see. A model in which 2 nH remains from the pins and traces of R1 and R2
(the same value as the homemade Load example of 1-7).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/09-sma-repeatability-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 3 Homemade Load — S11 is −28.5 dB at 300 MHz
dut:
  - series R 50 esl 2n
  - short
traces:
  - S11 logmag
  - S11 smith
markers:
  - 100M
  - 300M
notes:
  - text 20M -15dB: reconnect wander shows around this trace
```

</details>

**2. Thru fixture** — the same 52 nH model as the thru of 3-6 (the 23-hole wire estimated with the empirical formula of 8-3). The wander from bending shows in the phase of S21.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/09-sma-repeatability-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 4 Thru fixture — S21 phase is −44.5° at 300 MHz
dut:
  - series R 0 esl 52.1n
traces:
  - S21 phase 20deg
  - S11 logmag
markers:
  - 100M
  - 300M
notes:
  - text 20M -45deg: bending wander shows around this trace
```

</details>

## Procedure

1. **Connect and disconnect (Load)**: tighten the Load onto the CH0 cable → write down S11 at 100 MHz and 300 MHz
   → remove it. Do this 10 times. Tighten it the same way every time
2. **Connect and disconnect (thru)**: tighten the thru fixture onto both cables and write down the S21 phase and
   S11 at 300 MHz → remove only one side and tighten it again. Do this 10 times
3. **Bending**: with the thru fixture still on, bend the CH1-side cable 90° and write down the S21 phase at 300 MHz.
   Straighten it and write it down once more
4. For each, find the difference between the maximum and minimum of the 10 times (the spread)

## Values to check

Ideal (calculated values), and the table to fill in.

| Thing measured | Value read | Ideal (calculated value) | Spread over 10 times (fill in) |
| --- | --- | --- | --- |
| Load | S11 at 100 MHz | −38.0 dB | |
| Load | S11 at 300 MHz | −28.5 dB | |
| Thru | S21 phase at 300 MHz | −44.5° | |
| Thru | S11 at 300 MHz | −3.1 dB | |
| Thru (bending) | Change of the S21 phase at 300 MHz | 0° | |

- **The lower the S11 value, the larger its spread looks.** A reflection of −38 dB is only 0.013 (1.3 %),
  about the same size as the small reflection added by connecting and disconnecting. The difference between −38 dB and −42 dB
  is often buried in the connect-disconnect wander
- The S21 phase in Fig. 4 is −44.5° at 300 MHz, almost 1 division on a 45°/division frame.
  The connect-disconnect wander is around 1°, so it cannot be seen in the shape of the trace. **Compare the wander not by the shape of the trace
  but by the marker reading (2 decimal places)**
- The S11 of the thru at 300 MHz (−3.1 dB) is a value far beyond the limit of 3-6 (about 31 MHz).
  It is a frequency at which the fixture cannot be trusted, but for seeing the connect-disconnect wander this place,
  where the reading moves easily by a large amount, is suitable
- **The phase wander grows in proportion to frequency.** If it wanders 1° at 300 MHz, at 900 MHz it is
  about 3°. The more an exercise reads phase at GHz (Chapter 9), the more it matters to fix the cables in place
- The spread you find is **the lower limit of the difference these tools can tell apart**. The wander that remains after subtracting the fixture in 3-7 and 3-8
  need not concern you either, if it is smaller than this spread

## Verification with LTspice

In `sim/09-sma-repeatability.cir`, the `dut:` model of the figures was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives a coil is fixed at 1 µΩ). This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (Load, 50 Ω + 2 nH) | 100 MHz | S11 | −38.0 dB | −38.02 dB | Agrees |
| Fig. 3 | 300 MHz | S11 | −28.5 dB | −28.48 dB | Agrees |
| Fig. 4 (thru, 52.1 nH) | 300 MHz | S21 phase | −44.5° | −44.5° | Agrees |
| Fig. 4 | 300 MHz | S11 | −3.1 dB | −3.09 dB | Agrees |

</details>

The spread of the connect-disconnect wander is a property of the instrument and is outside the scope of SPICE.

## Sources

Original work.

See also: [SMA connector (Wikipedia)](https://en.wikipedia.org/wiki/SMA_connector), [Standing wave ratio (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/定在波比)
