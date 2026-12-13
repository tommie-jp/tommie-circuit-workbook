---
book: analog-discovery
chapter: 6
id: 6-16
title: Impedance of a thermistor and a CdS cell vs temperature and light
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 1a4897c44a41ad60a7158c578a215e9d097ad5ff
---

# 6-16 Impedance of a thermistor and a CdS cell vs temperature and light

The sensors used in 8-1 (CdS) and 8-2 (thermistor) of the circuits book are **resistors** whose value changes with temperature or light.
With the same reference-resistor circuit as 6-1, this exercise reads \|Z\| and phase at 1 kHz and follows in numbers how the resistance changes with temperature and brightness.
A DC multimeter can read them too, but measuring with a small AC current also confirms **that the phase is 0° (a pure resistance)**,
and the current is so small that self-heating can be ignored.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/16-thermistor-cds.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Rref and a thermistor (CdS goes in the same place)
parts:
  AD:
    type: device
    at: 1,1
    label: Analog Discovery
    pins: [W1, GND, 1+, 1-, 2+, 2-]
    turn: mirror
  Rref: resistor 3,3 6,3 10k
  TH1: thermistor-ntc 9,3 12,3 10k
  G1: ground 14,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 6,3
  - 6,3 -- 9,3
  - AD.2+ -| 9,3
  - AD.2- -| 12,3
  - 12,3 -- 14,3
  - AD.GND -| 14,3
```

</details>

- TH1 is an NTC thermistor, 10 kΩ (kilohms) at 25 °C, B constant 3950 (the same one as in 8-2 of the circuits book). The CdS cell is a GL5528 (the same one as in 8-1),
  swapped into the same holes
- Rref (the reference resistor) is 10 kΩ, the same value as the thermistor at 25 °C and the CdS cell at 10 lux (both around 10 kΩ)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/breadboard/16-thermistor-cds.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery (same layout as 6-2)
board: half
parts:
  Rref: resistor c5 c10 10k
  TH1: thermistor-ntc d10 d14 10k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, 1+, 1-, 2+, 2-, GND]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [h10]
  - AD.1- -- a10 green
  - AD.2+ -- b10 white [h10]
  - AD.2- -- b14 gray
  - a14 -- -t14 black
  - AD.GND -- -t17 black
```

</details>

- The wiring is the same as 6-2; column 10 is the midpoint of Rref and the sensor. Neither the thermistor nor the CdS cell has polarity
- To measure at 0 °C and 50 °C, extend the thermistor with two wires (to columns 10 and 14), put it in a plastic bag and sink it in ice water or lukewarm water
  (do not put it directly in the water)

## Instrument settings

The instruments are the Wavegen and Scope of the Analog Discovery 3 (reading one point at a time). Impedance set to a single point at 1 kHz also works. The same goes for the AD2.

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, 1 kHz, Amplitude 0.5 V |
| Scope | CH1 = across Rref, CH2 = across the sensor. Range 100 mV/div for both |
| Measure | Amplitude of CH1 and CH2, Phase of CH2 relative to CH1. R = Rref × V<sub>CH2</sub> / V<sub>CH1</sub> |

**How to make the temperatures.** Room temperature (assumed 25 °C), pinched between fingers (about 32 °C), ice water (0 °C), lukewarm water at 50 °C. Read a thermometer placed beside it.
**How to make the light levels.** Covered by a hand (about 1 lux), a dim room (10 lux), a bright room (100 lux), by a window (1,000 lux). The lux values are rough guides
(reading them with a light-meter app on a smartphone helps).
**The current is small.** At most 0.5 V / 10.4 kΩ ≈ 48 µA (microamperes); the power in the sensor is a few µW and the self-heating is of the order of 0.01 °C (a rough guide).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/16-thermistor-cds.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 32 °C (fingers) CH2 is below CH1, phase 0°
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.288V, range: 100mV/div}
ch2: {wave: sine 1kHz 0.212V, range: 100mV/div}
measure: [vpp, phase]
```

</details>

At 25 °C, CH1 and CH2 are both 0.25 V and overlap. Pinched between fingers, CH2 falls (an NTC thermistor's resistance falls as it warms),
and from the ratio 0.212 / 0.288 = 0.74 R reads 7.38 kΩ.

## Parts

| Part | Value, type | Note |
| --- | --- | --- |
| Rref | 10 kΩ, 1/4 W | |
| TH1 | NTC thermistor 10 kΩ at 25 °C, B constant 3950 | The same as 8-2 of the circuits book |
| CdS | GL5528 (8–20 kΩ at 10 lux) | The same as 8-1 of the circuits book |

## Values to check

Calculated values. The thermistor follows R(T) = 10 kΩ × exp{3950 × (1/T − 1/298.15)} (T is the absolute temperature [K] = °C + 273.15).
The CdS cell is 10 kΩ at 10 lux, as in 8-1, and **R ∝ (illuminance)<sup>−0.7</sup> is assumed** (a rough guide for the GL5528; parts vary a lot).

| Sensor | Condition | R | CH1 | CH2 | Phase |
| --- | --- | --- | --- | --- | --- |
| Thermistor | 0 °C (ice water) | 33.6 kΩ | 0.115 V | 0.385 V | 0° |
| Thermistor | 25 °C (room temperature) | 10.0 kΩ | 0.250 V | 0.250 V | 0° |
| Thermistor | 32 °C (fingers) | 7.38 kΩ | 0.288 V | 0.212 V | 0° |
| Thermistor | 50 °C (lukewarm water) | 3.59 kΩ | 0.368 V | 0.132 V | 0° |
| CdS | 1 lux (covered by a hand) | 50.1 kΩ | 0.083 V | 0.417 V | 0° |
| CdS | 10 lux | 10.0 kΩ | 0.250 V | 0.250 V | 0° |
| CdS | 100 lux | 2.00 kΩ | 0.417 V | 0.083 V | 0° |
| CdS | 1,000 lux | 398 Ω | 0.481 V | 0.019 V | 0° |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/graph/16-thermistor-cds-1.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 NTC, 33.6 kΩ at 0 °C to 3.59 kΩ at 50 °C
x: Temperature °C 0..60
y: Resistance Ω log 2k..50k
lines:
  NTC 10 kΩ B3950 Ω: 10k*exp(3950*(1/(x+273.15)-1/298.15))
notes:
  - mark 0
  - mark 25
  - mark 32
  - mark 50
```

</details>

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/graph/16-thermistor-cds-2.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 CdS, 10× the light gives 1/5 the R (log-log line)
x: Illuminance lx log 1..1000
y: Resistance Ω log 100..100k
lines:
  CdS GL5528 Ω: 10k*(x/10)^(-0.7)
notes:
  - mark 1
  - mark 10
  - mark 100
```

</details>

What it shows:

- **The phase is 0° under every condition**: at 1 kHz both sensors are pure resistances. Only the resistance value moves with temperature and light
- The thermistor changes exponentially with temperature: near 25 °C, about −4.4 % per 1 °C (calculated as B / T² = 3950 / 298²)
- **A high resistance reads low because of the instrument inputs.** 1− of CH1 and 2+ of CH2 both connect to the top end of the sensor, so two AD3 inputs (1 MΩ (megohm) each)
  in parallel = 500 kΩ sit across the sensor. A CdS cell at 1 lux (50.1 kΩ) reads 45.6 kΩ, 9 % low. When measuring a dark CdS cell (several hundred kΩ and up),
  subtract this with the Open compensation of 6-7 or read it with a DC multimeter
- After the light changes, a CdS cell takes time to settle, longer when it gets darker (a few seconds, a rough guide). Wait until the reading stops moving before recording

## Verification with LTspice

`sim/16-thermistor-cds.cir` steps the sensor of Fig. 1 (Rref 10 kΩ, W1 amplitude 0.5 V) through the resistances of the table (`.step`) and runs an AC analysis at 1 kHz.
The resistance values come from the equations and assumptions in the text, **not measurements**. The case with the instrument inputs (500 kΩ for the two) attached was also solved.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| CH1 and CH2 at 32 °C (7.38 kΩ) | 0.288 V, 0.212 V | 0.2877 V, 0.2123 V, phase 0° | agrees |
| CH1 and CH2 at 0 °C (33.6 kΩ) | 0.115 V, 0.385 V | 0.1146 V, 0.3854 V | agrees |
| CH2 at 1,000 lux (398 Ω) | 0.019 V | 0.0191 V | agrees |
| R read at 1 lux (50.1 kΩ) with the 500 kΩ inputs | 45.6 kΩ (−9 %) | 45.55 kΩ (V<sub>CH2</sub> divided by the current in Rref) | agrees |

</details>

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen and Scope sections). The values of the thermistor and the CdS cell are the same assumptions as in 8-2 and 8-1 of the circuits book.
See also: [Thermistor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%B5%E3%83%BC%E3%83%9F%E3%82%B9%E3%82%BF)
