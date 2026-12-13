---
book: analog-discovery
chapter: 1
id: 1-5
title: The first lines of Script — put out a waveform, measure it, make a table
tier: 50
source: 自作 (公式は WaveForms Script Editor)
board: BB
ja: 115d46ff48be5ab22fcc92fd9d43917c64ca57aa
---

# 1-5 The first lines of Script — put out a waveform, measure it, make a table

**Script** in WaveForms runs the instruments from short code in a JavaScript-like language instead of
pressing buttons each time. Here the same circuit as 1-2 (Wavegen → resistor
load → Scope) is used: the amplitude is changed in three steps, the Vpp is measured, and the results go into a table.
This is the entrance to Chapter 11, "Automation".

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/05-script-basics.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Make a sine wave and measure it (as in 1-2)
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

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/breadboard/05-script-basics.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Measuring a sine wave on the breadboard (as in 1-2)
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

## Script

Write it in the **Script** window (`Script` in the instrument menu).
Press `Run`: the script changes the amplitude, measures the Vpp, and prints a table in the `Log` window.

```javascript
// Change the amplitude of W1 to 0.5 V / 1.0 V / 1.5 V in turn, measure the Vpp and make a table
var amps = [0.5, 1.0, 1.5];

Wavegen1.Channel1.Mode.text = "Simple";
Wavegen1.Channel1.Simple.Type.text = "Sine";
Wavegen1.Channel1.Simple.Offset.value = 0;
Wavegen1.Channel1.Simple.Frequency.value = 1000; // 1 kHz

Scope1.Channel1.Range.value = 5;

Wavegen1.run();
Scope1.run();
wait(0.2);

for (var i = 0; i < amps.length; i++) {
  Wavegen1.Channel1.Simple.Amplitude.value = amps[i];
  wait(0.2); // wait for the output to settle

  var amplitude = Scope1.Channel1.measure("Amplitude");
  var vpp = 2 * amplitude;

  print("Amplitude " + amps[i] + " V -> Vpp = " + vpp.toFixed(3) + " V");
}

Wavegen1.stop();
```

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, 1 kHz; the script sets the amplitude to 0.5 / 1.0 / 1.5 V in turn |
| Scope (CH1) | DC, Range 5 V, Auto trigger (the script reads it with `measure("Amplitude")`) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/scope/05-script-basics.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Amplitude set to 1.0 V, Scope reads 2.00 Vpp
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
cursors: [250us, 750us]
measure: [vpp, freq]
```

</details>

Fig. 3 is the oscilloscope screen for the 1.0 V amplitude step. At 1 kHz one period is 1 ms. The table on the screen also shows the Vpp, twice the value `measure("Amplitude")` returns.

## Values to check

| Amplitude setting | Expected Vpp (calculated) |
| --- | --- |
| 0.5 V | 1.00 V |
| 1.0 V | 2.00 V |
| 1.5 V | 3.00 V |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/graph/05-script-basics.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Vpp = 2 × amplitude (1.00 / 2.00 / 3.00 V)
x: Amplitude setting V 0..2
y: Vpp V 0..4
lines:
  2 × amplitude V: 2*x
notes:
  - mark 0.5
  - mark 1
  - mark 1.5
```

</details>

A three-line table appears in the Log window. Check that doubling the amplitude doubles the Vpp
(because the 1 kΩ (kilohm) load is large enough compared with the output impedance of Wavegen).
11-1 extends this script to sweeps and automatic pass/fail checks.

## Verification with LTspice (not applicable)

This exercise is about using Script. The only calculation is Vpp = 2 × amplitude. Amplitudes of 0.5, 1.0 and 1.5 V give 1.00, 2.00 and 3.00 Vpp. This agrees with the table in the text.

## Sources

Original work. How to write a script follows Digilent's
[WaveForms Script Editor](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Script section).
