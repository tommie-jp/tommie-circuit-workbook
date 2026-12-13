---
book: analog-discovery
chapter: 1
id: 1-9
title: Temperature (LM35) for 10 minutes with Data Logger
tier: 100
source: 自作
board: BB
ja: 4ae20eaf1f0778eec62c5d260c87fe4b830b4ac4
---

# 1-9 Temperature (LM35) for 10 minutes with Data Logger

1-3 recorded a fixed resistor divider for 1 minute and checked that "the value does not change with
time". Here the temperature sensor **LM35** records a value that can really change over a long time of
10 minutes. The LM35 is a 3-pin IC that puts out 10 mV per 1 °C and runs from a single
supply.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/09-logger-lm35.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reading the LM35 output with the voltmeter
parts:
  VCC: vcc 2,1 5V
  U1:
    type: ic3
    model: LM35
    at: 4,3
    label: LM35
    pins: [VS, VOUT, GND]
  G1: ground 7,3
  M1: voltmeter 4,5 7,5 l=$\mathrm{CH1}$
wires:
  - 2,1 |- U1.VS
  - U1.GND -| 7,3
  - U1.VOUT -- 4,5
  - 7,3 -- 7,5
```

</details>

Connect `+Vs` to V+ (5 V) and `GND` to GND, and read `Vout` with CH1. The LM35 output draws almost no
load current (the output impedance of the LM35 is low enough compared with the 1 MΩ (megohm) of the
oscilloscope), so no load calculation like that of a divider is needed.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/breadboard/09-logger-lm35.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Recording the LM35 on the breadboard
board: half
parts:
  U1: ic3 e5(+Vs) e6(Vout) e7(GND) LM35
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, 1+, GND, 1-]
wires:
  - AD.V+ -- a5 red
  - AD.1+ -- a6 orange
  - AD.GND -- a7 black
  - AD.1- -- b7 black
```

</details>

The LM35 is a TO-92 (the default shape of `ic3`). Its pins go in row `e` (the upper block) of columns 5–7.
Connect `+Vs` (column 5) to V+, `GND` (column 7) to GND and `Vout` (column 6) to `1+` of
CH1. **In columns 5–7 the upper half (rows `a`–`e`) and the lower half (rows `f`–`j`) are separate
nodes**, so the wires from the AD3 also go into holes on the `a`–`e` side (`a5` `a6` `a7`).
`1-` is taken from another hole (`b7`) of column 7, the same column as GND.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable |
| Voltmeter | CH1, DC |
| Data Logger | Source CH1, interval 1 s, length 600 s (600 points; ten times as long as 1-3) |

No oscilloscope waveform figure is given. What is watched is a DC voltage that changes slowly with temperature, followed not as a waveform on a time base but on the Data Logger graph (Fig. 3).

## Values to check

Assuming a room temperature of 25 °C, the LM35 output is **10 mV/°C × 25 °C = 250 mV (calculated, assumed)**.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| One reading of Voltmeter (CH1) | about 0.25 V (a rough guide from the assumed room temperature) | The LM35 output is proportional to the temperature in degrees Celsius regardless of the supply voltage (unlike a divider, no reference voltage needs choosing) |
| The 600 points of Data Logger (10 minutes) | Nearly flat. If the room temperature moves a little, it rises and falls gently by 10 mV per 1 °C | Unlike the fixed resistors of 1-3 (perfectly flat), **the LM35 really reflects its environment (temperature)**. Bring it near an air conditioner outlet or direct sunlight and the value visibly moves by that much over a few minutes |
| Horizontal axis of the graph | 0–600 s | A time ten times longer than 1-3, so slow changes can be followed |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/graph/09-logger-lm35.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 10 mV/°C — 250 mV at 25 °C, 360 mV at 36 °C
x: Temperature °C 0..50
y: LM35 output mV 0..500
lines:
  10 mV/°C mV: 10*x
notes:
  - mark 25
  - mark 36
```

</details>

Pinch the body of the LM35 lightly between your fingers and it approaches body temperature (about 36 °C): Vout rises to about 0.36 V
over a few tens of seconds. Let go and the return to room temperature can be recorded too.

## Verification with LTspice (not applicable)

The LM35 is an IC (output 10 mV/°C) without an internal model, so it is out of scope for SPICE. By arithmetic, 10 mV/°C × 25 °C = 250 mV at 25 °C and 360 mV at a body temperature of 36 °C. This agrees with the values in the text.

## Sources

Original work.

See also: [TI LM35 datasheet](https://www.ti.com/lit/ds/symlink/lm35.pdf), [WaveForms Logger (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-data-logger)
