---
book: circuits
chapter: 12
id: 12-7
title: Battery Checker
tier: 200
source: 自作
board: PF
ja: ab37b5c205f8829a966f1f4f825a49c135090b7d
---

# 12-7 Battery Checker

The battery level checker of 5-12 read the voltage of the battery with nothing connected (open circuit). But as an alkaline battery is used up, its open-circuit voltage does not drop much;
instead **the resistance inside it (the internal resistance) rises**. The voltage falls as soon as current is drawn, so the open-circuit voltage alone can mislead you into thinking "it is still good".
So in this exercise you build a project that connects a 33 Ω load to the battery only while button S1 is held, and reads **the voltage while current flows** on 4 levels of LEDs.
The comparisons are made by the 4 circuits of an LM324, and the thresholds are 1.3, 1.2, 1.1 and 1.0 V.

| Battery voltage while pressed | D1 green (1.3 V) | D2 green (1.2 V) | D3 yellow (1.1 V) | D4 red (1.0 V) | Reading |
| --- | --- | --- | --- | --- | --- |
| Above 1.33 V | On | On | On | On | Nearly new |
| 1.22–1.33 V | Off | On | On | On | Still plenty |
| 1.12–1.22 V | Off | Off | On | On | About half |
| 1.02–1.12 V | Off | Off | Off | On | Replace soon |
| Below 1.02 V | Off | Off | Off | Off | Used up |

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/circuit/07-battery-checker.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Battery under 33 Ω vs 1.3, 1.2, 1.1, 1.0 V on LM324
parts:
  VCC: vcc 3,1 5V
  RA: resistor 3,1 3,3 36k
  RB: resistor 3,3 3,4.5 1k
  RC: resistor 3,4.5 3,6 1k
  RD: resistor 3,6 3,7.5 1k
  RE: resistor 3,7.5 3,9.5 10k
  G1: ground 3,9.5
  U1B: opamp 8,3.38 +up
  U1A: opamp 8,4.88 +up
  U1D: opamp 8,6.38 +up
  U1C: opamp 8,7.88 +up
  D1: led 12.5,3.38 10.5,3.38 green
  R1: resistor 14,3.38 12.5,3.38 330
  VCC: vcc 14,3.38 5V
  D2: led 12.5,4.88 10.5,4.88 green
  R2: resistor 14,4.88 12.5,4.88 330
  VCC: vcc 14,4.88 5V
  D3: led 12.5,6.38 10.5,6.38 yellow
  R3: resistor 14,6.38 12.5,6.38 330
  VCC: vcc 14,6.38 5V
  D4: led 12.5,7.88 10.5,7.88 red
  R4: resistor 14,7.88 12.5,7.88 330
  VCC: vcc 14,7.88 5V
  BT1: battery 5,10.5 5,12 l=$\mathrm{BT1}$
  G2: ground 5,12
  S1: button 7.5,10.5 7.5,11.5 l=$\mathrm{S1}$
  RL: resistor 7.5,11.5 7.5,13 33 l=$R_\mathrm{L}$
  G3: ground 7.5,13
wires:
  - 3,3 -| U1B.+
  - 3,4.5 -| U1A.+
  - 3,6 -| U1D.+
  - 3,7.5 -| U1C.+
  - 6,3.76 -| U1B.-
  - 6,5.26 -| U1A.-
  - 6,6.76 -| U1D.-
  - 6,8.26 -| U1C.-
  - 6,3.76 -- 6,5.26 -- 6,6.76 -- 6,8.26 -- 6,9.5
  - 6,9.5 -- 5,9.5 -- 5,10.5
  - 6,9.5 -- 7.5,9.5 -- 7.5,10.5
  - U1B.out -- 10.5,3.38
  - U1A.out -- 10.5,4.88
  - U1D.out -- 10.5,6.38
  - U1C.out -- 10.5,7.88
style:
  grid: on
spice:
  U1B: vp=5 vn=0
  U1A: vp=5 vn=0
  U1D: vp=5 vn=0
  U1C: vp=5 vn=0
```

</details>

- Voltage divider: 5 V across the total of 49 kΩ of RA (36 kΩ), RB, RC, RD (1 kΩ each) and RE (10 kΩ) passes 0.102 mA, and the thresholds from the top are 1.327, 1.224, 1.122 and 1.020 V (the same idea as 5-12, with one more level)
- **The battery goes to the − input and the threshold to the + input**. When the battery is higher than the threshold, the output falls Low and sinks current from 5 V through R (330 Ω) and the LED into the output, so the LED lights.
  Compared with 5-12, + and − are swapped and the LED is on the 5 V side. This way the four LEDs can be run side by side from the 5 V track at the top of the board (Fig. 2 below)
- The LED current is (5 V − V<sub>F</sub> − output Low) ÷ 330 Ω, about 8 to 9 mA (LTspice; the Low output of the LM324 rises as it sinks current, so a real part gives a little less). While an LED is off, the output is High at about 3.5 V, the LED gets only 1.5 V and does not light
- **S1 and R<sub>L</sub>**: pressing S1 connects R<sub>L</sub> (33 Ω). With a new AA battery (1.55 V, internal resistance about 0.2 Ω, a rough guide) the current is 47 mA, and the power in R<sub>L</sub> is 1.54 V × 47 mA ≈ 72 mW.
  This is less than half the rating of a 1/4 W resistor (125 mW), so it does not get hot even if held down. Press it only for the few seconds it takes to read (so as not to drain the battery)
- Example of a used battery (an assumption): with 1.35 V open circuit and an internal resistance of 4.7 Ω, pressing gives 1.35 V × 33 ÷ (33 + 4.7) ≈ 1.18 V. Before pressing, all four light; pressing reduces it to two.
  The internal resistance reads as (before pressing − after pressing) ÷ current = 0.17 V ÷ 36 mA ≈ 4.7 Ω
- The power pins of the LM324 (pin 4 to 5 V, pin 11 to GND) are not drawn in the figure. U1A to U1D are circuits 1 to 4 of the LM324 (the pin numbers are in the description of Fig. 2)

## Building it on a perfboard

It is a project to keep at hand, so it is built on a perfboard. There are about 20 parts, which do not fit on 5×7 cm, so the next size, 9×7 cm (a 7×9 cm board used sideways), is used.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/perfboard/07-battery-checker.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
title: Fig. 2 Perfboard (component side), yellow circles for AD3
points:
  PWR: a23
  GND: a4
parts:
  U1: dip14 p11 r180 LM324
  RA: resistor l21 l18 36k
  RB: resistor l16 n16 1k
  RC: resistor o16 s16 1k
  RD: resistor l8 n8 1k
  RE: resistor l7 l5 10k
  R1: resistor j22 j20 330
  D1: led j19 j17 green i=8.5mA vf=2.1V
  R2: resistor p22 p20 330
  D2: led p19 p17 green i=8.5mA vf=2.1V
  R3: resistor r22 r20 330
  D3: led r19 r17 yellow i=8.8mA vf=2.0V
  R4: resistor h22 h20 330
  D4: led h19 h17 red i=8.8mA vf=2.0V
  BT1: sip2 c8
  S1: button f9
  RL: resistor i7 k7 33
wires:
  - PWR -- h23 red
  - h23 -- j23 red
  - j23 -- l23 red
  - l23 -- m23 red
  - m23 -- p23 red
  - p23 -- r23 red
  - r23 -- ae23 red
  - GND -- d4 black
  - d4 -- k4 black
  - k4 -- l4 black
  - l4 -- m4 black
  - m4 -- ae4 black
  - m14 -- m23 red
  - m11 -- m4 black
  - k14 -- k12 yellow
  - k12 -- k11 yellow
  - o14 -- o12 yellow
  - o12 -- o11 yellow
  - k12 -- o12 yellow
  - k11 -- k9 yellow
  - k9 -- h9 yellow
  - h9 -- f9 yellow
  - f9 -- c9 yellow
  - c9 -- c8 yellow
  - d8 -- d4 black
  - h7 -- i7
  - k7 -- k4 black
  - l23 -- l21 red
  - l14 -- l16 green
  - l16 -- l18 green
  - n14 -- n16 green
  - n16 -- o16 green
  - s16 -- s9 green
  - s9 -- n9 green
  - n9 -- n11 green
  - n9 -- n8 green
  - l11 -- l8 green
  - l8 -- l7 green
  - l5 -- l4 black
  - j23 -- j22 red
  - j20 -- j19
  - j17 -- j14
  - p23 -- p22 red
  - p20 -- p19
  - p17 -- p14
  - r23 -- r22 red
  - r20 -- r19
  - r17 -- r11 white
  - p11 -- r11 white
  - h23 -- h22 red
  - h20 -- h19
  - h17 -- h11 blue
  - j11 -- h11 blue
notes:
  - mark a23 yellow
  - mark a4 yellow
  - mark c9 yellow
  - mark p14 yellow
  - text a23 red large bold right: V+
  - text b3 red large bold center: GND
  - text c10 red large bold center: 1+
  - text q13 red large bold right: 2+
```

</details>

- The figure is seen from the component side. Row 23 at the top is 5 V and row 4 at the bottom is GND. Connect the power supply to a23 and a4 at the left end
- **Insert U1 (LM324) with the notch on the right** (as in the figure). The upper row from the left is pin 7 (2OUT), pin 6, pin 5, pin 4 (VCC+, m14), pin 3, pin 2 and pin 1 (1OUT, p14);
  the lower row is pin 8 (3OUT), pin 9, pin 10, pin 11 (GND, m11), pin 12, pin 13 and pin 14 (4OUT). Turned this way, the 5 V pin is at the top and the GND pin at the bottom
- Battery (yellow): the four − inputs (k14, o14, k11, o11) are joined under the IC, and from k11 row 9 carries them left to the battery header BT1 (c8 is +, d8 is −) and to S1. Pressing S1 (f9) connects R<sub>L</sub> (i7 to k7) to GND
- Thresholds (green): from RA (l21 to l18) to pin 5 (1.327 V), through RB (l16 to n16) to pin 3 (1.224 V), from RC (o16 to s16) down column S to pin 12 (1.122 V), through RD (l8 to n8) to pin 10 (1.020 V), and through RE (l7 to l5) to GND.
  RB crosses the 5 V wire, RC the wires of D2 and D3, and RD the GND wire, under their bodies (a wire may pass under a body; raise the resistors a little off the board so that the parts and the wires do not touch)
- Each LED runs from 5 V at the top through R (330 Ω) and the LED to an output: column H is D4 (red, 3OUT), column J is D1 (green, 2OUT), column P is D2 (green, 1OUT) and column R is D3 (yellow, 4OUT).
  On the board they read 1.0, 1.3, 1.2 and 1.1 V from the left, so write the values on the window of the case
- **The AD3 is a temporary connection clipped on only when checking**. Clip V+ (5 V) to a23, GND to a4, Scope 1+ to + of the battery (c9), and 2+ to pin 1 (p14, the output of the 1.2 V level). 1− and 2− go to GND
- The current is about 35 mA with four LEDs lit (LTspice). This is within the limits of Supplies on the AD3 and of the perfboard. The current in R<sub>L</sub> comes from the battery, so it does not add to the 5 V current

## Instrument settings

The instrument is Scope on the AD3. Connect a used AA battery to BT1 and watch the battery voltage and the output of the 1.2 V level at the moment S1 is pressed. How far the battery voltage drops shows the internal resistance, and
**the output, which was Low (LED on) before pressing, returns to High (off) when pressed**. Fig. 3 is drawn assuming 1.35 V open circuit and an internal resistance of 4.7 Ω.

| Item | Value |
| --- | --- |
| Power | V+ of Supplies at 5 V |
| CH1 (1+) | + of the battery (c9). 50 mV/div, offset to put 1.275 V at the center of the screen |
| CH2 (2+) | Pin 1 (1OUT, the 1.2 V level). 1 V/div, 0 V at the bottom edge of the screen |
| Time range | 200 ms/div |
| Trigger | Falling edge of CH1, 1.27 V (Single). Place the trigger point two divisions from the left |
| Measurements | Maximum, Minimum |
| Cursors | X1 at −200 ms (before pressing), X2 at 400 ms (after pressing) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/scope/07-battery-checker.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Press, battery (CH1) to 1.18 V, 1.2 V level (CH2) off
time: 200ms/div
trigger: ch1 falling 1.27V at -3div
ch1: {wave: = 1.35V - 0.168V * step(t), range: 50mV/div, position: -25.5div}
ch2: {wave: = 0.1V + 3.4V * step(t), range: 1V/div, position: -4div}
cursors: [-200ms, 400ms]
measure: [vmax, vmin]
```

</details>

- At X1 (before pressing), CH1 = 1.35 V and CH2 = 0.1 V; at X2 (after pressing), CH1 = 1.18 V and CH2 = 3.5 V. The difference in CH1, 0.168 V, divided by the current of 36 mA gives ≈ 4.7 Ω, the internal resistance
- On a real part, the contacts of S1 bounce at the moment of pressing and the wave is disturbed for a few ms. If you keep pressing, the battery voltage keeps falling little by little (the chemical reaction cannot keep up). The figure is drawn as an ideal step
- With a new battery, CH1 drops only about 0.01 V (internal resistance 0.2 Ω × 47 mA, a rough guide)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Quad op-amp (used as comparators) | LM324 |
| D1, D2 | LED | Green, 5 mm |
| D3 | LED | Yellow, 5 mm |
| D4 | LED | Red, 5 mm |
| R1–R4 | Resistor (LED current limiting) | 330 Ω |
| RA | Resistor | 36 kΩ |
| RB, RC, RD | Resistor | 1 kΩ |
| RE | Resistor | 10 kΩ |
| R<sub>L</sub> | Resistor (load, 1/4 W) | 33 Ω |
| S1 | Tactile switch | — |
| BT1 | AA battery box (connected to a 2-pin header) | One battery under test (1.5 V alkaline battery) |
| — | Power and instruments | 5 V (USB 5 V or V+ of the AD3). Scope on the Analog Discovery 3 (1+ = + of the battery, 2+ = 1OUT, 1− and 2− = GND) |

## Values to check

| Measure | Expected value |
| --- | --- |
| Pins 5, 3, 12 and 10 (thresholds) | 1.327, 1.224, 1.122 and 1.020 V (multimeter) |
| New battery (before and after pressing) | All four stay lit. The battery voltage drops only about 0.01 V from 1.55 V (rough guide) |
| Used battery (the assumption of Fig. 3) | Four before pressing, two (D3, D4) when pressed |
| Battery current while pressed | Battery voltage ÷ 33 Ω (47 mA at 1.54 V) |
| Current in a lit LED | 8 to 9 mA (voltage across R ÷ 330 Ω) |

## Verification with LTspice

`sim/07-battery-checker.cir` runs a DC sweep of the battery's EMF from 0.9 to 1.6 V and compares S1 released with S1 pressed. The battery has an internal resistance of 4.7 Ω (an assumption),
the LM324 is the same generic model as in 5-12 (assuming a High output of supply − 1.5 V and a Low of 0.1 V), and the LEDs use an assumed model. These are not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Thresholds | 1.327, 1.224, 1.122, 1.020 V | 1.327, 1.224, 1.122, 1.020 V | Agrees |
| Battery voltage at which the LEDs switch | same as the thresholds | 1.326, 1.224, 1.122, 1.020 V | Agrees |
| Battery when pressed, EMF 1.35 V | about 1.18 V | 1.182 V | Agrees |
| Number of lit LEDs (before and after pressing) | four, two | 4, 2 | Agrees |
| Current in a lit LED (green, red) | 8 to 9 mA | 8.5 mA, 8.8 mA | Agrees |
| Current in an unlit LED | almost 0 | 0.23 µA | Agrees |
| 5 V current with four lit | about 35 mA | 34.7 mA | Agrees |

</details>

The values when a new battery (1.55 V, 0.2 Ω) is pressed (1.54 V, 47 mA, 72 mW) were worked out by arithmetic: 1.55 V × 33 ÷ 33.2 = 1.541 V, 1.541 V ÷ 33 Ω = 46.7 mA, 1.541 V × 46.7 mA = 72 mW.

## Sources

Original work. The use as a comparator and the input voltage range follow the [LM324 datasheet (TI)](https://www.ti.com/lit/ds/symlink/lm324.pdf). The circuit idea comes from 5-12.

See also: [Alkaline battery (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/アルカリマンガン乾電池), [Internal resistance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/内部抵抗)
