---
book: analog-discovery
chapter: 7
id: 7-16
title: A state machine from patterns (a ROM stand-in)
tier: 200
source: 自作 (計器の操作は WaveForms のヘルプの Patterns の ROM Logic)
board: BB
ja: d5867d4f8030f426189467d950687779aad56a79
---

# 7-16 A state machine from patterns (a ROM stand-in)

A **state machine** is a circuit that decides the next state from the present state and the input. Built from parts, it needs D flip-flops to remember the state
(10-5 of the circuits book) and a combinational circuit to compute the next state. The combinational part can be replaced by a
**ROM (read-only memory) table** that uses the input as the address and reads out the output. With a table of address = (input, present state) and contents = (next state, output), any state machine can be written.

**ROM Logic** in Pattern holds such a table inside the AD3. According to the help, the inputs are listed on the left of the table and the outputs on the right, and input values are written as 0, 1 or X (don't care).
The state lines are DIOs chosen as both inputs and outputs, and they are rewritten by looking up the table at each tick of the chosen Frequency. Here it builds a traffic light with a push button.

| Present state (Q1 Q0) | Meaning | Button BTN | Next state | LED lit in the next state |
| --- | --- | --- | --- | --- |
| 00 | green | 0 | 00 (stays green) | G |
| 00 | green | 1 | 01 | Y |
| 01 | yellow | X | 10 | R |
| 10 | red | X | 11 | R |
| 11 | red (waiting) | X | 00 | G |

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/16-rom-state-machine.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Push button on DIO8, three signal LEDs on DIO2-DIO4
parts:
  AD:
    type: device
    at: 2,4
    label: Analog Discovery 3
    pins: [V+, DIO8, DIO2, DIO3, DIO4, GND]
    turn: mirror
  SW1: button 7,1.5 7,2.75
  R1: resistor 8,2.75 9.5,2.75 10k
  G2: ground 9.5,2.75
  RR: resistor 9,5 9,6 1k l=$R_\mathrm{R}$
  DR: led 9,6 9,7 red l=$D_\mathrm{R}$
  RY: resistor 11,5 11,6 1k l=$R_\mathrm{Y}$
  DY: led 11,6 11,7 yellow l=$D_\mathrm{Y}$
  RG: resistor 13,5 13,6 1k l=$R_\mathrm{G}$
  DG: led 13,6 13,7 green l=$D_\mathrm{G}$
  G1: ground 5.5,7.5
wires:
  - AD.V+ -| 5,1.5
  - 5,1.5 -- 7,1.5
  - 7,2.75 -- 8,2.75
  - 7,2.75 -- 7,3.75
  - AD.DIO8 -- 7,3.75
  - AD.DIO2 -| 13,5
  - AD.DIO3 -| 11,5
  - AD.DIO4 -| 9,5
  - AD.GND -| 5.5,7.5
  - 5.5,7.5 -- 9,7.5
  - 9,7.5 -- 11,7.5
  - 11,7.5 -- 13,7.5
  - 9,7 -- 9,7.5
  - 11,7 -- 11,7.5
  - 13,7 -- 13,7.5
style:
  grid: on
```

</details>

- The button SW1 sits between V+ (3.3 V) and DIO8. R1 (10 kΩ (ohm)) is a pull-down that holds DIO8 L when the button is not pressed. Pressed, it passes 3.3 V ÷ 10 kΩ = 0.33 mA
- DIO2, DIO3 and DIO4 each drive 1 kΩ and an LED (green, yellow, red). A DIO H is 3.3 V, so the LED current is (3.3 V − 2.0 V) ÷ 1 kΩ ≈ 1.3 mA (rough guide for V<sub>F</sub> 2.0 V).
  1 kΩ keeps the current drawn from the DIO small (dim but visible)
- The 2 state bits Q1 and Q0 are output on DIO1 and DIO0. They are not connected to the board; Logic only watches them. The ROM Logic state is looped back inside the AD3, so it works without a wire (internal loopback in the help)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/16-rom-state-machine.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (LEDs red, yellow, green from left)
board: half
parts:
  SW1: button @ e5
  R1: resistor h7 h10 10k
  RR: resistor i12 i15 1k
  DR: led h15(A) h17(K) red i=1.3mA vf=2.0V
  RY: resistor i18 i21 1k
  DY: led h21(A) h23(K) yellow i=1.3mA vf=2.0V
  RG: resistor i24 i27 1k
  DG: led h27(A) h29(K) green i=1.3mA vf=2.0V
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [V+, DIO8, GND, DIO4, DIO3, DIO2]
wires:
  - AD.V+ -- +b2 red
  - +b1 -- +t1 red
  - a5 -- +t5 red
  - AD.DIO8 -- j5 yellow
  - j10 -- -b10 black
  - AD.GND -- -b8 black
  - AD.DIO4 -- j12 white
  - AD.DIO3 -- j18 orange
  - AD.DIO2 -- j24 blue
  - j17 -- -b17 black
  - j23 -- -b23 black
  - j29 -- -b29 black
```

</details>

- SW1 (tactile switch) straddles the gap at e5. The upper column 5 (the e5/e7 pair) goes to the + rail, DIO8 (yellow) to the lower column 5, and R1 (h7–h10) runs from the lower column 7 to the − rail
- The LEDs are red, yellow and green in columns 15–29. Each 1 kΩ (row i) leads to the LED anode (left in row h), and a black wire in row j takes the cathode column (right) to the − rail
- The AD3 sits at the bottom. V+ goes into the lower + rail and crosses to the upper + rail at column 1. DIO4 (white), DIO3 (orange) and DIO2 (blue) go to the column of each color's 1 kΩ
- DIO0 and DIO1 are not connected to the board (Logic only watches them)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 3.3 V, turn on Master Enable |
| Pattern | Add → ROM Logic. Inputs = DIO8 (BTN), DIO1 (Q1), DIO0 (Q0); outputs = DIO1, DIO0, DIO2 (G), DIO3 (Y), DIO4 (R). Frequency 1 Hz (rough guide; the lower limit depends on the version). Table below |
| Logic | DIO0–DIO4, DIO8. Rate 1 kHz, 1 s/div, trigger on the rising edge of DIO8. Group Q1 Q0 into a Bus named State (binary) |

All there is to see is 0 or 1 and the order, so the figure is a logic analyzer screen rather than an oscilloscope.

The ROM Logic table (evaluated from the top; a later row overwrites an earlier one, as the help defines).

| BTN | Q1 | Q0 | → Q1 | Q0 | G | Y | R |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 |
| 1 | 0 | 0 | 0 | 1 | 0 | 1 | 0 |
| X | 0 | 1 | 1 | 0 | 0 | 0 | 1 |
| X | 1 | 0 | 1 | 1 | 0 | 0 | 1 |
| X | 1 | 1 | 0 | 0 | 1 | 0 | 0 |

**Write the LED outputs to match the "next state"**. Each lookup rewrites Q and the LEDs at the same time, so LEDs decided from the present state would lag
one step behind the state (the rule for putting Moore-type outputs into the table).
According to the help, the DIOs that can be chosen as inputs are set by the size of the Pattern Custom buffer (the base-2 logarithm gives the number of lines; with 1k samples, DIO0–DIO9). DIO8 is within that range.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/logic/16-rom-state-machine.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 A press steps G, Y, R, R, G, 1 s each
device: ad3
time: 1s/div
start: 0s
sample: 1kHz
signals:
  BTN: dio8 edges 0s=0 2.3s=1 3.4s=0
  Q1:  dio1 edges 0s=0 4s=1 6s=0
  Q0:  dio0 edges 0s=0 3s=1 4s=0 5s=1 6s=0
  G:   dio2 edges 0s=1 3s=0 6s=1
  Y:   dio3 edges 0s=0 3s=1 4s=0
  R:   dio4 edges 0s=0 4s=1 6s=0
buses:
  State: Q1 Q0 bin
cursors: [3.5s, 5.5s]
trigger: BTN rising at 2.3s
```

</details>

Fig. 3 is an ideal screen calculated from the table, not a measurement. The button is taken to be held from 2.3 s to 3.4 s. The table is looked up every 1 s (at 1, 2, 3 … s);
the update at 3 s reads BTN = 1 and goes 00 → 01 (yellow). After that it steps 01 → 10 → 11 → 00, 1 s each, whatever the button does, and returns to green at 6 s.
X1 (3.5 s) shows State 01 and Y; X2 (5.5 s) shows State 11 and R. **The change comes at the next update, not at the instant the button is pressed** (a property of synchronous circuits).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| SW1 | Tactile switch | 1 |
| R1 | Resistor (1/4 W), pull-down | 10 kΩ |
| RR, RY, RG | Resistor (1/4 W), LED current limiting | 1 kΩ × 3 |
| DR, DY, DG | LED | 5 mm, red, yellow, green |
| — | Power supply, instruments | Analog Discovery 3 (Supplies 3.3 V, Pattern ROM Logic, Logic) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Button not pressed | stays green, State 00 continues | the row for 00 with BTN = 0 returns to itself |
| Press and release the button | from the next update, yellow 1 s → red 2 s → green | from 01 on, it advances regardless of the input |
| From the press to yellow | 0–1 s (the gap between the press and the update) | the input is read only at update times |
| A press shorter than 1 s, released between updates | nothing happens | input between updates is not read (missed) |
| Press again during red | nothing happens | BTN is X in the rows for 01, 10 and 11 |
| Frequency set to 10 Hz | same order, 10 times faster | the sequence of states is set by the table alone; the speed by the clock |

Built from parts, Q1 and Q0 become the 2 D flip-flops of a 74HC74, and the table becomes an 8-address × 5-bit ROM or logic gates.
Checking the table first with Pattern lets you separate "a mistake in the table" from "a mistake in the wiring" once the parts circuit is built.

## Verification with LTspice (not applicable)

This is a logic state machine exercise. The table was checked by looking it up in Python (all 8 addresses, then stepping from 1 to 10 s with the button times of Fig. 3).
The next states are 00→00 (BTN 0), 00→01 (BTN 1), 01→10, 10→11, 11→00, which agrees with the State sequence of Fig. 3: 00, 01 (3 s), 10 (4 s), 11 (5 s), 00 (6 s).
The LED current by arithmetic is (3.3 V − 2.0 V) ÷ 1 kΩ = 1.3 mA.

## Sources

Original work. Instrument names and operation from the WaveForms help (Patterns ROM Logic and Output, Logic Bus).

See also: [Finite-state machine (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/有限オートマトン)
