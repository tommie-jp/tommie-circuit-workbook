---
book: analog-discovery
chapter: 2
id: 2-3
title: Reading the RC time constant with cursors
tier: 50
source: 自作
board: BB
ja: 2538f2716a20d88c409a912606220f6e73711c78
---

# 2-3 Reading the RC time constant with cursors

Pass a square wave through an RC low-pass filter, read the charging curve with cursors and check the time constant
τ (tau) = RC. This exercise measures a "time difference", which the automatic measurements (2-2) do not give,
directly with cursors.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/03-cursors-rc.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Step response of an RC low-pass filter
parts:
  M1: voltmeter 1,1 1,3 l=$\mathrm{CH1}$
  W1: square 3,1 3,3 1.65
  R1: resistor 3,1 5,1 10k
  C1: capacitor 5,1 5,3 100n
  M2: voltmeter 7,1 7,3 l=$\mathrm{CH2}$
  G1: ground 3,3
wires:
  - 1,1 -- 3,1
  - 5,1 -- 7,1
  - 1,3 -- 3,3 -- 5,3 -- 7,3
```

</details>

W1 (a 100 Hz, 0–3.3 V square wave) goes through R1 (10 kΩ (kilohms)) and C1 (100 nF) in series.
CH1 is the W1 output itself (the square wave). CH2 is across C1 (the charge and discharge curve).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/03-cursors-rc.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Measuring an RC low-pass filter on the breadboard
board: half
parts:
  R1: resistor c7 c10 10k
  C1: capacitor d10 d15 100n
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, W1, 2+, 1-, GND, 2-]
wires:
  - AD.W1 -- b7 yellow
  - AD.GND -- b15 black
  - AD.1+ -- a7 orange
  - AD.1- -- a15 black
  - AD.2+ -- b10 blue
  - AD.2- -- c15 black
```

</details>

R1 and C1 share the midpoint (the junction of R and C) in the holes of column 10. CH2 reads from that midpoint
(b10) and GND (c15).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Square, 100 Hz, amplitude 1.65 V, offset 1.65 V (0–3.3 V) |
| Scope (CH1, CH2) | DC, Time/div about 1 ms |
| Cursors | Two vertical cursors in X (time) mode |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/03-cursors-rc.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 C (CH2) reaches 2.09 V at 1 τ = 1 ms on the cursors
time: 1ms/div
trigger: ch1 rising 1.65V
ch1: {wave: square 100Hz 1.65V offset 1.65V, range: 500mV/div, position: -3div}
ch2: {wave: ch1 | rc 1ms, range: 500mV/div, position: -3div}
cursors: [0, 1ms]
measure: [vpp, vmax]
notes:
  - text ch2 1ms 2.09V: 63.2 % at 1 τ
```

</details>

CH1 and CH2 are overlaid at the same 500 mV/div and the same reference. The left half of the screen is the discharge of the previous half period.

## Values to check

τ = R × C = 10 kΩ × 100 nF = **1.00 ms (calculated value)**.

| Cursor position | Expected value | What it shows |
| --- | --- | --- |
| First cursor: the rising edge of CH1 (the moment it goes from 0 V to 3.3 V) | t = 0 ms | the start of charging |
| Second cursor: where CH2 reaches 2.09 V (= 0.632 × 3.3 V) | t ≈ 1.00 ms | the property of an RC circuit that it rises to 63.2 % in 1 τ |
| Difference between the two cursors (Δt (Δ is delta)) | 1.00 ms ≈ agrees with the calculated τ | the cursors read the time constant directly |
| CH2 after half a period (5 ms) | almost at 3.3 V (99.3 % at 5 τ) | half a period is 5 τ or more, so it charges fully before the next transition |

## Verification with LTspice

`sim/03-cursors-rc.cir` passes a 100 Hz, 0–3.3 V square wave through R1 10 kΩ and C1 100 nF (ideal elements, transient analysis). The readings start at the rising edge of the second period (t = 10 ms).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Voltage on C at 1 τ = 1 ms after the rising edge | 2.09 V (= 0.632 × 3.3 V. 2.08 V before the fix) | 2.095 V | Agrees. The 0.022 V left over from the discharge of the previous half period rides on 0.632 × 3.3 = 2.086 V, giving 2.095 V. The 2.08 V in the text, Fig. 3 and the table was corrected to 2.09 V |
| End of half a period (5 ms = 5 τ) | almost at 3.3 V (99.3 %) | 3.278 V (= 3.3 × 0.993) | Agrees |
| Just before the rising edge (bottom of the discharge) | not in the text | 0.022 V | For reference (3.3 × e<sup>−5</sup>) |

</details>

## Sources

Original work.

See also: [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope), [Time constant (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/時定数), [RC circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/RC回路)
