---
book: analog-discovery
chapter: 6
id: 6-3
title: L and Q of an inductor
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 0c3fe5577bc32a4c3725f6f36735370807ce57b6
---

# 6-3 L and Q of an inductor

A real inductor is also **an L with a winding resistance Rs in series** (Z = Rs + jωL, ω is omega).
With the same reference-resistor method as 6-1 and 6-2, this exercise measures a 10 mH leaded inductor and finds
L and **Q = ωL / Rs**, which tells how good the inductor is.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/03-inductor-l-q.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reference resistor and a 10 mH inductor
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  Rref: resistor 3,3 6,3 680
  Ldut: inductor 9,3 12,3 10m l=$\mathrm{L_{DUT}}$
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

- Rref is 680 Ω (ohms). The measurement is at **10 kHz**, higher than 1 kHz, so a value close to XL (628 Ω) was chosen
- L<sub>DUT</sub> is a 10 mH leaded inductor (for small signals). Its winding resistance is a few Ω to a few tens of Ω
  and is often not in the datasheet, so it is measured

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/breadboard/03-inductor-l-q.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery
board: half
parts:
  Rref: resistor c5 c10 680
  Ldut: inductor/axial d10 d14 10mH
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

The wiring follows the same idea as 6-1 and 6-2. Column 10 is the midpoint of the inductor and Rref.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, **10 kHz**, Amplitude 2 V |
| Scope | CH1 = across Rref, CH2 = across L<sub>DUT</sub>. Range 500 mV/div for both |
| Measure | Amplitude of CH1 and CH2, Phase of CH2 relative to CH1 |

The frequency is 10 kHz rather than 1 kHz to make XL = 2πfL (π is pi) reasonably large, of the same order as
Rref (at 1 kHz XL is only 63 Ω).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/03-inductor-l-q.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH2 (L) leads CH1 (current) 89.3°, Rs is the gap
time: 50us/div
trigger: ch1 rising 0V
ch1: {wave: sine 10kHz 1.46V, range: 500mV/div}
ch2: {wave: sine 10kHz 1.35V phase 89.3deg, range: 500mV/div}
measure: [vpp, freq, phase]
```

</details>

## Values to check

Calculated values. The winding resistance is assumed here to be **Rs ≈ 8 Ω** (check it by measuring).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| XL = 2πfL | 628 Ω | The ideal reactance |
| CH1 (across Rref) | 1.46 V | I ≈ 2.15 mA |
| CH2 (across L<sub>DUT</sub>) | 1.35 V, phase 89.3° | \|Z\| = 628 Ω |
| L = \|Z\|sin(89.3°) / ω | about 10.0 mH | As marked |
| Q = XL / Rs | about 78.5 | The smaller the winding resistance, the larger Q |

How far the phase falls short of 90° tells Rs (the winding resistance). **Near self-resonance this simple model
breaks down** (what happens with a small 100 µH (microhenry) inductor is in 6-4).

## Verification with LTspice

`sim/03-inductor-l-q.cir` solves Fig. 1 (Rref 680 Ω, 10 mH with a winding resistance of 8 Ω in series, W1 amplitude 2 V) at 10 kHz. The winding resistance is the assumption in the text (8 Ω), **not a measurement**.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| CH1 (across Rref) | 1.46 V | 1.46 V | agrees |
| CH2 (across L) | 1.35 V | 1.35 V | agrees |
| \|Z\| | 628 Ω | 628.4 Ω | agrees |
| Phase (CH2 − CH1) | +89.3° | +89.3° | agrees |
| Q = XL / Rs | about 78.5 | 628.3 / 8 = 78.5 | agrees |

</details>

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section).
