---
book: analog-discovery
chapter: 2
id: 2-16
title: Sampling and aliasing — viewing 1 MHz at 1.2 MS/s
tier: 100
source: 自作
board: BB
ja: 7bd9d910175e394592c52650ac744a49c5a1f163
---

# 2-16 Sampling and aliasing — viewing 1 MHz at 1.2 MS/s

When a signal above half the sample rate (the Nyquist frequency) is captured, it shows up as a waveform of a lower
frequency than the real one. This is **aliasing**. Here you deliberately capture a 1 MHz sine wave at 1.2 MS/s, where
the Nyquist frequency (0.6 MHz) is below the signal, and check the false waveform that appears near 200 kHz.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/16-sampling-alias.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback wiring (same as 0-3)
parts:
  W1: sine 1,1 1,3 1
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/16-sampling-alias.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (W1 to 1+, as in 0-3)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.W1 -- a5 yellow [h10, v106]
  - AD.1+ -- b5 orange [h-20, v126]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 and 1+ go into the same column 5, and GND and 1− are gathered on the top − rail. There are no parts and no power supply is used.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, **1 MHz**, amplitude 1 V |
| Scope (CH1) | DC, set Sample Rate to **1.2 MS/s** |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/16-sampling-alias-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Sampled at 1.205 MS/s, 1 MHz shows as 205 kHz
time: 2us/div
trigger: ch1 rising 0V
ch1: {wave: sine 205kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/16-sampling-alias-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Back at 10 MS/s it is correctly 1 MHz
time: 200ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 1MHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

Fig. 3 draws the shape WaveForms shows by joining the points. There are only 1.205 MS/s ÷ 205 kHz ≈ 6 points per
period, so on the real instrument it looks like an angular sine wave.

## Values to check

Nyquist frequency = sample rate ÷ 2 = 1.2 MHz ÷ 2 = **0.6 MHz**. The signal (1 MHz) is above it, so aliasing occurs.

Alias frequency = |signal frequency − the nearest integer multiple of the sample rate|
= |1 MHz − 1 × 1.2 MHz| = **0.2 MHz (200 kHz, calculated value)**

| Measure | Expected value | What it shows |
| --- | --- | --- |
| frequency of the waveform on Scope | a sine wave of about 200 kHz (it does not look like 1 MHz) | the 1 MHz signal is folded back against the sample rate and appears as a different frequency |
| keep Wavegen at 1 MHz, set only Sample Rate back to 10 MS/s (Nyquist 5 MHz) | it correctly looks like a 1.000 MHz sine wave | as long as the signal does not exceed the Nyquist frequency, no aliasing occurs |

**Note**: The sample rate of the AD3 is the system clock (100 MHz by default, 50–125 MHz in Device Options) divided
by an integer (the integer-division mechanism is **not verified** in the AD3 documents; it is described as the general
behavior of WaveForms). Exactly 1.2 MS/s is not possible, and it is rounded to 100 MHz ÷ 83 ≈ **1.205 MS/s**. The alias
frequency in this case is |1 MHz − 1.205 MHz| ≈ **205 kHz**, slightly off the calculated value above (200 kHz). This
rounding error is itself an example of the sample rate being "a set of discrete values, not a continuous quantity".

**What about the maximum, 125 MS/s?** With the system clock at 125 MHz, the Nyquist frequency is 125 ÷ 2 = **62.5 MHz**.
The bandwidth of the AD3 analog inputs is 30+ MHz (−3 dB) with the BNC adapter and 9 MHz (−3 dB) directly on the header,
both lower than that. At the maximum sample rate **the analog bandwidth reduces the signal first**, so aliasing is unlikely
(signals outside the bandwidth do not vanish completely). The aliasing in this exercise is about choosing a sample rate
that is low for the signal.

## Verification with LTspice (not applicable)

Checked by the arithmetic of sampling. 100 MHz / 83 = 1.2048 MS/s, alias = |1 MHz − 1.2048 MHz| = 0.205 MHz (205 kHz). At exactly 1.2 MS/s it would be 0.2 MHz. The Nyquist frequency is 125 MHz / 2 = 62.5 MHz. These agree with the values in the text.

## Sources

Original work. The system clock (50–125 MHz, 100 MHz by default), the maximum of 125 MS/s and the analog bandwidth are from
Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
and
[Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
(the section Adjustable System Clock Frequency).
