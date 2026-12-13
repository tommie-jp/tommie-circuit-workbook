---
book: analog-discovery
chapter: 1
id: 1-3
title: Voltmeter and Data Logger — record a voltage divider for 1 minute
tier: 50
source: 自作
board: BB
ja: 90a32bd1d19fd8341d278251a2dd880a7b66dce2
---

# 1-3 Voltmeter and Data Logger — record a voltage divider for 1 minute

Read the voltage of a fixed voltage divider once with Voltmeter, then record it for 1 minute with
Data Logger. The oscilloscope "looks at fast changes for a short time"; the logger is the tool that
"looks at slow changes for a long time".

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/03-voltmeter-logger.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Voltage divider
parts:
  V1: vsource 1,1 1,3 5
  R1: resistor 1,1 3,1 2.2k
  R2: resistor 3,1 5,1 1k
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,3 -- 3,3 -- 5,1
```

</details>

V+ (5 V) is divided by R1 (2.2 kΩ (kilohm)) and R2 (1 kΩ), and CH1 reads the midpoint.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/breadboard/03-voltmeter-logger.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Recording a voltage divider on the breadboard
board: half
parts:
  R1: resistor c5 c10 2.2k
  R2: resistor d10 d15 1k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, 1+, 1-, GND]
wires:
  - AD.V+ -- a5 red
  - AD.GND -- b15 black
  - AD.1+ -- b10 orange
  - AD.1- -- a15 black
```

</details>

R1 and R2 share the midpoint through the holes of column 10 (c10 / d10). CH1 reads between that midpoint
(b10) and GND (a15).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | Set V+ = 5 V and Enable it, then turn on Master Enable |
| Voltmeter | CH1, DC |
| Data Logger | Source CH1, interval 1 s, length 60 s (60 points) |

No oscilloscope figure is given. This exercise looks only at DC voltages that do not change with time, so the voltmeter readings are enough.

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| One reading of Voltmeter (CH1) | 1.56 V (calculated; 5 × 1k / (2.2k + 1k) = 1.5625 V) | Whether the divider follows the calculation |
| The 60 points of Data Logger | all flat at about 1.56 V | A fixed resistor divider does not change with time (unlike 1-9, which uses a temperature sensor) |
| Horizontal axis of the Data Logger graph | 0–60 s, 60 points | It handles far longer times than a Scope record (on the order of ms to s) |

The Data Logger screen shows only a horizontal line at 1.56 V over 0–60 s on the horizontal axis
(a rough guide drawn from calculated values).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/graph/03-voltmeter-logger.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 The divider for 60 seconds — stays at 1.56 V
x: Time s 0..60
y: CH1 voltage V 0..5
lines:
  Midpoint (calculated) V: 5*1/(2.2+1)+0*x
notes:
  - mark 30
```

</details>

## Verification with LTspice (not applicable)

This exercise is only a DC voltage divider, checked by arithmetic. 5 V × 1 kΩ / (2.2 kΩ + 1 kΩ) = 1.5625 V. All 60 points have the same value. This agrees with the values in the text.

## Sources

Original work.

See also: [WaveForms Voltmeter (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-voltmeter), [WaveForms Logger (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-data-logger), [Voltage divider (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/分圧)
