---
book: nanovna
chapter: 0
id: 0-4
title: Static electricity and charged antennas — discharge before connecting
tier: 100
source: 自作
board: —
device: H4
ja: ba0fe06a980a688bc4c18636bfa1dbe32056e3d7
---

# 0-4 Static electricity and charged antennas — discharge before connecting

The CH0 and CH1 inputs of the NanoVNA connect directly to parts made for measuring small signals, and they
**do not stand static electricity well**. An outdoor antenna or a long coaxial cable can be
charged by wind or dry air. Plugged into CH0 as it is, the stored charge rushes into CH0 all at once.
Make it a habit to **discharge before connecting**.

## How much charge is stored

A coaxial cable is itself a capacitor. A 50 Ω coaxial cable (RG-58 and similar) has
about 100 pF per meter (rough guide), so 10 m is about 1 nF.

| What is charged | Capacitance (rough guide) | Voltage (assumption) | Charge Q = CV | Energy ½CV² |
| --- | --- | --- | --- | --- |
| 10 m of coax + antenna | 1 nF | 1 kV | 1 µC | 0.5 mJ |
| human body (human-body model) | 100 pF | 2 kV | 0.2 µC | 0.2 mJ |

0.5 mJ is about the same as the "zap" from a fingertip, but it flows into a small
part within a few ns to a few tens of ns. Even in the human-body model (100 pF discharged through 1.5 kΩ), at 2 kV
the current at the start of the discharge is 2 kV / 1.5 kΩ ≈ **1.3 A** (calculated value).

**An antenna that floats at DC, such as a dipole, gives the charge no way out.** Once charged,
it stays charged until it is connected.

## How to discharge

| # | Step | Why |
| --- | --- | --- |
| 1 | Do not connect the antenna when lightning is near. Keep an outdoor antenna disconnected until the day you measure | the discharge procedure does not protect against induction from lightning |
| 2 | First touch the outer shell (GND) of the NanoVNA SMA yourself. If you can, wear a wrist strap (with 1 MΩ inside) | lets the charge of your body go first |
| 3 | **Short** the center conductor and the shell at the end of the cable **before** connecting (for example, plug in the Short of the calibration kit for a moment) | lets the charge of the coax and the antenna go outside the NanoVNA |
| 4 | For an antenna you measure many times, leave a **bleeder resistor** (1 MΩ) at the feed point | gives a DC path from the center conductor to GND, so no charge builds up |
| 5 | When plugging in and out, do not touch the center conductor with your fingers. Turn only the SMA nut (0-2) | keeps a charged finger from discharging straight into the center conductor |

The time constant of a 1 MΩ bleeder resistor and 1 nF of coax is τ (tau) = 1 MΩ × 1 nF = **1 ms** (calculated value).
With a bleeder resistor in place, the charge is gone before you connect.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/circuit/04-esd-antenna-discharge.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A 1 MΩ bleeder resistor at the antenna feed point
parts:
  M1:
    type: device
    at: 2,2
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  R1: resistor 6,1.88 6,3.88 1M
  G1: ground 6,3.88
  A1: antenna 8,1.88
wires:
  - M1.CH0 -| 6,1.88
  - 6,1.88 -- 8,1.88
notes:
  - text 4.5,1 blue center: coaxial cable
```

</details>

- R1 (1 MΩ) goes between the center conductor at the feed point and the shell (GND). A 1/4 W carbon film resistor is fine
- At DC, R1 is the way out for the charge; at high frequency it is much larger than 50 Ω, so
  **it is almost invisible** (Fig. 3 below)
- An antenna whose feed point is connected to GND at DC (folded dipole, gamma match and so on)
  is itself a way out. Even so, still short the near end of the coax (step 3)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/perfboard/04-esd-antenna-discharge.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Bleeder resistor on perfboard (1 MΩ on the T branch)
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  R1: resistor h10 h7 1M
wires:
  - a10 -- h10
  - h10 -- x10
  - h7 -- GND black
  - 09 -- b9 black
  - b9 -- GND black
  - y9 -- o9 black
  - o9 -- o7 black
  - o7 -- h7 black
```

</details>

Connect the coaxial cable from the NanoVNA to J1 and the coaxial cable of the antenna to J2. Mount R1 (1 MΩ, 1/4 W) standing from the center conductor to GND.
Insert this board for measurements that keep the antenna connected. You may instead screw a resistor onto the end of a BNC or SMA T adapter.
The current through 1 MΩ is 1 µA or less at the NanoVNA output (0 dBm or below), and a few µA even in an electrostatic discharge, within the limits of the perfboard.

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 120 MHz–170 MHz |
| Points | 101 |
| Calibration | SOLT at the end of the cable (just before the feed point) (1-1) |
| Display | S11 SWR, S11 X (reactance) |

The antenna measured is an **equivalent circuit** that represents a 144 MHz band antenna as a series resonance of
R 45 Ω, L 220 nH and C 5.6 pF (resonance at 143.4 MHz). The screen shows it with a 1 MΩ bleeder resistor added at its feed point.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/vna/04-esd-antenna-discharge.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 120M-170M 101
title: Fig. 3 SWR is 1.11 even with the 1 MΩ bleeder left on
dut:
  - shunt R 1M
  - series R 45
  - series L 220n
  - series C 5.6p
  - short
traces:
  - S11 swr
  - S11 x
markers:
  - 143.4M
notes:
  - text 158M 4: no difference with or without the bleeder
```

</details>

- The equivalent circuit without the bleeder resistor (delete the `shunt R 1M` line) gives the same readings,
  SWR 1.11 and X 0.0 Ω. The difference of 1 MΩ ∥ 45 Ω is 0.002 Ω and does not show in the digits on the screen
- How to read an antenna (SWR and X) is in 7-1, and the 144 MHz dipole in 7-2

## Values to check

| Measure | Value | What it shows |
| --- | --- | --- |
| capacitance of 10 m of coax | about 1 nF (rough guide) | a charged coax is a small capacitor |
| time constant of 1 MΩ and 1 nF | 1 ms (calculated value) | with a bleeder resistor the charge is gone in an instant |
| SWR at 143.4 MHz (with the bleeder) | 1.11 (calculated value) | the bleeder resistor does not affect the measurement |
| X at 143.4 MHz (with the bleeder) | 0.0 Ω (calculated value) | the resonance does not move either |
| S11 of the Load (50 Ω) measured after discharging | same as at calibration | CH0 is not damaged (if damaged, the Load moves off the center, 1-2) |

**If static electricity damages CH0, the values stay wrong even after calibration.** A few seconds of
discharging before plugging in prevents it.

## Verification with LTspice

In `sim/04-esd-antenna-discharge.cir`, the `dut:` model of the figure was put through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (with the 1 MΩ bleeder) | 143.4 MHz | SWR / X | 1.11 / 0.0 Ω | 1.11 / +0.03 Ω | Agrees |
| same | 120 MHz / 170 MHz | R + jX | — | 45.0 Ω − j71.0 Ω / 45.0 Ω + j67.8 Ω | Added (away from resonance, X takes effect) |
| without the bleeder | 143.4 MHz | SWR / X | same values | 1.11 / +0.03 Ω | Agrees (the 0.002 Ω difference of 1 MΩ ∥ 45 Ω does not show in the digits) |

</details>

The resonance f = 1 / (2π√(220 nH × 5.6 pF)) (π is pi) = 143.4 MHz also agrees. The static electricity figures were checked by arithmetic: 1 nF × 1 kV = 1 µC, ½ × 1 nF × (1 kV)² = 0.5 mJ,
human-body model 100 pF × 2 kV = 0.2 µC and 0.2 mJ, 2 kV ÷ 1.5 kΩ ≈ 1.3 A, bleeder time constant 1 MΩ × 1 nF = 1 ms, which agree with the table.

## Sources

Original work. The 100 pF and 1.5 kΩ of the human-body model are values widely used in electrostatic discharge testing.

References: [Electrostatic discharge (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/静電気放電), [Human-body model (Wikipedia)](https://en.wikipedia.org/wiki/Human-body_model)
