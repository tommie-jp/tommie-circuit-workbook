---
book: analog-discovery
chapter: 3
id: 3-4
title: Custom waveforms (CSV) and Play
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 712205889e4e93db1328e862bd21095ea0e2460e
---

# 3-4 Custom waveforms (CSV) and Play

The Wavegen Function list has two kinds of "waveform you make yourself": **Custom** (repeats) and **Play** (puts it out once).
Make an 8-step staircase in a CSV, repeat it with Custom, put it out once with Play,
and see the difference.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/04-custom-waveform.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback (W1 straight to 1+)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

The symbol of V1 is a sine, but in practice the waveform of the CSV below comes out.

## The CSV to make

A staircase of 8 points rising in equal steps from -1 to 1. One value per line (normalized amplitude, -1 to 1).

```text
-1.000
-0.714
-0.429
-0.143
0.143
0.429
0.714
1.000
```

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/breadboard/04-custom-waveform.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (W1 straight to 1+)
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

W1 and 1+ just plug into column 5 and connect inside the column. GND and 1− share the top − rail. There are no parts.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (Custom) | Function: Custom, load the CSV above. Frequency 1 kHz, Amplitude 1 V, Offset 0 V. Run for continuous output |
| Wavegen (Play) | Function: Play, the same CSV. Press Run (Single) once and one cycle comes out, then it stops |
| Scope | CH1: DC coupling, Time/div 125 µs/div, Range 500 mV/div |

Frequency is 1 kHz, so one cycle = 1000 µs. The 8 points are spread evenly, so
**one step is 1000 µs ÷ 8 = 125 µs wide**.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/04-custom-waveform.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Custom repeats the 8 steps, 125 µs each
time: 125us/div
trigger: ch1 rising 0V at -5div
ch1: {wave: = 0.143V - 0.286V*step(-t) + 0.2857V*(step(t-125us)+step(t-250us)+step(t-375us)+step(t-625us)+step(t-750us)+step(t-875us)+step(t-1ms)+step(t-1125us)) - 2V*step(t-500us), range: 500mV/div}
cursors: [562.5us, 687.5us]
measure: [vmax, vmin, freq]
```

</details>

X1 is in the middle of step 0 (−1.000 V) and X2 in the middle of step 1 (−0.714 V), so ΔX is the width of one step, 125 µs (Δ is delta).

## Values to check

Calculated values. The CSV value v (−1 to 1) times Amplitude 1 V comes out as the voltage
(Offset is 0 V, so it is v itself).

| Step (k = 0 to 7) | CSV value | Output voltage | Duration |
| --- | --- | --- | --- |
| 0 | −1.000 | −1.000 V | 125 µs |
| 1 | −0.714 | −0.714 V | 125 µs |
| 2 | −0.429 | −0.429 V | 125 µs |
| 3 | −0.143 | −0.143 V | 125 µs |
| 4 | 0.143 | 0.143 V | 125 µs |
| 5 | 0.429 | 0.429 V | 125 µs |
| 6 | 0.714 | 0.714 V | 125 µs |
| 7 | 1.000 | 1.000 V | 125 µs |

What it shows:

- **Custom repeats for as long as Run is on** (you see a continuous staircase).
  **Play puts out only one cycle each time you press it**, then stops. It suits experiments that need to send
  a fixed sequence just once
- The more steps, the finer the staircase and the closer it gets to a sine wave. Eight points are coarse, so
  the corners show clearly. The "waveform from a formula" of 3-10 is also an application of Custom

## Verification with LTspice (not applicable)

Checked by arithmetic on the CSV staircase. Eight points spaced evenly from −1 to 1 give a step of 2 / 7 = 0.2857: −1.000, −0.714, −0.429, −0.143, 0.143, and so on. One step is 1000 µs / 8 = 125 µs wide. These agree with the table in the text.

## Sources

Original work. Instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen section).
