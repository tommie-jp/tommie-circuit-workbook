---
book: analog-discovery
chapter: 4
id: 4-4
title: THD and SNR — Distortion of the Signal Generator Itself
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 294c39fc9efa9439ea7e48cd06943f758eb8df20
---

# 4-4 THD and SNR — Distortion of the Signal Generator Itself

The "clean sine wave" that W1 puts out is distorted by the rounding error of the DAC inside Wavegen.
With the THD (total harmonic distortion) and SNR (signal-to-noise ratio) measurements of Spectrum,
**measure the distortion of Wavegen itself**. Because W1 is measured directly with no DUT in between, this value becomes
"the limit of the measuring setup itself" for all the experiments that follow.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/04-thd-snr.svg)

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

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/04-thd-snr.svg)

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
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [v126]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 and 1+ just go into column 5 and are joined inside the column. GND and 1− go together on the top − rail. There are no parts.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, 1000 Hz, Amplitude 1 V |
| Spectrum | Source: Channel 1. **Start 0 Hz, Stop 20 kHz**. Window: Flat-top (to read the amplitude correctly whichever bin the signal falls on, 4-1 and 4-3). Put the Marker in THD and SNR mode |

**Definitions**: THD = √(Σ (sigma) of the squared RMS values of the harmonics of order 2 and up) ÷ RMS value of the fundamental.
SNR = RMS value of the fundamental ÷ (RMS value of the noise excluding the harmonics). Both are expressed in dB.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/04-thd-snr.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 No distortion visible in time (1 kHz, Vpp 2.00 V)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

Fig. 3 is the same signal seen as a time waveform on Scope. Distortion with a THD of about 0.1–1% cannot be seen by eye in the time waveform. That is why it is measured with the harmonic lines of Spectrum.

## Values to check

Calculated values, and theoretical upper limits for comparison.

| Item | Value | Calculation |
| --- | --- | --- |
| theoretical upper limit of SNR set by the Scope ADC (14 bit) (full scale) | 86.0 dB | 6.02 × 14 + 1.76 (theoretical formula of quantization noise for a sine wave filling the ±2.5 V range) |
| the same limit for a sine wave of amplitude 1 V | 78.1 dB | 1 V is 20 log₁₀ (1/2.5) ≈ −7.96 dB below the ±2.5 V full scale, so 86.0 − 8.0 |
| measured SNR (rough guide) | worse than the theoretical limit of 78.1 dB (about 60–75 dB) | the noise and jitter of the Wavegen DAC dominate over the Scope ADC |
| measured THD (rough guide) | about 0.1–1% (−60 to −40 dB) | harmonics from the nonlinearity of the DAC are the main cause |

What it shows:

- **78.1 dB (86.0 dB at full scale) is "the limit Scope can measure", not "how clean Wavegen can be".**
  If the measured SNR is much worse than this, the cause of the degradation is on the Wavegen side
- THD and SNR change when you change Amplitude or frequency. **Lower Amplitude too far and the
  noise floor of the Scope side starts to matter instead**, so the basic rule is to measure filling the range (an amplitude
  close to full scale)
- The THD and SNR measured here become the reference, "distortion produced by the measuring setup alone", to subtract
  in later experiments that put an amplifier or DUT in between (Chapter 9 and others)

## Verification with LTspice (not applicable)

Checked by arithmetic on the theoretical quantization values. The SNR of a full-scale 14 bit sine wave = 6.02 × 14 + 1.76 = 86.0 dB. Amplitude 1 V is 20 log(1 / 2.5) = −7.96 dB below ±2.5 V, so 78.1 dB. This agrees with the values in the text. The measured THD and SNR values (60–75 dB and so on) are rough guides and not a subject for SPICE.

## Sources

Original work. The names and operation of the instruments are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Spectrum section). The formula for ADC quantization noise (6.02N + 1.76) is the standard derivation found in
textbooks on A/D conversion.
