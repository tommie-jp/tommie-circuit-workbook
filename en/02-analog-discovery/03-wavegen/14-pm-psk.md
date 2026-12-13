---
book: analog-discovery
chapter: 3
id: 3-14
title: Phase modulation and PSK
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: —
ja: e1e79450648006f3068ee749f854070ee371acef
---

# 3-14 Phase modulation and PSK

AM (3-3, 3-13) moved the amplitude with the modulating signal, and FM moved the frequency. **PM (phase modulation)** moves the **phase** of the carrier.
The AD3 Wavegen can also select phase as the modulation (the specification says "modulation (phase, AM, FM)").
With a sine as the modulating signal the phase sways smoothly; with a square wave the phase jumps between two values.
The latter is **BPSK** (binary phase-shift keying), the basis of digital radio: it represents bit 0 and bit 1 by the direction of the carrier (phase 180° apart).
Phase cannot be read from a single wave, so W2 puts out an unmodulated carrier of the same frequency as the **reference**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/14-pm-psk.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 (modulated) to CH1, W2 (reference) to CH2
parts:
  W1: sine 1,1 1,3 1
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  W2: sine 5,1 5,3 1
  M2: voltmeter 7,1 7,3 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 5,1 -- 7,1
  - 1,3 -- 3,3 -- 5,3 -- 7,3
```

</details>

The wiring diagram is the same as Fig. 2 of 1-7 (W1 and 1+, and W2 and 2+, each in the same column; GND, 1− and 2− to the − rail). This exercise reuses the previous wiring as it is and only adds a way of measuring, so the figure is not repeated.

## Instrument settings

| Instrument | Setting (PM) | Setting (BPSK) |
| --- | --- | --- |
| Wavegen W1 | Carrier Sine 10 kHz, Amplitude 1 V. Modulation PM: Sine 100 Hz, deviation 57.3° (1 rad) | Same carrier. Modulation PM: **Square 1 kHz**, deviation **90°** |
| Wavegen W2 | Sine 10 kHz, Amplitude 1 V, no modulation. Synchronized with W1 (1-7) | Same |
| Scope | CH1 and CH2: Range 500 mV/div. Time 20 µs/div. Trigger CH2 rising edge 0 V | Time 100 µs/div, same trigger, position −3 div |
| Spectrum | — | Source CH1, Start 0 Hz, Stop 20 kHz, Window Flat-top, unit dBm |

Whether the PM deviation is written in degrees or rad, and whether a square-wave modulation gives ±90° or 0–90°, may differ between WaveForms versions (**rough guide**).
Using CH2 as the reference, adjust the deviation so that the two BPSK phases are 180° apart.
If W1 and W2 are not synchronized, the phase difference from the reference drifts little by little and cannot be read.

**PM (sine modulation)**: the phase sways between ±57.3° at 100 Hz. Overlay CH1 on CH2: the zero crossings of CH1 move ahead of and behind those of CH2 by
up to 57.3 / 360 × 100 µs = 15.9 µs, and return every 10 ms. A sway of phase is also a sway of instantaneous frequency;
the deviation is Δf (delta) = β (beta) f<sub>m</sub> = 1 × 100 Hz = 100 Hz. PM and FM differ only in whether the modulating signal is differentiated or integrated, and with a sine modulation they cannot be told apart.

**BPSK**: while the modulating square wave is +1, CH1 leads CH2 by 90°; while it is −1, CH1 lags by 90°. At the boundary CH1 reverses direction (Fig. 2).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/14-pm-psk.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 BPSK — CH1 flips every 500 µs (CH2 is the reference)
time: 100us/div
trigger: ch2 rising 0V at -3div
ch1: {wave: "= 1V * clip(1000 * sin(2 * pi * 1kHz * t), -1, 1) * cos(2 * pi * 10kHz * t)", range: 500mV/div, position: 2div}
ch2: {wave: sine 10kHz 1V, range: 500mV/div, position: -2div}
cursors: [0, 500us]
measure: [vpp]
```

</details>

The BPSK spectrum has no carrier (10 kHz); odd-order lines stand at ±1 kHz, ±3 kHz, ±5 kHz … (Fig. 3).
The alternating bit sequence 1010… is a 1 kHz square wave, so the odd harmonics of the square wave (4-2) are copied to both sides of the carrier.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/spectrum/14-pm-psk.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 BPSK 1010… — no carrier, lines at 10 ± 1, 3, 5 kHz
device: ad3
sweep: 0-20kHz
samples: 32768
window: flattop
unit: dBm
ref: 13dBm
signal:
  - sine 9kHz 0.6366V
  - sine 11kHz 0.6366V
  - sine 7kHz 0.21221V
  - sine 13kHz 0.21221V
  - sine 5kHz 0.1273V
  - sine 15kHz 0.1273V
markers: [11kHz, 13kHz, 15kHz, 10kHz]
```

</details>

## Values to check

Calculated values. dBm is converted with 50 Ω as the reference (as in 4-7).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| PM: largest shift between the zero crossings of CH1 and CH2 | ±15.9 µs (±57.3°) | deviation 1 rad. Can also be read with Phase in the Measure of 2-2 |
| PM: carrier in the spectrum | 0.765 V (+7.68 dBm) | PM with β = 1 rad is J<sub>0</sub>(1) = 0.765 times. Same shape as FM in 4-8 |
| PM: one sideband 100 Hz away | 0.440 V (+2.87 dBm) | J<sub>1</sub>(1) = 0.440 times |
| BPSK: reversal of CH1 | every 500 µs (between the cursors of Fig. 2) | 1 bit = 500 µs (1010… at 2000 bit/s) |
| BPSK: line at 10 kHz | none | the phase spends equal time at +90° and −90°, so the average carrier cancels |
| BPSK: 9 kHz and 11 kHz | 0.637 V each (+6.08 dBm, −3.92 dB relative to a 1 V carrier) | half each of the square-wave fundamental 4/π (pi) |
| BPSK: 7 and 13 kHz / 5 and 15 kHz | 0.212 V (−3.46 dBm) / 0.127 V (−7.90 dBm) | falling as 1/3 and 1/5 |

What this shows:

- **BPSK is the same as "a square wave (±1) multiplied by the carrier"**. A jump of ±90° in phase is sin(ωt (omega) ± 90°) = ±cos ωt, a reversal of direction.
  The amplitude does not change, so the Scope Vpp stays at 2.00 V (Fig. 2)
- Adding up the power of all the lines gives back the power of one unmodulated carrier (+10.00 dBm). Modulation only redistributes the power over frequency
- In real radio the high orders of the square wave widen the bandwidth, so the bit boundaries are smoothed before modulation (band limiting).
  With the Wavegen you can try this by replacing the Square modulation with a rounded Custom wave (3-4) (**not verified**)

## Verification with LTspice (not applicable)

Checked by the arithmetic of the modulation (the circuit only connects W1 and W2 directly to CH1 and CH2). The PM zero-crossing shift is 57.3° / 360° × 100 µs = 15.9 µs;
the sidebands are J<sub>0</sub>(1) = 0.7652 and J<sub>1</sub>(1) = 0.4401, giving 10 + 20 log 0.7652 = +7.68 dBm and 10 + 20 log 0.4401 = +2.87 dBm.
The BPSK lines are (2/π)/k = 0.6366, 0.2122 and 0.1273 V (k = 1, 3, 5), that is +6.08, −3.46 and −7.90 dBm.
The power sum Σ (sigma) 2 × (2/(πk))<sup>2</sup> / 2 over odd k converges to 1 (8/π<sup>2</sup> × π<sup>2</sup>/8 = 1). These agree with the table in the text.

## Sources

Original work. Instrument names and operation from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen section). That the Wavegen has phase modulation is from
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Advanced Waveforms row).
See also: [Phase modulation (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/位相変調), [Phase-shift keying (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/位相偏移変調)
