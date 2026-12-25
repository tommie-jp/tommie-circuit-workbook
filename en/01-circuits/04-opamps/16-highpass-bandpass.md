---
book: circuits
chapter: 4
id: 4-16
title: High-pass and band-pass
tier: 200
source: 自作
ja: dad0e55c297bbe90a97cbdb84c188c6b92052f69
---

# 4-16 High-pass and band-pass

Swap the resistors and capacitors of the Sallen-Key low-pass of 4-10 and it becomes a **high-pass**. It is a second-order
high-pass that cuts low frequencies at −40 dB/decade and passes high ones, used to remove wind noise from a microphone or power
supply hum (50 Hz / 60 Hz). Follow the high-pass with a low-pass and you get a **band-pass** that passes only the band between them.

In this exercise you cascade a high-pass with a cutoff frequency of about 300 Hz and a low-pass of about 3 kHz, using the two op amps of an LM358,
to make a passband close to the telephone voice band (300 Hz–3.4 kHz). Check that 1 kHz passes unchanged and that 100 Hz and 10 kHz fall to about 1/10.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/16-highpass-bandpass.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Sallen-Key high-pass (U1) cascaded with low-pass (U2)
parts:
  VP: vsource vp mid 5
  VN: vsource mid vm 5
  G1: ground 3,9.5
  W1: sine 2,4 2,6 1 l=$\mathrm{W1}$
  GW: ground 2,6
  C1: capacitor 3,4 5,4 47n
  C2: capacitor 5,4 7,4 47n
  R2: resistor 7,4 7,6 16k
  GR2: ground 7,6
  R1: resistor 5,2 11,2 8.2k
  U1: opamp 9,4.38 +up
  R3: resistor 12,4.38 14,4.38 16k
  R4: resistor 14,4.38 16,4.38 16k
  C4: capacitor 16,4.38 16,6.4 2.2n
  GC4: ground 16,6.4
  C3: capacitor 14,2.6 21,2.6 4.7n
  U2: opamp 19,4.76 +up
  OUT: port 23,4.76 out
points:
  vp: 2,8
  vm: 2,11
  mid: 2,9.5
wires:
  - mid -- 3,9.5
  - 2,4 -- 3,4
  - 7,4 -| U1.+
  - 5,4 -- 5,2
  - 11,2 -- 11,4.38
  - U1.out -- 11,4.38 -- 12,4.38
  - 8,5.6 |- U1.-
  - 8,5.6 -- 11,5.6 -- 11,4.38
  - 14,4.38 -- 14,2.6
  - 16,4.38 -| U2.+
  - 21,2.6 -- 21,4.76
  - U2.out -- 21,4.76 -- 23,4.76
  - 18,6 |- U2.-
  - 18,6 -- 21,6 -- 21,4.76
style:
  grid: on
  pitch: 1.2
spice:
  U1: vp=5 vn=-5
  U2: vp=5 vn=-5
```

</details>

- VP and VN at the lower left are the ±5 V supply. They are made with V+ and V− of the AD3 Supplies, as in 4-1
- **U1 is the high-pass.** It is the low-pass of 4-10 with R and C swapped: the input passes through C1 and C2 (47 nF) in series, R2 (16 kΩ) goes to GND,
  and R1 (8.2 kΩ) feeds back from the node between C1 and C2 to the output. Making R2 about twice R1 gives a Butterworth response with a flat passband (Q ≈ 0.7).
  **f<sub>L</sub> = 1 / (2π (π is pi) × 47 nF × √(8.2 kΩ × 16 kΩ)) ≈ 296 Hz**
- **U2 is the low-pass**, the same form as 4-10: R3 = R4 = 16 kΩ, C3 (feedback) = 4.7 nF, C4 (to GND) = 2.2 nF. C3 is about twice C4 to come close to Butterworth
  (the same ratio as the 20 nF and 10 nF of 4-10; 4.7 nF and 2.2 nF are E12 values). **f<sub>H</sub> = 1 / (2π × 16 kΩ × √(4.7 nF × 2.2 nF)) ≈ 3.09 kHz**
- U1 and U2 both have follower outputs and drive the next stage from a low impedance. So joining the two stages does not spoil either response (the point at the end of 4-10)
- The center of the passband is the geometric mean of the two cutoff frequencies, √(296 × 3090) ≈ 960 Hz, and the gain there is 1 (0 dB). Both sides fall at −40 dB/decade

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/16-highpass-bandpass.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (high-pass on top, low-pass below)
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies 5V, W1, Scope 1)
    pins: [V+, GND, W1, 1+, 1-]
  SC:
    type: device
    at: bottom
    label: AD3 (Supplies −5V, Scope 2)
    pins: [2+, V-, 2-]
  U1: dip8 @ e14 LM358
  C1: capacitor b26 b22 47n
  C2: capacitor c22 c17 47n cap=above:1,0
  R2: resistor a17 -t17 16k
  R1: resistor d22 d15 8.2k cap=right
  R3: resistor g18 g23 16k cap=right
  R4: resistor h23 h16 16k cap=right
  C3: capacitor i23 i14 4.7n
  C4: capacitor j16 -b16 2.2n
wires:
  - AD3.V+ -- +t2 red
  - AD3.GND -- -t3 black
  - AD3.W1 -- a26 yellow
  - AD3.1+ -- a27 yellow
  - c26 -- c27 yellow
  - AD3.1- -- -t29 black
  - -t1 -- -b1 black
  - a14 -- +t14 red
  - c15 -- c16 white
  - b15 -- b18 orange
  - e18 -- f18 orange
  - g14 -- g15 white
  - SC.V- -- j17 blue
  - SC.2+ -- j14 green
  - SC.2- -- -b28 black
notes:
  - text below: Red rail +5V, blue rails GND (top and bottom). −5V goes from AD3 V− straight to pin 4
```

</details>

- The top and bottom blue rails are both GND (joined by a black wire in column 1). +5 V is only on the top red rail. **−5 V is not put on a rail: it goes from AD3 V− (blue) straight to pin 4 (column 17).**
  Both stages have a part that goes to GND (R2 and C4), so GND is on both the top and bottom rails. The current is a few mA, within the rough guide for the USB-powered Supplies (1 W for the two rails, 200 mA at 5 V)
- The LM358 spans columns 14 to 17. **The circuit on the upper-block side (pin 5–7) is U1 (high-pass) and the lower-block side (pin 1–3) is U2 (low-pass).** pin 8 (column 14) gets +5 V through `a14 → +t14`
- **High-pass (top)**: W1 (yellow) goes to column 26. C1 (row b) goes to column 22 (the node between C1 and C2), and C2 (row c) to the + input (pin 5, column 17). R2 goes from column 17 to the top blue rail (GND),
  and R1 (row d) sits between column 22 and the output (pin 7, column 15). White `c15 → c16` returns the output to the − input (pin 6) (follower)
- **Between the stages**: the high-pass output (column 15) goes out to column 18 by orange `b15 → b18`, and down to the lower block by `e18 → f18`
- **Low-pass (bottom)**: R3 (row g) goes from column 18 to column 23 (the node between R3 and R4), and R4 (row h) to the + input (pin 3, column 16). C4 goes from column 16 to the bottom blue rail (GND),
  and C3 (row i) sits between column 23 and the output (pin 1, column 14). White `g14 → g15` returns the output to the − input (pin 2)
- Scope 1+ goes to column 27 and watches W1 through the short yellow wire `c26 → c27`. 2+ (green) goes to the output, column 14 (`j14`). 2− goes to the bottom blue rail (GND)

## Instrument settings

Use the Scope of the Analog Discovery 3 (AD3) as the oscilloscope. This exercise reads the amplitude and phase of 100 Hz–10 kHz sine waves, far lower than 10 MHz
(draw the gain curve over frequency with Network, keeping the same wiring, as in 4-10). The figure below is with W1 at 100 Hz, where the high-pass is working.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Sine, 100 Hz (also change to 1 kHz and 10 kHz), amplitude 1 V, offset 0 V |
| Scope CH1 (input, column 27) | DC, 500 mV/div |
| Scope CH2 (output, column 14) | DC, 50 mV/div |
| Time | 2 ms/div (two periods of 100 Hz) |
| Trigger | CH1, rising edge, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/scope/16-highpass-bandpass.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 100 Hz in, CH2 out is 0.11x and leads by 149°
time: 2ms/div
trigger: ch1 rising 0V
ch1: {wave: sine 100Hz 1V, range: 500mV/div}
ch2: {wave: sine 100Hz 0.113V phase 149deg, range: 50mV/div}
cursors: [-1.64ms, 2.5ms]
measure: [vpp, freq, phase]
```

</details>

In Fig. 3, CH1 is 2 Vpp (4 divisions) and CH2 is 0.23 Vpp (about 4.5 divisions). The scales differ by 10 times, so they look about the same height, but the amplitude is about 1/9.
Cursor X2 (2.5 ms) is on a CH1 peak and X1 (−1.64 ms) on a CH2 peak. The CH2 peak comes 149° (4.14 ms) earlier than the CH1 peak. A second-order high-pass
leads by up to 180° at low frequencies and by 90° at the cutoff frequency.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1, U2 | Op amps (the two in one LM358) | LM358 |
| C1, C2 | Film capacitors (high-pass) | 47 nF each |
| R1 | Resistor (high-pass feedback) | 8.2 kΩ |
| R2 | Resistor (high-pass, GND side; about twice R1) | 16 kΩ |
| R3, R4 | Resistors (low-pass) | 16 kΩ each |
| C3 | Ceramic capacitor (low-pass feedback; about twice C4) | 4.7 nF |
| C4 | Ceramic capacitor (low-pass, GND side) | 2.2 nF |
| — | Signal source | sine wave, amplitude 1 V, frequency varied |
| — | Power supply | ±5 V (AD3 Supplies; V+ = +5 V, V− = −5 V) |
| — | Instrument | AD3 W1 (signal source) and Scope 1+/2+ (input and output). Network can measure it too |

## Values to check

Read the output amplitude while changing the W1 frequency, or sweep 10 Hz–100 kHz with Network. The values in the table are calculated (the same as the LTspice readings).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| gain at 1 kHz | about 1.0 (0 dB) | the middle of the passband passes unchanged |
| −3 dB frequency, low side | about 300 Hz | f<sub>L</sub> of the high-pass (296 Hz) |
| −3 dB frequency, high side | about 3.2 kHz | f<sub>H</sub> of the low-pass (3.09 kHz), with a little effect of the high-pass added |
| gain and phase at 100 Hz | 0.11 (−19 dB), leading by 149° | 1/3 of f<sub>L</sub>. Second order, so about (1/3)² ≈ 1/9 |
| gain at 30 Hz | 0.010 (−40 dB) | 1/100 at 1/10 of f<sub>L</sub>. −40 dB/decade |
| gain at 10 kHz | 0.095 (−20 dB) | about 3 times f<sub>H</sub>. The low-pass side is second order too |

To pass only one narrow band (Q of 5 or 10), a multiple-feedback (MFB) band-pass built with one op amp needs fewer parts than
a high-pass and low-pass in a row. Here the cascade is used because it sets the two cutoff frequencies separately.

## Verification with LTspice

`sim/16-highpass-bandpass.cir` reads the frequency response of Fig. 1 (AC analysis, 10 Hz–100 kHz).
The op amp is a simple one-pole model (GBW 1 MHz). It is an **assumption** modeled on the LM358, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| gain at 1 kHz | about 1.0 | 0.995 (maximum 0.996; no peak) | Match |
| −3 dB, low side | about 300 Hz | 299 Hz | Match |
| −3 dB, high side | about 3.2 kHz | 3.19 kHz | Match |
| gain of the high-pass alone at 296 Hz | 0.707 | 0.699 | Match |
| gain and phase at 100 Hz | 0.11, 149° | 0.113, 148.8° | Match |
| gain at 30 Hz | 0.010 | 0.0103 | Match |
| gain at 10 kHz | 0.095 | 0.0954 | Match |

</details>

## Sources

Original work.

See also: [Sallen–Key topology (Wikipedia)](https://en.wikipedia.org/wiki/Sallen%E2%80%93Key_topology), [Band-pass filter (Wikipedia)](https://en.wikipedia.org/wiki/Band-pass_filter), [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf)
