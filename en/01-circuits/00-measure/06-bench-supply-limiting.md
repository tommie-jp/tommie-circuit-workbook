---
book: circuits
chapter: 0
id: 0-6
title: Bench Power Supply and Function Generator — Experimenting with a Current Limit
tier: 100
board: BB
source: 自作
era: 今
ja: 76a0b107c6f749e09eb53a619dccd062c2115b14
---

# 0-6 Bench Power Supply and Function Generator — Experimenting with a Current Limit

A regulated bench power supply (lab supply) does not only set a voltage; it can also apply a **current limit**.
While the load (the circuit connected to the supply) is light, that is, its resistance is large and the current is small, the supply works in
**CV** (Constant Voltage) and outputs the set voltage as it is. When the current reaches the limit, it switches to
**CC** (Constant Current) and holds the current at the limit, even if that means lowering the voltage. As insurance
against a wiring mistake, the good practice in experiments is to **set the current limit low before turning the supply on**.
In this exercise you confirm that switchover by changing the load resistance, and then run a circuit together with a function generator
(a signal generator that outputs a wave of a fixed shape; FG below).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/circuit/06-bench-supply-limiting-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 CV / CC switchover of a bench supply
parts:
  V1:
    type: device
    at: 2,2
    label: PSU
    pins: ["+", "-"]
    turn: mirror
  RL: resistor-var 4,2 4,4 1k
  G1: ground 4,4
wires:
  - V1.+ -| 4,2
  - V1.- -| 3,4
  - 3,4 -- 4,4
style:
  grid: on
  pitch: 1.2
```

</details>

Set the supply of Fig. 1 to **5 V with a 10 mA current limit**, set the load `RL` (a 1 kΩ variable resistor) to 1 kΩ and then to 100 Ω,
and read the output voltage on the supply's display or with a multimeter.

- **With RL = 1 kΩ**: the current needed to output 5 V is 5 V/1 kΩ = 5 mA. That is less than the 10 mA limit,
  so the supply **stays in CV** — the output is the set **5.0 V** at **5 mA**
- **With RL = 100 Ω**: the current needed is 5 V/100 Ω = 50 mA. That exceeds the 10 mA limit, so the supply
  **switches to CC** — it holds the current at 10 mA and lowers the voltage.
  The output voltage is I<sub>limit</sub> × RL = 10 mA × 100 Ω = **1.0 V** (calculated value,
  far below the 5 V that was set)

In CC the output voltage drops below the set value. This is the sign that **the current limit is working**.
Here the load was changed with a variable resistor to confirm it, but in a real experiment
CC protects the circuit in the same way when "a wiring mistake makes almost a short circuit".

Next, with the current limit still applied, a circuit that blinks an LED through a transistor (Fig. 2) is driven by the square wave of the FG.
Transistor Q1 works as a switch that passes the LED current only while current flows into its base
(how it works is covered in 2-1; here you only look at how to use the supply and the FG).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/circuit/06-bench-supply-limiting-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Blinking an LED via a transistor, limited PSU and FG
parts:
  V1:
    type: device
    at: 2,2
    label: PSU
    pins: ["+", "-"]
    turn: mirror
  R1: resistor 6,2 6,4 330
  D1: led 6,4 6,6
  Q1: npn 6,7
  RB: resistor 3,6 5,6 10k
  V2:
    type: device
    at: 1.5,7
    label: FuncGen
    pins: [OUT, GND]
    turn: mirror
  G2: ground 6,8
  G3: ground 3,3
wires:
  - V1.+ -| 6,2
  - 6,6 -- Q1.C
  - 5,6 |- Q1.B
  - Q1.E -- 6,8
  - V2.OUT -| 3,6
  - V1.- -| 3,3
  - V2.GND -| 3,8
  - 3,8 -- 6,8
style:
  grid: on
  pitch: 1.2
```

</details>

The circuit itself is the same as in 2-1 (`R1` = 330 Ω, `RB` = 10 kΩ, Q1 = 2SC1815).
The circuit that 2-1 drives with a battery and a hand-operated switch is driven here by a bench supply and the square wave of an FG.
Set the FG to a **0 V/5 V square wave at 1 Hz** (slow enough for the eye to see the blinking).

- The current while the LED is lit is (5 − V<sub>F</sub> 2.0 − 0.2 left across Q1) V ÷ 330 Ω ≈ **8.5 mA**
- The supply's current limit (20 mA) is much larger than this 8.5 mA, so **CC does not engage and the supply
  stays in CV** — the current limit is insurance "just in case" and does not affect
  normal operation
- Even if you make a wiring mistake such as shorting `R1`, only up to 20 mA flows,
  so the supply and the breadboard wiring are protected before they get hot

## Wiring diagram

Building Fig. 2 on a breadboard gives Fig. 3 (Fig. 1 only connects one resistor, so it has no breadboard figure). The layout and wiring are the same as Fig. 2 of 2-1;
the 5 V and the input that 2-1 takes from V+ and W1 of the Analog Discovery are taken here from the bench supply (PSU) and the FG.
The Analog Discovery 3 (AD3) is used neither as a supply nor as a signal generator; only its Scope views the waveforms. The bench supply itself is the subject of this exercise, and
the AD3 Supplies have no setting for a current limit, so the PSU is used as the supply.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/breadboard/06-bench-supply-limiting.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 PSU, FG blink LED, Scope on input, collector
# Top + rail = +5V (PSU), top − rail = GND. The GNDs of the PSU, FG and AD3 go to the same − rail
board: half
parts:
  R1: resistor b5 b11 330
  D1: led c11(A) c13(K) red cap=left i=8.5mA vf=2.0V
  Q1: transistor e12(B) e13(C) e14(E) 2SC1815
  RB: resistor b12 b17 10k
  V1:
    type: device
    at: top
    label: Supply (5 V, limit 20 mA)
    pins: ["+", "-"]
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Scope)
    pins: [1-, 1+, 2+, 2-]
  V2:
    type: device
    at: top
    label: FG (0–5 V, 1 Hz)
    pins: [OUT, GND]
wires:
  - V1.+ -- +t1 red
  - V1.- -- -t2 black
  - V2.GND -- -t20 black
  - V2.OUT -- a17 yellow
  - +t5 -- a5 red
  - a14 -- -t14 black
  - AD.1+ -- a13 orange
  - AD.1- -- -t11 black
  - AD.2+ -- a15 blue
  - e15 -- e17 blue
  - AD.2- -- -t16 black
```

</details>

The LED current is 8.5 mA, within the limits of the breadboard (200 mA per hole, 500 mA for the whole breadboard) and the 20 mA current limit of the PSU.
Plug in `Q1` with its flat face toward the back (as in 2-1).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (1/4 W) | 330 Ω |
| RL (Fig. 1) | Variable resistor | 1 kΩ (B1K). Swapping fixed resistors of 1 kΩ and 100 Ω also works |
| RB | Resistor (1/4 W) | 10 kΩ |
| D1 | LED (red, 5 mm) | V<sub>F</sub> ≈ 2.0 V |
| Q1 | NPN transistor | 2SC1815 |
| — | Bench power supply | with CV/CC (5 V, adjustable current limit) |
| — | Function generator | square wave, 0 to 5 V |

## Instrument settings

| Item | Value |
| --- | --- |
| Supply voltage setting | 5.0 V |
| Supply current limit (Fig. 1) | 10 mA |
| Supply current limit (Fig. 2) | 20 mA (plenty of margin for the 8.5 mA operation) |
| FG waveform | square wave, 0 to 5 V |
| FG frequency | 1 Hz |

### Function generator output, and how it maps to the Analog Discovery

A general-purpose function generator has a **50 Ω** resistor in series with its output.
On many models the amplitude display shows by default "the value with a 50 Ω load connected", so when you connect it to a breadboard
circuit (several kΩ, nearly open) you get **twice the displayed value**. Switching the output setting to **High-Z**
gives the displayed voltage. The signal generator voltages in this book are written as High-Z values.
When the load is small, tens to hundreds of ohms, the voltage divides across the 50 Ω and the amplitude drops (the table in 9-1).

Watch how the amplitude is counted, too. **Amplitude in the AD Wavegen is the single-sided amplitude** (from 0 V to the top of the peak;
1 V means −1 to +1 V), but most general-purpose FGs are set in **Vpp** (from trough to peak).
An exercise with Amplitude 1 V on the AD becomes 2 Vpp on an FG.

The Analog Discovery (AD) terminals in this book and in the Denken Level 3 book map as follows
(for the oscilloscope inputs, see 0-3).

| AD terminal | General-purpose instrument | Points to watch |
| --- | --- | --- |
| W1 / W2 (waveform generator) | OUT of the function generator (CH1 / CH2 on a 2-channel model) | The AD output resistance is almost 0 Ω, and the AD3 can deliver up to 30 mA without distortion. A general-purpose FG has 50 Ω, so the amplitude drops with a small load |
| V+ / V− (±5 V supply) | Bench power supply (a 2-output model or two units for exercises that need ±) | A general-purpose supply can apply a current limit (this exercise). The AD Supplies have no current limit for the user to set |
| GND | − of the supply, outer conductor of the FG output | The GND of an FG is connected to earth, just like the GND of an oscilloscope (the trap in 0-3) |

### Viewing on the oscilloscope

The instrument is the AD3 Scope, viewing the input (CH2) and the collector (CH1) of Fig. 3. The 1 Hz of the FG is far slower than 10 MHz and within the range of the Scope.
Time is 200 ms/div (two periods fit on the screen), voltage is 1 V/div on both channels, and the trigger is CH2 rising at 2.5 V.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/scope/06-bench-supply-limiting.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 FG 1 Hz square (CH2), blinking collector (CH1)
time: 200ms/div
trigger: ch2 rising 2.5V
ch1: {wave: square 1Hz 1.65V offset 1.85V phase 180deg, range: 1V/div, position: -3div}
ch2: {wave: square 1Hz 2.5V offset 2.5V, range: 1V/div, position: -3div}
cursors: [0, 500ms]
measure: [vmax, vmin, freq]
```

</details>

The LED is lit only during the 0.5 seconds when CH2 is at 5 V, and during that time the collector drops to about 0.2 V. While CH2 is at 0 V the LED is off and the collector is at about 3.5 V (the same value as in 2-1).

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Fig. 1, output voltage with RL = 1 kΩ | 5.0 V (CV) | The current needed (5 mA) is less than the current limit (10 mA) |
| Fig. 1, output voltage with RL = 100 Ω | about 1.0 V (CC, calculated value) | The supply holds the current at 10 mA, so the voltage drops a lot |
| Fig. 2, across R1 while the LED is lit | about 2.8 V (÷330 Ω gives about 8.5 mA) | The same value as in 2-1. The current limit does not affect operation |
| Fig. 2 with the current limit lowered to 5 mA | The LED dims (the supply enters CC and the output voltage drops) | An example of a current limit set below the operating current changing the behavior even in normal operation |

How to use a bench power supply (the switchover between constant voltage and constant current, making a ± supply, inrush current) is covered
in detail in Chapter 13.

## Verification with LTspice

`sim/06-bench-supply-limiting.cir` solves Fig. 1 and Fig. 2. The supply is an equivalent made of a 10 mA constant current source clamped at 5 V (it represents the CV/CC switchover).
The LED of Fig. 2 is the same assumed model as in 1-1 (V<sub>F</sub> about 2.0 V @ 9 mA), and Q1 is a 2SC1815. This is not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Fig. 1, output with RL = 1 kΩ | 5.0 V (CV) | 5.0 V | Match |
| Fig. 1, output with RL = 100 Ω | about 1.0 V (CC) | 1.00 V | Match |
| Fig. 2, across R1 while lit | about 2.8 V | 2.86 V | Match |
| Fig. 2, current while lit | about 8.5 mA | 8.67 mA | Match |
| Fig. 2, collector while lit | about 0.2 V | 0.14 V | Match (the depth of saturation moves between 0.1 and 0.2 V with the model) |

</details>

The collector voltage of about 3.5 V while the LED is off (including the 1 MΩ input resistance of the oscilloscope) was confirmed in 2-1.

## Sources

Original work.

See also: [Regulated power supply (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/安定化電源), [Function generator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ファンクションジェネレータ), [Bench power supply (Wikipedia)](https://en.wikipedia.org/wiki/Bench_power_supply)
