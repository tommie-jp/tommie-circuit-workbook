---
book: analog-discovery
chapter: 2
id: 2-5
title: XY display — Lissajous figures
tier: 50
source: 自作
board: BB
ja: fcd46062aceae8bd92875d034ad133aa76e2899a
---

# 2-5 XY display — Lissajous figures

Switch the Scope from the time axis to the **XY display** (CH1 on the horizontal axis, CH2 on the vertical axis), and
the phase relation of two waveforms appears as a figure. Set the two Wavegen channels `W1` and `W2` to
the same frequency with a 90° phase difference to draw a circle.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/05-xy-lissajous.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 and W2 straight to CH1 and CH2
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

There are no external parts. It is a loopback: `W1`→`1+`, `W2`→`2+`, with a common GND.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/05-xy-lissajous.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (W1 → 1+, W2 → 2+)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 1-, 2+, W2, 2-]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.W2 -- a9 green
  - AD.2+ -- b9 blue
  - AD.GND -- -t3 black
  - AD.1- -- -t7 black
  - AD.2- -- -t11 black
```

</details>

Plug W1 and 1+ into column 5, and W2 and 2+ into column 9. GND, 1− and 2− are gathered on the top − rail. There are no parts.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, 1 kHz, amplitude 1 V, phase 0° |
| Wavegen (W2) | Sine, 1 kHz, amplitude 1 V, phase 90° |
| Scope | Switch the display mode to **XY**, X = CH1, Y = CH2 |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/05-xy-lissajous-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 90° apart, same amplitude, a circle
view: xy
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 1kHz 1V phase 90deg, range: 500mV/div}
xy: ch1 ch2
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/05-xy-lissajous-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 In phase (0°), a line rising to the right
view: xy
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 1kHz 1V, range: 500mV/div}
xy: ch1 ch2
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/05-xy-lissajous-3.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 W2 at 2 kHz (1 to 2) gives a figure eight
view: xy
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 2kHz 1V, range: 500mV/div}
xy: ch1 ch2
```

</details>

## Values to check

| Setting | What you see | What it shows |
| --- | --- | --- |
| Same frequency, 90° phase difference, same amplitude | **a circle** | two sine waves 90° apart draw a circle (calculated: x = sin θ (theta), y = sin(θ+90°) = cos θ, so x² + y² = 1) |
| Set the phase difference to 0° | a **straight line** rising to the right | in phase, XY is just a straight line |
| Set the phase difference to 180° | a **straight line** falling to the right | out of phase it is also a straight line (with the opposite slope) |
| Set the W2 frequency to twice W1 | **a figure eight (a Lissajous figure)** | the typical shape for a frequency ratio of 1:2. The simpler the integer ratio, the steadier the figure |

## Verification with LTspice (not applicable)

That two sine waves of the same amplitude 90° apart make a circle was checked from x = sin θ, y = sin(θ + 90°) = cos θ, giving x² + y² = 1 (arithmetic). A phase of 0° is the line y = x, and 180° is the line y = −x. As in the text.

## Sources

Original work.

See also: [Lissajous curve (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/リサジュー図形), [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope), [WaveForms Wavegen (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-waveform-generator)
