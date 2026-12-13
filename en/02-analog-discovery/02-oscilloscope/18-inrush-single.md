---
book: analog-discovery
chapter: 2
id: 2-18
title: Inrush current at power-on (Single trigger)
tier: 200
source: 自作
board: BB
ja: 2afa4fa28932bdaff67f5267c65352b5641a8ef9
---

# 2-18 Inrush current at power-on (Single trigger)

A device with a large capacitor at its power input draws a current much larger than the steady one at the moment it is
switched on, to fill the empty capacitor. This is the **inrush current**. It lasts a few tens of ms and is a one-time
event that never comes again in the same shape, so it is hard to catch on the Run (continuous) screen, which assumes a
repeating waveform. With **Single** (capture once and stop), used in 1-6 and 2-12, and the trigger position set toward the
left of the screen, you keep the moments before and after the press whole in one capture.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/18-inrush-single.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Read the inrush into 100 µF across R1 at switch-on
parts:
  V1: vsource 1,3 1,7 5
  SW1: button 1,3 4,3 l=$\mathrm{SW1}$
  M1: voltmeter 4,4 4,7 l=$\mathrm{CH1}$
  M2: voltmeter 4,1.5 7,1.5 l=$\mathrm{CH2}$
  R1: resistor 4,3 7,3 220
  C1: ecap 7,3 7,7 100u
  RL: resistor 9,3 9,7 1k
  G1: ground 1,7
wires:
  - 4,3 -- 4,4
  - 4,1.5 -- 4,3
  - 7,1.5 -- 7,3
  - 7,3 -- 9,3
  - 1,7 -- 4,7 -- 7,7 -- 9,7
style:
  grid: on
```

</details>

- V1 is V+ (5 V) of the AD3 Supplies. Pressing SW1 (a tactile switch) powers C1 (100 µF, electrolytic) and RL (1 kΩ,
  standing in for the device's load) through R1 (220 Ω)
- C1 and RL model "a device with a capacitor at its input". R1 is a resistor that limits the inrush current (an NTC
  thermistor or similar in real devices) and **also serves as the current-sense resistor**. CH2 is connected
  differentially across R1 (as in 2-4), and the current is read as voltage ÷ 220 Ω
- CH1 is the voltage at the output of SW1. It jumps from 0 to 5 V at the moment of the press, so it is used as the trigger
- R1 is also there to protect the AD3. Without R1 the empty 100 µF is nearly a short for an instant, current flows until
  it hits the power limit of the Supplies (Max Power), and V+ drops. With 220 Ω the current is at most
  5 V / 220 Ω = 22.7 mA, well within the rough guide for the USB-powered Supplies (1 W for the two rails, 200 mA at 5 V)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/18-inrush-single.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (SW1 powers the 100 µF)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, 1-, 1+, 2+, 2-]
  SW1: button @ f10
  R1: resistor c12 c18 220
  C1: capacitor/electrolytic b18 b21 100u cap=below:2,0 v=10V
  RL: resistor d18 d24 1k
wires:
  - AD.V+ -- +t4 red
  - +t1 -- +b1 red
  - j10 -- +b10 red
  - AD.GND -- -t7 black
  - AD.1- -- -t8 black
  - AD.1+ -- a10 orange
  - AD.2+ -- a12 blue
  - AD.2- -- a18 green
  - a21 -- -t21 black
  - a24 -- -t24 black
```

</details>

- V+ (red) goes from the top + rail by the red wire at the left end to the bottom + rail, and from `j10` into the lower
  pin of SW1. SW1 straddles the gap; pressing it connects the lower side (rows f to j of columns 10 and 12) to the upper
  side (rows a to e of columns 10 and 12). Columns 10 and 12 of the upper side are connected inside the switch
- R1 (columns 12 to 18), C1 (column 18 is +, column 21 is −) and RL (columns 18 to 24) are in the upper block. The − of C1 and the other end of RL go to the top − rail (GND)
- 1+ (orange) is on column 10 at the output of SW1, 2+ (blue) on column 12 of the same point and 2− (green) on column 18 past R1. CH2 is differential, so do not tie 2− to GND
- C1 is an electrolytic rated 10 V or more. Put the longer pin (+) into column 18

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable (nothing reaches the circuit until SW1 is pressed) |
| Scope (CH1) | DC, 1 V/div, use Offset to put 0 V one division from the bottom |
| Scope (CH2) | DC, 1 V/div, same position as CH1 (current = CH2 ÷ 220 Ω; 1 V is 4.55 mA) |
| Math | `−` of Simple for CH1 − CH2 (the voltage across the part C1) |
| Time | 10 ms/div. Position (the trigger position) one division from the left (the 10 ms before the press is kept too) |
| Trigger | Mode **Normal** (Auto gets tired of waiting and captures on its own), Source CH1, Edge, Rising, 2.5 V |
| Capture | Press **Single**, then press SW1 and hold it for 100 ms or more. It stops once it has captured |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/18-inrush-single.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 22.7 mA at the press, decays to 4.1 mA (τ 18 ms)
time: 10ms/div
trigger: ch1 rising 2.5V at -4div
ch1: {wave: = 5V * step(t), range: 1V/div, position: -3div}
ch2: {wave: "= step(t) * (0.902V + 4.098V * exp(-t / 18.03ms))", range: 1V/div, position: -3div}
math: {expr: ch1 - ch2, range: 1V/div, position: -3div}
cursors: [50us, 18.08ms]
measure: [vmax, vmin]
```

</details>

Fig. 3 is the ideal shape (the bounce of the switch contacts and the sag of the Supplies voltage are not drawn). CH1
(orange) rises to 5 V at the moment of the press, and CH2 (blue, across R1) starts at 5 V and falls exponentially to
0.90 V. Math (red) is the voltage of C1, rising from 0 to 4.10 V. Between X1 (just after the press) and X2 (18.03 ms after
X1), CH2 goes 4.99 V → 2.41 V. The point where it has come down 63 % of the total difference (5 V − 0.90 V) is τ (tau).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| SW1 | Tactile switch (6 mm square, 4 pins) | — |
| R1 | Resistor (limits the inrush current and senses the current) | 220 Ω |
| C1 | Electrolytic capacitor (rated 10 V or more) | 100 µF |
| RL | Resistor (standing in for the device's load) | 1 kΩ |
| — | Power supply | 5 V (V+ of the AD3 Supplies) |
| — | Instrument | AD3 Scope (1+ = output of SW1, 2+ / 2− = across R1) |

## Values to check

The values in the table are calculated values. The internal resistance of the Supplies and the ESR of C1 (its internal
series resistance) are taken as 0.

| Item | Expected value | Calculation |
| --- | --- | --- |
| peak inrush current (at the press) | 22.7 mA (CH2 = 5.00 V) | 5 V / 220 Ω. The empty C1 is the same as a short |
| time constant τ | 18.0 ms | (R1 ∥ RL) × C1 = 180.3 Ω × 100 µF. The resistance seen from C1 is R1 and RL in parallel |
| current at τ | 10.9 mA (CH2 = 2.41 V) | 4.10 + (22.7 − 4.10) × e<sup>−1</sup> mA. X2 in Fig. 3 |
| steady current | 4.10 mA (CH2 = 0.902 V) | 5 V / (220 + 1000) Ω. Nearly there after 5 τ (90 ms) |
| steady voltage of C1 | 4.10 V (Math) | 5 V × 1000 / 1220 |
| inrush current ÷ steady current | 5.5 times | 22.7 / 4.10. The smaller R1, the larger it gets |

How to check:

1. Press Single, wait, and press SW1. On the screen that has captured and stopped, read the height of the CH2 peak
   (Vmax) and the time from the peak until it has come down 63 % with the cursors
2. Release SW1 and press it again about 50 ms later (after starting Single again). C1 discharges through RL with
   τ = 100 ms, so after 50 ms 4.10 × e<sup>−0.5</sup> = 2.49 V is still left. The inrush peak drops to
   (5 − 2.49) / 220 = 11.4 mA. That **the inrush current is small when power is switched on again** shows in the height of the peak, which changes with the interval before the second press
3. Zoom into the rising edge of CH1 at the press at 100 µs/div, and it goes back and forth between 0 V and 5 V a few
   times. This is the bounce of the tactile switch contacts (the same effect as the relay in 2-19), and the inrush current is interrupted each time as well

In Run (continuous), the screens before the press, where nothing happens, overwrite one another, and the one capture of
the press flows past and vanishes in an instant. Normal with Single **waits until the condition comes, keeps one capture
when it does, and stops**, so you can read a one-time event afterwards with the cursors.

## Verification with LTspice

`sim/18-inrush-single.cir` runs Fig. 1 as a transient analysis. SW1 is an ideal switch (no bounce), and the internal
resistance of the Supplies and the ESR of C1 are **assumed** to be 0 (not measured). The switch is pressed at 1 ms,
released at 201 ms and pressed again at 251 ms.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| peak inrush current | 22.7 mA | 22.73 mA | Agrees |
| time constant τ (until 63 % down) | 18.0 ms | 18.00 ms | Agrees |
| current at τ | 10.9 mA | 10.95 mA | Agrees |
| steady current | 4.10 mA | 4.099 mA | Agrees |
| steady voltage of C1 | 4.10 V | 4.098 V | Agrees |
| voltage of C1 50 ms after release | 2.49 V | 2.486 V | Agrees |
| peak on the second press | 11.4 mA | 11.43 mA | Agrees |

</details>

## Sources

Original work. The behavior of Single and of Normal / Auto in Trigger is from the help that comes with WaveForms (the Control section of Oscilloscope).

See also: [Inrush current (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/突入電流), [RC circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/RC回路)
