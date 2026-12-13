---
book: analog-discovery
chapter: 1
id: 1-14
title: Running instruments at the same time (Scope + Spectrum + Logger)
tier: 200
source: 自作 (入力の取り合いは Digilent の Analog Discovery 3 の公式資料)
board: BB
ja: da40d7f6361c9568f0d893765072904f8a320b70
---

# 1-14 Running instruments at the same time (Scope + Spectrum + Logger)

WaveForms can open the Scope, Spectrum and Logger windows at the same time. But all three use **the same two analog inputs**
(CH1, CH2). According to the Reference Manual of the Analog Discovery 3 (AD3), among instruments that use the same hardware,
**the one where Run (or Stop) was pressed last** holds the inputs, and the other windows show **Busy** (the Trigger System section).
Voltmeter is the same: it cannot be used at the same time as Scope, Logger or Spectrum (the Voltmeter section).

So "running the three at the same time" does not mean arranging three windows and pressing Run three times. This exercise tries

1. pressing Run in the three windows in turn and watching them go Busy
2. **getting three things, waveform, spectrum and log, at once from one Scope record** (the FFT view and the logging function inside Scope)

What is measured is a 1 kHz square wave passed through an RC low-pass filter. The rounding of the waveform, the falling harmonics and the average can all be read from the same record.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/14-simultaneous-instruments.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 square wave through R1-C1 (1.59 kHz low-pass)
parts:
  W1: square 1,2 1,4 l=$\mathrm{W1}$
  M1: voltmeter 3,2 3,4 l=$\mathrm{CH1}$
  R1: resistor 3,2 5,2 1k
  C1: capacitor 5,2 5,4 100n
  M2: voltmeter 7,2 7,4 l=$\mathrm{CH2}$
  G1: ground 1,4
wires:
  - 1,2 -- 3,2
  - 5,2 -- 7,2
  - 1,4 -- 3,4 -- 5,4 -- 7,4
```

</details>

- W1 is a 1 kHz, 0–2 V square wave (amplitude 1 V, offset 1 V)
- The cutoff frequency of R1 (1 kΩ (kilohm)) and C1 (100 nF) is 1 ÷ (2π (π is pi) × 1 kΩ × 100 nF) = 1.59 kHz, and the time constant τ (tau) = 0.1 ms

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/breadboard/14-simultaneous-instruments.svg)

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
  C1: capacitor/ceramic e10 e13 100n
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

The layout is the same as 1-12.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Square, 1 kHz, amplitude 1 V, offset 1 V |
| Scope | CH1 and CH2 both 500 mV/div, 200 µs/div (microseconds), trigger on the rising edge of CH1 at 1 V. Average and Peak2Peak in Measurements |
| Spectrum (step 1 only) | CH2, 0–10 kHz, window Flat Top, unit dBm |
| Logger (step 1 only) | Average of CH2, 1 point per second |
| Scope FFT and logging (step 2) | Add an FFT to the Scope display (add a View; the name is a rough guide), and with Scope Logging write the Average of CH2 to a file once a second |

Step 1 (watching Busy): press Run in Scope → press Run in Spectrum and Scope goes Busy → press Run in Logger and Spectrum goes Busy.
The one pressed last always holds the inputs. In step 2, Stop Spectrum and Logger and run Scope alone.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/scope/14-simultaneous-instruments.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH2 rounded by τ = 0.1 ms — 1.97 Vpp, average 1.00 V
time: 200us/div
trigger: ch1 rising 1V
ch1: {wave: square 1kHz 1V offset 1V, range: 500mV/div, position: -2div}
ch2: {wave: ch1 | rc 100us, range: 500mV/div, position: -2div}
measure: [avg, vpp]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/spectrum/14-simultaneous-instruments.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 CH2 — 1st 10.6, 3rd −4.0, 5th −12.2 dBm
device: ad3
sweep: 0-10kHz
samples: 8192
window: flattop
unit: dBm
ref: 20dBm
signal:
  - dc 1V
  - sine 1kHz 1.078V
  - sine 3kHz 0.1989V
  - sine 5kHz 0.0772V
  - sine 7kHz 0.0403V
  - sine 9kHz 0.0246V
markers: [1kHz, 3kHz, 5kHz, 7kHz]
```

</details>

Fig. 4 is drawn from the odd harmonics of the square wave at CH2 (amplitude 4/π ÷ n V) multiplied by the |H| of the RC. Whether viewed in the Spectrum window
or in the Scope FFT view, the values should be the same, because both are calculated from the same record (the fine display settings are a rough guide).

## Parts

| Symbol | Part | Value, type | Note |
| --- | --- | --- | --- |
| R1 | Resistor | 1 kΩ, 1/4 W | |
| C1 | Multilayer ceramic | 100 nF (0.1 µF (microfarad)) | W1 does not swing negative, so polarity does not matter |

## Values to check

| Instrument | What to look at | Expected value |
| --- | --- | --- |
| Scope (CH2) | Vpp and average of the rounded square wave | 1.97 V (= 2 V × tanh(1 ms ÷ (4 × 0.1 ms))), 1.00 V |
| Spectrum (CH2) | Lines at 1, 3, 5 and 7 kHz | 10.6, −4.0, −12.2 and −17.9 dBm (12.1, 2.6, −1.9 and −4.8 dBm at CH1) |
| Logger (CH2) | Points of Average once a second | Flat at 1.00 V |
| Step 1 | Windows other than the one where Run was pressed last | Busy |

- At CH1, still a square wave, the harmonics fall as 1/n (the 3rd is 9.5 dB below the fundamental). At CH2 they fall further by the RC, and the 3rd is 14.7 dB below the fundamental
- The average (the DC component) stays at 1.00 V through the RC (as in 1-12). The Logger value does not change when the waveform is rounded

## Verification with LTspice

`sim/14-simultaneous-instruments.cir` (transient analysis, steady state over 40–50 ms) gives the average and Vpp of CH2, and
`sim/14-simultaneous-instruments-ac.cir` (AC analysis) gives the |H| at each harmonic. Both include the 1 MΩ input of CH2 as a load.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Average of CH2 | 1.00 V | 0.999 V | agrees |
| Vpp of CH2 | 1.97 V | 1.971 V | agrees |
| −3 dB frequency | 1.59 kHz | 1.592 kHz | agrees |
| Magnitude of H (1, 3, 5, 7 kHz) | 0.847, 0.469, 0.303, 0.222 | 0.846, 0.469, 0.303, 0.222 | agrees |
| Fundamental in dBm | 10.6 dBm (= 4/π × 0.847 = 1.078 V) | 4/π × 0.846 = 1.077 V → 10.6 dBm | agrees |

</details>

## Sources

Original work. That the instrument where Run was pressed last holds the inputs and the others go Busy, and that Voltmeter does not run at the same time as Scope, Logger or Spectrum, are from Digilent's
[Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
(the Trigger System and Voltmeter sections). The Spectrum units and windows are from
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Spectrum Analyzer section).
