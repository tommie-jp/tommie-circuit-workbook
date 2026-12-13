---
book: analog-discovery
chapter: 6
id: 6-12
title: Ferrite bead (up to 10 MHz)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: f93686407bbcceca5843ca8b189d18fc396736e2
---

# 6-12 Ferrite bead (up to 10 MHz)

A ferrite bead is just a ferrite sleeve over a wire. Put in a power supply line, it stops high-frequency noise.
It resembles an inductor, but **as the frequency rises, the resistance R rather than the reactance X dominates, and it turns the noise into heat**.
An LC filter of an inductor and a capacitor can resonate and bounce noise back, but a bead damps the resonance with its R.
This exercise sweeps 100 kHz to 10 MHz with Impedance, splits the result into the series R<sub>s</sub> and X<sub>s</sub>, and watches the change from the
region where X dominates to the region where R dominates.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/12-ferrite-bead.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reference resistor and a ferrite bead
parts:
  AD:
    type: device
    at: 1,1
    label: Analog Discovery
    pins: [W1, GND, 1+, 1-, 2+, 2-]
    turn: mirror
  Rref: resistor 3,3 6,3 100
  FB1: ferrite-bead 9,3 12,3 l=$\mathrm{FB_{DUT}}$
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

- FB<sub>DUT</sub> is a leaded (axial) ferrite bead. Rref (the reference resistor) is 100 Ω (ohms).
  The \|Z\| of the bead is about 80 Ω at 10 MHz, so Rref is matched to that order
- The **equivalent circuit** of the bead is L and R<sub>p</sub> in parallel, with the DC resistance of the wire R<sub>dc</sub> in series (values in "Values to check" below).
  With L alone, X would keep rising in proportion to frequency, but with R<sub>p</sub> in parallel, \|Z\| approaches R<sub>p</sub> at high frequencies

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/breadboard/12-ferrite-bead.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery (same layout as 6-2)
board: half
parts:
  Rref: resistor c5 c10 100
  FB1: ferrite-bead d10 d14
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

- The wiring is the same as 6-2; column 10 is the midpoint of Rref and the bead. A bead has no polarity
- **Above 3 MHz the values are rough guides that include the stray capacitance of the breadboard.** The capacitance between columns 10 and 14 (a few pF, a rough guide) is
  a few kΩ (kilohms) at 10 MHz, so it affects the 80 Ω of the bead by only 1–2 %. With the Open / Short compensation of 6-7 it becomes even smaller

## Instrument settings

The instruments are the Impedance tool of the Analog Discovery 3 (the sweep) and Scope to look at one point.

| Instrument | Setting |
| --- | --- |
| Impedance | Start 100 kHz, Stop 10 MHz, 201 points, Amplitude 1 V, Reference: resistor 100 Ω. Display \|Z\|, R<sub>s</sub>, X<sub>s</sub> |
| Compensation | Open (bead removed) and Short (a wire of the same length instead of the bead), as in 6-7 |
| Scope | Stop at 7.23 MHz and look. CH1 = across Rref, CH2 = across the bead |

10 MHz is at the edge of the bandwidth of the 2×15 header of the AD3 used directly (9 MHz, 5-8), so the amplitude readings from 8 to 10 MHz drop a little.
Impedance reads the ratio of CH1 and CH2, so a drop that is the same on both channels cancels out (a rough guide).
At 7.23 MHz, where R<sub>s</sub> and X<sub>s</sub> are equal, CH2 leads CH1 by 45°.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/12-ferrite-bead.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 7.23 MHz R equals X, CH2 (bead) leads CH1 by 45°
time: 50ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 7.23MHz 0.632V, range: 200mV/div}
ch2: {wave: sine 7.23MHz 0.447V phase 45deg, range: 200mV/div}
measure: [vpp, phase]
```

</details>

For an inductor the phase is +90°; for a resistor it is 0°. The 45° halfway between them is where the character of the bead changes.

## Parts

| Part | Value, type | Note |
| --- | --- | --- |
| Rref | 100 Ω, 1/4 W | The current is at most 10 mA |
| FB<sub>DUT</sub> | Leaded ferrite bead (axial) | The rated current and the \|Z\| at 100 MHz are the typical values in the datasheet. Values below 10 MHz are often not given |

## Values to check

Calculated values. **The values of the equivalent circuit are assumptions**: L = 2.2 µH (microhenries), R<sub>p</sub> = 100 Ω, R<sub>dc</sub> = 0.02 Ω.
The capacitance of the bead (SRF above 100 MHz) has no effect on a sweep up to 10 MHz, so it is left out.
The frequency where R and X are equal is f<sub>c</sub> = R<sub>p</sub> / (2π (pi) × L) = **7.23 MHz**.

| Frequency | \|Z\| | R<sub>s</sub> | X<sub>s</sub> | Phase | CH1, CH2 | What it shows |
| --- | --- | --- | --- | --- | --- | --- |
| 100 kHz | 1.38 Ω | 0.04 Ω | 1.38 Ω | +88.4° | 1.00 V, 13.8 mV | Almost an inductor (X = ω (omega)L). DC and low frequencies of the supply pass unchanged |
| 1 MHz | 13.7 Ω | 1.89 Ω | 13.6 Ω | +82.0° | 0.973 V, 0.133 V | X still dominates |
| 3 MHz | 38.3 Ω | 14.7 Ω | 35.4 Ω | +67.4° | 0.833 V, 0.319 V | R is growing |
| 7.23 MHz (f<sub>c</sub>) | 70.7 Ω | 50.0 Ω | 50.0 Ω | **+45.0°** | 0.632 V, 0.447 V | **R and X are equal** |
| 10 MHz | 81.0 Ω | 65.7 Ω | 47.5 Ω | +35.9° | 0.580 V, 0.470 V | R dominates. X no longer rises |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/graph/12-ferrite-bead.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Above 7.23 MHz the bead's R overtakes X
x: Frequency Hz log 100k..10M
y: Impedance Ω log 0.01..100
lines:
  "|Z| Ω": sqrt((0.02+100*(2*pi*x*2.2u)^2/(10000+(2*pi*x*2.2u)^2))^2+(10000*2*pi*x*2.2u/(10000+(2*pi*x*2.2u)^2))^2)
  "R_s Ω": 0.02+100*(2*pi*x*2.2u)^2/(10000+(2*pi*x*2.2u)^2)
  "X_s Ω": 10000*2*pi*x*2.2u/(10000+(2*pi*x*2.2u)^2)
notes:
  - mark 1M
  - mark 3M
  - mark 7.234M
```

</details>

What it shows:

- **At low frequencies a bead is just a small inductor** (1.4 Ω at 100 kHz; in Fig. 4 the \|Z\| and X<sub>s</sub> lines overlap). Almost no DC voltage of the supply is lost
- R<sub>s</sub> rises with the square of the frequency and overtakes X<sub>s</sub> above f<sub>c</sub>. The noise current becomes heat in R<sub>s</sub>, so
  the bead hardly forms an LC resonance with the capacitor after it
- A datasheet value such as "60 Ω at 100 MHz" is a value in the region where R dominates. Against noise below 10 MHz (such as the few hundred kHz of a switching power supply)
  a bead does little, so use an inductor or an RC to remove that band

## Verification with LTspice

`sim/12-ferrite-bead.cir` runs an AC analysis of Fig. 1 (Rref 100 Ω, the bead as L 2.2 µH and R<sub>p</sub> 100 Ω in parallel with R<sub>dc</sub> 0.02 Ω in series, W1 amplitude 1 V) from
100 kHz to 10 MHz. The values of the equivalent circuit are the assumptions in the text, **not measurements**. The phase is the phase of V(CH2) minus the phase of the current in Rref.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| \|Z\| (1 MHz) | 13.7 Ω | 13.70 Ω | agrees |
| \|Z\| and phase (7.23 MHz) | 70.7 Ω, +45.0° | 70.72 Ω, +45.0° (+45.1° at 7.20 MHz, +45.0° at 7.24 MHz) | agrees |
| CH1 and CH2 (7.23 MHz) | 0.632 V, 0.447 V | 0.6324 V, 0.4472 V | agrees |
| \|Z\| (10 MHz) | 81.0 Ω | 81.04 Ω | agrees |

</details>

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section).
See also: [Ferrite bead (Wikipedia)](https://en.wikipedia.org/wiki/Ferrite_bead)
