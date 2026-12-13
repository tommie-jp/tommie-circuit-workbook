---
book: circuits
chapter: 7
id: 7-4
title: Stepper motor (ULN2003)
tier: 100
board: BB
source: 自作
ja: 37ffa72de275f9c9cbfe72c8f87a9c708ae104f7
---

# 7-4 Stepper motor (ULN2003)

The DC motor of 7-2 turns as long as a voltage is applied, but a stepper motor turns by a fixed angle at a time when
current is sent through its several coils in turn. The angle is set by the number of pulses, so a microcontroller can
control both the direction and the angle directly. Stepper motors are used where something has to stop at a set
position, such as in printers and camera pan heads.
Here the common 28BYJ-48 (5 V) is driven by its dedicated ULN2003 driver board.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/circuit/04-stepper-motor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Driving a stepper motor with a ULN2003 board
points:
  in1x: 2,3.25
  in2x: 2,3.5
  in3x: 2,3.75
  in4x: 2,4
  com9: 7,5
parts:
  U1: dip16 5,4 ULN2003A
  IN1: port in1x
  IN2: port in2x
  IN3: port in3x
  IN4: port in4x
  M1:
    type: device
    model: 28BYJ-48
    at: 9,3.75
    label: 28BYJ-48
    pins: [BLUE, PINK, YELLOW, ORANGE, RED]
  G1: ground 4,6
  VCC: vcc com9 5V
  VCC: vcc 8,2 5V
wires:
  - in1x -- U1.1
  - in2x -- U1.2
  - in3x -- U1.3
  - in4x -- U1.4
  - U1.16 -- M1.BLUE
  - U1.15 -- M1.PINK
  - U1.14 -- M1.YELLOW
  - U1.13 -- M1.ORANGE
  - U1.8 -| 4,6
  - U1.9 -- com9
  - 8,2 |- M1.RED
style:
  grid: on
```

</details>

- The ULN2003 is an IC with seven Darlington switches (the pair of transistors seen in 2-4), and this module uses four
  of them. Each input has a built-in series resistor (about 2.7 kΩ), so the inputs connect directly to the GPIO of a
  microcontroller (3.3 V or 5 V) without external resistors
- Fig. 1 draws the inside of the board with the pin numbers of the ULN2003A. Pins 1–4 on the left are the inputs
  IN1–IN4, pins 16–13 on the right are the outputs OUT1–OUT4 (pin 16 is OUT1), pin 8 is GND and pin 9 is COM. Pins 5–7
  and 10–12 are the three channels this board does not use
- Each coil has one end connected to +5 V and the other end to one of OUT1–OUT4. COM of M1 is the common end of the
  coils. COM of the ULN2003 (pin 9) is the common terminal of the built-in flyback diodes, and it is wired to +5 V (V+)
  on the board. It absorbs the back EMF at the moment a coil is turned off (the same reasoning as in 6-2 and 7-1)
  without external parts
- When only one of IN1–IN4 is H at a time and they are driven in the order A→B→C→D→A…, the motor turns by a fixed
  angle at each step (the table below). Driving them in the opposite order turns it in reverse

## Wiring diagram

Instead of the ULN2003 driver board that comes with the 28BYJ-48, the ULN2003A IC itself (DIP-16) is plugged into the
breadboard to build the same circuit.
The motor is not plugged into the breadboard; it is connected with wires (the five wires COM and A–D).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/breadboard/04-stepper-motor.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 ULN2003A and stepper motor
board: half
parts:
  U1: dip16 @ e5 ULN2003A
  PSU:
    type: device
    at: top
    label: 5V (separate)
    pins: ["+", "-"]
  MTR:
    type: device
    model: 28BYJ-48
    at: top
    label: Stepper motor 28BYJ-48
    pins: [BLUE, PINK, YELLOW, ORANGE, RED]
  ADP:
    type: device
    at: bottom
    label: AD3 (Patterns)
    pins: [GND, DIO0, DIO1, DIO2, DIO3]
  ADS:
    type: device
    at: bottom
    label: AD3 (Scope)
    pins: [1+, 2+, 1-, 2-, GND]
wires:
  - PSU.+ -- +t1 red
  - PSU.- -- -t2 black
  - +t29 -- +b29 red
  - -t20 -- -b20 black
  - MTR.RED -- +t14 red
  - MTR.BLUE -- a5 orange
  - MTR.PINK -- a6 orange
  - MTR.YELLOW -- a7 orange
  - MTR.ORANGE -- a8 orange
  - a12 -- +t12 red
  - j12 -- -b12 black
  - ADP.DIO0 -- j5 yellow
  - ADP.DIO1 -- j6 yellow
  - ADP.DIO2 -- j7 yellow
  - ADP.DIO3 -- j8 yellow
  - ADP.GND -- -b3 black
  - ADS.1+ -- h5 blue [v-10, h-42]
  - ADS.2+ -- g6 green [v-20, h-62]
  - ADS.1- -- -b14 black
  - ADS.2- -- -b15 black
  - ADS.GND -- -b16 black
```

</details>

- Feed the separate 5 V supply into the upper rails at the top left (red is +, black is −). Connect pin 9 of U1 (COM,
  upper half of column 12) and COM of the motor (red wire, + rail at column 14) to +, and pin 8 (GND, lower half of
  column 12) to the lower − rail. Tie the upper and lower + rails (column 29) and − rails (column 20) together with
  wires (the upper and lower rails are not connected)
- The motor is not plugged into the breadboard. Its four wires A, B, C and D (orange) go to the outputs of U1 (pins
  16–13 = upper half of columns 5–8), and COM goes to the + rail
- The inputs of U1 (pins 1–4 = lower half of columns 5–8, row `j`) take DIO0–DIO3 (yellow) of Patterns of the AD3. The
  DIO of the AD3 are 3.3 V logic outputs and the inputs of U1 have a built-in 2.7 kΩ, so they connect directly without
  resistors (the input current is 1 mA or less as a rough guide; not measured). GND (black) goes to column 3 of the
  lower − rail
- 1+ (blue) of Scope reads IN1 on column 5 and 2+ (green) reads IN2 on column 6 (`h5` and `g6`). 1−, 2− and GND
  (black) go to columns 14–16 of the lower − rail. The order of the pins on the boxes in the figure (A–D and COM of the
  motor; GND and DIO0–DIO3 of Patterns; 1+, 2+, 1−, 2− and GND of Scope) is chosen so that the wires do not cross; it
  is not the order of the real connectors. The GND of the AD3 is shared with the − of the 5 V supply through the − rail
  of the breadboard
- Use a separate 5 V supply (a USB adapter or the like). About 80 mA flows with one phase on and about 160 mA with
  two-phase excitation (about 0.8 W at 5 V), and the separate supply protects the AD3 from the back EMF of the
  windings. On the breadboard, the current through the COM wire and the holes of pins 9 and 8 of U1 is at most about
  160 mA (two-phase excitation), within the 200 mA per hole and 500 mA for the whole breadboard

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| M1 | Stepper motor (28BYJ-48, 5 V unipolar: the common end of the coils goes to the supply and current flows in one direction only) | Winding resistance about 50 Ω per phase (one set of coils) (5 V version; the 12 V version is about 200 Ω) |
| U1 | ULN2003 driver board | All four channels Darlington, built-in flyback diodes |
| — | Power supply | 5 V (a USB adapter or the like; about 80 mA with one phase, about 160 mA with two-phase excitation; a separate supply to protect the AD3 from the back EMF of the windings) |
| — | Signal source and instruments | Patterns of the Analog Discovery 3 (DIO0–DIO3 = IN1–IN4, 3.3 V) and Scope (1+ = IN1, 2+ = IN2, 1− and 2− = GND) |
| U1 (when built on the breadboard) | ULN2003A (DIP-16, instead of the board) | 500 mA per channel |
| IN1–IN4 | GPIO of a microcontroller (see Chapter 11) | 3.3 V/5 V logic |

## Instrument settings

The instruments are Patterns of the Analog Discovery 3 (the pulses sent to IN1–IN4) and Scope (the waveforms of IN1 and
IN2). The inputs going H in turn are seen as waveforms over time.
In Patterns, set DIO0–DIO3 to four Custom pulse patterns (each H in turn) with a step interval of 10 ms (100 Hz).
In Scope, put 1+ on IN1 and 2+ on IN2, both channels at 500 mV/div and 10 ms/div.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/scope/04-stepper-motor.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 IN2 goes H after IN1, 10 ms per step (100 Hz)
time: 10ms/div
trigger: ch1 rising 1.65V
ch1: {wave: pulse 25Hz 1.65V offset 1.65V duty 25%, range: 500mV/div, position: -3div}
ch2: {wave: "ch1 | delay 10ms", range: 500mV/div, position: -3div}
cursors: [5ms, 15ms]
measure: [vmax, freq, duty]
```

</details>

Fig. 3 shows the ideal shape. IN1 is H (3.3 V) for 10 ms in each 40 ms period, and IN2 is H for 10 ms, 10 ms later.
The cursor at 5 ms is in the middle of the time when only IN1 is H, and the one at 15 ms is in the middle of the time
when only IN2 is H. The interval between them, ΔX (Δ is delta) = 10 ms, is the time of one step (1/ΔX = 100 Hz).
While an input is H, the ULN2003 channel of that phase is on, its output (OUT1, OUT2) drops to about 0.9 V and current
flows through the coil. IN3 and IN4 have the same shape, each 10 ms later.

## Values to check

The values in the table are calculated values. In the 28BYJ-48 the internal motor makes 32 steps per revolution (full
step), and this is passed to the output shaft through a 1/64 reduction gear (typical datasheet values; they differ
slightly from unit to unit).
Measure the current by putting the multimeter's current (mA) range in series between the 5 V supply and V+ of the
module. It is easier to read with the stepping stopped and only one phase on.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| current per phase | about 80 mA (= (5 V − 0.9 V) ÷ 50 Ω; 0.9 V is the voltage drop of the ULN2003 when on) | well below the rating of one ULN2003 channel (500 mA). One phase of the coil dissipates about 0.34 W (= 0.082² × 50) and feels warm to the touch |
| steps for one revolution of the output shaft (full step, one phase at a time) | 2048 steps (= 32 × 64) | one internal step of 11.25° (= 360° / 32) becomes 1/64 through the gear |
| angle of one step (output shaft) | about 0.176° (= 360° / 2048) | it can stop at quite fine angles |
| speed at a step frequency of 100 Hz | about 2.93 rpm (= 100 / 2048 × 60) | slow but with high torque (because of the reduction gear) |

The drive order (one-phase excitation, wave drive) is as follows. Only one input is H at a time.

| Step | IN1 (A) | IN2 (B) | IN3 (C) | IN4 (D) |
| --- | --- | --- | --- | --- |
| 1 | H | L | L | L |
| 2 | L | H | L | L |
| 3 | L | L | H | L |
| 4 | L | L | L | H |

With two-phase excitation (two inputs H at the same time) the torque (turning force) increases, but so does the
current, to two phases' worth (2 × about 80 mA = about 160 mA; well within the rating of the ULN2003, but it uses a
third of the 500 mA allowance of USB).

## Verification with LTspice (not applicable)

The ULN2003 is an IC with seven transistor channels, and the stepper motor is a geared mechanical part, so there is
nothing to check in SPICE (the values are typical datasheet values).
The numbers in the text were checked by arithmetic. The current per phase is (5 V − 0.9 V) ÷ 50 Ω ≈ 82 mA (about 80 mA),
and the dissipation is 0.082² × 50 Ω ≈ 0.34 W.
One revolution of the output shaft is 32 × 64 = 2048 steps, one step is 360° ÷ 2048 ≈ 0.176°, and at 100 Hz the speed
is 100 ÷ 2048 × 60 ≈ 2.93 rpm.
The current with two-phase excitation is 2 × about 80 mA = about 160 mA.

## Sources

Original work.

See also: [Texas Instruments ULN2003A datasheet](https://www.ti.com/lit/ds/symlink/uln2003a.pdf), [Stepper motor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ステッピングモーター)
