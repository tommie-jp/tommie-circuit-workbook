---
book: analog-discovery
chapter: 3
id: 3-8
title: Differential signal with 2 channels
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 750d4d3340779d2086f18277867aed33121675ce
---

# 3-8 Differential signal with 2 channels

The Wavegen W1 and W2 can run independently or **synchronized and in antiphase**. Make W2 the
180° inversion of W1 and read the difference of the two directly with the Scope differential input (2-4): the
amplitude is twice what you read on one side alone. This is the entry point to why RS-485 and balanced audio use differential signals.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/08-differential-signal.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reading W1 and W2 differentially and single-ended
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  V2: sine 5,1 5,3 l=$\mathrm{W2}$
  M2: voltmeter 3,1 3,3 l=$\mathrm{CH2}$
  M1: voltmeter 4,5 6,5 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 4,1 -- 4,5
  - 5,1 -- 6,1 -- 6,5
  - 1,3 -- 3,3 -- 5,3
```

</details>

- V1 (W1) and V2 (W2) are two single-ended outputs that share the same GND. CH2 (M2) reads W1
  against GND (an ordinary single-ended reading)
- CH1 (M1) is a differential reading with **`1+` on W1 and `1-` on W2**. If W2 is the
  inversion (antiphase) of W1, CH1 = W1 − W2 = W1 − (−W1) = 2×W1

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/breadboard/08-differential-signal.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 W1 and W2, differential and single-ended
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 2+, 1-, W2, 2-]
wires:
  - AD.GND -- -t2 black
  - AD.W1 -- a7 yellow
  - AD.W2 -- a15 green
  - AD.1+ -- b7 orange
  - AD.1- -- b15 purple
  - AD.2+ -- c7 blue
  - AD.2- -- -t18 black
```

</details>

Bring out W1 (column 7) and W2 (column 15) and connect `1+`/`1-` differentially across these two.
Take `2+` from column 7 as W1 (another hole) for the single-ended comparison.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, 1 kHz, Amplitude 1 V, Offset 0 V, Phase 0°. W2: Sine, 1 kHz, Amplitude 1 V, Offset 0 V, **synchronized to W1, Phase 180°** |
| Scope | CH1 (differential): DC coupled, Range 1 V/div. CH2 (single-ended): DC coupled, Range 1 V/div (the same as CH1, to see the factor of 2) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/08-differential-signal.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Differential CH1 is twice CH2 (both 1 V/div)
time: 200us/div
trigger: ch2 rising 0V
ch1: {wave: sine 1kHz 2V, range: 1V/div}
ch2: {wave: sine 1kHz 1V, range: 1V/div}
measure: [vpp, freq]
```

</details>

## Values to check

Calculated values. W2(t) = 1 V×sin(ωt + 180°) = −1 V×sin(ωt) = −W1(t), with ω (omega).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CH2 (W1 alone, single-ended) | amplitude 1.00 V, 2.00 Vpp | the W1 Amplitude as it is |
| CH1 (differential, W1 − W2) | amplitude 2.00 V, 4.00 Vpp | W2 is the inversion of W1, so it doubles |
| Ratio CH1 ÷ CH2 | 2.00 times (+6.02 dB) | the effect of the differential combination. The amplitude setting of each output is unchanged |

What this shows:

- **A differential input reads "the voltage difference between two wires" as it is** (the same mechanism as reading
  across 1 Ω in 2-4). Here both wires are Wavegen outputs, so lining up the phases is enough to
  build the amplitude
- If the two wires picked up the same noise by the same amount (common-mode noise), taking the difference
  cancels that noise. This is the root of the idea of CMRR later on (Chapter 9)
- The "difference" of a Math channel (2-6) can make the same CH1 − CH2 waveform, but that is the difference
  **after calculation**. A differential input with `1+`/`1-` connected directly, as here, has the AD3 take the
  difference in hardware before recording, so it acts before Math does

## Verification with LTspice (not applicable)

W2 = −W1 (phase 180°), so the differential CH1 = W1 − W2 = 2 × W1, amplitude 2.00 V (4.00 Vpp), ratio 2.00 times = +6.02 dB. As the arithmetic says.

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen section).
