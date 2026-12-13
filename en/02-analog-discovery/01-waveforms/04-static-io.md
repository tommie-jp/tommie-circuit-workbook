---
book: analog-discovery
chapter: 1
id: 1-4
title: Static I/O — an LED and a button on DIO
tier: 50
source: 自作 (公式は WaveForms リファレンスマニュアルの Static I/O)
board: BB
ja: f0a8548c8fa05a8122d1bd7e4bbdabd2c5d630c5
---

# 1-4 Static I/O — an LED and a button on DIO

Static I/O is the instrument that lets you switch the digital I/O pins of the AD3 (`DIO0` and up)
High / Low **by hand**, one at a time, and read them.
Here `DIO0` is an output that lights an LED, and `DIO1` is an input that reads a button.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/04-static-io.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 DIO0 lights an LED, DIO1 reads a button
parts:
  AD:
    type: device
    at: 20,5
    label: Analog Discovery 3
    pins: [DIO0, V+, DIO1, GND]
  R1: resistor 1,1 3,1 470
  D1: led 5,1 7,1
  SW1: button 11,3 13,3
  R2: resistor 15,3 17,3 10k
  G1: ground 9,1
wires:
  - 3,1 -- 5,1
  - 7,1 -- 9,1
  - 13,3 -- 15,3
  - 17,3 |- 9,1
  - AD.DIO0 -| 1,1
  - AD.V+ -| 11,3
  - AD.DIO1 -| 15,3
  - AD.GND -| 9,1
```

</details>

- `DIO0` → R1 (470 Ω (ohm)) → LED → GND. Setting `DIO0` to **Output, High** in Static I/O
  lights the LED. **The High of `DIO` is not the V+ (5 V) of Supplies: it is
  fixed at 3.3 V (LVCMOS3V3)**. R1 is larger than 330 Ω so that the current stays within
  the default drive strength (4 mA)
- V+ → SW1 (button) → the `DIO1` node → R2 (10 kΩ, pull-down) → GND.
  With the button released, R2 pulls `DIO1` to GND (Low). Pressed, V+
  (5 V) wins. The `DIO1` input is 5 V tolerant, so 5 V into a 3.3 V
  pin does not damage it. Set `DIO1` to **Input** and read its state

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/breadboard/04-static-io.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 An LED and a button on the breadboard
board: half
parts:
  R1: resistor c3 c8 470
  D1: led d8(A) d10(K) red i=2.8mA vf=2.0V
  SW1: button @ e20
  R2: resistor j20 j25 10k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [DIO0, GND, DIO1, V+]
wires:
  - AD.DIO0 -- a3 yellow
  - a10 -- -t10 black
  - AD.GND -- -t13 black
  - AD.V+ -- a20 red
  - AD.DIO1 -- h20 green
  - i25 -- -t25 black
```

</details>

- SW1 (`@ e20`) is a tactile switch across the gap. The near side (column 20) has V+,
  and the far side (column 20 of the lower block, the same column as the top end of R2, j20) is the `DIO1` node
- R2 (10 kΩ) is the pull-down that pulls the `DIO1` node to GND

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable |
| Static I/O | `DIO0` = Output, `DIO1` = Input |

No oscilloscope figure is given. This exercise looks only at DC voltages that do not change with time, so the voltmeter readings are enough.

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| With `DIO0` set High | The LED lights. The current in R1 is about 2.8 mA (calculated; (3.3 − 2.0) / 470 Ω) | Even a digital output pin (3.3 V, 4 mA drive by default) can drive an LED directly |
| With `DIO0` set Low | The LED goes out | |
| `DIO1` with the button released | Low (0) | R2 pulls it to GND |
| `DIO1` with the button pressed | High (1) | V+ overcomes the 10 kΩ of R2 and pulls it up |

## Verification with LTspice (not applicable)

Only digital I/O (3.3 V), an LED and a button: checked by arithmetic. With DIO0 High (3.3 V) and an assumed LED V<sub>F</sub> = 2.0 V, the current in R1 (470 Ω) is (3.3 − 2.0) / 470 = 2.77 mA (≈ 2.8 mA, within the default drive strength of 4 mA). The button is a logic operation. The current in the 10 kΩ pull-down is 5 V / 10 kΩ = 0.5 mA. This agrees with the values in the text.

## Sources

Original work. The instrument names are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Static I/O section).
