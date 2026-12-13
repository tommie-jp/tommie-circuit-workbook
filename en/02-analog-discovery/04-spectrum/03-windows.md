---
book: analog-discovery
chapter: 4
id: 4-3
title: Differences Between Window Functions (Rectangular, Hann, Flat-top)
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 0ad6fc524010408bccc71144ad1542175262f884
---

# 4-3 Differences Between Window Functions (Rectangular, Hann, Flat-top)

Unless the captured length is exactly a whole number of periods, the frequency of an FFT falls off the center of a bin,
**leakage** occurs, and the amplitude reads smaller. A window function changes how this leakage appears. The sample rate of
the AD3 can only be chosen from the system clock (100 MHz by default, adjustable from 50 to 125 MHz)
divided by an integer, so **you cannot decide exactly where in a bin the signal frequency falls**.
4-1 avoided this problem by using Flat-top. Here, with the **theoretical values for the worst placement
(the worst case, off by half a bin)**, compare how much Rectangular, Hann and Flat-top each worsen the
amplitude reading.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/03-windows.svg)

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

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/03-windows.svg)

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
  - AD.W1 -- a5 yellow [h10, v106]
  - AD.1+ -- b5 orange [h-20, v126]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 and 1+ just go into column 5 and are joined inside the column. GND and 1− go together on the top − rail. There are no parts.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, **1000 Hz**, Amplitude 1 V |
| Spectrum | Source: Channel 1. **Start 0 Hz, Stop 20 kHz**. Switch Window in the order Rectangular → Hann → Flat-top. Unit: dBm |

The ideal value is +10.00 dBm, the same as 4-1 (the RMS value of amplitude 1 V). How far the signal actually falls off the bin
depends on the relation between the RBW at that moment and 1000 Hz, and you cannot choose it exactly.
Here, compare with the **theoretical values for the worst case**, "this much even at its worst (off by half a bin)",
how far the amplitude shifts down (scalloping loss).

Figs. 3–5 are screens drawn by making the worst case. With 8192 FFT points the
resolution is 6.25 Hz (1000 Hz falls exactly on bin 160), so the signal is set to 1003.125 Hz,
half a bin off, and only the window is changed, with the screens side by side on the same scale.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/03-windows-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Rectangular — half a bin off drops it to +6.09 dBm
device: ad3
sweep: 0-20kHz
samples: 8192
window: rect
unit: dBm
ref: 13dBm
signal: sine 1003.125Hz 1V
markers: [peak]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/03-windows-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 Hann — +8.58 dBm with the same offset
device: ad3
sweep: 0-20kHz
samples: 8192
window: hann
unit: dBm
ref: 13dBm
signal: sine 1003.125Hz 1V
markers: [peak]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/03-windows-3.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 5 Flat-top — still nearly right at +9.99 dBm
device: ad3
sweep: 0-20kHz
samples: 8192
window: flattop
unit: dBm
ref: 13dBm
signal: sine 1003.125Hz 1V
markers: [peak]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/03-windows.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 6 The worst case 1003.125 Hz looks like any sine
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1003.125Hz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

Fig. 6 is the same signal as Figs. 3–5 seen as a time waveform. The half-bin offset does not show in the time waveform; only when it goes through the FFT does it become a difference in reading from window to window.

## Values to check

Calculated values. The scalloping loss at half a bin off (the worst case) has a fixed value for each window
(the commonly used values).

| Window function | Worst-case loss | Readable amplitude (from the theoretical +10.00 dBm) | ENBW (in bins) |
| --- | --- | --- | --- |
| Rectangular | 3.91 dB | +6.09 dBm | 1.0 |
| Hann | 1.42 dB | +8.58 dBm | 1.5 |
| Flat-top | 0.01 dB (almost none) | +9.99 dBm | about 3.8 |

What it shows:

- **Rectangular has the best resolution (narrowest peak) but the largest amplitude error.**
  Use it only in the rare case where you have confirmed that the signal frequency sits right on a bin
- **Flat-top reads the amplitude almost correctly wherever the bin falls** (hence "flat"-top).
  In exchange the peak spreads (the ENBW is about 3.8 times that of Rectangular), so it is the weakest at separating
  two nearby signals. Use it for calibration, when you want to read the absolute amplitude accurately (such as making
  the reference for THD and SNR in 4-4)
- **Hann is in between.** This balance is why it is used as the default window.
  Even half a bin off, the error stays within 1.42 dB (15% in amplitude)
- The wider the ENBW (equivalent noise bandwidth) of a window, the higher the noise floor looks for the same
  input noise (use it together with the averaging of 4-5)

## Verification with LTspice (not applicable)

The window readings were checked with a numerical FFT (Python, numpy / scipy, 8192 points, signal 1003.125 Hz = half a bin off). This is not a subject for LTspice.

<details><summary>Results table</summary>

| Window | Loss in the text | Numerical FFT reading (theory +10.00 dBm) | ENBW (bins) | Verdict |
| --- | --- | --- | --- | --- |
| Rectangular | 3.91 dB (the 3.92 dB of the tables is the infinite-length value) | +6.09 dBm | 1.0 | Agrees. The table was corrected from +6.08 to +6.09 dBm |
| Hann | 1.42 dB | +8.58 dBm | 1.5 | Agrees |
| Flat-top | 0.01 dB | +9.99 dBm | 3.77 | Agrees. The table was corrected from +9.98 to +9.99 dBm (the same as the value in Fig. 5) |

</details>

Placed at the center of a bin (1000 Hz), all three read +10.00 dBm.

## Sources

Original work. The names and operation of the instruments are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Spectrum section). The scalloping loss and ENBW of the window functions are standard values found in
signal-processing textbooks (Harris, "On the Use of Windows for Harmonic Analysis
with the Discrete Fourier Transform", 1978).
