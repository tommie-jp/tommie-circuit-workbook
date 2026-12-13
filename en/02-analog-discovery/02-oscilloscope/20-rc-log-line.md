---
book: analog-discovery
chapter: 2
id: 2-20
title: Straightening the charge and discharge with log in Math
tier: 200
source: 自作
board: BB
ja: 41b8b074debb389809df9a1394362d4712e5ce6a
---

# 2-20 Straightening the charge and discharge with log in Math

In 2-3 you found τ (tau, the time constant) by reading with the cursors the one point where the charging curve reaches
63.2 %. Reading only one point, a misreading of the final value (100 %) or noise goes straight into the error of τ.
Take the logarithm of the discharge voltage V = V<sub>0</sub> e<sup>−t/τ</sup> and it becomes
**ln(V / V<sub>0</sub>) = −t / τ**, a straight line against time. Apply `Math.log` (natural logarithm) in a Custom Math
of Scope, and the curve turns into a straight line from whose **slope you read τ**. Being straight is itself a check that
"only a first-order RC decides it", and where the line starts to bend you also see the limit of the ADC resolution.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/20-rc-log-line.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RC low-pass discharge (RC of 2-3, W1 0 V and 2 V)
parts:
  M1: voltmeter 1,1 1,3 l=$\mathrm{CH1}$
  W1: square 3,1 3,3 1
  R1: resistor 3,1 5,1 10k
  C1: capacitor 5,1 5,3 100n
  M2: voltmeter 7,1 7,3 l=$\mathrm{CH2}$
  G1: ground 3,3
wires:
  - 1,1 -- 3,1
  - 5,1 -- 7,1
  - 1,3 -- 3,3 -- 5,3 -- 7,3
```

</details>

W1 (a 50 Hz square wave, 0 to 2 V) goes through R1 (10 kΩ) and C1 (100 nF). τ = 10 kΩ × 100 nF = 1.00 ms. The half
period of 10 ms is 10 τ, so just before the falling edge C1 is fully charged to 99.995 % of 2 V. CH1 is W1, and CH2 is across C1.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/20-rc-log-line.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (RC of 2-3, 1+ via yellow to col 5)
board: half
parts:
  R1: resistor c7 c10 10k
  C1: capacitor d10 d15 100n
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, W1, 2+, 1-, GND, 2-]
wires:
  - AD.W1 -- a7 yellow
  - d7 -- d5 yellow
  - AD.GND -- b15 black
  - AD.1+ -- a5 orange
  - AD.1- -- a15 black
  - AD.2+ -- b10 blue
  - AD.2- -- c15 black
```

</details>

The board of 2-3 is used as it is (so that the 1+ and W1 wires do not cross, a yellow wire carries W1 from column 7 to
column 5, where 1+ plugs in). Only the W1 amplitude (0 to 2 V) and frequency (50 Hz) and the Scope Math change. The
amplitude is lowered to 2 V to keep CH2 at 500 mV/div (the fine band where one 14-bit step is 0.336 mV; 2-14) so that
even the small decayed voltage is resolved.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Square, 50 Hz, Amplitude 1 V, Offset 1 V (0 to 2 V) |
| Scope (CH1, CH2) | DC, 500 mV/div, 0 V two divisions from the bottom. Time 500 µs/div, trigger position one division from the left |
| Trigger | CH1, Falling, 1 V (the start of the discharge) |
| Math | Custom. The expression is `Math.log(C2/2)` (C2 is the CH2 voltage, 2 is V<sub>0</sub> = 2 V). No unit, 1/div |
| Averaging | Set Sample Mode to Average and average a few tens of captures, and the end of the straight line extends further (2-14) |

The Custom Math of WaveForms is written the same way as Script (JavaScript): `C1` and `C2` are the voltages of CH1 and
CH2, and `Math.log` is the natural logarithm (from the help that comes with WaveForms). Before the falling edge
(C2 ≈ 2 V) it is 0, and once the discharge starts it goes down.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/20-rc-log-line.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH2 curves, ln(CH2 / 2 V) is a line of slope −1 / τ
time: 500us/div
trigger: ch1 falling 1V at -4div
ch1: {wave: square 50Hz 1V offset 1V phase 180deg, range: 500mV/div, position: -2div}
ch2: {wave: ch1 | rc 1ms, range: 500mV/div, position: -2div}
math: {expr: -t / 1ms * step(t), unit: 1, range: 1/div, position: 3div}
cursors: [500us, 3.5ms]
measure: [vmax, vmin]
```

</details>

Fig. 3 is the ideal shape. The expressions of the scope fence have no logarithm, so the Math line is drawn as −t / τ
(t ≥ 0), ln(CH2 / 2 V) rewritten by calculation (the same line in the ideal case). Between X1 (0.5 ms) and X2 (3.5 ms),
CH2 decreases to one twentieth, 1.21 V → 60.4 mV, while Math goes down in equal steps, −0.50 → −3.50. The slope is
−3.00 / 3.00 ms = −1 / ms, so **τ = 1.00 ms**.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor | 10 kΩ |
| C1 | Capacitor (film; a high-permittivity ceramic changes its capacitance with voltage and bends the line) | 100 nF (104) |
| — | Instrument | AD3 Wavegen (W1) and Scope (1+ = W1, 2+ = C1) |

## Values to check

The values in the table are calculated values (ideal R and C, τ = 1.00 ms).

| Item | Expected value | Calculation and how to read it |
| --- | --- | --- |
| Math at X1 (0.5 ms) | −0.50 | ln(1.21 / 2) = −0.50 |
| Math at X2 (3.5 ms) | −3.50 | ln(0.0604 / 2) = −3.50 |
| slope of Math | −1.00 / ms | (−3.50 − (−0.50)) / 3.00 ms |
| τ | 1.00 ms | −1 / slope. Compare with the 63.2 % reading of 2-3 |
| lower limit where the line stays straight | about 6 τ (CH2 ≈ 5 mV) | here CH2 is about 15 steps of 0.336 mV. At 7 τ (1.8 mV) there are only about 5 steps, and Math breaks into a jagged line |
| when the zero point is off by 1 mV | +0.07 at 5 τ, +0.44 at 7 τ | ln((V + 1 mV) / 2 V) − ln(V / 2 V). The line curls upward and τ reads longer |

How to check:

1. Put X1 and X2 at 0.5 ms and 3.5 ms, and get the slope as the difference of Math ÷ the difference of time. Compare with the τ read with the cursors in 2-3
2. Change V<sub>0</sub> in the expression from 2 to 1.9. The whole line shifts up by +0.05 in parallel, but **the slope (τ) does not change**.
   The logarithm of the discharge is robust against a misreading of the final value. This is the difference from the one-point reading of 2-3
3. Shift the Offset (zero point) of CH2 by a few mV, and only the right end of the line curls up. A bending line is a
   sign of a zero-point offset or of elements other than RC (such as dielectric absorption of C1) at work. The 1 MΩ input
   resistance of Scope is in parallel with C1 and shortens τ to (10 kΩ ∥ 1 MΩ) × 100 nF = 0.990 ms, but this only changes the slope by 1 % and keeps the line straight
4. On the charging side, `Math.log(1-C2/2)` gives the same straight line. Here a misreading of V<sub>0</sub> (2 V) bends the line.
   To read τ from the charge, average the final value over time before putting it into the expression

Points where C2 is 0 or below (where noise swings it negative) have no logarithm, and the line breaks. The disorder to the right of 7 τ is not a fault.

## Verification with LTspice

`sim/20-rc-log-line.cir` passes a 50 Hz, 0 to 2 V square wave through R1 10 kΩ and C1 100 nF (ideal elements, transient
analysis). Values are read from the falling edge of the second period (t = 30 ms).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| C1 just before the falling edge | 99.995 % of 2 V | 1.99991 V | Agrees |
| CH2 / ln at 0.5 ms | 1.21 V / −0.50 | 1.210 V / −0.503 | Agrees |
| CH2 / ln at 3.5 ms | 60.4 mV / −3.50 | 60.41 mV / −3.500 | Agrees |
| τ from the slope of two points | 1.00 ms | 1.0009 ms | Agrees |
| CH2 at 5 τ and 7 τ | 13.5 mV and 1.8 mV | 13.50 mV and 1.835 mV | Agrees |

</details>

## Sources

Original work. How to write a Custom Math and `Math.log` are from the help that comes with WaveForms (the Math Channels section of Oscilloscope, and the Script section).

See also: [Time constant (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/時定数), [RC circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/RC回路)
