---
book: analog-discovery
chapter: 8
id: 8-8
title: The same thru, to 25 MHz over BNC and 1–100 MHz on the LiteVNA64
tier: 100
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: PF
ja: 37e1d3fd919d35527847780406947dda2e433ad2
---

# 8-8 The same thru, to 25 MHz over BNC and 1–100 MHz on the LiteVNA64

A "thru fixture" is a perfboard with just two edge-mount SMA connectors on it (**the same one as 3-3 of the VNA book
(LiteVNA64)**). First connect it to the AD3 through the BNC adapter and measure up to 25 MHz. Then move the same
fixture to the LiteVNA64 and measure 1–100 MHz. Whether the values agree where the two instruments overlap
(1–25 MHz) tells you whether this fixture can serve as the bridge between them. **Above 10 MHz the instrument of
choice is the LiteVNA64**. From here on, the work continues in the VNA book (LiteVNA64).

This exercise compares values where the two instruments overlap (1–25 MHz), so it measures above 3 MHz. The fixture is a perfboard with edge-mount SMA connectors, not built on a breadboard.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/circuit/08-bnc-vs-nanovna.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 SMA thru fixture into the AD3 BNC inputs
parts:
  AD:
    type: device
    at: 2,3
    label: Analog Discovery
    pins: [2+, W1, 1+, GND, 1-, 2-]
    turn: mirror
  J1: sma 5,8 mirror
  J2: sma 12,8
  G1: ground 5,9
  G2: ground 12,9
  G3: ground 5,5
notes:
  - text 5,7 center: P1
  - text 12,7 center: P2
wires:
  - AD.W1 -| 8,8
  - AD.1+ -| 7,8
  - J1.1 -- 7,8 -- 8,8 -- 11,8 -- J2.1
  - AD.2+ -| 4,1
  - 4,1 -- 11,1 -- 11,8
  - AD.GND -| 6,5
  - AD.1- -| 5,5
  - AD.2- -| 4,5
  - 4,5 -- 5,5 -- 6,5
  - J1.2 -- 5,9
  - J2.2 -- 12,9
style:
  pitch: 1.2
```

</details>

- J1 (P1) is the input side and J2 (P2) the output side. The wiring goes through the AD BNC adapter, so
  the names 1+ and 2+ stay the same with the BNC in between (as checked in 0-5)
- Inside it is just a connection (a thru). The horizontal line joining the center conductors of J1 and J2 is the fixture's line (row
  i in the wiring diagram). The ideal value is S21 = 0 dB
- To move to the LiteVNA64, remove the AD from this figure and connect CH0 of the LiteVNA64 straight to P1 and
  CH1 to P2 (SMA, so no adapter is needed)

## Wiring diagram

The fixture itself is the same perfboard as 3-3 of the VNA book (LiteVNA64) (two edge-mount SMA connectors,
with one wire joining the center conductors). **Build it once and use it on both instruments.**

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/perfboard/08-bnc-vs-nanovna.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 SMA thru fixture on perfboard
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y11 j25
wires:
  - a10 -- x10
  - 09 -- y9 black
```

</details>

- J1 (P1) is at i1 and J2 (P2) at i24. One wire along row i joins the center conductors: a "straight-through"
  fixture with no parts in between
- Connect it to the AD through a BNC-to-SMA adapter, and to the LiteVNA64 directly with SMA cables

## Instrument settings

| Instrument | Setting |
| --- | --- |
| AD Network | BNC adapter (set the W1 jumper to the 50 Ω (ohm) side to match the conditions of the LiteVNA64). Sweep 100 kHz–25 MHz, 101 points, amplitude 1 V, Reference = CH1, DUT = CH2 |
| LiteVNA64 | Sweep 1 MHz–100 MHz (the LiteVNA64 covers 50 kHz–6.3 GHz), 101 points (10–1001 points on the unit). Only S21 is used (a model that measures only S11 and S21 is enough). Calibration is SOLT (Open / Short / Load / Thru at the SMA planes of P1 and P2). Display S21 Log Mag |

The instruments are the Analog Discovery 3 Network (with the BNC adapter) for 1–25 MHz, and the LiteVNA64 above that (S21 is measured in a 50 Ω system).
This exercise has no oscilloscope figure: 25 MHz and 100 MHz are above 10 MHz and cannot be seen on the AD3 Scope, so the figure is a VNA screen (Fig. 3).

The LiteVNA64 screen is Fig. 3. It is drawn as a series inductor L<sub>stray</sub> = 52.1 nH.
At 100 MHz, X = 2π (π is pi) × 100 MHz × 52.1 nH = 32.7 Ω, S21 = 100 Ω / \|100 Ω + j32.7 Ω\| = 0.9505 (−0.44 dB),
and the magnitude of S11 is \|Γ (gamma)\| = 32.7 Ω / \|100 Ω + j32.7 Ω\| = 0.311, so SWR = (1 + 0.311)/(1 − 0.311) = 1.90.
The change in S21 is only 0.44 dB and sits at the top edge of a LOGMAG frame (0 to −80 dB), so Fig. 3 shows the reflection as SWR and the reactance X
(the S21 values in dB are in the graph of Fig. 4). X grows in proportion to frequency, 8.2 Ω at 25 MHz and 32.7 Ω at 100 MHz, which shows that the fixture looks like a small inductance.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/vna/08-bnc-vs-nanovna.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 1M-100M 101
title: Fig. 3 SWR 1.90 and X = 32.7 Ω at 100 MHz
dut: series L 52.1n
traces:
  - S11 swr
  - S11 x
markers:
  - 25M
  - 100M
```

</details>

## Values to check

Calculated values. The inductance of the fixture's center conductor (i1 to i24, 23 holes ≈ 58.4 mm), estimated with the
empirical formula (the same as in 8-3), is about 52.1 nH.

| Frequency | AD (1 MΩ input, voltage ratio) | LiteVNA64 (50 Ω system, true S21) |
| --- | --- | --- |
| 1 MHz | 0.00 dB (difference below the measurement limit) | −0.00 dB |
| 10 MHz | +0.04 dB (peaking from 52.1 nH with the 24 pF input capacitance of CH2) | −0.0046 dB |
| 25 MHz | +0.27 dB (same as above, the upper limit of the AD) | −0.0290 dB |
| 100 MHz | cannot be measured (outside the range of the AD) | **−0.44 dB** |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/graph/08-bnc-vs-nanovna.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 AD near 0 dB to 25 MHz, LiteVNA64 −0.44 dB at 100 MHz
x: Frequency Hz log 100k..100M
y: S21 dB -0.5..0.4
lines:
  AD 1 MΩ dB:
    - 100k 0
    - 1M 0
    - 10M 0.04
    - 25M 0.27
  LiteVNA64 50 Ω dB: -10*log10(1+(2*pi*x*52.1n/100)^2)
notes:
  - mark 10M
  - mark 25M
```

</details>

The AD line stops at 25 MHz (its upper limit). Where they overlap, from 1 MHz to 25 MHz, the two lines differ by 0.05 dB at 10 MHz and 0.30 dB at 25 MHz (AD +0.27 dB, VNA −0.03 dB).

**The AD reading stays at 0 dB up to 25 MHz and moves less than +0.3 dB.** What movement there is goes upward:
the peaking that the fixture's 52.1 nH makes with the 24 pF input capacitance of CH2 (voltage ratio 1/(1 − ω²LC (ω is omega)), +0.27 dB at 25 MHz).
The reading hardly moves not so much because the fixture is excellent as because **the AD input is a high 1 MΩ, which buries
almost all of the effect of the fixture's small inductance (a few tens of nH)**. The AD
Network analyzer does not measure in a 50 Ω system: it measures a voltage ratio at a high input impedance.
The LiteVNA64 measures in a true 50 Ω system, so the same inductance shows up directly as a drop in
S21. **In the overlapping range of 1–25 MHz, the "almost 0 dB" of the AD and the "almost 0 dB" of the LiteVNA64
agree without contradiction**, so the fixture can serve as a bridge. **To pin down the limit of the fixture itself, you need the LiteVNA64.**
This leads straight to 3-6 of the VNA book (LiteVNA64) (the limiting frequency of the fixture).

## Verification with LTspice

`sim/08-bnc-vs-nanovna.cir` solves the center conductor of the thru fixture (a 52.1 nH series inductor) in a 50 Ω system (LiteVNA64) and at the AD3 input (1 MΩ ∥ 24 pF, voltage ratio). The fixture's parasitics are the assumption in the text (empirical formula), **not measurements**.

<details><summary>Results table</summary>

| Frequency | Value in the text (AD / VNA) | LTspice (AD / VNA S21) | Result |
| --- | --- | --- | --- |
| 1 MHz | 0.00 dB / −0.00 dB | +0.000 dB / −0.000 dB | Match |
| 10 MHz | +0.04 dB / −0.0046 dB | +0.043 dB / −0.0046 dB | Corrected (was 0.00 dB) |
| 25 MHz | +0.27 dB / −0.0290 dB | +0.272 dB / −0.0290 dB | Corrected (was 0.00 dB) |
| 100 MHz | cannot be measured / −0.44 dB | (out of range) / −0.442 dB | Match |

</details>

The AD column used to say 0.00 dB. It was corrected for the peaking (1 / (1 − ω²LC)) that the 24 pF input capacitance of CH2 makes with 52.1 nH: +0.04 dB at 10 MHz and +0.27 dB at 25 MHz. The table, the line in Fig. 4 and the difference in the overlapping range (0.03 dB → 0.30 dB at 25 MHz) were changed to match. The VNA SWR of 1.90 (100 MHz, X = 32.7 Ω) follows from the arithmetic (|Γ| = 32.7 / |100 + j32.7| = 0.311, SWR = 1.90).

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer).
The fixture is the same as in 3-3 of the VNA book (LiteVNA64) (thru fixture).

The LiteVNA64 frequency range and point counts come from the book's choice of standard instruments (the models the author owns).
The LiteVNA64 readings in this exercise are calculated values and **have not been checked on hardware**.
