---
book: analog-discovery
chapter: 1
id: 1-12
title: AC / DC / True RMS of the voltmeter
tier: 200
source: 自作 (計器の名前は Digilent の Analog Discovery 3 の公式資料)
board: BB
ja: 592c554d6e2d233772e9a0b6aa031f1ec4bd6d59
---

# 1-12 AC / DC / True RMS of the voltmeter

**Voltmeter** in WaveForms shows three values side by side for one input.

| Display | Meaning | Sine wave (amplitude A, offset D) |
| --- | --- | --- |
| DC | Average (the DC component) | D |
| AC RMS | RMS value of what remains after removing the DC component | A ÷ √2 |
| True RMS | RMS value of the whole wave | √(D² + (A ÷ √2)²) |

The three are tied by **True RMS² = DC² + AC RMS²** (the DC and AC components are orthogonal, so their squares add).
In this exercise Voltmeter reads a sine wave with an offset and the same wave passed through an RC low-pass filter, to check this equation.
1-3 read only DC. Read AC RMS as "the size of the AC" and True RMS as "the power to heat a resistor".

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/12-voltmeter-ac-dc-trms.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 CH1 reads W1, CH2 reads the R1-C1 low-pass output
parts:
  W1: sine 1,2 1,4 l=$\mathrm{W1}$
  M1: voltmeter 3,2 3,4 l=$\mathrm{CH1}$
  R1: resistor 3,2 5,2 1k
  C1: capacitor 5,2 5,4 1u
  M2: voltmeter 7,2 7,4 l=$\mathrm{CH2}$
  G1: ground 1,4
wires:
  - 1,2 -- 3,2
  - 5,2 -- 7,2
  - 1,4 -- 3,4 -- 5,4 -- 7,4
```

</details>

- W1 is a 1 kHz sine wave, amplitude 1 V, offset 0.5 V (−0.5 to +1.5 V). Later it is changed to a square wave (0–2 V)
- The cutoff frequency of R1 (1 kΩ (kilohm)) and C1 (1 µF (microfarad)) is 1 ÷ (2π (π is pi) × 1 kΩ × 1 µF) = 159 Hz.
  The 1 kHz AC component falls to about 1/6, and the DC component passes unchanged

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/breadboard/12-voltmeter-ac-dc-trms.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 R1 in 6-10, C1 in 10-GND, CH1 at 6, CH2 at 10
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1-, 2-, W1, 1+, 2+]
  R1: resistor c6 c10 1k
  C1: capacitor/film e10 e13 1u
wires:
  - AD.GND -- -t2 black
  - AD.1- -- -t3 black
  - AD.2- -- -t4 black
  - AD.W1 -- a6 yellow
  - AD.1+ -- b6 orange [h10]
  - AD.2+ -- a10 blue
  - a13 -- -t13 black
```

</details>

- C1 is a film capacitor (non-polarized). W1 swings negative, so an electrolytic is not used
- The current W1 drives into R1 is at most 1.5 V ÷ 1 kΩ = 1.5 mA, 1/20 of the 30 mA of Wavegen

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, 1 kHz, amplitude 1 V, offset 0.5 V. In the second half, square wave, amplitude 1 V, offset 1 V |
| Voltmeter | Read DC, AC RMS and True RMS of CH1 and CH2 side by side |
| Scope (does not run at the same time as Voltmeter; use it after reading) | CH1 and CH2 both 500 mV/div, 200 µs/div. Average, RMS and Peak2Peak in Measurements |

Voltmeter and Scope use the same analog inputs, so they cannot run at the same time (the Voltmeter section of the Reference Manual).
Read with Voltmeter first, stop it, then look at the shape of the wave with Scope.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/scope/12-voltmeter-ac-dc-trms.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH1 2.00 Vpp, CH2 0.314 Vpp — both average 0.50 V
time: 200us/div
trigger: ch1 rising 500mV
ch1: {wave: sine 1kHz 1V offset 0.5V, range: 500mV/div}
ch2: {wave: ch1 | rc 1ms, range: 500mV/div}
measure: [avg, rms, vpp]
```

</details>

The RMS of Scope is True RMS (the whole wave). AC RMS is not shown directly in the Scope Measurements, so read it with Voltmeter.

## Parts

| Symbol | Part | Value, type | Note |
| --- | --- | --- | --- |
| R1 | Resistor | 1 kΩ, 1/4 W | |
| C1 | Film capacitor | 1 µF | Non-polarized, because W1 swings negative |

## Values to check

Sine wave (amplitude 1 V, offset 0.5 V, 1 kHz). The amplitude at CH2 is 1 ÷ √(1 + (1 kHz ÷ 159 Hz)²) = 0.157 times.

| Input | DC | AC RMS | True RMS | √(DC² + AC²) |
| --- | --- | --- | --- | --- |
| CH1 (W1) | 0.500 V | 0.707 V | 0.866 V | 0.866 V |
| CH2 (C1) | 0.500 V | 0.111 V | 0.512 V | 0.512 V |

With a square wave (0–2 V, duty cycle 50 %, 1 kHz) instead:

| Input | DC | AC RMS | True RMS | What it shows |
| --- | --- | --- | --- | --- |
| CH1 (W1) | 1.00 V | 1.00 V | 1.41 V | In a 0/2 V square wave, AC and DC have the same size |
| CH2 (C1) | 1.00 V | 0.143 V | 1.01 V | A nearly triangular wave (0.49 Vpp). AC RMS ≈ Vpp ÷ (2√3) |

- **DC does not change through the low-pass filter** (R1 passes DC; the divider with the 1 MΩ input of CH2 lowers it by only 0.1 %). Only AC RMS falls
- The larger the DC of a wave, the less True RMS responds to changes in AC. The True RMS of CH2 (0.512 V) is almost the same as its DC (0.500 V)
- For a sine wave AC RMS = amplitude ÷ √2, but for a square wave it equals the amplitude. **AC RMS depends on the waveform**, so it cannot stand in for the amplitude

## Verification with LTspice

`sim/12-voltmeter-ac-dc-trms.cir` passes the sine wave and the square wave through the same R1 and C1 (with the 1 MΩ of CH2 included as a load)
and reads the average and the RMS value over 40–60 ms (steady state) with `.meas`. AC RMS is calculated as √(True RMS² − DC²).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Sine, CH1 DC / True RMS | 0.500 / 0.866 V | 0.500 / 0.866 V | agrees |
| Sine, CH2 DC / AC RMS / True RMS | 0.500 / 0.111 / 0.512 V | 0.4995 / 0.1111 / 0.5117 V | agrees |
| Square, CH1 DC / True RMS | 1.00 / 1.41 V | 1.000 / 1.414 V | agrees |
| Square, CH2 DC / AC RMS / True RMS | 1.00 / 0.143 / 1.01 V | 0.9990 / 0.1426 / 1.0091 V | agrees |
| Square, CH2 Vpp | 0.49 V | 0.490 V | agrees (2 tanh(T ÷ 4τ (τ is tau)) = 0.4898 V) |

</details>

## Sources

Original work. That Voltmeter shows DC, AC RMS and True RMS, and that Voltmeter and Scope use the same inputs and do not run at the same time, are from Digilent's
[Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
(the Voltmeter section). The 30 mA of Wavegen is from
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(DC Current Drive).

See also: [RMS value (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E5%AE%9F%E5%8A%B9%E5%80%A4)
