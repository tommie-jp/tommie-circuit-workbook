---
book: circuits
chapter: 1
id: 1-11
title: LC Resonance — Series and Parallel
tier: 200
source: 自作
board: BB
ja: 62dfa2e132ba111b64f00d2d133828ed10eb6a73
---

# 1-11 LC Resonance — Series and Parallel

A coil (L) and a capacitor (C) behave in opposite ways toward AC. The reactance of the coil X<sub>L</sub> = 2πfL (π is pi) rises with frequency,
and that of the capacitor X<sub>C</sub> = 1 / (2πfC) falls. The frequency at which the two are equal, **f<sub>0</sub> = 1 / (2π√(LC))**, is the **resonant frequency**,
and there the voltages (in series) or the currents (in parallel) of L and C exactly cancel.

- **Series resonance**: with L and C in series, at f<sub>0</sub> the impedance of the loop is only its resistance, and the current is at its maximum.
  Then **Q times the input voltage appears across C** (Q is the sharpness of the peak)
- **Parallel resonance**: with L and C in parallel, at f<sub>0</sub> the currents in the two branches cancel, and the impedance seen from outside is at its maximum.
  Feed current through a resistor and the voltage is high only at f<sub>0</sub>

9-1 viewed the current of series resonance with an LED. This exercise builds series and parallel side by side with the same 10 mH and 10 nF, and
measures **the Q-times voltage**, **the parallel peak**, and the **phase** at f<sub>0</sub> (the voltage across C in series lags the input by 90°, and the parallel voltage is in phase with the input).
The tuned circuits of Chapter 9 (station selection in a medium-wave radio, IF filters) are all built in one of these two forms.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/circuit/11-lc-resonance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Series (top), parallel (bottom), both f0 15.9 kHz
parts:
  W1: sine 2,3 2,6 l=$\mathrm{W1}$
  G1: ground 2,6
  M2: voltmeter 4,3 4,5 l=$\mathrm{CH2}$
  G2: ground 4,5
  R1: resistor 5,2 7,2 100
  L1: inductor 7,2 9,2 10m
  C1: capacitor 10,3 10,5 10n
  G3: ground 10,5
  M1: voltmeter 13,3 13,5 l=$\mathrm{CH1}$
  G4: ground 13,5
  R2: resistor 3,8 6,8 10k
  L2: inductor 7,9 7,11 10m
  C2: capacitor 9,9 9,11 10n
  G5: ground 7,11
  G6: ground 9,11
  M3: voltmeter 12,9 12,11 l=$\mathrm{CH1}$
  G7: ground 12,11
wires:
  - 2,3 -- 2,2
  - 2,2 -- 3,2
  - 3,2 -- 4,2
  - 4,2 -- 4,3
  - 4,2 -- 5,2
  - 3,2 -- 3,8
  - 9,2 -- 10,2
  - 10,2 -- 10,3
  - 10,2 -- 13,2
  - 13,2 -- 13,3
  - 6,8 -- 7,8
  - 7,8 -- 7,9
  - 7,8 -- 9,8
  - 9,8 -- 9,9
  - 9,8 -- 12,8
  - 12,8 -- 12,9
notes:
  - text 10.3,1.6: M
  - text 7.3,7.6: P
  - text 14,4 left: series (CH1 is the C1 voltage)
  - text 13.5,10 left: parallel (CH1 is the P voltage)
style:
  grid: on
  pitch: 1.2
```

</details>

W1 (the Wavegen of the Analog Discovery 3 (AD3)) feeds the same sine wave into both the series circuit above and the parallel circuit below. CH2 views W1, and CH1 views M (the voltage across C1 in series) or P (the parallel voltage).

- **f<sub>0</sub>** = 1 / (2π√(10 mH × 10 nF)) = **15.9 kHz**. There X<sub>L</sub> = X<sub>C</sub> = √(L/C) = **1 kΩ** (this value is called the characteristic impedance)
- **Series**: the resistance of the loop is the sum of `R1` 100 Ω and the winding resistance r of the coil (about 20 Ω, measured in 9-1), 120 Ω.
  Q = √(L/C) / (R1 + r) = 1000 / 120 = **8.3**. At f<sub>0</sub> the voltage across C1 is 8.3 times the input
- **Parallel**: the impedance of the L2 and C2 pair at f<sub>0</sub> is L / (C r) = 10 mH / (10 nF × 20 Ω) = **50 kΩ** (pure resistance).
  Divided with `R2` 10 kΩ, P is **0.83 times** the input, 50 / 60 (the 1 MΩ of CH1 is also in parallel, but it stays 0.83).
  Away from f<sub>0</sub> the impedance of the pair drops sharply and P becomes almost 0
- **Sharpness of the parallel peak**: the resistance seen from the parallel pair is `R2` 10 kΩ in parallel with 50 kΩ, 8.3 kΩ. Q = 8.3 kΩ / √(L/C) = **8.3**,
  chosen so that it happens to be the same as for series. The bandwidth (the width at 1/√2 of the peak height) is f<sub>0</sub> / Q ≈ **1.9 kHz**

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/breadboard/11-lc-resonance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Series above, parallel below, W1 feeds both
board: half
parts:
  R1: resistor b3 b6 100
  L1: inductor/axial d6 d12 10m
  C1: capacitor/ceramic c12 c15 10n
  R2: resistor g3 g9 10k
  L2: inductor/axial i9 i15 10m
  C2: capacitor/ceramic j9 -b9 10n
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [2+, W1, GND, 2-, 1+, 1-]
wires:
  - AD.2+ -- a2 blue
  - c2 -- c3 blue
  - AD.W1 -- a3 yellow
  - AD.GND -- -t5 black
  - AD.2- -- -t7 black
  - e3 -- f3 yellow
  - AD.1+ -- a12 orange
  - a15 -- -t15 black
  - AD.1- -- -t17 black
  - j15 -- -b15 black
  - -t29 -- -b29 black
```

</details>

- **Upper block (series)**: W1 is on column 3. `R1` goes to column 6, `L1` to **column 12 = M**, `C1` to column 15, and column 15 to the top − rail. 1+ of CH1 is on M (a12)
- **Lower block (parallel)**: W1 on column 3 is carried down with the yellow wire, and `R2` goes to **column 9 = P**. `L2` runs from P to column 15 (to the bottom − rail), and `C2` is plugged vertically from P to the bottom − rail
- **To measure the parallel circuit**, pull 1+ of CH1 out of a12 and plug it into P (a free hole of column 9 in the lower block, h9)
- The top and bottom − rails are joined at column 29. No DC supply is used

The current from W1 is the sum of at most 4.2 mA at the series f<sub>0</sub> (amplitude 0.5 V / 120 Ω) and 0.02 mA for the parallel circuit, within the roughly 10 mA of W1.
15.9 kHz is well inside the limits of the breadboard (3 MHz or less).

## Instrument settings

The instruments are the AD3 Wavegen and Scope. The magnitude and phase at f<sub>0</sub> are read on the Scope, and the shape of the peak (Fig. 4) by changing the Wavegen frequency in the order of the table and reading the Scope
(the Network screen of the AD3 draws the same curve automatically).

| Item | Value |
| --- | --- |
| Wavegen W1 | Sine wave, amplitude 0.5 V (1 Vpp), offset 0 V, starting at 15.9 kHz |
| Scope CH1 | 2 V/div for M in series, 200 mV/div for P in parallel |
| Scope CH2 | For series, the same 2 V/div as CH1 (to compare heights); for parallel, 200 mV/div |
| Time | 20 µs/div (one period of 15.9 kHz, 63 µs, is about 3 divisions) |
| Trigger | CH2 rising, 0 V |

f<sub>0</sub> is off from 15.9 kHz by a few % because of part tolerances (±5 % for C, ±10 % for L). Move the frequency a little at a time, and take as f<sub>0</sub> the point where CH1 is largest for series,
and where the phase difference between CH1 and CH2 is 0 for parallel.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/scope/11-lc-resonance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Series f0, C1 (CH1) 8.3 times input (CH2), 90° behind
time: 20us/div
trigger: ch2 rising 0V
ch1: {wave: sine 15.9kHz 8.25Vpp phase -90deg, range: 2V/div}
ch2: {wave: sine 15.9kHz 1Vpp, range: 2V/div}
measure: [vpp, freq, phase]
```

</details>

CH1 in Fig. 3 is 8.25 Vpp, 8.3 times the 1 Vpp of CH2 (both at the same 2 V/div). The peak of CH1 comes a quarter period after the peak of CH2.
C1 sees 8 times the input voltage, so use a part rated for 50 V for C1 (with a 3 V<sub>p</sub> input it becomes 25 V<sub>p</sub>).

For the parallel circuit, P at f<sub>0</sub> is 0.83 Vpp, in phase with CH2. Below f<sub>0</sub> the phase leads, and above it lags.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| L1, L2 | Inductor (axial) | 10 mH (winding resistance about 20 Ω. Measure it with a multimeter beforehand) |
| C1, C2 | Ceramic capacitor | 10 nF (103), rated 50 V. A CH (C0G) type, whose value does not move with temperature, or a film type keeps f<sub>0</sub> from drifting |
| R1 | Resistor (1/4 W) | 100 Ω |
| R2 | Resistor (1/4 W) | 10 kΩ |
| — | Signal | W1 of the AD3 (sine wave, 1 Vpp) |

## Values to check

| Measure | Expected value (calculated value) | What it shows |
| --- | --- | --- |
| Series f<sub>0</sub> (CH1 at maximum) | 15.9 kHz | 1 / (2π√(LC)) |
| Series CH1 / CH2 (f<sub>0</sub>) | 8.3 times (8.25 Vpp / 1 Vpp), phase −90° | Q times the voltage. The voltage across C lags the current by 90°, and the current is in phase with the input |
| Series CH1 / CH2 (10 kHz, 25 kHz) | 1.64 times, 0.68 times | Away from f<sub>0</sub> the Q-times effect is lost. It approaches 1 at low frequencies and 0 at high ones |
| Parallel CH1 / CH2 (f<sub>0</sub>) | 0.83 times, phase 0° | The impedance of the pair is at its maximum (50 kΩ) and purely resistive |
| Parallel CH1 / CH2 (10 kHz, 25 kHz) | 0.10 times, 0.11 times | Away from f<sub>0</sub> the current escapes through either L or C |
| Bandwidth (the two frequencies where the parallel peak falls to 1/√2 of 0.83, 0.58 times) | 15.0 kHz and 16.9 kHz (1.9 kHz wide) | Q = 15.9 / 1.9 ≈ 8.3 |

Converting the measured values at each frequency to dB (20 log<sub>10</sub>(CH1 / CH2)) and plotting them gives Fig. 4. Series has a +18 dB peak at f<sub>0</sub>, and parallel a −1.7 dB peak;
both peaks have the same width (the same Q).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/graph/11-lc-resonance.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Series (C1) and parallel (P) both peak at 15.9 kHz
x: Frequency Hz log 5k..50k
y: Ratio to input dB
lines:
  Series (C1 voltage) dB:
    - 5k 0.89
    - 6k 1.32
    - 8k 2.50
    - 10k 4.29
    - 12k 7.11
    - 13k 9.19
    - 14k 12.04
    - 14.5k 13.86
    - 15k 15.93
    - 15.5k 17.81
    - 15.9k 18.35
    - 16.3k 17.51
    - 16.8k 15.33
    - 17.5k 12.12
    - 18.5k 8.45
    - 20k 4.46
    - 22k 0.67
    - 25k -3.40
    - 32k -9.69
    - 40k -14.53
    - 50k -18.97
  Parallel (P voltage) dB:
    - 5k -29.16
    - 6k -27.16
    - 8k -23.49
    - 10k -19.77
    - 12k -15.38
    - 13k -12.61
    - 14k -9.13
    - 14.5k -7.01
    - 15k -4.65
    - 15.5k -2.47
    - 15.9k -1.66
    - 16.3k -2.23
    - 16.8k -4.14
    - 17.5k -7.00
    - 18.5k -10.20
    - 20k -13.53
    - 22k -16.50
    - 25k -19.47
    - 32k -23.62
    - 40k -26.52
    - 50k -29.02
notes:
  - mark 15.9k
  - band 15k 16.9k: parallel bandwidth
```

</details>

The lines in Fig. 4 are values calculated from the circuit of Fig. 1 (including the 20 Ω winding resistance and the 1 MΩ input of CH1), checked against the LTspice values below at three frequencies.

## Verification with LTspice

`sim/11-lc-resonance.cir` solves the two circuits of Fig. 1 with .ac (2 to 100 kHz) and reads the magnitude and phase of M and P relative to W1.
The 20 Ω winding resistance of the coil is an assumption matched to the measurement in 9-1, and the input of CH1 is 1 MΩ.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Series f<sub>0</sub> (phase of M is −90°) | 15.9 kHz | 15.92 kHz | Match |
| Series M / W1 (15.92 kHz, maximum) | 8.3 times | 8.25 times, maximum 8.28 times | Match |
| Series current (15.92 kHz, per 1 V of W1 amplitude) | 1 / 120 Ω = 8.3 mA | 8.25 mA | Match |
| Parallel f<sub>0</sub> (phase of P is 0°) | 15.9 kHz | 15.91 kHz | Match |
| Parallel P / W1 (15.92 kHz) | 0.83 times | 0.825 times | Match |
| M, P at 10 kHz | 1.64 times, 0.10 times | 1.64 times, 0.103 times | Match |
| M, P at 25 kHz | 0.68 times, 0.11 times | 0.676 times, 0.106 times | Match |
| Lower edge of the parallel bandwidth | 15.0 kHz | 14.94 kHz | Match |

</details>

## Sources

Original work.

See also: [Resonant circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/共振回路), [RLC circuit (Wikipedia)](https://en.wikipedia.org/wiki/RLC_circuit), [Lessons in Electric Circuits Vol. II Chapter 6, Resonance](https://www.ibiblio.org/kuphaldt/electricCircuits/AC/AC_6.html)
