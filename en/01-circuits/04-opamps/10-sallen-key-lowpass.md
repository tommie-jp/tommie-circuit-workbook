---
book: circuits
chapter: 4
id: 4-10
title: Active low-pass filter (Sallen-Key)
tier: 100
board: BB
source: 自作
ja: 71b90df56fe13b80f5af0fe7b218e3651fbc093b
---

# 4-10 Active low-pass filter (Sallen-Key)

The RC low-pass filter of 1-5 falls only at −20 dB/decade (1/10 at 10 times the frequency) with one stage.
Use two stages of resistors and capacitors and buffer them with an op amp (take the output with the follower of 4-1), and you can build a low-pass filter
that falls steeply at −40 dB/decade (1/100 at 10 times the frequency). The slope is twice that of a first-order filter (one RC stage),
so it is called a second-order low-pass filter. The **Sallen-Key type**, built with just the feedback of a gain-of-1 follower,
uses the fewest parts. In this exercise you measure the output amplitude while changing the frequency, and check the cutoff frequency and the slope.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/10-sallen-key-lowpass.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Sallen-Key low-pass (gain 1)
parts:
  VP: vsource vp mid 5
  VN: vsource mid vm 5
  G1: ground 2,3
  V1: sine 3,3 3,5 0.1
  G2: ground 3,5
  R1: resistor 3,3 5,3 10k
  R2: resistor 5,3 7,3 10k
  C1: capacitor 5,3 5,1 20n
  C2: capacitor 7,3 7,5 10n
  G3: ground 7,5
  U1: opamp 9,3.21 +up
  OUT: port 12,3.21
points:
  vp: 1,1
  vm: 1,5
  mid: 1,3
wires:
  - mid -- 2,3
  - 7,3 -| U1.+
  - 8,4 |- U1.-
  - 8,4 -- 10,4 -- 10,3.21
  - 5,1 -- 11,1 -- 11,3.21
  - U1.out -- 10,3.21 -- 11,3.21 -- 12,3.21
style:
  grid: on
spice:
  U1: vp=5 vn=-5
```

</details>

- VP and VN on the left are the ±5 V supply for the op amp. They are made with V+ and V− of the AD3 Supplies, as in 4-1
- In Fig. 1, **R1 and R2 are in series (3,3 → 5,3 → 7,3), C2 goes to GND after the second resistor R2**,
  and **C1 feeds back from the first node (5,3) to the output**. This is the skeleton of the Sallen-Key filter.
  The positive feedback returning from the output (low impedance for AC) through C1
  makes a steeper response than two ordinary RC stages
- U1 is a **voltage follower with a gain of 1** (the output connected directly to the − input).
  It does not amplify the signal; its job is to pass the + input (the second-order low-pass made of R1, R2 and C2)
  to the output as it is, at low impedance
- With R1 = R2 = 10 kΩ, C1 = 20 nF and C2 = 10 nF (**C1 twice C2**),
  you get the Butterworth response, the flattest passband, with no peak just before the cutoff frequency.
  Q is a number for the sharpness of the peak around the cutoff frequency, and Butterworth is Q ≈ 0.71.
  The cutoff frequency is **f<sub>c</sub> = 1/(2πR√(C1C2)) (π is pi) ≈ 1.13 kHz**

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/10-sallen-key-lowpass.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building it on the breadboard
# Top rails: +5V (red) and GND (blue). Bottom blue rail: −5V (V−). The bottom red rail is not used
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies ±5V, W1)
    pins: [V+, GND, V-, W1]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [2+, 1+, 1-, 2-]
  U1: dip8 @ e10 LM358
  R1: resistor c22 c26 10k
  R2: resistor j17 j22 10k
  C1: capacitor g22 g28 10n
  C1b: capacitor i22 i28 10n
  C2: capacitor i12 i15 10n
wires:
  - AD3.V+ -- +t1 red
  - AD3.GND -- -t2 black
  - AD3.V- -- -b3 blue
  - AD3.W1 -- a26 yellow
  - SC.1+ -- b26 orange
  - SC.2+ -- j28 green
  - SC.1- -- -t29 black
  - SC.2- -- -t30 black
  - g10 -- g11 green
  - h10 -- h28 green
  - g12 -- g17 orange
  - e22 -- f22 orange
  - f15 -- -t15 black
  - +t10 -- a10 red
  - j13 -- -b13 blue
notes:
  - text below: Top red +5V, top blue GND, bottom blue −5V (V−)
```

</details>

- In Fig. 2, the AD3 Supplies (V+, V−) correspond to VP and VN in Fig. 1, and W1 to V1. The rails are split as in 4-2
  (the bottom blue rail is −5 V, not GND). The current is a few mA, within the rough guide for the USB-powered Supplies (1 W for both rails, 200 mA at 5 V)
- The output (pin 1, column 10) is connected directly to the − input (pin 2, column 11) by `g10 → g11` (follower). The output is also spread to column 28 on the right by `h10 → h28`
- The first node (5,3 in Fig. 1) is **column 22**. It is at the end of R1 (10 kΩ, columns 22 to 26) in the upper block, and the orange wire `e22 → f22` takes it across the gap down to the lower block.
  W1 (yellow) and Scope 1+ (orange) connect to the input side of R1 (column 26)
- R2 (10 kΩ) sits between columns 22 and 17. Column 17 is connected to the + input (pin 3, column 12) by the orange wire `g12 → g17`.
  C2 (10 nF) spans from column 12 of the + input to column 15, which goes to GND through the black wire `f15 → -t15`
- **C1 (20 nF) is two 10 nF capacitors in parallel** (C1 and C1b), placed between column 22 (the first node) and column 28 (the output)
- Scope 2+ (green) goes to column 28, the output (`j28`). 1− and 2− (black) go to the top blue rail (GND). Pin 8 (column 10) goes to +5 V through `+t10 → a10`, and pin 4 (column 13) to −5 V through `j13 → -b13`

## Instrument settings

Use the Analog Discovery 3 (AD3) Scope as the oscilloscope. This exercise reads the amplitude of a sine wave around 1 kHz, far lower than 10 MHz
(to draw the curve of gain against frequency, use Network with the same wiring).
W1 is a sine wave (amplitude 0.1 V) at the cutoff frequency f<sub>c</sub> ≈ 1.13 kHz. Put Scope CH1 on the input (column 26) and CH2 on the output (column 28).

| Setting | Value |
| --- | --- |
| Wavegen W1 | Sine, 1.13 kHz, amplitude 0.1 V, offset 0 V |
| Scope CH1 (input, column 26) | DC, 50 mV/div |
| Scope CH2 (output, column 28) | DC, 50 mV/div |
| Time | 200 µs/div (about two periods of 1.13 kHz) |
| Trigger | CH1, rising edge, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/scope/10-sallen-key-lowpass.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 1.13 kHz CH2 is 0.707 × CH1, lagging 90°
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.13kHz 0.1V, range: 50mV/div}
ch2: {wave: sine 1.13kHz 0.0707V phase -90deg, range: 50mV/div}
cursors: [221us, 442us]
measure: [vpp, freq]
```

</details>

In Fig. 3, CH1 is 0.2 Vpp (4 divisions) and CH2 0.141 Vpp (about 2.8 divisions). At f<sub>c</sub> the amplitude becomes 1/√2, and a Butterworth (Q ≈ 0.71) second-order low-pass filter lags by 90° in phase
(a quarter of the 885 µs period, about 221 µs). With the cursors on the input peak (X1, 221 µs) and the output peak (X2, 442 µs), CH1 reads 100 mV and CH2 70.7 mV (0.707 times the input), and the 221 µs shift between the peaks corresponds to 90° of phase.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp (voltage follower) | LM358 |
| R1, R2 | Resistors (second-order low-pass, set the frequency) | 10 kΩ each |
| C1 | Ceramic capacitor (positive feedback, twice C2) | 20 nF (two 10 nF in parallel, C1 and C1b in the breadboard figure; 20 nF is often not sold in shops) |
| C2 | Ceramic capacitor (second-order low-pass) | 10 nF |
| — | Signal source | amplitude 0.1 V, frequency swept |
| — | Power supply | ±5 V (AD3 Supplies; V+ = +5 V, V− = −5 V) |
| — | Instrument | AD3 W1 (signal source) and Scope 1+/2+ (input and output) |

## Values to check

As in 1-5, either draw the ratio of output to input against frequency with the network analyzer of the Analog Discovery (Network),
or read the amplitude on the oscilloscope while changing the frequency of W1. The values in the table are calculated. f<sub>c</sub> = 1/(2πR√(C1C2)), Q = √(C1C2)/(2C2) ≈ 0.71 (Butterworth).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Cutoff frequency (f<sub>c</sub>, seen in 1-5) | about 1.13 kHz | 1/(2π×10 kΩ×√(20n×10n)) |
| Output amplitude at the cutoff frequency | about 0.071 V (0.1 V × 0.707) | Even for a second-order filter, the cutoff point is −3 dB (amplitude 1/√2) |
| Attenuation at 10 times the cutoff frequency (about 11.3 kHz) | about −40 dB (amplitude 1/100, about 0.001 V) | Second order (−40 dB/decade), twice the slope of the first-order RC of 1-5 (−20 dB/decade) |
| Output at 1/10 of the cutoff frequency (about 113 Hz) | nearly 0.1 V (no attenuation) | In the passband it is a follower, so the gain stays 1 |

Simply connecting two RC low-pass filters of 1-5 in series does not give the calculated response, because the second stage
loads the first (a buffer is needed). The advantage of the Sallen-Key filter is that **positive feedback lifts Q, so one buffer
gives the steepness of a second-order filter**.

## Verification with LTspice

`sim/10-sallen-key-lowpass.cir` reads the frequency response of Fig. 1 (AC analysis, 10 Hz–100 kHz).
The op amp is a simple one-pole model (GBW 1 MHz). It is an **assumption** modeled on the LM358, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Cutoff frequency f<sub>c</sub> (−3 dB) | about 1.13 kHz | 1.125 kHz | Match |
| Gain at f<sub>c</sub> | 0.707 (−3 dB) | −3.05 dB (1.13 kHz) | Match |
| Attenuation at 11.3 kHz | about −40 dB | −40.1 dB | Match |
| Gain at 113 Hz | nearly 1 | 0.000 dB | Match |
| Peak in the passband | no peak (Butterworth) | maximum 0 dB (no peak) | Match |

</details>

## Sources

Original work.

See also: [Sallen–Key topology (Wikipedia)](https://en.wikipedia.org/wiki/Sallen%E2%80%93Key_topology), [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf)
