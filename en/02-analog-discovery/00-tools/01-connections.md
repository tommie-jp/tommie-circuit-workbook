---
book: analog-discovery
chapter: 0
id: 0-1
title: Connections and polarity — wire colors, the 1+ / 1- differential input, a common GND
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 445c9816d474dc26e6ee754431b88f3fdc332db1
---

# 0-1 Connections and polarity — wire colors, the 1+ / 1- differential input, a common GND

The oscilloscope inputs of the Analog Discovery 3 (AD3) (1+ / 1- and so on, on the 2×15 header) are **differential inputs**:
they read the voltage difference between the two wires. To measure against GND, connect one of them (usually the `-` side)
to GND. Here the same two points are read with the order of the leads swapped, to confirm that the sign
reverses. With the BNC adapter attached, the input is not differential but
single-ended (the outer conductor of the BNC is GND) (Digilent's AD3 Specifications, the Input Type item).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/circuit/01-connections.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reading the same two points with the polarity swapped
parts:
  V1: vsource 1,1 1,3 5
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  M2: voltmeter 5,3 5,1 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 5,3
```

</details>

- V1 is V+ of the Supplies tool (+5 V against GND)
- M1 (CH1) has `1+` on V+ and `1-` on GND, the **normal direction**. It reads +5.00 V
- M2 (CH2) has `2+` on GND and `2-` on V+, the **reverse direction**. The two points are the same, yet it reads
  −5.00 V. For a differential input, which wire is + and which is − decides the sign

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/breadboard/01-connections.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Wire colors and two channels with opposite polarity
# Red = V+ rail, blue = GND rail. The wire color matches the rail it is plugged into
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, 1+, 1-, 2-, 2+]
wires:
  - AD.V+ -- +t5 red
  - AD.GND -- -t5 black
  - AD.1+ -- +t10 red
  - AD.1- -- -t10 black
  - AD.2+ -- -t15 black
  - AD.2- -- +t15 red
```

</details>

- CH1 follows the color convention (`1+` on the red rail, `1-` on the black = GND rail)
- CH2 is **plugged in by the color convention, but its + / − assignment is reversed**:
  `2+` goes to the GND rail (black) and `2-` to the V+ rail (red). The wire color only shows
  which rail it is plugged into. It does not guarantee what + / − means
- Both are connected to GND (the black rail). Without a common GND
  the voltage has no defined reference and the readings jump around

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | Set V+ = 5 V, Enable it and turn on Master Enable |
| Voltmeter | DC for both CH1 and CH2 |

No oscilloscope figure is given. This exercise looks only at DC voltages that do not change with time, so the voltmeter readings are enough.

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CH1 | about +5.00 V | the normal reading against GND |
| CH2 | about −5.00 V | swapping `+` / `-` on the same two points reverses the sign |
| Magnitudes of CH1 and CH2 | the same (5.00 V) | a differential input reads the difference, so only the sign changes, not the size |

Plotting the two readings while V+ is moved over 0–5 V shows the two lines as mirror images
about 0 V.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/graph/01-connections.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 CH2 reads CH1 with the sign reversed
x: V+ setting V 0..5
y: Reading V -6..6
lines:
  CH1 (normal) V: x
  CH2 (reversed) V: -x
notes:
  - mark 5
  - level 0V
```

</details>

## Verification with LTspice (not applicable)

This exercise is only about the sign changing with the direction of the voltmeter's differential input, so there is no circuit for SPICE to look at. A voltmeter reads the difference between two points (+ side − − side), so on the same two points swapping the direction gives +5.00 V and −5.00 V. The magnitude does not change when they are swapped.

## Sources

Original work. The instrument names and operations are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Supplies and Voltmeter sections).
