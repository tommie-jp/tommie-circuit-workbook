---
book: circuits
chapter: 10
id: 10-17
title: Level Shifting (3.3 V ↔ 5 V)
tier: 200
source: 自作 (回路の形は NXP の AN10441)
era: 今
ja: fe2aab5dd3bf07d90fbd647c6a11465877964feb
---

# 10-17 Level Shifting (3.3 V ↔ 5 V)

The Raspberry Pi Pico 2 (Chapter 11) and many sensors run on 3.3 V, while the 74HC and CD4000 series of 10-1 to 10-8 have been run on 5 V.
Connecting the two directly causes a different problem depending on the direction.

- **3.3 V → 5 V**: for a 5 V 74HC to read H, the input needs about 3.5 V (in the TI SN74HC04 datasheet, the minimum V<sub>IH</sub> is 3.15 V at 4.5 V and 4.2 V at 6 V; 5 V lies between).
  The H of 3.3 V does not reach it, and whether it is H or L is undefined
- **5 V → 3.3 V**: putting 5 V into the input of a 3.3 V IC exceeds the absolute maximum rating for many parts. Check in that IC's datasheet whether it is allowed

In this exercise, a circuit that shifts in both directions with one N-channel MOSFET and two resistors (the form NXP AN10441 shows for I2C)
is built with a 2N7000 and a 78L33 (a regulator that makes 3.3 V from 5 V).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/circuit/17-level-shift.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 78L33 makes 3.3 V, one 2N7000 joins both sides
parts:
  VCC: vcc 2,1 5V
  Cin: capacitor 2,2 2,4 330n
  GCin: ground 2,4
  U1: regulator 5,2 78L33
  GU1: ground 5,4
  Cout: capacitor 7,2 7,4 100n
  GCout: ground 7,4
  RL: resistor 9,3 9,6 10k
  Q1: nmos 11,6 r90 2N7000
  VCC: vcc 13,3 5V
  RH: resistor 13,3 13,6 10k
  LV: port 7,6 inout
  HV: port 15,6 inout
wires:
  - 2,1 -- 2,2
  - 2,2 -- U1.in
  - U1.gnd -- 5,4
  - U1.out -- 7,2
  - 7,2 -- 9,2
  - 9,2 -- 11,2
  - 9,2 -- 9,3
  - 11,2 -- Q1.G
  - 7,6 -- 9,6
  - 9,6 -- Q1.S
  - Q1.D -- 13,6
  - 13,6 -- 15,6
notes:
  - text 9.5,1.5 blue left: 3.3V
  - text 6,7 blue center: 3.3 V side
  - text 15,7 blue center: 5 V side
style:
  grid: on
  pitch: 1.2
```

</details>

- U1 (78L33) makes 3.3 V from the 5 V of the AD3. Cin 0.33 µF and Cout 0.1 µF are the values recommended in the 78L33 datasheet
- The gate of Q1 is fixed at 3.3 V. The source is the 3.3 V side (LV) and the drain the 5 V side (HV). RL and RH (10 kΩ) pull each side up to its own supply
- **When the 3.3 V side is L**: V<sub>GS</sub> = 3.3 V, Q1 turns on, and the 5 V side is pulled L too
- **When the 3.3 V side is H (3.3 V)**: V<sub>GS</sub> = 0, Q1 is off, and RH holds the 5 V side at 5 V
- **When the 5 V side is pulled L**: first the body diode of Q1 (pointing from source to drain) pulls the 3.3 V side down to about 0.6 V,
  V<sub>GS</sub> rises to 2.7 V, Q1 turns on, and the 3.3 V side is L too
- **When the 5 V side is H**: Q1 is off, and RL holds the 3.3 V side at 3.3 V. The 5 V does not reach the 3.3 V side
- Both sides work by "pulling L or letting go", so the circuit can be used as it is on the open-drain lines of 10-16, and in particular on the I2C of 10-18.
  The 3.3 V side may also be driven by a push-pull output such as Wavegen on the AD3
- The threshold of the 2N7000 is 0.8 to 3 V (Vishay 2N7000 datasheet). The gate is at 3.3 V, so a part whose threshold is close to 3 V
  turns on weakly. If the L rises, switch to a ready-made converter board carrying a low-threshold MOSFET (such as the BSS138)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/breadboard/17-level-shift.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Bottom red rail 5 V, top red rail 3.3 V (78L33)
board: half
parts:
  AD:
    type: device
    at: bottom
    label: AD3 Supplies, Wavegen, Scope
    pins: [GND, V+, W1, 1+, 2+, 1-, 2-]
  U1: regulator h3 h4 h5 78L33
  Cin: capacitor/ceramic i5 i7 330n cap=right
  Cout: capacitor/ceramic b3 b1 100n
  Q1: transistor c10 c11 c12 2N7000
  RL: resistor d10 d7 10k
  RH: resistor h12 h15 10k
wires:
  - AD.GND -- -b1 black
  - AD.V+ -- +b2 red
  - -b30 -- -t30 black
  - j5 -- +b5 red
  - j4 -- -b4 black
  - j7 -- -b7 black
  - f3 -- e3 red
  - a3 -- +t3 red
  - a1 -- -t1 black
  - a11 -- +t11 red
  - a7 -- +t7 red
  - e10 -- f10 yellow
  - g10 -- g8 yellow
  - e12 -- f12 blue
  - j15 -- +b15 red
  - AD.W1 -- j8 yellow
  - AD.1+ -- j10 white
  - AD.2+ -- j12 blue
  - AD.1- -- -b20 black
  - AD.2- -- -b21 black
```

</details>

- In this figure **the bottom red rail is 5 V** (V+ of the AD3) and **the top red rail is 3.3 V** (the output of the 78L33). The blue rails are GND, both top and bottom, joined at the right end
- U1 (78L33, TO-92) is at columns 3 to 5; with the flat face toward you it is OUT, GND, IN from the left. IN (column 5) goes to the bottom red rail (5 V) and GND (column 4) to the blue rail.
  OUT (column 3) is carried up across the center gap by a red wire to the top red rail (3.3 V). Cin (334) runs from column 5 to column 7 (GND), and Cout (104) from column 3 to column 1 (GND)
- Q1 (2N7000) is at columns 10 to 12, S, G, D with the flat face toward you (sources disagree, so check the real part with a multimeter). G (column 11) goes to 3.3 V.
  S (column 10) is the 3.3 V side and goes to 3.3 V through RL (columns 7 to 10). D (column 12) is the 5 V side and goes to 5 V from column 12 below the center gap through RH (columns 12 to 15)
- A yellow wire carries the 3.3 V side down to column 10 and on to column 8. Plug W1 of the AD3 into column 8, 1+ into column 10 and 2+ into column 12 (the 5 V side)
- The current is the quiescent current of the 78L33 (a few mA) plus 0.5 mA each in RL and RH, a few mA in all. The loss in the 78L33 is (5 V − 3.3 V) × a few mA, about 10 mW

## Instrument settings

The instruments are Supplies (5 V), Wavegen (W1) and Scope on the AD3. First drive the 3.3 V side with W1 and check that a 0 to 5 V square wave comes out on the 5 V side (Fig. 3).
Then move the W1 wire to column 12 (the 5 V side), set W1 to 0 to 5 V, and check that 0 to 3.3 V comes out on the 3.3 V side (the reverse direction).

| Item | Value |
| --- | --- |
| Supplies | V+ at 5 V |
| W1 | Square, 10 kHz, Amplitude 1.65 V, Offset 1.65 V (0 to 3.3 V). 0 to 5 V for the reverse direction |
| CH1 (1+) | 3.3 V side (column 10). 2 V/div, 0 V one division up from the bottom |
| CH2 (2+) | 5 V side (column 12). Same scale as CH1 |
| Time | 20 µs/div, trigger on the rising edge of CH1 at 1.65 V, trigger point one division from the left |
| Measurements | Max, Min, Frequency |
| Cursors | X1 = 25 µs (inside the H), X2 = 75 µs (inside the L) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/scope/17-level-shift.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 0 to 3.3 V in (CH1) comes out 0 to 5 V (CH2) (calc.)
time: 20us/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: square 10kHz 1.65V offset 1.65V, range: 2V/div, position: -3div}
ch2: {wave: square 10kHz 2.495V offset 2.505V, range: 2V/div, position: -3div}
cursors: [25us, 75us]
measure: [vmax, vmin, freq]
```

</details>

- Fig. 3 is the ideal waveform made by calculation. The L of CH2 is set to the LTspice value of about 10 mV. The 5 V side is pulled by Q1 when L and returns through RH when H
- The rising edge on the 5 V side is set by RH and the line capacitance. Taking 20 pF for the probe and wiring gives 0.44 µs (LTspice; rough guide), a vertical line on this time axis.
  That is fast enough for 100 kHz I2C (10-18), but not suited to fast signals above 1 MHz

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Three-terminal regulator (3.3 V, 100 mA) | 78L33 (TO-92) |
| Cin, Cout | Multilayer ceramic capacitor | 0.33 µF (334), 0.1 µF (104) |
| Q1 | N-channel MOSFET | 2N7000 (TO-92) |
| RL, RH | Resistor (1/4 W), pull-up | 10 kΩ × 2 |
| — | Power supply, signal source and instruments | Analog Discovery 3 (V+ at 5 V; U1 makes the 3.3 V) |

## Values to check

| Driven side | Value applied | 3.3 V side | 5 V side |
| --- | --- | --- | --- |
| 3.3 V side | H (3.3 V) | 3.3 V | 5.0 V (through RH) |
| 3.3 V side | L (0 V) | 0 V | around 10 mV (Q1 on) |
| 5 V side | H (5 V) | 3.3 V (through RL) | 5.0 V |
| 5 V side | L (0 V) | around 10 mV (Q1 on after the body diode) | 0 V |

- The side pulling L also sinks the pull-up current of the other side (5 V ÷ 10 kΩ = 0.5 mA)
- Dividing 5 V down to 3.3 V with two resistors (for example 10 kΩ and 20 kΩ) works only one way, 5 V → 3.3 V, and cannot be used in reverse.
  The output resistance after the divider (6.7 kΩ) and the input capacitance also slow the rising edge

## Verification with LTspice

In `sim/17-level-shift.cir`, the 2N7000 is the LEVEL 1 approximation with a body diode added (assumption), and its threshold is stepped with .step between 2.1 V (typical) and 3.0 V (datasheet maximum).
The 3.3 V is an ideal supply, and the line capacitance is 20 pF on each side (rough guide).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice (threshold 2.1 V / 3.0 V) | Verdict |
| --- | --- | --- | --- |
| 3.3 V side H → 5 V side | 5.0 V | 5.00 V / 5.00 V | Agrees |
| 3.3 V side L → 5 V side | around 10 mV | 4.2 mV / 17.1 mV | Agrees |
| 5 V side H → 3.3 V side | 3.3 V | 3.30 V / 3.30 V | Agrees |
| 5 V side L → 3.3 V side | around 10 mV | 2.8 mV / 11.2 mV | Agrees |
| Current in RH while L | 0.5 mA | 0.500 mA / 0.498 mA | Agrees |
| Rise time on the 5 V side (10 → 90 %) | 0.44 µs (rough guide) | 0.445 µs / 0.441 µs | Agrees |

</details>

Even with a threshold of 3.0 V the L is under 20 mV, low enough for both 3.3 V and 5 V inputs. However, the LEVEL 1 approximation
gives too large a current near the threshold, so with a real part whose threshold is high the L may rise further (check on hardware).

## Sources

The form of the circuit follows the NXP application note AN10441 (Level shifting techniques in I2C-bus design). The figures and text were redrawn.

See also: [2N7000 datasheet (Vishay)](https://www.vishay.com/docs/70226/70226.pdf), [SN74HC04 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc04.pdf), [Level shifter (Wikipedia)](https://en.wikipedia.org/wiki/Level_shifter)
