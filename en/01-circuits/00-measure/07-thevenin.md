---
book: circuits
chapter: 0
id: 0-7
title: Measuring and Confirming a Thévenin Equivalent
tier: 200
source: 自作
board: BB
ja: a79d28452711a91b74d5ad68119f39687cec3daa
---

# 0-7 Measuring and Confirming a Thévenin Equivalent

However many resistors and sources a circuit combines, as long as you look at it from two terminals, it cannot be told apart from
**one voltage source (V<sub>th</sub>) in series with one resistor (R<sub>th</sub>)**.
This is **Thévenin's theorem**. V<sub>th</sub> is called the **Thévenin voltage** and R<sub>th</sub> the **Thévenin resistance**.
The voltage for any load can be calculated from just these two numbers, without solving the whole circuit each time.

In this exercise you **measure** V<sub>th</sub> and R<sub>th</sub> of a voltage divider with one more resistor added,
build an equivalent circuit with those values, connect the same load to it and to the original circuit, and confirm that the terminal voltages are the same.
There are three ways to measure.

1. **Open-circuit voltage**: the voltage with nothing connected to the terminals is V<sub>th</sub>
2. **Short-circuit current**: from the current I<sub>sc</sub> with the terminals shorted by an ammeter, R<sub>th</sub> = V<sub>th</sub> / I<sub>sc</sub>
3. **Half voltage**: when a load R<sub>L</sub> brings the voltage down to half of V<sub>th</sub>, R<sub>L</sub> = R<sub>th</sub>

The internal resistance of a battery (such as the lemon battery in 1-14), the output of a sensor and the output resistance of an amplifier are also reduced to two numbers in the same way.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/circuit/07-thevenin.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Original (left), equivalent (right), same CH1 and CH2
parts:
  VCC: vcc 2,1 5V
  R1: resistor 2,1 2,3 2.2k
  R2: resistor 2,3 2,5 3.3k
  G1: ground 2,5
  R3: resistor 2,3 4,3 1k
  RL1: resistor 5,3 5,5 2.2k
  M1: voltmeter 7,3 7,5 l=$\mathrm{CH1}$
  G2: ground 5,5
  G3: ground 7,5
  W1: vsource 10,3 10,5 3
  R4: resistor 10,3 12,3 2.2k
  R5: resistor 12,3 14,3 120
  RL2: resistor 15,3 15,5 2.2k
  M2: voltmeter 17,3 17,5 l=$\mathrm{CH2}$
  G4: ground 10,5
  G5: ground 15,5
  G6: ground 17,5
wires:
  - 4,3 -- 5,3
  - 5,3 -- 7,3
  - 14,3 -- 15,3
  - 15,3 -- 17,3
style:
  grid: on
  pitch: 1.2
```

</details>

The left side is the original circuit, powered by V+ (5 V) of Supplies on the Analog Discovery 3 (AD3). The terminals are the right end of `R3` and GND.
The right side is the Thévenin equivalent. The voltage source is W1 of the AD3 Wavegen set to DC 3.0 V, and `R4` and `R5` in series make R<sub>th</sub>.

- **V<sub>th</sub>** (the voltage with the terminals open): no current flows in `R3`, so it is just the divider of `R1` and `R2`.
  5 V × 3.3 k / (2.2 k + 3.3 k) = **3.00 V**
- **R<sub>th</sub>** (the resistance seen from the terminals with the source shorted): think of V+ as connected to GND; then `R1` and `R2` are in parallel,
  2.2 k × 3.3 k / 5.5 k = 1.32 kΩ. With the 1 kΩ of `R3` in series, it is **2.32 kΩ**
- **I<sub>sc</sub>** (the current with the terminals shorted): 3.00 V / 2.32 kΩ = **1.29 mA**
- The terminal voltage with a load R<sub>L</sub> is the divider of the equivalent circuit, V = V<sub>th</sub> × R<sub>L</sub> / (R<sub>th</sub> + R<sub>L</sub>).
  For R<sub>L</sub> = 2.2 kΩ it is 3.00 × 2.2 / 4.52 = **1.46 V**

2.32 kΩ is not in E24, so R<sub>th</sub> of the equivalent circuit is made of 2.2 kΩ and 120 Ω in series (parts list).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/breadboard/07-thevenin.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Original in upper block, equivalent in lower
board: half
parts:
  R1: resistor b3 b7 2.2k
  R2: resistor a7 -t7 3.3k
  R3: resistor d7 d13 1k
  RL1: resistor b13 b17 2.2k
  R4: resistor i3 i9 2.2k
  R5: resistor g9 g13 120
  RL2: resistor i13 i17 2.2k
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (supply, CH1)
    pins: [V+, GND, 1+, 1-]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (W1, CH2)
    pins: [W1, 2+, 2-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - +t3 -- a3 red
  - AD.1+ -- a13 orange
  - AD.1- -- -t15 black
  - a17 -- -t17 black
  - AD1.W1 -- j3 yellow
  - AD1.2+ -- j13 blue
  - AD1.2- -- -b15 black
  - j17 -- -b17 black
  - -t29 -- -b29 black
```

</details>

The upper block (rows a to e) is the left side of Fig. 1, and the lower block (rows f to j) is the right side.

- **Original circuit**: feed V+ (5 V) into the top + rail, and from column 3 go through `R1` to column 7 (the divider point). `R2` is plugged vertically from column 7 to the top − rail.
  `R3` leads out to column 13 (the terminal); the load `RL1` runs from column 13 to column 17, and column 17 goes to the − rail. 1+ of CH1 is on column 13
- **Equivalent circuit**: feed W1 into column 3, and go through `R4` (2.2 kΩ) and `R5` (120 Ω) to column 13 (the terminal). The load `RL2` runs from column 13 to column 17, and column 17 goes to the lower − rail. 2+ of CH2 is on column 13
- The upper and lower − rails are joined by the black wire in column 29. The GND of W1 and of the Scope is the same as the GND of Supplies inside the AD3
- The current is 1.3 mA or less, well within the range of V+ and W1 of the AD3 (up to about 10 mA)

**To change the load**, replace `RL1` and `RL2` with resistors of the same value. Read the **open-circuit voltage** with both removed.
Read the **short-circuit current** by putting the current terminals of a multimeter (mA range) between column 13 (upper or lower) with the load removed and GND.

## Instrument settings

The instruments are the AD3 (Supplies, Wavegen, Scope) and a multimeter. Only DC voltages, currents and resistances that do not change over time are measured, so there is no oscilloscope figure.

| Instrument | Setting |
| --- | --- |
| Supplies | V+ at 5.0 V, V− not used |
| Wavegen W1 | Waveform DC, offset 3.00 V (adjust the W1 output to 3.00 V with a multimeter before connecting it) |
| Scope | DC on both CH1 and CH2, 500 mV/div. Read the mean (Average) of the two channels in Measurements of WaveForms |
| Multimeter | DC current (mA) for the short-circuit current, resistance range for R<sub>th</sub> |

The input of the AD3 Scope is about 1 MΩ, a load of only 0.2 % on the 2.32 kΩ circuit (enough to make the open-circuit voltage read 2.99 V).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1, R4 | Resistor (1/4 W) | 2.2 kΩ |
| R2 | Resistor (1/4 W) | 3.3 kΩ |
| R3 | Resistor (1/4 W) | 1 kΩ |
| R5 | Resistor (1/4 W) | 120 Ω (in series with R4 for R<sub>th</sub> 2.32 kΩ. A value not in E24 made from two resistors) |
| RL1, RL2 | Resistor (1/4 W) | Two of 2.2 kΩ. Also two each of 1 kΩ and 10 kΩ (to change the load) |
| — | Power supply | V+ (5 V) and W1 (DC 3.0 V) of the AD3 |

## Values to check

In order: remove the load and measure the open-circuit voltage → three loads → short-circuit current → R<sub>th</sub>.

| Measure | Expected value (calculated value) | Measured value (original / equivalent) | What it tells you |
| --- | --- | --- | --- |
| Open-circuit voltage (no load) | 3.00 V | | V<sub>th</sub> |
| R<sub>L</sub> = 10 kΩ | 2.44 V | | When the load is larger than R<sub>th</sub>, the voltage does not drop much |
| R<sub>L</sub> = 2.2 kΩ | 1.46 V | | With R<sub>L</sub> ≈ R<sub>th</sub>, almost half (the half-voltage method) |
| R<sub>L</sub> = 1 kΩ | 0.90 V | | When the load is smaller than R<sub>th</sub>, the voltage drops a lot |
| Short-circuit current (multimeter) | 1.29 mA | | R<sub>th</sub> = 3.00 V / 1.29 mA = 2.32 kΩ |
| Resistance seen from the terminals (V+ removed, column 3 to GND, no load) | 2.32 kΩ | | The resistance seen with the source shorted is R<sub>th</sub> |

If **the original and the equivalent give the same voltage for every load**, you have succeeded. If they differ, first suspect the resistor tolerance (±5 %) and the adjustment of W1 to 3.00 V.

Plotting the terminal voltage and current of the original circuit as one point per load gives a single straight line (Fig. 3).
Where this line crosses the vertical axis is V<sub>th</sub>, where it crosses the horizontal axis is I<sub>sc</sub>, and the size of its slope is R<sub>th</sub>.
The current is found as voltage ÷ R<sub>L</sub> (for 2.2 kΩ, 1.46 V / 2.2 kΩ = 0.66 mA).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/graph/07-thevenin.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 Terminal V and I on a line, intercepts Vth and Isc
x: Load current mA 0..1.3
y: Terminal voltage V 0..3.2
lines:
  Thévenin equivalent V: 3 - 2.32*x
notes:
  - mark 0.244
  - mark 0.664
  - mark 0.904
  - mark 1.2931
  - text 0.36 2.75V: RL 10kΩ
  - text 0.72 1.60V: RL 2.2kΩ
  - text 0.96 1.05V: RL 1kΩ
  - text 0.98 0.10V: short (Isc) →
```

</details>

## Verification with LTspice

`sim/07-thevenin.cir` connects the same loads (open 1 GΩ, 10 kΩ, 2.2 kΩ, 1 kΩ, short 1 mΩ) to the original circuit and the equivalent circuit of Fig. 1 with `.step`, and reads the terminal voltage and current with `.op`.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice (original / equivalent) | Result |
| --- | --- | --- | --- |
| Open-circuit voltage | 3.00 V | 3.000 V / 3.000 V | Match |
| R<sub>L</sub> = 10 kΩ | 2.44 V | 2.435 V / 2.435 V | Match |
| R<sub>L</sub> = 2.2 kΩ | 1.46 V | 1.460 V / 1.460 V | Match |
| R<sub>L</sub> = 1 kΩ | 0.90 V | 0.904 V / 0.904 V | Match |
| Short-circuit current | 1.29 mA | 1.293 mA / 1.293 mA | Match |

</details>

The original and the equivalent gave the same value to four digits for every load (the resistors have ideal values, so they agree exactly, as Thévenin's theorem says).

## Sources

Original work.

See also: [Thévenin's theorem (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/テブナンの定理), [Thévenin's theorem (Wikipedia)](https://en.wikipedia.org/wiki/Th%C3%A9venin%27s_theorem)
