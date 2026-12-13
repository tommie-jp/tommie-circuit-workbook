---
book: circuits
chapter: 0
id: 0-5
title: hFE Checker
tier: 100
board: BB
source: 自作
era: 古
ja: 08ecaf33389793612420f6b4fbfcb15ab3b233a3
---

# 0-5 hFE Checker

A transistor is a part with three pins, B (base), C (collector) and E (emitter). A small current I<sub>B</sub>
into the base controls a large current I<sub>C</sub> that flows from the collector to the emitter
(details in Chapter 2). Their ratio is the current gain **hFE = I<sub>C</sub> / I<sub>B</sub>**, and
it varies widely even within the same part number (the 2SC1815 ranges from 70 to 700).
Fix the base current with one large resistor, read the collector current, and you can calculate hFE.
This is how the simple hFE checkers of the past worked, and you can use it to sort the transistors you have.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/circuit/05-hfe-checker.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reading the collector current at a fixed base current
parts:
  V1: vsource 2,1 2,3 5
  RB: resistor 4,1 4,3 1M
  A1: ammeter 4,3 4,5
  RC: resistor 7,1 7,3 1k
  A2: ammeter 7,3 7,5
  Q1: npn 7,6
  G1: ground 7,7
wires:
  - 2,1 -- 4,1 -- 7,1
  - 4,5 -- 4,6 -- Q1.B
  - 7,5 -- Q1.C
  - Q1.E -- 7,7
  - 2,3 -- 2,7 -- 7,7
style:
  grid: on
  pitch: 1.2
```

</details>

`RB` (1 MΩ) sets the base current at an almost fixed value, whatever kind of transistor is plugged in.

- Base current: I<sub>B</sub> = (5 − 0.7) / 1 MΩ ≈ **4.3 µA** (the reading of `A1`).
  0.7 V is the voltage between base and emitter, V<sub>BE</sub>. Even if V<sub>BE</sub> moves a little within
  0.6 to 0.7 V, I<sub>B</sub> changes by only about 2 %, which can be ignored
- The collector current (the reading of `A2`) is proportional to hFE: I<sub>C</sub> = hFE × I<sub>B</sub>
- `RC` (1 kΩ) is a value that keeps the transistor out of saturation for any hFE. **Saturation** is the state in which RC limits the current so that
  I<sub>C</sub> cannot rise to hFE × I<sub>B</sub>; in that state hFE cannot be read.
  The state in which I<sub>C</sub> = hFE × I<sub>B</sub> holds is called the **active region**. Even at the upper limit for the 2SC1815,
  hFE = 700, I<sub>C</sub> = 700 × 4.3 µA ≈ 3.01 mA and V<sub>C</sub> = 5 − 3.01 mA×1 kΩ
  ≈ **1.99 V**, still with room in the active region (calculated values)
- After measuring, work out **hFE = I<sub>C</sub>(reading of A2) / I<sub>B</sub>(reading of A1)**
  by hand

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/breadboard/05-hfe-checker.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 RB and RC from 5V into the base and collector of Q1
board: half
parts:
  RB: resistor b12 b17 1M
  RC: resistor c8 c13 1k
  Q1: transistor e12(B) e13(C) e14(E) 2SC1815
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - +t8 -- a8 red
  - +t17 -- a17 red
  - a14 -- -t14 black
```

</details>

5 V goes from V+ of Supplies on the Analog Discovery 3 (AD3) to the top + rail, and GND to the top − rail.
The current is about 3 mA, within the limits of the breadboard and of the AD3 supply (the guide on USB power is 1 W for both rails, 200 mA at 5 V).
The lower end of `RB` (column 12) shares a column with the base, the lower end of `RC` (column 13) with the collector, and the emitter (column 14) goes down to the − rail with a black wire.
Plug in `Q1` with its flat face toward the back (as in 2-1).

The ammeters `A1` and `A2` of the schematic are drawn filled in with wire on the breadboard. To read a current, pull out the pin at the lower end of `RB` or `RC`,
and put the current terminals of a multimeter between that hole and the resistor pin.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| RB | Resistor (1/4 W) | 1 MΩ |
| RC | Resistor (1/4 W) | 1 kΩ |
| Q1 | NPN transistor (the one being measured) | 2SC1815 or similar |
| — | Power supply | V+ of the Analog Discovery 3 (5 V) |

## Instrument settings

The instruments are a multimeter that reads DC current and the AD3 as the power supply (set V+ of Supplies to 5 V).
There is no oscilloscope figure. Only DC currents (I<sub>B</sub>, I<sub>C</sub>) and a voltage (V<sub>C</sub>) that do not change over time are measured, so the multimeter readings are enough.

## Values to check

Set the multimeter to a DC current range, and read A1 on a µA range and A2 on a mA range.
With only one multimeter, measure one at a time, and close the gap of the side you are not measuring with a jumper wire.
Measure V<sub>C</sub> on a DC voltage range between the collector of Q1 and GND.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Reading of A1 (I<sub>B</sub>) | about 4.3 µA (almost constant) | Whichever Q1 is plugged in, the base current set by RB hardly changes |
| Reading of A2 (I<sub>C</sub>, for a 2SC1815-GR rank, hFE 200 to 400) | about 0.86 to 1.72 mA | hFE × 4.3 µA (calculated value). Differences between parts show up directly as differences in I<sub>C</sub> |
| Vc (between C of Q1 and GND) | about 3.3 to 4.1 V (for the hFE range above) | Still room before saturation (around 0.2 V); it works in the active region as calculated |
| hFE = A2 ÷ A1 | Should fall within the hFE rank range in the datasheet | The measurement tells you the rank (O, Y, GR, BL) |

Changing RB to 100 kΩ makes I<sub>B</sub> 10 times larger (about 43 µA). A part with a high hFE
(400 to 700) would then need I<sub>C</sub> of 17 to 30 mA, but RC (1 kΩ) lets only 5 mA
flow, so it saturates. Keeping the base current constant and choosing an RC that avoids saturation
are the key points of this circuit.

## Verification with LTspice

`sim/05-hfe-checker.cir` solves Fig. 1 with hFE (BF) stepped through 200, 400 and 700. The 2SC1815 .model is
the same as in 02-transistors/sim (IS, VAF, IKF). This is not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| I<sub>B</sub> | about 4.3 µA | 4.33 to 4.37 µA (V<sub>BE</sub> 0.67 V) | Match |
| I<sub>C</sub> (hFE 200 / 400) | 0.86 / 1.72 mA | 0.90 / 1.76 mA | Match (I<sub>B</sub> is 1 % higher with V<sub>BE</sub> = 0.67 V, plus the Early effect) |
| I<sub>C</sub> (hFE 700) | about 3.01 mA | 3.01 mA | Match |
| V<sub>C</sub> (hFE 200 to 400) | about 3.3 to 4.1 V | 3.24 to 4.10 V | Match |
| V<sub>C</sub> (hFE 700) | about 1.99 V | 1.99 V | Match |

</details>

## Sources

Original work.

See also: [hFE (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/hFE), [Bipolar transistor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バイポーラトランジスタ), [Lessons in Electric Circuits Vol. III Chapter 4, Bipolar junction transistors](https://www.ibiblio.org/kuphaldt/electricCircuits/Semi/SEMI_4.html)
