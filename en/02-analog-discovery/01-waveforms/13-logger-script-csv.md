---
book: analog-discovery
chapter: 1
id: 1-13
title: Run the logger from Script and append to a CSV file
tier: 200
source: 自作 (計器の名前は Digilent の Analog Discovery 3 の公式資料)
board: BB
ja: 45aefa88778bc052b688686b39975a56d4e94531
---

# 1-13 Run the logger from Script and append to a CSV file

1-3 recorded 1 minute on the Data Logger (Logger) screen. A record on the screen is not in a file until you stop and export it.
To run for hours, or to keep adding to the same file across days, drive Logger from **Script** and
**append** one line to the end of a CSV file for each point read. Even if WaveForms crashes partway, the lines so far remain.

In this exercise the middle voltage of a variable resistor (potentiometer) is read 60 times, once a second, and added to a file.
Turning the knob changes the values in the lines. This continues the Script of 1-5 (practice before Chapter 11).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/13-logger-script-csv.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 VR1 (B10K) divides 5 V, CH1 reads the wiper (w)
parts:
  VCC: vcc 3,1 5V
  VR1: potentiometer 3,1 3,4 l=$\mathrm{VR1}$
  M1: voltmeter 6,2.5 6,4 l=$\mathrm{CH1}$
  G1: ground 3,4
  G2: ground 6,4
wires:
  - VR1.w -- 6,2.5
```

</details>

- VR1 is a 10 kΩ (kilohm) B taper (proportional to the angle turned). Its ends go to +5 V and GND, its middle pin (w) to CH1
- The current in VR1 is 5 V ÷ 10 kΩ = 0.5 mA

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/breadboard/13-logger-script-csv.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 VR1 pins in columns 10-12, middle (11) to CH1
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, 1-, 1+]
  VR1: potentiometer/knob e10(1) e11(W) e12(3) 10k
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - AD.1- -- -t5 black
  - a10 -- +t10 red
  - a12 -- -t12 black
  - AD.1+ -- b11 orange
```

</details>

## Script

Write it in the **Script** window and press `Run`. It runs Logger, reads the average of CH1 once a second, and
adds a line of `elapsed seconds,voltage` to the end of the file. **This script has not been run on the real instrument.**
The names of the Logger properties and of the file function (`FileAppendLine`) may differ between WaveForms versions, so
check them with the completion and Help of the Script window before use (a rough guide).

```javascript
// Read the average of CH1 once a second and add one line at a time to the end of the CSV (60 lines)
var path = "logger-1-13.csv";   // where to save. A full path is also fine
var points = 60;                // number of readings
var writeHeader = false;        // set to true only for a new file, to write the header

if (writeHeader) {
  FileAppendLine(path, "elapsed_s,ch1_V");
}

Logger1.run();
var t0 = Date.now();

for (var i = 0; i < points; i++) {
  wait(1);                                       // wait 1 second
  var v = Logger1.Channel1.measure("Average");   // average of the last point (the name is a rough guide)
  var t = (Date.now() - t0) / 1000;
  FileAppendLine(path, t.toFixed(1) + "," + v.toFixed(4));
  print(i + 1 + " / " + points + " : " + v.toFixed(3) + " V");
}

Logger1.stop();
```

- `FileAppendLine` creates the file if there is none, and adds one line to the end if there is. Run again and the new lines follow the previous 60
- The time is the difference of `Date.now()` and includes the `wait(1)` and the reading time. The interval between lines is a little longer than 1 second

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable |
| Data Logger | CH1, DC. Rate at least 1 point per second (the Logger maximum is 10 points per second) |
| Script | The code above. Put `path` in a writable folder |

No oscilloscope figure is given. Only a DC voltage is watched (changed by hand with the knob, one value per second), and there is no waveform.

## Parts

| Symbol | Part | Value, type | Note |
| --- | --- | --- | --- |
| VR1 | Variable resistor (with knob) | B10K (10 kΩ, B taper) | A part with a 300° rotation is assumed |

## Values to check

| What to check | Expected value | What it shows |
| --- | --- | --- |
| Knob turned fully left | CH1 ≈ 0 V | The middle pin is at the GND end (which way raises it depends on the part and how its pins are connected) |
| Middle (150°) | CH1 ≈ 2.5 V | A B taper is proportional to the angle |
| Turned fully right | CH1 ≈ 5.0 V | The +5 V end |
| The file after one Run | 60 lines (61 with the header). The first column rises by about 1 second each: 1.0, 2.0 … | Lines are added one at a time |
| Run again | 120 lines. The first column of the second run starts again from 1.0 | The previous lines stay (not overwritten) |

To make the time of the second run continue, write the date and time (`new Date().toISOString()`) in the first column instead of `t0`.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/graph/13-logger-script-csv.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 VR1 (B taper) angle and CH1 — 2.5 V at 150°
x: Knob angle deg 0..300
y: CH1 voltage V 0..5
lines:
  5 V × angle ÷ 300° V: 5*x/300
notes:
  - mark 0
  - mark 150
  - mark 300
```

</details>

## Verification with LTspice (not applicable)

Only the divider of a variable resistor and counting lines, checked by arithmetic. The voltage of the middle pin is 5 V × angle / 300°: 0, 2.5 and 5.0 V at 0°, 150° and 300°.
The current is 5 V / 10 kΩ = 0.5 mA. Reading 60 times gives 60 lines, 120 lines after the second run. This agrees with the values in the text.

## Sources

Original work. That Logger can record up to 10 points per second is from Digilent's
[Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
(the Data Logger section). How to write the script follows the Help of the WaveForms Script window, as in 1-5.

See also: [CSV (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/CSV)
