---
book: circuits
chapter: 4
id: 4-7
title: Differential amplifier
tier: 100
board: BB
source: 自作
ja: 5816930546503bd69e44183ff7fe9192ac65f622
---

# 4-7 Differential amplifier

Put the inverting amplifier (4-3) and the non-inverting amplifier (4-2) on top of each other in one op amp and you get a
differential amplifier that **amplifies only the difference between two inputs**. It is the basic form of measurement circuits that subtract noise or
a shift of the reference voltage from a sensor signal. In this exercise you apply two DC voltages
and check with a multimeter that the output is 10 times the difference, and that moving both by the same amount does not change the output.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/07-differential-amp.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Differential amplifier
parts:
  VP: vsource vp mid 5
  VN: vsource mid vm 5
  G1: ground 2,3
  V1: vsource 3,2 3,4 0.5
  G2: ground 3,4
  V2: vsource 4,4 4,6 0.8
  G3: ground 4,6
  R1: resistor 3,2 6,2 10k
  Rf: resistor 6,1 9,1 100k
  R3: resistor 4,4 6,4 10k
  R4: resistor 6,4 6,6 100k
  G4: ground 6,6
  U1: opamp 8,3 +down
  OUT: port 10,3
points:
  vp: 1,1
  vm: 1,5
  mid: 1,3
wires:
  - mid -- 2,3
  - 6,2 |- U1.-
  - 6,2 -- 6,1
  - 6,4 -- 7,4 |- U1.+
  - 9,1 -- 9,3
  - U1.out -- 9,3 -- 10,3
style:
  grid: on
spice:
  U1: vp=5 vn=-5
```

</details>

- VP and VN on the left are the ±5 V supply for the op amp. They are made with V+ and V− of the AD3 Supplies, as in 4-1
- V1 (0.5 V) goes through R1 (10 kΩ) to the − input, and V2 (0.8 V) through R3 (10 kΩ) to the + input.
  **Matching the resistor pairs, R1 = R3 and Rf = R4,** is the condition for a differential amplifier
- On the non-inverting side (+ input), V2 is first weakened by the voltage divider R3 and R4 (100 kΩ),
  and on the inverting side (− input), the feedback through Rf (100 kΩ) strengthens it by the same amount.
  **When both have the same ratio (Rf/R1 = R4/R3 = 10), only the difference is left: Vout = 10 × (V2 − V1)**
- If even one pair of resistors is off, the component common to V1 and V2 (the common-mode component, the part by which both inputs move together) leaks through and stays in the output.
  The ratio of how well the common-mode component is removed is called the **common-mode rejection ratio**, and in measurement the resistor tolerance (even with 1 % parts of the E24 series) sets its limit

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/07-differential-amp.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building it on the breadboard
# Top rails: +5V (red) and GND (blue). Bottom blue rail: −5V (V−). The bottom red rail is not used
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies ±5V, W1, W2)
    pins: [V+, GND, V-, W1, W2]
  SC:
    type: device
    at: bottom
    label: AD3 Scope (DC voltmeter)
    pins: [1+, 1-]
  U1: dip8 @ e10 LM358
  R1: resistor j11 j7 10k
  Rf: resistor j15 j18 100k
  R3: resistor j22 j26 10k
  R4: resistor h22 h25 100k
wires:
  - AD3.V+ -- +t1 red
  - AD3.GND -- -t2 black
  - AD3.V- -- -b3 blue
  - AD3.W1 -- g7 yellow
  - AD3.W2 -- g26 yellow
  - SC.1+ -- j10 green
  - SC.1- -- j25 black
  - h11 -- h15 orange
  - i10 -- i18 green
  - g12 -- g22 orange
  - +t10 -- a10 red
  - j13 -- -b13 blue
  - f25 -- -t25 black
notes:
  - text below: Top red +5V, top blue GND, bottom blue −5V (V−)
```

</details>

- In Fig. 2, the AD3 Supplies (V+, V−) correspond to VP and VN in Fig. 1, and W1 and W2 of the Wavegen to V1 and V2.
  W1 and W2 keep the amplitude at 0 V and output only a DC offset (W1 = 0.5 V, W2 = 0.8 V). The rails are split as in 4-2
  (the bottom blue rail is −5 V, not GND). The op amp and resistors draw a few mA, within the rough guide for the USB-powered Supplies (1 W for both rails, 200 mA at 5 V)
- Parts cannot go in next to the IC pins, so wires spread three pins out to the right. IN− (pin 2, column 11) goes by `h11 → h15`,
  the output (pin 1, column 10) by `i10 → i18`, and IN+ (pin 3, column 12) by `g12 → g22`
- R1 (10 kΩ) goes from column 7 of W1 (`g7`) to column 11 of IN−. Rf (100 kΩ) sits between column 15 (IN−) and column 18 (output)
- R3 (10 kΩ) goes from column 26 of W2 (`g26`) to column 22 of IN+. R4 (100 kΩ) spans column 22 to column 25, which goes to GND through the black wire `f25 → -t25`
- Scope 1+ (green) goes to column 10, the output (`j10`), and 1− (black) to column 25, GND (`j25`). Pin 8 (column 10) goes to +5 V through `+t10 → a10`, and pin 4 (column 13) to −5 V through `j13 → -b13`

## Instrument settings

Use the Analog Discovery 3 (AD3) Scope, with 1+ / 1− on the output as a DC voltmeter (the DCV range of a multimeter also works).
This exercise looks only at DC voltages that do not change with time, so there is no oscilloscope waveform figure.

| Setting | Value |
| --- | --- |
| Wavegen W1 | DC (Offset), 0.5 V |
| Wavegen W2 | DC (Offset), 0.8 V |
| Scope CH1 (output, column 10) | DC, 1 V/div. Read the average (DC) in Measurements |

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp (one of two in the package) | LM358 |
| R1, R3 | Resistors (input, a matched pair) | 10 kΩ each |
| Rf, R4 | Resistors (feedback and + input divider, a matched pair) | 100 kΩ each |
| — | Signal source | V1 = 0.5 V (DC), V2 = 0.8 V (DC). DC offset of AD3 W1 and W2 |
| — | Power supply | ±5 V (AD3 Supplies; V+ = +5 V, V− = −5 V) |
| — | Instrument | AD3 Scope 1+ / 1− (reads the DC voltage of the output) |

## Values to check

With the AD3 Scope (or the DC voltage range of a multimeter), measure V1, V2 and the output (OUT) against GND. V1 and V2 are the W1 and W2 settings themselves. The values in the table are calculated. Vout = (Rf/R1) × (V2 − V1) (when R1 = R3 and Rf = R4).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Output voltage (V1 = 0.5 V, V2 = 0.8 V) | 3.0 V | 10 × (0.8 − 0.5) |
| V1 and V2 both raised by 1 V (V1 = 1.5 V, V2 = 1.8 V) | 3.0 V (unchanged) | If the difference (0.3 V) is the same, the output does not change when both absolute values move (common-mode rejection) |
| V1 = V2 = 2 V | about 0 V (calculated) | Zero difference gives zero output. In practice the resistor tolerance leaves a little |
| Gain | 10 (Rf/R1) | The same equation as the inverting amplifier of 4-3 applies |

A differential amplifier has a limit not only on the difference between the two inputs but also on the voltages themselves (the **absolute values**). The LM358 inputs
work correctly from −5 V up to 3.5 V, about 1.5 V below +5 V. The + input gets 100/110 ≈ 0.91 times V2,
so when V2 goes above about 3.8 V the input leaves its range. The output likewise tops out at about 3.5 V. To take the difference more precisely,
use the instrumentation amplifier (three op amps) of 4-13 (Intermediate).

## Verification with LTspice

`sim/07-differential-amp.cir` and `sim/07-differential-amp-range.cir` solve the DC of Fig. 1.
The op amp is a simple one-pole model (the output tops out at V+ − 1.5 V and V− + 0.1 V). It is an **assumption** modeled on the LM358, not a measurement. The input common-mode range is not in the model.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| V1 = 0.5 V, V2 = 0.8 V | 3.0 V | 3.000 V | Match |
| V1 = 1.5 V, V2 = 1.8 V | 3.0 V (unchanged) | 3.000 V | Match |
| V1 = V2 = 2 V | about 0 V | 0 V | Match (resistor tolerance not included) |
| Difference of 0.2, 0.34 and 0.4 V | the output tops out at about 3.5 V | 2.0 V, 3.40 V, 3.5 V (topped out) | Match (the top is the value put in the model) |

</details>

## Sources

Original work.

See also: [Differential amplifier circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/差動増幅回路), [Differential amplifier (Wikipedia)](https://en.wikipedia.org/wiki/Differential_amplifier), [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf)
