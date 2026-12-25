---
book: circuits
chapter: 12
id: 12-4
title: Electronic Firefly — Fade In and Out
tier: 200
source: 自作
board: PF
ja: abd427559a5fdc042b19fe56494b121962d860ef
---

# 12-4 Electronic Firefly — Fade In and Out

A firefly's light does not snap on and off; it grows softly brighter over 1 to 2 seconds and slowly dims again.
A 555 is enough just to blink an LED, but to **raise and lower** the brightness smoothly you need a wave that moves the current slowly up and down.
Here the triangle and square wave generator of 4-19 is built from the two op amps of an LM358 on a single 5 V supply, to make a triangle wave with a period of about 2.7 seconds.
That triangle wave sets the current of a 2SC1815 (the idea of 4-15, where the emitter resistor sets the current) and fades a green LED in and out.
Two diodes in the emitter turn the LED off during the lower half of the triangle wave, making **dark periods and lit periods** alternate.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/circuit/04-electronic-firefly.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Triangle from U1B and U1A, Q1 ramps the LED current
parts:
  R1: resistor 1,4.38 3,4.38 68k
  R2: resistor 3,2 7,2 100k
  U1B: opamp 5,4.76 +up
  R4: resistor 9,4 12,4 1M
  C1: capacitor 12,2 16,2 1u
  U1A: opamp 14,4.38 +down
  VCC: vcc 10.5,5.5 5V
  R5: resistor 10.5,5.5 10.5,7.5 33k
  R6: resistor 10.5,7.5 10.5,9.5 18k
  G1: ground 10.5,9.5
  VCC: vcc 19,1 5V
  D3: led 19,1 19,3 green l=$D_3$
  Q1: npn 19,4.38
  D1: diode 19,5.5 19,6.75 1N4148
  D2: diode 19,6.75 19,8 1N4148
  R3: resistor 19,8 19,9.5 68
  G2: ground 19,9.5
  SQ: port 8,6
  TRI: port 18,6
wires:
  - 3,4.38 -| U1B.+
  - 3,4.38 -- 3,2
  - 7,2 -- 7,4.76
  - U1B.out -- 7,4.76 -- 8,4.76
  - 8,4.76 -- 8,4 -- 9,4
  - 8,4.76 -- 8,6
  - 12,4 -| U1A.-
  - 12,4 -- 12,2
  - 16,2 -- 16,4.38
  - U1A.out -- 16,4.38 -- 17,4.38
  - 17,4.38 -- 18,4.38 -- Q1.B
  - 18,4.38 -- 18,6
  - 17,4.38 -- 17,1 -- 1,1 -- 1,4.38
  - 4,7.5 |- U1B.-
  - 4,7.5 -- 10.5,7.5 -- 13,7.5
  - 13,7.5 |- U1A.+
  - 19,3 -- Q1.C
  - Q1.E -- 19,5.5
style:
  grid: on
spice:
  U1B: vp=5 vn=0
  U1A: vp=5 vn=0
```

</details>

- U1 is an LM358 (two op amps in one package). The figure omits the power pins: PIN 8 is 5 V and PIN 4 is GND. U1A (PIN 1 to 3) is the integrator and U1B (PIN 5 to 7) the Schmitt trigger
- **Reference voltage V<sub>ref</sub>**: on a single supply, R5 (33 kΩ) and R6 (18 kΩ) make 5 V × 18 / 51 = 1.76 V, which takes the place of 0 V in 4-19.
  The LM358 output SQ jumps between about 0.1 V and about 3.5 V (it tops out about 1.5 V below the supply), so a value close to the middle, 1.8 V, was chosen.
  Away from the middle, the rising and falling slopes of the triangle wave do not match
- **Integrator (U1A)**: while SQ is Low, (1.76 − 0.1) V ÷ 1 MΩ ≈ 1.7 µA flows in R4 (1 MΩ), charging C1 (1 µF), and TRI rises.
  The slope is 1.7 µA ÷ 1 µF = 1.7 V/s. While SQ is High, it falls with about the same slope
- **Schmitt trigger (U1B)**: the + input is the voltage that R1 (68 kΩ) and R2 (100 kΩ) divide between TRI and SQ; when it crosses V<sub>ref</sub>, SQ jumps.
  The thresholds are TRI = V<sub>ref</sub> ± (half the swing of SQ) × R1 / R2 ≈ 1.76 V ± 1.7 V × 0.68, so **TRI goes back and forth between 0.58 and 2.90 V**
- Period: it climbs 2.32 V at 1.7 V/s and comes down at about the same rate, so a half period is about 1.36 seconds and **the period is about 2.7 seconds** (0.37 Hz).
  As an equation, the half period is C1 × R4 × 2.32 V ÷ 1.7 V. The input bias current of the LM358 (20 nA typical, 250 nA maximum in the datasheet) is 1 to 15 % of 1.7 µA and shifts the period a little
- **LED current**: TRI goes into the base of Q1, and the emitter goes to GND through D1 and D2 (1N4148) and R3 (68 Ω). The voltage across R3 is
  TRI − V<sub>BE</sub> − 2 × V<sub>F</sub> ≈ TRI − 2.1 V, and the LED current is that ÷ 68 Ω. While TRI is below about 1.5 V the three PN junctions do not conduct and the LED is off;
  when it reaches 2.90 V at the top, the current is (2.90 − 2.12) V ÷ 68 Ω ≈ **11 mA**. Without the diodes, the LED stays lit for most of the triangle wave and the dark periods disappear
- The LED is on the collector side, so differences in its V<sub>F</sub> (about 2.1 V for green) do not affect the current. The collector of Q1 is at 5 V − 2.1 V ≈ 2.9 V and the emitter at 2.2 V at most, so Q1 does not saturate

## Building it on a perfboard

It is kept on display as a finished project, so it is built on a perfboard rather than a breadboard.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/perfboard/04-electronic-firefly.svg)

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
  U1: dip8 h12 LM358
  R5: resistor j17 j15 33k
  R6: resistor j8 j6 18k
  R2: resistor i14 k14 100k
  R1: resistor m14 m10 68k
  R4: resistor c11 c8 1M
  C1: capacitor f8 h8 1u
  Q1: transistor r11 q11 p11 2SC1815
  D3: led q16 q13 green i=11mA vf=2.1V
  D1: diode r10 t10 1N4148
  D2: diode u10 w10 1N4148
  R3: resistor x10 x6 68
wires:
  - PWR -- h17 red
  - h17 -- j17 red
  - j17 -- q17 red
  - q17 -- x17 red
  - GND -- j5 black
  - j5 -- k5 black
  - k5 -- x5 black
  - h12 -- h17 red
  - k9 -- k5 black
  - j12 -- j9 green
  - j12 -- j15 green
  - j9 -- j8 green
  - j6 -- j5 black
  - i12 -- i14 white
  - i12 -- i11 white
  - i11 -- c11 white
  - k12 -- k14 orange
  - k14 -- m14 orange
  - i9 -- i10 blue
  - i10 -- f10 blue
  - f10 -- f8 blue
  - c8 -- f8 blue
  - h9 -- h8 yellow
  - h8 -- h7 yellow
  - h7 -- m7 yellow
  - m10 -- m7 yellow
  - m7 -- p7 yellow
  - p7 -- p11 yellow
  - q17 -- q16 red
  - q13 -- q11
  - r11 -- r10
  - t10 -- u10
  - w10 -- x10
  - x6 -- x5 black
notes:
  - mark a17 yellow
  - mark a5 yellow
  - mark p7 yellow
  - mark x10 yellow
  - text a17 red large bold right: V+
  - text b4 red large bold center: GND
  - text p6 red large bold center: 1+
  - text x12 red large bold center: 2+
```

</details>

- The view is from the component side. Row 17 at the top is 5 V and row 5 at the bottom is GND. Supplies on the AD3 connects at a17 and a5 at the left end
- Insert U1 (LM358) with the notch on the left, at h12 to k12 and h9 to k9. The upper row from the left is PIN 8 (V+, h12), PIN 7 (SQ), PIN 6 and PIN 5; the lower row from the left is PIN 1 (TRI, h9), PIN 2, PIN 3 and PIN 4 (GND, k9)
- **V<sub>ref</sub> is a single strip on column J**: R5 (j17 to j15) comes from 5 V, PIN 6 (j12) and PIN 3 (j9) are joined by the green wire under the IC, and R6 (j8 to j6) goes to GND.
  Wires that pass under the IC run between the IC pins on the solder side
- SQ (PIN 7, i12) goes up to R2 (i14 to k14), and down along row 11 under the IC to the left to R4 (c11 to c8). The right end of R2 (k14) connects to PIN 5 (k12) and R1 (m14 to m10)
- PIN 2 (i9) is carried to the left along row 10 under the IC and down column F to C1 (f8 to h8) and the bottom end of R4 (c8). From PIN 1 (h9), through the right end of C1 (h8),
  row 7 goes to the right to the bottom end of R1 (m7) and the base of Q1 (p11) (yellow). The yellow wire passes under the body of R6 and crosses the GND wire of PIN 4 (black) at k7
- Q1 (2SC1815) is at r11, q11, p11 in the order E C B. The LED (D3) runs from q16 (anode) to q13 (cathode) and on to the collector of Q1.
  From the emitter (r11), the path goes through D1 (r10 to t10) and D2 (u10 to w10, both with the stripe on the right = cathode on the right) and through R3 (x10 to x6) to GND
- **The AD3 is a temporary connection clipped on only while measuring**. Clip V+ (5 V) to a17, GND to a5, Scope 1+ to TRI (p7), and 2+ to the top of R3 (x10). 1− and 2− go to GND
- The current is about 3 mA on average (2.2 mA average for the LED and 0.7 mA for the LM358 itself). This is well within Supplies on the AD3 and the perfboard limits

## Instrument settings

The instrument is Scope on the AD3. The wave is slow, with a period of 2.7 seconds, so set the time range to 500 ms/div to show about 2 periods,
and watch **voltage appear on R3 (the LED lights) only while TRI is near the top**. The voltage on R3 ÷ 68 Ω is the LED current.

| Item | Value |
| --- | --- |
| Power | V+ of Supplies at 5 V |
| CH1 (1+) | TRI (PIN 1 of U1). 500 mV/div, 0 V half a division up from the bottom |
| CH2 (2+) | Top of R3 (LED current × 68 Ω). 200 mV/div, 0 V half a division up from the bottom |
| Time range | 500 ms/div |
| Trigger | Rising edge of CH1, 1.74 V. Place the trigger point one division from the left |
| Measurements | Frequency, Maximum, Minimum |
| Cursors | X1 at 0.68 s (peak of TRI), X2 at 2.04 s (trough of TRI) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/scope/04-electronic-firefly.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Voltage on R3 only while the triangle (CH1) is high
time: 500ms/div
trigger: ch1 rising 1.74V at -4div
ch1: {wave: triangle 0.368Hz 1.16V offset 1.74V, range: 500mV/div, position: -3.5div}
ch2: {wave: ch1 | offset -2.12V | clip 0V, range: 200mV/div, position: -3.5div}
cursors: [0.68s, 2.04s]
measure: [freq, vmax, vmin]
```

</details>

- CH1 is a 0.37 Hz triangle wave from 0.58 to 2.90 V. At X1 (peak), CH1 = 2.90 V and CH2 = 0.78 V (the LED carries 11 mA); at X2 (trough), CH2 = 0 V (the LED is off)
- CH2 in the figure is drawn as a broken line, TRI − 2.12 V clipped at 0 V. In the real circuit the three PN junctions start to conduct gradually, so the foot is rounded and the LED starts to light from around TRI = 1.5 V.
  To the eye, it lights for about 1.6 seconds of each 2.7-second period, growing brighter toward the peak and dimming again
- To see the square wave SQ (PIN 7) as well, move CH2 to i14. It jumps between 0.1 V and 3.5 V and switches at the peaks and troughs of TRI

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Dual op amp | LM358 |
| Q1 | NPN transistor | 2SC1815 |
| D1, D2 | Small-signal diode | 1N4148 |
| D3 | LED | Green, 5 mm (yellow-green is also fine) |
| R1 | Resistor | 68 kΩ |
| R2 | Resistor | 100 kΩ |
| R3 | Resistor (sets the LED current) | 68 Ω |
| R4 | Resistor | 1 MΩ |
| R5 | Resistor | 33 kΩ |
| R6 | Resistor | 18 kΩ |
| C1 | Film capacitor | 1 µF (105). The polarity of the voltage reverses, so do not use an electrolytic |
| — | Power and instruments | V+ (5 V) of Supplies and Scope on the Analog Discovery 3 (1+ = TRI, 2+ = top of R3, 1− and 2− = GND) |

## Values to check

| Measure | Expected value |
| --- | --- |
| V<sub>ref</sub> (j12) | 1.76 V (multimeter) |
| TRI (CH1) | Triangle wave from 0.58 to 2.90 V, period about 2.7 seconds |
| SQ (PIN 7) | Square wave jumping between 0.1 V and 3.5 V |
| Peak LED current | About 11 mA (0.78 V on CH2 ÷ 68 Ω) |
| Time lit | About 1.6 seconds of each period. Off for the remaining 1.1 seconds |

To change the period, change C1 or R4 (the period is proportional to each). To shorten the dark period, use one diode.

## Verification with LTspice

`sim/04-electronic-firefly.cir` runs a transient analysis for 30 seconds after power-on and measures the steady state from 10 to 30 seconds. The LM358 is a general one-pole model
(assumed output High at the supply − 1.5 V and Low at 0.1 V, with no input bias current), Q1 is a substitute for the 2SC1815, and the LED is an assumed green model. These are not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| V<sub>ref</sub> | 1.76 V | 1.765 V | Agrees |
| Peak and trough of TRI | 2.90 V, 0.58 V | 2.897 V, 0.585 V | Agrees |
| High and Low of SQ | 3.5 V, 0.1 V | 3.50 V, 0.10 V | Agrees (as assumed in the model) |
| Period and time SQ is High | about 2.7 seconds, about 1.36 seconds | 2.72 seconds, 1.33 seconds | Agrees |
| Peak LED current and peak voltage on R3 | about 11 mA, 0.78 V | 11.4 mA, 0.78 V | Agrees |
| TRI at which the LED starts to light (0.1 mA) | about 1.5 V | 1.54 V | Agrees |
| Time lit (0.1 mA or more) | about 1.6 seconds | 1.59 seconds | Agrees |
| Average LED current and minimum V<sub>CE</sub> of Q1 | 2.2 mA, does not saturate | 2.23 mA, 0.72 V | Agrees |

</details>

## Sources

Original work. The loop of an integrator and a Schmitt trigger is the same as in 4-19. The output swing and input bias current of the LM358 are from the [LM358 datasheet (TI)](https://www.ti.com/lit/ds/symlink/lm358.pdf).

See also: [Firefly (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ホタル), [Function generator (Wikipedia)](https://en.wikipedia.org/wiki/Function_generator)
