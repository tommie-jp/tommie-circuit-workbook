---
book: circuits
chapter: 13
id: 13-6
title: Output resistance and load regulation
tier: 200
source: 自作
ja: a04546c02be78d22be985b11fc79d2a72e826b67
---

# 13-6 Output resistance and load regulation

Even when the bench power supply displays 5.00 V, the circuit on the breadboard does not necessarily get 5.00 V.
Think of the supply as an ideal voltage source with a small resistor in series (the Thévenin equivalent circuit,
0-7). When the load current I rises, the voltage drops by I × R across that resistance R. This is **load
regulation**, and the drop ΔV (delta) ÷ ΔI is the **output resistance**.

The circuit inside a regulated supply watches and holds the voltage at its output terminals, so the internal
resistance seen from the terminals is small, a few mΩ (milliohms). But the **wires, clips and breadboard contacts**
from the terminals to the circuit are outside the feedback. If each of them is 0.1 Ω, 100 mA drops 10 mV on the +
wire and 10 mV on the − wire, 20 mV in all.
Seen from the circuit, this is a much larger "internal resistance".

In this exercise a 2N7000 switches the load on and off at 100 Hz (84 mA ↔ 0 mA), Scope of the AD3 reads the voltage
across the + wire and across the − wire separately, and the wire resistances are worked out from that.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/circuit/06-output-resistance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 CH1 and CH2 read the wire drops (RWP and RWN)
parts:
  U1:
    type: device
    at: 2,3
    label: PSU
    pins: ["+", "-"]
    turn: mirror
  RWP: resistor 5,3 8,3 0.1
  RWN: resistor 8,8 5,8 0.1
  M1: voltmeter 5,1.5 8,1.5 l=$\mathrm{CH1}$
  M2: voltmeter 5,9.5 8,9.5 l=$\mathrm{CH2}$
  RL: resistor 9,3 9,5.5 56
  Q1: nmos 9,6.4 mirror 2N7000
  RG: resistor 11,7 11,8 100k
  W1: square 13,7 13,8 l=$\mathrm{W1}$
wires:
  - U1.+ -- 5,3
  - 5,3 -- 5,1.5
  - 8,1.5 -- 8,3
  - 8,3 -- 9,3
  - 9,5.5 -- Q1.D
  - Q1.S -- 9,8
  - U1.- -| 4,8
  - 4,8 -- 5,8
  - 5,8 -- 5,9.5
  - 8,9.5 -- 8,8
  - 8,8 -- 9,8 -- 11,8 -- 13,8
  - Q1.G -| 11,7
  - 11,7 -- 13,7
style:
  grid: on
  pitch: 1.2
```

</details>

- RWP and RWN are an equivalent circuit that replaces the wire, clip and breadboard contact with one resistor each;
  they are not parts. The value of 0.1 Ω is an assumed rough guide
- RL (56 Ω, 1 W) is the load. Q1 (2N7000) switches RL on and off with the square wave of W1 (100 Hz, 0–5 V). RG
  (100 kΩ) pulls the gate down to 0 V
- CH1 is across the + wire (the + terminal of the bench power supply and the + rail of the breadboard), and CH2 is
  across the − wire (the − rail of the breadboard and the − terminal of the bench power supply)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/breadboard/06-output-resistance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 CH1 across the + wire, CH2 across the - wire
board: half
parts:
  PSU:
    type: device
    at: top
    label: Bench supply (5.00 V, limit 200 mA)
    pins: ["-", "+"]
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (W1 and Scope)
    pins: [1+, 2-, 1-, GND, W1, 2+]
  RL: resistor/half d10 d16 56 cap=left
  Q1: transistor e14 e15 e16 2N7000
  RG: resistor c15 c12 100k cap=above
wires:
  - PSU.+ -- +t6 red
  - PSU.- -- -t2 black
  - +t10 -- a10 red
  - a14 -- -t14 black
  - a12 -- -t12 black
  - AD.1+ -- PSU.+ yellow
  - AD.1- -- +t8 orange
  - AD.W1 -- b15 green
  - AD.GND -- -t18 black
  - AD.2+ -- -t20 white
  - AD.2- -- PSU.- blue
```

</details>

- The + (red) of the bench power supply goes to the top red rail (column 6) and − (black) to the top blue rail
  (column 2). These two wires are RWP and RWN
- For CH1, clip 1+ directly to **the + terminal of the bench power supply** (yellow) and plug 1− into the red rail of
  the breadboard (column 8) (orange). For CH2, plug 2+ into the blue rail of the breadboard (column 20) and clip 2− to
  **the − terminal of the bench power supply** (blue). No current flows in the probe wires, so their resistance does
  not enter the reading (the idea of four-terminal sensing)
- RL (`d10`–`d16`) runs from the red rail through column 10 to D of Q1 (column 16). The S of Q1 (2N7000, flat face
  toward you, S, G, D from the left = columns 14, 15, 16) goes to the blue rail
- G (column 15) gets W1 (green), and RG (`c15`–`c12`) goes to the blue rail. The GND of the AD3 also goes to the blue
  rail
- The load current is 84 mA, within the range of the breadboard (200 mA per hole)

## Instrument settings

The power comes from the bench power supply (the subject of this exercise; the bench power supply is what the output
resistance is measured on). Set it to 5.00 V with a current limit of 200 mA. The AD3 is used only for Wavegen and
Scope.

1. Set W1 to a square wave, 100 Hz, amplitude 2.5 V, offset 2.5 V (0–5 V)
2. Set Scope to 2 mV/div for both CH1 and CH2, time base 2 ms/div, trigger on a rising edge of CH1 at 4 mV. The signal
   is only a few mV, so averaging (Average) about 16 times makes it easier to read
3. Read Vmax − Vmin of CH1 and CH2 and divide by 84 mA to get the wire resistances

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/scope/06-output-resistance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Each 84 mA load drops 8.4 mV on + (CH1) and - (CH2)
time: 2ms/div
trigger: ch1 rising 4mV
ch1: {wave: square 100Hz 8.36mVpp offset 4.18mV, range: 2mV/div, position: -0.5div}
ch2: {wave: square 100Hz 8.36mVpp offset 4.18mV, range: 2mV/div, position: -4div}
measure: [vmax, vmin, freq]
```

</details>

Fig. 3 is the ideal (calculated) screen, assuming 0.1 Ω for each wire. Only during the 5 ms while the load is on do
CH1 and CH2 read 8.36 mV.
Real wires may give other values, and the reading ÷ 84 mA is the resistance of that wire. The small bounce at the
moment of switching comes from the inductance of the wires and the response of the bench power supply.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| RL | Resistor (**1 W**) | 56 Ω (0.39 W while on; the figure draws it at the size of a 1/2 W part) |
| Q1 | N-channel MOSFET | 2N7000 (84 mA, 25 mW dissipation) |
| RG | Resistor (1/4 W) | 100 kΩ |
| — | Power supply | Bench power supply (5.00 V, current limit 200 mA). This is an exercise of this chapter, so the bench power supply is used |
| — | Instruments | Wavegen (W1 = gate) and Scope of the AD3 (CH1 = + wire, CH2 = − wire) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| load current (while on) | 84 mA (5 V ÷ (56 Ω + about 3.6 Ω of Q1 + wires)) | the current display of the bench power supply shows the average, about 42 mA |
| CH1 (voltage of the + wire) | 8.4 mV (assuming 0.1 Ω wires) | wire resistance = reading ÷ 84 mA |
| CH2 (voltage of the − wire) | 8.4 mV (same) | the − wire drops the same amount. Twice that for the round trip |
| change of the voltage at the supply terminals | about 0.4 mV (assuming 5 mΩ internal resistance) | the internal resistance of the bench power supply itself is small. A multimeter cannot see it |
| change of the voltage on the breadboard | about 17 mV (5.000 V → 4.983 V) | most of the load regulation seen by the circuit is the wires |

- Thicker, shorter wires, or two wires side by side, make CH1 and CH2 smaller. Changing how a clip grips can move
  the reading by a few mV (contact resistance)
- If the bench power supply has **remote sense** (sense terminals), connecting the sense wires at the load makes the
  supply watch and hold the voltage at the load, raising its output to make up for the drop in the wires
- The 2.2 Ω in 5-14 is an exaggerated version of this wire resistance. There the topic was smoothing the wobble with a
  capacitor

## Verification with LTspice

`sim/06-output-resistance.cir` runs Fig. 1 for 30 ms. The bench power supply is an ideal 5.00 V source + 5 mΩ internal
resistance (assumption), each wire is 0.1 Ω (assumption), and the 2N7000 is the same assumed model as in the
02-transistors exercises.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| load current (on and off) | 84 mA and 0 mA | 83.6 mA and 0.003 mA | Agrees |
| voltages of the + and − wires | 8.4 mV and 8.4 mV | 8.36 mV and 8.36 mV | Agrees |
| change of the terminal voltage | about 0.4 mV | 5.000 → 4.9996 V (0.42 mV) | Agrees |
| voltage on the breadboard (off and on) | 5.000 V and 4.983 V | 5.000 V and 4.983 V | Agrees |
| drain-source voltage of Q1 | about 0.3 V | 0.30 V | Agrees (value of the model) |

</details>

The wires and internal resistance of the model are assumed values, so what was checked here is the arithmetic
"voltage drop = current × resistance". The actual resistance of the wires is found by measuring (the aim of this
exercise).

## Sources

Original work.

See also: [Regulated power supply (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/安定化電源), [Thévenin's theorem (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/テブナンの定理), [Four-terminal sensing (Wikipedia)](https://en.wikipedia.org/wiki/Four-terminal_sensing)
