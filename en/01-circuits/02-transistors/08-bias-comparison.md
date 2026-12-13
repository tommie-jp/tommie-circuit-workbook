---
book: circuits
chapter: 2
id: 2-8
title: Comparing Collector-Feedback Bias and Voltage-Divider Bias
tier: 100
board: BB
source: 自作
ja: 9c21f6eacd6dd5a27eb4a98eb87a716de75c21f3
---

# 2-8 Comparing Collector-Feedback Bias and Voltage-Divider Bias

2-3 used **voltage-divider bias**, which fixes the base with the divider `R1`/`R2` (the form called self-bias in the title of 2-3).
Here we put it side by side with the other standard form, **collector-feedback bias** (the base resistor is taken from the collector),
and compare how much the collector current spreads when hFE differs from unit to unit.
Swap in several transistors you have and check with a multimeter how much the collector voltage moves.

## Schematic

Collector-feedback bias (built from just 2 resistors; simple but sensitive to hFE).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/08-bias-comparison-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Collector-feedback bias
parts:
  VCC: vcc 5,2 5V
  RC: resistor 5,2 5,4 4.7k
  RB: resistor 3,4 3,6 680k
  Q1: npn 5,6
  G1: ground 5,7
wires:
  - 3,4 -- 5,4 -- Q1.C
  - 3,6 -| Q1.B
  - Q1.E -- 5,7
style:
  grid: on
  pitch: 1.2
```

</details>

Voltage-divider bias (the same form as 2-3; it needs 4 resistors but is robust against hFE).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/08-bias-comparison-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Voltage-divider bias (same form as 2-3)
parts:
  VCC: vcc 3,2 5V
  R1: resistor 3,2 3,4 47k
  R2: resistor 3,4 3,6 15k
  G1: ground 3,6
  RC: resistor 6,2 6,4 4.7k
  Q1: npn 6,5
  RE: resistor 6,6 6,8 1k
  G2: ground 6,8
wires:
  - 3,2 -- 6,2
  - 3,4 -| Q1.B
  - 6,4 -- Q1.C
  - Q1.E -- 6,6
style:
  grid: on
  pitch: 1.2
```

</details>

Both use `RC` = 4.7 kΩ, and the collector current I<sub>C</sub> is calculated assuming the hFE range of the 2SC1815 (70 to 700).

**Fig. 1 (collector feedback)**: the base current flows from the collector to the base through `RB` (680 kΩ).
When the collector current rises, the collector voltage falls, the base current decreases, and this keeps the current from rising too far.
Feeding a change of the output back to the input in the direction that cancels it is called **negative feedback**.
I<sub>C</sub> = hFE(5−0.7) / (RB + hFE×RC).

| hFE | I<sub>C</sub> (calculated value) | V<sub>C</sub> |
| --- | --- | --- |
| 70 | 0.30 mA | 3.60 V |
| 200 | 0.53 mA | 2.50 V |
| 700 | 0.76 mA | 1.44 V |

When hFE goes from 70 to 700 (10 times), I<sub>C</sub> moves **about 2.5 times**.

**Fig. 2 (voltage-divider bias)**: the divider of `R1` = 47 kΩ and `R2` = 15 kΩ nearly fixes the base of `Q1`,
and `RE` (1 kΩ) sets the emitter potential (the same idea as 2-3. With R1 at
68 kΩ, Vth would drop to about 0.9 V at 5 V, Ve would fall below 0.2 V and
be buried in the approximation error of Vbe, so 47 kΩ is used to keep Vth high enough).

| hFE | I<sub>C</sub> (calculated value) | V<sub>C</sub> |
| --- | --- | --- |
| 70 | 0.43 mA | 2.96 V |
| 200 | 0.48 mA | 2.74 V |
| 700 | 0.50 mA | 2.65 V |

Over the same hFE range (70 to 700), the movement of I<sub>C</sub> spreads only **about 1.16 times**.
**Voltage-divider bias is robust against the spread of hFE thanks to the negative feedback of `RE` and the divider, which
fixes the base by voltage rather than by current.** It is worth the 2 extra parts.

## Wiring diagram

Build the two circuits on separate breadboards (you may also swap them on the same breadboard). The power comes from +5 V of the
Supplies of the Analog Discovery 3 (AD3). Both draw less than 1 mA, so they stay within the rough guide for the USB-powered Supplies (1 W for 2 rails, 200 mA at 5 V)
and within the 200 mA per hole of the breadboard. Read the voltages with 1+ / 2+ of the AD3 Scope used as a voltmeter
(the DCV range of a multimeter also works). This exercise looks only at the DC operating point, so there is no oscilloscope waveform figure.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/08-bias-comparison-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 Collector-feedback bias (Fig. 1), 1+ on collector
# Top red rail = +5V, blue rail = GND
board: half
parts:
  PS:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
  SC:
    type: device
    at: top
    label: AD3 Scope (DC voltmeter)
    pins: [1+, 1-]
  RB: resistor a2 a6 680k
  RC: resistor b9 b6 4.7k
  Q1: transistor e5(B) e6(C) e7(E) 2SC1815
wires:
  - PS.V+ -- +t1 red
  - PS.GND -- -t2 black
  - +t9 -- a9 red
  - d5 -- d2 yellow
  - a7 -- -t7 black
  - SC.1+ -- c6 orange
  - SC.1- -- -t12 black
```

</details>

- Insert Q1 at e5 (B), e6 (C), e7 (E). Looking at the flat face of the 2SC1815, the pins are E, C, B from the left (seen in 2-1). The figure inserts it in the order B, C, E, so insert it with the flat face toward the back
- RC (4.7 kΩ) goes between b9 and b6 (the column of the collector). +5 V reaches the top end of RC through the red wire `+t9 → a9`
- RB (680 kΩ) goes from column 6 of the collector (`a6`) to column 2 (`a2`). From column 2 the yellow wire `d2 → d5` returns to column 5 of the base. RB now joins the collector and the base
- The emitter (column 7) goes to GND through the black wire `a7 → -t7`
- Scope 1+ (orange) into column 6 of the collector (`c6`), 1− (black) into the GND rail

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/08-bias-comparison-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 Divider bias (Fig. 2), 1+ on collector, 2+ on base
# Top red rail = +5V, blue rail = GND
board: half
parts:
  PS:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
  SC:
    type: device
    at: top
    label: AD3 Scope (DC voltmeter)
    pins: [2+, 1+, 1-, 2-]
  R1: resistor a19 +t19 47k
  R2: resistor c20 c16 15k
  RC: resistor b21 b24 4.7k
  Q1: transistor e20(B) e21(C) e22(E) 2SC1815
  RE: resistor a22 -t22 1k
wires:
  - PS.V+ -- +t1 red
  - PS.GND -- -t2 black
  - b19 -- b20 yellow
  - +t24 -- a24 red
  - a16 -- -t16 black
  - SC.1+ -- a21 orange
  - SC.2+ -- a20 green
  - SC.1- -- -t27 black
  - SC.2- -- -t28 black
```

</details>

- Insert Q1 at e20 (B), e21 (C), e22 (E). R1 (47 kΩ) stands upright from the +5 V rail into column 19 (`a19`), and the yellow wire `b19 → b20` connects it to column 20 of the base. R2 (15 kΩ) spans from column 20 of the base to column 16, and the black wire `a16 → -t16` takes it to GND
- RC (4.7 kΩ) goes between column 21 of the collector (b21) and column 24 (b24). +5 V comes through the red wire `+t24 → a24`
- RE (1 kΩ) stands upright from `a22` in column 22 of the emitter into the GND rail
- Scope 1+ (orange) to the collector (`a21`), 2+ (green) to the base (`a20`). 1− and 2− (black) into the GND rail

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| RC (both) | Resistor (1/4 W) | 4.7 kΩ |
| RB (Fig. 1) | Resistor (1/4 W) | 680 kΩ |
| R1 (Fig. 2) | Resistor (1/4 W) | 47 kΩ |
| R2 (Fig. 2) | Resistor (1/4 W) | 15 kΩ |
| RE (Fig. 2) | Resistor (1/4 W) | 1 kΩ |
| Q1 | NPN transistor | 2SC1815 |
| — | Power supply | 5 V (V+ of the AD3 Supplies) |
| — | Instrument | Scope 1+ / 2+ of the AD3 (reads DC voltage). hFE with a multimeter or the hFE checker of 0-5 |

## Values to check

Build Fig. 1 and Fig. 2 separately and measure the collector of Q1 (and the base in Fig. 2) from GND with the DC voltage range of a multimeter.
If you first measure the hFE of your own Q1 with the hFE checker of 0-5, you can compare it with the calculated values in the table below.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Fig. 1, collector voltage of Q1 (with the hFE of your Q1) | about 1.4 to 3.6 V (large unit-to-unit spread; range of calculated values) | with collector-feedback bias a high-hFE unit comes close to saturation |
| Fig. 2, collector voltage of Q1 (with the hFE of your Q1) | about 2.3 to 3.0 V (small unit-to-unit spread. The calculation with V<sub>BE</sub> at 0.7 V is the upper end, LTspice with 0.63 V the lower end) | voltage-divider bias gives a stable operating point |
| Fig. 2, base voltage | about 1.1 to 1.2 V (almost constant regardless of hFE) | because the divider current is much larger than the base current |
| when you swap in another Q1 you have | in Fig. 1 V<sub>C</sub> moves a lot, in Fig. 2 it hardly moves | you feel the difference between the bias methods in a real measurement |

## Verification with LTspice

Fig. 1 and Fig. 2 were run as transient analyses with `sim/08-bias-comparison.cir`, sweeping hFE (BF) over 70 / 200 / 700.
Q1 is a substitute model of the 2SC1815 (the same IS, VAF and IKF as `09-rf/sim/agc.cir`, sweeping only BF. It is an assumption made from rough guides, not a measurement).

<details><summary>Results table</summary>

| Item | Value in the text (V<sub>BE</sub> = 0.7 V) | LTspice | Result |
| --- | --- | --- | --- |
| Fig. 1 I<sub>C</sub> (hFE 70, 200, 700) | 0.30, 0.53, 0.76 mA | 0.31, 0.54, 0.77 mA | Match |
| Fig. 1 V<sub>C</sub> | 3.60, 2.50, 1.44 V | 3.53, 2.44, 1.38 V | Match |
| Fig. 2 I<sub>C</sub> | 0.43, 0.48, 0.50 mA | 0.50, 0.55, 0.58 mA | Close (the model's V<sub>BE</sub> is 0.63 V; higher by the base current of about 7 µA) |
| Fig. 2 V<sub>C</sub> | 2.96, 2.74, 2.65 V | 2.64, 2.40, 2.29 V | Close (same reason. The range in the values to check was set to 2.3 to 3.0 V) |
| Fig. 2 base voltage | about 1.1 to 1.2 V | 1.13, 1.18, 1.20 V | Match |
| movement of I<sub>C</sub> for hFE 70 → 700 (Fig. 1, Fig. 2) | about 2.5 times, about 1.16 times | 2.5 times, 1.15 times | Match |

</details>

## Sources

Original work.

See also: [Bias (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バイアス), [Bias (electronics) (Wikipedia)](https://en.wikipedia.org/wiki/Bias_(electronics))
