---
book: analog-discovery
chapter: 6
id: 6-9
title: DC bias dependence of a ceramic capacitor (X7R)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 0d631fd06fb2846096b94b5f8e6c82df1278345c
---

# 6-9 DC bias dependence of a ceramic capacitor (X7R)

X7R and X5R multilayer ceramic capacitors (high-permittivity types) **lose capacitance when a DC voltage is applied**.
The polarization of the barium titanate dielectric lines up with the DC field, and less of it is left to respond to AC.
A capacitor marked 10 µF (microfarads) may work as only about 6 µF in a 5 V circuit.
With the same reference-resistor circuit as 6-2 and 6-6, the offset of W1 is changed from 0 to 4 V, and the
capacitance is read from the amplitude ratio at the same 1 kHz.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/09-ceramic-dc-bias.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Rref and an X7R ceramic (W1 offset is the DC bias)
parts:
  AD:
    type: device
    at: 1,1
    label: Analog Discovery
    pins: [W1, GND, 1+, 1-, 2+, 2-]
    turn: mirror
  Rref: resistor 3,3 6,3 22
  Cdut: capacitor 9,3 12,3 10u l=$\mathrm{C_{DUT}}$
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

- C<sub>DUT</sub> is a 10 µF, 25 V X7R (a leaded multilayer ceramic capacitor)
- Rref (the reference resistor) is 22 Ω (ohms), of the same order as X<sub>C</sub> at 1 kHz (15.9–26 Ω), so that CH1 and CH2 swing about equally
- The DC bias is given by the offset of W1. No DC flows through Rref (charging is over in 22 Ω × 10 µF = 0.22 ms), so
  the offset appears unchanged across C<sub>DUT</sub>

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/breadboard/09-ceramic-dc-bias.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery (same layout as 6-2)
board: half
parts:
  Rref: resistor c5 c10 22
  Cdut: capacitor/ceramic d10 d14 10uF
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

- The wiring is the same as 6-2; column 10 is the midpoint of Rref and C<sub>DUT</sub>. A ceramic capacitor has no polarity, so either way round is fine
- Unlike an electrolytic capacitor, raising the offset from 0 V raises no concern about reverse voltage

## Instrument settings

The instruments are the Wavegen and Scope of the Analog Discovery 3 (as in 6-2; read at 1 kHz).

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, 1 kHz, Amplitude 0.2 V, **Offset changed 0 V → 1 V → 2 V → 3 V → 4 V** |
| Scope | CH1 = across Rref, CH2 = across C<sub>DUT</sub>. Range 50 mV/div for both. CH2 has its Offset reduced by the bias to center it |
| Measure | Amplitude of CH1 and CH2, Phase of CH2 relative to CH1 |

**Procedure.** After changing the offset, wait about 10 seconds before reading (the capacitance of an X7R moves a little just after the voltage changes; the waiting time is a rough guide).
From the ratio of the amplitudes read, C = 1 / (2π (pi) × f × Rref × V<sub>CH2</sub> / V<sub>CH1</sub>).
The phase stays at −90° at every bias; only the amplitude ratio changes.
Offset + amplitude is 4.2 V, within the ±5 V that W1 can put out.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/09-ceramic-dc-bias.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 4 V bias CH2 (C) exceeds CH1, C fell to 6.1 µF
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.129V, range: 50mV/div}
ch2: {wave: sine 1kHz 0.153V offset 4V phase -90deg, range: 50mV/div, position: -80div}
measure: [vpp, avg, phase]
```

</details>

Fig. 3 is the one point at 4 V (calculated values). At 0 V, CH1 is 0.162 V and CH2 is 0.117 V: the larger and smaller trade places.

## Parts

| Part | Value, type | Note |
| --- | --- | --- |
| Rref | 22 Ω, 1/4 W | The current is at most 7.4 mA in amplitude. The power is 0.6 mW |
| C<sub>DUT</sub> | 10 µF, 25 V, X7R, leaded multilayer ceramic capacitor | For comparison, a film capacitor of the same 10 µF, or a C0G of 1 µF or less (its capacitance does not change with voltage) |
| Power supply | W1 offset 0–4 V | The DC bias covers the range of voltages applied in a 5 V circuit |

## Values to check

Calculated values. **The way the capacitance falls is an assumption**: C(V) = 10 µF / (1 + (V / 5 V)²) (about 40 % less at 4 V).
The way it falls differs a lot with the product, the size and the rated voltage (smaller parts with lower ratings lose more); replace it with a measurement.

| Bias | Assumed C | X<sub>C</sub> | CH1 (Rref) | CH2 (C<sub>DUT</sub>) | V<sub>CH2</sub> / V<sub>CH1</sub> |
| --- | --- | --- | --- | --- | --- |
| 0 V | 10.0 µF | 15.9 Ω | 0.162 V | 0.117 V | 0.723 |
| 1 V | 9.62 µF | 16.5 Ω | 0.160 V | 0.120 V | 0.752 |
| 2 V | 8.62 µF | 18.5 Ω | 0.153 V | 0.129 V | 0.839 |
| 3 V | 7.35 µF | 21.6 Ω | 0.143 V | 0.140 V | 0.984 |
| 4 V | 6.10 µF | 26.1 Ω | 0.129 V | 0.153 V | 1.186 |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/graph/09-ceramic-dc-bias.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 X7R C falls with bias, 6.1 µF at 4 V (assumed)
x: Bias voltage V 0..4.5
y: Capacitance µF 0..11
lines:
  X7R 10 µF µF: 10/(1+(x/5)^2)
notes:
  - mark 0
  - mark 2
  - mark 4
```

</details>

What it shows:

- **The marked capacitance is the value at 0 V.** When an X7R is used for decoupling or smoothing a 5 V supply, the working capacitance is smaller than marked.
  Check the capacitance at the voltage you use in the datasheet or the manufacturer's characteristic tables before choosing
- Even at the same 10 µF, parts with a higher rated voltage or a larger body lose less (the dielectric layers are thicker and the field is weaker)
- With C0G (NP0) or film capacitors, the ratio does not change in this measurement. Together with "ceramic capacitors have a small ESR" of 6-6,
  choose among ceramics **C0G for accurate capacitance and X7R for large capacitance**

## Verification with LTspice

`sim/09-ceramic-dc-bias.cir` runs an AC analysis of Fig. 1 (Rref 22 Ω, C<sub>DUT</sub> the assumed capacitance at each bias, W1 amplitude 0.2 V) at 1 kHz.
A SPICE C does not change with voltage, so it was solved **with the capacitance stepped for each bias** (`.step`). The way the capacitance falls is the assumption in the text, **not a measurement**. The ESR is assumed to be 0.02 Ω, as in 6-6.
The phase is the phase of V(CH2) minus the phase of the current in Rref.

<details><summary>Results table</summary>

| Bias | Values in the text (CH1, CH2, phase) | LTspice | Verdict |
| --- | --- | --- | --- |
| 0 V (10.0 µF) | 0.162 V, 0.117 V, ratio 0.723, −90° | 0.162 V, 0.117 V, ratio 0.723, −89.93° | agrees |
| 2 V (8.62 µF) | 0.153 V, 0.129 V, ratio 0.839 | 0.153 V, 0.128 V, ratio 0.839 | agrees |
| 4 V (6.10 µF) | 0.129 V, 0.153 V, ratio 1.186, −90° | 0.129 V, 0.153 V, ratio 1.186, −89.96° | agrees |

</details>

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen and Scope sections).
