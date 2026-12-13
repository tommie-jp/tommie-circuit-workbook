---
book: circuits
chapter: 1
id: 1-6
title: A Voltage Divider with a Potentiometer
tier: 100
board: BB
source: 自作
ja: f761276ca499d66cf4741dc150c76575586014ad
---

# 1-6 A Voltage Divider with a Potentiometer

The voltage divider of 1-2 set its ratio by the **values** of two resistors, but a potentiometer (a variable resistor
with 3 pins, also called a volume control) changes the ratio continuously by **the position of its knob**. A supply is applied across
the two ends of the resistive element inside, and the output is taken from the **wiper** (a contact that slides over the resistive element), connected to the middle pin.
In the past it was also called a "potential divider". It is the basic form of a volume or brightness knob, and
you also confirm that once a load is connected to the output, the voltage no longer follows the scale.

## Schematic

First, with nothing connected to the wiper (no load).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/circuit/06-potentiometer-divider-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 No-load output of a potentiometer
parts:
  V1: vsource 1,1 1,5 5
  G0: ground 1,5
  P1: potentiometer 3,1 3,5 10k
  OUT: port 5,3
wires:
  - 1,1 -- 3,1
  - 1,5 -- 3,5
  - P1.w |- 5,2 -- 5,3
style:
  grid: on
```

</details>

The top end of `P1` (10 kΩ) in Fig. 1 is at +5 V and the bottom end at GND. If the wiper is at position **x** (0 to 1) of the whole,
measured **from the bottom end (the GND side)**, the no-load output follows the same formula as a simple voltage divider.

- V<sub>out</sub> = 5 V × x (no load)
- 1.25 V at x = 0.25, 2.5 V at x = 0.5, 3.75 V at x = 0.75 (calculated values)

Next, connect a 10 kΩ load `RL` to the wiper (Fig. 2) and see how far the output differs from the no-load value.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/circuit/06-potentiometer-divider-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Potentiometer with a load connected
parts:
  V1: vsource 1,1 1,5 5
  G0: ground 1,5
  P1: potentiometer 3,1 3,5 10k
  RL: resistor 7,3 7,5 10k
  G1: ground 7,5
wires:
  - 1,1 -- 3,1
  - 1,5 -- 3,5
  - P1.w |- 5,2 -| 7,3
style:
  grid: on
```

</details>

`RL` (10 kΩ) is in parallel with the lower part of `P1`, so the resistance below the wiper
looks smaller, and the output **drops** below the no-load value. Calculated at x = 0.5 (exactly the midpoint,
5 kΩ above and below):

- Lower part in parallel with RL: 5k∥10k = (5k×10k)/15k ≈ **3.33 kΩ**
- Output: 5 V × 3.33k / (5k + 3.33k) ≈ **2.0 V** (about 20% lower than the no-load 2.5 V)

When the resistance of the load (RL) is of the same order as the potentiometer's own resistance, **the scale of the knob and
the actual output disagree**. It is the same reasoning as "the error caused by the internal resistance of the homemade meter" (the loading effect) seen in 0-4.
The larger the load resistance (RL ≫ the resistance of P1), the smaller the disagreement.

## Wiring diagram

Fig. 1 and Fig. 2 are built the same way; the only difference is whether `RL` is plugged in or not. The supply is +5 V of Supplies on the Analog Discovery 3 (AD3)
(the current is a few mA, within the guide for Supplies on USB power: 1 W for both rails, 200 mA at 5 V). The output voltage is read by putting
1+ / 1− of the AD3 Scope across it as a voltmeter (a multimeter on DCV reads the same value).
This exercise looks only at DC voltages, so there is no oscilloscope waveform figure.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/breadboard/06-potentiometer-divider.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 Probing the divider with the AD3 voltmeter
# Top red rail = +5V, blue rail = GND
board: half
parts:
  P1: potentiometer b5(1) b6(W) b7(3) 10k
  RL: resistor e6 e11 10k
  SC:
    type: device
    at: bottom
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
  - a7 -- -t7 black
  - a11 -- -t11 black
  - SC.1+ -- d6 orange
  - SC.1- -- d11 gray
```

</details>

- Plug the 3 pins of `P1` into `b5` `b6` `b7`. The end pin `b5` is the +5 V side (a red wire from the
  top red rail to `a5`), the other end `b7` is the GND side (a black wire from `a7` to the
  blue rail), and the middle `b6` is the wiper.
- Plug `RL` (10 kΩ) into `e6` and `e11`. `e6` is in column 6, the same as the wiper, so
  it connects without a jumper wire. Column 11 of the right pin goes to GND with a black wire (`a11` → blue rail).
  To measure the no-load case of Fig. 1, pull out `RL`.
- Connect 1+ of the AD3 Scope to `d6` (the wiper column) and 1− to `d11` (the GND column).
  They are drawn as orange and gray wires. Set the Scope to DC coupling, about 1 V/div, and read the mean value (DC) in Measurements on the screen.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| P1 | Potentiometer | 10 kΩ |
| RL | Resistor (1/4 W) | 10 kΩ |
| — | Power supply | 5 V (V+ of Supplies on the AD3) |
| — | Instrument | 1+ / 1− of the AD3 Scope (reads DC voltage). Resistances are measured with a multimeter |

## Values to check

Set the wiper position x with the supply disconnected and `RL` removed: put the multimeter on the Ω range and touch the leads to `d6` (the wiper column) and
`c7` (the column of the GND-side end). A reading of 2.5 kΩ means x = 0.25, 5 kΩ means 0.5, and 7.5 kΩ means 0.75.
After setting the knob, connect the supply and read the output on the DC voltage range.

| Wiper position x | No-load output (calculated value) | Output with RL = 10 kΩ connected (calculated value) |
| --- | --- | --- |
| 0.25 | 1.25 V | about 1.05 V |
| 0.50 | 2.50 V | about 2.00 V |
| 0.75 | 3.75 V | about 3.16 V |

Keeping x = 0.5 and changing RL to 1 kΩ, the output drops to 5 V × (5k∥1k) / (5k + 5k∥1k) ≈ 0.71 V (calculated value).
Compared with the no-load 2.5 V (the state with the large input resistance of a multimeter), the size of the error is obvious.

## Verification with LTspice

`sim/06-potentiometer-divider.cir` solves the output at DC while stepping the wiper position x and the load R<sub>L</sub> (10 kΩ potentiometer, 5 V).

<details><summary>Results table</summary>

| x | R<sub>L</sub> | Value in the text | LTspice | Result |
| --- | --- | --- | --- | --- |
| 0.25 | no load | 1.25 V | 1.250 V | Match |
| 0.50 | no load | 2.50 V | 2.500 V | Match |
| 0.75 | no load | 3.75 V | 3.750 V | Match |
| 0.25 | 10 kΩ | about 1.05 V | 1.053 V | Match |
| 0.50 | 10 kΩ | about 2.00 V | 2.000 V | Match |
| 0.75 | 10 kΩ | about 3.16 V | 3.158 V | Match |
| 0.50 | 1 kΩ | about 0.71 V | 0.714 V | Match |

</details>

## Sources

Original work.

See also: [Potentiometer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ポテンショメータ), [Voltage divider (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/分圧器)
