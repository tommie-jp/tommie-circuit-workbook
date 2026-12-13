---
book: circuits
chapter: 1
id: 1-7
title: Wheatstone Bridge
tier: 100
board: BB
source: 自作
era: 古
ja: 704c706d1337bf5c69e1cc58aa4f85bb8902959c
---

# 1-7 Wheatstone Bridge

Connect four resistors in a ring, put a supply across one diagonal and a galvanometer (an instrument whose needle shows a small current; 0-4)
across the other, and you have a **bridge**. Adjust a resistor on one side until the left and right divider ratios (1-2) are the same, and
the current in the galvanometer becomes zero (**balance**). From the ratio formula at that point, the unknown resistance can be found precisely.
The comparison is made where no current flows in the galvanometer, so the internal resistance of the instrument does not upset the reading (the loading effect of 0-4
does not occur). It was the standard way of measuring resistance in the past.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/circuit/07-wheatstone-bridge.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Wheatstone bridge
parts:
  V1: vsource 1,1 1,5 5
  G0: ground 1,5
  R1: resistor 3,1 3,3 1k
  R3: resistor-var 3,3 3,5 2k
  R2: resistor 7,1 7,3 1k
  RX: resistor 7,3 7,5 680
  GA: galvanometer 3,3 7,3
wires:
  - 1,1 -- 3,1
  - 3,1 -- 7,1
  - 1,5 -- 3,5
  - 3,5 -- 7,5
style:
  grid: on
```

</details>

In Fig. 1, `R1` = `R2` = 1 kΩ (the two known resistors that set the ratio), `R3` is a 0 to 2 kΩ variable resistor (the value in the figure is the maximum),
and `RX` = 680 Ω is the unknown resistor to be measured (here the calculation takes the right answer as 680 Ω).
The balance condition is **R1/R3 = R2/RX**. Since R1 = R2, **the bridge balances when R3 = RX**.

- Midpoint voltages on the left and right with `R3` set to 1 kΩ (not yet balanced):
  V<sub>A</sub> (midpoint of R1-R3) = 5 V × R3/(R1+R3) = 5×1k/2k = **2.5 V**,
  V<sub>B</sub> (midpoint of R2-RX) = 5 V × RX/(R2+RX) = 5×680/1680 ≈ **2.02 V**
- Voltage difference across the galvanometer: V<sub>A</sub> − V<sub>B</sub> ≈ **0.48 V** (unbalanced;
  the galvanometer needle swings)
- Lower `R3` to **680 Ω** and V<sub>A</sub> = 5×680/1680 ≈ 2.02 V = V<sub>B</sub>,
  so the difference is **0 V** (balanced; the galvanometer needle returns to zero)
- The scale reading of `R3` at balance is the value of `RX` itself (calculated value. With R1 = R2 the
  ratio is 1:1, so the scale can be read as it is)

The more sensitive the galvanometer, the more its needle swings even for a slight imbalance, so `R3` can be set
more precisely. The properties of the galvanometer seen in 0-4 come into play here too.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/breadboard/07-wheatstone-bridge.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building it on a breadboard
# Top red rail = +5 V, blue rail = GND
board: half
parts:
  R1: resistor b5 b9 1k
  R3: potentiometer/trimmer d9(1) d11(W) d13(2) 2k
  R2: resistor b20 b24 1k
  RX: resistor d24 d28 680
  SC:
    type: device
    at: top
    label: AD3 Scope (DC voltmeter)
    pins: [1+, 1-]
  PS:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
wires:
  - PS.V+ -- +t1 red
  - PS.GND -- -t2 black
  - +t5 -- a5 red
  - +t20 -- a20 red
  - a11 -- -t11 black
  - a28 -- -t28 black
  - SC.1+ -- a9 orange
  - SC.1- -- a24 gray
```

</details>

It is a DC bridge, so there is no oscilloscope waveform figure. The supply is +5 V of Supplies on the Analog Discovery 3 (AD3)
(the current is about 5 mA, within the guide for Supplies on USB power: 1 W for both rails, 200 mA at 5 V). In Fig. 2, instead of a galvanometer,
**the AD3 Scope (1+ / 1−) is used as a DC voltmeter** across the two midpoints (a multimeter on DCV also works),
and `R3` is turned until the difference voltage is 0 V. Start the Scope at 1 V/div and raise the sensitivity to 10 mV/div as it nears 0 V. After balancing, disconnect the supply, pull `R3` out of the breadboard, and measure the resistance between 1 and W
on the Ω range of a multimeter. That value is the value of `RX` (a multi-turn trimmer has no scale).

- Left arm: plug `R1` (1 kΩ) into **b5 to b9** and `R3` (a 2 kΩ trimmer potentiometer) into
  **d9 (1), d11 (W), d13 (2)**. `R1` and `R3` meet in column 9,
  which is midpoint A. `R3` is used as a variable resistor between 1 and W,
  and pin 2 (column 13) is not connected to anything
- Right arm: plug `R2` (1 kΩ) into **b20 to b24** and `RX` (680 Ω) into **d24 to d28**.
  Column 24 is midpoint B
- Red wires are only for +: `+t5 → a5` and `+t20 → a20` deliver 5 V to the top ends of `R1` and `R2`
- Black wires are only for GND: `a11 → -t11` (W of `R3`) and `a28 → -t28` (the bottom end of `RX`)
- Plug 1+ (orange) of the Scope into **a9** (midpoint A) and 1− (gray) into **a24** (midpoint B).
  The reading is V<sub>A</sub> − V<sub>B</sub>; 0 V means balance

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1, R2 | Resistor (1/4 W, high precision) | 1 kΩ |
| R3 | Variable resistor (a box with known values, or a multi-turn trimmer) | about 0 to 2 kΩ |
| RX | Resistor (the unknown resistor to measure; here the right answer is 680 Ω) | 680 Ω |
| GA | Galvanometer (on the breadboard, the AD3 Scope used as a voltmeter stands in) | — |
| — | Power supply | 5 V (V+ of Supplies on the AD3) |

## Values to check

| Value of R3 | Voltage difference across the galvanometer (calculated value) | State |
| --- | --- | --- |
| 1000 Ω | about 0.48 V | Unbalanced (V<sub>A</sub> > V<sub>B</sub>, current flows A→B) |
| 800 Ω | about 0.20 V | Unbalanced (still a difference) |
| 680 Ω | 0 V | Balanced (galvanometer needle at zero) — RX = R3 = 680 Ω |
| 600 Ω | about −0.15 V | Unbalanced (now the other way, V<sub>B</sub> > V<sub>A</sub>) |

## Verification with LTspice

`sim/07-wheatstone-bridge.cir` steps R3 and solves the voltage across the galvanometer, V<sub>A</sub> − V<sub>B</sub>, at DC (5 V, R1 = R2 = 1 kΩ, RX = 680 Ω).

<details><summary>Results table</summary>

| R3 | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| 1000 Ω | about 0.48 V | 0.476 V | Match |
| 800 Ω | about 0.20 V | 0.198 V | Match |
| 680 Ω | 0 V | 0.000 V | Match |
| 600 Ω | about −0.15 V | −0.149 V | Match |

</details>

## Sources

Original work.

See also: [Wheatstone bridge (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ホイートストンブリッジ), [Lessons in Electric Circuits Vol. I Chapter 8, DC metering circuits](https://www.ibiblio.org/kuphaldt/electricCircuits/DC/DC_8.html)
