---
book: analog-discovery
chapter: 6
id: 6-2
title: C and ESR of a capacitor
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 9c2d89f8c94b3eac2d4156a9e16f5bf7aa96f2f8
---

# 6-2 C and ESR of a capacitor

A real capacitor has not only the ideal C but also **a small resistance in series (ESR)**.
With the same reference-resistor method as 6-1, this exercise measures Z = ESR − j/(ωC) (ω is omega) of an electrolytic
capacitor, takes |Z| from the amplitude ratio, and separates ESR and C using the phase.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/02-capacitor-c-esr.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reference resistor and electrolytic capacitor
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  Rref: resistor 3,3 6,3 33
  Cdut: ecap 9,3 12,3 4.7u l=$\mathrm{C_{DUT}}$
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

- C<sub>DUT</sub> is a small 4.7 µF (microfarad) electrolytic capacitor. **An electrolytic capacitor has polarity**,
  so put the striped side (−) toward GND
- Rref is 33 Ω (ohms). Choosing a value close to |Z|, the sum of ESR (a few Ω) and Xc (a few tens of Ω),
  makes the CH1 and CH2 amplitudes the same order of magnitude and easy to read

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/breadboard/02-capacitor-c-esr.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery
board: half
parts:
  Rref: resistor c5 c10 33
  Cdut: capacitor/electrolytic d10(+) d14(-) 4.7uF v=16V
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

- Put the **striped side (−) of the electrolytic capacitor in column 14, the GND side**. Inserted the other way, it is destroyed
- The wiring follows the same idea as 6-1. Column 10 is the midpoint of Rref and the capacitor

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, 1 kHz, Amplitude 0.4 V, **Offset 0.5 V** (so that no reverse voltage is applied to the electrolytic capacitor) |
| Scope | CH1 = across Rref, CH2 = across C<sub>DUT</sub>. Range 100 mV/div for both (CH2 shifted down 5 divisions to center the 0.5 V offset) |
| Measure | Amplitude of CH1 and CH2, Phase of CH2 relative to CH1 |

**Why W1 gets an offset.** With a sine wave without offset, the voltage across C<sub>DUT</sub> swings ±0.26 V around
0 V, and every half cycle the − side of the electrolytic capacitor is higher than the + side (reverse voltage).
With an Offset of 0.5 V, the capacitor is charged to 0.5 V and swings ±0.26 V on top of it
(about 0.24–0.76 V), so the + side stays higher throughout the measurement. No DC flows through Rref
(charging is over in 33 Ω × 4.7 µF ≈ 0.16 ms), so CH1 stays centered on 0 V and only CH2 is
lifted by 0.5 V. Amplitude and Phase look only at the AC part, so the values below do not change.

Xc is still larger than ESR, so the phase is close to −90° but not exactly −90°.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/02-capacitor-c-esr.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH2 (C) lags CH1 (current) 76.7°, ESR is the gap
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.248V, range: 100mV/div}
ch2: {wave: sine 1kHz 0.262V offset 0.5V phase -76.7deg, range: 100mV/div, position: -5div}
measure: [vpp, avg, phase]
```

</details>

Half of Vpp is the amplitude in the table (CH1 0.248 V, CH2 0.262 V). The Avg of 0.5 V on CH2 is the offset.

## Values to check

Calculated values. ESR is often not in the datasheet. Here **ESR ≈ 8 Ω** is assumed as a rough guide for a small
electrolytic capacitor (4.7 µF) (a measurement varies from part to part).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Xc = 1/(2πfC) (π is pi) | 33.9 Ω | The ideal reactance |
| CH1 (across Rref) | 0.248 V | I ≈ 7.5 mA |
| CH2 (across C<sub>DUT</sub>) | 0.262 V, phase −76.7° | \|Z\| = 34.8 Ω |
| ESR and C separated | ESR ≈ \|Z\|cos(76.7°) = 8 Ω, Xc ≈ \|Z\|sin(76.7°) = 33.9 Ω → C ≈ 4.7 µF | The amount by which the phase is shallower than −90° is the ESR |

How far the phase falls short of −90° tells the size of the ESR. **Replace it with a ceramic capacitor and the phase
is almost −90°** (compared in 6-6).

## Verification with LTspice

`sim/02-capacitor-c-esr.cir` solves Fig. 1 (Rref 33 Ω, 4.7 µF with an ESR of 8 Ω in series, W1 amplitude 0.4 V) at 1 kHz. The ESR is the assumption in the text (8 Ω), **not a measurement**. The 0.5 V offset is DC and does not appear in the AC analysis.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| CH1 (across Rref) | 0.248 V | 0.248 V | agrees |
| CH2 (across C) | 0.262 V | 0.262 V | agrees |
| \|Z\| | 34.8 Ω | 34.8 Ω (= 33 Ω × 1.054) | agrees |
| Phase (CH2 − CH1) | −76.7° | −76.7° | agrees |
| ESR worked back | 8 Ω | \|Z\| cos 76.7° = 8.0 Ω | agrees |

</details>

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section).
