---
book: circuits
chapter: 1
id: 1-16
title: The Nonlinear Lamp — Temperature Coefficient of Resistance
tier: 200
source: 自作
board: BB
ja: f1682a07ee69261bf602f1d91216063268329989
---

# 1-16 The Nonlinear Lamp — Temperature Coefficient of Resistance

With the resistors used since 1-1, doubling the voltage doubles the current (**linear**). An incandescent lamp does not behave that way.
The filament of a lamp (a thin tungsten wire) is heated by the current to nearly 2000 °C and glows. The resistance of a metal rises as its temperature rises
(**positive temperature coefficient**), so the higher the voltage, the higher the resistance, and the current does not rise as much as the voltage.

- **When cold**, the resistance is **about 1/10** of that when glowing. A lamp that measures about 12 Ω with a multimeter (almost no current flows, so it stays cold) becomes 120 Ω at 5 V
- So at the moment it is switched on, a large current set by the cold resistance (**inrush current**) flows, and it falls to the rated current during the tens of ms it takes the filament to warm up.
  This is why a lamp usually burns out "at the moment it is switched on"
- The resistance of tungsten is roughly proportional to the absolute temperature to the 1.2 power (a rough guide). From the ratio of resistances, the temperature while glowing can be estimated

In this exercise you change the resistor in series with a 5 V lamp to plot **the relation between voltage and current (V–I characteristic)** point by point, and capture the **inrush current** at the moment of switching on with an oscilloscope.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/circuit/16-lamp-nonlinear.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Lamp V-I (change RX) and inrush current (press SW1)
parts:
  VCC: vcc 2,1 5V
  SW1: button 2,1 4,1
  RX: resistor 4,1 6,1 l=$\mathrm{R_X}$
  LP1: lamp 7,2 7,4
  RS: resistor 7,4 7,6 10
  G1: ground 7,6
  M2: voltmeter 9,2 9,4 l=$\mathrm{CH2}$
  M1: voltmeter 11,4 11,6 l=$\mathrm{CH1}$
  G2: ground 11,6
wires:
  - 6,1 -- 7,1
  - 7,1 -- 7,2
  - 7,2 -- 9,2
  - 7,4 -- 9,4
  - 9,4 -- 11,4
style:
  grid: on
  pitch: 1.2
```

</details>

The supply is a 5 V USB AC adapter. Current flows in the lamp only while `SW1` (a push button) is pressed. `RS` (10 Ω) is a sense resistor for reading the current;
CH1 reads the voltage across `RS` (current × 10 Ω), and CH2 the voltage across the lamp (measured differentially). `RX` is the resistor changed to take the points of the V–I characteristic; for capturing the inrush current it is replaced by a wire (0 Ω).

- **Glowing at 5 V** (`RX` = 0): the lamp has 4.62 V across it and 38 mA flowing. Its resistance is 4.62 / 0.0383 = **120 Ω**
- The current at the moment of pressing, set by the **cold resistance** (assumed 12 Ω) and `RS` 10 Ω, is 5 / 22 = **0.23 A** (about 6 times the rating)
- With `RX` at 470 Ω the current is 10 mA, and the lamp is at 0.22 V and **22 Ω**. It hardly glows, and its resistance is close to the cold value

The numbers are values calculated with a model assuming a lamp "rated 5 V, 40 mA, 12 Ω when cold" (LTspice below). Measure your lamp with a multimeter first, and use them as a rough guide for comparison.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/breadboard/16-lamp-nonlinear.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 USB-C 5 V through SW1 to RX, LP1 and RS below
board: half
parts:
  J1: usb-c/female e3 e4 e5 e6
  SW1: button @ e9
  RX: resistor h11 h15 l=Rx
  LP1: lamp i15 i19
  RS: resistor h19 h23 10
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope only)
    pins: [2+, 2-, 1+, 1-]
wires:
  - a3 -- -t3 black
  - a6 -- +t6 red
  - +t9 -- a9 red
  - -t29 -- -b29 black
  - AD.2+ -- j15 blue
  - AD.2- -- j19 green
  - g19 -- g20 orange
  - AD.1+ -- j20 orange
  - j23 -- -b23 black
  - AD.1- -- -b25 black
```

</details>

- **Power**: connect a 5 V AC adapter (0.5 A or more) to the USB-C receptacle board (`J1`). GND (column 3) goes to the − rail and VBUS (column 6) to the + rail. D+ and D− (columns 4 and 5) are not used
- **The push button** `SW1` straddles the gap at columns 9 to 11. The upper-block side (above columns 9 and 11) and the lower-block side (below columns 9 and 11) connect only while it is pressed.
  The upper column 9 is connected to the + rail, so pressing brings 5 V to columns 9 and 11 of the lower block
- In the lower block, `RX` runs from column 11 to column 15, the lamp `LP1` from column 15 to column 19, `RS` from column 19 to column 23, and column 23 goes to the bottom − rail. The top and bottom − rails are joined at column 29
- CH2 is across the lamp (2+ on column 15, 2− on column 19). 1+ of CH1 is on the top of `RS` (column 19 carried over to column 20), and 1− on GND
- **To make RX 0**, pull out `RX` and join columns 11 and 15 with a wire

The largest current is the 0.23 A at the moment of pressing (a few ms), below the 300 mA peak rating of one breadboard hole. In the steady state it is 38 mA.
The 0.23 A inrush exceeds the guide for Supplies on USB power (1 W for both rails, 200 mA at 5 V), so to protect the AD3 the supply is a USB AC adapter. Only the Scope of the AD3 is used.

## Instrument settings

The instrument is the AD3 Scope. It captures the change in current over the tens of ms from the moment of pressing, once (Single). The points of the V–I characteristic can also be taken with a multimeter.

| Item | Value |
| --- | --- |
| Scope CH1 (RS, current × 10 Ω) | DC, 500 mV/div, Position −3 div |
| Scope CH2 (across the lamp) | DC, 1 V/div, Position −3 div |
| Time | 10 ms/div, trigger point 1 division from the left of the screen |
| Trigger | CH1 rising, 0.2 V, Single |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/scope/16-lamp-nonlinear.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Press SW1, I 0.23 A to 38 mA, lamp 2.7 V to 4.6 V
time: 10ms/div
trigger: ch1 rising 200mV at -4div
ch1: {wave: = step(t) * (0.383V + 0.99V * exp(-t/3.03ms) + 0.90V * exp(-t/15.3ms)), range: 500mV/div, position: -3div}
ch2: {wave: = step(t) * 5V - ch1, range: 1V/div, position: -3div}
cursors: [10ms, 50ms]
measure: [vmax]
```

</details>

CH1 in Fig. 3 jumps to 2.27 V (= 227 mA × 10 Ω, Vmax) at the moment of pressing, and falls to 0.89 V (89 mA, X1) at 10 ms and 0.42 V (42 mA, X2) at 50 ms (calculated values).
CH2 goes the other way, rising from 2.7 V for the cold lamp to 4.6 V as it warms up. The curves are two exponentials fitted to the result of the LTspice model, and the times are a rough guide that changes with the size of the lamp.
If you press again before the filament has fully cooled (within 1 second), the inrush current is small.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| LP1 | Miniature lamp (grain-of-wheat lamp or similar) | Rated about 5 V, 40 mA (a 6 V type also works). Measure its cold resistance with a multimeter beforehand |
| RS | Resistor (1/2 W) | 10 Ω (15 mW steady. The 0.5 W at the moment of pressing lasts a few ms) |
| RX | Resistor (1/4 W) | 22 Ω, 47 Ω, 100 Ω, 220 Ω, 470 Ω (to take the points of the V–I characteristic. A wire, 0 Ω, for the inrush current) |
| SW1 | Tactile switch | 1 |
| J1 | USB-C receptacle DIP breakout board | 1 |
| — | Power supply | 5 V USB AC adapter (0.5 A or more). Because the inrush current exceeds the AD3 Supplies |

## Values to check

Each time you change `RX`, hold SW1 down for about 1 second and read CH2 (the lamp voltage) and CH1 (÷ 10 Ω gives the current) once they settle.

| RX | Lamp voltage | Current | Lamp resistance | Filament temperature (rough guide) |
| --- | --- | --- | --- | --- |
| 470 Ω | 0.22 V | 10.0 mA | 22 Ω | about 490 K (220 °C) |
| 220 Ω | 1.03 V | 17.3 mA | 59 Ω | about 1140 K |
| 100 Ω | 2.18 V | 25.6 mA | 85 Ω | about 1540 K |
| 47 Ω | 3.21 V | 31.5 mA | 102 Ω | about 1780 K |
| 22 Ω | 3.88 V | 34.9 mA | 111 Ω | about 1920 K |
| 0 Ω | 4.62 V | 38.3 mA | 120 Ω | about 2050 K (1780 °C) |
| Cold (multimeter) | — | — | 12 Ω | room temperature (300 K) |

The temperature is a rough guide worked back from the resistance ratio with R / R<sub>cold</sub> = (T / 300 K)<sup>1.2</sup> (values of the assumed model).
Raising the voltage 21 times (0.22 → 4.62 V) raises the current only 3.8 times (10 → 38 mA). As "a resistor that does not let the current change much", the lamp has long been used
as a part that steadies the amplitude of oscillator circuits (amplitude stabilization of the Wien bridge oscillator circuit in Chapter 4).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/graph/16-lamp-nonlinear.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Lamp V-I (calculated), not a straight line, flattens
x: Lamp voltage V 0..5
y:
  - Current mA 0..50
  - Lamp resistance Ω 0..140
lines:
  Lamp mA:
    - 0 0
    - 0.218 9.96
    - 1.025 17.28
    - 2.184 25.60
    - 3.206 31.48
    - 3.883 34.90
    - 4.617 38.31
  120 Ω resistor mA: 1000*x/120
  Lamp resistance Ω:
    - 0 12
    - 0.218 21.9
    - 1.025 59.3
    - 2.184 85.3
    - 3.206 101.8
    - 3.883 111.3
    - 4.617 120.5
notes:
  - mark 4.617
  - mark 1.025
```

</details>

The upper panel of Fig. 4 is the current, compared with the straight line of a 120 Ω resistor, which gives the same current at the same 4.62 V. The lower panel is the lamp resistance, which rises from 12 Ω to 120 Ω with the voltage.

## Verification with LTspice

`sim/16-lamp.cir` represents the lamp with the model "resistance = 12 Ω × (T / 300 K)<sup>1.2</sup>, power lost by radiation ∝ T<sup>4</sup> − 300<sup>4</sup>, thermal time constant about 20 ms"
(an assumption; the coefficients were chosen to give about 5 V, 40 mA; not a measurement), and runs a .tran that applies 5 V at t = 1 ms, for six values of `RX`.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Current at the moment of pressing (RX 0) | 0.23 A | 227 mA | Match |
| Current after 10 ms and 50 ms | 89 mA, 42 mA | 88.8 mA, 42.2 mA | Match |
| Voltage, current and resistance after 1 s (RX 0) | 4.62 V, 38.3 mA, 120 Ω | 4.617 V, 38.31 mA, 120.5 Ω | Match |
| Voltage and current with RX 470 Ω | 0.22 V, 10.0 mA | 0.218 V, 9.96 mA | Match |
| Points of Fig. 4 (RX 22 to 220 Ω) | the values in the table | The values in the table are the LTspice values after 1 s themselves | Match |
| Inrush current with RX 220 Ω | (for reference) | 20.7 mA → 17.3 mA (the cold resistance is small compared with 220 Ω, so there is almost no inrush) | — |

</details>

The curves of Fig. 3 are two exponentials (3.0 ms and 15.3 ms) fitted to 11 points of the RX 0 current, and agree with LTspice within 1 mA at every point.

## Sources

Original work.

See also: [Incandescent light bulb (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/白熱電球), [Incandescent light bulb (Wikipedia)](https://en.wikipedia.org/wiki/Incandescent_light_bulb), [Temperature coefficient (Wikipedia)](https://en.wikipedia.org/wiki/Temperature_coefficient)
