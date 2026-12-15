---
book: nanovna
chapter: 4
id: 4-15
title: S21 of a relay and a switch
tier: 100
source: 自作
board: PF
device: H4
ja: c41efe4e01653d50ce064a66cc4ec319e1f05e7f
---

# 4-15 S21 of a relay and a switch

A relay or a switch seems to have only two states, "connected" and "disconnected", but at high frequencies
**a closed contact looks like an inductance** and **an open contact looks like a capacitor**.
A closed contact does not pass everything, and an open contact leaks. Put a contact of the signal relay G5V-2 in the
series fixture of 3-1, and measure with S21 the loss of the closed contact and the leakage (isolation) of the open contact.

Both states can be measured without any current through the coil. With no current, the G5V-2 has
**COM–NC closed and COM–NO open**, so you switch between them by choosing whether NC or NO goes out to
CH1.

This exercise looks at S parameters, so it has no AD3 figure and no oscilloscope figure (the figures are VNA screens).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/15-relay-switch.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Relay contact (the coil is not used)
parts:
  J1: sma 2,5 mirror CH0
  K1: relay 6,4 G5V-2
  J2: sma 10,3 CH1
  G1: ground 2,6
  G2: ground 10,4
wires:
  - J1.1 -| K1.COM1
  - K1.NC1 |- J2.1
  - J1.2 -- 2,6
  - J2.2 -- 10,4
notes:
  - text 7,6 center: "Measuring the closed contact (COM1 to NC1)"
```

</details>

- The figure shows the contacts with no current. COM1–NC1 is closed
- To measure the open contact, change the pin that goes out to CH1 from NC1 to **NO1**
- The coil (A1, A2) and the second contact (COM2, NC2, NO2) are not connected anywhere

## Wiring diagram

The G5V-2 is drawn as the real part seen from above, with the notch on the left. The pin names are outside the body.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/15-relay-switch-1.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Closed contact (COM1–NC1)
unused: [K1.A1, K1.A2, K1.NO1, K1.COM2, K1.NC2, K1.NO2]
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  K1: relay e13
wires:
  - a10 -- c10
  - c10 -- c9
  - c9 -- h9
  - h9 -- h10
  - j10 -- j9
  - j9 -- n9
  - n9 -- n10
  - n10 -- x10
  - 09 -- b9 black
  - b9 -- GND black
  - y9 -- o9 black
  - o9 -- o7 black
  - o7 -- GND black
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/15-relay-switch-2.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 3 Open contact (COM1–NO1)
unused: [K1.A1, K1.A2, K1.NC1, K1.COM2, K1.NC2, K1.NO2]
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  K1: relay e13
wires:
  - a10 -- c10
  - c10 -- c9
  - c9 -- h9
  - h9 -- h10
  - l10 -- x10
  - 09 -- b9 black
  - b9 -- GND black
  - y9 -- o9 black
  - o9 -- o7 black
  - o7 -- GND black
```

</details>

- The incoming wire avoids the A1 (e10) pin by going around row 9, and enters COM1 (h10) from below
- In Fig. 2 the wire goes from NC1 (j10) around row 9, avoiding the NO1 (l10) pin, to J2. In Fig. 3 it goes from NO1 (l10)
  straight along row 10 to J2
- The unused pins (the coil, the second contact, and in each figure the contact on the unused side) are only pushed into
  their holes. They are listed in `unused:` to keep them out of the ERC "not connected" warning
- Because the wires go around, the fixture's wiring is longer than in 3-1. This length also shows up as part of the
  inductance of the closed contact

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 201 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable ends (the fixture's SMA connectors) |
| Display | Log Mag of S21 and S11 (S21 only for the open contact) |
| Model assumptions | closed contact = 15 nH (the wiring inside the relay and the fixture's wiring), open contact = 1 pF (the contact gap and the capacitance between pins). Both are estimates |

**1. Closed contact** — the screen you should see.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/15-relay-switch-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 201
title: Fig. 4 Closed contact (15 nH) — S11 −11.3 dB at 300 MHz
dut:
  - series R 0 esl 15n
traces:
  - S21 logmag 10dB
  - S11 logmag
markers:
  - 10M
  - 100M
  - 300M
```

</details>

**2. Open contact** — with the same sweep. S11 is −0.15 dB even at 300 MHz (almost everything comes back) and
stays on the 0 dB line, so only the leakage S21 is shown.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/15-relay-switch-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 201
title: Fig. 5 Open contact (1 pF) — leaks more as f rises
dut:
  - series C 1p
traces:
  - S21 logmag
markers:
  - 10M
  - 100M
  - 300M
```

</details>

## Values to check

Calculated values (from the model).

| Frequency | S21 of the closed contact | S11 of the closed contact | S21 of the open contact (isolation) |
| --- | --- | --- | --- |
| 10 MHz | 0.00 dB | −40.5 dB | −44.0 dB |
| 100 MHz | −0.04 dB | −20.6 dB | −24.1 dB |
| 300 MHz | −0.33 dB | −11.3 dB | −14.6 dB |

What it shows:

- **The loss of the closed contact (S21) is small, but its reflection (S11) grows with frequency.** Even a signal
  relay can no longer be treated as part of a 50 Ω line above 100 MHz. That the S21 of Fig. 4 hardly leaves
  the 0 dB line up to 300 MHz (0.33 dB) is intended: it is the line you watch not move
- **The leakage of the open contact grows by about 20 dB for 10 times the frequency** (the X of the capacitance becomes 1/10).
  How much "leaks even though you think it is off" is set by the frequency
- Push buttons and slide switches can be measured in the same fixture. The wider the contact gap and the shorter the pins, the
  better the isolation. To switch high frequencies, use a dedicated RF switch or a coaxial relay

## Verification with LTspice

`sim/15-relay-switch.cir` runs the `dut:` model of each figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 4 | 10 MHz | S21 / S11 | 0.00 dB / −40.51 dB | 0.00 dB / −40.51 dB | Agrees |
| Fig. 4 | 100 MHz | S21 / S11 | −0.04 dB / −20.55 dB | −0.04 dB / −20.55 dB | Agrees |
| Fig. 4 | 300 MHz | S21 / S11 | −0.33 dB / −11.31 dB | −0.33 dB / −11.31 dB | Agrees |
| Fig. 5 | 10 MHz | S21 | −44.04 dB | −44.04 dB | Agrees |
| Fig. 5 | 100 MHz | S21 | −24.05 dB | −24.05 dB | Agrees |
| Fig. 5 | 300 MHz | S21 | −14.65 dB | −14.65 dB | Agrees |

</details>

All 6 points agree with the figure readings.

## Sources

Original work. The pin arrangement and contact configuration of the G5V-2 are from the [Omron datasheet G5V-2](https://omronfs.omron.com/en_US/ecb/products/pdf/en-g5v_2.pdf).
