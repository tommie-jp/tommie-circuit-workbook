---
book: analog-discovery
chapter: 11
id: 11-1
title: Automating a sweep and measurement with Script (continuing 1-5)
tier: 50
source: 自作 (計器の操作は Digilent の Using the Script Editor)
board: BB
ja: 8aeb64772d96ff369a70b286511dfb31a5e211a2
---

# 11-1 Automating a sweep and measurement with Script (continuing 1-5)

In 1-5 you changed the amplitude in three steps, measured Vpp and made a table. Here the same idea is automated
up to **repeating it while changing the frequency**. **Script** rewrites the
Wavegen frequency, reads the amplitude from Scope and prints a table —
a simple network analyzer you build yourself. The wiring is a single RC low-pass, the
same as 5-1.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/circuit/01-script-sweep.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Sweeping an RC low-pass with Script
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 1-, 2-, 2+, W1, 1+]
  R1: resistor 3,3 6,3 1k
  C1: capacitor 9,3 12,3 100n
  G1: ground 14,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 14,3
  - 6,3 -- 9,3
  - AD.2+ -| 6,3
  - AD.2- -| 14,3
  - 12,3 -- 14,3
  - AD.GND -| 14,3
```

</details>

With R = 1 kΩ (kilohm) and C = 100 nF, the theoretical corner is f<sub>c</sub> = 1/(2πRC (π is pi)) ≈ 1.59 kHz.
1+ is the input (W1) and 2+ is the output (the midpoint of R and C).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/breadboard/01-script-sweep.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3 (same as 5-1)
board: half
parts:
  R1: resistor c5 c10 1k
  C1: capacitor d10 d14 100n
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-, 2+, 2-]
wires:
  - AD.GND -- -t3 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [h10]
  - AD.1- -- -t8 black
  - AD.2+ -- a10 blue
  - AD.2- -- -t12 black
  - a14 -- -t14 black
```

</details>

R1 and C1 share their midpoint in column 10. 1+ goes to the input (column 5), 2+ to the midpoint of R1 and C1 (column 10), and 1−, 2− and the lower end of C1 to the GND rail.

## Instrument settings

Start Wavegen with Sine at an amplitude of 1 V, set Scope CH1 and CH2 to the Amplitude
measurement, and then run the following in the Script Editor.

```javascript
// 11-1: measure an RC low-pass while changing the frequency
var freqs = [100, 300, 1000, 3000, 10000, 30000, 100000, 300000]; // Hz

Wavegen1.Channel1.Mode.text = "Simple";
Wavegen1.Channel1.Simple.Type.text = "Sine";
Wavegen1.Channel1.Simple.Offset.value = 0;
Wavegen1.Channel1.Simple.Amplitude.value = 1;
Wavegen1.Channel1.Simple.Frequency.value = freqs[0];
Wavegen1.run();
Scope1.run();
wait(0.5);

print("f[Hz]\tVin[V]\tVout[V]\tGain[dB]");
for (var i = 0; i < freqs.length; i++) {
    Wavegen1.Channel1.Simple.Frequency.value = freqs[i];
    wait(0.2);
    var vin = Scope1.channel[0].measure("Amplitude");
    var vout = Scope1.channel[1].measure("Amplitude");
    var gainDb = 20 * Math.log(vout / vin) / Math.LN10;
    print(freqs[i] + "\t" + vin.toFixed(3) + "\t" + vout.toFixed(3) + "\t" + gainDb.toFixed(2));
}
Wavegen1.stop();
print("-- done --");
```

- Rewriting `Wavegen1.Channel1.Simple.Frequency.value` changes the frequency without
  reopening the dialog
- `wait(0.2)` is the settling time between changing the frequency and reading. At low frequencies,
  make it a little longer, or the waveform is not yet stable during the measurement
- `Scope1.channel[0]` is CH1 and `[1]` is CH2 (counting from 0)

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/scope/01-script-sweep.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 3 kHz, CH2 is 0.47 × CH1 and about 62° late
time: 100us/div
trigger: ch1 rising 0V
ch1: {wave: sine 3kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | rc 100us, range: 500mV/div}
measure: [vpp]
```

</details>

Fig. 3 is the 3,000 Hz row of the table (theoretical gain −6.58 dB) seen on the oscilloscope (calculated).
Script's `measure("Amplitude")` reads CH1 as 1.000 V and CH2 as 0.469 V, and `Gain[dB]` becomes 20 log₁₀(0.469 / 1.000) ≈ −6.58.

## Values to check

Calculated. Theoretical value = 1/√(1+(f/f<sub>c</sub>)²), f<sub>c</sub> = 1.5915 kHz.

| f [Hz] | Theoretical gain [dB] |
| --- | --- |
| 100 | −0.02 |
| 300 | −0.15 |
| 1,000 | −1.45 |
| 3,000 | −6.58 |
| 10,000 | −16.07 |
| 30,000 | −25.52 |
| 100,000 | −35.96 |
| 300,000 | −45.51 |

If the `Gain[dB]` column of the table that Script prints is close to these theoretical values, both the wiring and the Script
are right. **The table that had 3 rows in 1-5 simply has 8 rows here.**
The work is the same. Script does the repetition.

Plot the 8 rows that Script prints on graph paper and they should lie on this line.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/graph/01-script-sweep.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Theory line for the Script Gain[dB] (calculated)
x: Frequency Hz log 100..300k
y: Gain dB -50..0
lines:
  Theory dB: -10*log10(1+(x/1.5915k)^2)
notes:
  - mark 1k
  - mark 3k
  - mark 10k
```

</details>

What it shows:

- Above 10 kHz the gain falls about 20 dB per factor of 10 (the slope of a first-order low-pass). The two rows
  30 k → 300 kHz in the table also differ by 20 dB

## Verification with LTspice

`sim/01-script-sweep.cir` runs an AC analysis of Fig. 1 (R1 1 kΩ, C1 100 nF, ideal components) at the 8 points that Script measures.

<details><summary>Results table</summary>

| f [Hz] | Theoretical gain in the text [dB] | LTspice | Result |
| --- | --- | --- | --- |
| 100 | −0.02 | −0.017 | Match |
| 300 | −0.15 | −0.152 | Match |
| 1,000 | −1.45 | −1.445 | Match |
| 3,000 | −6.58 | −6.583 (0.469 times, phase −62.1°) | Match |
| 10,000 | −16.07 | −16.072 | Match |
| 30,000 | −25.52 | −25.518 | Match |
| 100,000 | −35.96 | −35.965 | Match |
| 300,000 | −45.51 | −45.506 | Match |

</details>

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Script Editor](https://digilent.com/reference/test-and-measurement/guides/waveforms-script-editor).
The way the Script is written (`Wavegen1.ChannelN.Simple.*`, `Scope1.channel[]`, `wait()`, `print()`)
follows the actual API used by the WaveForms Script Editor.
