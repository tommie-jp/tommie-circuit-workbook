---
book: analog-discovery
chapter: 1
id: 1-2
title: Put out a 1 kHz sine wave and view it on the oscilloscope (the first trace)
tier: 50
source: 自作 (公式は Digilent Using the Oscilloscope ガイド)
board: BB
ja: 37e289b7efe3996f2d92caa1b5a5410c8fe2c0cf
---

# 1-2 Put out a 1 kHz sine wave and view it on the oscilloscope (the first trace)

Make a sine wave with Wavegen (the waveform generator), pass it through a load actually built on the breadboard,
and view it with Scope (the oscilloscope). The difference from the loopback of 0-3 is that **a real
part (a resistor) sits in between**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/02-first-sine.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Make a sine wave and measure it
parts:
  W1: sine 1,1 1,3 1
  R1: resistor 3,1 3,3 1k
  M1: voltmeter 5,1 5,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 5,3
```

</details>

Connect the load R1 (1 kΩ (kilohm)) to W1 (`W1` of Wavegen), and read across R1 (= the output of W1
itself) with CH1.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/breadboard/02-first-sine.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Measuring a sine wave on the breadboard
board: half
parts:
  R1: resistor c5 c10 1k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, W1, 1-, GND]
wires:
  - AD.W1 -- b5 yellow
  - AD.GND -- b10 black
  - AD.1+ -- a5 orange
  - AD.1- -- a10 black
```

</details>

- R1 is the load between W1 and GND. Column 5 is the W1 side, column 10 the GND side
- CH1 (`1+` / `1-`) goes across R1, plugged into other holes of columns 5 and 10
  (the holes of a column are connected inside, so it need not share a hole with a pin of R1)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, 1 kHz, amplitude 1 V (2 Vpp), offset 0 V |
| Scope (CH1) | DC, Range about ±2 V, Auto trigger, Time/div about 0.2 ms (two periods on the screen) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/scope/02-first-sine.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Across R1 — 2.00 Vpp, 1.00 ms between cursors
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
cursors: [0, 1ms]
measure: [vpp, freq]
```

</details>

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Vpp of CH1 | 2.00 V (calculated; twice the 1 V amplitude) | The amplitude does not change with the 1 kΩ load connected (the output impedance of Wavegen is small enough compared with 1 kΩ) |
| Frequency of CH1 | 1.000 kHz | Changing Time/div only stretches or shrinks the display; the value does not change |
| Time of one period | 1.00 ms (= 1 / 1 kHz) | Read with the cursors or the automatic measurements (2-2) |

## Verification with LTspice (not applicable)

Only an ideal generator (output resistance 0 Ω) and a 1 kΩ resistor: there is no circuit to look at in SPICE. The output impedance of W1 is small enough compared with 1 kΩ (3-5), so the 1 V amplitude does not change with the load connected: 2.00 Vpp, period 1 / 1 kHz = 1.00 ms. This agrees with the values in the text.

## Sources

Original work. The instrument names and operation are from Digilent's
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope).
