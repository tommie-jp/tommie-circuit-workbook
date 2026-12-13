---
book: circuits
chapter: 7
id: 7-9
title: Brushless motor principle (three-phase, simplified)
tier: 200
source: 自作
era: 今
ja: 960c8bd320caf1ad1b17a4f9419e4f7e8ebe7ed0
---

# 7-9 Brushless motor principle (three-phase, simplified)

In the DC motor of 7-2, brushes and a commutator mechanically switch the direction of the current in the windings on the
rotating side (the rotor).
A **brushless motor (BLDC)** is the other way round: the windings are on the outside (the stator) and the rotor is a
permanent magnet. An electronic circuit switches the current in the windings.
The brushes do not wear and no sparks appear, so many of today's small motors take this form: PC fans, HDDs, drones,
power tools and more.

The stator has three phase windings, U, V and W, joined in a star at the center point (COM). When current flows in the
three phases in turn, each shifted by 1/3 of the period (120°), the direction of the magnetic field the windings make
goes once around, and the magnet rotor follows it. This exercise builds only the part that
**drives the three phase currents in turn, shifted by 120°**, with the same ULN2003A as in 7-4, and checks it.

**What is simplified**: a real drive circuit (an ESC and the like) has three half bridges (one side of the H-bridge of
7-3), each connecting a phase to both the supply and GND, and drives current in both directions. It also reads the rotor
position with Hall elements or the back EMF and times the switching to it.
Here the center point is fixed at 5 V and each phase is only pulled to GND (one direction), and the phases are stepped at
a constant speed without reading the position.
The motor can only turn slowly (a dozen or so steps per second), and the torque is small. This is close to the way the
stepper motor of 7-4 is driven.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/circuit/09-bldc-3phase.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 ULN2003A pulls three phases 120° apart (CH1 U, CH2 V)
points:
  in1x: 2,4.25
  in2x: 2,4.5
  in3x: 2,4.75
parts:
  U1: dip16 5,5 ULN2003A
  DIO0: port in1x
  DIO1: port in2x
  DIO2: port in3x
  G1: ground 4,6.75
  Lu: inductor 8,2 8,2.75 l=$\mathrm{U}$
  Lv: inductor 10,2 10,2.75 l=$\mathrm{V}$
  Lw: inductor 12,2 12,2.75 l=$\mathrm{W}$
  R1: resistor 8,3 8,4 47
  R2: resistor 10,3 10,4 47
  R3: resistor 12,3 12,4 47
  VCC: vcc 13.5,2 5V
wires:
  - in1x -- U1.1
  - in2x -- U1.2
  - in3x -- U1.3
  - U1.8 -| 4,6.75
  - 8,2 -- 10,2 -- 12,2 -- 13.5,2
  - 8,2.75 -- 8,3
  - 10,2.75 -- 10,3
  - 12,2.75 -- 12,3
  - 8,4 |- U1.16
  - 10,4 |- U1.15
  - 12,4 |- U1.14
  - U1.9 -| 13.5,2
notes:
  - box 7.5,1.75 12.6,2.88
  - text 10,1.5 center: M1 (motor windings, center point COM)
style:
  grid: on
```

</details>

- U1 (ULN2003A) is the same Darlington sink driver as in 7-4. Its inputs PIN 1–3 (1B–3B) take DIO0–DIO2 (3.3 V) of the
  AD3, and its outputs PIN 16, 15 and 14 (1C–3C) pull the U, V and W phase windings to GND. Each input has a built-in
  2.7 kΩ resistor
- The center point (COM) of the windings is at +5 V. PIN 9 (COM) of the ULN2003A is also connected to +5 V. PIN 9 is the
  common terminal of the built-in flyback diodes and returns the back EMF of a winding to 5 V at the moment its phase is
  turned off (the same as in 7-1 and 7-4)
- R1–R3 (47 Ω, 1 W) limit the current in each phase. The windings of a small brushless motor are only a few ohms per
  phase, and 5 V applied directly would drive more than 1 A. With a 2 Ω winding (assumption), the current in one phase is
  (5 V − 0.9 V) ÷ (47 + 2) Ω ≈ 84 mA (0.9 V is the output saturation voltage of the ULN2003A, the typical value in the
  datasheet at 100 mA)
- Use a four-wire three-phase motor with the center-point wire brought out (an HDD or CD-ROM spindle motor, for
  example). Measure the winding resistance between the center point and U, V and W with a multimeter beforehand. A motor
  with only three wires (no center point brought out) cannot be turned by this circuit

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/breadboard/09-bldc-3phase.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 ULN2003A pulls a 3-phase motor (DIO0–2 to U, V, W)
board: half
parts:
  U1: dip16 @ e14 ULN2003A
  R1: resistor b14 b10 47 cap=above
  R2: resistor c15 c7 47 cap=left
  R3: resistor d16 d4 47
  PSU:
    type: device
    at: top
    label: 5V supply
    pins: ["+", "-"]
  MTR:
    type: device
    at: top
    label: 3-phase motor
    pins: [W, V, U, COM]
  ADS:
    type: device
    at: top
    label: AD3 (Scope)
    pins: [1+, 2+, 1-, 2-]
  ADP:
    type: device
    at: bottom
    label: AD3 (Patterns)
    pins: [GND, DIO0, DIO1, DIO2]
wires:
  - PSU.+ -- +t1 red
  - PSU.- -- -t2 black
  - MTR.W -- a4 purple
  - MTR.V -- a7 brown
  - MTR.U -- a10 orange
  - MTR.COM -- +t12 red
  - a21 -- +t21 red
  - j21 -- -b21 black
  - -t29 -- -b29 black
  - ADS.1+ -- a14 blue
  - ADS.2+ -- a15 green
  - ADS.1- -- -t24 black
  - ADS.2- -- -t26 black
  - ADP.DIO0 -- j14 yellow
  - ADP.DIO1 -- j15 yellow
  - ADP.DIO2 -- j16 yellow
  - ADP.GND -- -b11 black
```

</details>

- U1 goes in columns 14–21. In the lower row, f14–f16 are inputs PIN 1–3 and f21 is PIN 8 (GND). In the upper row, from
  the right, are PIN 9 (e21, COM), …, PIN 14 (e16), PIN 15 (e15) and PIN 16 (e14)
- R1–R3 run from the output columns 14, 15 and 16 to columns 10, 7 and 4 on the left (in rows b, c and d, staggered so
  that they do not overlap). The U, V and W wires of the motor go in columns 10, 7 and 4 (`a10`, `a7`, `a4`).
  The motor is not plugged into the breadboard; it is connected by wires
- COM of the motor (red) and PIN 9 of U1 (column 21, `a21`) go to the upper + rail. PIN 8 (`j21`) goes to the lower
  − rail. The upper and lower − rails are tied at column 29
- DIO0–DIO2 (yellow) of Patterns on the AD3 go to the input columns 14–16 (`j14`–`j16`), and GND goes to the lower
  − rail. 1+ (blue) of Scope is on the U phase output (column 14, `a14`), and 2+ (green) is on the V phase (column 15, `a15`)
- The power supply is a separate 5 V supply (a USB adapter or similar). At most two phases are ON at the same time, and
  the current through the 5 V wiring (the + rail and the COM wire) is at most about 170 mA.
  To protect the AD3 from the back EMF and inrush current of the motor, Supplies of the AD3 is not used. This is within
  200 mA per hole and 500 mA for the whole breadboard

## Instrument settings

The instruments are Patterns (the three-phase signals) and Scope (the voltage of the U and V phase outputs) of the
Analog Discovery 3. The 120° shift is seen in the time waveform.
In Patterns, set DIO0–DIO2 to Clock, all three at Frequency 2 Hz and Duty 50 %, with Phase 0°, 120° and 240°.
In Scope, put 1+ on the U phase and 2+ on the V phase, both channels at 1 V/div, 50 ms/div.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/scope/09-bldc-3phase.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 V (CH2) turns ON 1/3 period (120°) after U (CH1)
time: 50ms/div
trigger: ch1 falling 3V at -4div
ch1: {wave: pulse 2Hz 2.05V offset 2.95V duty 50% phase 180deg, range: 1V/div, position: -3div}
ch2: {wave: "ch1 | delay 166.7ms", range: 1V/div, position: -3div}
cursors: [1ms, 167.7ms]
measure: [vmax, vmin, freq, duty, phase]
```

</details>

Fig. 3 shows the ideal shape. While the output is down at 0.9 V, current flows in the winding of that phase (ON). While
it is OFF, the output returns to 5 V through the winding.
Cursor X1 is just after the U phase turns ON (the V phase is still OFF at 5 V), and X2 is just after the V phase turns ON
(both phases at 0.9 V). ΔX (Δ is delta) = 166.7 ms is 1/3 of the 500 ms period (120°).
The W phase (not in the figure) is a further 166.7 ms later. At the moment a phase is turned off, the output shows a peak
about 0.8 V above 5 V (the forward voltage of the built-in diode).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Darlington sink driver (7 channels, DIP-16) | ULN2003A (only 3 channels used) |
| R1–R3 | Resistor (limits the phase current, 1 W) | 47 Ω (0.34 W when ON, 0.17 W average) |
| M1 | Three-phase brushless motor (a four-wire type with the center-point wire brought out) | Winding a few ohms per phase (2 Ω assumed in the calculation; measure it with a multimeter) |
| — | Power supply | A 5 V USB adapter or similar (about 170 mA with two phases ON; a separate supply to protect the AD3 from the back EMF and inrush current of the motor) |
| — | Signal source and instruments | Patterns of the Analog Discovery 3 (DIO0–DIO2, 3.3 V, 2 Hz, 120° apart) and Scope (1+ = U phase, 2+ = V phase, 1− and 2− = GND) |

## Values to check

The values in the table are calculated values and LTspice values, not measured. Measure the current by putting the
multimeter's current range in series with the U phase wire, stopping Patterns and setting only DIO0 to H.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Current in one phase | about 84 mA | (5 − 0.9) V ÷ 49 Ω. R1–R3 limit it |
| Output voltage of an ON phase | about 0.9 V | Saturation voltage of the ULN2003A (a Darlington does not fall to 0 V) |
| Number of phases ON | One and two phases alternate every 1/6 period | Three signals at 50 % duty cycle shifted by 120° make six stages (six steps) |
| Maximum current in the 5 V wiring | about 170 mA | With two phases ON. Within 200 mA per hole |
| Difference in the ON times of the U and V phases | 1/3 of the period (166.7 ms at 2 Hz) | The 120° shift. This makes the magnetic field go once around |
| With DIO1 and DIO2 of Patterns swapped | The motor turns the other way | Swapping two of the three phases reverses the direction in which the field turns |
| With the frequency raised from 2 Hz to 5 Hz | Turns faster. Raised too far, the rotor cannot keep up and stops | The limit of stepping without reading the position (open loop). A real brushless drive reads the position to switch |

In one electrical period (six steps) the rotor advances by one pair of magnet poles, so revolutions per second =
frequency ÷ number of pole pairs (the number of N and S pairs of the magnet).
The number of pole pairs differs between motors (with four pairs, 0.5 revolutions per second at 2 Hz).

## Verification with LTspice

Fig. 1 was run in `sim/09-bldc-3phase.cir`. Each winding is 2 Ω and 1 mH per phase (assumption), with no back EMF from
rotation (the stopped state).
One channel of the ULN2003A is modeled as 2.7 kΩ, a Darlington and a diode to COM (assumption), not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Current in one phase | about 84 mA | 85 mA | Agrees |
| Output voltage of an ON phase | about 0.9 V | 0.83 V | Agrees (the datasheet gives 0.9 V typical at 100 mA) |
| Maximum / average current in the 5 V wiring | about 170 mA / — | 170 mA / 128 mA | Agrees |
| Output peak at the moment of turn-off | 5 V + about 0.8 V | 5.83 V | Agrees |
| Difference in the ON times of U and V | 166.7 ms | 166.7 ms | Agrees |
| Average power in R1 | 0.17 W | 0.17 W | Agrees (within half of a 1 W part) |
| Input (DIO0) current | — | 0.68 mA | A DIO of the AD3 can supply it |

</details>

## Sources

Original work.

See also: [Brushless motor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ブラシレスモーター), [Brushless DC electric motor (Wikipedia)](https://en.wikipedia.org/wiki/Brushless_DC_electric_motor), [TI ULN2003A datasheet](https://www.ti.com/lit/ds/symlink/uln2003a.pdf)
