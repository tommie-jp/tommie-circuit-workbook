---
book: nanovna
chapter: 0
id: 0-3
title: Output level and the maximum input of CH1 — an attenuator on the amplifier output
tier: 50
source: 自作
board: —
device: H4
ja: 4c077f63364faaab930d79abae3619e1632a05dc
---

# 0-3 Output level and the maximum input of CH1 — an attenuator on the amplifier output

The signal that CH0 (port 1) of the NanoVNA sends out is small, a few mW or less,
but **the input of CH1 (port 2) has an upper limit it survives**. Feeding the output of an amplifier or a transmitter
straight into CH1 can exceed this limit and destroy it.

## Rough guide

| | Rough guide |
| --- | --- |
| CH0 output | smaller than 0 dBm (1 mW). Varies with the model and the frequency |
| CH1 maximum input | the rating differs between models. It is safe **not to feed in a signal much above 0 dBm** |

**Check the exact rating in the manual of your own model.** Here we assume that "the output of an amplifier
can be much larger than CH0", and go through the procedure for **calculating how much to attenuate
before measuring so that it is safe**.

## Deciding the attenuation needed

Attenuation needed [dB] = amplifier output level [dBm] − upper limit allowed into CH1 [dBm]

For example, if the amplifier output is about +20 dBm (100 mW) and you want to keep CH1
at about 0 dBm or below, insert an **attenuator of 20 dB or more**.
If that feels short, choose the next larger value (30 dB and so on) —
**a signal attenuated too much and left too small can be made up for with averaging**,
but if too much goes in and the input breaks, you cannot measure at all.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/circuit/03-output-level.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 An attenuator between the amplifier output and CH1
parts:
  A1:
    type: device
    at: 2,2
    label: DUT
    pins: [IN, OUT]
    turn: mirror
  R1: resistor 5,3 7,3 43
  R2: resistor 7,3 7,5 11
  R3: resistor 7,3 9,3 43
  G1: ground 7,5
  M1:
    type: device
    at: 11,2
    label: NanoVNA
    pins: [CH0, CH1]
wires:
  - A1.OUT -| 5,3
  - 9,3 |- M1.CH1
notes:
  - text 5,4 blue center: 20 dB pad
  - text 2,3 blue center: amp under test (DUT)
```

</details>

- R1 and R3 (43 Ω) and R2 (11 Ω) form a **20 dB T attenuator** for a 50 Ω system.
  The theoretical values (40.9 Ω and 10.1 Ω) are rounded to E24 (the rounding of the 10 dB version is in 3-5)
- CH0 goes to the amplifier input (not drawn in this figure). **A pad only in front of CH1
  is enough** — the part that comes back by reflection is attenuated by this pad too

## Wiring diagram

The perfboard attenuator of 3-5, with the values changed to those for 20 dB (43, 11 and 43 Ω).

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/perfboard/03-output-level.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 20 dB attenuator on perfboard (before CH1)
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  R1: resistor c10 f10 43
  R2: resistor h10 h8 11
  R3: resistor j10 m10 43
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

Attach the cable from the amplifier output to J1, and the cable to CH1 of the NanoVNA to J2.
Use 0.25 W resistors. With +20 dBm (100 mW) in, the current is I = √(0.1 W ÷ 50 Ω) ≈ 45 mA, and
the heat in R1 is 45 mA squared × 43 Ω ≈ 0.09 W (R2 about 0.01 W), within a 0.25 W resistor.
The current through the perfboard is about 45 mA, within the 200 mA per hole.

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–1.5 GHz |
| Points | 101 |
| Calibration | to measure including the pad, calibrate again at the end of the pad (1-4) |
| Display | S21 Log Mag, S11 Log Mag |

The ideal model of the 43 Ω, 11 Ω and 43 Ω pad alone drops by about 20 dB, flat.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/vna/03-output-level.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-1.5G 101
title: Fig. 3 E24 (43, 11, 43 Ω) 20 dB pad is flat over the range
dut:
  - series R 43
  - shunt R 11
  - series R 43
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 100M
notes:
  - text 100M -50dB: S21 flat at −19.76 dB, S11 −31.19 dB from E24 rounding
```

</details>

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| S21 of the pad | −19.76 dB (calculated value) | 100 mW drops to about 1 mW (slightly less than 20 dB because of the E24 rounding) |
| S11 of the pad | −31.19 dB (calculated value) | a small departure from 50 Ω (52.8 Ω seen from the input). The theoretical 40.9 Ω and 10.1 Ω would go down to −80 dB |
| power reaching CH1 | amplifier output − 20 dB | check that this value does not exceed the CH1 limit |

## Verification with LTspice

In `sim/03-output-level.cir`, the `dut:` model of the figure was put through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (43, 11, 43 Ω) | 1 MHz–1.5 GHz | S21 | −19.76 dB | −19.76 dB (flat over the range) | Agrees |
| Fig. 3 | same | S11 | −31.19 dB | −31.19 dB | Agrees |
| Fig. 3 | same | input resistance | 52.8 Ω | 52.84 Ω | Agrees |
| theoretical (40.9, 10.1, 40.9 Ω) | 100 MHz | S21 / S11 | −20 dB / down to −80 dB | −20.00 dB / −80.00 dB | Agrees |

</details>

An attenuation of 20 dB brings +20 dBm (100 mW) down to about 1 mW (arithmetic). The current at +20 dBm, √(0.1 W ÷ 50 Ω) ≈ 45 mA, and the heat in R1, (45 mA)² × 43 Ω ≈ 0.09 W, also agree.

## Sources

Original work.

References: [Attenuator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/アッテネータ), [NanoVNA V2 Official Site](https://nanorfe.com/nanovna-v2.html)
