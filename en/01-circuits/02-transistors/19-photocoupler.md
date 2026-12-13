---
book: circuits
chapter: 2
id: 2-19
title: Isolation with a Photocoupler
tier: 200
source: 自作
era: 今
ja: 0ea5a345595185656aa6f8d19496ef43c25fbc4a
---

# 2-19 Isolation with a Photocoupler

A **photocoupler** (optocoupler) is a part that puts an LED and a phototransistor in one package, connected only by light.
There is no wire between the input (primary side) and the output (secondary side), and they need not share GND. The PC817 withstands up to 5 kV (RMS value) between primary and secondary (Sharp datasheet).

Its use is to pass only a signal between two circuits with different GNDs: from a microcontroller to the supply side of a relay or motor, from a USB device to a device on another power supply,
from a noisy circuit to a measuring circuit, and so on. Even if a fault or noise occurs on one side, no current finds its way around to the other.

In this exercise the primary side is driven by W1 of the AD3 and the secondary side by three AA batteries (4.5 V), and we check that the signal gets across **without connecting the GNDs of the two sides**.
We also see on the rising edge of the output that a phototransistor is slow to turn off (tens of µs).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/19-photocoupler.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Isolation with PC817 (secondary on its own 4.5 V)
parts:
  W1: square 1,4 1,7 l=$\mathrm{W1}$
  G1: ground 1,7
  M1: voltmeter 3,4 3,7 l=$\mathrm{CH1}$
  RIN: resistor 3,4 5,4 680
  U1: photocoupler 7,5 PC817
  RL: resistor 10,2 10,4 4.7k
  BT1: battery 13,2 13,8 4.5V
  M2: voltmeter 11,4 11,8 l=$\mathrm{CH2}$
wires:
  - 1,4 -- 3,4
  - 1,7 -- 3,7
  - 5,4 -| U1.A
  - U1.K |- 5,7
  - 5,7 -- 3,7
  - 10,2 -- 13,2
  - 10,4 |- U1.C
  - 10,4 -- 11,4
  - U1.E -| 10,8
  - 10,8 -- 11,8
  - 11,8 -- 13,8
style:
  grid: on
  pitch: 1.2
```

</details>

The left of Fig. 1 is the primary side (W1 and the GND of the AD3), and the right is the secondary side (battery `BT1` and `RL`). The two sides are connected only by the light inside `U1`.
CH1 reads W1 (against GND), and CH2 reads the output of the secondary side (C-E of `U1`, differential).

- **LED current**: when W1 is at 5 V, I<sub>F</sub> = (5 − 1.17) / 680 Ω ≈ **5.6 mA** (V<sub>F</sub> is about 1.17 V at 5 mA, rough guide). Within the rough guide for W1 (10 mA)
- **Current transfer ratio (CTR)**: the collector current of the phototransistor ÷ the LED current. For the PC817 it is **50 to 400 %** at I<sub>F</sub> = 5 mA (depending on the rank).
  Even the minimum of 50 % can pass 2.8 mA
- **Condition for a Low output**: to pull the 4.5 V down to 0.12 V through `RL` (4.7 kΩ) takes (4.5 − 0.12) / 4.7 kΩ ≈ 0.93 mA.
  Even at the minimum CTR there is a margin of 3 times, so the phototransistor saturates and the output is about **0.12 V** (V<sub>CE(sat)</sub> in the datasheet is 0.1 V typical)
- **Direction**: W1 High (LED on) gives a Low output. The logic is inverted. If you do not want it inverted, put `RL` on the emitter side (between E and the − of the battery) and take the output from the emitter
- **Speed**: the phototransistor is slow because its base is charged and discharged only by the small photocurrent (µA). The datasheet response time is 4 µs (rise) and 3 µs (fall) with R<sub>L</sub> = 100 Ω.
  In this circuit, with a large `RL` and used in saturation, it takes **about 80 µs** to turn off and let the output rise (a value from the LTspice model). That is plenty for 1 kHz; beyond some tens of kHz the waveform collapses

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/19-photocoupler.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Photocoupler, primary below, secondary above
# The top rails carry only the 4.5 V of the battery (secondary). The bottom − rail is the GND of the AD3 (primary). The top and bottom rails are not connected
board: half
parts:
  U1: photocoupler @ e10 PC817
  RIN: resistor h5 h10 680
  RL: resistor a10 +t10 4.7k
  BT1: battery +t4 -t4 4.5V
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (CH2)
    pins: [2+, 2-]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (GND, W1, CH1)
    pins: [1-, GND, 1+, W1]
wires:
  - a11 -- -t11 black
  - AD.2+ -- b10 green
  - AD.2- -- -t15 green
  - j11 -- -b11 black
  - AD1.GND -- -b2 black
  - AD1.1- -- -b1 black
  - AD1.W1 -- j5 yellow
  - AD1.1+ -- j3 blue
  - g3 -- g5 blue
```

</details>

Fig. 2 puts `U1` across the gap and divides it into **the primary side in the lower block and the secondary side in the upper block**. The top and bottom rails are **not connected** (this is the isolation).

- **U1 (PC817)**: insert it from `e10` with the round mark (pin 1) at the lower left. PIN 1 A (`f10`) and PIN 2 K (`f11`) are below, PIN 3 E (`e11`) and PIN 4 C (`e10`) are above
- **Primary side (below)**: W1 (yellow) goes into `j5`, and the 1+ of CH1 (blue) into `j3`, joined to the same column by `g3`–`g5`. `RIN` (`h5`–`h10`) goes to A. K (column 11) goes with a black wire to the bottom − rail (GND of the AD3)
- **Secondary side (above)**: the + of battery `BT1` (a holder for 3 AA batteries) goes to the top + rail and the − to the top − rail. `RL` goes from the + rail to C (column 10), and E (column 11) goes to the top − rail.
  The 2+ of CH2 (green) is at `b10` and the 2− (green) on the top − rail (the − of the battery). CH2 is differential, so it can measure even if the battery side is at a different potential from the GND of the AD3
- **Checking the isolation**: before connecting the AD3, measure between the bottom − rail and the top − rail on the resistance range of a multimeter. It reads OL (∞) (the datasheet isolation resistance is 5 × 10<sup>10</sup> Ω or more)

## Instrument settings

The instrument is the AD3 oscilloscope (to compare the primary input and the secondary output on the same time base). Set W1 to Square, 1 kHz, Amplitude 2.5 V, Offset 2.5 V (0/5 V).
Set both CH1 and CH2 to 1 V/div with Offset −3 V, the time base to 20 µs/div, and trigger on the falling edge of CH1 at 2.5 V, moved to the left of the screen. Show the Rise Time of CH2 with Measure. Supplies is not used.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/19-photocoupler.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Input (CH1) off, output (CH2) rises in about 80 µs
time: 20us/div
trigger: ch1 falling 2.5V at -4div
ch1: {wave: square 1kHz 2.5V offset 2.5V phase 180deg, range: 1V/div, position: -3div}
ch2: {wave: "= 0.12V + 4.37V * step(t) * (1 - exp(-t / 36us))", range: 1V/div, position: -3div}
measure: [vmax, vmin, rise]
```

</details>

Fig. 3 is the moment W1 drops from 5 V to 0 V. CH2 rises from 0.12 V to 4.5 V in a roughly exponential shape, taking about 80 µs (10–90 %).
The other direction (W1 rises and the output falls) is fast, about 6 µs. At a time base of 200 µs/div, CH2 looks like an inverted square wave of CH1.
CH2 in the figure draws the rise of the LTspice model (section below) as an exponential.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Photocoupler (DIP-4) | PC817 (CTR 50 to 400 %, isolation 5 kV RMS) |
| RIN | Resistor (1/4 W) | 680 Ω (5.6 mA in the LED) |
| RL | Resistor (1/4 W) | 4.7 kΩ |
| BT1 | Battery holder + 3 AA batteries | 4.5 V — the secondary side gets a power supply separate from the AD3 so that the GNDs are not connected |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Resistance between primary and secondary (multimeter) | OL (∞) | the two sides are not electrically connected |
| LED current (W1 5 V, voltage across `RIN` / 680 Ω) | about 5.6 mA | I<sub>F</sub> |
| Output Low / High (CH2) | about 0.12 V / 4.5 V | the phototransistor saturates. The logic is inverted |
| Output rise (10–90 %) | about 80 µs | a phototransistor is slow to turn off |
| Output fall | about 6 µs | turning on is fast |

## Verification with LTspice

With `sim/19-photocoupler.cir`, a 1 kHz square wave was applied in a transient analysis, and the LED current, the output Low and High, and the rise and fall times were read with `RL` swept over 100 Ω and 4.7 kΩ.
LTspice has no PC817 part, so a model was made from an LED, a current-controlled current source (photocurrent = 0.2 % × I<sub>F</sub>) and a phototransistor (hFE 500, CTR about 100 %) (an assumption).
The capacitance of the phototransistor was set so that the response with `RL` at 100 Ω is of the same order as the datasheet (rise 4 µs, fall 3 µs). None of this is a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| LED current | about 5.6 mA | 5.6 mA | Match |
| Output Low / High (`RL` 4.7 kΩ) | about 0.12 V / 4.5 V | 0.120 V / 4.49 V | Match |
| Output rise 10–90 % (`RL` 4.7 kΩ) | about 80 µs | 80 µs | The value in the text is the LTspice reading |
| Output fall 90–10 % (`RL` 4.7 kΩ) | about 6 µs | 5.5 µs | The value in the text is the LTspice reading |
| From input to 50 % of output (off / on) | — | 29 µs / 3.5 µs | turning off is 8 times slower |
| Fall / rise with `RL` 100 Ω | datasheet 3 µs / 4 µs | 2.7 µs / 0.5 µs | The fall matches. The model's rise is faster (rough guide) |

</details>

With `RL` at 100 Ω the phototransistor does not saturate, and the output swings only from 4.5 V to 3.9 V (0.6 V). `RL` trades speed against the size of the swing.
The response of a real part changes a lot with the CTR rank and temperature, so the 80 µs is a rough guide and a value to rewrite after measuring.

## Sources

Original work. The PC817 values and pin order are from the [Sharp PC817XxNSZ1B datasheet](https://global.sharp/products/device/lineup/data/pdf/datasheet/PC817XxNSZ1B_e.pdf) (CTR, V<sub>F</sub>, V<sub>CE(sat)</sub>, response time, isolation).

See also: [Photocoupler (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/フォトカプラ)
