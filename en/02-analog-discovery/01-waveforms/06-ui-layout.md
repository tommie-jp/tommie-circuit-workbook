---
book: analog-discovery
chapter: 1
id: 1-6
title: The screen layout — instrument windows, Run / Stop / Single, Help
tier: 50
source: 自作
board: BB
ja: faec0fe59000580f64a63d9e849f1220235d0660
---

# 1-6 The screen layout — instrument windows, Run / Stop / Single, Help

An exercise to get used to the WaveForms screen itself. With the loopback of 0-3 on the screen,
check **how to open and arrange instrument windows** and the difference between **Run / Stop / Single**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/06-ui-layout.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback wiring (as in 0-3)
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

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/breadboard/06-ui-layout.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3 (W1 tied to 1+)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.W1 -- a5 yellow [h10, v106]
  - AD.1+ -- b5 orange [h-20, v126]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

The wiring is the same as 0-3. Plug W1 and 1+ into column 5, and gather GND and 1− on the top − rail.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, 1 kHz, amplitude 1 V |
| Scope (CH1) | DC, Auto trigger |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/scope/06-ui-layout.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Running — 1 kHz, 2.00 Vpp (Stop freezes this)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

Fig. 3 is the same waveform as 0-3, stopped with Stop while running. The stopped waveform stays on the screen and its values can still be read.

## Reading the screen

- **Instrument windows**: click an instrument name in the menu bar (Scope / Wavegen / Supplies …)
  to open its window. Drag a window to move it; grab an edge to group it with other windows
  as tabs. **Window > Save Layout** saves only the window arrangement
  (the workspace save of 0-4 saves the settings too; this saves only the arrangement)
- **Run**: keeps acquiring again and again on the chosen trigger condition (the default)
- **Stop**: stops acquiring and leaves the last waveform on the screen. Press it when you want to read
  the values at leisure
- **Single**: acquires **only once** at the moment the condition is met, then stops. Use it to catch a one-off event
  (such as the inrush current of 2-18)
- **Help**: each instrument window has a `?` at the top right. Pressing it opens the matching page of that
  instrument's official manual

## Values to check

| Action | Expected view | What it shows |
| --- | --- | --- |
| While running | The waveform keeps updating | The default behavior |
| Press Stop | The waveform freezes and stays | Only the updating stops; the waveform so far is not erased |
| Press Run again | Updating starts again | Stop is a pause; the settings are not lost |
| Press Single | It acquires only at the next moment the trigger condition is met and stops by itself | The difference from Run is that it "stops after one" |

## Verification with LTspice (not applicable)

This exercise is about screen operations (Run, Stop, Single), and the circuit is the loopback of 0-3. There is no quantity to calculate.

## Sources

Original work.

See also: [Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf), [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope), [WaveForms Wavegen (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-waveform-generator)
