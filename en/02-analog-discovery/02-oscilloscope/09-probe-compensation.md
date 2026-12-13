---
book: analog-discovery
chapter: 2
id: 2-9
title: Compensating a 10:1 probe and the effect of input capacitance
tier: 100
source: 自作
board: BB
ja: f535f915438729de0b88618e8da62c50a249efde
---

# 2-9 Compensating a 10:1 probe and the effect of input capacitance

The oscilloscope input is 1 MΩ (megohm) ∥ 24 pF (the breakdown of the input we have been calling "1 MΩ"). The **24 pF
input capacitance** rounds off the waveform more the higher the impedance of the signal source. A 10:1 probe is a tool that
adds "a 9 MΩ resistor + an adjustable capacitor for compensation" in series, so that the input capacitance looks about 1/10
as large while the voltage is read at 1/10. Here a simple 10:1 divider network is built on the breadboard
to check how to adjust the compensation and the effect of the capacitance itself.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/09-probe-compensation.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A 10 kΩ source wired straight vs through a probe
parts:
  W1: square 1,1 1,3 1.65
  Rs: resistor 3,1 5,1 10k
  M1: voltmeter 7,1 7,3 l=$\mathrm{CH1}$
  Rp: resistor 9,1 11,1 9.1M
  Cp: capacitor 9,2 11,2 2.6p l=$C_\mathrm{trim}$
  M2: voltmeter 13,1 13,3 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 5,1 -- 7,1 -- 9,1
  - 9,1 -- 9,2
  - 11,1 -- 11,2
  - 11,1 -- 13,1
  - 1,3 -- 7,3 -- 13,3
```

</details>

- W1 (a 1 kHz, 0–3.3 V square wave) → Rs (10 kΩ, standing in for the internal resistance of the signal source) → node TP.
- CH1 is **wired straight** to TP (no probe). The AD input itself (1 MΩ ∥ 24 pF) hangs on
  TP.
- CH2 is connected from TP through **Rp (9.1 MΩ) in parallel with Cp (an adjustable capacitor for compensation)**.
  Cp is drawn with the symbol of a fixed capacitor, but the real part is a trimmer (adjustable) whose
  capacitance you change with a screwdriver.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/09-probe-compensation.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The source and two input paths on the breadboard
board: half
parts:
  Rs: resistor c5 c10 10k
  Rp: resistor a10 a14 9.1M
  Cp: capacitor e10 e14 2.6p
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W1, 1+, 2+, 1-, GND, 2-]
wires:
  - AD.W1 -- b5 yellow
  - AD.GND -- -t18 black
  - AD.1+ -- b10 orange
  - AD.1- -- -t16 black
  - AD.2+ -- b14 blue
  - AD.2- -- -t20 black
```

</details>

Rs is plugged into columns 5 to 10, and the column 10 end is the source node TP. CH1 (`1+`) is wired straight to
the same column 10 as TP (b10). Rp (row `a`) and Cp (row `e`) sit apart, one above the other, across columns 10 to 14 to make them parallel,
and the column 14 end goes to CH2 (`2+`). GND is gathered with `1-` and `2-` on the top − rail (columns 16 to 20).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Square, 1 kHz, amplitude 1.65 V, offset 1.65 V (0–3.3 V) |
| Scope (CH1) | DC, Range 0–3.3 V (1 V/div), Time/div about 20 µs/div (microseconds) so that the shape of the corner shows |
| Scope (CH2) | DC, Range 0–0.4 V (200 mV/div, because it is attenuated to 1/10) |

Overlay the rising edge that CH2 shows for three settings of C<sub>trim</sub>. The shape of the corner is set by
the probe time constant (R<sub>p</sub> ∥ R<sub>in</sub>) × (C<sub>trim</sub> + C<sub>in</sub>) ≈ 23–31 µs.
This is why Time/div is about 20 µs/div: at 1 µs/div only the flat part after the corner shows.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/09-probe-compensation.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH2 2.6 pF flat, CH3 1 pF round, CH4 10 pF jumps
time: 20us/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: square 1kHz 1.65V offset 1.65V, range: 1V/div, position: -3div}
ch2: {wave: = 0.099 * ch1, range: 200mV/div, position: -3div}
ch3: {wave: = 3.3V * step(t) * (0.099 - 0.059 * exp(-t / 22.5us)), range: 200mV/div, position: -3div}
ch4: {wave: = 3.3V * step(t) * (0.099 + 0.195 * exp(-t / 30.6us)), range: 200mV/div, position: -3div}
cursors: [1us, 100us]
measure: [vmax]
```

</details>

Here 1 pF starts at 3.3 V × 1/(1 + 24) ≈ 0.13 V just after the rising edge and 10 pF at
3.3 V × 10/(10 + 24) ≈ 0.97 V. Both settle to 3.3 V ÷ 10.1 ≈ 0.33 V over a few tens of µs.

## Values to check

The condition for correct compensation is R<sub>p</sub> × C<sub>trim</sub> = R<sub>in</sub> × C<sub>in</sub>
(R<sub>in</sub> = 1 MΩ, C<sub>in</sub> = 24 pF).

C<sub>trim</sub> = (1 MΩ × 24 pF) / 9.1 MΩ ≈ **2.6 pF (calculated value)**

| C<sub>trim</sub> setting | What you see | What it shows |
| --- | --- | --- |
| 2.6 pF (matched) | CH2 is a square wave of the same shape as CH1 (1/10 the amplitude). The corner rises just as fast | the resistive divider ratio (1/10.1 ≈ 1/10) and the capacitive divider ratio agree, so the attenuation is the same at every frequency |
| 1 pF (too small = undercompensated) | the corner is rounded (it looks as if a low-pass filter were applied) | at high frequencies the capacitive divider does not do enough, and the (slow) resistive divider dominates |
| 10 pF (too large = overcompensated) | it jumps up for a moment just after the rising edge, then settles (overshoot) | at high frequencies the capacitive divider wins too much |

With the compensation matched, the input capacitance seen from the probe side drops to
C<sub>trim</sub> and C<sub>in</sub> in series ≈ (2.6 pF × 24 pF) / (2.6 pF + 24 pF)
**≈ 2.3 pF** (about 1/10 of the 24 pF of the straight wire).

| Path | Capacitance seen at TP | Time constant τ (tau) = R<sub>s</sub> × C (calculated) | Rise time t<sub>r</sub> ≈ 2.2τ |
| --- | --- | --- | --- |
| CH1 (wired straight) | 24 pF | 10 kΩ × 24 pF = 240 ns | about 528 ns |
| CH2 (10:1 probe, compensated) | about 2.3 pF | 10 kΩ × 2.3 pF = 23 ns | about 52 ns |

Even with the same 10 kΩ source, **the probe loads TP itself more lightly**,
and the rising edge looks about 10 times faster. This difference in time constant shows that a probe is not only "a tool that makes the voltage smaller"
but also "a tool that reduces the load of the input capacitance".

## Verification with LTspice

`sim/09-probe-compensation.cir` (how well the compensation works) and `sim/09-probe-rise.cir` (the rising edge of each path) solve a 10 kΩ source, the Scope input 1 MΩ ∥ 24 pF and the probe 9.1 MΩ ∥ C<sub>trim</sub> (ideal elements, transient analysis).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Compensation condition C<sub>trim</sub> = 1 MΩ × 24 pF / 9.1 MΩ | 2.6 pF | (formula) | Agrees (2.64 pF) |
| Input capacitance seen from the compensated probe side | about 2.3 pF | (formula) 2.6 pF and 24 pF in series = 2.35 pF | Agrees |
| Rising edge at TP, wired straight (10→90 %) | about 528 ns (τ = 240 ns) | 522 ns | Agrees |
| Rising edge at TP through the probe | about 52 ns | 51.5 ns | Agrees |
| CH2 with C<sub>trim</sub> = 1 pF (just after) | about 0.13 V → to 0.33 V over a few tens of µs | 0.116–0.135 V (after 0.5–1 µs) → 0.323 V | Agrees (the 0.24 µs rise of TP itself comes first) |
| CH2 with C<sub>trim</sub> = 10 pF (peak) | jumps to about 0.97 V, then settles | peak 0.928 V → 0.323 V | Agrees (a little lower because the peak comes before TP has fully risen) |
| CH2 with C<sub>trim</sub> = 2.6 pF (final value) | 3.3 V / 10.1 ≈ 0.33 V | 0.323 V | Agrees (0.99 times from the divider of the 10 kΩ source and TP. The 0.33 V in the text is the ideal 10:1 value) |

</details>

## Sources

Original work. The input impedance (1 MΩ ∥ 24 pF) is from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Input Impedance item under Analog Input).
