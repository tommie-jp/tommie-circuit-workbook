---
book: circuits
chapter: 12
id: 12-10
title: Solar Garden Light
tier: 200
source: 自作
board: PF
era: 今
ja: 54264c3fd15e632aed1127229f7ccdc781f658d3
---

# 12-10 Solar Garden Light

A light you stick in the garden: by day it charges a battery from a solar cell, and when it gets dark it turns on an LED by itself. Commercial ones are built around a single dedicated IC,
but here the same job is done with two transistors. There are two ideas: **charge the battery from the solar cell through a diode** (5-13, solar cells and storage),
and **use the voltage of the solar cell as a light sensor and light the LED only when it is dark** (8-18, a solar cell as a light sensor).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/circuit/10-solar-garden-light.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Solar cell charges by day, Q2 lights LED in the dark
parts:
  PV1: solar 1,3 1,5 l=$\mathrm{PV1}$
  G1: ground 1,5
  D1: schottky 2,3 2,1 1N5819
  R2: resistor 3,3 4.5,3 100k
  R3: resistor 4.5,3 4.5,5 100k
  G2: ground 4.5,5
  Q1: npn 5.5,3
  G3: ground 5.5,5
  R4: resistor 6.5,1 6.5,2.25 10k
  Q2: npn 8,3
  G4: ground 8,5
  R5: resistor 8,1 8,1.75 47
  D2: led 8,1.75 8,2.5 white
  BT1: battery 10,1 10,3 3.6V l=$\mathrm{BT1}$
  G5: ground 10,3
wires:
  - 1,3 -- 2,3 -- 3,3
  - 2,1 -- 6.5,1 -- 8,1 -- 10,1
  - 4.5,3 -- Q1.B
  - Q1.E -- 5.5,5
  - Q1.C |- 6.5,2.25
  - 6.5,2.25 -- 7,2.25 -- 7,3 -- Q2.B
  - Q2.C -- 8,2.5
  - Q2.E -- 8,5
style:
  grid: on
```

</details>

- Day: the current from PV1 (a solar cell; a small one with an open-circuit voltage of around 5 V as a rough guide) charges BT1 (3 nickel-metal hydride cells, 3.6 V) through D1 (1N5819).
  At night the voltage of PV1 falls to near 0 V, but D1 stops current flowing back from the battery into the solar cell
- R2 and R3 (100 kΩ each) halve the voltage of PV1 and feed it to the base of Q1. While it is bright, Q1 is on and pulls the base of Q2 to GND, so the LED is off
- When it gets dark and the voltage of PV1 drops below about 1.3 V (the base below about 0.65 V), Q1 turns off, R4 (10 kΩ) feeds current into the base of Q2, and Q2 turns on.
  About 9.5 mA flows through the white LED (D2) via R5 (47 Ω) (LTspice, below)
- If the short-circuit current of the solar cell is 1/10 of the battery capacity or less (200 mA or less for a 2000 mAh battery), a nickel-metal hydride battery may be charged continuously without stopping (the idea of 5-13).
  Here a small solar cell with a short-circuit current of 100 mA or less is used

## Building it on a perfboard

It is a project left outdoors, so it is built on a perfboard. The solar cell and the battery connect by wires to pin headers (PV1, BT1).

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/perfboard/10-solar-garden-light.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
title: Fig. 2 Perfboard (component side), yellow circles for AD3
points:
  BAT: a17
  GND: a5
parts:
  PV1: sip2 b7
  D1: schottky b12 b16 1N5819
  R2: resistor e9 i9 100k
  R3: resistor i8 i6 100k
  Q1: transistor m8 l8 k8 2SC1815
  R4: resistor l16 l12 10k
  Q2: transistor r8 q8 p8 2SC1815
  D2: led q14 q11 white i=9.5mA vf=3.0V
  R5: resistor s16 s14 47
  BT1: sip2 w10
wires:
  - BAT -- b17 red
  - b17 -- l17 red
  - l17 -- s17 red
  - s17 -- w17 red
  - GND -- c5 black
  - c5 -- i5 black
  - i5 -- m5 black
  - m5 -- r5 black
  - r5 -- x5 black
  - b16 -- b17 red
  - b7 -- b9
  - b9 -- b12
  - b9 -- e9
  - c7 -- c5 black
  - i9 -- i8
  - i6 -- i5 black
  - i9 -- k9
  - k9 -- k8
  - m8 -- m5 black
  - l16 -- l17 red
  - l12 -- l11
  - l11 -- l8
  - l11 -- p11
  - p11 -- p8
  - r8 -- r5 black
  - s16 -- s17 red
  - s14 -- q14
  - q11 -- q9
  - q9 -- q8
  - w10 -- w17 red
  - x10 -- x5 black
notes:
  - mark a17 yellow
  - mark a5 yellow
  - mark b9 yellow
  - mark q9 yellow
  - text a17 red large bold right: V+
  - text b4 red large bold center: GND
  - text d10 red large bold center: W1, 1+
  - text q10 red large bold right: 2+
```

</details>

- The figure is seen from the component side. Row 17 at the top is battery +, and row 5 at the bottom is GND. On PV1 (b7, c7), pin 1 is + of the solar cell and pin 2 is −. On BT1 (w10, x10), pin 1 is also +
- The + of PV1 (b7) goes up column B and branches at b9: upward through D1 (b12 to b16, stripe at the top = cathode at the top) to battery +, and to the right to R2 (e9 to i9)
- From the junction of R2 and R3 (i8 to i6) at i9 to the base of Q1 (k8). Q1 and Q2 (2SC1815) are inserted in the order E C B from the right (Q1 at m8, l8, k8; Q2 at r8, q8, p8)
- The collector of Q1 (l8) goes up column L and through R4 (l12 to l16) to battery +. From l11 partway up, row 11 carries it to the right to the base of Q2 (p8)
- From R5 (s16 to s14) to the anode of D2 (q14), and from the cathode of D2 (q11) to the collector of Q2 (q8)
- **When checking with the AD3**: instead of the battery, set V+ of Supplies to 3.6 V and connect it to a17, and GND to a5. Instead of the solar cell, clip W1 to the + side of PV1 (b9).
  W1 is kept within 0 to 3.3 V and does not exceed V+ (3.6 V), so it does not push current into V+ through D1. Clip Scope 1+ to b9 and 2+ to the collector of Q2 (q9)
- The current is about 10 mA for the LED at night, within the limits of Supplies on the AD3 and of the perfboard

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| PV1 | Solar cell (connected to a 2-pin header) | Small one, open circuit around 5 V, short circuit 100 mA or less |
| BT1 | Nickel-metal hydride battery (connected to a 2-pin header) | AA × 3 (3.6 V) |
| D1 | Schottky diode | 1N5819 |
| Q1, Q2 | NPN transistor | 2SC1815 |
| D2 | LED | White, 5 mm |
| R2, R3 | Resistor | 100 kΩ |
| R4 | Resistor | 10 kΩ |
| R5 | Resistor (LED current limiting) | 47 Ω |
| — | Power | 3.6 V (battery; the battery voltage is the subject, so not 5 V). When checking, V+ of the AD3 at 3.6 V |
| — | Instruments | W1 on the Analog Discovery 3 (in place of the solar cell, a 0 to 3.3 V triangle wave) and Scope (1+ = W1, 2+ = collector of Q2) |

## Instrument settings

The instrument is the AD3. Instead of the solar cell, W1 outputs a 0 to 3.3 V triangle wave (period 4 s), which runs evening to morning at high speed.
Check that **when W1 drops below 1.3 V, the collector of Q2 falls and the LED lights**.

| Item | Value |
| --- | --- |
| Power | V+ of Supplies at 3.6 V (in place of the battery) |
| W1 | Triangle wave 0.25 Hz, 0 to 3.3 V (amplitude 1.65 V, offset 1.65 V) |
| CH1 (1+) | W1 (+ of PV1). 1 V/div, 0 V half a division above the center |
| CH2 (2+) | Collector of Q2. 1 V/div, 0 V half a division up from the bottom |
| Time range | 500 ms/div |
| Trigger | Falling edge of CH1, 1.3 V. Place the trigger point three divisions from the left |
| Cursors | X1 at 0.5 s (dark), X2 at 2.5 s (bright) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/scope/10-solar-garden-light.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 W1 below 1.3 V, Q2 collector falls (LED on)
time: 500ms/div
trigger: ch1 falling 1.3V at -2div
ch1: {wave: triangle 0.25Hz 1.65V offset 1.65V, range: 1V/div, position: 0.5div}
ch2: {wave: = 0.15V + 1.75V * step(ch1 - 1.33V), range: 1V/div, position: -3.5div}
cursors: [0.5s, 2.5s]
measure: [vmax, vmin]
```

</details>

- In the figure, CH2 is at 0.15 V only while W1 is below 1.33 V (Q2 is saturated and the LED is lit). While W1 is higher, it is about 1.9 V (the voltage at which the LED passes hardly any current; it depends on the LED and the temperature)
- The threshold for turning on and the threshold for turning off are almost the same (there is no hysteresis), so in the dim light of evening the LED brightens little by little. The figure shows an ideal switchover
- The voltage of a real solar cell changes roughly logarithmically with brightness and stays fairly high even on a cloudy day. It drops below 1.3 V only after sunset (rough guide)

## Values to check

| What to check | Expected value |
| --- | --- |
| Shine light on the solar cell | The LED goes off. Charging current flows into the battery (check with the multimeter on a current range in series with D1) |
| Cover the solar cell with your hand | The LED lights |
| LED current at night | About 9.5 mA (voltage across R5 ÷ 47 Ω, calculated value) |
| Current drawn from the battery at night | About 10 mA (LED and R4). About 200 hours with a 2000 mAh battery |

## Verification with LTspice

`sim/10-solar-garden-light.cir` runs a DC sweep of the solar cell voltage from 0 to 3.3 V. The battery is a 3.6 V source, the solar cell an ideal voltage source,
Q1 and Q2 are substitutes for the 2SC1815, and the white LED is an assumed model of about 3.0 V at 10 mA. These are not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Threshold where the LED goes off (below 2 mA) | about 1.3 V | 1.33 V | Agrees |
| LED current and LED voltage at night (0 V) | about 9.5 mA, about 3.0 V | 9.50 mA, 3.00 V | Agrees |
| Collector of Q2 at night | about 0.15 V | 0.155 V | Agrees |
| Current drawn from the battery at night | about 10 mA | 9.82 mA | Agrees |
| LED current and collector of Q2 by day (3.3 V) | nearly 0, about 1.9 V | 2 pA, 1.91 V | Agrees (the collector value depends on the LED model) |

</details>

## Sources

Original work.

See also: [Solar cell (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/太陽電池), [Nickel-metal hydride battery (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ニッケル・水素充電池)
