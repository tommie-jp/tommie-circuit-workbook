---
book: analog-discovery
chapter: 2
id: 2-15
title: Comparing against a reference waveform
tier: 100
source: 自作
board: BB
ja: 426d072b277cba274d838f9ca958e67ff527ab18
---

# 2-15 Comparing against a reference waveform

Scope can **freeze a trace as a reference waveform (Reference)** and show it over the live waveform that follows.
Use it to compare by eye: "did the fix really change anything?" or "how does the present setting differ from the
previous one?". Here you save a baseline over a loopback, then change the Wavegen settings and watch the difference.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/15-reference-waveform.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback wiring (same as 0-3)
parts:
  W1: sine 1,1 1,3 1
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/15-reference-waveform.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (W1 to 1+, as in 0-3)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 1-]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 and 1+ go into the same column 5, and GND and 1− are gathered on the top − rail. There are no parts and no power supply is used.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, 1 kHz, amplitude 1 V (the setting at the moment the baseline is saved) |
| Scope (CH1) | DC. Right-click the trace (or use the matching button) to **save it as a Reference** (it stays on screen as a dashed line) |

Figs. 3 and 4 below overlay the saved reference (1 kHz, 1 V) as CH1 and the live waveform as CH2 on the same scale.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/15-reference-waveform-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 1.5 V, 1.5 times taller than the reference
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 1kHz 1.5V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/15-reference-waveform-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 At 1.2 kHz the peaks drift, one period in 5 ms
time: 500us/div
trigger: ch1 rising 0V at -5div
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 1.2kHz 1V, range: 500mV/div}
cursors: [0, 5ms]
measure: [vpp, freq]
```

</details>

## Values to check

The saved reference waveform is a 1 kHz sine with an amplitude of 1 V (2 Vpp). Use it as the baseline and change only
the live trace.

| Setting changed | How the live waveform looks against the reference (dashed) | What it shows |
| --- | --- | --- |
| W1 amplitude to 1.5 V | It overlaps 1.5 times taller than the dashed line (3.0 Vpp) | The difference in amplitude is seen at a glance, faster than reading and comparing numbers |
| W1 amplitude back, frequency to 1.2 kHz | Same height, but the period is shorter, and the peaks drift away from the dashed line as time passes | The 0.2 kHz difference between the two frequencies appears like a "beat". The time for the drift to add up to one period is 1 / (1.2 kHz − 1.0 kHz) = **5 ms (calculated value)** |
| Settings back to the baseline (1 kHz, 1 V) | The live waveform lies exactly on the dashed line | The reference waveform keeps "the state at that moment" as it was, so it serves as a baseline for comparison |

The reference waveform is a snapshot taken at the moment of saving, so it does not move however much you change the
Wavegen or Scope settings afterwards. Use it to compare before and after a repair or adjustment, or to overlay the result of
another experiment (such as the phase difference of 1-7) later.

## Verification with LTspice (not applicable)

An exercise about operating the reference waveform. The arithmetic of the beat, 1 / (1.2 kHz − 1.0 kHz) = 5 ms, agrees with the cursors of Fig. 4 (0 to 5 ms).

## Sources

Original work.

See also: [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope), [Oscilloscope (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/オシロスコープ)
