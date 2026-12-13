---
book: analog-discovery
chapter: 7
id: 7-12
title: Gate propagation delay with Patterns + Scope
tier: 200
source: 自作 (計器の操作は WaveForms のヘルプの Patterns と Scope)
board: BB
ja: 91dd06dce21dfc6dc5e64341e4f5f747aae193fd
---

# 7-12 Gate propagation delay with Patterns + Scope

There is a small delay (the **propagation delay** t<sub>pd</sub>) between a change at the input of a gate and the change at its output.
In a 74HC04 it is about 10 ns per stage, which Logic (125 MS/s, 8 ns per sample) cannot tell apart from one sample. So
**make a 1 MHz square wave with Patterns and pass it through six inverter stages**, and watch the input and output with the two channels of Scope at the same time.
Six stages give about 70 ns, which the cursors can read.

The other point is that the edge rounding caused by the bandwidth of Scope (9 MHz with the supplied wires; about 39 ns rise) is **longer than the delay to be read**.
Even so, both channels pass through the same bandwidth, so **the time difference between the 50 % points** is hardly affected by the rounding. This exercise checks that with LTspice too.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/12-gate-delay.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Six 74HC04 stages, Patterns in, Scope at both ends
parts:
  AD:
    type: device
    at: 2,5
    label: Analog Discovery 3
    pins: [V+, DIO0, 1+, 2+, GND, 1-, 2-]
    turn: mirror
  VCC: vcc 5,2 3.3V
  G1: ground 5,7
  C1: capacitor 6.5,2 6.5,3 100n
  G2: ground 6.5,3
  U1A: not 7,4 74HC04
  U1B: not 9,4 74HC04
  U1C: not 11,4 74HC04
  U1D: not 13,4 74HC04
  U1E: not 15,4 74HC04
  U1F: not 17,4 74HC04
wires:
  - AD.V+ -| 5,2
  - 5,2 -- 6.5,2
  - AD.GND -| 5,7
  - AD.DIO0 -| 6,4
  - 6,4 -- U1A.in
  - U1A.out -- U1B.in
  - U1B.out -- U1C.in
  - U1C.out -- U1D.in
  - U1D.out -- U1E.in
  - U1E.out -- U1F.in
  - U1F.out -- 19,4
  - AD.1+ -| 6,4
  - AD.2+ -| 19,4
  - AD.1- -| 5,7
  - AD.2- -| 5,7
notes:
  - text 8,6.5 small left: "U1 is a 74HC04 (pin 14 VCC to +3.3V, pin 7 GND)"
style:
  grid: on
```

</details>

- Chain the six inverters of the 74HC04 (pin 1 → pin 2 → pin 3 → ... → pin 13 → pin 12). With six inversions, the output (pin 12) has the same polarity as the input (pin 1)
- The input is DIO0 of Patterns. Watch the same point with 1+ of Scope and the output with 2+. 1− and 2− go to GND
- Set V+ of Supplies to 3.3 V, so that the H of the DIO pins (3.3 V) is surely read as H (7-15). C1 (0.1 µF) decouples the power supply

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/12-gate-delay.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building it on the breadboard (U1 is a 74HC04)
board: half
parts:
  U1: dip14 @ e10 74HC04
  C1: capacitor c8 -t8 100n
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, 1-, 2-, DIO0, 1+, 2+]
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - AD.1- -- -t4 black
  - AD.2- -- -t5 black
  - AD.DIO0 -- a6 yellow
  - AD.1+ -- a7 blue
  - AD.2+ -- a12 green
  - f6 -- e6 yellow
  - d6 -- d7 yellow
  - j6 -- j10 yellow
  - a10 -- +t10 red
  - d8 -- d10 red
  - j16 -- -b16 black
  - -t28 -- -b28 black
  - g11 -- g12 white
  - g13 -- g14 white
  - i15 -- i18 orange
  - f18 -- e18 orange
  - a18 -- a15 orange
  - b16 -- b13 white
  - c14 -- c11 white
```

</details>

- U1 (74HC04) occupies columns 10–16 with the notch on the left and pin 1 at the lower left (f10). Pin 14 (VCC, top of column 10) goes to the + rail and pin 7 (GND, bottom of column 16) to the bottom − rail. C1 sits between column 8 and the − rail, and a red wire in row d joins it to the VCC column
- In the bottom row, 1Y→2A and 2Y→3A are short white wires in row g. 3Y (bottom of column 15) goes out to column 18 by an orange wire, crosses the gap and comes back to 4A at the top (top of column 15).
  In the top row, 4Y→5A and 5Y→6A are white wires in rows b and c. The output 6Y is at the top of column 12
- Place the AD3 above. DIO0 (yellow) goes into column 6, and a yellow wire carries it to 1A (bottom of column 10). 1+ (blue) goes to the same input point (column 7, wired to column 6), and 2+ (green) to column 12 of 6Y.
  1−, 2− and GND go to the top − rail. The top and bottom − rails are joined at column 28
- Make the input and output wires the same length, one wire each (a 1 cm difference is about 0.05 ns, which does not matter in this exercise)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 3.3 V, turn Master Enable on |
| Patterns | DIO0 = Clock, 1 MHz, Duty 50 %, Output PP (push-pull) |
| Scope CH1 (1+) | Input (pin 1). 1 V/div, 0 V two divisions below the center |
| Scope CH2 (2+) | Output (pin 12). Overlaid at the same scale as CH1 |
| Scope time base | 20 ns/div, Sample Rate at the fastest 125 MS/s. Trigger on the CH1 rising edge at 1.65 V, with the trigger point two divisions from the left |
| Cursors | X1 = the point where CH1 crosses 1.65 V (0), X2 = the point where CH2 crosses 1.65 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/12-gate-delay.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 In (CH1) and out (CH2), 50 % gap is 6-stage delay
time: 20ns/div
trigger: ch1 rising 1.65V at -3div
ch1: {wave: square 1MHz 1.65V offset 1.65V | rc 17.7ns, range: 1V/div, position: -2div}
ch2: {wave: ch1 | delay 72ns, range: 1V/div, position: -2div}
cursors: [0, 72ns]
measure: [rise, vmax]
```

</details>

Fig. 3 is an ideal screen made by calculation, not a measurement. The delay of one stage is assumed to be 12 ns ("Values to check" below), giving 72 ns for six stages. The bandwidth of Scope
is assumed to be a 9 MHz first-order low-pass (time constant 17.7 ns). Both edges are rounded to about 39 ns (10–90 %), but they have the same shape, so the difference ΔX (Δ is delta) between the times they cross 1.65 V is
the six-stage delay itself (72 ns). Read the falling edge in the same way and average the two (t<sub>PLH</sub> and t<sub>PHL</sub> of the 74HC differ slightly).

One sample is 8 ns, so the cursors read between samples. **A single capture varies by about ±8 ns**. Capture several times with Repeated and
read the middle of ΔX. DIO0 of Patterns and Scope run from the same clock inside the AD3, so the same edge comes to the screen every time.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Inverter (6 circuits) | 74HC04 (DIP-14, used at 3.3 V) |
| C1 | Ceramic capacitor | 0.1 µF (104) |
| — | Power supply, signal source, instrument | Analog Discovery 3 (Supplies 3.3 V, Patterns, Scope) |

Even switching at 1 MHz, the current stays below 1 mA (an estimate with a few pF of input and wiring capacitance), well within the range of Supplies.

## Values to check

The delay of one stage is a rough guide. The TI SN74HC04 datasheet gives a typical t<sub>pd</sub> of 9 ns at 4.5 V and 45 ns at 2 V, with a 50 pF load.
There is no 3.3 V value, so 12 ns is taken between them (the load in this exercise is the next stage's input and a few pF of wiring, lighter than 50 pF, so it comes out faster).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Difference between the 1.65 V points of CH1 and CH2 (rising) | about 70 ns (rough guide, 6 stages × 12 ns) | the propagation delay of six stages |
| The same, falling | about 70 ns (may differ from the rising edge by a few ns) | t<sub>PLH</sub> and t<sub>PHL</sub> |
| Per stage | ΔX ÷ 6 ≈ 12 ns (rough guide) | falls between the datasheet's 9 ns at 4.5 V and 45 ns at 2 V |
| Rise of CH1 and CH2 (Rise, 10–90 %) | both about 39 ns | the rounding set by the Scope bandwidth (0.35 ÷ 9 MHz). Gate edges cannot look faster than this |
| Lower V+ to 2.5 V | ΔX grows | CMOS is slower at lower supply voltages |
| Move 2+ to pin 2 (output of the first stage) | an inverted wave, with a difference of about 12 ns | about the same as one 8 ns sample and hard to read: the reason for using six stages |

## Verification with LTspice

`sim/12-gate-delay.cir` chains six ideal inverters with a 12 ns delay each (assumed), passes the input and output through a 9 MHz first-order low-pass (the assumed Scope bandwidth), and
reads the difference between the 1.65 V points. Both the inverter delay and the Scope bandwidth are assumptions, not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Delay of one stage (pin 1 → pin 2) | 12 ns (assumed) | 12.0 ns | agrees (built as assumed) |
| Delay of six stages (before the bandwidth) | about 72 ns | 72.2 ns | agrees |
| Delay of six stages (read with the two Scope channels, rising) | about 72 ns | 73.6 ns | agrees (1.4 ns more, because the output edge is a little slower) |
| The same, falling | about 72 ns | 73.7 ns | agrees |
| Rise of CH1 and CH2 (10–90 %) | about 39 ns | 38.8 ns, 40.2 ns | agrees |

</details>

Even with rounding (39 ns) longer than the delay of one stage (12 ns), the difference between the 50 % points of the two channels changed by only about 2 %.

## Sources

Original work. Instrument names and operation from the WaveForms help (Clock of Patterns, Scope) and Digilent's
[Using the Logic Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-logic-analyzer) (the Pattern Generator section).

See also: [Texas Instruments SN74HC04 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc04.pdf), [Propagation delay (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/伝搬遅延)
