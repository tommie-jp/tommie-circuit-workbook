---
book: circuits
chapter: 2
id: 2-14
title: Constant Current Source — Transistor + Zener / 2 Transistors
tier: 200
source: 自作
ja: 45b6af90ccf2908c266faf2a5b97f19bad8087b3
---

# 2-14 Constant Current Source — Transistor + Zener / 2 Transistors

A **constant current source** is a circuit that keeps the same current flowing even when the load resistance or the voltage across the load changes. It is used to even out the brightness of LEDs,
to feed current into the emitters of a differential amplifier (2-6), to discharge a battery at a constant current, and so on. In 2-9 one was made with a single JFET.
This exercise puts two standard transistor versions side by side and compares them.

- **A: transistor + zener** — the base is held at a constant voltage by a zener diode. The emitter stays V<sub>BE</sub> below it,
  and because the voltage across `RE` (V<sub>Z</sub> − V<sub>BE</sub>) is constant, the emitter current is constant too. I ≈ (V<sub>Z</sub> − V<sub>BE</sub>) / `RE`
- **B: 2 transistors** — V<sub>BE</sub> of Q3 watches the voltage across `RS`. When the current increases and the voltage across `RS` passes 0.6 V, Q3 conducts,
  pulls down the base of Q2 and brings the current back (negative feedback). I ≈ V<sub>BE</sub> / `RS`

In both, the current is set regardless of the voltage on the collector side (the load), but only within the range where the transistor does not saturate (the **compliance**, the range of voltage it can work over).
In this exercise, swing the voltage at the top of the loads from 0 to 5 V with W1 and see on the oscilloscope how far the load current stays constant.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/14-constant-current.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A is Tr + zener, B is 2 Tr (W1 swings load tops)
parts:
  W1: triangle 1,3 1,6 l=$\mathrm{W1}$
  M1: voltmeter 3,3 3,6 l=$\mathrm{CH1}$
  G1: ground 1,6
  VCC: vcc 5,5 5V
  RZ: resistor 5,5 5,8 1k
  DZ1: zener 5,12 5,8 5.1V
  RL1: resistor 7,3 7,5 680
  M2: voltmeter 9,3 9,5 l=$\mathrm{CH2}$
  Q1: npn 7,8
  RE: resistor 7,10 7,12 1.3k
  RL2: resistor 13,3 13,5 680
  RB: resistor 9,8 11,8 10k
  G2: ground 9,9
  Q2: npn 13,8
  Q3: npn 11,10 mirror
  RS: resistor 13,10 13,12 200
  VEE: vee 9,13 5V
wires:
  - 1,3 -- 3,3
  - 1,6 -- 3,6
  - 3,3 -- 7,3
  - 7,3 -- 9,3
  - 9,3 -- 13,3
  - 9,5 -- 7,5
  - 7,5 -- Q1.C
  - 5,8 -- Q1.B
  - Q1.E -- 7,10
  - 13,5 -- Q2.C
  - Q2.E -- 13,10
  - Q3.B -- 13,10
  - 9,8 -- 9,9
  - 11,8 -- Q2.B
  - Q3.C -- 11,8
  - Q3.E -- 11,12
  - 5,12 -- 7,12
  - 7,12 -- 9,12
  - 9,12 -- 11,12
  - 11,12 -- 13,12
  - 9,12 -- 9,13
style:
  grid: on
  pitch: 1.2
```

</details>

The power supply in Fig. 1 is ±5 V from the Supplies of the AD3 (V+ is +5 V, V− is VEE = −5 V). Dual supplies are used because a single 5 V supply cannot hold the voltages of the zener (5.1 V) and the transistor.
W1 swings the tops of the two loads `RL1` and `RL2` (680 Ω) at the same time. CH1 reads W1 and CH2 reads across `RL1` (differential). To look at B, move CH2 to `RL2`.

- **Current of A**: `RZ` (1 kΩ) passes about 5 mA through the zener. The 1N5231B is rated 5.1 V at 20 mA, so at 5 mA it is about 4.9 V (rough guide).
  The emitter is at VEE + 4.9 − 0.65 ≈ **−0.75 V**, and I ≈ 4.25 V / 1.3 kΩ ≈ **3.3 mA**. Across `RL1` there is 3.3 mA × 680 Ω ≈ **2.2 V**
- **Current of B**: V<sub>BE</sub> of Q3 at about 3 mA is about 0.61 V. I ≈ 0.61 V / 200 Ω ≈ **3.05 mA**, and across `RL2` there is about **2.07 V**.
  `RB` (10 kΩ) sends current into the base of Q2, and Q3 pulls out the excess
- **Compliance of A**: constant while the collector of Q1 (W1 − 2.2 V) is about 0.3 V above the emitter (−0.75 V). Down to W1 ≳ **1.6 V**
- **Compliance of B**: the emitter of Q2 is at VEE + 0.61 V ≈ −4.4 V, and the collector can go down to just above it. Constant down to W1 ≳ **−2 V**, so constant over the whole 0–5 V
- **Temperature**: for A, of V<sub>Z</sub> − V<sub>BE</sub> = 4.25 V, the V<sub>BE</sub> part (−2 mV/°C) and the temperature coefficient of V<sub>Z</sub> (about +0.03 %/°C at 5.1 V) matter,
  and the current changes by 0.1 %/°C or less (estimate). For B the 0.61 V V<sub>BE</sub> itself moves by −2 mV/°C, so **about −0.3 %/°C** (estimate)

A is robust against temperature but its working range is narrow; B has a wide working range but is weak against temperature. Warming Q3 with a finger shows the current through `RS` of B going down.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/14-constant-current.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Current sources A, B, bottom − rail −5 V
# Top + rail = +5 V (V+), top − rail = GND, bottom − rail = −5 V (V−, purple wires). The bottom + rail is not used
board: full
parts:
  RZ: resistor a8 +t8 1k
  DZ1: zener h5 h8 5.1V
  Q1: transistor g8(B) g9(C) g10(E) 2SC1815 cap=above:1,0
  RE: resistor j10 -b10 1.3k
  RL1: resistor h16 h9 680
  RL2: resistor i16 i23 680
  Q2: transistor g22(B) g23(C) g24(E) 2SC1815 cap=above:1,0
  Q3: transistor g28(B) g29(C) g30(E) 2SC1815
  RS: resistor j24 -b24 200
  RB: resistor a22 -t22 10k
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (V+, GND, CH1−)
    pins: [V+, GND, 1-]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (V−, W1, CH1, CH2)
    pins: [V-, 2-, W1, 1+, 2+]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.1- -- -t5 black
  - f8 -- e8 white
  - j5 -- -b5 purple
  - f22 -- e22 white
  - f29 -- e29 green
  - d29 -- d22 green
  - h24 -- h28 orange [v-10]
  - j30 -- -b30 purple
  - AD1.V- -- -b3 purple
  - AD1.2- -- j9 blue
  - AD1.W1 -- j16 yellow
  - AD1.1+ -- j17 orange
  - f17 -- f16 yellow
  - AD1.2+ -- j18 blue
  - g18 -- g16 blue
```

</details>

Fig. 2 is a full-size breadboard. The parts are lined up in the lower block. Take care: **the rails are used in three ways**.

- Top + rail = +5 V (V+ of the AD3, red), top − rail = GND (black), **bottom − rail = −5 V** (V− of the AD3, purple). The bottom + rail is not used
- **A (columns 5–10)**: insert Q1 **with the flat face away from you**; seen from the front it is B, C, E from the left (columns 8, 9, 10). The zener `DZ1` sits at `h5`–`h8` with its stripe (cathode) on column 8,
  and the anode column 5 goes to −5 V with a purple wire. Column 8 is carried to the upper block with a white wire and goes to +5 V through `RZ`. `RE` goes from column 10 to −5 V
- **W1 columns (columns 16, 17)**: W1 (yellow) goes into `j16` and 1+ of CH1 (orange) into `j17`, joined by `f17`–`f16`. 2+ of CH2 (blue) goes from `j18` through `g18`–`g16` to the same column.
  `RL1` (`h16`–`h9`) goes to the collector of Q1, and `RL2` (`i16`–`i23`) to the collector of Q2
- **B (columns 22–30)**: Q2 and Q3 also have the flat face away from you, B, C, E from the left. The orange wire `h24`–`h28` connects E of Q2 (column 24) to B of Q3 (column 28),
  and a green wire looping through row d of the upper block connects C of Q3 (column 29) to B of Q2 (column 22). `RB` goes from the top of column 22 to GND, `RS` from column 24 to −5 V, and E of Q3 to −5 V
- 2− of CH2 (blue) goes into `j9` (the bottom of the load of A). To measure B, move 2− to `j23`

## Instrument settings

The instrument is the AD3 oscilloscope (to compare the load voltage with W1 on the same time base). In Supplies set V+ to +5 V and V− to −5 V.
Set W1 to Triangle, 100 Hz, Amplitude 2.5 V, Offset 2.5 V (0–5 V). Set CH1 and CH2 to 1 V/div with Offset −4 V and the time base to 1 ms/div,
and trigger on CH1 falling at 2.5 V, moved to the left edge of the screen. CH2 is differential (2+ on W1, 2− at the bottom of the load) and reads the voltage across `RL` = current × 680 Ω.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/14-constant-current-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 A (Tr + zener), load current falls below W1 1.5 V
time: 1ms/div
trigger: ch1 falling 2.5V at -5div
ch1: {wave: triangle 100Hz 2.5V offset 2.5V, range: 1V/div, position: -4div}
ch2: {wave: ch1 | gain 0.874 | offset 0.877V | clip 0V 2.21V, range: 1V/div, position: -4div}
cursors: [0.98ms, 2.5ms]
measure: [vmax, vmin]
```

</details>

In Fig. 3, X1 is where W1 is 1.52 V, and CH2 (the load of A) starts to fall from here. At X2 (W1 = 0 V) it drops to 0.88 V (1.3 mA).
Moving 2− to `j23` gives Fig. 4, where CH2 (the load of B) stays a straight line at 2.07 V (3.05 mA).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/14-constant-current-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 B (2 Tr), load current constant down to W1 0 V
time: 1ms/div
trigger: ch1 falling 2.5V at -5div
ch1: {wave: triangle 100Hz 2.5V offset 2.5V, range: 1V/div, position: -4div}
ch2: {wave: dc 2.07V, range: 1V/div, position: -4div}
cursors: [0.98ms, 2.5ms]
measure: [vmax, vmin]
```

</details>

The CH2 values of Fig. 3 and Fig. 4 are the LTspice .dc readings (section below) drawn as a polyline. The point where A starts to fall is where Q1 enters saturation.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| DZ1 | Zener diode (0.5 W) | 1N5231B (5.1 V; about 4.9 V at 5 mA) |
| RZ | Resistor (1/4 W) | 1 kΩ (about 5 mA through the zener; 24 mW) |
| RE | Resistor (1/4 W) | 1.3 kΩ (14 mW) |
| RS | Resistor (1/4 W) | 200 Ω |
| RB | Resistor (1/4 W) | 10 kΩ |
| RL1, RL2 | Resistor (1/4 W) | 680 Ω (load; the current is read as a voltage) |
| Q1, Q2, Q3 | NPN transistor | 2SC1815 |
| — | Power supply | V+ (+5 V) and V− (−5 V) of the AD3 — dual supplies for the 5.1 V of the zener and the non-saturating range of B |

W1 supplies about 6.4 mA in total to the two loads, within the rough guide for the Wavegen of the AD3 (10 mA).

## Values to check

Measure DC with a multimeter, with W1 set to 5 V DC.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Across the zener (columns 5–8) | about 4.9 V | at 5 mA the zener voltage is a little lower than the rating (5.1 V at 20 mA) |
| Across `RE` of A | about 4.24 V | V<sub>Z</sub> − V<sub>BE</sub> |
| Across the load `RL1` of A (W1 = 5 V) | about 2.21 V (3.25 mA) | I = (V<sub>Z</sub> − V<sub>BE</sub>) / `RE` |
| Across `RS` of B | about 0.61 V | V<sub>BE</sub> of Q3 |
| Across the load `RL2` of B (W1 = 5 V) | about 2.07 V (3.05 mA) | I = V<sub>BE</sub> / `RS` |
| W1 at which the current of A drops by 1 % | about 1.6 V | the lower end of the compliance of A |
| Load voltage of A at W1 = 0 V | about 0.88 V | Q1 saturates and the current drops |
| Load voltage of B at W1 = 0 V | about 2.07 V | B stays constant even at 0 V |

## Verification with LTspice

`sim/14-constant-current.cir` runs a .dc sweep of W1 from −5 to +5 V and reads the voltages of the loads, `RE` and `RS`, and the W1 at which the load current drops by 1 %.
The transistors are the same 2SC1815 substitute model as in 2-3, and the zener is a model resembling the 1N5231B (an assumption set to give 4.9 V at 5 mA). Neither is a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Zener voltage / current | about 4.9 V / about 5 mA | 4.91 V / 5.09 mA | Match (the model was set that way) |
| Voltage across `RE` of A | about 4.25 V | 4.24 V | Match |
| Load current of A | about 3.3 mA | 3.25 mA (`RL1` 2.21 V) | Match |
| Voltage across `RS` of B | about 0.61 V | 0.611 V | Match |
| Load current of B | about 3.05 mA | 3.05 mA (`RL2` 2.07 V) | Match |
| W1 at which the current of A drops by 1 % | about 1.6 V | 1.56 V | Match |
| W1 at which the current of B drops by 1 % | about −2 V | −2.19 V | Match |
| Load voltage of A at W1 = 0 V | about 0.88 V | 0.877 V | The value in the text is read from LTspice |

</details>

The emitter of A is at −0.76 V and that of B at −4.39 V. Because the emitter of B is that much closer to VEE, its compliance is 3.7 V wider.
The temperature coefficient rows are estimates and were not run in LTspice (out of scope).

## Sources

Original work. The zener voltage and temperature coefficient are from the [Vishay 1N5221 series datasheet](https://www.vishay.com/docs/85588/1n5221.pdf) (Document Number 85588).

See also: [Current source (Wikipedia)](https://en.wikipedia.org/wiki/Current_source), [Zener diode (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ツェナーダイオード)
