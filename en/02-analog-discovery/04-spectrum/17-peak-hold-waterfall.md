---
book: analog-discovery
chapter: 4
id: 4-17
title: Peak Hold and Waterfall
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: —
ja: 2d74d7b1971d25ac4ddc07cb10338787a3653517
---

# 4-17 Peak Hold and Waterfall

An FFT screen shows only the spectrum of "now", one capture (capture time T). A signal whose frequency moves (a sweep, hopping, a wandering oscillator circuit)
shows up only as the single line of that moment. So two ways of displaying are used.

- **Peak hold** (holding the maximum): at each capture, keep the maximum at each frequency. The range the signal moved over remains as a "band". The same as MAX HOLD on the tinySA
- **Waterfall** (spectrogram): with frequency across and time down, stack the captures one row at a time. It keeps **when** the frequency was where

Make a sine wave with the Sweep of W1 (3-2) that moves from 4 kHz to 7 kHz over 10 s, and compare it with the two.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/17-peak-hold-waterfall.svg)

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
| Wavegen | W1: Sine, Amplitude 1 V. Sweep: Start 4 kHz, Stop 7 kHz, Time 10 s, Type Linear, repeating |
| Scope | Time 100 µs/div (microseconds), Trigger: rising edge of CH1 at 0 V |
| Spectrum | Source: Channel 1. Start 3 kHz, Stop 8 kHz, 1024 FFT points, Window: Flat-top. Unit: dBm. Switch the trace type between "now" (normal) and "hold the maximum" |

The names of the Spectrum trace types (hold the maximum, average and so on) and whether a waterfall (spectrogram) display exists differ between versions of WaveForms (a rough guide).
In a version without a waterfall display, line the captures up and draw them with Script or the SDK (Chapter 11).

**Choose settings in which the frequency does not move too much during a capture.** Taking the sample rate of the figure as Stop × 2.56 = 20.48 kHz (a rough guide, 4-11),
the capture time of 1024 points is T = 50 ms, during which the frequency moves only 300 Hz/s × 50 ms = 15 Hz, less than the bin width of 20 Hz.
With 8192 points (T = 400 ms, a move of 120 Hz), the peak gets fat and reads low.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/17-peak-hold-waterfall.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 2 Max hold, 4 to 7 kHz band at +10 dBm (blue is now)
device: ad3
sweep: 3kHz-8kHz
samples: 1024
window: flattop
unit: dBm
ref: 20dBm
signal: sine 5.5kHz 1V
hold: sine 4kHz..7kHz/100Hz 1V
markers: [4kHz, 5.54kHz, 7kHz]
```

</details>

Fig. 2 draws the hold with 31 captures every 100 Hz, so the top of the band has bumps of about 4 dB (M2 is at a dip, 5.54 kHz, +6.17 dBm).
The real sweep advances only 15 Hz per capture, so the top of the band is nearly flat.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/graph/17-peak-hold-waterfall.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 Waterfall trace, 4 kHz up to 7 kHz in 10 s, then back
x: Time s 0..20
y: Frequency Hz 3k..8k
lines:
  W1 frequency Hz:
    - 0 4k
    - 10 7k
    - 10.01 4k
    - 20 7k
notes:
  - mark 5
```

</details>

Fig. 3 is not a waterfall screen but an x-y graph of the line that stays bright on it (pairs of time and frequency).
One row of the waterfall is one capture (50 ms), so a 10 s sweep becomes a slanted line of 200 rows.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/17-peak-hold-waterfall.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 At one instant W1 is a single sine (5.5 kHz here)
time: 100us/div
trigger: ch1 rising 0V
ch1: {wave: sine 5.5kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

The Frequency reading of Scope moves through 4–7 kHz as the sweep goes on. Fig. 4 draws one instant of it (5 s from the start of the sweep).

## Values to check

Calculated values.

| Item | Value | Calculation |
| --- | --- | --- |
| sweep rate | 300 Hz/s | (7 kHz − 4 kHz) ÷ 10 s |
| capture time T of one capture (1024 points) | 50 ms | 1024 ÷ 20.48 kHz |
| frequency moved during T | 15 Hz | 300 Hz/s × 50 ms. Less than the bin width of 20 Hz |
| height of the held band | +10.00 dBm | sine of amplitude 1 V |
| width of the band | 4–7 kHz (3 kHz) | Start and Stop of Sweep |
| "now" trace | one line at +10.00 dBm | blue in Fig. 2 |
| frequency after 5 s | 5.5 kHz | 4 kHz + 300 Hz/s × 5 s (mark in Fig. 3, Fig. 4) |
| number of waterfall rows (one sweep) | 200 rows | 10 s ÷ 50 ms |

What it shows:

- **Peak hold keeps "how far it moved", and the waterfall keeps "when it was where".** Look at the width of the frequency wander of an oscillator circuit (4-18) with peak hold,
  and at the way it wanders (slowly or quickly) with the waterfall
- Peak hold keeps only the maximum since it was switched on, so a large line that appeared only once does not disappear either. Reset it before reading
- Averaging (4-5) is the opposite of peak hold: a moving line gets lower and wider with averaging. Do not average a signal whose frequency moves
- The capture time T is also the vertical step of the waterfall. More points make frequency finer and time coarser (the same trade-off as 4-11)

## Verification with LTspice (not applicable)

The circuit is a single wire, not a subject for SPICE. Checked by arithmetic on the instrument settings. Sweep rate 3 kHz ÷ 10 s = 300 Hz/s, T = 1024 ÷ 20.48 kHz = 50.0 ms,
frequency moved 300 × 0.05 = 15 Hz, after 5 s it is 4000 + 1500 = 5500 Hz, number of rows 10 ÷ 0.05 = 200. The `check` reading of Fig. 2 is +10.00 dBm at the edge of the held band,
and the mark of Fig. 3 is 5.50 kHz at 5 s, which agrees with the text.

## Sources

Original work. The names and operation of the instruments are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen and Spectrum sections).

Reference: [Spectrogram (Wikipedia)](https://en.wikipedia.org/wiki/Spectrogram)
