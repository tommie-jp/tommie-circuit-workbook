---
book: circuits
chapter: 2
id: 2-18
title: IGBT Switch
tier: 200
source: 自作
era: 今
ja: c7c06cf0bc750af02f6d3ea82bc7a4d8daaac8af
---

# 2-18 IGBT Switch

An **IGBT** (insulated-gate bipolar transistor) is a device whose input is a MOSFET and whose output is a bipolar transistor.
Like a MOSFET, its gate is driven by voltage (it needs almost no current), and the main current is carried by a bipolar PNP. The terminals are gate (G), collector (C) and emitter (E).
It is the standard part where **hundreds of volts and tens of amperes** are switched: inverters (motors, air conditioners, trains, electric cars), induction cookers, welders and so on.

Compared with a MOSFET (2-5, 2-17), its character is clearly different.

- **On voltage**: in a MOSFET it is R<sub>DS(on)</sub> × I, and it approaches 0 V as the current gets smaller. An IGBT has one pn junction of the PNP in the path, so
  about 0.7 V remains however small the current is. At large currents the voltage grows slowly, and in the 600 V class the loss is smaller than in a MOSFET
- **Gate voltage**: the threshold is high, 4.0 to 6.5 V (IRGB4062D), and the datasheet values are specified at V<sub>GE</sub> = 15 V. **5 V logic cannot drive it**
- **Turning off**: the current trails off until the charge left in the PNP is gone (tail current). Switching faster than some tens of kHz is not its strength

In this exercise the IGBT works between the +5 V and −5 V (10 V) of the AD3 Supplies. We put 8.2 V on the gate to light an LED,
and check that about 0.7 V remains across C-E and that the LED does not light with about 4 V on the gate.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/18-igbt-switch.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 IGBT switch (emitter at -5 V, W1 gives gate 0 / 8 V)
parts:
  VCC: vcc 7,2 5V
  R1: resistor 7,2 7,4 820
  D1: led 7,4 7,5
  Q1: nigbt 7,7
  VEE: vee 7,10 5V
  W1: square 1,7 1,10 l=$\mathrm{W1}$
  G1: ground 1,10
  RG: resistor 1,7 3,7 2.2k
  M1: voltmeter 3,7 3,10 l=$\mathrm{CH1}$
  G2: ground 3,10
  RGE: resistor 5,7 5,9 10k
  M2: voltmeter 10,5 10,9 l=$\mathrm{CH2}$
wires:
  - 3,7 -- 5,7
  - 5,7 -- Q1.G
  - 7,5 -- Q1.C
  - Q1.E -- 7,9
  - 7,9 -- 7,10
  - 5,9 -- 7,9
  - 7,5 -- 10,5
  - 7,9 -- 10,9
style:
  grid: on
  pitch: 1.2
```

</details>

The power supply in Fig. 1 is the ±5 V of the AD3 Supplies. The emitter of the IGBT sits at VEE (−5 V), and the load (`R1` + red LED) connects from +5 V to the collector.
W1 is a −5 V / +5 V square wave (1 kHz) referred to GND, which the gate sees as a 0 V / 10 V swing. CH1 reads the gate (against GND) and CH2 the C-E voltage (differential).

- **Gate voltage**: the divider of `RG` (2.2 kΩ) and `RGE` (10 kΩ) gives V<sub>GE</sub> = 10 × 10 / 12.2 ≈ **8.2 V** (on) and **0 V** (off).
  `RGE` does the same job as the pull-down in 2-17: it takes the gate to the emitter when W1 is disconnected
- **Load current**: (10 V − LED 2.0 V − V<sub>CE</sub> 0.7 V) / 820 Ω ≈ **8.9 mA**. V+ and V− each supply about 45 mW
- **On V<sub>CE</sub>**: about **0.7 V** (one pn junction; rough guide). Switching the same 9 mA with a 2N7000 (2-5) leaves about 0.03 V, so at small currents the IGBT loses more than 20 times as much.
  The V<sub>CE(on)</sub> of the IRGB4062D is 1.60 V at 24 A (typical). The current grows 2,700 times but the voltage only 2.3 times
- **Driven by 5 V logic**: with W1 at −5 V / 0 V, V<sub>GE</sub> is 0 V / 4.1 V. That is just at the minimum threshold of 4.0 V, and with most units the LED does not light
- **Gate current**: the input capacitance C<sub>ies</sub> of the IGBT is 1490 pF (typical). The current peak at the moment W1 jumps 10 V is 10 V / 2.2 kΩ ≈ 4.5 mA, within the rough guide for W1 (10 mA).
  The time constant is about 2.7 µs, which looks the same as a jump at 1 kHz

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/18-igbt-switch.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 IGBT switch (bottom + rail +5 V, bottom − rail −5 V)
# Bottom + rail = +5 V (V+), bottom − rail = −5 V (V−, purple wires), top − rail = GND (black wires). The top + rail is not used
board: half
parts:
  Q1: transistor/to220 f8(G) f9(C) f10(E) IRGB4062D cap=right
  RG: resistor g3 g8 2.2k
  RGE: resistor j7 -b7 10k
  D1: led g13(A) g9(K) red i=8.9mA vf=2.0V
  R1: resistor j13 +b13 820
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (GND, CH1−)
    pins: [GND, 1-]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (V+, V−, W1, CH1+, CH2)
    pins: [W1, 1+, 2+, 2-, V-, V+]
wires:
  - AD.GND -- -t2 black
  - AD.1- -- -t6 black
  - AD1.W1 -- j3 yellow
  - h8 -- h7 orange
  - AD1.1+ -- i8 blue
  - AD1.2+ -- i9 green
  - j10 -- -b10 purple
  - AD1.2- -- -b11 green
  - AD1.V- -- -b16 purple
  - AD1.V+ -- +b20 red
```

</details>

Fig. 2 places the parts in the lower block and makes **the bottom + rail +5 V and the bottom − rail −5 V**. The top − rail is used only for GND (the GND of the AD3 and the 1− of CH1).

- **Q1 (IRGB4062D, TO-220)**: with the printed face toward you, G, C, E from the left (columns 8–10, the TO-220AB order in the datasheet). No heat sink is needed (the loss is about 6 mW)
- **Gate (column 8)**: `RG` (`g3`–`g8`) comes from W1 (`j3`). The orange wire `h8`–`h7` crosses to column 7, where `RGE` goes to the −5 V rail. The 1+ of CH1 (blue) is at `i8`
- **Collector (column 9)**: the red LED (cathode on column 9, anode on column 13), and `R1` from column 13 to the +5 V rail. The 2+ of CH2 (green) is at `i9`
- **Emitter (column 10)**: a purple wire to the −5 V rail. The 2− of CH2 (green) also goes to the −5 V rail (measuring C-E differentially)
- The pins of a TO-220 are thick for the holes of a breadboard. Do not push them all the way in; insert them shallowly and check the contact

## Instrument settings

The instrument is the AD3 oscilloscope (to read the on and off voltages as waveforms). In Supplies set V+ to +5 V and V− to −5 V. Set W1 to Square, 1 kHz, Amplitude 5 V, Offset 0 V (−5 V / +5 V).
Set CH1 to 2 V/div, CH2 to 2 V/div with Offset −4 V, the time base to 200 µs/div, and trigger on the rising edge of CH1 at 0 V. Show the Minimum of CH2 (the on V<sub>CE</sub>) with Measure.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/18-igbt-switch.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Gate +3.2 V (VGE 8.2 V) turns on, C-E drops to 0.71 V
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: square 1kHz 4.1V offset -0.9V, range: 2V/div}
ch2: {wave: ch1 | invert | gain 0.9354 | offset 3.703V, range: 2V/div, position: -2div}
measure: [vmax, vmin, freq]
```

</details>

CH1 in Fig. 3 is −5 V and +3.2 V (V<sub>GE</sub> 0 V and 8.2 V). While CH1 is high, CH2 (C-E) drops to 0.71 V and the LED lights.
The upper 8.38 V of CH2 is the 10 V across the off IGBT through the LED, less about 1.6 V left on the LED because only µA flows in it (a calculated value with the 1 MΩ input of CH2 as the load).

**Checking that 5 V does not drive it**: set the Amplitude of W1 to 2.5 V and the Offset to −2.5 V (−5 V / 0 V). V<sub>GE</sub> rises only to 4.1 V,
CH2 stays at 8.4 V and the LED does not light (a unit with a low threshold glows faintly). Raise the Offset little by little and read the threshold from the W1 voltage at which the LED starts to light.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | IGBT (TO-220AB) | IRGB4062DPbF (600 V, 24 A, V<sub>GE(th)</sub> 4.0 to 6.5 V) |
| RG | Resistor (1/4 W) | 2.2 kΩ |
| RGE | Resistor (1/4 W) | 10 kΩ |
| R1 | Resistor (1/4 W) | 820 Ω (65 mW at 8.9 mA) |
| D1 | LED (red, 5 mm) | V<sub>F</sub> ≈ 2.0 V |
| — | Power supply | V+ (+5 V) and V− (−5 V) of the AD3 — the emitter sits at −5 V to put more than 5 V on the gate of the IGBT |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| V<sub>GE</sub> when on | about 8.2 V | the divider of `RG` and `RGE` |
| V<sub>CE</sub> when on (Minimum of CH2) | about 0.7 V | one pn junction remains (0.03 V for the MOSFET in 2-5) |
| Load current (voltage across `R1` / 820 Ω) | about 8.9 mA | the LED lights |
| V<sub>CE</sub> when off (CH2) | about 8.4 V | about 1.6 V remains because of the µA leakage through the LED |
| With W1 at −5 V / 0 V (V<sub>GE</sub> 4.1 V) | the LED does not light (V<sub>CE</sub> stays at about 8.4 V) | 5 V logic is not enough |

## Verification with LTspice

With `sim/18-igbt-switch.cir`, V<sub>GE</sub> was swept over 0, 4.1, 5, 5.5, 6 and 8.2 V, and the C-E voltage and the load current were read.
LTspice has no IGBT part, so it is modeled by an equivalent circuit in which a MOSFET drives the base current of a PNP (threshold 5.2 V assumed, the middle of the 4.0 to 6.5 V in the IRGB4062D datasheet).
The LED uses the same assumption as 2-5, and CH2 is a 1 MΩ load. None of this is a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| On V<sub>CE</sub> (V<sub>GE</sub> 8.2 V) | about 0.7 V | 0.708 V | Match (set by the V<sub>BE</sub> of the PNP in the model) |
| Load current | about 8.9 mA | 8.89 mA | Match |
| Off V<sub>CE</sub> (with the 1 MΩ of CH2 as the load) | about 8.4 V | 8.38 V | Match |
| V<sub>GE</sub> 4.1 V / 5 V | does not light | 0.01 mA for both, V<sub>CE</sub> 8.38 V | Match (with the 5.2 V threshold model) |
| V<sub>GE</sub> 5.5 V / 6 V | — | 8.89 mA, V<sub>CE</sub> 0.71 V | At 9 mA it saturates as soon as the threshold is passed |

</details>

The 0.7 V on V<sub>CE</sub> comes from how the equivalent circuit is built; the V<sub>CE(on)</sub> of the real part at small currents is not in the datasheet graphs (which start at a few A).
It is a value to rewrite after measuring the real part. The tail current is small at 9 mA and cannot be seen on the AD3, so it was not simulated here (out of scope).

## Sources

Original work. The IGBT values and pin order are from the [Infineon IRGB4062DPbF datasheet](https://www.infineon.com/dgdl/irgb4062dpbf.pdf) (V<sub>GE(th)</sub>, V<sub>CE(on)</sub>, C<sub>ies</sub>, G C E of the TO-220AB).

See also: [Insulated-gate bipolar transistor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/絶縁ゲートバイポーラトランジスタ)
