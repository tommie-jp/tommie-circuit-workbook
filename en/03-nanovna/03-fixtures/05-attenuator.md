---
book: nanovna
chapter: 3
id: 3-5
title: Building a 10 dB Attenuator and Its S21 / S11
tier: 50
source: 自作
board: PF
device: H4
ja: 0bcba5c24bdd3ad1cc6aef7797275114c562e665
---

# 3-5 Building a 10 dB Attenuator and Its S21 / S11

A **T-type attenuator for a 50 Ω system** made of three resistors. Build this standard circuit, used in front of an instrument
to lower the power (0-3) or to hold down reflections, yourself and check it with the NanoVNA.

## Calculating the resistances

The theoretical values for a 10 dB (voltage ratio √10 ≈ 3.162) T-type attenuator are:

```text
Series side (2 resistors) = 50 × (√10 − 1) / (√10 + 1) ≈ 26.0 Ω
Shunt side (1 resistor)   = 50 × 2√10 / (10 − 1)        ≈ 35.1 Ω
```

**Moved to the E24 series (values commonly sold), they become 27 Ω and 36 Ω**. With these values the attenuation
shifts slightly from exactly 10.0 dB in theory to 10.1 dB (calculated value).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/circuit/05-attenuator.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 10 dB T-type attenuator
parts:
  J1: sma 2,2 mirror
  R1: resistor 4,2 6,2 27
  R2: resistor 6,2 6,4 36
  R3: resistor 6,2 8,2 27
  J2: sma 10,2
  G1: ground 2,3
  G2: ground 6,4
  G3: ground 10,3
wires:
  - J1.1 -- 4,2
  - 8,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 10,3
notes:
  - text 2,1 center: CH0
  - text 10,1 center: CH1
```

</details>

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/perfboard/05-attenuator.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 10 dB attenuator on a perfboard
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  R1: resistor c10 f10 27
  R2: resistor h10 h8 36
  R3: resistor j10 m10 27
  J2: sma/female-edge x10 y9
wires:
  - a10 -- c10
  - f10 -- h10
  - h10 -- j10
  - m10 -- x10
  - h8 -- h7 black
  - h7 -- GND black
  - 09 -- b9 black
  - b9 -- GND black
  - y9 -- o9 black
  - o9 -- o7 black
  - o7 -- h7 black
```

</details>

- R1 and R3 (27 Ω) sit on the main line along row 10, and R2 (36 Ω) sits on the branch that drops from there
  to GND
- **Keep the pins of the branch (R2) as short as possible too.** If they are long, inductance adds on, and
  the attenuation shifts at high frequency (3-6)

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (just before plugging into the SMA of the attenuator) |
| Display | Log Mag of S21, Log Mag of S11 |

The **screen you should see** when built with 27 Ω, 36 Ω and 27 Ω (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/05-attenuator.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 3 A 10 dB pad of E24 values (27, 36, 27 Ω) is flat
dut:
  - series R 27
  - shunt R 36
  - series R 27
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 10M
  - 300M
notes:
  - text 20M -55dB: S21 −10.07 dB, S11 −36.43 dB (E24 rounding)
```

</details>

## Values to check

| Measure | Expected value (calculated value) | What it shows |
| --- | --- | --- |
| S21 (attenuation) | −10.07 dB | close to the theoretical 10.0 dB (the error of rounding to E24) |
| S11 (reflection) | −36.43 dB | shifts slightly from 50 Ω (with the theoretical 26.0 / 35.1 Ω it falls as far as −79.33 dB) |

**Comparing the theoretical values (26.0 Ω, 35.1 Ω) with the E24 values (27 Ω, 36 Ω)**,
the attenuation (S21) hardly changes, but **the reflection (S11) is much worse with E24**.
Whether to choose easy availability or performance depends on the use (E24 is enough if it only goes in front of
an instrument; look for the theoretical values if precise matching is needed).

## Verification with LTspice

In `sim/05-attenuator.cir`, the `dut:` model of the figure was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives a coil is fixed at 1 µΩ). This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (27, 36, 27 Ω) | 10 MHz, 300 MHz | S21 | −10.07 dB | −10.07 dB (flat over the whole range) | Agrees |
| Same | Same | S11 | −36.43 dB | −36.43 dB (51.5 Ω at the input) | Agrees |
| Theoretical (26.0, 35.1, 26.0 Ω) | 10 MHz | S21 / S11 | about −10.0 dB / −79.33 dB | −10.01 dB / −79.33 dB | Agrees |

</details>

The theoretical values 50 × (√10 − 1) / (√10 + 1) = 25.97 Ω and 100√10 / 9 = 35.14 Ω also agree (arithmetic).

## Sources

Original work.

See also: [Attenuator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/アッテネータ), [S-parameters (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Sパラメータ)
