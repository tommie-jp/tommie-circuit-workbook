---
book: circuits
chapter: 13
id: 13-3
title: Watching the CV-to-CC crossover with a load
tier: 100
source: 自作
board: BB
ja: 92792b64cb475a99dc15e5629c1c070a4e818d8b
---

# 13-3 Watching the CV-to-CC crossover with a load

13-1 (CV) and 13-2 (CC) were seen in separate circuits. This exercise **keeps the same circuit and changes the
load**, and shows the moment the supply switches from CV to CC in a table and in a V-I line graph.
It follows the same idea as Fig. 1 of 0-6, with the values stepped finely.

## Overview

The load is a variable resistor (here a trimmer potentiometer used as a two-terminal variable resistor, a
rheostat), turned from high to low.

- While the load resistance is high, the current needed is below the limit, so the supply is in CV. The output
  voltage stays constant as set, and the current rises as the load resistance falls
- At some resistance, the current needed reaches the current limit (the crossover point)
- Below that load resistance the supply is in CC. The output current stays constant at the limit, and the voltage
  falls in proportion to the load resistance (V = I<sub>limit</sub> × R)

The resistance at the crossover point is calculated from the set voltage V<sub>set</sub> and the current limit
I<sub>limit</sub> as R<sub>crossover</sub> = V<sub>set</sub> / I<sub>limit</sub>.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/circuit/03-cv-cc-crossover-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Supply with a variable-resistor load
parts:
  U1:
    type: device
    at: 2,2
    label: PSU
    pins: ["+", "GND", "-"]
    turn: mirror
  RL: resistor-var 6,2 6,4 1k
  G1: ground 6,4
  G2: ground 3,3
wires:
  - U1.+ -| 6,2
  - U1.- -| 3,3
style:
  grid: on
  pitch: 1.2
```

</details>

Set the voltage to **6.0 V** and the current limit to **15 mA**. The crossover point is

R<sub>crossover</sub> = 6.0 V / 15 mA = **400 Ω** (calculated value)

## Wiring diagram

**Shorting the wiper of a trimmer potentiometer to one end** turns it into a two-terminal variable resistor
(rheostat).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/breadboard/03-cv-cc-crossover.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 A trimmer as the load, with RS and the AD3
board: half
parts:
  PSU:
    type: device
    at: top
    label: PSU
    pins: ["+", "-", "GND"]
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, 2+, 1-, 2-, GND]
  RL: potentiometer c10(1) c11(W) c12(2) 1k
  RS: resistor e12 e16 10
wires:
  - PSU.+ -- +t3 red
  - +t10 -- a10 red
  - e10 -- e11
  - a16 -- -t16 black
  - PSU.- -- -t9 black
  - AD.1+ -- a12 orange
  - AD.2+ -- +t14 gray
  - AD.1- -- -t18 black
  - AD.2- -- -t20 black
  - AD.GND -- -t22 black
```

</details>

- Joining pin 1 (column 10) and W (column 11) of `RL` (the trimmer) with a jumper (e10 to e11) makes a rheostat in
  which only the resistance from there to pin 2 (column 12) acts. Turning the knob changes it from 0 Ω to 1 kΩ
- Pins 1 and 2 may be swapped (a resistor has no polarity)
- RS (10 Ω) is put in series below RL to turn the current into a voltage. Because of RS, the actual crossover is at
  390 Ω (the XY section below). The table below is the ideal calculation without RS
- 1+ of the AD3 is between RL and RS (column 12), and 2+ is on the red rail (the supply output). 1−, 2− and GND are on
  the blue rail (the − of the supply). The supply output floats from earth, so GND may be clipped to −

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| RL | Trimmer potentiometer (connected as a rheostat) | 1 kΩ |
| — | Regulated supply | With CV/CC (both voltage and current adjustable) |
| RS | Resistor (1/4 W) | 10 Ω (a shunt that turns current into voltage) |
| — | Analog Discovery 3 | Two Scope channels (channel 1 the RS voltage, channel 2 the supply output voltage) |

## Instrument settings

The bench power supply is the subject of this exercise, so the power comes from a regulated supply, not from the
Supplies of the AD3 (the only limits for Supplies in the AD3 Reference Manual are total power (Max Power) and
temperature; there is no current limit (CC), so it does not suit a current-limit experiment).
The AD3 watches the supply output with Scope. The output is DC, so the change as the knob turns the load is seen as a
waveform over time.
The current through the breadboard is at most 15 mA, within the range of the breadboard (200 mA per hole).

| Item | Value |
| --- | --- |
| Supply voltage setting | 6.0 V |
| Supply current limit | 15 mA |
| Load | Turn the 1 kΩ trimmer from high to low |
| Scope of the AD3 | Channel 1 (RS voltage = current) 25 mV/div, channel 2 (output voltage) 1 V/div, time base 1 s/div. 0 V near the bottom of the screen (0.5 divisions from the bottom). DC coupling |
| Trigger | Single, armed on a rising edge of channel 1. Turn the knob all the way over about 8 seconds |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/scope/03-cv-cc-crossover.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Load 1 kΩ to 0 Ω in 8 s, current caps, voltage falls
time: 1s/div
trigger: ch1 rising 59.4mV at -5div
ch1: {wave: "= min(60V / (1000 * max(1 - t / 8s, 0) + 10), 150mV)", range: 25mV/div, position: -3.5div}
ch2: {wave: "= min(0.015V * (1000 * max(1 - t / 8s, 0) + 10), 6V)", range: 1V/div, position: -3.5div}
cursors: [4.88s, 8.5s]
measure: [vmax, vmin]
notes:
  - text ch2 5s 6V: Enters CC (4.88 s)
```

</details>

Fig. 3 is the ideal (calculated) screen, the shape when the knob is turned at a constant speed over 8 seconds.
Channel 1 is the voltage of RS (current × 10 Ω), and channel 2 is the output voltage of the supply.
Read it as follows.

- The left part (up to 4.88 s) is CV. Channel 2 is flat at 6.0 V, and channel 1 (the current) rises as the load falls
- X1 (4.88 s) is the crossover point. Channel 1 reaches 150 mV (= 15 mA), and channel 2 is still 6.0 V
- Right of X1 is CC. Channel 1 is flat at 150 mV (15 mA), and channel 2 falls in proportion to the load
- At 8 s the knob reaches 0 Ω. At X2 (8.5 s) channel 2 is 0.15 V (the share of RS) and channel 1 stays at 150 mV

## Values to check

Readings of Fig. 3 (calculated values). Channel 1 maximum 150 mV, minimum 59.4 mV (60 V ÷ 1010). Channel 2 maximum
6.00 V, minimum 0.15 V.

Output voltage and current for each load resistance (calculated values). 400 Ω is the crossover point.

| Load R | State | Output voltage (calculated) | Output current (calculated) |
| --- | --- | --- | --- |
| 1000 Ω | CV | 6.00 V | 6.0 mA |
| 700 Ω | CV | 6.00 V | 8.6 mA |
| 500 Ω | CV | 6.00 V | 12.0 mA |
| 400 Ω | Crossover point | 6.00 V | 15.0 mA |
| 300 Ω | CC | 4.50 V | 15.0 mA |
| 200 Ω | CC | 3.00 V | 15.0 mA |
| 100 Ω | CC | 1.50 V | 15.0 mA |
| 50 Ω | CC | 0.75 V | 15.0 mA |

- In CV (400 Ω and above), the voltage stays constant at 6.00 V and the current rises in inverse proportion to the
  load. In a V-I line graph with current on the horizontal axis and voltage on the vertical axis, this part is a
  horizontal line: the voltage does not change as the current rises
- In CC (below 400 Ω), the current stays constant at 15.0 mA and the voltage falls in proportion to the load. In the
  graph the line turns here and goes straight down at 15 mA as a vertical line
  (the two lines make a "┐" shape. This is the output characteristic of the supply)
- The power at 400 Ω is I<sup>2</sup>R = (15 mA)<sup>2</sup> × 400 Ω ≈ 90 mW, the largest in this table (on the CV
  side the power falls as R grows, and on the CC side it falls as R shrinks). It is well within the rating of a
  trimmer (around 0.5 W is common)

CV in 13-1 and CC in 13-2 correspond to the two ends of this table (the 1000 Ω side and the 100 Ω side), each seen
with a concrete load: a resistor and an LED.

## Drawing the V-I graph on the oscilloscope

Instead of measuring the 8 points of the table one by one, use the XY mode of the oscilloscope (a display that plots
points with CH1 on the horizontal axis and CH2 on the vertical axis) to draw the voltage and current as a line while
the knob turns. An oscilloscope cannot measure current directly, so a 10 Ω shunt resistor RS (a small resistor that
turns current into voltage) is put below the load, and the voltage across it (10 Ω × 1 mA = 10 mV) stands in for the
current (Fig. 4).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/circuit/03-cv-cc-crossover-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 4 A shunt turns current into voltage for XY mode
parts:
  U1:
    type: device
    at: 2,2
    label: PSU
    pins: ["+", "GND", "-"]
    turn: mirror
  RL: resistor-var 6,2 6,4 1k
  RS: resistor 6,4 6,6 10
  M1: voltmeter 9,4 9,6 l=$\mathrm{CH1}$
  M2: voltmeter 12,2 12,6 l=$\mathrm{CH2}$
  G1: ground 6,6
  G2: ground 3,3
wires:
  - U1.+ -| 6,2
  - U1.- -| 3,3
  - 6,4 -- 9,4
  - 6,6 -- 9,6 -- 12,6
  - 6,2 -- 12,2
style:
  grid: on
  pitch: 1.2
```

</details>

- CH1 (horizontal axis X) is across RS = the current. CH2 (vertical axis Y) is the supply output = the voltage
- Clip the ground (alligator clip) of both probes to the − of the supply (GND in the figure), and nowhere else. The
  ground of the oscilloscope is tied to the earth of the outlet, and clipping it anywhere else shorts that point to
  earth. The supply output normally floats from earth, so clipping to − is fine
- Use the breadboard of Fig. 2 as it is. Channel 1 (1+) of the AD3 is CH1 (column 12, the top end of RS), and channel 2
  (2+) is CH2 (the + rail)

Procedure:

1. Put the oscilloscope in XY mode and set it as in the table below. Set the persistence (how long the trace stays)
   long (infinite or about 10 seconds)
2. Turn the trimmer to its highest (1 kΩ), then turn the supply output on
3. Turn the knob slowly all the way to the low end over about 5 seconds. A dot runs across the screen and its trail
   becomes a line
4. When done, stop the screen (Stop / Single) and read it. Reading the corner with the cursors gives the crossover
   current and voltage

| Item | Setting |
| --- | --- |
| Display | XY (CH1 horizontal, CH2 vertical) |
| CH1 (current) | DC coupling, 20 mV/div (1 division = 2 mA), position with 0 at the left edge |
| CH2 (voltage) | DC coupling, 1 V/div, position with 0 at the bottom edge |
| Persistence | Infinite or 10 seconds |
| Supply | 6.0 V, current limit 15 mA (same as above) |

The shape you should see (calculated values):

| Part | Line on the screen | Position |
| --- | --- | --- |
| CV (high load) | Horizontal line | at 6.0 V vertically (6 divisions), from 6 mA (60 mV) to 15 mA (150 mV) horizontally |
| Crossover point | Corner | 15 mA and 6.0 V. With RS added, the load resistance crosses over at 390 Ω (6.0 V ÷ 15 mA − 10 Ω) |
| CC (low load) | Vertical line | stays at 15 mA (7.5 divisions) horizontally, going down from 6.0 V. Turned all the way to 0 Ω, it goes down to 0.15 V (the share of RS) |

- If the corner is rounded or the vertical CC line leans a little, that comes from the response of the supply's
  current-limit circuit and from the internal resistance of the output (13-6 deals with this). Compare with the
  ideal corner of the table
- If dots stick out to the right of the corner for an instant, they are traces of current from the supply's output
  capacitor at the moment of crossover. Turning the knob more slowly makes them smaller
- With the AD3 of Fig. 2 as it is, the XY mode of Scope in WaveForms (2-5 of the Analog Discovery book) draws the same
  line. The Supplies of the AD have no current limit, so use a regulated supply for power

## Verification with LTspice (not applicable)

The subject is the CV / CC behavior of the regulated supply, and the inside of the supply has not been modeled in
SPICE.
The numbers in the text were checked by arithmetic. The crossover point is 6.00 V ÷ 15 mA = 400 Ω. In CC the voltage
is I<sub>limit</sub> × R: 4.50 / 3.00 / 1.50 / 0.75 V at 300 / 200 / 100 / 50 Ω. The power at 400 Ω is
(15 mA)² × 400 Ω ≈ 90 mW.

## Sources

Original work.

See also: [Regulated power supply (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/安定化電源), [Current source (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/定電流源), [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope)
