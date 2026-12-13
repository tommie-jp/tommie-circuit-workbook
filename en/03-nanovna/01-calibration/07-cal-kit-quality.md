---
book: nanovna
chapter: 1
id: 1-7
title: Quality of the calibration kit — supplied / homemade / commercial
tier: 100
source: 自作
board: —
device: H4
ja: 30225bef0406abb8cd41e98e863e69700bd166bc
---

# 1-7 Quality of the calibration kit — supplied / homemade / commercial

SOLT (1-1) calculates the correction coefficients **trusting that the Open, Short and Load are ideal**.
If a standard departs from the ideal, that departure gets into the correction and rides on every
measurement afterward. The Load shows the effect most plainly — **the reflection of the Load becomes, as it is,
"the lowest reflection you can read after calibration"**. Compare the quality of kits through the equivalent circuit of the Load.

## Three kinds of kit

| Kit | Contents | Strengths | Weaknesses |
| --- | --- | --- | --- |
| supplied | male SMA Open, Short and Load, and a Thru (female–female) | at hand right away. Uniform shapes | no guaranteed values. No definitions (coefficients) of the parasitics |
| homemade (3-4) | edge SMA connectors and two 100 Ω resistors on perfboard | cheap. Can be rebuilt if broken. Can calibrate in the same plane as the fixture | large inductance in the pins and traces. Departs from about 300 MHz |
| commercial | SMA standards with their frequency and reflection limits stated | has a specification. Some come with coefficients for the capacitance of the Open and the inductance of the Short | expensive. Damaged by overtightening (0-2) |

Whichever you use, the 9 steps are the same. What differs is **up to what frequency it can be treated as ideal**.

## Equivalent circuit of the Load

The resistor inside the Load has an **inductance L in series**, from its pins or the chip electrodes.
The reflection of 50 Ω in series with L is

Γ (gamma) = jωL (ω is omega) / (100 + jωL), |Γ| ≈ ωL / 100 (when ωL is much smaller than 100 Ω)

so **the reflection grows in proportion to the frequency** (in Log Mag, +20 dB for 10 times the frequency).

| Kit | Series L (example) | Basis |
| --- | --- | --- |
| commercial | 0.2 nH | a size worked back from the specified reflection limit (example) |
| supplied | 0.5 nH | the chip resistor inside the SMA (example. Varies from unit to unit) |
| homemade (3-4) | 2 nH | two 100 Ω resistors with 3 mm of pin each. 7 nH/cm (4-7) × 0.3 cm ÷ 2 resistors ≈ 1 nH, plus the traces, as an estimate |

The values of L are **examples for comparison**, not values of real parts. The real value can be read by measuring
against a commercial Load (see "How to check" below).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/circuit/07-cal-kit-quality.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Equivalent circuit of the Load (50 Ω, L in series)
parts:
  M1:
    type: device
    at: 2,2
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  L1: inductor 4,1.88 6,1.88 2n
  R1: resistor 7,1.88 7,3.88 50
  G1: ground 7,3.88
wires:
  - M1.CH0 -| 4,1.88
  - 6,1.88 -- 7,1.88
notes:
  - text 7.5,3.5 blue: equivalent circuit (homemade example)
```

</details>

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it examines the quality of calibration kits, and the circuit in the figure is the equivalent circuit of a Load (its parasitic inductance). There is nothing to build (the homemade Load is built in 3-4).

| Item | Value |
| --- | --- |
| Range | 10 MHz–1.5 GHz |
| Points | 150 |
| Calibration | SOLT with a commercial Load (the reference for comparison). Then measure the supplied and homemade Loads as DUTs |
| Display | S11 Log Mag, S11 X (reactance) |

Example of the supplied Load (0.5 nH).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/07-cal-kit-quality-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-1.5G 150
title: Fig. 2 Supplied Load example (0.5 nH) — −26.54 dB at 1.5 GHz
dut:
  - series L 0.5n
  - series R 50
  - short
traces:
  - S11 logmag
  - S11 x
markers:
  - 100M
  - 500M
  - 1G
  - 1.5G
notes:
  - text 600M -60dB: 10 times the frequency, +20 dB of reflection
```

</details>

Example of the homemade Load (2 nH). Settings as for Fig. 2.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/07-cal-kit-quality-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-1.5G 150
title: Fig. 3 Homemade Load example (2 nH) — −14.65 dB at 1.5 GHz
dut:
  - series L 2n
  - series R 50
  - short
traces:
  - S11 logmag
  - S11 x
markers:
  - 100M
  - 500M
  - 1G
  - 1.5G
notes:
  - text 600M -60dB: 12 dB above Fig. 2 at the same frequency
```

</details>

- Four times the L gives four times the reflection (+12 dB). **Fig. 2 and Fig. 3 have the same shape, only 12 dB apart**
- X is ωL and proportional to the frequency (inductive, +jX). At 1.5 GHz the supplied one gives +4.7 Ω and the homemade one +18.8 Ω
  (the scale of the X frame differs between the figures. Compare the readings, not the heights).
  On a Smith chart it is a short line growing upward from the center, longer for the homemade one

## When this reflection gets into the calibration

Calibrate with the homemade Load and the NanoVNA remembers "this Load is Γ = 0". If you then
**measure a true 50 Ω, you get the departure of the homemade Load turned inside out** (a reflection of nearly the same size).
In other words,

- after calibrating with the homemade kit, **reflections smaller than −18 dB cannot be read** at 1 GHz
  (for an antenna SWR, values better than 1.29 cannot be trusted)
- with the supplied kit, you can read down to −30 dB (SWR 1.07) at the same 1 GHz

The rough guide is to **calibrate with a Load at least 10 dB lower than the reflection you want to measure** (a decision of this book).

## How to check

1. Do SOLT with a commercial Load (if you have none, the best Load you have)
2. Connect the supplied and homemade Loads to CH0 in turn as DUTs, and read S11 Log Mag
3. The value you read becomes "the lowest you can read" after calibrating with that Load
4. Measuring the Open and Short the same way shows how far they rotate from the right and left edges of the Smith chart
   (the definitions of the Open capacitance and the Short inductance are in 1-12)

## Values to check

S11 Log Mag (calculated values).

| Frequency | Commercial (0.2 nH example) | Supplied (0.5 nH example) | Homemade (2 nH example) |
| --- | --- | --- | --- |
| 100 MHz | −58.02 dB | −50.06 dB | −38.02 dB |
| 500 MHz | −44.04 dB | −36.08 dB | −24.05 dB |
| 1 GHz | −38.02 dB | −30.06 dB | −18.08 dB |
| 1.5 GHz | −34.50 dB | −26.54 dB | −14.65 dB |

**Every kit is good enough at low frequencies.** The differences appear above a few hundred MHz.
For measurements up to 300 MHz (many of the Essential exercises of this book), even the homemade kit is better than −28 dB.
To measure above 1 GHz, use the supplied or a commercial kit.

## Verification with LTspice

In `sim/07-cal-kit-quality.cir`, the `dut:` model of the figure was put through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Frequency | Kit (series L) | S11 in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- |
| 100 MHz | commercial 0.2 nH / supplied 0.5 nH / homemade 2 nH | −58.02 / −50.06 / −38.02 dB | −58.02 / −50.06 / −38.02 dB | Agrees |
| 500 MHz | same | −44.04 / −36.08 / −24.05 dB | −44.04 / −36.08 / −24.05 dB | Agrees |
| 1 GHz | same | −38.02 / −30.06 / −18.08 dB | −38.02 / −30.06 / −18.08 dB | Agrees |
| 1.5 GHz (Fig. 2 and Fig. 3) | same | −34.50 / −26.54 / −14.65 dB | −34.50 / −26.54 / −14.65 dB | Agrees |
| 1.5 GHz | X of supplied / homemade | +4.7 Ω / +18.8 Ω | +4.71 Ω / +18.85 Ω | Agrees |
| 300 MHz | homemade | better than about −28 dB | −28.48 dB | Agrees |

</details>

Four times the L giving four times the reflection (+12 dB) also agrees (the difference between −26.54 dB and −14.65 dB is 11.9 dB).

## Sources

Original work.

References: [scikit-rf Documentation: Calibration](https://scikit-rf.readthedocs.io/en/latest/tutorials/Calibration.html), [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))
