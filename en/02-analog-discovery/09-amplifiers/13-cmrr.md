---
book: analog-discovery
chapter: 9
id: 9-13
title: CMRR (differential)
tier: 200
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: BB
ja: 35199faa22a4f69a3b58bf2b48ebac648821a4bc
---

# 9-13 CMRR (differential)

The job of a differential amplifier is to amplify only the **difference** of its two inputs, V<sub>2</sub> −
V<sub>1</sub>, and cancel a **common-mode** voltage riding equally on both. How well it cancels is the **CMRR**
(common-mode rejection ratio), expressed as the ratio of the differential gain A<sub>dm</sub> to the common-mode gain
A<sub>cm</sub>.

CMRR = 20 log<sub>10</sub>(A<sub>dm</sub> / A<sub>cm</sub>) [dB]

Build the differential amplifier of 4-7 of the circuits book (one op amp and four resistors) with a gain of 10, and
run two tests with the **two-channel Wavegen** of the AD3. The differential test puts the sine wave of W1 on
V<sub>2</sub> and 2.5 V DC from W2 on V<sub>1</sub>. The common-mode test moves V<sub>1</sub> to W1 as well, so both
inputs swing with the same wave. Check with numbers that **how well the ratios of the four resistors match** matters
more than the CMRR of the op amp itself (80 dB typical for the LM358).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/13-cmrr.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Differential amp (gain 10), V2 from W1, V1 from W2
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [2+, V+, 1+, W1, 2-, 1-, W2, GND]
  R3: resistor 7,5 8.5,5 10k
  R4a: resistor 9.5,2.5 9.5,5 200k
  R4b: resistor 9.5,5 9.5,6.5 200k
  G1: ground 9.5,6.5
  R1: resistor 7,8 9,8 10k
  R2: resistor 11,8 14,8 100k
  U1A: opamp 12,5.35 +up LM358
  G2: ground 4,10
wires:
  - AD.2+ -| 16,8
  - AD.V+ -| 9.5,2.5
  - AD.1+ -| 6.5,5
  - AD.W1 -| 6,5
  - 6,5 -- 6.5,5
  - 6.5,5 -- 7,5
  - AD.2- -| 5.5,8
  - AD.1- -| 5,8
  - AD.W2 -| 4.5,8
  - 4.5,8 -- 5,8
  - 5,8 -- 5.5,8
  - 5.5,8 -- 7,8
  - 8.5,5 -- 9.5,5
  - 9.5,5 -| U1A.+
  - 9,8 -- 11,8
  - U1A.- -| 11,8
  - U1A.out -| 15,8
  - 15,8 -- 14,8
  - 16,8 -- 15,8
  - AD.GND -| 4,10
style:
  pitch: 1.2
spice:
  U1A: vp=5 vn=0
```

</details>

- R1 = R3 = 10 kΩ (ohms), R2 = 100 kΩ, R4 = R4a ∥ R4b = 200 kΩ ∥ 200 kΩ = 100 kΩ. Gain A<sub>dm</sub> = R2 / R1 = 10
- R4 is split in two and placed between V+ (5 V) and GND to center the output at 2.5 V on a single supply. As a
  Thévenin equivalent it is "100 kΩ to a 2.5 V source", which keeps the condition for R2's partner (R2 = R4). If the
  2.5 V came from a separate divider through one resistor, the divider resistance would add to R4 and spoil the ratio
- The figure shows the wiring of the differential test. W1 and 1+ are on V<sub>2</sub> (the left of R3), W2 and 1−,
  2− on V<sub>1</sub> (the left of R1). CH1 = W1 − W2 and CH2 = output − W2: in both the 2.5 V DC is subtracted and
  only the swing remains

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/13-cmrr.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery (differential test)
board: half
parts:
  U1: dip8 @ e12 r180 LM358
  R3: resistor c5 c11 10k
  R4a: resistor a11 +t11 200k
  R4b: resistor d11 g11 200k cap=left
  R2: resistor h17 h20 100k
  R1: resistor i20 i23 10k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [1+, W1, 2+, W2, 1-, 2-, V+, GND]
wires:
  - AD.V+ -- +t27 red
  - AD.GND -- -t28 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.2+ -- a17 gray
  - AD.W2 -- f24 blue
  - AD.1- -- g24 white
  - AD.2- -- h24 purple
  - b11 -- b13 green
  - j11 -- -b11 black
  - a12 -- -t12 black
  - b15 -- b17 gray
  - c14 -- c20 brown
  - e17 -- f17 gray
  - e20 -- f20 brown
  - j12 -- -b12 black
  - g13 -- g14 green
  - j15 -- +b15 red
  - +t29 -- +b29 red
  - -t30 -- -b30 black
  - j23 -- j24 green
```

</details>

- The placement of U1 and the handling of the second amplifier are the same as 9-2. 8=V+ is on the bottom + rail
  (joined to the top one at column 29)
- The node of the non-inverting input (+) is column 11: R3 (c5 to c11), R4a (from a11 to the top + rail) and R4b (d11
  to g11; column 11 below goes to the − rail) meet there, and a green wire (`b11 -- b13`) takes it to 3=IN1+
- R2 (h17 to h20) and R1 (i20 to i23) are in the same arrangement as Rf and Rg of 9-2. 2=IN1− goes to column 20
  through brown wires (`c14 -- c20`, `e20 -- f20`)
- **The V<sub>1</sub> end is column 23.** For the differential test, a short green wire (`j23 -- j24`) connects it to
  column 24 of W2. **For the common-mode test, remove this wire and connect column 23 to column 5 (W1) with a wire.**
  W2, 1− and 2− stay on column 24 (the 2.5 V reference for CH1 and CH2)
- The four resistors (R1, R2, R3, R4a, R4b) are ±1 % metal film. With ±5 % carbon film the worst case gives only
  35 dB

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Wavegen (differential test) | W1: Sine, 1 kHz, Offset 2.5 V, Amplitude 50 mV. W2: DC 2.5 V |
| Wavegen (common-mode test) | W1: Sine, 1 kHz, Offset 2.5 V, Amplitude 0.8 V. W2: DC 2.5 V |
| Scope | Differential: both CH1 and CH2 at 200 mV/div. Common mode: CH1 200 mV/div, CH2 2 mV/div, average 16 times (rough guide) |
| Network | Sweep 100 Hz–100 kHz, Offset 2.5 V, Reference = CH1, DUT = CH2. One run each: amplitude 50 mV for differential, 0.8 V for common mode |

The common-mode amplitude is 0.8 V because the non-inverting input is then at 2.5 V ± 0.73 V (1.8–3.2 V), within the
common-mode input range of the LM358 (up to V+ − 1.5 V = 3.5 V). The output of the differential test is
2.5 V ± 0.5 V, inside the output limit (3.5 V).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/scope/13-cmrr.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Common mode 0.8 V leaks 7.3 mV (R2 1 % low, calc.)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.8V, range: 200mV/div}
ch2: {wave: sine 1kHz 7.27mV, range: 2mV/div}
measure: [vpp, freq, phase]
```

</details>

Fig. 3 shows calculated values of the common-mode test with only R2 1 % low (99 kΩ).
A<sub>cm</sub> = (100 / 110) × (1 + 9.9) − 9.9 = 0.00909, so 7.27 mV comes out of the 0.8 V common mode. In the
differential test the same circuit has A<sub>dm</sub> = 9.91, so CMRR = 20 log<sub>10</sub>(9.91 / 0.00909) =
60.7 dB. The scales of CH1 and CH2 differ by a factor of 100 (read by Vpp).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp | LM358 (the second amplifier is a follower) |
| R1, R3 | Metal film resistor (±1 %) | 10 kΩ |
| R2 | Metal film resistor (±1 %) | 100 kΩ |
| R4a, R4b | Metal film resistor (±1 %) | 200 kΩ (in parallel R4 = 100 kΩ, also giving the 2.5 V bias) |
| — | Power supply | V+ of the Analog Discovery (5 V) |

## Values to check

Calculated values. The CMRR of the op amp is the typical 80 dB (minimum 65 dB) from the LM358 datasheet. The
frequency graph (CMRR vs Frequency) shows about 90 dB up to about 5 kHz, falling from there at 20 dB/dec (rough
guide).

| Resistor matching | A<sub>cm</sub> | CMRR from the resistors alone | What it shows |
| --- | --- | --- | --- |
| only R2 1 % low (99 kΩ) | 0.00909 | 60.7 dB | 1 % on one resistor gives the 60 dB range |
| all four ±1 %, worst direction | 0.0357 | 48.8 dB | same as the rule of thumb (1 + G) / (4ε) = 11 / 0.04 (ε (epsilon) is the tolerance 0.01) |
| all four ±5 %, worst direction | 0.166 | 34.8 dB | with carbon film it is not a differential amplifier |
| all four ±0.1 %, worst direction | 0.00363 | 68.8 dB | even matched this far, it still falls short of the op amp's 80–90 dB |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/graph/13-cmrr.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Resistor mismatch sets CMRR, op amp at high f (calc.)
x: Frequency Hz log 100..100k
y: CMRR dB 30..100
lines:
  Op amp alone dB: 90 - 10*log10(1+(x/3k)^2)
  R2 1 % low dB: -20*log10(10^(-60.7/20) + 10^(-(90 - 10*log10(1+(x/3k)^2))/20))
  All four 1 % worst dB: -20*log10(10^(-48.8/20) + 10^(-(90 - 10*log10(1+(x/3k)^2))/20))
notes:
  - mark 1k
  - mark 30k
```

</details>

- At 1 kHz the resistor matching decides the CMRR. The op-amp-only line (90 dB) is the upper limit with perfectly
  matched resistors
- Above 30 kHz the CMRR of the op amp falls, and well-matched resistors help less. The differential gain also falls
  with the GBW (from 90.9 kHz at a noise gain of 11), so at high frequencies measure A<sub>dm</sub> again and divide
- The Network reading is A<sub>cm</sub> (dB) in the common-mode test and A<sub>dm</sub> (dB) in the differential
  test. **CMRR = A<sub>dm</sub> reading − A<sub>cm</sub> reading.** Trimming the ratio, for example making R2 a series
  of 100 kΩ and 1 kΩ, raises the CMRR, which you can confirm with the same two measurements

## Verification with LTspice

`sim/13-cmrr.cir` solves Fig. 1 in AC, run four times with R2 at 100 kΩ and 99 kΩ and V<sub>1</sub> at 2.5 V (differential test) and W1 (common-mode test).
The op amp is the same general model as 9-2, and **the CMRR of this model op amp is infinite** (only the resistor part is checked). It is not a measured value.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Differential gain (R2 100 kΩ, 99 kΩ) | 10.0, 9.91 times | 10.00, 9.91 times | Agrees |
| Common-mode gain (R2 100 kΩ) | 0 (with matched resistors) | 0 | Agrees |
| Common-mode gain (R2 99 kΩ) | 0.00909 | 0.00909 | Agrees |
| CMRR (R2 99 kΩ) | 60.7 dB | 60.7 dB | Agrees |

</details>

The rows for the worst combination of the four and for ±5 % and ±0.1 % were checked by computing the same formula in
Python (LTspice was not run).

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer).
The CMRR of the LM358 (the typical value in the table and the CMRR vs Frequency graph) is from TI's [LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf).
See also: [Common-mode rejection ratio (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/同相信号除去比)
