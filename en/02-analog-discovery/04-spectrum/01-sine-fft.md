---
book: analog-discovery
chapter: 4
id: 4-1
title: FFT of a Sine Wave — Fundamental and Harmonics
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 687b449b38e1088d2cbf5d10fa21505133465c10
---

# 4-1 FFT of a Sine Wave — Fundamental and Harmonics

**Spectrum** is the instrument that runs an FFT on the time waveform captured by Scope and puts frequency on the
horizontal axis. Look at a pure sine wave from W1 with Spectrum and check **how the height of the fundamental can be
calculated from the amplitude** and **what sets the frequency resolution**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/01-sine-fft.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback (W1 straight to 1+)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/01-sine-fft.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3 (W1 straight to 1+)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.W1 -- a5 yellow [h10]
  - AD.1+ -- b5 orange [h-19]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 and 1+ just go into column 5 and are joined inside the column. GND and 1− go together on the top − rail. There are no parts.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, **1000 Hz**, Amplitude 1 V, Offset 0 V |
| Spectrum | Source: Channel 1. **Start 0 Hz, Stop 20 kHz**, FFT points as many as possible (e.g. 32768). Window: **Flat-top**. Unit: dBm |

The sample rate of the AD3 can only be chosen from the system clock (100 MHz by default, adjustable from 50 to 125 MHz)
divided by an integer, so you cannot set the resolution (RBW) by hand to a round value such as exactly 1 Hz.
**Set Start and Stop directly on the Spectrum screen** (do not work them out backward from the Scope sample rate),
and read the actual RBW from the screen. Nor can you guarantee which bin the signal frequency falls on, so to read the
amplitude correctly **set Window to Flat-top** (4-3 checks why).

The screen looks like this. Only the single fundamental stands up, and nothing appears at other frequencies (ideal).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/01-sine-fft.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 A single 1 kHz fundamental at +10.00 dBm
device: ad3
sweep: 0-20kHz
samples: 32768
window: flattop
unit: dBm
ref: 13dBm
signal: sine 1kHz 1V
markers: [1kHz]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/01-sine-fft.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 In time, a 1 kHz sine of Vpp 2.00 V
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

Fig. 4 is the same signal seen as a time waveform on Scope. Spectrum runs an FFT on this waveform and shows it as a single line at 1 kHz.

## Values to check

Calculated values. dBm is referred to the power in 50 Ω (ohms) (**dBm = 10 log₁₀ (P / 1 mW)**, P = V<sub>rms</sub>² / 50 Ω). It differs from the dBV of WaveForms (= 20 log₁₀ (V<sub>rms</sub> / 1 V)) by **+13.01 dB** (an RMS value of 1 V is +13.01 dBm).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| height of the 1000 Hz fundamental | +10.00 dBm (amplitude 1 V → RMS value 0.707 V) | conversion from amplitude to dBm (a sine of amplitude 1 V is 10 mW = +10.00 dBm). With Flat-top it reads close to this value wherever the bin falls |
| resolution (RBW) | read it on the screen (as an example, take RBW ≈ 1 Hz with 32768 FFT points) | the instrument sets it from Start, Stop and the FFT points. Do not rely on a round hand-calculated value |
| noise floor set by quantization alone (per bin, calculation example) | about −110 dBm | an example theoretical value: the quantization noise of a 14 bit ADC (±2.5 V range) lowered by the FFT processing gain |

Calculation example of the floor set by quantization alone (RBW ≈ 1 Hz, N = 32768 FFT points):
quantization step q = 5 V / 2¹⁴ ≈ 0.31 mV, RMS value of the quantization noise q/√12 ≈ 88 µV (microvolts)
(−68.1 dBm as power in 50 Ω, or −81.1 dBV). The Scope input of the AD3 has two ranges, ±2.5 V and ±25 V, and for a 1 V signal the ±2.5 V range is chosen. This noise spreads over all bins, so the height per bin
drops by the **processing gain 10 log₁₀ (N/2) ≈ 42.1 dB**: −68.1 − 42.1 ≈ **−110 dBm**.
If you change the number of FFT points in the screen settings, calculate this processing gain again.

What it shows:

- **An ideal sine wave would go down to this floor.** The small peaks you actually see at 2000 Hz,
  3000 Hz and so on are harmonics made by the distortion of Wavegen itself (DAC nonlinearity), and they
  appear above the theoretical floor — measuring their size is 4-4
- **Window is Flat-top because you cannot guarantee which bin the signal falls on.**
  Left at Rectangular, the amplitude reads smaller by as much as the signal is off the bin (leakage).
  The differences between windows are checked in 4-3

## Verification with LTspice (not applicable)

Checked by dBm arithmetic. A sine wave of amplitude 1 V has an RMS value of 0.707 V, and in 50 Ω that is 0.5 / 50 = 10 mW = +10.00 dBm. An RMS value of 1 V is 20 mW = +13.01 dBm. Quantization is q = 5 V / 2<sup>14</sup> = 0.305 mV, q / √12 = 88 µV (−68.1 dBm in 50 Ω), and subtracting the processing gain 10 log(32768 / 2) = 42.1 dB gives −110.2 dBm. This agrees with the values in the text.

## Sources

Original work. The names and operation of the instruments are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Spectrum section).
