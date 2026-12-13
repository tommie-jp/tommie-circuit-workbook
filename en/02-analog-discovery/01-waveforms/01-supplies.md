---
book: analog-discovery
chapter: 1
id: 1-1
title: Supplies — put out +5 V and −5 V and read them with the voltmeter
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 41b70f7fb42063d870b5256eb63251dec3724749
---

# 1-1 Supplies — put out +5 V and −5 V and read them with the voltmeter

This exercise uses the first two instruments of WaveForms, **Supplies** (power supply) and **Voltmeter**.
Put out +5 V and −5 V from the supplies of the Analog Discovery 3 (AD3), connect a 1 kΩ (kilohm) load to
each, and read the voltages with the two oscilloscope inputs.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/01-supplies.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two supplies with loads and voltmeters
parts:
  V1: vsource 1,1 1,3 5
  R1: resistor 3,1 3,3 1k
  M1: voltmeter 5,1 5,3 l=$\mathrm{CH1}$
  V2: vsource 7,3 7,1 5
  R2: resistor 9,1 9,3 1k
  M2: voltmeter 11,1 11,3 l=$\mathrm{CH2}$
  G1: ground 6,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 7,1 -- 9,1 -- 11,1
  - 1,3 -- 3,3 -- 5,3 -- 6,3 -- 7,3 -- 9,3 -- 11,3
```

</details>

- V1 is V+ (+5 V with respect to GND). V2 is V− (**−5 V with respect to GND**; it is drawn with its + side toward GND)
- **The upper address of a voltmeter is its + side**. CH2 reads −5 V

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/breadboard/01-supplies.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery 3
# Top red rail = +5 V (V+), top blue rail = GND. −5 V (V−) is not put on a rail; it goes straight to column 15
board: half
parts:
  R1: resistor c5 c10 1k
  R2: resistor c15 c20 1k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, V+, 1+, 1-, 2+, V-, 2-]
wires:
  - AD.V+ -- +t6 red
  - AD.GND -- -t4 black
  - +t5 -- a5 red
  - a10 -- -t10 black
  - AD.1+ -- +t7 yellow
  - AD.1- -- -t8 black
  - AD.V- -- b15 blue
  - a20 -- -t20 black
  - AD.2+ -- a15 white
  - AD.2- -- -t17 black
```

</details>

- **Do not put −5 V on the red rail**. The rail color (+) and its content (−) would disagree,
  which invites wrong connections. Plug the V− wire straight into column 15
- Plug CH1 (1+) into the +5 V rail. Column 5 already has the +5 V wire, and the rail is easier to tell apart than
  two wires in the same column. CH2 (2+) goes next to the V− wire, because −5 V is only in column 15
- Connect 1− and 2− (the − sides of the oscilloscope inputs) to GND. Left unconnected, the readings float

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, V− = −5 V. Enable both, then turn on **Master Enable** |
| Voltmeter | CH1 and CH2 both DC |

To turn the supplies off, turn Master Enable off first. Change the wiring only after it is off.

No oscilloscope figure is given. This exercise looks only at DC voltages that do not change with time, so the voltmeter readings are enough.

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CH1 | about +5.00 V | The V+ output. It does not drop with the load connected |
| CH2 | about −5.00 V | V− is a negative voltage. Check the sign |
| Current in the 1 kΩ load | 5 mA (25 mW per supply channel) | A tiny part of the power Supplies can deliver on USB power alone (this textbook's rough guide is 1 W for the two channels together, 0-2). With an external 5 V supply attached, up to 800 mA and 2.4 W per channel |

Plotting the power one channel delivers (5 V × 5 V ÷ R) as the load resistance changes gives
25 mW at 1 kΩ and 250 mW (50 mA) even at 100 Ω. With both channels at 100 Ω the total is 500 mW,
half the USB-power rough guide (1 W for the two channels together). Taking 0.5 W for each of the two channels, the rough guide is reached only with a load heavier than
50 Ω (= 5 V × 5 V ÷ 0.5 W). Within this exercise the rough guide does not matter.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/graph/01-supplies.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 Power of one channel — 25 mW at 1 kΩ, 250 mW at 100 Ω
x: Load resistance Ω log 50..5k
y: Power mW 0..500
lines:
  5 V channel mW: 5*5/x*1000
notes:
  - mark 100
  - mark 1k
```

</details>

The upper limit of the power is covered in 0-2.

## Verification with LTspice (not applicable)

Checked by arithmetic, with only ideal supplies and resistors. The current in the 1 kΩ load is 5 V / 1 kΩ = 5 mA and the power is 5 V × 5 mA = 25 mW. At 100 Ω the power is 5 × 5 / 100 = 250 mW (50 mA), 500 mW for the two channels. Splitting the 1 W USB-power rough guide between two channels gives 0.5 W per channel, so 5 V × 5 V / 0.5 W = 50 Ω is the lower limit. This agrees with the values in the text.

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Supplies and Voltmeter sections). The Supplies voltage ranges (0.5–5 V and −0.5 to −5 V) and the power figures are from
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
and the
[Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
(the Power Supplies section).
