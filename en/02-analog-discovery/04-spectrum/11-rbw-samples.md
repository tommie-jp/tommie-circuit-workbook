---
book: analog-discovery
chapter: 4
id: 4-11
title: Resolution Bandwidth and Number of Samples
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: —
ja: 38ff1543f4ea36660412c0906f6196c09f53f428
---

# 4-11 Resolution Bandwidth and Number of Samples

What decides "whether two close lines can be seen separately" on an FFT screen is the **resolution bandwidth (RBW)**:
RBW = ENBW of the window (in bins) × bin width, and bin width = sample rate f<sub>s</sub> ÷ number of FFT points N.
As seen in 4-6, the power to separate is set by **the capture time T = N ÷ f<sub>s</sub>**.
This exercise uses three lines 100 Hz apart (the carrier and sidebands of an AM wave), changes the number of points and the window,
and checks by numbers "where they separate". More points separate them, but one screen takes longer to update.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/11-rbw-samples.svg)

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

No wiring diagram is given. No board is used: W1 and 1+ are simply joined directly with the supplied wires (GND and 1− to GND), connected the same way as Fig. 2 of 0-3.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Carrier Sine **10 kHz**, Amplitude 1 V. AM: Modulation Sine **100 Hz**, Depth **50%** (made the same way as 3-3 and 4-7) |
| Spectrum | Source: Channel 1. **Start 9.5 kHz, Stop 10.5 kHz**. Change the number of FFT points N through 1024, 2048, 4096 and 8192. Change Window between Flat-top and Hann. Unit: dBm |
| Scope | Time 2 ms/div, Trigger: synchronized to Wavegen (W1) |

The AM wave has one sideband (amplitude 0.25 V, −2.04 dBm) on each side of the 10 kHz carrier (+10.00 dBm), ±100 Hz away (4-7).
The figures are drawn with a sample rate of f<sub>s</sub> = Stop × 2.56 = 26.88 kHz (a rough guide).
As in 4-1, the f<sub>s</sub> of the AD3 is rounded to the system clock divided by an integer, so read the bin width from the screen.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/11-rbw-samples-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 2 Flat-top, 1024 pts — RBW 99 Hz merges the three
device: ad3
sweep: 9.5kHz-10.5kHz
samples: 1024
window: flattop
unit: dBm
ref: 15dBm
signal:
  - sine 10kHz 1V
  - sine 9.9kHz 0.25V
  - sine 10.1kHz 0.25V
markers: [10kHz, 9.9kHz, 10.05kHz]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/11-rbw-samples-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Hann, 1024 pts — RBW 39 Hz splits them, with dips
device: ad3
sweep: 9.5kHz-10.5kHz
samples: 1024
window: hann
unit: dBm
ref: 15dBm
signal:
  - sine 10kHz 1V
  - sine 9.9kHz 0.25V
  - sine 10.1kHz 0.25V
markers: [10kHz, 9.9kHz, 10.05kHz]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/11-rbw-samples-3.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 Flat-top, 8192 pts — RBW 12 Hz, dips to the floor
device: ad3
sweep: 9.5kHz-10.5kHz
samples: 8192
window: flattop
unit: dBm
ref: 15dBm
signal:
  - sine 10kHz 1V
  - sine 9.9kHz 0.25V
  - sine 10.1kHz 0.25V
markers: [10kHz, 9.9kHz, 10.05kHz]
```

</details>

The markers are on the carrier (M1), the lower sideband (M2), and 10.05 kHz halfway between the carrier and the upper sideband (M3, the depth of the dip).
In Fig. 2, M3 is almost as high as the carrier and there is no dip.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/11-rbw-samples.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 Same AM in time, 100 Hz envelope 0.5 to 1.5 V
time: 2ms/div
trigger: ch1 rising 0V
ch1: {wave: = 1V * (1 + 0.5 * cos(2 * pi * 100Hz * t)) * cos(2 * pi * 10kHz * t), range: 500mV/div}
cursors: [0, 10ms]
measure: [vmax]
```

</details>

The cursor spacing of 10 ms is one period of the envelope (100 Hz). It is the same number as the 100 Hz sideband spacing of Figs. 2–4.

## Values to check

Calculated values (f<sub>s</sub> = 26.88 kHz, ENBW 3.77 bins for Flat-top and 1.50 bins for Hann, 4-3).
The "dip" is the reading at 10.05 kHz: how many dB it falls from the carrier's +10.00 dBm.

| N | Window | Bin width | RBW | Capture time T | Reading at 10.05 kHz | Separates into three? |
| --- | --- | --- | --- | --- | --- | --- |
| 1024 | Flat-top | 26.25 Hz | 99.0 Hz | 38.1 ms | about +8 dBm | no (Fig. 2) |
| 1024 | Hann | 26.25 Hz | 39.4 Hz | 38.1 ms | −24 to −30 dBm (changes with the bin position) | yes (Fig. 3) |
| 2048 | Flat-top | 13.13 Hz | 49.5 Hz | 76.2 ms | about −19 dBm | yes (shallow dip) |
| 4096 | Flat-top | 6.56 Hz | 24.7 Hz | 152 ms | down to the floor | yes |
| 8192 | Flat-top | 3.28 Hz | 12.4 Hz | 305 ms | down to the floor | yes (Fig. 4) |

| Item | Value | Calculation |
| --- | --- | --- |
| carrier | +10.00 dBm | sine of amplitude 1 V |
| sidebands | −2.04 dBm (−12.04 dB from the carrier) | amplitude 1 V × 0.5 ÷ 2 = 0.25 V |
| rough guide for separation | spacing ≥ about 2 × RBW | to separate 100 Hz with Flat-top, RBW ≤ 50 Hz, N ≥ 2048 |

What it shows:

- **Bin width and RBW are different numbers.** Flat-top has an ENBW of 3.77 bins, so even with a bin width of 26 Hz it cannot separate a spacing of 100 Hz.
  With the same 1024 points, Hann makes the RBW 2.5 times smaller and the lines separate into three (accepting the amplitude-reading error of 4-3)
- **Doubling N halves the RBW and doubles the capture time T.** At 8192 points one screen takes 0.3 s, and following a moving signal gets slower.
  The basic rule is to choose the smallest N that separates the spacing you want to see
- The power to separate is set by T alone and does not change if you narrow Start and Stop to magnify the display (4-6).
  Conversely, lowering Stop lowers f<sub>s</sub>, so with the same N, T gets longer and the RBW narrower
- The height of the noise floor also changes with the RBW. The power of white noise in one bin is proportional to the RBW, so halving the RBW lowers the floor by 3 dB (used in 4-13)

## Verification with LTspice (not applicable)

Checked by arithmetic on the instrument settings and a numerical FFT (Python numpy and scipy). This is not a subject for LTspice.
An AM wave (10 kHz, 100 Hz, 50%) was taken as N points at f<sub>s</sub> = 26.88 kHz, the window was applied, and it was read with 16 times zero padding.

<details><summary>Results table</summary>

| Item | Value in the text | Numerical FFT | Verdict |
| --- | --- | --- | --- |
| ENBW (Flat-top / Hann) | 3.77 / 1.50 bins | 3.77 / 1.50 bins | Agrees |
| 10.05 kHz with 1024 points, Flat-top | about +8 dBm | +8.37 dBm (reading in Fig. 2 +7.87 dBm) | Agrees |
| 10.05 kHz with 1024 points, Hann | −24 to −30 dBm | −23.97 dBm (reading in Fig. 3, on a bin, −30.43 dBm) | Agrees |
| 10.05 kHz with 2048 points, Flat-top | about −19 dBm | −19.00 dBm | Agrees |
| sidebands with 8192 points, Flat-top | −2.04 dBm | −2.04 dBm | Agrees |
| T with 8192 points | 305 ms | 304.8 ms | Agrees |

</details>

## Sources

Original work. The names and operation of the instruments are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Spectrum section). The ENBW of the windows are standard values found in signal-processing textbooks.

Reference: [Window function (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/窓関数)
