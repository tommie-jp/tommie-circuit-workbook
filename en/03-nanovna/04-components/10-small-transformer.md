---
book: nanovna
chapter: 4
id: 4-10
title: Frequency Response of a Small Transformer
tier: 100
source: 自作
board: PF
device: H4
ja: 10127d8a1f4949ecb6d01d45317622158d95cc76
---

# 4-10 Frequency Response of a Small Transformer

A transformer has a **range of usable frequencies**. At the low end it falls off when the inductance of the primary winding (the magnetizing
inductance) becomes too small, and at the high end it falls off because of the part not fully coupled between primary and secondary
(the leakage inductance) and the capacitance of the windings. Make a **small 1:1 transformer** by winding two twisted wires
on a ferrite toroidal core, and measure that range with S21.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/10-small-transformer.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A 1:1 transformer between CH0 and CH1
parts:
  J1: sma 2,2 mirror CH0
  T1: transformer 5,2
  J2: sma 9,2 CH1
  G1: ground 2,3
  G2: ground 4,3
  G3: ground 7,3
  G4: ground 9,3
wires:
  - J1.1 -| T1.A1
  - T1.A2 -| 4,3
  - T1.B1 |- J2.1
  - T1.B2 -| 7,3
  - J1.2 -- 2,3
  - J2.2 -- 9,3
```

</details>

- The signal of CH0 goes into the primary winding (A1–A2) and comes out of the secondary winding (B1–B2) to CH1. Each winding
  has one side dropped to GND
- Because it is 1:1, within the band S21 is 0 dB and S11 is small (50 Ω looks like 50 Ω as it is)

| Part | Value | Caution |
| --- | --- | --- |
| Core of T1 | FT37-43 (ferrite #43, 9.5 mm outer diameter) | A<sub>L</sub> ≈ 350 nH/turn² (value from the manufacturer's table) |
| Winding of T1 | two 0.4 mm polyurethane wires twisted together, **8 turns** (wind the two together) | hand-wound. The starting ends of the two wires are A1 and B1 |

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/10-small-transformer.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Toroidal 1:1 transformer in the series position
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  T1: transformer/toroid f10 f8 k10 k8 FT37-43 8t
wires:
  - a10 -- f10
  - k10 -- x10
  - f8 -- f7 black
  - k8 -- k7 black
  - f7 -- GND black
  - f7 -- k7 black
  - k7 -- o7 black
  - 09 -- b9 black
  - b9 -- GND black
  - y9 -- o9 black
  - o9 -- o7 black
```

</details>

- f10 and f8 are the primary (A1, A2), and k10 and k8 are the secondary (B1, B2). Put the starting ends (A1, B1) on row 10 at the top,
  and the finishing ends (A2, B2) on the GND of row 7
- Lay the core flat on the perfboard and bring the 4 wires out short to their holes. The figure shows the doughnut shape of the FT37-43, and
  the holes of the 4 winding ends are the pins (the primary is f10 and f8, the secondary k10 and k8)

## Sweep settings

| Item | Value |
| --- | --- |
| Range | low end 50 kHz–1 MHz, high end 1 MHz–600 MHz (split into 2 sweeps) |
| Points | 201 |
| Calibration | SOLT. Recalibrate when you change the range (1-4) |
| Display | Log Mag of S21 and S11 |
| Model assumptions | equivalent circuit. Magnetizing inductance 350 nH × 8² = 22.4 µH, leakage inductance 100 nH (50 nH each on primary and secondary, estimate) |

**1. Low end** — it falls off by the part the magnetizing inductance lets escape to GND.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/10-small-transformer-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50k-1M 201
title: Fig. 3 Low end — −3 dB at 178 kHz
dut:
  - series L 50n
  - shunt L 22.4u
  - series L 50n
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 178k
  - 1M
```

</details>

**2. High end** — it falls off as the leakage inductance comes in series.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/10-small-transformer-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-600M 201
title: Fig. 4 High end — 100 nH leakage, falls from about 159 MHz
dut:
  - series L 50n
  - shunt L 22.4u
  - series L 50n
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 10M
  - 159M
```

</details>

## Values to check

Calculated values (from the equivalent circuit).

| Frequency | S21 | S11 | What takes effect |
| --- | --- | --- | --- |
| 178 kHz | −3.01 dB | −3.01 dB | magnetizing inductance (ωL = 25 Ω (ω is omega)) |
| 1 MHz | −0.14 dB | −14.9 dB | within the band (a little of the magnetizing part still remains) |
| 10 MHz | −0.03 dB | −21.9 dB | within the band |
| 159 MHz | −3.02 dB | −3.00 dB | leakage inductance (ωL = 100 Ω) |

- **The −3 dB point of the low end is f = 25 Ω / (2πL) (π is pi).** 25 Ω is the 50 Ω of the CH0 side and of the CH1 side in parallel. Doubling the
  number of turns makes L 4 times larger, and the low end extends to 1/4 of the frequency
- **The high end is set by the leakage inductance.** The two wires are twisted together to bring the primary and secondary close and
  reduce the leakage. If they are wound separately without twisting, the high end falls off at a much lower frequency
- More turns extend the low end, but the wire gets longer, the leakage and the winding capacitance increase, and the high end
  shrinks. **The width does not grow with the number of turns; it only shifts**
- #43 ferrite loses permeability and gains loss above a few MHz. The equivalent circuit takes L as
  constant, so the measured S21 falls a little below the ideal dashed line between 10 MHz and a few tens of MHz. Differences in core
  material are looked at in 4-14

## Verification with LTspice

In `sim/10-small-transformer.cir`, the `dut:` model of the figures was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 178 kHz | S21 / S11 | −3.01 dB / −3.01 dB | −3.01 dB / −3.01 dB | Agrees |
| Fig. 3 | 1 MHz | S21 / S11 | −0.14 dB / −14.85 dB | −0.14 dB / −14.85 dB | Agrees |
| Fig. 4 | 10 MHz | S21 / S11 | −0.03 dB / −21.89 dB | −0.03 dB / −21.89 dB | Agrees |
| Fig. 4 | 159 MHz | S21 / S11 | −3.02 dB / −3.00 dB | −3.02 dB / −3.00 dB | Agrees |

</details>

All 4 points agree with the figure readings.

## Sources

Original work. The A<sub>L</sub> of the FT37-43 is the value in the table (#43 material, 0.375 inch outer diameter) of the [43 material datasheet of the ferrite core manufacturer (Fair-Rite)](https://www.fair-rite.com/43-material-data-sheet/).

See also: [Toroidal inductors and transformers (Wikipedia)](https://en.wikipedia.org/wiki/Toroidal_inductors_and_transformers)
