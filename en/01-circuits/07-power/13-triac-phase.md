---
book: circuits
chapter: 7
id: 7-13
title: Triac phase control (low-voltage AC)
tier: 200
source: 自作
era: 古
ja: d5d418956186e305d71a7ce12b390a0019e393d1
---

# 7-13 Triac phase control (low-voltage AC)

Dimmers for incandescent lamps and speed controls for fans and power tools were for a long time made with **triac**
phase control.
A triac is a switch that turns ON between its two main terminals (MT1 and MT2) when a small current flows into its gate,
and stays ON until the main current falls to near 0.
The current may flow in either direction, so it can switch both the positive and the negative half cycles of AC.

**Phase control** fires the triac partway through each half cycle of AC (at the phase angle α (alpha)) and waits for it to
turn off by itself at the end of the half cycle (where the current is 0).
With a small α almost all the voltage is applied to the load; with a large α only a little is. The firing time is set by
the delay of a resistor and a capacitor (RC).

**This exercise does not use the mains (AC 100 V)**. It uses the output of a 12 V AC adapter with a transformer inside
(a type whose output is AC), and the load is a resistor.
An AC 100 V dimmer puts a DIAC (a device that conducts at about 30 V) in front of the gate to make the firing time
consistent, but 12 V does not reach that voltage, so the RC voltage goes to the gate through a single resistor. Instead,
a triac with a sensitive gate (one that fires at a few mA) is used.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/circuit/13-triac-phase.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Triac phase control of 12 V AC (VR delays firing)
parts:
  V1: sine 1.2,2 1.2,6 l=$\mathrm{AC}$
  M1: voltmeter 3.2,2 3.2,6 l=$\mathrm{CH1}$
  RL: resistor 4,2 5.2,2 220
  M2: voltmeter 5.8,2 5.8,6 l=$\mathrm{CH2}$
  TR1: triac 7.8,2.8 7.8,5.2 Z0103MA
  R1: resistor 8.8,2 10.2,2 1k
  VR: resistor-var 10.2,2 11.6,2 10k
  RG: resistor 11.6,2.8 11.6,4.2 1k
  C1: capacitor 12.8,2 12.8,6 1u
  G1: ground 7.8,6.4
wires:
  - 1.2,2 -- 3.2,2 -- 4,2
  - 5.2,2 -- 5.8,2 -- 7.8,2 -- 8.8,2
  - 7.8,2 -- 7.8,2.8
  - 11.6,2 -- 12.8,2
  - 11.6,2 -- 11.6,2.8
  - 11.6,4.2 -- 11.6,4.6
  - 11.6,4.6 -| TR1.g
  - 7.8,5.2 -- 7.8,6
  - 7.8,6 -- 7.8,6.4
  - 1.2,6 -- 3.2,6 -- 5.8,6 -- 7.8,6 -- 12.8,6
notes:
  - text 8.4,2.5: MT2
  - text 8.4,5.5: MT1
style:
  grid: on
  pitch: 1.2
```

</details>

- V1 is the output of the 12 V AC adapter (12 V<sub>rms</sub>, peak value 12 × √2 ≈ 17 V<sub>p</sub>). The transformer isolates it from the mains,
  so one side (the lower line in the figure) may be common with the GND of the AD3. The frequency is the same as the
  mains: 50 Hz (period 20 ms) in eastern Japan and 60 Hz (16.7 ms) in western Japan
- RL (220 Ω, 2 W) is the load. The peak current while ON is 17 V ÷ 220 Ω ≈ 77 mA, and fully ON it takes
  12² ÷ 220 ≈ 0.65 W
- TR1 (Z0103MA, TO-92) is a triac with a sensitive gate. In the documentation (for the Z0103MN of the same series), the
  gate trigger current I<sub>GT</sub> is at most 3 mA (5 mA only for the combination of MT2 negative and gate
  positive), the holding current I<sub>H</sub> is at most 7 mA, and the latching current I<sub>L</sub> is at most
  7–15 mA.
  With a 77 mA load it can stay ON after firing
- R1 (1 kΩ), VR (a 10 kΩ variable resistor) and C1 (1 µF) are the RC that sets the firing time. The voltage of C1 rises
  later than the voltage of MT2, and the triac fires where the gate current through RG (1 kΩ) reaches I<sub>GT</sub>. The
  larger VR is, the larger the delay (α).
  At the moment it fires, the voltage of MT2 falls to about 1 V, so no current flows in the RC for the rest of the half
  cycle
- In the negative half cycle, the voltage of C1 and the gate current are both negative, and it fires in the same way (a
  triac fires with gate current in either direction)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/breadboard/13-triac-phase.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Triac phase control (− rail is one AC side, common)
board: half
parts:
  RL: resistor b2 b6 220
  TR1: triac d6(T2) d7(G) d8(T1) Z0103MA cap=below:3,0
  RG: resistor c7 c12 1k
  R1: resistor g6 g10 1k
  VR: potentiometer h10 h11 h12 10k
  C1: capacitor/film g12 g16 1u
  ACA:
    type: device
    at: top
    label: AC adapter 12V (AC output)
    pins: [AC2, AC1]
  AD:
    type: device
    at: top
    label: AD3 (Scope)
    pins: [1+, 2+, 1-, 2-, GND]
wires:
  - ACA.AC1 -- a2 orange
  - ACA.AC2 -- -t1 black
  - a8 -- -t8 black
  - e6 -- f6 orange
  - i11 -- i12 white
  - e12 -- f12 green
  - j16 -- -b16 black
  - -t29 -- -b29 black
  - AD.1+ -- c2 blue
  - AD.2+ -- a6 yellow
  - AD.1- -- -t20 black
  - AD.2- -- -t22 black
  - AD.GND -- -t24 black
```

</details>

- One side of the AC adapter (AC1, orange) goes to column 2 and the other side (AC2) to the upper − rail. The − rail is
  the common of this circuit (the MT1 side), and the GND of the AD3 is here too. The upper and lower − rails are tied at
  column 29
- Column 6, at the end of RL (columns 2→6), is the MT2 node. TR1 goes in columns 6, 7 and 8 (column 6 T2 = MT2, column 7
  G, column 8 T1 = MT1). Column 8 goes to the − rail.
  **The pin order of TO-92 triacs differs between manufacturers** (the NXP and WeEn documentation gives pin 1 T2, pin 2 G,
  pin 3 T1). Check the documentation of the part you bought and insert it to match T2, G and T1 in the figure
- An orange wire takes column 6 down to the lower block, followed by R1 (columns 6→10) and VR (columns 10–12; the middle
  pin (the wiper) is shorted to column 12 with a white wire to make a variable resistor).
  Column 12 is the top node of C1, going to C1 (columns 12→16; column 16 goes to the − rail) and, by a green wire, to
  column 12 of the upper block. From column 12 of the upper block, RG goes to G in column 7
- 1+ (blue) of Scope is on column 2 of AC1 (`c2`), and 2+ (yellow) is on column 6 of MT2 (`a6`). 1−, 2− and GND go to
  the − rail
- This is within the range of the breadboard (steady 12 V, at most 20 V<sub>p</sub>, 200 mA per hole). Use an AC adapter whose
  output is AC (a transformer type). With an adapter whose output is DC, this circuit does not work

## Instrument settings

The instrument is Scope of the Analog Discovery 3 (the output of the AC adapter and the voltage of MT2). The firing time
is seen in the time waveform. The power comes from the AC adapter; Supplies and Wavegen of the AD3 are not used.
In Scope, put 1+ on AC1 and 2+ on MT2, both channels at 10 V/div, 5 ms/div. To keep them apart, place CH1 2 divisions
up and CH2 2 divisions down. Trigger on a rising edge of CH1 at 0 V.
Show CH1 − CH2 (the voltage across the load RL) in Math, overlaid at the same position as CH1, and read the RMS of Math
in Measurements. Fig. 3 is the shape at 50 Hz with VR set to 6 kΩ.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/scope/13-triac-phase.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 MT2 (CH2) drops to 0 V at α 73° (50 Hz, VR 6 kΩ)
time: 5ms/div
trigger: ch1 rising 0V at -3div
ch1: {wave: sine 50Hz 16.97V, range: 10V/div, position: 2div}
ch2: {wave: "= ch1 * step(cos(2 * pi * 100Hz * t - 1.279) - 0.288)", range: 10V/div, position: -2div}
math: {expr: ch1 - ch2, unit: V, range: 10V/div, position: 2div}
cursors: [0, 4.07ms]
measure: [vpp, rms, freq]
```

</details>

Fig. 3 shows the ideal shape, with the voltage of MT2 while the triac is on (about 0.8 V) drawn as 0 V. At the start of
each half cycle (0 to 4.07 ms) TR1 is OFF, and MT2 follows the same shape as the AC (almost no current flows in RL).
When it fires at 4.07 ms (α = 4.07 ÷ 10 × 180° ≈ 73°), MT2 falls to near 0 V and the rest of the voltage is across RL
(Math). The negative half cycle (from 10 ms) fires with the same delay.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| TR1 | Triac (sensitive gate, TO-92) | Z0103MA (600 V, 1 A, I<sub>GT</sub> at most 3 mA, I<sub>H</sub> at most 7 mA) |
| RL | Resistor (load, 2 W) | 220 Ω (0.65 W fully ON; within half of 2 W) |
| R1 | Resistor | 1 kΩ (limits the current when VR is at 0) |
| VR | Variable resistor | B10K (10 kΩ) |
| RG | Resistor (gate series) | 1 kΩ |
| C1 | Film capacitor | 1 µF |
| — | Power supply | A 12 V AC adapter (a transformer type with AC output; a triac is a device for AC, so 5 V DC would not make the exercise) |
| — | Instruments | Scope of the Analog Discovery 3 (1+ = AC1, 2+ = MT2, 1−, 2− and GND = common) |

## Values to check

The values in the table are LTspice values, not measured. The gate sensitivity of the triac model is about 1.3 mA (on
the sensitive side of the 3 mA maximum in the documentation), and real parts differ from one to another.
On a real part the VR position that gives the same α will differ from the table. Read the RMS in Measurements on Math
(CH1 − CH2).

| VR | α (50 Hz) | Load voltage (RMS, 50 Hz) | α (60 Hz) | Load voltage (RMS, 60 Hz) |
| --- | --- | --- | --- | --- |
| 0 Ω | 27° | 11.2 V | 29° | 11.4 V |
| 2 kΩ | 44° | 10.9 V | 47° | 11.0 V |
| 4 kΩ | 58° | 10.4 V | 63° | 10.3 V |
| 6 kΩ | 73° | 9.6 V | 80° | 9.2 V |
| 8 kΩ | 93° | 8.3 V | 104° | 7.4 V |
| 9 kΩ | Fires only in the negative half cycle | 5.6 V | Fires only in the negative half cycle | 4.5 V |
| 10 kΩ | Does not fire | 0.5 V | Does not fire | 0.5 V |

- **A single RC stage can delay α only to around 90°**. The delay of an RC is less than 90°, and the more it delays, the
  smaller the voltage of C1 becomes, until the gate current no longer reaches I<sub>GT</sub>.
  At that boundary it suddenly stops firing (9–10 kΩ in the table). For more delay, use two RC stages
- **At the boundary only one half cycle may fire** (9 kΩ in the table). The gate trigger current differs with direction
  (the documentation also gives 5 mA for MT2 negative and gate positive).
  When only one side fires, a DC component appears on the load, which is bad for a transformer load
- **α differs between 50 Hz and 60 Hz**. The reactance of C1, 1/(2πfC) (π is pi), is smaller at 60 Hz
  (3.18 kΩ → 2.65 kΩ), so the same VR gives a larger delay angle.
  Built in western Japan, the same VR position is on the slightly dimmer side (lower load voltage)
- The ideal load voltage (with the on-state voltage taken as 0) is 12 V × √(1 − α/π + sin 2α / (2π)), 9.9 V at α = 73°.
  The difference from the 9.6 V of LTspice is the voltage across TR1 while it is on (about 0.8 V)

## Verification with LTspice

Fig. 1 was run in `sim/13-triac-phase.cir`. The triac is modeled as two thyristors (PNP and NPN pairs) in antiparallel,
with negative gate current sent to the other pair; the trigger current of about 1.3 mA and the holding current are
assumptions placed inside the maximum values in the documentation. Not measured. VR (0–10 kΩ) and the frequency (50 and
60 Hz) were swept.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| α (50 Hz, VR 0 / 2 k / 4 k / 6 k / 8 kΩ) | values in the table | 26.6° / 43.8° / 58.3° / 73.3° / 92.6° | The values in the text are the LTspice readings |
| α (60 Hz, same VR) | values in the table | 28.7° / 47.4° / 63.3° / 79.9° / 103.6° | The values in the text are the LTspice readings |
| VR 9 kΩ / 10 kΩ | one side only / does not fire | fires only in the negative half cycle / does not fire (gate current 1.1 mA) | Agrees |
| Peak load current | about 77 mA | 73.5 mA | Agrees (smaller by the 0.8 V of TR1) |
| MT2 voltage while ON | about 0.8 V | 0.79 V | Agrees |
| Peak gate current | fires where it reaches I<sub>GT</sub> | 1.23 mA | Agrees (near the I<sub>GT</sub> of the model) |
| RMS of Math in Fig. 3 (ideal) | 9.9 V | (value of the ideal equation) | The 0.3 V difference from the 9.6 V of LTspice is the drop in TR1 |

</details>

## Sources

Original work.

See also: [Triac (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/トライアック), [Phase-fired controller (Wikipedia)](https://en.wikipedia.org/wiki/Phase-fired_controller), [Littelfuse Z0103MN/Z0107MN/Z0109MN datasheet](https://www.farnell.com/datasheets/2240175.pdf)
