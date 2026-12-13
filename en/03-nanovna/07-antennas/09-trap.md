---
book: nanovna
chapter: 7
id: 7-9
title: Trap
tier: 100
source: 自作
board: PF
device: H4
ja: 2cd753dd0f7583025168abf532dad6dfe8f7ae15
---

# 7-9 Trap

Build and measure a **trap** (a parallel LC inserted partway along an element) that lets one dipole work on two bands.
At its own resonant frequency the trap becomes **nearly open** and cuts the element off
there; below that frequency it works as an **inductor** and lengthens the element electrically.
Here you build a trap that resonates at 7 MHz and check it as the key part of a two-band dipole
for 3.5 MHz and 7 MHz (the W3DZZ type).

This exercise looks at S-parameters, so the AD3 and oscilloscope figures are not used (the figures are vna figures).

## Equations checked in this experiment

| Equation | Meaning |
| --- | --- |
| **f<sub>0</sub> = 1 / (2π√(LC))** (π is pi) | resonant frequency of the trap. 7.10 MHz with L 10 µH and C 50.3 pF |
| **X = ωL / (1 − (f / f<sub>0</sub>)²)** (ω is omega) | reactance of the trap, ignoring loss. Positive (inductive) for f < f<sub>0</sub>, negative (capacitive) for f > f<sub>0</sub> |
| **R<sub>p</sub> = Q × ωL** | impedance at resonance (pure resistance). With a coil Q of 50, 22.3 kΩ at 7.1 MHz |
| **S21 = 2Z<sub>0</sub> / (2Z<sub>0</sub> + Z)** | transmission with Z inserted between CH0 and CH1 in the series fixture of 3-1 |

**How the two bands work**:

- At 7 MHz the trap becomes open, and only the inner part from the feed point to the trap works as a half-wave dipole
- At 3.5 MHz the trap becomes an inductor of +j290 Ω (equivalent to 13.2 µH), and together with the outer element it makes
  a half wavelength at 3.5 MHz (the element can be shorter by the amount of the inductor)

## Schematic

Insert the trap between CH0 and CH1 in the form of the series fixture of 3-1. C is 47 pF and 3.3 pF in parallel
(50.3 pF, because the 50.2 pF needed for 7.1 MHz is not in E12).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/09-trap.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Measuring a trap (L and C in parallel) in series
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 8,2 10u
  C1: capacitor 4,3 8,3 47p
  C2: capacitor 4,4 8,4 3.3p
  J2: sma 10,2 CH1
  G1: ground 2,3
  G2: ground 10,3
wires:
  - J1.1 -- 4,2
  - 4,2 -- 4,3 -- 4,4
  - 8,2 -- 8,3 -- 8,4
  - 8,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 10,3
```

</details>

- L1 is an axial 10 µH inductor (one with a Q of around 50 at 7 MHz). The Q is a value **assumed** for the calculation;
  the real Q can be worked back from the depth of the resonance dip (Values to check)
- For measuring only, these small parts are fine. **A trap used for transmitting** sees high voltages, so
  rebuild it with high-voltage capacitors and an air-core coil of thick wire (the measurement is the same)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/perfboard/09-trap.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Built on perfboard (component side)
parts:
  J1: sma/female-edge a10 09
  J2: sma/female-edge x10 y9
  L1: inductor e10 k10 10u
  C1: capacitor e8 k8 47p
  C2: capacitor e6 k6 3.3p
wires:
  - a10 -- e10
  - k10 -- x10
  - e10 -- e8
  - e8 -- e6
  - k10 -- k8
  - k8 -- k6
  - 09 -- b9 black
  - b9 -- b5 black
  - b5 -- o5 black
  - o5 -- o9 black
  - o9 -- y9 black
```

</details>

- Put L1, C1 and C2 in parallel with the vertical wires on columns 5 and 11
- Connect the shields of J1 and J2 with the GND wire on row n (routed around the outside of the trap)

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 2 MHz–12 MHz (covers both 3.5 MHz and 7 MHz) |
| Points | 201 |
| Calibration | SOLT (both CH0 and CH1, including Thru) |
| Display | S21 Log Mag, S11 X (the 50 Ω of CH1 is a pure resistance, so X is the X of the trap) |

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/09-trap.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 2M-12M 201
title: Fig. 3 S21 dips to −47 dB at 7.1 MHz, X turns from + to −
dut:
  - series L 10u esr 8.9 cp 50.3p
traces:
  - S21 logmag
  - S11 x
markers:
  - 3.5M
  - 7.1M
  - 10M
```

</details>

- S21 has a deep dip at 7.1 MHz (−47 dB). **The frequency of the dip is the resonance of the trap**
- The S11 X is +290 Ω at 3.5 MHz (an inductor), changes sign at 7.1 MHz, and is −637 Ω at 10 MHz (a capacitor)

## Values to check

Calculated values (assuming L 10 µH, C 50.3 pF and a coil Q of 50; a loss resistance of 8.9 Ω in series with L).

| Frequency | Z of the trap | S21 | Role |
| --- | --- | --- | --- |
| 3.5 MHz | 15.5 + j290 Ω | −9.9 dB | a 13.2 µH inductor (lengthens the element) |
| 7.1 MHz | 22.3 k − j1.6 k Ω | −47.0 dB | nearly open (cuts off the outer part) |
| 10 MHz | 9.2 − j637 Ω | −16.2 dB | a capacitor |

- **Read the resonant frequency at the bottom of the dip**. It passes if it is inside the 7.0–7.2 MHz amateur radio band.
  If it is off, change C2 to adjust it (with C2 at 2.2 pF, about 7.18 MHz)
- From the depth of the dip, R<sub>p</sub> = 100 Ω × (1 / \|S21\| − 1) gives the resistance at resonance, and Q = R<sub>p</sub> / ωL
  works back to the coil Q (at −47 dB, R<sub>p</sub> ≈ 22 kΩ and Q ≈ 50)
- How large an inductor the trap looks like at 3.5 MHz (13.2 µH) sets the length of the outer element.
  To the inner part cut for 7.1 MHz, add an outer part of the length that, together with this inductor, fits 3.5 MHz

## Verification with LTspice

`sim/09-trap.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 3.5 MHz | S21 / X | −9.90 dB / 290.4 Ω | −9.90 dB / 290.4 Ω | Agrees |
| Fig. 3 | 7.1 MHz | S21 / X | −47.01 dB / −1.59 kΩ | −47.01 dB / −1.59 k Ω | Agrees |
| Fig. 3 | 10 MHz | S21 / X | −16.21 dB / −637.1 Ω | −16.21 dB / −637.1 Ω | Agrees |

</details>

All 3 points agree with the figure readings.

## Sources

Original work. The idea of the two-band trap dipole (W3DZZ type) appears widely in amateur radio antenna
handbooks. The values are the ones chosen for this exercise.

See also: [Dipole antenna (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ダイポールアンテナ)
