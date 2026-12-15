---
book: nanovna
chapter: 4
id: 4-11
title: Common-Mode Choke
tier: 100
source: 自作
board: PF
device: H4
ja: 48cf0f1a4f590672cb33e2b4ce759d4ea9a5ac22
---

# 4-11 Common-Mode Choke

A common-mode choke is a part with two windings wound **in the same direction** on one core. For the outgoing and returning
current (differential mode, the signal itself) the fluxes cancel and it passes straight through, and only noise riding on the two wires
in the same direction (common mode) meets a large inductance. Plug it into the series fixture of 3-1
**in 2 ways of connecting** and see the difference with S21.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures).

## Schematic

**Common-mode connection** — put the two windings in parallel in the series position. Current flows in the same direction
in both, and the fluxes add.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/11-common-mode-choke-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Common mode (two windings in parallel)
parts:
  J1: sma 2,4 mirror CH0
  L1: transformer 6,4
  J2: sma 10,4 CH1
  G1: ground 2,5
  G2: ground 10,5
wires:
  - J1.1 -| L1.A1
  - L1.A1 |- 6,3
  - 6,3 -| L1.B1
  - L1.A2 |- 6,5
  - 6,5 -| L1.B2
  - L1.B2 -| J2.1
  - J1.2 -- 2,5
  - J2.2 -- 10,5
```

</details>

**Differential-mode connection** — the current that went through winding A returns through winding B **in the opposite direction**.
Like the outgoing and returning current, the fluxes cancel.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/11-common-mode-choke-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Differential mode (A2 and B2 joined, in series)
parts:
  J1: sma 2,4 mirror CH0
  L1: transformer 6,4
  J2: sma 10,4 CH1
  G1: ground 2,5
  G2: ground 10,5
wires:
  - J1.1 -| L1.A1
  - L1.A2 |- 6,5
  - 6,5 -| L1.B2
  - L1.B1 -| J2.1
  - J1.2 -- 2,5
  - J2.2 -- 10,5
```

</details>

- L1, a part with two windings, is drawn with the transformer symbol. A1 and B1 are the starting ends (the pins marked ● in the datasheet)
- The inductance of one winding is taken as 1 mH (common mode), and the leakage that remains when the two are passed in opposite directions as
  2 µH (differential mode). The capacitances between the windings are 10 pF and 5 pF
  (all estimates. Replace them with the values from the part's datasheet)

## Wiring diagram

The pin arrangement is taken as winding A in the left column (A1 at the top) and winding B in the right column (B1 at the top).
The real pin arrangement differs from part to part, so check it on the pin drawing of the datasheet.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/11-common-mode-choke-1.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 3 Common-mode connection
points:
  GND: b6
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  L1: transformer f10 f8 i10 i8 CMC
wires:
  - a10 -- f10
  - f10 -- f11
  - f11 -- i11
  - i11 -- i10
  - f8 -- f7
  - f7 -- i7
  - i7 -- i8
  - i7 -- m7
  - m7 -- m10
  - m10 -- x10
  - 09 -- b9 black
  - b9 -- GND black
  - GND -- o6 black
  - y9 -- o9 black
  - o9 -- o6 black
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/11-common-mode-choke-2.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 4 Differential-mode connection
unused: [L1.2, L1.4]
points:
  GND: b6
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  L1: transformer f10 f8 i10 i8 CMC
wires:
  - a10 -- f10
  - f8 -- f7
  - f7 -- i7
  - i7 -- i8
  - i10 -- x10
  - 09 -- b9 black
  - b9 -- GND black
  - GND -- o6 black
  - y9 -- o9 black
  - o9 -- o6 black
```

</details>

- The only differences are **whether the upper two pins (f10, i10) are joined on row 11** and **which pin goes out to CH1**. Common mode goes out
  from the lower join (row 7), and differential mode from B1 (i10). GND is row 6
- The f7–i7 wire in Fig. 4 only joins L1.2 and L1.4 and connects to nothing else. These two are
  listed in `unused:` to exclude them from the "not connected" check of the ERC

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 50 kHz–10 MHz |
| Points | 201 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (the SMA of the fixture) |
| Display | Log Mag and phase of S21 |

**1. Common mode** — the screen you should see. Least passes at the parallel resonance of 1 mH and 10 pF (1.59 MHz).
The ideal dip goes through the bottom of the frame (marker 3 is −94 dB), but in a real part the core loss rounds it.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/11-common-mode-choke-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50k-10M 201
title: Fig. 5 Common mode — −40.3 dB at 1 MHz, dip at 1.59 MHz
dut:
  - series L 1m esr 0.5 cp 10p
traces:
  - S21 logmag
  - S21 phase
markers:
  - 100k
  - 1M
  - 1.59M
```

</details>

**2. Differential mode** — with the same settings. Only the 2 µH of leakage remains, and it passes almost straight through.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/11-common-mode-choke-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50k-10M 201
title: Fig. 6 Differential mode — −0.15 dB at 1 MHz
dut:
  - series L 2u esr 1 cp 5p
traces:
  - S21 logmag 1dB
  - S21 phase
markers:
  - 100k
  - 1M
  - 1.59M
```

</details>

## Values to check

Calculated values (from the model). It is the series fixture, so S21 = 100 / (100 + Z).

| Frequency | S21 in common mode | S21 in differential mode |
| --- | --- | --- |
| 100 kHz | −16.1 dB | −0.09 dB |
| 1 MHz | −40.3 dB | −0.15 dB |
| 1.59 MHz | −94.2 dB (the ideal dip. A real part is much shallower) | −0.25 dB |

What this shows:

- **The same part differs by nearly 40 dB depending on how it is connected.** It stops only common-mode noise
  and passes the signal (differential mode) — this is what a common-mode choke does. That the S21 of Fig. 6
  hardly moves from near 0 dB at the top (about 4 dB up to 10 MHz) is as intended; it is the line
  that shows the straight-through path
- The common-mode dip is the parallel resonance with the winding capacitance. Above it the capacitance takes effect, Z falls,
  and the choke stops working. **The band where it works is around the dip**, and it has the same shape as the impedance
  curve (common mode) in the datasheet
- This model puts the loss only in the winding resistance (0.5 Ω), so the dip is too sharp and too deep.
  In a real part the core loss rounds the dip, and its depth stays at a few tens of dB. The difference from the measurement is the core loss
- Even in differential mode, the 2 µH of leakage starts to take effect as the frequency rises.
  For a choke used on fast signal lines such as USB, choose one with small leakage

## Verification with LTspice

In `sim/11-common-mode-choke.cir`, the `dut:` model of the figures was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 5 | 100 kHz | S21 / S21 phase | −16.11 dB / −80.95° | −16.11 dB / −80.9° | Agrees |
| Fig. 5 | 1 MHz | S21 / S21 phase | −40.33 dB / −89.44° | −40.33 dB / −89.4° | Agrees |
| Fig. 5 | 1.59 MHz | S21 / S21 phase | −94.21 dB / −88.53° | −94.21 dB / −88.5° | Agrees |
| Fig. 6 | 100 kHz | S21 / S21 phase | −0.09 dB / −0.71° | −0.09 dB / −0.7° | Agrees |
| Fig. 6 | 1 MHz | S21 / S21 phase | −0.15 dB / −7.09° | −0.15 dB / −7.1° | Agrees |
| Fig. 6 | 1.59 MHz | S21 / S21 phase | −0.25 dB / −11.20° | −0.25 dB / −11.2° | Agrees |

</details>

All 6 points agree with the figure readings.

## Sources

Original work.

See also: [Common-mode choke (Wikipedia)](https://en.wikipedia.org/wiki/Common-mode_choke), [Transformer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/変成器)
