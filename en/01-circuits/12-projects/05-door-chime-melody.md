---
book: circuits
chapter: 12
id: 12-5
title: Door Chime / Melody IC
tier: 200
source: 自作
board: PF
era: 古
ja: f0cf6f5f410052458ed45ebd02248dc5b37a49b7
---

# 12-5 Door Chime / Melody IC

A melody IC packs a ROM that holds a tune, an oscillator circuit and an output into the 3-pin body of a TO-92. It plays its tune as soon as power is applied.
The classic part, long used for telephone hold music, toys and door chimes, is the UM66T (the end of the part number differs for each tune; -19L is "Für Elise", and so on).
Here the UM66T is powered only while the button is held, and its output switches a 2SC1815 on and off to sound a speaker.

The supply of the UM66T is 1.3 to 3.3 V (operating voltage in the datasheet). Applying 5 V directly exceeds this range (the absolute maximum is 5.0 V), so
a resistor and a zener diode bring it down to 3.0 V (the zener voltage regulation of 5-2).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/circuit/05-door-chime-melody.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 While pressed, 3.0 V to UM66T, Q1 drives the speaker
parts:
  VCC: vcc 1,1 5V
  SW1: button 1,1 1,2.5 l=$\mathrm{SW1}$
  R1: resistor 1,2.5 3,2.5 1k
  DZ: zener 3,4.5 3,2.5 3.0V l=$D_Z$
  C1: ecap 4,2.5 4,4.5 100u
  G1: ground 3,4.5
  G2: ground 4,4.5
  U1: ic3 6.5,3.5 r180 UM66T
  G4: ground 5.25,4.5
  R2: resistor 8,3.5 9.25,3.5 4.7k
  Q1: npn 10,3.5
  VCC: vcc 10,1 5V
  R3: resistor 10,1 10,2 100
  SP1: speaker 10,2 10,3 8 l=$\mathrm{SP1}$
  G3: ground 10,4.5
wires:
  - 3,2.5 -- 4,2.5 -- 6.5,2.5
  - U1.2 -- 6.5,2.5
  - U1.3 -| 5.25,4.5
  - U1.1 -- 8,3.5
  - 9.25,3.5 -- Q1.B
  - 10,3 -- Q1.C
  - Q1.E -- 10,4.5
style:
  grid: on
```

</details>

- Pressing SW1 lets R1 (1 kΩ) and D<sub>Z</sub> (a 3.0 V zener) hold VDD of the UM66T (PIN 2) at 3.0 V. The UM66T draws at most 50 µA,
  so almost all of the roughly 2 mA in R1 flows through D<sub>Z</sub>
- C1 (100 µF) keeps the supply from dropping out when the button contacts bounce. After release, the charge on C1 keeps it playing for about 0.5 seconds (calculated value; see "Values to check" below)
- The output of the UM66T (PIN 1) is a square wave that swings between VDD and GND at the frequency of the note. The output can supply 2 mA or more (datasheet),
  so it drives the base of Q1 (2SC1815) directly through R2 (4.7 kΩ) (the same form as the application example in the datasheet)
- The speaker (8 Ω) is driven from 5 V in series with R3 (100 Ω). The current at the instant Q1 turns on is 5 V ÷ 108 Ω ≈ 43 mA. The average power in R3 is 0.09 W, so use a 1/2 W part
- Looking at the flat face, the 3 pins of the UM66T are PIN 1 (O/P), PIN 2 (VDD) and PIN 3 (VSS) from the left (Pin Configuration (Front View) in the datasheet)

## Building it on a perfboard

It is finished as a project, so it is built on a perfboard.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/perfboard/05-door-chime-melody.svg)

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
  SW1: button b13
  R1: resistor e11 h11 1k
  DZ: zener j6 j10 3.0V
  C1: capacitor/electrolytic l11 l7 100u v=16V
  U1: ic3 p9 o9 n9 UM66T
  R2: resistor q7 u7 4.7k
  Q1: transistor x7 w7 v7 2SC1815
  R3: resistor v16 v13 100
  SP1: sip2 v11
wires:
  - PWR -- b17 red
  - b17 -- v17 red
  - v17 -- v16 red
  - GND -- j5 black
  - j5 -- l5 black
  - l5 -- n5 black
  - n5 -- x5 black
  - b13 -- b17 red
  - d11 -- e11
  - h11 -- j11
  - j11 -- j10
  - j11 -- l11
  - l11 -- o11
  - o11 -- o9
  - j6 -- j5 black
  - l7 -- l5 black
  - n9 -- n5 black
  - p9 -- p7
  - p7 -- q7
  - u7 -- v7
  - x7 -- x5 black
  - v13 -- v11
  - w11 -- w7
notes:
  - mark a17 yellow
  - mark a5 yellow
  - mark p7 yellow
  - mark w8 yellow
  - text a17 red large bold right: V+
  - text b4 red large bold center: GND
  - text p6 red large bold center: 1+
  - text x9 red large bold center: 2+
```

</details>

- The view is from the component side. Row 17 at the top is 5 V and row 5 at the bottom is GND. Supplies on the AD3 connects at a17 and a5 at the left end
- SW1 (b13) has its upper two pins to 5 V and goes from d11 at the bottom to R1 (e11 to h11). From h11, row 11 carries it to the right, past D<sub>Z</sub> (j6 to j10, stripe at the top = cathode at the top) and C1 (l11 to l7, + at the top),
  and down to VDD of the UM66T (o9)
- Insert the UM66T (U1) with the flat face toward you, **in the order PIN 3, PIN 2, PIN 1 from the left** (n9, o9, p9). The figure is viewed from above, so PIN 1 (O/P) is on the right. PIN 3 (n9) goes to GND
- From PIN 1 (p9), through R2 (q7 to u7), to the base of Q1 (v7). Q1 (2SC1815) is at x7, w7, v7 in the order E C B. E (x7) goes to GND
- R3 (v16 to v13) runs from 5 V to pin 1 of the speaker pin header SP1 (v11, w11). Pin 2 of SP1 (w11) goes to the collector of Q1 (w7). The speaker wires plug into this pin header
- **The AD3 is a temporary connection clipped on only while measuring**. Clip V+ (5 V) to a17, GND to a5, Scope 1+ to the output of the UM66T (p7), and 2+ to the collector of Q1 (w8). 1− and 2− go to GND
- The current is about 23 mA on average (LTspice below). This is within the guide for Supplies on the AD3 on USB power (1 W for both rails, 200 mA at 5 V) and within the perfboard limits

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Melody IC | UM66T (the tune differs with the number at the end, e.g. UM66T-19L) |
| Q1 | NPN transistor | 2SC1815 |
| D<sub>Z</sub> | Zener diode | 3.0 V (0.5 W). A part below 3.3 V to match the supply of the UM66T (1.3 to 3.3 V) |
| R1 | Resistor | 1 kΩ |
| R2 | Resistor | 4.7 kΩ |
| R3 | Resistor (limits the speaker current, 1/2 W) | 100 Ω |
| C1 | Electrolytic capacitor | 100 µF, 16 V |
| SW1 | Tactile switch | — (stands in for the doorbell button) |
| SP1 | Speaker (connected to a 2-pin header) | 8 Ω, small part of about 0.5 W |
| — | Power and instruments | V+ (5 V) of Supplies and Scope on the Analog Discovery 3 (1+ = output of U1, 2+ = collector of Q1, 1− and 2− = GND) |

## Instrument settings

The instrument is Scope on the AD3. While SW1 is held, overlay the output of the UM66T and the collector of Q1, and watch **the collector fall to about 0.4 V only while the output is H**.
The pitch of the tune keeps changing, so Fig. 3 shows as an example the instant the note A (440 Hz) is playing.

| Item | Value |
| --- | --- |
| Power | V+ of Supplies at 5 V |
| CH1 (1+) | Output of the UM66T (PIN 1). 1 V/div, 0 V half a division above the center |
| CH2 (2+) | Collector of Q1. 2 V/div, 0 V half a division up from the bottom |
| Time range | 1 ms/div |
| Trigger | Rising edge of CH1, 1.5 V. Place the trigger point one division from the left |
| Measurements | Frequency, Maximum, Minimum |
| Cursors | X1 at 0.5 ms (output H), X2 at 1.7 ms (output L) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/scope/05-door-chime-melody.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Note A 440 Hz, UM66T output (CH1), collector (CH2)
time: 1ms/div
trigger: ch1 rising 1.5V at -4div
ch1: {wave: square 440Hz 1.5V offset 1.5V, range: 1V/div, position: 0.5div}
ch2: {wave: = 5V - 4.6V * ch1 / 3V, range: 2V/div, position: -3.5div}
cursors: [0.5ms, 1.7ms]
measure: [freq, vmax, vmin]
```

</details>

- CH1 is a square wave from 0 to 3.0 V (it swings up to VDD = the 3.0 V of D<sub>Z</sub>). CH2 is inverted: about 0.4 V while the output is H (Q1 saturated) and 5 V while it is L
- At X1, CH1 = 3.0 V and CH2 ≈ 0.4 V; at X2, CH1 = 0 V and CH2 = 5 V. The figure shows the ideal shape; on the real collector, a kick from the speaker coil (a peak on the rising edge) rides on top
- The oscillation of the UM66T (63 to 117 kHz in the datasheet) is divided down inside the IC to make the notes. The pitch can be off by about ±30 % from part to part (rough guide)

## Values to check

| Measure | Expected value |
| --- | --- |
| While SW1 is held | The tune plays (the tune of the UM66T) |
| VDD of the UM66T (PIN 2) | About 3.0 V (multimeter) |
| Current while Q1 is on | About 43 mA (voltage across R3 ÷ 100 Ω, calculated value) |
| After SW1 is released | Stops after about 0.5 seconds (the time for C1, 100 µF, to fall from 3.0 V to 1.3 V with the UM66T and R2 drawing about 0.3 mA on average; calculated value) |

## Verification with LTspice

`sim/05-door-chime-melody.cir` solves the state with SW1 pressed. The UM66T is represented by a current source drawing 50 µA from VDD and an output that swings between VDD and GND at 440 Hz (assumed internal resistance 300 Ω);
D<sub>Z</sub> is a 3.0 V zener (assumed model), Q1 is a substitute for the 2SC1815, and the speaker is an 8 Ω resistor. These are not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| VDD of the UM66T | about 3.0 V | 3.03 V | Agrees |
| Base current of Q1 | (3.0 V − 0.7 V) ÷ 5 kΩ ≈ 0.46 mA | 0.45 mA | Agrees |
| Current and collector voltage while Q1 is on | about 43 mA, about 0.4 V | 42.6 mA, 0.40 V | Agrees |
| Average power in R3 | 0.09 W | 0.091 W | Agrees (less than half of 1/2 W) |
| Average current drawn from 5 V | about 23 mA | 23.3 mA | Agrees |

</details>

## Sources

Original work. The supply range, output current, pin order and application example (an NPN transistor driving a speaker) of the UM66T are from the [UM66T datasheet](https://kyohritsu.com/eclib/OTHER/DATASHEET/um66t.pdf).

See also: [Zener diode (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ツェナーダイオード)
