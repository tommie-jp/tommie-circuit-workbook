---
book: analog-discovery
chapter: 1
id: 1-7
title: Synchronizing the two channels of the signal generator, and the phase difference
tier: 100
source: 自作
board: BB
ja: d0a7394caaae6c3b66e80a72d3332494dd123572
---

# 1-7 Synchronizing the two channels of the signal generator, and the phase difference

`W1` and `W2` of Wavegen are **made from the same internal clock**, so with the same frequency they keep
putting out a fixed phase difference (unlike two separate signal generators, the phase does not
slowly drift). Here `W1` is the reference and `W2` gets a phase difference, which is read as a time difference
with the oscilloscope cursors. Viewing it as a Lissajous figure in XY mode is covered
in 2-5.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/07-wavegen-2ch-phase.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 and W2 tied straight to CH1 and CH2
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

There are no external parts: a loopback of `W1` → `1+` and `W2` → `2+` with a common GND (the same wiring as 2-5).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/breadboard/07-wavegen-2ch-phase.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (W1 to 1+, W2 to 2+)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 2+, W2, 1-, 2-]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.W2 -- a8 green
  - AD.2+ -- b8 blue
  - AD.GND -- -t3 black
  - AD.1- -- -t10 black
  - AD.2- -- -t12 black
```

</details>

Plug W1 and 1+ into column 5 and W2 and 2+ into column 8; each pair is joined inside its column. GND, 1− and 2− are gathered on the top − rail. There are no parts, and no power supply is used.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, 10 kHz, amplitude 1 V, phase 0° |
| Wavegen (W2) | Sine, 10 kHz, amplitude 1 V, phase 90° |
| Scope (CH1, CH2) | DC, Time/div about 20 µs (microseconds) |
| Cursors | Put two vertical cursors in X (time) mode |

Figs. 3 and 4 below use the same Time/div and V/div; only the frequency differs. The 90° phase of W2 is
in the **leading** direction from W1, so CH2 crosses 0 V upward to the left of CH1 (at an earlier time).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/scope/07-wavegen-2ch-phase-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 10 kHz — CH2 crosses 0 V 25.0 µs early (90°)
time: 20us/div
trigger: ch1 rising 0V
ch1: {wave: sine 10kHz 1V, range: 500mV/div}
ch2: {wave: sine 10kHz 1V phase 90deg, range: 500mV/div}
cursors: [-25us, 0]
measure: [freq, phase]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/scope/07-wavegen-2ch-phase-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 20 kHz — gap shrinks to 12.5 µs, still 90°
time: 20us/div
trigger: ch1 rising 0V
ch1: {wave: sine 20kHz 1V, range: 500mV/div}
ch2: {wave: sine 20kHz 1V phase 90deg, range: 500mV/div}
cursors: [-12.5us, 0]
measure: [freq, phase]
```

</details>

## Values to check

The period is T = 1 / 10 kHz = **100 µs**. A phase difference of 90° is a quarter period.

| Measure | Expected value (calculated) | What it shows |
| --- | --- | --- |
| Time difference between the rising edge of CH1 (the moment it crosses 0 V upward) and the same rising edge of CH2 | 25.0 µs (= 100 µs × 90/360) | The 90° phase difference appears as a time difference |
| Change the phase of W2 to 180° | Time difference 50.0 µs (half a period). CH2 looks like CH1 turned upside down | Opposite phase |
| Change both W1 and W2 to 20 kHz (phase unchanged) | The time difference **shrinks** to 12.5 µs (= 50 µs × 90/360), but the phase difference stays 90° | The two channels come from the same clock, so the phase relation (the angle) is kept when the frequency changes. The time difference only changes in proportion to the period |
| Stop and Run again | The phase difference does not change | Unlike separate free-running signal generators, the common clock keeps the relation from slipping at each restart |

## Verification with LTspice (not applicable)

A loopback of two ideal generators, checked by arithmetic. The period is T = 1 / 10 kHz = 100 µs. The time difference for a 90° phase difference is 100 µs × 90 / 360 = 25.0 µs, 50.0 µs for 180°. At 20 kHz the period is 50 µs, so 50 µs × 90 / 360 = 12.5 µs. This agrees with the cursors of Figs. 3 and 4 (−25 µs, −12.5 µs).

## Sources

Original work.

See also: [WaveForms Wavegen (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-waveform-generator), [Phase (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/位相), [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope)
