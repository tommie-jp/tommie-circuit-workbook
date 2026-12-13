---
book: analog-discovery
chapter: 9
id: 9-10
title: Input impedance (series resistor method)
tier: 200
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: BB
ja: 1584da9c2e5eb1c36e9fc9acf7319ee5629b199b
---

# 9-10 Input impedance (series resistor method)

The input impedance Z<sub>in</sub> of an amplifier decides how heavily it loads the stage before it (the signal
source). Measuring it is simple: put one known resistor Rs between the signal source and the circuit, and read the
voltages at its two ends, V<sub>1</sub> (signal source side) and V<sub>2</sub> (circuit side), on two channels at the
same time. Rs and Z<sub>in</sub> form a divider, so

Z<sub>in</sub> = Rs × V<sub>2</sub> / (V<sub>1</sub> − V<sub>2</sub>)

**Choosing Rs about equal to Z<sub>in</sub>** makes V<sub>2</sub> ≈ V<sub>1</sub> / 2, where errors in the readings
affect Z<sub>in</sub> least. The subject is the common-emitter amplifier of 9-1 (calculated input impedance 7.66 kΩ
(ohms)), and Rs is 7.5 kΩ from E24. With Network, V<sub>2</sub> / V<sub>1</sub> comes out for each frequency, which
gives even the frequency response of Z<sub>in</sub>.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/10-input-impedance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Rs ahead of the 9-1 amp, voltages across it measured
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [V+, 2+, 1+, W1, 1-, 2-, GND]
  Rs: resistor 6,6 9,6 7.5k
  Cin: capacitor 10,6 12,6 1u
  R1: resistor 12,3 12,6 39k
  R2: resistor 13,6 13,9 12k
  Q1: npn 15,6 2SC1815
  Rc: resistor 17,3 17,5 1k
  Re: resistor 17,7 17,9 220
wires:
  - AD.V+ -| 12,3
  - 12,3 -- 17,3
  - AD.W1 -| 5,6
  - 5,6 -- 6,6
  - AD.1+ -| 6,6
  - 9,6 -- 9.5,6
  - AD.2+ -| 9.5,6
  - 9.5,6 -- 10,6
  - 12,6 -- 13,6
  - 13,6 -- Q1.B
  - Q1.C -| 17,5
  - Q1.E -| 17,7
  - AD.1- -| 4,9
  - AD.2- -| 4,9
  - AD.GND -| 4,9
  - 4,9 -- 13,9
  - 13,9 -- 17,9
```

</details>

- Rs (7.5 kΩ) is put ahead of the circuit of 9-1 (R1 39 kΩ, R2 12 kΩ, Rc 1 kΩ, Re 220 Ω, Cin 1 µF) (µ is micro)
- CH1 (1+) is on the W1 side (V<sub>1</sub>), CH2 (2+) between Rs and Cin (V<sub>2</sub>). 1− and 2− are on GND
- The Z<sub>in</sub> measured includes Cin (it is measured ahead of Cin). The 1 µF of Cin is 159 Ω at 1 kHz and hardly
  matters in the midband

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/10-input-impedance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery (9-1 layout plus Rs)
board: half
parts:
  Rs: resistor d10 d16 7.5k
  Cin: capacitor/ceramic c16 c20 1u
  R1: resistor b24 b20 39k
  Rc: resistor d26 d21 1k
  Q1: transistor g20(B) g21(C) g22(E) 2SC1815
  R2: resistor h20 h15 12k
  Re: resistor h22 h27 220
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, W1, 1+, 1-, 2+, 2-]
wires:
  - AD.V+ -- +t5 red
  - AD.GND -- -t6 black
  - AD.W1 -- a10 yellow [h-10]
  - AD.1+ -- b10 orange [h10]
  - AD.1- -- -t13 black
  - AD.2+ -- a16 purple
  - AD.2- -- -t18 black
  - a24 -- +t24 red
  - a26 -- +t26 red
  - e20 -- f20 orange
  - e21 -- f21 gray
  - j15 -- -b15 black
  - j27 -- -b27 black
  - -t28 -- -b28 black
```

</details>

- Add Rs (d10 to d16) to the left of Cin (column 16) in the layout of 9-1, and insert W1 (yellow) and 1+ (orange) in
  column 10 and 2+ (purple) in column 16. Remove 2+, which was on the collector in 9-1
- The orientation of Q1 (flat face to the back) and the other parts are the same as 9-1

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Wavegen | W1: Sine, 1 kHz, Amplitude 100 mV (V<sub>2</sub> puts about 50 mV into the base, the same size as 9-1) |
| Scope | Both CH1 and CH2 at 50 mV/div, 200 µs/div. Vpp and Phase in Measurements |
| Network (frequency response) | Sweep 10 Hz–1 MHz, 101 points, amplitude 100 mV, Reference = CH1, DUT = CH2 |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/scope/10-input-impedance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 1 kHz V2 (CH2) is about half V1, so Zin ≈ Rs
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 100mV, range: 50mV/div}
ch2: {wave: sine 1kHz 50.3mV phase -0.6deg, range: 50mV/div}
measure: [vpp, freq, phase]
```

</details>

Fig. 3 shows calculated values with Z<sub>in</sub> = 7.60 kΩ − j159 Ω. V<sub>2</sub> / V<sub>1</sub> = 0.503, with a
phase lag of 0.6°. From the ratio of Vpp, Z<sub>in</sub> = 7.5 kΩ × 0.503 / (1 − 0.503) = 7.6 kΩ. Both traces are at
the same 50 mV/div so that the ratio of the heights is V<sub>2</sub> / V<sub>1</sub> directly.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Rs | Resistor (1/4 W) | 7.5 kΩ (about the same as Z<sub>in</sub>; E24) |
| R1, R2 | Resistor (1/4 W) | 39 kΩ, 12 kΩ |
| Rc, Re | Resistor (1/4 W) | 1 kΩ, 220 Ω |
| Cin | Multilayer ceramic capacitor | 1 µF (105) |
| Q1 | NPN transistor | 2SC1815 |
| — | Power supply | V+ of the Analog Discovery (5 V) |

## Values to check

Calculated values, assuming hFE = 200 and I<sub>e</sub> = 2.17 mA (r<sub>e</sub>′ = 11.5 Ω) (the same as 9-1).

| Item | Calculated value | What it shows |
| --- | --- | --- |
| Resistance seen from the base, hFE (Re + r<sub>e</sub>′) | 46.3 kΩ | the emitter resistance looks hFE times larger |
| Z<sub>in</sub> = R1 ∥ R2 ∥ hFE (Re + r<sub>e</sub>′) | 7.66 kΩ | the 9.18 kΩ of the divider decides most of it |
| With the 1 MΩ input resistance of CH2 in parallel | 7.60 kΩ | the instrument load makes it look 0.8 % smaller |
| V<sub>2</sub> / V<sub>1</sub> at 1 kHz | 0.503 | Rs and Z<sub>in</sub> are nearly equal |
| \|Z<sub>in</sub>\| at 20 Hz | 11.0 kΩ | the 7.96 kΩ of Cin adds in series |
| Z<sub>in</sub> at hFE 120 and 400 | 6.85, 8.28 kΩ | the effect of hFE is diluted by R1 ∥ R2 |

Converting the result of Network (the complex V<sub>2</sub> / V<sub>1</sub>) to Z<sub>in</sub> with the formula above
gives the following shape.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/graph/10-input-impedance.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 |Zin| 7.6 kΩ midband, Cin low, capacitance high
x: Frequency Hz log 10..1M
y: Input impedance kΩ 0..20
lines:
  Calculated kΩ: sqrt(7.60^2 + (1/(2*pi*x*1u)/1000)^2)
  LTspice kΩ:
    - 10 17.52
    - 20 10.95
    - 50 8.22
    - 100 7.75
    - 1k 7.59
    - 10k 7.59
    - 100k 7.45
    - 300k 6.56
    - 1M 3.49
notes:
  - level 7.5kΩ
  - mark 20
  - mark 1k
```

</details>

- From 100 Hz to 100 kHz it is flat at 7.5–7.8 kΩ. This is the value written in the table as "the input impedance"
- Below 100 Hz the reactance of Cin raises it. Above 300 kHz the 24 pF of CH2 and the capacitance of the transistor
  lower it (the Miller effect, where the base-collector capacitance looks larger by the gain)
- Error estimate: a 1 % error in reading V<sub>2</sub> / V<sub>1</sub> shifts Z<sub>in</sub> by about 2 % (with
  Rs = Z<sub>in</sub>). With Rs at 1/10 of Z<sub>in</sub>, the same 1 % becomes about 11 %

## Verification with LTspice

`sim/10-input-impedance.cir` solves Fig. 1 in AC. The input of CH2 (1 MΩ ∥ 24 pF) is attached to node V<sub>2</sub>, and Z<sub>in</sub> = Rs × V<sub>2</sub> / (V<sub>1</sub> − V<sub>2</sub>) is read.
Q1 uses the same 2SC1815 model as 9-1 (BF changed over 120, 200 and 400). **It is an assumption, not a measured value**.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| V<sub>2</sub> / V<sub>1</sub> at 1 kHz | 0.503 | 0.503 | Agrees |
| \|Z<sub>in</sub>\| at 1 kHz (hFE 200) | 7.60 kΩ | 7.59 kΩ | Agrees |
| hFE 120, 400 | 6.85, 8.28 kΩ | 6.86, 8.26 kΩ | Agrees |
| \|Z<sub>in</sub>\| at 20 Hz | 11.0 kΩ | 10.95 kΩ | Agrees |
| \|Z<sub>in</sub>\| at 10 Hz | 17.6 kΩ | 17.5 kΩ | Agrees |
| \|Z<sub>in</sub>\| at 100 kHz, 1 MHz | starts to fall from the flat part | 7.45, 3.49 kΩ | the effect of capacitances not in the calculation (Cin only) |

</details>

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer).
Reference: [Input impedance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/入力インピーダンス)
