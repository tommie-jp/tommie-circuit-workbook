---
book: analog-discovery
chapter: 6
id: 6-10
title: Up to 25 MHz — the SRF of a 0.1 µF capacitor
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: PF
device: AD3
ja: 46a2ab92f3c4f786e85d7e339b9eacea96ca5387
---

# 6-10 Up to 25 MHz — the SRF of a 0.1 µF capacitor

The standard decoupling part, a 0.1 µF (microfarad) multilayer ceramic capacitor, also **has a self-resonance (SRF)**,
just like the inductor of 6-4. The small inductance inside the capacitor and in its pins, the **ESL**, resonates in series with C,
and above the SRF **the capacitor behaves as an inductor**. For a leaded part the SRF is around 10 MHz,
at the edge of the Impedance tool of the AD2 (up to 10 MHz), where it is hard to see. The Impedance tool of the Analog Discovery 3
sweeps up to 25 MHz, so it shows the "inductor side" above the SRF in one continuous trace.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/10-srf-25mhz.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Rref and 0.1 µF (CH1 at W1 out, CH2 across DUT)
parts:
  AD:
    type: device
    at: 1,1
    label: Analog Discovery 3 + BNC
    pins: [W1, 1+, 2+, GND]
    turn: mirror
  Rref: resistor 5,4 8,4 100
  Cdut: capacitor 11,4 14,4 0.1u l=$\mathrm{C_{DUT}}$
  G1: ground 16,4
wires:
  - AD.W1 -| 5,4
  - AD.1+ -| 5,4
  - 8,4 -- 11,4
  - AD.2+ -| 10,4
  - 14,4 -- 16,4
  - AD.GND -| 16,4
```

</details>

- The measurement uses **the Analog Discovery 3 with the BNC adapter**. A BNC input is single-ended with one side at GND, so instead of
  "1+/1− across Rref" of 6-1 to 6-4, **CH1 measures the W1 output (the input of Rref) and CH2 measures across the DUT**,
  and the current is (V<sub>CH1</sub> − V<sub>CH2</sub>) / Rref
- Rref (the reference resistor) is 100 Ω (ohms), a value that keeps the current at a W1 amplitude of 1 V within 10 mA (a rough guide for what Wavegen can drive)
- C<sub>DUT</sub> is a 0.1 µF, 50 V X7R (leaded, pin spacing 2.54 mm). **As an equivalent circuit**,
  C = 0.1 µF has an ESL of 2.2 nH (nanohenries) and an ESR of 0.03 Ω in series (ESL and ESR are assumptions; see "Values to check" below)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/perfboard/10-srf-25mhz.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
title: Fig. 2 Perfboard and Analog Discovery 3 (component side)
board:
  size: 7x5cm
  slots: on
parts:
  Rref: resistor e10 i10 100
  Cdut: capacitor/ceramic k10 l10 0.1u
  AD:
    type: device
    at: e22
    label: AD3 + BNC
    pins: [W1, 1+, 2+, GND]
wires:
  - AD.W1 -- e18 yellow
  - e18 -- e16 yellow
  - e16 -- e10 yellow
  - AD.1+ -- f18 white
  - f18 -- f16 white
  - f16 -- e16 white
  - AD.2+ -- g18 gray
  - g18 -- g14 gray
  - g14 -- j14 gray
  - j14 -- j10 gray
  - i10 -- j10 gray
  - j10 -- k10 gray
  - AD.GND -- h18 black
  - h18 -- h16 black
  - h16 -- o16 black
  - o16 -- o10 black
  - o10 -- l10 black
```

</details>

- **Why a perfboard.** The sweep extends to 25 MHz, where the stray capacitance between breadboard columns (a few pF) and
  the inductance of the long metal spring strips are of the same order as the ESL to be measured (a few nH). On a perfboard with separate pads,
  the wires around C<sub>DUT</sub> can be a few mm long. The usable range of the perfboard is up to 10 MHz, so **read values above 10 MHz as
  rough guides that include the board's parasitics**, and subtract the board and wires with the Open / Short compensation of 6-7
- **Cut the pins of C<sub>DUT</sub> down to the body and insert it in two adjacent holes (K10, L10)**. Each 1 mm of pin adds about 1 nH
  (a rough guide), so the pin length moves the SRF
- The four instrument lines (W1, 1+, 2+, GND) are the ends of BNC cables soldered to the top edge of the perfboard,
  and the cable shields (GND) of all four are gathered on the H18 strip (the figure draws GND as one wire)

## Instrument settings

The instruments are the Impedance tool of the Analog Discovery 3 (only the AD3 sweeps up to 25 MHz) and the BNC adapter.

| Instrument | Setting |
| --- | --- |
| Impedance | Start 100 kHz, Stop 25 MHz, 201 points, Amplitude 1 V. Reference: resistor 100 Ω |
| Connection configuration | The order W1 → CH1 → Rref → CH2 → DUT → GND (chosen from WaveForms' list of configurations; the names differ between versions, so this is a rough guide) |
| Compensation | Take Open (DUT removed) and Short (K10–L10 shorted with a thick wire instead of the DUT) up to 25 MHz, as in 6-7, before measuring |
| Display | \|Z\| and phase (Phase). Rs and Xs too if needed |

**To do it with an AD2 instead.** The Impedance tool of the AD2 goes up to 10 MHz, so the region near the SRF (10.7 MHz) is at the edge.
Measure a 0.47 µF (SRF 4.95 MHz, calculated) instead of the 0.1 µF, and the region above the SRF is within the range of the AD2.

Wavegen goes up to 12 MHz (−3 dB) through the BNC, so at 25 MHz the W1 amplitude drops. Impedance reads the ratio of CH1 and CH2, so
the value of \|Z\| does not change, but the smaller CH2 voltage makes the reading noisier (increase the averaging).
One point of the Impedance sweep, 1 MHz, looks like this in Scope (calculated values).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/10-srf-25mhz.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 1 MHz CH2 (C) 15.8 mV, lags 88°, still a C
time: 500ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 1MHz 1V, range: 500mV/div}
ch2: {wave: sine 1MHz 15.8mV phase -88deg, range: 5mV/div}
measure: [vpp, phase]
```

</details>

The amplitudes of CH1 (1 V) and CH2 (15.8 mV) differ by a factor of 60, so the scales are split, 500 mV/div and 5 mV/div.
The phase of CH2 relative to CH1, −88°, shows that the voltage of C<sub>DUT</sub> lags the current in Rref by about 90°
(the current is almost in phase with CH1, because Rref 100 Ω is much larger than the DUT).

## Parts

| Part | Value, type | Note |
| --- | --- | --- |
| Rref | 100 Ω, 1/4 W metal film | 10 mW at 10 mA |
| C<sub>DUT</sub> | 0.1 µF, 50 V, X7R, leaded multilayer ceramic capacitor (2.54 mm spacing, marked 104) | Cut the pins down to the body |
| Board | Perfboard 7×5 cm (FR-4, 1.6 mm) | To measure up to 25 MHz (the reason above) |
| Instruments | Analog Discovery 3 + BNC adapter, three BNC cables | |

## Values to check

Calculated values. **ESL 2.2 nH and ESR 0.03 Ω are assumptions** (a rough guide for a 0.1 µF with its pins cut). The ESL can be worked back from a measured SRF:
ESL = 1 / ((2π (pi) × SRF)² × C).

| Frequency | \|Z\| | Phase | CH2 (amplitude) | What it shows |
| --- | --- | --- | --- | --- |
| 100 kHz | 15.9 Ω | −89.9° | 157 mV | Almost an ideal C (X<sub>C</sub> = 1/ω (omega)C) |
| 1 MHz | 1.58 Ω | −88.9° | 15.8 mV | Still a capacitor. The ESL part, 0.014 Ω, is subtracted from the 1.59 Ω of X<sub>C</sub> |
| 10.7 MHz (SRF) | 0.03 Ω (= ESR) | 0° | 0.3 mV | X<sub>L</sub> and X<sub>C</sub> cancel, and only the ESR is left |
| 25 MHz | 0.28 Ω | **+83.9°** | 2.8 mV | **It has turned into an inductor** (\|Z\| rises with frequency) |

SRF = 1 / (2π√(2.2 nH × 0.1 µF)) = **10.7 MHz**.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/graph/10-srf-25mhz.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 0.1 µF dips at 10.7 MHz (SRF), an inductor above
x: Frequency Hz log 100k..25M
y:
  - Impedance Ω log
  - Phase deg -100..100
lines:
  "0.1 µF (ESL 2.2 nH) Ω": sqrt(0.03^2+(2*pi*x*2.2n-1/(2*pi*x*0.1u))^2)
  "Ideal C Ω": 1/(2*pi*x*0.1u)
  "0.1 µF phase deg": deg(atan2(2*pi*x*2.2n-1/(2*pi*x*0.1u), 0.03))
notes:
  - mark 1M
  - mark 10.73M
  - mark 25M
  - level 0deg
```

</details>

What it shows:

- **The bottom of the dip at the SRF is set by the ESR.** Reading 0.03 Ω at 10 mA gives only 0.3 mV on CH2, close to the resolution of the AD3 Scope.
  The depth of the dip wanders even with more averaging, so **read the SRF as the frequency where the phase crosses 0°** (more reliable than the bottom of the dip)
- Above the SRF it is "an ESL inductor", and however many 0.1 µF capacitors you put in parallel, high-frequency noise is hard to reduce.
  Where a low impedance is needed up to high frequencies, put small capacitances (with a high SRF) in parallel or use chip parts with a small ESL
- The inductor of 6-4 (100 µH) becomes a capacitor above its SRF; the capacitor of this exercise becomes an inductor above its SRF.
  In both cases, "use a part below its SRF"

## Verification with LTspice

`sim/10-srf-25mhz.cir` runs an AC analysis of Fig. 1 (W1 amplitude 1 V, Rref 100 Ω, C<sub>DUT</sub> 0.1 µF with ESL 2.2 nH and ESR 0.03 Ω in series) from
100 kHz to 25 MHz. ESL and ESR are the assumptions in the text, **not measurements**. The parasitics of the BNC and the board are not included (they are subtracted by compensation). The phase is the phase of V(CH2) minus the phase of the current in Rref.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| \|Z\| (100 kHz) | 15.9 Ω | 15.91 Ω | agrees |
| \|Z\| (1 MHz) | 1.58 Ω | 1.578 Ω | agrees |
| CH2 (1 MHz) | 15.8 mV | 15.77 mV | agrees |
| \|Z\| and phase (25 MHz) | 0.28 Ω, +83.9° | 0.2835 Ω, +83.9° | agrees |
| SRF (dip of \|Z\|) | 10.7 MHz, 0.03 Ω | the phase crosses 0° at 10.73 MHz, the dip is 0.0300 Ω | agrees |

</details>

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section). The frequency range of Impedance (up to 25 MHz by default on the AD3) is from the
[Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf).
