---
book: analog-discovery
chapter: 2
id: 2-22
title: Pulling out a buried signal with the lock-in amplifier channel
tier: 200
source: 自作
board: BB
device: AD3
ja: 0535cbaf6f9dbfaddea485f2cc078f20b6b7c718
---

# 2-22 Pulling out a buried signal with the lock-in amplifier channel

Multiply a small signal of known frequency by a sine of the same frequency (the reference) and average, and the
components at other frequencies are smoothed to 0, leaving only the size of that signal as DC. This is a **lock-in
amplifier**, and the AD3 Scope has a LockIn channel as one kind of Math (it makes the reference sine, multiplies the input
by an in-phase and a 90°-shifted copy, and passes the results through a low-pass filter; from the help that comes with
WaveForms). A 1 kHz signal of about 1 mV is overlaid with interference 10 times larger (3.7 kHz), and the 1 mV is read out
of a screen where only the interference is visible.

**Alternative on the AD2**: The LockIn channel starts with the AD3. On the AD2, make CH1 × CH2 with `×` of Simple in
Math and read Average in Measurements over a window that is an integer multiple of 10 ms (step 5 of the procedure below),
and you get a value on the same principle (the in-phase component only).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/22-lockin.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 1 mV at 1 kHz (W1 / 1000) under 10 mV from W2
parts:
  M1: voltmeter 1,2 1,6 l=$\mathrm{CH1}$
  W1: sine 3,2 3,6 1
  R1: resistor 3,2 6,2 100k
  R3: resistor 6,3 6,6 100
  M2: voltmeter 8,3 8,6 l=$\mathrm{CH2}$
  R2: resistor 12,2 9,2 10k
  W2: sine 12,2 12,6 1
  G1: ground 3,6
wires:
  - 1,2 -- 3,2
  - 6,2 -- 6,3
  - 6,2 -- 8,2 -- 9,2
  - 8,2 -- 8,3
  - 1,6 -- 3,6 -- 6,6 -- 8,6 -- 12,6
```

</details>

- W1 (1 kHz, amplitude 1 V) is divided by about 1/1000 by R1 (100 kΩ) and R3 (100 Ω) into a "signal to measure" of about 1 mV
- W2 (3.7 kHz, amplitude 1 V) enters the same point through R2 (10 kΩ). R3 makes it about 1/100, an interference of about 10 mV
- Seen from the mixed point (CH2), 1 kHz is 0.989 mV and 3.7 kHz is 9.89 mV (amplitude). The interference is 10 times (20 dB) larger
- CH1 is W1 itself. It is used as the lock-in reference (with Reference set to Source, it picks up the frequency and phase from CH1)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/22-lockin.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (1/1000 by 100 kΩ and 100 Ω)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, W1, 2+, W2, GND, 1-, 2-]
  R1: resistor c5 c10 100k
  R2: resistor d17 d10 10k
  R3: resistor b10 b13 100
wires:
  - AD.1+ -- a3 orange
  - b3 -- b5 yellow
  - AD.W1 -- a5 yellow
  - AD.2+ -- a10 blue
  - a13 -- -t13 black
  - AD.W2 -- a17 green
  - AD.GND -- -t20 black
  - AD.1- -- -t22 black
  - AD.2- -- -t24 black
```

</details>

- R1 (100 kΩ) goes from column 5 of W1 to column 10, the mixing point, R2 (10 kΩ) from column 17 of W2 to column 10, and R3 (100 Ω) from column 10 to column 13, which is taken to the top − rail (GND)
- 2+ (blue) is on column 10. 1+ (orange) goes into column 3 and is connected to column 5 of W1 by a yellow wire
- You are looking at 1 mV, so keep the CH2 wires (2+ and 2−) short and close together, and away from the W2 wire. Run alongside the W2 wire, the capacitance between the wires adds interference

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, 1 kHz, Amplitude 1 V |
| Wavegen (W2) | Sine, 3.7 kHz, Amplitude 1 V |
| Scope (CH1) | DC, 500 mV/div. Trigger CH1, Rising, 0 V |
| Scope (CH2) | DC, 5 mV/div |
| Time | 500 µs/div for Fig. 3. 20 ms/div when reading the lock-in value (reason below) |
| Math (LockIn) | Input: CH2, Reference: Source (CH1), Filter: Butterworth low-pass (Cutoff about 16 Hz, second order), Gain ×1, Output: Amplitude (R) |

Amplitude (R) of the LockIn Output puts out the **RMS value** of the component of the input at the same frequency as the
reference (help). Real (X, in phase), Imag (Y, 90° shifted) and Phase (Θ (theta)) can also be chosen. The value moves until
the filter settles (about 40 ms for second order at 16 Hz), so make the capture time 200 ms (20 ms/div) and read the right half (rough guide).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/22-lockin.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH2 is all 3.7 kHz, the lock-in (red) gives 0.699 mV
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: = 0.989mV * sin(2 * pi * 1kHz * t) + 9.89mV * sin(2 * pi * 3.7kHz * t), range: 5mV/div}
math: {expr: 0.699mV + 0 * ch1, range: 200uV/div, position: -3div}
measure: [vpp, avg]
```

</details>

Fig. 3 is the ideal shape. CH2 is mostly the 3.7 kHz interference, and the 1 mV at 1 kHz shows only as a small distortion
of the shape (Vpp of CH2 21.8 mV). The red line (in the Math slot in the fence) is the lock-in output, drawn as a constant
line at the ideal value after settling, 0.699 mV (= 0.989 mV / √2).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (upper side of the signal divider) | 100 kΩ |
| R3 | Resistor (lower side of the divider) | 100 Ω |
| R2 | Resistor (injects the interference) | 10 kΩ |
| — | Instrument | AD3 Wavegen (W1, W2) and Scope (1+ = W1, 2+ = mixed point), LockIn of Math |

## Values to check

The values in the table are calculated values, with the 1 MΩ input resistance of Scope included as a load.

| Item | Expected value | Calculation and how to read it |
| --- | --- | --- |
| 1 kHz component on CH2 (amplitude) | 0.989 mV | 1 V × (R3 ∥ R2 ∥ 1 MΩ) / (R1 + R3 ∥ R2 ∥ 1 MΩ) |
| 3.7 kHz component on CH2 (amplitude) | 9.89 mV | 1 V × (R3 ∥ R1 ∥ 1 MΩ) / (R2 + R3 ∥ R1 ∥ 1 MΩ) |
| Vpp of CH2 | 21.8 mV | nearly the interference, 2 × (9.89 + 0.99) mV |
| lock-in R (RMS value) | 0.699 mV | 0.989 mV / √2 |
| amplitude recovered from R | 0.989 mV | R × √2. If it agrees with the first row above, the signal is read through the interference |
| frequencies of the interference after multiplying | 2.7 kHz and 4.7 kHz | 3.7 kHz ∓ 1 kHz. −84 dB or less through the 16 Hz second-order low-pass (calculated as two RC stages) |
| how many ADC steps the 1 kHz component is | about 3 steps | 0.989 mV / 0.336 mV (one 14-bit step of the 5 mV/div band; 2-14). The interference and noise scatter the steps, so averaging reads finer than one step |

How to check:

1. Look at CH2 and confirm that the 1 kHz signal cannot be made out by eye. Vpp in Measurements is 21.8 mV, nearly the size of the interference
2. Read R of LockIn (0.699 mV). Lower the W1 amplitude to 0.5 V and R halves too (0.350 mV). **R is proportional to the size of the signal**
3. Raise the W2 amplitude to 2 V and R hardly changes. The lock-in does not pass interference at a different frequency
4. Set W2 to 1.005 kHz. The difference after multiplying is 5 Hz, which passes the 16 Hz low-pass, and R undulates at 5 Hz.
   **A lock-in can separate only frequencies farther apart than the filter bandwidth**. Lowering Cutoff to 1 Hz removes the undulation, but settling takes longer
5. The alternative method for the AD2: CH1 × CH2 in Math, and read Average in Measurements at Time 10 ms/div (a 100 ms window).
   The periods of 1 kHz and 3.7 kHz both fit a whole number of times into 10 ms, so the products with the interference average to 0, and the average is 1 V × 0.989 mV / 2 = 0.494 mV·V.
   Divide by 1 V / 2 to get back the amplitude of 0.989 mV

## Verification with LTspice

`sim/22-lockin.cir` connects to the circuit of Fig. 1 an imitation of the lock-in calculation made with behavioral
sources (multiply by √2 sin and √2 cos, smooth with two RC stages (each τ (tau, the time constant) 10 ms, about 16 Hz),
R = √(X² + Y²)) and runs a transient analysis. The reference is an ideal sine in phase with W1, and the Scope input is
**assumed** to be 1 MΩ. It is not the same as the filter shape of the WaveForms LockIn (Butterworth) (not measured).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Vpp of CH2 | 21.8 mV | 21.76 mV | Agrees |
| lock-in R (average over 0.8 to 1 s) | 0.699 mV | 0.6993 mV | Agrees |
| in-phase X | same as R (the reference is in phase) | 0.6993 mV | Agrees |
| undulation of the interference left in R | small enough | 0.64 µVpp (0.1 % of R) | Agrees |

</details>

The settling time (until two stages reach 90 %, 3.89 τ = 39 ms) was checked by arithmetic.

## Sources

Original work. The behavior of the LockIn channel (in-phase and 90° multiplication, Internal / Source of Reference, R, X, Y and Θ of Output) is from the help that comes with WaveForms (the LockIn Math Channel section of Oscilloscope).

See also: [Lock-in amplifier (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ロックインアンプ), [Lock-in amplifier (Wikipedia)](https://en.wikipedia.org/wiki/Lock-in_amplifier)
