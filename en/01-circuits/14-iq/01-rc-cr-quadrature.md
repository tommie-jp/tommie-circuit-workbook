---
book: circuits
chapter: 14
id: 14-1
title: Making 90° with RC-CR — I and Q from One Sine Wave
tier: 100
source: 自作
board: BB
ja: ab13813666cedd59c72d03fcfefbfe513d754713
---

# 14-1 Making 90° with RC-CR — I and Q from One Sine Wave

A pair of **two sine waves 90° apart in phase** is called **I and Q**. I stands for in-phase, and Q for quadrature (90° apart).
Every I/Q circuit in 14-2 to 14-7 starts from these two waves. In this exercise, two resistors and two capacitors alone
make I and Q from one sine wave. The scope of the Analog Discovery 3 (AD3) shows the time waveforms and the XY circle.

The **RC-CR circuit** takes two branches from the signal source.

- **Low-pass side (RC)**: in series through R1, and down to GND through C2. The output **lags** the input
- **High-pass side (CR)**: in series through C1, and down to GND through R2. The output **leads** the input

With the same R and C in both branches (680 Ω and 470 pF), the ratio of the two outputs is:

V<sub>high</sub> / V<sub>low</sub> = jωRC (ω is omega) = j × (f / f<sub>c</sub>), f<sub>c</sub> = 1 / (2πRC (π is pi))

j is the mark that advances the phase by 90°. So **the phase difference is exactly 90° at every frequency**.
What changes with frequency is **only the amplitude ratio f / f<sub>c</sub>**, and the two amplitudes are equal only at f = f<sub>c</sub>.

- f<sub>c</sub> = 1 / (2π × 680 Ω × 470 pF) **= 497.9 kHz**. W1 in this exercise is set to **498 kHz**
- At 498 kHz the low-pass side is at −45° and the high-pass side at +45°, both 0.707 times the input. **The difference is 90° and the amplitudes are equal**
- At 300 kHz the low-pass side is 0.856 times and the high-pass side 0.516 times; at 800 kHz the low-pass side is 0.528 times and the high-pass side 0.849 times.
  The amplitudes differ a lot, but **the phase difference stays 90°** (LTspice also gives 90.0° at all three points, 300 k, 498 k and 800 kHz)

In this exercise, **the high-pass side (+45°) is called I and the low-pass side (−45°) Q**. Q lags I by 90°.
This is the same direction as taking I as cos and Q as sin. The same names are used from 14-2 on.

**A 90° circuit is used at one fixed frequency.** The amplitudes are equal only near f<sub>c</sub>, so
if a signal whose frequency moves (the radio wave you want to receive, RF) goes through this circuit, the amplitudes of I and Q drift apart.
In a receiver, **the local oscillator (LO), whose frequency is fixed, is the one shifted by 90°**. In 14-2 the circuit of this exercise is used as it is for the 90° of the LO.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/circuit/01-rc-cr-quadrature.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RC-CR makes I (high-pass +45°) and Q (low-pass -45°)
parts:
  W1: sine 1,4 1,6 l=$\mathrm{W1}$
  G1: ground 1,6
  R1: resistor 2,4 4,4 680
  C2: capacitor 6,4 6,6 470p
  M2: voltmeter 9,4 9,6 l=$\mathrm{CH2}$
  C1: capacitor 2,2 4,2 470p
  R2: resistor 11,2 11,6 680
  M1: voltmeter 13,2 13,6 l=$\mathrm{CH1}$
wires:
  - 1,2 -- 1,4
  - 1,2 -- 2,2
  - 1,4 -- 2,4
  - 4,4 -- 6,4 -- 9,4
  - 4,2 -- 11,2 -- 13,2
  - 1,6 -- 6,6 -- 9,6 -- 11,6 -- 13,6
notes:
  - text 12,1.5 small center: I (+45°)
  - text 7.5,3.5 small center: Q (-45°)
style:
  pitch: 1.2
```

</details>

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/breadboard/01-rc-cr-quadrature.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 W1 in column 10, Q in column 6, I in column 14
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 2-, 2+, W1, 1+, 1-]
  C2: capacitor/ceramic d3 d6 470p
  R1: resistor b6 b10 680
  C1: capacitor/ceramic c10 c14 470p
  R2: resistor d14 d17 680
wires:
  - AD.GND -- -t1 black
  - AD.2- -- -t2 black
  - a3 -- -t3 black
  - AD.2+ -- a6 blue
  - AD.W1 -- a10 yellow
  - AD.1+ -- a14 orange
  - a17 -- -t17 black
  - AD.1- -- -t16 black
```

</details>

- Plug W1 (yellow) into column 10 in the middle. **It splits left through R1 (b6 to b10) to Q in column 6, and right through C1 (c10 to c14) to I in column 14**.
  This puts the low-pass side of Fig. 1 on the left and the high-pass side on the right
- **Q in column 6**: plug 2+ of CH2 (blue) into a6. C2 (d3 to d6) crosses to column 3, and a black wire from a3 goes down to the top − rail
- **I in column 14**: plug 1+ of CH1 (orange) into a14. R2 (d14 to d17) crosses to column 17, and a black wire from a17 goes down to the top − rail
- GND, 1− and 2− of the AD3 (black) go to the top − rail. The power supply (V+) is not used. The circuit has only passive parts, so no power rail is needed
- 498 kHz is within the range of the breadboard (3 MHz or below). Even so, the stray capacitance between columns (a few pF) affects 470 pF, so
  **cut the part pins short and plug them in close together near the AD3 wires**. If the same capacitance is added to both nodes I and Q, the phase difference stays 90°
  (see "Values to check" below)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1, R2 | resistor (1/4 W, ±5 % or ±1 %) | 680 Ω (blue gray brown) |
| C1, C2 | ceramic capacitor (NP0/C0G) | 470 pF (471), 50 V |
| W1 | signal generator (Wavegen W1 of the AD3, output about 0 Ω) | sine wave 498 kHz, 1 Vpp |
| — | instrument | Scope of the AD3 (CH1 = I, CH2 = Q) |

- Make the two pairs of R and C the same values. If they match, the phase difference is 90° at every frequency (the equation in the overview).
  If they do not, the difference moves away from 90°. For example, if only C1 is 5 % larger, at 498 kHz I is 0.724 times and Q 0.707 times, and the difference is 88.6° (calculated value)
- For an accurate phase difference, use ±1 % metal film resistors and NP0 (C0G) ceramic capacitors, whose value does not move with temperature

## Instrument settings

The instrument is the AD3. Wavegen makes 498 kHz, and the 2 channels of Scope show I and Q at the same time. 498 kHz is within the range of Scope (10 MHz or below).

| Instrument | Setting |
| --- | --- |
| Wavegen W1 | Sine, 498 kHz, amplitude 0.5 V (1 Vpp), offset 0 V |
| Scope (time) | CH1 = 1+ on I (column 14), CH2 = 2+ on Q (column 6). 1− and 2− to GND. Both 200 mV/div, DC coupling. 500 ns/div (2.5 periods). Trigger on the rising edge of CH1 at 0 V |
| Scope (XY) | Set the display to XY, with X = CH1 (I) and Y = CH2 (Q). Both 200 mV/div |
| Measurements | Vpp and Freq of CH1 and CH2, Phase of CH2 (relative to CH1) |

- The output of 0.707 Vpp is 3.5 divisions at 200 mV/div. At 100 mV/div it would spread to 7 divisions at 498 kHz,
  but Q at 300 kHz (0.856 Vpp) would run off the screen. Frequencies are changed and compared, so all three screens use 200 mV/div
- To change to 300 kHz or 800 kHz, change only the frequency of W1. The circuit and the amplitude stay the same

## Instrument screen

Calculated values. At 498 kHz both I and Q are 0.707 times the input (0.707 Vpp). I leads the input by 45°, and Q lags it by 45°.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/01-rc-cr-quadrature-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 498 kHz — Q lags I by 1/4 period, same amplitude
time: 500ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 498kHz 0.707Vpp phase 45deg, range: 200mV/div}
ch2: {wave: sine 498kHz 0.707Vpp phase -45deg, range: 200mV/div}
cursors: [0, 502ns]
measure: [vpp, freq, phase]
```

</details>

- Cursor X1 is where CH1 (I) crosses 0 V going up (the trigger), and X2 is where CH2 (Q) crosses 0 V going up.
  The difference is **0.502 µs = 1/4 of 2.008 µs, the period of 498 kHz**. As an angle, 0.502 ÷ 2.008 × 360° = 90°
- Phase of CH2 in Measurements is **−90°** (negative means lagging). Vpp is 0.707 V for both CH1 and CH2

In XY, two waves of the same size 90° apart draw a **circle** (as in 2-5). With I = cos θ (theta) and Q = sin θ, I² + Q² is constant.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/01-rc-cr-quadrature-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 XY at 498 kHz — equal amplitudes give a circle
view: xy
ch1: {wave: sine 498kHz 0.707Vpp phase 45deg, range: 200mV/div}
ch2: {wave: sine 498kHz 0.707Vpp phase -45deg, range: 200mV/div}
xy: ch1 ch2
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/01-rc-cr-quadrature-3.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 XY at 300 kHz — still 90°, Q larger, tall ellipse
view: xy
ch1: {wave: sine 300kHz 0.516Vpp phase 58.9deg, range: 200mV/div}
ch2: {wave: sine 300kHz 0.856Vpp phase -31.1deg, range: 200mV/div}
xy: ch1 ch2
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/01-rc-cr-quadrature-4.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 6 XY at 800 kHz — still 90°, I larger, wide ellipse
view: xy
ch1: {wave: sine 800kHz 0.849Vpp phase 31.9deg, range: 200mV/div}
ch2: {wave: sine 800kHz 0.528Vpp phase -58.1deg, range: 200mV/div}
xy: ch1 ch2
```

</details>

- The axes of the ellipses in Fig. 5 and Fig. 6 **line up with the vertical and horizontal of the screen** (they are not tilted). When the phase difference is exactly 90°, the ellipse is not tilted.
  When the difference moves away from 90°, the ellipse tilts toward the upper right or upper left. A tilt means the values of R or C do not match between the two pairs
- The ratio of the width to the height of the ellipse is the amplitude ratio f / f<sub>c</sub>. At 300 kHz it is 0.516 : 0.856 (= 0.60), at 800 kHz 0.849 : 0.528 (= 1.61)
- The XY screen does not tell whether the circle turns clockwise or counterclockwise (whether Q lags or leads). Read the sign on the time screen of Fig. 3

## Values to check

Calculated values (LTspice gives the same values). W1 is 1 Vpp, output ≈ 0 Ω.

| What to check | Expected value |
| --- | --- |
| f<sub>c</sub> = 1 / (2πRC) | 497.9 kHz (680 Ω, 470 pF) |
| Vpp of I (CH1) and Q (CH2) at 498 kHz | both 0.707 V (0.707 times the input) |
| Lag of Q at 498 kHz (cursors in Fig. 3) | 0.502 µs (1/4 period), Phase −90° |
| XY at 498 kHz (Fig. 4) | circle (diameter 0.707 V, 3.5 divisions at 200 mV/div) |
| I and Q at 300 kHz | I 0.516 Vpp, Q 0.856 Vpp, Phase −90° (tall ellipse, Fig. 5) |
| I and Q at 800 kHz | I 0.849 Vpp, Q 0.528 Vpp, Phase −90° (wide ellipse, Fig. 6) |
| Change of the phase difference with frequency | none (90° at every frequency). Only the amplitude ratio f / f<sub>c</sub> changes |
| Swap the probes on I and Q | Phase becomes +90° (Q leads). The circle is the same |
| Use a 50 Ω signal generator | I and Q both drop to 0.657 Vpp at 498 kHz. The phase difference stays 90° (calculated value) |
| The same capacitance on I and Q (instrument input, stray capacitance) | with 24 pF on each, I and Q are both 0.689 Vpp at 498 kHz, and the difference stays 90° (calculated value). On one side only, the difference moves |
| Only C1 is 5 % larger | at 498 kHz the difference is 88.6°, I 0.724 Vpp and Q 0.707 Vpp (calculated value). The XY circle becomes a slightly tilted ellipse |

- **90° holds at every frequency**, but **the amplitudes are equal only at f<sub>c</sub>**. This is the first key point
- That is why a receiver shifts the LO, whose frequency is fixed, by 90° (14-2). The 680 Ω and 470 pF of this circuit are used as they are for the 498 kHz LO in 14-2 to 14-4
- The output resistance of the signal source, and a load added **equally** to the two nodes, lower the amplitude but do not change the phase difference.
  The output resistance has no effect because the ratio of the two outputs V<sub>high</sub> / V<sub>low</sub> = jωRC does not depend on the voltage at the point where the two branches split.
  Even with equal loads (10 kΩ each, 24 pF each) the difference stayed 90.0° from 100 kHz to 2 MHz (calculated value)

## Verification with LTspice

The deck is `sim/01-rc-cr-quadrature.cir` (AC analysis. W1 is 0.5 V<sub>p</sub> = 1 Vpp, the resistors and capacitors are ideal).
The calculated values in the text and the LTspice values **all agreed**, so the numbers in the text were not changed.

<details><summary>Results table</summary>

| What was checked | Number in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Vpp of I and Q and phase difference at 498 kHz | 0.707 V, 0.707 V, 90° | 0.7071 V, 0.7071 V, 90.0° | Agrees |
| Vpp of I and Q and phase difference at 300 kHz | 0.516 V, 0.856 V, 90° | 0.516 V, 0.857 V, 90.0° | Agrees |
| Vpp of I and Q and phase difference at 800 kHz | 0.849 V, 0.528 V, 90° | 0.849 V, 0.528 V, 90.0° | Agrees |
| 50 Ω signal generator (498 kHz) | I and Q both 0.657 V, difference 90° | 0.657 V, 0.657 V, 90.0° | Agrees |
| 24 pF each on I and Q (498 kHz) | I and Q both 0.689 V, difference 90° | 0.689 V, 0.689 V, 90.0° | Agrees |
| 10 kΩ each on I and Q (498 kHz) | 0.683 times (the value 14-2 uses) | 0.683 V, 0.683 V, 90.0° | Agrees |
| Only C1 5 % larger (498 kHz) | difference 88.6°, I 0.724 V, Q 0.707 V | 88.6°, 0.724 V, 0.707 V | Agrees |

</details>

- At 300 kHz and 800 kHz too the difference stays 90.0°. With only C1 5 % larger it is 88.75° at 300 kHz and 88.76° at 800 kHz (the text gives only the value at 498 kHz)
- The parts are ideal; these are not measured values

## Sources

Original work. The phases of RC and CR (−45° and +45°) and the ratio jωRC of the two outputs are calculated from the transfer functions of first-order low-pass and high-pass filters.
The numbers were checked by hand calculation and with LTspice.

Reference: [Polyphase filter (Wikipedia)](https://en.wikipedia.org/wiki/Polyphase_filter), [I/Q data (Wikipedia)](https://en.wikipedia.org/wiki/I/Q_data)
