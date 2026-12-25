---
book: analog-discovery
chapter: 2
id: 2-17
title: Schmitt trigger hysteresis in XY
tier: 200
source: 自作
board: BB
ja: 28862546deb58102bfde3497482d29aa7ba4314f
---

# 2-17 Schmitt trigger hysteresis in XY

A Schmitt trigger switches at a different voltage (threshold) when the input rises than when it falls. On the time
screen you read the two thresholds separately with two cursors, but in the XY view of 2-5 and 2-13 (horizontal = input,
vertical = output) **the input-output relation itself** appears as one square loop. The left and right vertical sides of
the loop are the two thresholds, and the horizontal width is the hysteresis width. In 4-8 of the circuit book you covered
a CdS cell by hand and checked once at a time. Here the Wavegen triangle wave sweeps the input back and forth many times,
and you also check that the same loop is drawn over itself without losing its shape.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/17-schmitt-xy.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Non-inverting Schmitt trigger (LM358, +-5 V supply)
parts:
  W1: triangle 1,3 1,6 1.5
  M1: voltmeter 3,3 3,6 l=$\mathrm{CH1}$
  R1: resistor 3,3 6,3 10k
  R2: resistor 6,1.5 10,1.5 47k
  U1: opamp 8,3.5 +up LM358
  M2: voltmeter 12,3.5 12,6 l=$\mathrm{CH2}$
  G1: ground 1,6
wires:
  - 1,3 -- 3,3
  - 6,1.5 -- 6,3
  - 6,3 |- U1.+
  - U1.out -- 10,3.5 -- 12,3.5
  - 10,1.5 -- 10,3.5
  - U1.- -| 6,6
  - 1,6 -- 3,6 -- 6,6 -- 12,6
style:
  grid: on
spice:
  U1: vp=5 vn=-5
```

</details>

- W1 (triangle wave, amplitude 1.5 V, 100 Hz) → R1 (10 kΩ) → + input. R2 (47 kΩ) applies positive feedback from the
  output to the + input. The − input is at GND
- The voltage of the non-inverting input (+ input) is the input V<sub>in</sub> and the output V<sub>out</sub> divided by
  R1 and R2: (V<sub>in</sub>·R2 + V<sub>out</sub>·R1) / (R1 + R2). The output flips where this crosses 0 V.
  The input at which it crosses is **V<sub>in</sub> = −V<sub>out</sub>·R1 / R2**, a different value depending on whether the output is Low or High
- While the output is Low (−4.98 V), the input must rise to +4.98 × 10 / 47 = **+1.06 V** before the output jumps High.
  While it is High (+3.5 V), the input must fall to −3.5 × 10 / 47 = **−0.74 V** before it returns Low
- The two thresholds are not symmetric about 0 V because the LM358 output swings only 3.5 V upward but nearly to −5 V
  downward. The left-right offset of the loop shows the asymmetry of the output stage as it is
- The power supply is ±5 V from the AD3 Supplies (V+, V−). Fig. 1 does not draw the op amp's supply pins

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/17-schmitt-xy.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (2nd half of the LM358)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V-, V+, GND, 1-, 2-, 2+, W1, 1+]
  U1: dip8 @ e12 LM358
  R2: resistor b13 b15 47k
  R1: resistor d15 d20 10k
wires:
  - AD.V- -- -b3 blue
  - AD.V+ -- +t6 red
  - AD.GND -- -t8 black
  - AD.1- -- -t10 black
  - AD.2- -- -t11 black
  - +t12 -- a12 red
  - a14 -- -t14 black
  - j15 -- -b15 blue
  - AD.2+ -- a13 blue
  - AD.W1 -- a20 yellow
  - e20 -- e23 yellow
  - AD.1+ -- a23 orange
```

</details>

- The top red rail is +5 V (V+), the top blue rail is GND and **the bottom blue rail is −5 V (V−)**. The blue V− wire runs down the left edge of the board
- The LM358 uses its second half (pins 5, 6, 7). They sit in the same top row as supply pin 8 (V+), so the − input
  (pin 6, column 14) drops to the top GND rail with one wire from `a14`. Pin 4 (V−, column 15) goes from `j15` to the bottom blue rail
- R2 (47 kΩ) sits between the output (pin 7, column 13) and the + input (pin 5, column 15). R1 (10 kΩ) goes from column 15 of the + input to column 20.
  W1 (yellow) goes into column 20, and a yellow wire carries it to column 23, where 1+ (orange) plugs in (so that two wires do not come down into one column from above)
- 2+ (blue) is on column 13 of the output (`a13`). 1− and 2− go to the top GND rail
- The unused first half (pins 1, 2, 3) is left open. The current is a few mA, well within the rough guide for the USB-powered Supplies (1 W for the two rails, 200 mA at 5 V)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = +5 V, V− = −5 V, Master Enable |
| Wavegen (W1) | Triangle, 100 Hz, Amplitude 1.5 V, Offset 0 V |
| Scope (CH1, CH2) | DC. CH1 = 500 mV/div, CH2 = 2 V/div. Time 1 ms/div |
| Trigger | CH2, Rising, 0 V (where the output jumps from Low to High) |
| Display | First read the two thresholds with cursors on the time screen (Fig. 3), then switch to **XY** (X = CH1, Y = CH2) (Fig. 4) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/17-schmitt-xy-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Time screen - switches at +1.06 V up, −0.74 V down
time: 1ms/div
trigger: ch2 rising 0V
ch1: {wave: triangle 100Hz 1.5V phase 153.6deg, range: 500mV/div}
ch2: {wave: pulse 100Hz 4.24V offset -0.74V duty 44.75%, range: 2V/div}
cursors: [0, 4.475ms]
measure: [vmax, vmin, duty]
```

</details>

Fig. 3 is the ideal shape (the output is taken to jump instantly). X1 (the trigger point) is the moment the output jumps
High, and CH1 there is the rising threshold, +1.06 V. X2 is the moment the output returns Low, and CH1 there is the
falling threshold, −0.74 V. The cursor sits on the jump, so the CH2 reading is a value halfway. Look at the CH1 reading.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/17-schmitt-xy-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 XY screen, CH1 (in) by CH2 (out), a square loop
view: xy
ch1: {wave: triangle 100Hz 1.5V, range: 500mV/div}
ch2: {wave: pulse 100Hz 4.24V offset -0.74V duty 44.75% | delay 4.266ms, range: 2V/div}
xy: ch1 ch2
```

</details>

Fig. 4 shows the same two traces as Fig. 3 in XY. While the input rises, the point moves right along the bottom side
(−4.98 V) and jumps to the top side (+3.5 V) at +1.06 V. While the input falls, it moves back left along the top side and
drops to the bottom side at −0.74 V. **The distance between the right and left vertical sides (1.80 V) is the hysteresis
width.** On the real circuit the input moves a little during the jump, so the vertical sides lean very slightly (about
28 µs at the LM358 slew rate of 0.3 V/µs, during which the input moves 0.017 V).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp (second of two in the package) | LM358 |
| R1 | Resistor (input) | 10 kΩ |
| R2 | Resistor (positive feedback, sets the thresholds) | 47 kΩ |
| — | Power supply | ±5 V (AD3 Supplies) |
| — | Instrument | AD3 Wavegen (W1) and Scope (1+ = input, 2+ = output) |

## Values to check

The values in the table are calculated values. The output is taken as High = V+ − 1.5 V = +3.5 V and
Low = V− + 0.02 V = −4.98 V (the output swing in the LM358 datasheet: 1.5 V from V+ on the positive side and at most
20 mV from V− on the negative side; an **assumption**). While Low, the output sinks 60 to 90 µA through R2. The datasheet
gives a minimum sink current of 12 µA at 0.2 V from V−, so the real Low can come out shallower than −4.98 V (down to
around −4.5 V; a rough guide). In that case read the bottom side of Fig. 4 (Vmin of CH2), recalculate the rising
threshold as −V<sub>min</sub> × 10 / 47 and compare it with the position of the right vertical side.

| Item | Expected value | Calculation and how to read it |
| --- | --- | --- |
| rising threshold (output Low → High) | +1.06 V | 4.98 × 10 / 47. CH1 at X1 in Fig. 3, the right vertical side in Fig. 4 |
| falling threshold (output High → Low) | −0.74 V | −3.5 × 10 / 47. CH1 at X2 in Fig. 3, the left vertical side in Fig. 4 |
| hysteresis width | 1.80 V | 1.06 − (−0.74) = (3.5 + 4.98) × 10 / 47 |
| output High / Low | +3.5 V / −4.98 V | the top and bottom sides of Fig. 4 (Vmax / Vmin of CH2) |
| time the output is High | 4.48 ms (Duty 44.8 %) | the triangle wave moves at 0.6 V/ms. The sum of the rise from +1.06 V to the peak of 1.5 V (0.44 / 0.6 = 0.73 ms) and the fall from the peak to −0.74 V (2.24 / 0.6 = 3.74 ms). ΔX (delta X) of the cursors in Fig. 3 |
| swing of the + input | −2.11 to +1.85 V | minimum and maximum of (V<sub>in</sub>·47 + V<sub>out</sub>·10) / 57. Within the LM358 input range (V− to V+ − 1.5 V) |

How to check:

1. On the time screen, lower the W1 amplitude to 1.0 V. It does not reach the rising threshold (+1.06 V), so the output
   stays Low and does not move. This shows that **a Schmitt trigger does not respond to an input whose amplitude does not cross the threshold**
2. Set the amplitude back to 1.5 V and switch to XY. Check that the loop is square and lies in the same place from the second sweep on
3. Replace R2 with 100 kΩ and the thresholds shrink to +0.50 V / −0.35 V (width 0.85 V). The larger R2, the weaker the
   positive feedback, and the loop narrows toward a comparator without feedback (width 0)

If the loop is a slanted parallelogram rather than a square, the triangle wave is too fast and the output jump cannot
keep up with the change of the input. Lowering the frequency to 10 Hz makes the vertical sides stand up.

## Verification with LTspice

`sim/17-schmitt-xy.cir` runs Fig. 1 as a transient analysis. The op amp is the same one-pole general-purpose model as in
4-8 of the circuit book, an **assumed** model (not measured) with the output swing (+3.5 V / −4.98 V) and the slew rate of
0.3 V/µs matched to the LM358. The thresholds were read as the input voltage at the moment the output crosses 0 V.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| rising threshold | +1.06 V | +1.071 V | Agrees (read at 0 V in the middle of the jump, so larger by the 0.011 V the input moved on) |
| falling threshold | −0.74 V | −0.753 V | Agrees (same reason) |
| output High / Low | +3.5 V / −4.98 V | +3.50 V / −4.98 V | Agrees (the values given to the model) |
| time the output is High | 4.48 ms | 4.47 ms (18.756 − 14.285 ms) | Agrees |
| output jump (−3 V → +2.5 V) | 8.5 V in about 28 µs (slew rate) | 5.5 V in 18.3 µs | Agrees (0.30 V/µs) |

</details>

## Sources

Original work. The circuit is the Schmitt trigger of 4-8 of the circuit book, rebuilt in the non-inverting form with a
triangle-wave input. The output swing and slew rate of the LM358 are from the
[TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf).

See also: [Schmitt trigger (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/シュミットトリガ)
