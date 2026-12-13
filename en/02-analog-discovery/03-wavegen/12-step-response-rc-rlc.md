---
book: analog-discovery
chapter: 3
id: 3-12
title: Step response with an arbitrary waveform (RC, RLC)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 49b15fe96e16b727623458862e576fac1cf9701e
---

# 3-12 Step response with an arbitrary waveform (RC, RLC)

Apply a voltage that "rises in one step from 0 V to 1 V" (a step) to a circuit and read on the Scope the shape of the output until it settles (the step response).
A square wave also makes a step, but writing one period yourself with the Wavegen **Custom** function (3-4) lets you choose freely the waiting time before and after the step and **the slope of the step**.
For RC (first order) read the time constant τ (tau); for RLC (second order) read Q from the overshoot and how fast it decays.
Finally, check that raising the step slowly makes the ringing of the RLC smaller.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/12-step-response-rc-rlc.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Driving RC and RLC from the same W1
parts:
  V1: square 1,2 1,6 l=$\mathrm{W1}$
  M1: voltmeter 3,4 3,6 l=$\mathrm{CH1}$
  R1: resistor 5,2 7,2 1k
  C1: capacitor 7,2 7,4 100n
  M2: voltmeter 9,2 9,4 l=$\mathrm{CH2a}$
  R2: resistor 5,6 7,6 100
  L1: inductor 7,6 9,6 10m
  C2: capacitor 9,6 9,8 100n
  M3: voltmeter 11,6 11,8 l=$\mathrm{CH2b}$
  G1: ground 1,8
  G2: ground 9,4
wires:
  - 1,2 -- 5,2
  - 7,2 -- 9,2
  - 3,4 -- 3,2
  - 1,6 -- 1,8 -- 3,8
  - 3,6 -- 3,8 -- 9,8 -- 11,8
  - 7,4 -- 9,4
  - 4,2 -- 4,6 -- 5,6
  - 9,6 -- 11,6
```

</details>

- The top is RC (R1 1 kΩ, C1 100 nF, τ = 100 µs) and the bottom is RLC (R2 100 Ω, L1 10 mH, C2 100 nF). The same W1 output feeds both
- There is only one CH2, so read the RC output (CH2a) and the RLC output (CH2b) by moving the probe. CH1 is W1 itself
- The symbol of V1 is a square wave, but in practice it puts out one Custom period ("Instrument settings" below)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/breadboard/12-step-response-rc-rlc.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 RC on top, RLC below (2+ on the RLC output)
board: half
parts:
  R1: resistor c5 c9 1k
  C1: capacitor d9 d12 100n
  R2: resistor g5 g8 100
  L1: inductor h8 h12 10m
  C2: capacitor g12 g15 100n
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1-, W1, 1+, 2+, 2-]
wires:
  - AD.GND -- -t2 black
  - AD.1- -- -t3 black
  - AD.W1 -- b5 yellow
  - AD.1+ -- a5 orange
  - e5 -- f5 yellow
  - a12 -- -t12 black
  - j15 -- -b15 black
  - -t27 -- -b27 black
  - AD.2+ -- f12 blue
  - AD.2- -- -t20 black
```

</details>

- W1 (yellow) is column 5. R1 (columns 5→9) and C1 (columns 9→12) form the RC, and column 12 of C1 goes to the − rail. The RC output is column 9
- A yellow wire carries column 5 to the lower block, where R2 (columns 5→8), L1 (columns 8→12) and C2 (columns 12→15) form the RLC. Column 15 of C2 goes to the bottom − rail
- The figure shows 2+ (blue) inserted in column 12 (`f12`), the RLC output. To read the RC, move 2+ to column 9 of the upper block (`e9`)
- The top and bottom − rails are joined at column 27

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor | 1 kΩ |
| C1, C2 | Film capacitor | 100 nF |
| R2 | Resistor | 100 Ω |
| L1 | Inductor (axial or radial) | 10 mH. Winding resistance assumed to be 25 Ω (about 10–40 Ω depending on the part. Measure it with a multimeter or 6-3) |
| — | Instrument | Analog Discovery 3 (W1, Scope CH1 and CH2) |

## Instrument settings

One Custom period is 4 ms (Frequency 250 Hz). Write 4000 points (1 µs per point), 0 for the first 2 ms and 1 for the last 2 ms, to a
CSV and load it (3-4). With Amplitude 1 V and Offset 0 V it swings 0 V to 1 V (how the values are normalized is a **rough guide**; check 0 V and 1 V on CH1).
2 ms is 20 times the τ of the RC and well longer than the time the RLC ringing takes to die out, so the step always starts from a settled state.
The second CSV **raises the step in a straight line over 203 µs** (203 points from 0 to 1).

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Custom (the CSV above), Frequency 250 Hz, Amplitude 1 V, Offset 0 V |
| Scope | CH1 and CH2 both DC coupled, Range 200 mV/div, position −4 div (0 V one division above the bottom). Time 50 µs/div, trigger CH1 rising edge 0.5 V, position −4 div (the step one division from the left). Two cursors |

When the step goes in, the RC rises to 63 % in 1 τ, and the RLC overshoots to 1.53 V and then rings down to 1 V (Fig. 3).
CH2a and CH2b were measured in two runs and overlaid in one figure (CH2 and CH3 in Fig. 3).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/12-step-response-rc-rlc-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 RC (CH2) 63 % at 100 µs, RLC (CH3) to 1.53 V
time: 50us/div
trigger: ch1 rising 500mV at -4div
ch1: {wave: = 1V * step(t), range: 200mV/div, position: -4div}
ch2: {wave: ch1 | rc 100us, range: 200mV/div, position: -4div}
ch3: {wave: ch1 | lc 5.033kHz 2.53, range: 200mV/div, position: -4div}
cursors: [100us, 304us]
measure: [vmax]
```

</details>

With the step given a 203 µs slope, the RLC overshoot drops to about 8 % (Fig. 4). 203 µs is one period of the RLC ringing,
and the ringing started during the slope cancels out.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/12-step-response-rc-rlc-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 A 203 µs ramp cuts the RLC peak to 1.08 V
time: 50us/div
trigger: ch1 rising 500mV at -4div
ch1: {wave: "= 1V * clip(t / 203us, 0, 1)", range: 200mV/div, position: -4div}
ch2: {wave: ch1 | lc 5.033kHz 2.53, range: 200mV/div, position: -4div}
measure: [vmax]
```

</details>

## Values to check

Calculated values. The Q of the RLC is assumed to be Q = (1/R)√(L/C) = 316 / 125 = 2.53 with R = 125 Ω, including the 25 Ω winding resistance.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| RC: CH2a 100 µs after the step | 632 mV (1 − e<sup>−1</sup>) | read τ = RC = 100 µs (2-3) |
| RC: time from 10 % → 90 % | 220 µs (= 2.2 τ) | the relation between rise time and τ |
| RLC: first peak (101 µs) | 1.53 V (53 % overshoot) | overshoot = exp(−πζ / √(1 − ζ<sup>2</sup>)), with π (pi) and ζ (zeta) = 1/(2Q) = 0.198 |
| RLC: first trough (203 µs) | 0.72 V | ringing period 203 µs (4.93 kHz). A little lower than f<sub>0</sub> = 1/(2π√(LC)) = 5.03 kHz |
| RLC: second peak (304 µs) | 1.15 V | ratio of the peak overshoots 0.53 / 0.15 = 3.55 times |
| RLC: peak with a 203 µs slope | 1.08 V (8 % overshoot) | matching the slope of the step to the ringing period keeps the ringing small |
| Maximum W1 current | about 3 mA (RLC) | 1/10 of the 30 mA limit of W1 (3-5) |

**Finding Q backward from the peak ratio**: with r the ratio of the peak overshoots, the logarithmic decrement δ (delta) = ln r = 1.27 and Q ≈ π / δ = 2.48.
From the Q you read, R = 316 / Q gives the winding resistance (R − 100 Ω). If Q reads smaller than 2.53, the winding resistance is larger than 25 Ω.

A square wave (Square 250 Hz) gives the same Fig. 3. The reason to use Custom is that you can change **the shape of the step itself**, like the slope of Fig. 4.
The same way, you can make a two-step staircase with a pause in the middle, or a slow rise like the start-up of a motor.

## Verification with LTspice

`sim/12-step-response-rc-rlc.cir` applies a 0 → 1 V step (1 ns rise) and a 203 µs slope to the two circuits of Fig. 1 (transient analysis).
W1 is an ideal voltage source and the 25 Ω winding resistance is an assumption, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| RC: value at 100 µs | 632 mV | 632.1 mV | Match |
| RC: 10 % → 90 % | 220 µs | 219.7 µs | Match |
| RLC: first peak | 1.53 V | 1.531 V | Match |
| RLC: first trough | 0.72 V | 0.718 V | Match |
| RLC: second peak | 1.15 V | 1.150 V | Match |
| RLC: peak with a 203 µs slope | 1.08 V | 1.078 V | Match |
| Maximum W1 current (step) | about 3 mA | 3.05 mA | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen Custom section). The step response of a second-order system and the logarithmic decrement are standard derivations.
See also: [Transient response (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/過渡応答), [RLC circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/RLC回路)
