---
book: circuits
chapter: 12
id: 12-9
title: LED illumination (4017)
tier: 200
source: 自作
board: PF
ja: 0c15ff3a2ddc72a14ca920836351b729a76e7094
---

# 12-9 LED illumination (4017)

In 10-10, the LEDs were connected directly to the outputs of the 4017 through 1 kΩ and lit at about 2.6 mA. For decorative illumination you want them brighter (about 15 mA).
But the outputs of the CD4017B **can supply only 1–3 mA** at 5 V (output current in the datasheet: at 5 V, typically 1 mA while keeping 4.6 V, and typically 3.2 mA if it may drop to 2.5 V).
So a **ULN2003A driver IC** (7 Darlington transistor circuits) goes between the 4017 and the LEDs, and the 4017 only has to feed about 1 mA into each input of the ULN2003A.
The ULN2003A sinks the LED current from 5 V. The clock is made with the 40106 RC oscillator of 3-8, and Q7 of the 4017 is fed back to RESET so that 7 LEDs are lit in turn.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/circuit/09-led-illumination-4017.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 40106 clocks the 4017, ULN2003A lights 7 LEDs in turn
parts:
  U1A: not 4,4 CD40106B
  RF: resistor 3,2.5 5.5,2.5 100k l=$R_\mathrm{F}$
  CF: ecap 2.5,4 2.5,6 2.2u l=$C_\mathrm{F}$
  GCF: ground 2.5,6
  CLK: port 8,4 out
  U2: dip16 18,6 CD4017
  VCC: vcc 20.5,4 5V
  Q7: port 19.6,5.2 in
  GINH: ground 19.6,6 r270
  CLK: port 21.4,5.6 in
  Q4: port 23.8,7.2 out
  Q5: port 15.5,4.8 out
  Q1: port 14.8,5.2 out
  Q0: port 14.1,5.6 out
  Q2: port 13.4,6 out
  Q6: port 12.7,6.4 out
  Q7: port 12,6.8 out
  Q3: port 11.3,7.2 out
  GVSS: ground 16,7.6 r90
  U3: dip16 18,12 ULN2003A
  Q4: port 15.5,10.8 in
  Q3: port 14.8,11.2 in
  Q6: port 14.1,11.6 in
  Q2: port 13.4,12 in
  Q0: port 12.7,12.4 in
  Q1: port 12,12.8 in
  Q5: port 11.3,13.2 in
  GULN: ground 16,13.6 r90
  VCC: vcc 26,7 5V
  D4: led 26,7 26,8.5 red
  R4: resistor 26,8.5 26,10 150
  VCC: vcc 27.5,7 5V
  D3: led 27.5,7 27.5,8.5 red
  R3: resistor 27.5,8.5 27.5,10 150
  VCC: vcc 29,7 5V
  D6: led 29,7 29,8.5 red
  R6: resistor 29,8.5 29,10 150
  VCC: vcc 30.5,7 5V
  D2: led 30.5,7 30.5,8.5 red
  R2: resistor 30.5,8.5 30.5,10 150
  VCC: vcc 32,7 5V
  D0: led 32,7 32,8.5 red
  R0: resistor 32,8.5 32,10 150
  VCC: vcc 33.5,7 5V
  D1: led 33.5,7 33.5,8.5 red
  R1: resistor 33.5,8.5 33.5,10 150
  VCC: vcc 35,7 5V
  D5: led 35,7 35,8.5 red
  R5: resistor 35,8.5 35,10 150
wires:
  - U1A.out -- 5.5,4 -- 8,4
  - 5.5,4 -- 5.5,2.5
  - 3,2.5 -- 2.5,2.5 -- 2.5,4
  - 2.5,4 -- U1A.in
  - U2.VDD -| 20.5,4.8
  - 20.5,4.8 -- 20.5,4
  - U2.RESET -| 19.6,5.2
  - U2.INH -| 19.6,6
  - U2.CLOCK -| 21.4,5.6
  - U2.Q4 -| 23.8,7.2
  - U2.Q5 -| 15.5,4.8
  - U2.Q1 -| 14.8,5.2
  - U2.Q0 -| 14.1,5.6
  - U2.Q2 -| 13.4,6
  - U2.Q6 -| 12.7,6.4
  - U2.Q7 -| 12,6.8
  - U2.Q3 -| 11.3,7.2
  - U2.VSS -| 16,7.6
  - U3.1B -| 15.5,10.8
  - U3.2B -| 14.8,11.2
  - U3.3B -| 14.1,11.6
  - U3.4B -| 13.4,12
  - U3.5B -| 12.7,12.4
  - U3.6B -| 12,12.8
  - U3.7B -| 11.3,13.2
  - U3.GND -| 16,13.6
  - U3.1C -| 26,10
  - U3.2C -| 27.5,10
  - U3.3C -| 29,10
  - U3.4C -| 30.5,10
  - U3.5C -| 32,10
  - U3.6C -| 33.5,10
  - U3.7C -| 35,10
notes:
  - text 1,9 small left: "Ports with the same name (CLK, Q0 to Q7) are connected"
style:
  grid: on
```

</details>

- **Clock (U1A)**: the oscillator of 3-8, one circuit of the 40106 (a Schmitt inverter) with R<sub>F</sub> (100 kΩ) and C<sub>F</sub> (2.2 µF).
  The period is 0.81 × R<sub>F</sub> × C<sub>F</sub> = 0.81 × 100 kΩ × 2.2 µF ≈ 0.18 s (5.6 Hz). The factor 0.81 is calculated from TI's typical thresholds (2.9 V and 1.9 V), and varies by about 20 % from part to part (rough guide)
- **4017 (U2)**: on each rising edge of the clock, one output at a time goes High, Q0 → Q1 → and so on. The moment Q7 goes High, RESET is applied and the count returns to Q0, so **the 7 outputs Q0–Q6 take 0.18 s each, 1.25 s per round**. CLOCK INHIBIT (pin 13) is GND
- **ULN2003A (U3)**: the inputs (1B–7B) have 2.7 kΩ built in, so a 5 V CMOS output can drive them directly (datasheet). With the High of the 4017 at about 4.5 V, about 1.2 mA flows into the input and the output (1C–7C) turns on toward GND.
  The outputs are collectors only, so each LED is connected from 5 V through R (150 Ω) to the output. The LED current is (5 V − V<sub>F</sub> − 0.73 V) ÷ 150 Ω ≈ 15 mA (LTspice. 0.73 V is the saturation voltage of the Darlington)
- One circuit can carry up to 500 mA (datasheet rating), so several LEDs can be put in parallel on one circuit (150 Ω for each). In that case, decide by the capacity of the power supply
- COM (pin 9) is the terminal of the diodes that is connected to the supply for winding loads such as motors. It is not used with LEDs
- The outputs correspond as follows: 1C of the ULN2003A = Q4, 2C = Q3, 3C = Q6, 4C = Q2, 5C = Q0, 6C = Q1, 7C = Q5. This order was chosen so that the wires on the board do not cross (Fig. 2)

## Building it on a perfboard

It is a project used as a decoration, so it is built on perfboard. There are many parts, so it is split into an oscillator board (5×7 cm) and a main board (9×7 cm). The LEDs go on the decoration and connect by wires from the 8-pin header J1.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/perfboard/09-led-illumination-4017.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
title: Fig. 2 Component side, AD3 at yellow
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
sheets:
  - name: oscillator
    unused: [U1.H, U1.I, U1.J, U1.K, U1.L]
    points:
      PWR: a17
      GND: a5
      CLK: g6
    parts:
      U1: dip14 f12 CD40106B
      RF: resistor e7 g7 100k
      CF: capacitor/electrolytic d9 d6 2.2u v=16V
    wires:
      - PWR -- f17 red
      - f12 -- f13 red
      - f13 -- f17 red
      - g12 -- g13 red
      - i12 -- i13 red
      - k12 -- k13 red
      - k13 -- i13 red
      - i13 -- g13 red
      - g13 -- f13 red
      - GND -- d5 black
      - d5 -- l5 black
      - l9 -- l7 black
      - l7 -- l5 black
      - h9 -- h7 black
      - j9 -- j7 black
      - h7 -- j7 black
      - j7 -- l7 black
      - f9 -- e9 yellow
      - e9 -- e7 yellow
      - e9 -- d9 yellow
      - d6 -- d5 black
      - g9 -- g7 orange
      - g7 -- CLK orange
    notes:
      - mark g6 yellow
      - text g4 red large bold center: 1+
  - name: main
    board:
      size: 9x7cm
      silk: board
      h: 1.6mm
      material: FR-4
      slots: on
    unused: [U2.Q8, U2.Q9, U2.CO, U3.COM]
    points:
      PWR: a3
      GND: a24
      CLK: k10
    parts:
      U2: dip16 m12 r180 CD4017B
      U3: dip16 w12 r180 ULN2003A
      R5: resistor q11 q8 150
      R1: resistor r10 r7 150
      R0: resistor s11 s8 150
      R2: resistor t10 t7 150
      R6: resistor u11 u8 150
      R3: resistor v10 v7 150
      R4: resistor w11 w8 150
      J1: sip8 p6
    wires:
      - GND -- f24 black
      - f24 -- x24 black
      - PWR -- m3 red
      - m3 -- p3 red
      - f15 -- f24 black
      - m12 -- m3 red
      - j12 -- j13 black
      - j13 -- f13 black
      - f13 -- f15 black
      - h15 -- h14 orange
      - h14 -- l14 orange
      - l14 -- l12 orange
      - k12 -- CLK orange
      - m15 -- m16 white
      - m16 -- q16 white
      - q16 -- q15 white
      - l15 -- l17 white
      - l17 -- r17 white
      - r17 -- r15 white
      - k15 -- k18 white
      - k18 -- s18 white
      - s18 -- s15 white
      - j15 -- j19 white
      - j19 -- t19 white
      - t19 -- t15 white
      - i15 -- i20 white
      - i20 -- u20 white
      - u20 -- u15 white
      - g15 -- g21 white
      - g21 -- v21 white
      - v21 -- v15 white
      - g12 -- g11 blue
      - g11 -- d11 blue
      - d11 -- d22 blue
      - d22 -- w22 blue
      - w22 -- w15 blue
      - p15 -- p14 black
      - p14 -- x14 black
      - x14 -- x24 black
      - q12 -- q11
      - r12 -- r10
      - s12 -- s11
      - t12 -- t10
      - u12 -- u11
      - v12 -- v10
      - w12 -- w11
      - q8 -- q6
      - r7 -- r6
      - s8 -- s6
      - t7 -- t6
      - u8 -- u6
      - v7 -- v6
      - w8 -- w6
      - p6 -- p3 red
    notes:
      - mark a3 yellow
      - mark a24 yellow
      - mark s15 yellow
      - text a3 red large bold right: V+
      - text b23 red large bold center: GND
      - text s13 red large bold center: 2+
links:
  - oscillator.PWR main.PWR
  - oscillator.GND main.GND
  - oscillator.CLK main.CLK
```

</details>

- **Oscillator board (sheet 1)**: row 17 at the top is 5 V and row 5 at the bottom is GND. The 40106 (U1) has its notch on the left, at f12–l12 and f9–l9. The one circuit used is A (pin 1, f9) → G (pin 2, g9),
  with R<sub>F</sub> (e7–g7) from G to A and C<sub>F</sub> (d9–d6, + at the top) from A to GND. The unused inputs are not left floating (B and C go to GND, D, E and F to 5 V) (a floating CMOS input draws more current and malfunctions)
- **Main board (sheet 2)**: **row 24 at the top is GND and row 3 at the bottom is 5 V** (the 4017 and the ULN2003A are inserted with the notch on the right, so the GND pins are at the top and the supply pins at the bottom).
  The 4017 (U2) has pin 16 (VDD) at m12. The upper row is, from the left, pin 8 (VSS), pin 7 (Q3), pin 6 (Q7), pin 5 (Q6), pin 4 (Q2), pin 3 (Q0), pin 2 (Q1) and pin 1 (Q5), and the lower row is pins 9 to 16.
  The ULN2003A (U3) has pin 16 (1C) at w12. The upper row is pin 8 (GND) and 7B–1B, and the lower row is pin 9 (COM) and 7C–1C
- The outputs of the 4017 go up on white wires, each shifted by one row, and cross to the inputs of the ULN2003A on the right (from the inside, Q5→7B, Q1→6B, Q0→5B, Q2→4B, Q6→3B, Q3→2B). Only Q4 (g12 in the lower row) goes around the left on a blue wire to 1B, crossing the GND wire at f22 (use insulated wire)
- Q7 (h15) to RESET (l12), and INH (j12) to VSS (f15), are connected by wires that pass under the 4017. GND of the ULN2003A (p15) goes along row 14 under the ULN2003A and from column x on the right to GND
- The 7 outputs of the ULN2003A go through R (150 Ω, columns q–w, every other one shifted in height) to pins 2–8 of J1. Pin 1 of J1 is 5 V; connect the anodes of all the LEDs on the decoration to it
- Pins 2–8 of J1 are, in order, the cathodes of the LEDs for Q5, Q1, Q0, Q2, Q6, Q3 and Q4 (D5, D1, D0, D2, D6, D3, D4). If you arrange them on the decoration in the order D0 to D6, the light flows in one direction
- The two boards are joined by 3 wires (5 V, GND, CLK) (the wires on the left of the figure: GND is black, 5 V and CLK are gray)
- **The AD3 is a temporary connection, clipped on only for checking**. Clip V+ (5 V) to a3 of the main board, GND to a24 of the main board, Scope 1+ to CLK (g6) of the oscillator board, and 2+ to 5B of the ULN2003A (s15, Q0 of the 4017). 1− and 2− go to GND
- The current drawn is about 15 mA on average (15 mA for one LED plus the ICs, LTspice). This is within the limits of Supplies on the AD3 and of the perfboard. When adding LEDs, use 5 V from USB

## Instrument settings

The instrument is Scope of the AD3. Show the clock (CLK) and Q0 of the 4017 together, and see that **Q0 goes High for one clock period only once in every 7 clocks**.

| Item | Value |
| --- | --- |
| Power | V+ of Supplies at 5 V |
| CH1 (1+) | CLK (g6 of the oscillator board). 2 V/div, 0 V half a division above the center |
| CH2 (2+) | Q0 (s15 of the main board). 2 V/div, 0 V half a division up from the bottom |
| Time range | 200 ms/div |
| Trigger | Rising edge of CH2, 2 V. Place the trigger point one division from the left |
| Measurements | Frequency, Maximum, Minimum |
| Cursors | X1 at 40 ms (Q0 is High), X2 at 500 ms (Q0 is Low) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/scope/09-led-illumination-4017.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Q0 (CH2) is High for 1 in 7 clocks (CH1)
time: 200ms/div
trigger: ch2 rising 2V at -4div
ch1: {wave: square 5.59Hz 2.5V offset 2.5V duty 47.9%, range: 2V/div, position: 0.5div}
ch2: {wave: pulse 0.797Hz 2.27V offset 2.27V duty 14.3%, range: 2V/div, position: -3.5div}
cursors: [40ms, 500ms]
measure: [freq, vmax, vmin]
```

</details>

- CH1 is a 0–5 V, 5.6 Hz square wave (High 0.086 s, Low 0.093 s). CH2 is at 4.5 V for only 0.18 s at 0.80 Hz (every 1.25 s)
- The High of CH2 does not reach 5 V because the output voltage of the 4017 drops while it feeds about 1.2 mA into the input of the ULN2003A (drawn with the LTspice value, 4.54 V)
- The figure is drawn with ideal shapes. The period of a real 40106 is off by about 20 % from part to part

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Schmitt inverter (6 circuits) | CD40106B |
| U2 | Decade counter (Johnson counter + decoding) | CD4017B |
| U3 | Darlington driver (7 circuits) | ULN2003A |
| R<sub>F</sub> | Resistor | 100 kΩ |
| C<sub>F</sub> | Electrolytic capacitor | 2.2 µF, 16 V |
| R0–R6 | Resistor (LED current limiting) | 150 Ω × 7 |
| D0–D6 | LED (on the decoration, connected by wires from J1) | Red 5 mm × 7 (any color you like. For blue and white, with a higher V<sub>F</sub>, make R 100 Ω) |
| J1 | Pin header | 8 pins (pin 1 = 5 V, pins 2–8 = LED cathodes) |
| — | Power, instruments | 5 V (USB or V+ of the AD3). Scope of the Analog Discovery 3 (1+ = CLK, 2+ = Q0, 1− and 2− = GND) |

## Values to check

| Measure | Expected value |
| --- | --- |
| How the LEDs light | The 7 light in turn for 0.18 s each, one round in 1.25 s. Only one is ever lit |
| Period of CLK | About 0.18 s (5.6 Hz). Varies by about 20 % from part to part |
| Current of the lit LED | About 15 mA (voltage across R ÷ 150 Ω) |
| Output of the ULN2003A (the lit circuit) | About 0.73 V (multimeter) |
| High of the 4017 output (input of the ULN2003A) | About 4.5 V |

## Verification with LTspice

`sim/09-led-illumination-4017.cir` solves, in a 4-second transient analysis, the 40106 oscillator (SCHMITT of LTspice, with the typical thresholds of 2.9 V and 1.9 V), the 4017 (5 D flip-flops and decoding as in 10-19, Q7 to RESET),
the 7 circuits of the ULN2003A (an assumed model, the equivalent circuit of the datasheet built with generic NPNs) and the LEDs. Each output of the 4017 is a 5 V source with an output resistance of 400 Ω (an assumption from the 1 mA at 4.6 V in the datasheet). These are not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Clock period | 0.81 × 100 kΩ × 2.2 µF ≈ 0.18 s | 0.179 s | Agrees |
| Time for the LEDs to go around once | 7 × 0.18 s ≈ 1.25 s | 1.255 s | Agrees |
| Lighting order | Q0 → Q1 → … → Q6 → Q0 | D1, D2, …, D6, D0 light 0.179 s apart | Agrees |
| LEDs lit at the same time | always 1 | 0–2 (0 or 2 only for an instant at the switchover) | Agrees |
| LED current, output voltage of the ULN2003A | about 15 mA, about 0.73 V | 15.2 mA, 0.734 V | Agrees |
| High of the 4017 (input of the ULN2003A) | about 4.5 V | 4.54 V | Agrees |
| Average supply current | about 15 mA | 14.9 mA | Agrees |

</details>

## Sources

Original work. The output current of the CD4017B is from the [CD4017B datasheet (TI)](https://www.ti.com/lit/ds/symlink/cd4017b.pdf), and the input resistance, equivalent circuit and ratings of the ULN2003A are from the [ULN2003A datasheet (TI)](https://www.ti.com/lit/ds/symlink/uln2003a.pdf).

See also: [Ring counter (Wikipedia). It has a section on the Johnson counter](https://en.wikipedia.org/wiki/Ring_counter)
