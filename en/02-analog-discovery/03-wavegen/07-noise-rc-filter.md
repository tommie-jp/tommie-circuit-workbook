---
book: analog-discovery
chapter: 3
id: 3-7
title: Noise waveform and an RC filter
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 2ea6b0ccc2882efb2ce9d7084b3bf3f7455ca408
---

# 3-7 Noise waveform and an RC filter

The Wavegen Function list also has **Noise** (a random-looking waveform). Pass it through the same RC
low-pass filter as in 3-2 and check **how the amount of noise that gets through changes when you change the
cutoff frequency of the filter**. This is groundwork in the time domain before chapter 4 uses the FFT.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/07-noise-rc-filter.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RC low-pass filter (noise passes through it)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  R1: resistor 5,1 7,1 1k
  C1: capacitor 7,1 7,3 100n
  M2: voltmeter 9,1 9,3 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 7,3 -- 9,3
  - 7,1 -- 9,1
```

</details>

The symbol of V1 is a sine source, but in practice you set the Wavegen Function to **Noise** (the same idea as
in 3-1). R1 (1 kΩ) and C1 form the same RC low-pass filter as in 3-2. CH1 is the input (the noise
itself) and CH2 is the output (after the filter).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/breadboard/07-noise-rc-filter.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3
board: half
parts:
  R1: resistor c6 c10 1k
  C1: capacitor c15 c20 100n
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 1-, 2+, 2-]
wires:
  - AD.GND -- -t2 black
  - AD.W1 -- a6 yellow
  - AD.1+ -- b6 orange
  - AD.1- -- -t8 black
  - b10 -- b15 green
  - AD.2+ -- a15 blue
  - AD.2- -- -t18 black
  - a20 -- -t20 black
```

</details>

The wiring is the same as in 3-2 (R1 1 kΩ, C1 100 nF). Later in the measurement you swap C1 for 1 µF.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Function **Noise**, Amplitude 2 V, Frequency 1 MHz (with Noise, Frequency is the DAC update rate (the reference manual in the sources). The noise is regenerated at this rate, so keep it well above f<sub>c</sub>) |
| Scope | CH1 and CH2 both DC coupled, Range about ±2 V. Turn **Persistence** (2-7) on and the width of the band shows the spread of the amplitude. Show **RMS** (AC) in Measure |

Noise is a random waveform and its shape changes with every screen, so it cannot be drawn as an ideal wave. Fig. 3
therefore shows **a single 1.59 kHz sine wave** passed through the two filters. It shows in the time waveform that the
1.59 kHz component of the noise becomes 1/√2 times with filter 1 (C1 = 100 nF) and about 1/10 times with filter 2 (C1 = 1 µF).
CH1 is the input, CH2 the output of filter 1 and CH3 the output of filter 2. All three are at 500 mV/div. CH1 reads 2.00 Vpp, CH2 1.41 Vpp (2.00 × 0.707) and CH3 199 mVpp (2.00 × 0.0996), in agreement with the calculated values.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/07-noise-rc-filter.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 1.59 kHz drops to 0.71 (100 nF) and 0.1 (1 µF)
time: 100us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.59kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | rc 100us, range: 500mV/div}
ch3: {wave: ch1 | rc 1ms, range: 500mV/div}
measure: [vpp]
```

</details>

## Values to check

Calculated values. The **equivalent noise bandwidth (ENBW)** of a first-order RC low-pass filter is ENBW = (π/2) f<sub>c</sub> =
1 / (4RC), with π (pi). It means "white noise passed through this filter has the same power as white noise cut out by an
ideal rectangular filter of width ENBW". It is a property of the filter itself (it does not depend on what the signal is).

| Measure | Expected value (calculated) | What it shows |
| --- | --- | --- |
| f<sub>c</sub> of filter 1 (C1 = 100 nF) | 1.59 kHz (= 1/(2πRC), same as 3-2) | set by R1 and C1 |
| ENBW of filter 1 | **2500 Hz** (= 1/(4×1 kΩ×100 nF)) | the effective bandwidth of the noise that passed this filter |
| f<sub>c</sub> of filter 2 (C1 → 1 µF) | 159 Hz (10 times the C gives 1/10) | |
| ENBW of filter 2 | **250 Hz** | |
| Ratio of CH2 RMS (filter 1 output ÷ filter 2 output) | about **3.16 times (10.0 dB)** = √(2500/250) | the square root of the ENBW ratio. Useful to compare two RC filters fed from the same noise source |

Drawing the gain of both filters in the same figure (Fig. 4) shows that the band that lets noise through narrows by
the factor of 10 in f<sub>c</sub>.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/graph/07-noise-rc-filter.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 C1 = 1 µF cuts fc and the noise band to 1/10
x: Frequency Hz log 10..100k
y: Gain dB -50..5
lines:
  Filter 1 (100 nF) dB: 20*log10(1/sqrt(1+(x/1592)^2))
  Filter 2 (1 µF) dB: 20*log10(1/sqrt(1+(x/159.2)^2))
notes:
  - level -3dB
  - mark 159
  - mark 1.59k
```

</details>

What this shows:

- **The ENBW depends only on RC and can be calculated without knowing what the noise source is (its absolute level).**
  So a **relative value**, the ratio "filter 1 output to filter 2 output", can be checked without
  assuming what distribution and bandwidth the Wavegen Noise really has (not published). The Wavegen output bandwidth
  (12 MHz with the BNC adapter, 9 MHz with the supplied wires (header); 0-5) is far wider than both f<sub>c</sub>,
  so the premise "noise spread flat over a wide band" is reasonable
- The RMS of CH1 (before the filter) should not change whichever C1 you fit. **If it does change, suspect the
  wiring or the load, not the noise source**
- With Persistence (2-7), the band after the filter (CH2) is clearly narrower than before the filter (CH1).
  This is evidence that the high-frequency components were removed and the swing became smaller
- Averaging (Average) of 4-5 cannot be used here. Average assumes "a periodic signal that repeats with the same
  phase". Averaging random noise makes it smaller, noise and all

## Verification with LTspice

`sim/07-noise-rc-filter.cir` passes an ideal white noise source of 1 V/√Hz through R1 1 kΩ + C1 (100 nF / 1 µF) and reads the output noise power ∫|H|² df (AC analysis). What the Wavegen Noise contains (distribution, bandwidth) is not published, so this is a model that assumes white noise, **not a measurement**.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| f<sub>c</sub> of filter 1 (100 nF) | 1.59 kHz | 1591.5 Hz | Match |
| ENBW of filter 1 | 2500 Hz | 2499 Hz | Match |
| f<sub>c</sub> of filter 2 (1 µF) | 159 Hz | 159.15 Hz | Match |
| ENBW of filter 2 | 250 Hz | 249 Hz | Match |
| RMS ratio (filter 1 ÷ 2) | 3.16 times (10.0 dB) | √(2499 / 249) = 3.17 times | Match |
| Attenuation of the 1.59 kHz component | 0.71 times (100 nF), about 0.1 times (1 µF) | −3.01 dB, −20.03 dB (= 0.0996 times) | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen section). ENBW = 1/(4RC) is the standard derivation for a first-order RC low-pass filter.
