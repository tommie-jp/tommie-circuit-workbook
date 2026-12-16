---
title: "Side note: viewing the distortion of 3-7 on the spectrum — the fundamental and the third harmonic"
ja: f7676cda513c4adf7f3f9436e446c4a6a77cdd58
---

# Side note: viewing the distortion of 3-7 on the spectrum — the fundamental and the third harmonic

A side note to [3-7 Wien bridge — a sine wave from an op amp](../07-wien-bridge.md). It is not an exercise, so it does not appear in the contents or the progress table.

How flat the top of a waveform is, is hard to tell by eye on the time axis. With Spectrum (FFT) of the AD3, the fundamental and the harmonics can be read side by side in dB.
Point Spectrum at OUT and set the frequency to 0–5 kHz, the window to Flat top (a window that reads amplitude correctly) and the number of points to 32768.
The difference in height between the peak of the fundamental (about 987 Hz) and the peak at 3 times that (about 2.96 kHz) is the size of the distortion.

The screen you should see (calculated values drawn from the same SPICE values as Fig. 3 of 3-7 — fundamental 1.628 V<sub>p</sub>, third harmonic 65.2 mV<sub>p</sub> — not a measurement).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/07-wien-bridge-spectrum/spectrum/README.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 1 Third harmonic about 28 dB below fundamental
device: ad3
sweep: 0-5kHz
samples: 32768
window: flattop
unit: dBm
ref: 23dBm
signal:
  - sine 986.55Hz 1.628V
  - sine 2959.65Hz 65.2mV
markers: [986.55Hz, 2959.65Hz]
```

</details>

- The height of a peak is shown in dBm of power into 50 Ω. The fundamental is about +14.2 dBm and the third harmonic about −13.7 dBm, a difference of about 27.9 dB. This agrees with 65.2 mV ÷ 1.628 V ≈ 4.0 % (a rough guide to the THD)
- The even harmonics (2 and 4 times) hardly appear because D1 and D2 act symmetrically on the positive and negative sides. If the even harmonics stand out, the characteristics of the two diodes are not matched
- The measured third harmonic moves with the spread of D1 and D2 and with variations of the supply. What you look at here is a rough size
