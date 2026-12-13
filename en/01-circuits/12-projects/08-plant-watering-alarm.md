---
book: circuits
chapter: 12
id: 12-8
title: Plant Watering Alarm
tier: 200
source: 自作
board: PF
era: 古
ja: a9e3da515bca1bd012c0e9cdc136547051494a56
---

# 12-8 Plant Watering Alarm

Push two electrodes into the soil of a potted plant, and **when the soil dries, a red LED flashes once a second** to tell you to water it.
Moist soil conducts through the salts dissolved in its water, and conducts poorly when dry (the idea of 8-9, where electrodes sense the water level or the moisture of soil). Unlike the water leak alarm of 12-3,
it **alerts when the current stops**, so the current through the electrodes is used to stop an oscillation. The flashing comes from a two-transistor astable multivibrator,
a long-standing standard of electronics hobby projects (the LED flasher of 3-1). It flashes briefly and rests long, so the average current is only about 2 mA.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/circuit/08-plant-watering-alarm.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Dry soil releases Q1, Q2-Q3 flash the LED every 1 s
parts:
  VCC: vcc 2,1 5V
  R1: resistor 2,1 2,3 10k
  P1: port 2,3
  RS: resistor-var 2,3 2,5 l=$R_\mathrm{soil}$
  P2: port 2,5
  VR1: potentiometer 4,6 4,8 50k l=$\mathrm{VR1}$
  G1: ground 4,8
  R2: resistor 7,1 7,3 4.7k
  R3: resistor 9,1 9,3 47k
  R4: resistor 11,1 11,3 100k
  R5: resistor 13,1 13,2 330
  D1: led 13,2 13,3 red
  Q2: npn 7,5 mirror
  Q3: npn 13,5
  C1: ecap 7,3.5 10,3.5 22u
  C2: ecap 13,4 11.75,4 4.7u
  G3: ground 7,6.5
  G4: ground 13,6.5
  Q1: npn 11.5,7.5
  G2: ground 11.5,8.5
wires:
  - 2,1 -- 7,1 -- 9,1 -- 11,1 -- 13,1
  - 2,5 -- 4,5 -- 4,6
  - 4,5 -- 5,5 -- 5,7.5 -- Q1.B
  - VR1.w -- 4,8
  - Q1.E -- 11.5,8.5
  - Q1.C -- 11.5,6.25 -- 11,6.25 -- 11,5
  - 7,3 -- 7,3.5 -- Q2.C
  - 9,3 -- 9,4 -- 9,5 -- Q2.B
  - 10,3.5 -- 11,3.5
  - 11,3 -- 11,3.5 -- 11,5 -- Q3.B
  - 11.75,4 -- 9,4
  - 13,3 -- 13,4 -- Q3.C
  - Q2.E -- 7,6.5
  - Q3.E -- 13,6.5
style:
  grid: on
```

</details>

- **Electrodes (P1, P2)**: from 5 V through R1 (10 kΩ) and the soil resistance R<sub>soil</sub> to the base of Q1. VR1 (a B50K used as a variable resistor) pulls the base to GND.
  Q1 turns on when the base goes above about 0.6 V: R<sub>soil</sub> < VR1 × (5 V ÷ 0.6 V − 1) − 10 kΩ. With VR1 at mid-travel (25 kΩ), the soil is "moist" below about 170 kΩ (calculated value)
- **Astable multivibrator (Q2, Q3)**: C1 (22 µF) and R4 (100 kΩ) set the time Q3 rests, and C2 (4.7 µF) and R3 (47 kΩ) set the time Q3 is on (the time the LED lights).
  The rough guide is 0.69 × R × C: lit for 0.69 × 47 kΩ × 4.7 µF ≈ 0.15 s, resting for 0.69 × 100 kΩ × 22 µF ≈ 1.5 s
- **How it stops**: when the soil is moist, Q1 turns on and holds the base of Q3 at GND. Q3 cannot turn on and C2 does not kick Q2, so it stops with Q2 on and Q3 off, and the LED stays off.
  Q1 only has to sink the 50 µA of R4, so about 0.1 mA through the electrodes is enough (LTspice below)
- On a real part (and in LTspice) the rest time is about 0.84 s, shorter than the rough guide. When C1 pushes the base of Q3 down to −2.8 V, the PN junction between the collector and the base of Q1 conducts and brings C1 back sooner
- The electrodes carry DC, so if left in for months, the anode side dissolves. Use stainless steel screws or stainless steel wire. The smaller the current (about 0.1 mA when moist), the longer they last

## Building it on a perfboard

It is a project left beside the pot, so it is built on a perfboard. The electrodes are run to the pot by wires from the 2-pin header J1.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/perfboard/08-plant-watering-alarm.svg)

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
  PWR: a17
  GND: a5
parts:
  J1: sip2 b13
  R1: resistor b16 b14 10k
  VR1: potentiometer c9 d9 e9 50k
  Q1: transistor h11 g11 f11 2SC1815
  R2: resistor k16 k13 4.7k
  R3: resistor m16 m13 47k
  R4: resistor o16 o13 100k
  R5: resistor q16 q14 330
  D1: led q13 q11 red i=8.7mA vf=2.0V
  C1: capacitor/electrolytic k12 n12 22u v=16V
  C2: capacitor/electrolytic q10 m10 4.7u v=16V
  Q2: transistor j8 k8 l8 2SC1815
  Q3: transistor r8 q8 p8 2SC1815
wires:
  - PWR -- b17 red
  - b17 -- k17 red
  - k17 -- m17 red
  - m17 -- o17 red
  - o17 -- q17 red
  - q17 -- x17 red
  - GND -- d5 black
  - d5 -- e5 black
  - e5 -- h5 black
  - h5 -- j5 black
  - j5 -- r5 black
  - r5 -- x5 black
  - b16 -- b17 red
  - b14 -- b13
  - c13 -- c11 blue
  - c11 -- f11 blue
  - c11 -- c9 blue
  - d9 -- d5 black
  - e9 -- e5 black
  - h11 -- h5 black
  - g11 -- g14 green
  - g14 -- n14 green
  - n14 -- n12 green
  - k16 -- k17 red
  - k13 -- k12
  - k12 -- k8
  - m16 -- m17 red
  - m13 -- m10 white
  - m10 -- m8 white
  - m8 -- l8 white
  - o16 -- o17 red
  - o13 -- o12 green
  - n12 -- o12 green
  - o12 -- o8 green
  - o8 -- p8 green
  - q16 -- q17 red
  - q14 -- q13
  - q11 -- q10
  - q10 -- q9
  - q9 -- q8
  - j8 -- j5 black
  - r8 -- r5 black
notes:
  - mark a17 yellow
  - mark a5 yellow
  - mark q9 yellow
  - text a17 red large bold right: V+
  - text b4 red large bold center: GND
  - text s9 red large bold right: 1+
```

</details>

- The figure is seen from the component side. Row 17 at the top is 5 V and row 5 at the bottom is GND. Connect the power supply to a17 and a5 at the left end
- Electrode header J1 (b13, c13): pin 1 (P1) goes to 5 V through R1 (b16 to b14); pin 2 (P2) goes down column C and right along row 11 to the base of Q1 (f11), and to pin 1 of VR1 (c9 to e9). The center (wiper) and pin 3 of VR1 go to GND
- All three transistors are 2SC1815, inserted in the order E, C, B: Q1 at h11, g11, f11; Q2 at j8, k8, l8; Q3 at r8, q8, p8. All emitters go to GND
- The collector of Q1 (g11) is carried right along row 14 by a green wire, then down column N to the base wire of Q3 (column O). The green wire passes under the bodies of R2 and R3 (raise the resistors a little off the board)
- The collector of Q2 (k8) goes to R2 (k16 to k13) and C1 (k12 to n12, + on the left). The − of C1 goes to the base wire of Q3. The base of Q2 (l8) goes to R3 (m16 to m13) and C2 (q10 to m10, + on the right)
- The base of Q3 (p8) goes up column O to R4 (o16 to o13). The collector of Q3 (q8) goes to 5 V through the LED (D1, anode at q13) and R5 (q16 to q14)
- **The AD3 is a temporary connection clipped on only when checking**. Clip V+ (5 V) to a17, GND to a5, and Scope 1+ to the collector of Q3 (q9). 1− goes to GND
- The current averages 2.3 mA (while dry and flashing, LTspice), within the limits of Supplies on the AD3 and of the perfboard. In normal use it runs from USB 5 V or three AA batteries

## Instrument settings

The instrument is Scope on the AD3. With the electrodes in the air (the "dry" state), watch the collector of Q3 fall periodically (the LED lights).
Then insert a 10 kΩ resistor between the two pins of J1 for the "moist" state, and watch the wave stop and stay at about 3.5 V.

| Item | Value |
| --- | --- |
| Power | V+ of Supplies at 5 V |
| CH1 (1+) | Collector of Q3 (q9). 1 V/div, 0 V half a division up from the bottom |
| Time range | 200 ms/div |
| Trigger | Falling edge of CH1, 1.8 V. Place the trigger point one division from the left |
| Measurements | Frequency, Maximum, Minimum |
| Cursors | X1 at 60 ms (LED lit), X2 at 500 ms (resting) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/scope/08-plant-watering-alarm.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Dry soil, Q3 collector (CH1) low 0.12 s every 1 s
time: 200ms/div
trigger: ch1 falling 1.8V at -4div
ch1: {wave: pulse 1.034Hz 1.69V offset 1.81V duty 87.3%, range: 1V/div, position: -3.5div}
cursors: [60ms, 500ms]
measure: [freq, vmax, vmin]
```

</details>

- Period 0.97 s (1.03 Hz), low for 0.12 s. At X1, 0.12 V (Q3 saturated, 8.7 mA in the LED); at X2, 3.5 V (LED off)
- On a real part, the collector rises slowly from 3.4 V to 3.56 V during the rest as C2 charges. The figure draws it flat
- Inserting 10 kΩ in J1 stops the wave. 100 kΩ also stops it, and with 330 kΩ the flashing continues (with VR1 at mid-travel). Turning VR1 moves the resistance at which it stops from about 30 kΩ to about 350 kΩ (calculated value)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1, Q2, Q3 | NPN transistor | 2SC1815 |
| D1 | LED | Red, 5 mm |
| R1 | Resistor (electrode current limiting) | 10 kΩ |
| R2 | Resistor | 4.7 kΩ |
| R3 | Resistor | 47 kΩ |
| R4 | Resistor | 100 kΩ |
| R5 | Resistor (LED current limiting) | 330 Ω |
| VR1 | Trimmer potentiometer (sensitivity) | B50K |
| C1 | Electrolytic capacitor | 22 µF, 16 V |
| C2 | Electrolytic capacitor | 4.7 µF, 16 V |
| J1 | Pin header (for the electrode wires) | 2 pins |
| — | Electrodes | Two stainless steel screws or wires, pushed into the soil 2–3 cm apart |
| — | Power and instruments | 5 V (USB or three AA batteries). When checking, V+ and Scope on the Analog Discovery 3 (1+ = collector of Q3, 1− = GND) |

## Values to check

| Measure | Expected value |
| --- | --- |
| Electrodes in the air (dry) | The LED lights for 0.12 s about every 1 s |
| 10 kΩ or 100 kΩ in J1 (moist) | The LED stays off |
| Stopping boundary (VR1 at mid-travel) | Soil resistance between 150 and 200 kΩ (LTspice; the calculated value is 170 kΩ) |
| LED current while lit | About 8.7 mA (voltage across R5 ÷ 330 Ω) |
| Average supply current | 2.3 mA while dry and flashing, about 1.3 mA while moist and stopped |

## Verification with LTspice

`sim/08-plant-watering-alarm.cir` runs a 12 s transient analysis for 8 soil resistances, 1 GΩ (dry), 1 MΩ, 300 kΩ, 250 kΩ, 200 kΩ, 150 kΩ, 100 kΩ and 30 kΩ (moist), and measures from 4 to 12 s.
VR1 is 25 kΩ (assumed mid-travel), the transistors are a substitute for the 2SC1815, and the LED uses an assumed model. These are not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Period and lit time when dry (1 GΩ) | about 1 s, 0.12 s (rough guide 0.15 s) | 0.967 s, 0.123 s | Agrees |
| LED current and collector while lit | about 8.7 mA, 0.12 V | 8.73 mA, 0.118 V | Agrees |
| Collector while resting | about 3.5 V | 3.4–3.56 V | Agrees |
| Voltage the base of Q3 is pushed down to | about −2.8 V | −2.77 V | Agrees |
| Soil resistance at which flashing continues | 200 kΩ or more | flashes at 1 GΩ, 1 MΩ, 300 kΩ, 250 kΩ, 200 kΩ | Agrees |
| Soil resistance at which it stops | 150 kΩ or less | stops at 150 kΩ, 100 kΩ, 30 kΩ | Agrees |
| Average supply current (flashing, stopped) | 2.3 mA, 1.3 mA | 2.29 mA, 1.23–1.30 mA | Agrees |

</details>

## Sources

Original work. Sensing dry soil with electrodes and alerting with transistors is the same idea as "Plant Needs Watering" from Talking Electronics (a collection of transistor circuits), but the circuit was built up separately.

See also: [200 Transistor Circuits (Talking Electronics)](https://www.talkingelectronics.com/projects/200TrCcts/200TrCcts.html), [Multivibrator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/マルチバイブレータ)
