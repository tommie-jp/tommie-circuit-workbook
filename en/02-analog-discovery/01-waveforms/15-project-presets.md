---
book: analog-discovery
chapter: 1
id: 1-15
title: Reusing settings with projects and presets
tier: 200
source: 自作 (Script の書き方は 1-5 と同じ)
board: —
ja: b26f4f05ef32af22775cfc193e3fcb76a299ba20
---

# 1-15 Reusing settings with projects and presets

0-4 saved the whole screen (the window arrangement and the settings of each instrument) to one file. This textbook calls this file
a **project** (depending on the WaveForms version the menu name is Workspace or Project, and the file extension also differs by version; a rough guide).
It saves typing the same settings again for every experiment.

But a project is "a copy of the screen", so one more appears for every exercise, and each slightly different setting (only the amplitude differs, for example)
adds another file. So this exercise combines two things.

- **Project** — holds the window arrangement and the settings that rarely change (channel colors, display, Measurements items)
- **Preset** — the values that change from exercise to exercise (waveform, frequency, amplitude, range), written as **a few lines of Script**.
  A script is text, so it can go in the text of the exercise, and its differences can be read

With the loopback (0-3), check whether running the preset gives the same screen every time.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/15-project-presets.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback wiring (as in 0-3)
parts:
  W1: sine 1,2 1,4 1
  M1: voltmeter 3,2 3,4 l=$\mathrm{CH1}$
  G1: ground 1,4
wires:
  - 1,2 -- 3,2
  - 1,4 -- 3,4
```

</details>

No wiring diagram is given. This is the same loopback as 0-3: the supplied wires of W1 and 1+ are simply plugged into each other (no board is used).

## Preset script

Paste it into the **Script** window and press `Run`. If the project is saved together with the Script window, you only open it and press Run.
Only the property names used in 1-5 appear. **This script has not been run on the real instrument.**

```javascript
// Preset "1 kHz sine, amplitude 1 V, Scope at ±2.5 V"
// Only these 4 lines change. For another preset, make a copy with these rewritten
var freq = 1000;   // Hz
var amp = 1.0;     // V (amplitude)
var offset = 0;    // V
var range = 5;     // Scope range (V, full scale)

Wavegen1.Channel1.Mode.text = "Simple";
Wavegen1.Channel1.Simple.Type.text = "Sine";
Wavegen1.Channel1.Simple.Frequency.value = freq;
Wavegen1.Channel1.Simple.Amplitude.value = amp;
Wavegen1.Channel1.Simple.Offset.value = offset;
Scope1.Channel1.Range.value = range;

Wavegen1.run();
Scope1.run();
wait(0.5);
print("preset: " + freq + " Hz, " + amp + " V -> Vpp " + (2 * Scope1.Channel1.measure("Amplitude")).toFixed(3) + " V");
```

- Put the time base (time/div) and the trigger in the project (they are the same every time)
- The last line writes the Vpp right after running the preset to the Log. If the same number comes out every time, the settings are reproduced

## Instrument settings

| What | Where it goes | Value |
| --- | --- | --- |
| Window arrangement, Measurements items (Vpp, Frequency) | Project | Once decided, not changed |
| Scope time base and trigger | Project | 200 µs/div (microseconds), rising edge of CH1 at 0 V |
| Wavegen waveform, frequency and amplitude, Scope range | Preset (Script) | The code above |

Procedure: (1) set the time base and the trigger and save the project → (2) close WaveForms, start it again and open the project → (3) Run the preset.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/scope/15-project-presets.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 After the preset — 2.00 Vpp, 1.000 kHz (every time)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

## Values to check

| What to check | Expected value | What it shows |
| --- | --- | --- |
| The Log after running the preset | about `preset: 1000 Hz, 1 V -> Vpp 2.000 V` | The values set in the 4 lines of the script went into the instruments |
| The reopened project | Time base 200 µs/div and trigger 0 V come back | The project holds the settings that do not change |
| A copy with `amp` set to 0.5 | about 1.000 Vpp | Presets multiply as copies that differ only in values (the project stays one) |

A preset script can go as it is into a code block in the text of an exercise. Together with the CSV and image export of 0-4,
"with what settings it was measured" and "what was measured" can be kept in the same exercise.

## Verification with LTspice (not applicable)

This exercise is about reusing settings, and the circuit is the loopback of 0-3. Checked by arithmetic. A sine wave of amplitude 1 V gives Vpp = 2 × 1 V = 2.00 V,
and 1.00 V with `amp` set to 0.5. One period of 1 kHz is 1 ms, so two periods fit on a 200 µs/div screen (10 horizontal divisions = 2 ms). This agrees with the values in the text.

## Sources

Original work. The Script property names are the same as in 1-5. Saving a project is in 0-4.

See also: [Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
