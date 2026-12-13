---
book: analog-discovery
chapter: 2
id: 2-4
title: Measuring current with a differential input — across 1 Ω
tier: 50
source: 自作
board: BB
ja: a629dde40fc9b72af5dc0e950a5f51b3bc7a39bf
---

# 2-4 Measuring current with a differential input — across 1 Ω

An oscilloscope has no input that measures current directly. But **put a small known resistor such as 1 Ω (ohm)
in series and read the voltage across it with a differential input**, and the voltage reading is the
current in mA (V = I × 1 Ω, so the value in mV = the value in mA).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/04-differential-current.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Measuring the LED current with 1 Ω
parts:
  V1: vsource 1,1 1,4 5
  R1: resistor 1,1 3,1 330
  D1: led 3,1 5,1
  Rs: resistor 5,1 5,4 1
  M1: voltmeter 7,1 7,4 l=$\mathrm{CH1}$
  G1: ground 1,4
wires:
  - 5,1 -- 7,1
  - 1,4 -- 5,4 -- 7,4
```

</details>

V+ (5 V) → R1 (330 Ω) → LED → Rs (1 Ω, current sensing) → GND. Connect CH1 (`1+` /
`1-`) across Rs and read it differentially.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/04-differential-current.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Measuring the LED current on the breadboard
board: half
parts:
  R1: resistor b8 b12 330
  D1: led c12(A) c14(K) red i=9.1mA vf=2.0V
  Rs: resistor e14 e18 1R
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, 1+, 1-, GND]
wires:
  - AD.V+ -- a8 red
  - AD.1+ -- a14 orange
  - a18 -- -t18 black
  - AD.1- -- -t20 black
  - AD.GND -- -t22 black
```

</details>

Rs (1 Ω) continues from the LED cathode (column 14). CH1 (`1+`) is taken from another hole of column 14
(a14). The far end of Rs (column 18) and `1-` go down to the GND rail.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable |
| Scope (CH1) | DC, narrow the Range to about ±50 mV (the voltage across 1 Ω is very small) |

Narrowed to 2 mV/div, the 9.1 mV DC level appears about halfway up the screen.
DC has no edge, so the trigger does not fire (with the trigger Mode on Auto, the trace keeps running).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/04-differential-current.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 2 mV/div, Rs reads 9.1 mV (= 9.1 mA)
time: 1ms/div
trigger: ch1 rising
ch1: {wave: dc 9.06mV, range: 2mV/div, position: -3div}
measure: [avg]
```

</details>

## Values to check

| Measure | Expected value (calculated) | Calculation |
| --- | --- | --- |
| LED current | about 9.1 mA | (5 V − LED V<sub>F</sub> 2.0 V) ÷ (330 Ω + 1 Ω) ≈ 9.06 mA |
| CH1 (across Rs) | about 9.1 mV | 9.06 mA × 1 Ω. **The value in mV is the value in mA** |
| Power in Rs | about 0.08 mW | 9.06 mA × 9.1 mV. Negligible next to R1 (about 27 mW), so as a measuring resistor it barely disturbs the current |

With the Range left as usual (±5 V or so), 9 mV looks like almost a single line on the screen.
**Narrowing the Range to fit the value you want to measure** is the trick for reading small voltages.

## Verification with LTspice (not applicable)

Checked by DC arithmetic. Assuming an LED V<sub>F</sub> of 2.0 V, the current is (5 − 2.0) / (330 + 1) = 9.06 mA, the voltage across Rs is 9.06 mA × 1 Ω = 9.06 mV, the power in Rs is 9.06 mA × 9.06 mV = 0.082 mW and the power in R1 is (9.06 mA)² × 330 Ω = 27 mW. These agree with the values in the text.

## Sources

Original work.

See also: [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope), [Differential amplifier (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/差動増幅回路)
