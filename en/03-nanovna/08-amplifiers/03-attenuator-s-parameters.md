---
book: nanovna
chapter: 8
id: 8-3
title: S-Parameters of an Attenuator
tier: 50
source: 自作
board: PF
device: H4
ja: 5a112fcc1b3b6306f1dafaad196e0a2de48d1ecf
---

# 8-3 S-Parameters of an Attenuator

Measure the S21 (attenuation) and S11 (match) of a π (pi) 10 dB attenuator made only of resistors.
Unlike the amplifier (8-1, 8-2) it is a **purely passive part**, so the `dut:` of this fence
draws it exactly as it is. It is the same design used to protect the output in 8-1.

## Equations checked in this experiment

Design equations of a π attenuator (with the same resistance at both ends). With the attenuation as a voltage ratio K = 10^(dB/20),

**R_shunt = 50 × (K+1)/(K−1)**, **R_series = 25 × (K²−1)/K**

Calculated values for 10 dB (K = 3.162): R_shunt = 96.2 Ω, R_series = 71.2 Ω.
Rounded to the E24 series, **R_shunt = 100 Ω, R_series = 68 Ω**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/03-attenuator-s-parameters.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Pi 10 dB attenuator
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 4,4 100
  R2: resistor 4,2 6,2 68
  R3: resistor 6,2 6,4 100
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 6,4
  G4: ground 8,3
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
```

</details>

- R1 and R3 (100 Ω) are the shunts at both ends, and R2 (68 Ω) is the series resistor in the middle. It is symmetric left to right, so
  the attenuation is the same in either direction

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/perfboard/03-attenuator-s-parameters.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Built on perfboard (two edge SMA)
parts:
  J1: sma/female-edge a10 09
  R1: resistor c10 c8 100
  R2: resistor e10 g10 68
  R3: resistor i10 i8 100
  J2: sma/female-edge x10 y9
wires:
  - a10 -- c10
  - c10 -- e10
  - g10 -- i10
  - i10 -- x10
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- c7 black
  - c7 -- c8 black
  - c7 -- i7 black
  - i7 -- i8 black
  - i7 -- o7 black
  - y9 -- o9 black
  - o9 -- o7 black
```

</details>

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz to 1000 MHz |
| Points | 201 |
| Calibration | SOLT |
| Display | Log Mag of S21, Log Mag of S11 |

The **screen you should see**: constant regardless of frequency, since the circuit has only resistors.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/03-attenuator-s-parameters.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-1000M 201
title: Fig. 3 π 10 dB pad (E24), flat S21 −9.63 dB, S11 −49.6 dB
dut:
  - shunt R 100
  - series R 68
  - shunt R 100
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 1M
  - 500M
  - 1000M
```

</details>

- After rounding to E24 the actual attenuation is **9.63 dB** (slightly shallower than the designed 10 dB).
  S11 is −49.6 dB, a very good match
- A circuit of resistors alone is ideally constant regardless of frequency. In a measurement, the inductance of the
  pins (see 4-7) makes the attenuation grow and the match break down as the frequency approaches GHz

## Values to check

Calculated values. The values are the same whichever side you measure from (the circuit is symmetric, so S22 = S11 and
S12 = S21; there is no need to turn it around and measure again).

| Frequency | S21 | S11 |
| --- | --- | --- |
| 1 MHz | −9.63 dB | −49.6 dB |
| 500 MHz | −9.63 dB | −49.6 dB |
| 1000 MHz | −9.63 dB | −49.6 dB |

- 9.63 dB in practice against the designed 10 dB: the error from rounding to the E24 series (100 Ω, 68 Ω)
- The attenuator put at the output of the amplifier in 8-1 is the same design. With an asymmetric circuit (an amplifier)
  as in 8-2, S11 ≠ S22, and you have to turn it around and measure again —
  comparing this difference now keeps you from confusing which one you are measuring next time

## Verification with LTspice

`sim/03-attenuator-s-parameters.cir` puts the `dut:` model of the figure through an LTspice AC analysis (50 Ω source and 50 Ω termination. The default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 MHz | S21 / S11 | −9.63 dB / −49.63 dB | −9.63 dB / −49.63 dB | Agrees |
| Fig. 3 | 500 MHz | S21 / S11 | −9.63 dB / −49.63 dB | −9.63 dB / −49.63 dB | Agrees |
| Fig. 3 | 1 GHz | S21 / S11 | −9.63 dB / −49.63 dB | −9.63 dB / −49.63 dB | Agrees |

</details>

All three points agree with the figure readings.

## Sources

Original work. The design equations of the π attenuator are from standard RF circuit textbooks.

See also: [Attenuator (electronics) (Wikipedia)](https://en.wikipedia.org/wiki/Attenuator_(electronics))
