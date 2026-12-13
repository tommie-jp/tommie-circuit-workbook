---
book: analog-discovery
chapter: 0
id: 0-4
title: Saving the workspace, exporting CSV and images
tier: 50
source: 自作
board: BB
ja: 521307f934a7fff60e9b305981b3679b02bbf980
---

# 0-4 Saving the workspace, exporting CSV and images

Using the loopback of 0-3 as it is, try WaveForms' **save** and **export** once
through. Saving spares you from rebuilding the settings every time, and exporting takes measured waveforms
to outside tools (spreadsheets, reports). Both are used with every instrument from here on.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/circuit/04-workspace-save-export.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback wiring (same as 0-3)
parts:
  W1: triangle 1,1 1,3 1
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

The wiring is the same as 0-3. Here a **triangle wave** is used instead of a sine wave, so that the change in value
is easy to read in the exported CSV.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/breadboard/04-workspace-save-export.svg)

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
    pins: [GND, 1+, W1, 1-]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

The wiring is the same as 0-3. Plug W1 and 1+ into column 5, and put GND and 1− together on the top − rail.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Triangle, 1 kHz, amplitude 1 V, offset 0 V |
| Scope (CH1) | DC, **Sample Rate fixed at 1 MS/s**, Record Length 1000 (1 ms) |

With the Sample Rate fixed (a number given directly rather than a Base Frequency),
the number of rows and the time step of the exported CSV come out as calculated.

The 1 ms record is exactly the 10 horizontal divisions of a 100 µs/div (microseconds) screen. With t = 0 (the trigger) moved
to the left edge, the CSV from its first row to its last lies across the screen from edge to edge.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/scope/04-workspace-save-export.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 The 1 ms record (1000 points) is one triangle period
time: 100us/div
trigger: ch1 rising 0V at -5div
ch1: {wave: triangle 1kHz 1V, range: 500mV/div}
cursors: [0, 1ms]
measure: [vpp, period]
```

</details>

## Procedure

1. **Save the workspace**: save it as `.dwf3work` with `File > Save` (or `Save As`).
   It holds the layout of the instrument windows, the channel settings
   (range, offset) and the Wavegen waveform together. The next time, just choose this file with
   `File > Open` to get back to the same screen
2. **Export CSV**: right-click the Scope graph → `Export` →
   choose `CSV (Discrete)`. Column 1 is time (s) and column 2 is CH1 (V)
3. **Export an image**: export a PNG with the camera icon at the top right of Scope (or `Image` under `File > Export`).
   Use this when pasting into a report

## Values to check

| Check | Expected value | What it shows |
| --- | --- | --- |
| Number of CSV rows | 1000 rows (= Record Length) | recording 1 ms at a Sample Rate of 1 MS/s gives 1000 points |
| Time in the first CSV row | 0.000000 s | the start of the record |
| CSV rows in one period | 1000 rows (= 1 ms ÷ 1 µs) | one period of 1 kHz exactly matches the full length of the record (calculated) |
| Reopen the saved workspace | the instrument windows and settings return as before saving | confirms that `.dwf3work` holds the whole screen |

## Verification with LTspice (not applicable)

This exercise is about saving and exporting, and the circuit is the same loopback as 0-3. It was checked by arithmetic. Recording 1 ms at a Sample Rate of 1 MS/s gives 1 MS/s × 1 ms = 1000 points, and one period (1 ms) of the 1 kHz triangle wave is also exactly 1000 points. These agree with the values in the text.

## Sources

Original work.

See also: [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope), [Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf), [CSV (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/CSV)
