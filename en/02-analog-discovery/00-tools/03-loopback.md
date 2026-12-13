---
book: analog-discovery
chapter: 0
id: 0-3
title: Loopback — W1 straight to 1+ to check the generator and the oscilloscope
tier: 50
source: 自作
board: BB
ja: ae15308bf1096f4053e26591aa0139bce8dd067c
---

# 0-3 Loopback — W1 straight to 1+ to check the generator and the oscilloscope

Connect the output `W1` of the signal generator (Wavegen) straight to `1+` of the oscilloscope with one
wire. This **loopback**, with no external circuit in between, is the first step for checking that
the Analog Discovery 3 itself, the supplied wires and both instruments work correctly. In later exercises, whenever a value looks wrong,
come back to this wiring first and check.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/circuit/03-loopback.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback wiring
parts:
  W1: sine 1,1 1,3 1
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

Connect W1 (the Wavegen output) directly to M1 (CH1 of the oscilloscope) and make GND common
too. Nothing else is connected.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/breadboard/03-loopback.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3 (W1 straight to 1+)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.W1 -- a5 yellow [h10]
  - AD.1+ -- b5 orange [h-19]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 and 1+ are simply plugged into the same column 5 and are joined inside the column. GND and 1− go together on the top − rail. There are no parts.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, 1 kHz, amplitude 1 V (2 Vpp), offset 0 V |
| Scope (CH1) | DC, Range 500 mV/div (±2 V), Auto trigger |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/scope/03-loopback.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Vpp 2.00 V and 1.000 kHz, as set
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
| Vpp of CH1 | 2.00 V (= twice the 1 V amplitude; calculated) | whether the amplitude matches the generator setting |
| Frequency of CH1 | 1.000 kHz | whether the time bases of the generator and the oscilloscope agree |
| Waveform shape | a clean sine wave without distortion | whether there is a bad wire or contact |

If an off value appears here, suspect **the wire contacts** and **the channel
settings (range, offset)** before any external circuit. In later exercises, too, when a value looks wrong with a circuit
in between, come back to this loopback and confirm that the generator and the oscilloscope themselves
are correct.

## Verification with LTspice (not applicable)

This is a loopback with no external parts, so there is no circuit for SPICE to look at. A sine wave of 1 V amplitude is Vpp 2.00 V (= 2 × 1 V), and the period of 1 kHz is 1.000 ms. These agree with the values in the text.

## Sources

Original work.

See also: [Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf), [WaveForms Wavegen (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-waveform-generator), [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope)
