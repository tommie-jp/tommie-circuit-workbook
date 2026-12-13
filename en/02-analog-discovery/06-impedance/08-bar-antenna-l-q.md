---
book: analog-discovery
chapter: 6
id: 6-8
title: L and Q of a bar antenna
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: f6cae6a8d7eff487c32dcf2e5238347469303720
---

# 6-8 L and Q of a bar antenna

The ferrite bar antenna of an AM radio is itself an **inductor** wound on a ferrite rod.
With the same reference-resistor method as 6-3 (a 10 mH leaded inductor), this exercise measures the L and Q of the
bar antenna coil (typical value L ≈ 330 µH (microhenries)). It is groundwork for 5-21 (the tuning curve of a bar
antenna and a variable capacitor).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/08-bar-antenna-l-q.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reference resistor and the bar antenna coil
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  Rref: resistor 3,3 6,3 220
  Lant: inductor 9,3 12,3 330u l=$\mathrm{L_{ANT}}$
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

- Rref is 220 Ω (ohms). The measurement is at **100 kHz**, so a value close to XL (about 207 Ω) was chosen
- L<sub>ANT</sub> is the winding of the bar antenna (330 µH is used as a typical value. Real ones often have a
  tap; here the two ends of the whole winding are measured)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/breadboard/08-bar-antenna-l-q.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery
board: half
parts:
  Rref: resistor c5 c10 220
  Lant:
    type: device
    at: bottom
    label: Bar Antenna
    pins: [A, B]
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
  - Lant.A -- e10 brown
  - Lant.B -- e14 brown
  - AD.2- -- b14 gray
  - a14 -- -t14 black
  - AD.GND -- -t17 black
```

</details>

- The bar antenna is not a two-pin part that sits on the board, so like the AD it is drawn as **a device outside the
  breadboard**, on the bottom edge (`at: bottom`). The two ends of the winding (A, B) are taken by wires to
  columns 10 and 14
- The wiring follows the same idea as 6-3. Column 10 is the midpoint of the coil and Rref

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, **100 kHz**, Amplitude 1 V |
| Scope | CH1 = across Rref, CH2 = across L<sub>ANT</sub>. Range 200 mV/div for both |
| Measure | Amplitude of CH1 and CH2, Phase of CH2 relative to CH1 |

The measurement is at 100 kHz, below the AM broadcast band (526.5 kHz to 1606.5 kHz, Japan). The coil alone, before
tuning, is easy to see there.
The instruments are the Wavegen and Scope of the Analog Discovery 3 (as in 6-3; 100 kHz is within the 9 MHz bandwidth of the 2×15 header used directly).

The oscilloscope screen with the calculated values (table below). CH2 **leads** CH1 by about 90° (the voltage of an inductor leads its current; the opposite of the capacitor in 6-2).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/08-bar-antenna-l-q.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH2 (coil voltage) leads CH1 (current) by 89.4°
time: 5us/div
trigger: ch1 rising 0V
ch1: {wave: sine 100kHz 0.724V, range: 200mV/div}
ch2: {wave: sine 100kHz 0.683V phase 89.4deg, range: 200mV/div}
measure: [vpp, phase]
```

</details>

The Vpp in Fig. 3 is 1.45 V on CH1 and 1.37 V on CH2 (twice the amplitude).

## Values to check

Calculated values. The Q of the winding is assumed here to be a **rough guide of Q ≈ 100** (bar antenna coils
generally have a high Q, many around 100 to 300. Check by measuring).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| XL = 2πfL (π is pi, 100 kHz) | 207 Ω | The ideal reactance |
| Rs = XL / Q | 2.07 Ω | Estimate of the winding resistance |
| CH1 (across Rref) | 0.724 V | I ≈ 3.29 mA |
| CH2 (across L<sub>ANT</sub>) | 0.683 V, phase 89.4° | \|Z\| ≈ 207 Ω |
| L = \|Z\|sin(89.4°) / ω (omega) | about 330 µH | As marked |
| Q = XL / Rs | about 100 | Higher than 6-3 (Q ≈ 78.5, a small 10 mH inductor) |

What it shows:

- **The bar antenna has a higher Q than the small inductor of 6-3.** Thick wire wound on a large
  ferrite rod gives a small winding resistance Rs, so Q = XL/Rs is large —
  the reason it suits making a sharp peak in a tuned circuit (5-21)
- **Even at 100 kHz it still behaves as an ideal L** (the phase is almost 90°). The self-resonance seen in 6-4
  happens at much higher frequencies (several MHz or more for a bar antenna). Within the AM
  broadcast band (up to 1.6 MHz) the effect of self-resonance is small
- Real bar antennas often have a tap (an intermediate lead-out wire), and using the tap gives
  impedance conversion (the same idea as the turns ratio of a transformer) —
  a relative of the transformer frequency response of 5-18

## Verification with LTspice

`sim/08-bar-antenna-l-q.cir` solves Fig. 1 (Rref 220 Ω, 330 µH with Rs = XL / Q = 2.07 Ω in series, W1 amplitude 1 V) at 100 kHz. Q = 100 is the assumption in the text, **not a measurement**.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| XL (100 kHz) | 207 Ω | (equation) 207.3 Ω | agrees |
| CH1 (across Rref) | 0.724 V | 0.724 V | agrees |
| CH2 (across L) | 0.683 V | 0.682 V | agrees |
| \|Z\| | about 207 Ω | 207.3 Ω | agrees |
| Phase (CH2 − CH1) | +89.4° | +89.4° | agrees |

</details>

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section). The typical L of a bar antenna (around 330 µH) and the rough guide for Q are based on the
characteristics of common ferrite bar antennas for AM radios.
