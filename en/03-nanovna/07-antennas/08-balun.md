---
book: nanovna
chapter: 7
id: 7-8
title: With and without a balun
tier: 100
source: 自作
board: PF
device: H4
ja: 833394e7632582ef18f5e2519261dac6bc666bd8
---

# 7-8 With and without a balun

A dipole (7-2) is a symmetric **balanced** antenna; coax is an **unbalanced** line whose center conductor and shield differ in shape.
Connected directly, current (in-phase current, common-mode current) flows around onto the outside of the shield at the feed point,
and **the coax itself becomes part of the antenna**. Then just gripping or moving the coax changes the SWR.
Insert a **balun** (a balanced-to-unbalanced converter; here a 1:1 choke type that stops the current) and
check this difference. Also, **put a number on** how well the balun stops the in-phase current **with S21**.

This exercise looks at S-parameters, so the AD3 and oscilloscope figures are not used (the figures are vna figures).

## Equations checked in this experiment

| Equation | Meaning |
| --- | --- |
| **L = A<sub>L</sub> × N²** | inductance of a coil wound on a core. 6 turns on an FT-37-61 (A<sub>L</sub> 55 nH/turn²) give 2.0 µH (calculated) |
| **S21 ≈ 2Z<sub>0</sub> / (2Z<sub>0</sub> + Z)** | S21 through a Z inserted in series (the same as the series fixture of 3-1. Z<sub>0</sub> = 50 Ω) |
| **\|Z\| ≈ 100 Ω × (1 / \|S21\| − 1)** | a rough guide from solving the above for Z (when Z is nearly resistive, or \|Z\| ≫ 100 Ω) |

A rough guide to the ability to stop in-phase current is **a choke \|Z\| of around 1 kΩ or more at the frequency of use**
(a rough guide often used in amateur radio). In terms of S21, below about −21 dB.

## Schematic

The balun is two wires wound side by side on the same core (bifilar winding).
The current on the center conductor and the current on the inside of the shield are **equal and opposite**, so their fluxes cancel, and the signal (differential)
passes straight through. Only the **in-phase current** that tries to flow around onto the outside of the shield flows the same way in both wires,
and is stopped by the impedance of the winding.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/08-balun-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 To the dipole through a 1-to-1 choke balun
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 6,2 2u
  L2: inductor 4,3 6,3 2u
  X1:
    type: device
    at: 8,2
    label: DIPOLE
    pins: [A, B]
  G1: ground 2,4
wires:
  - J1.1 -- 4,2
  - 6,2 -| X1.A
  - 6,3 -| X1.B
  - J1.2 -- 2,3 -- 4,3
  - 2,3 -- 2,4
```

</details>

- L1 and L2 are **one pair: two wires wound side by side, 6 turns, on the same core (FT-37-61)**. The figure draws them as two
  coils. Wind two 0.4 mm enameled wires laid side by side, not twisted
- The shield (GND) of J1 reaches only the balun input; it connects to the B side of the dipole after passing through L2

To measure the in-phase Z, **tie the two input wires together and the two output wires together**, and insert them as a single wire
between CH0 and CH1 (the same form as the series fixture of 3-1). The two windings become one coil in parallel.
Its equivalent circuit is drawn below (R and C are the loss and the capacitance between the windings, **assumed values**).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/08-balun-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Measuring the in-phase Z with S21 (model)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 180
  L1: inductor 6,2 8,2 2u
  C1: capacitor 4,4 8,4 1p
  J2: sma 10,2 CH1
  G1: ground 2,3
  G2: ground 10,3
wires:
  - J1.1 -- 4,2
  - 4,2 -- 4,4
  - 8,2 -- 8,4
  - 8,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 10,3
```

</details>

- L1 = 2.0 µH is the value calculated from A<sub>L</sub>. R1 180 Ω (the loss of the 61 material, Q ≈ 10 at 144 MHz) and
  C1 1 pF (the capacitance between the windings) are **assumptions**. It is an **equivalent circuit**, so fit it again to the S21 you actually measure
- The self-resonance is 1 / (2π√(L1 C1)) (π is pi) ≈ **112.5 MHz**. \|Z\| is highest there and becomes capacitive above it

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/perfboard/08-balun.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 3 Built on perfboard (component side)
points:
  ANT_A: l10
  ANT_B: l8
parts:
  J1: sma/female-edge a10 09
  T1: transformer/toroid d10 h10 d8 h8 FT37-61 6t
wires:
  - a10 -- d10
  - 09 -- b9 black
  - b9 -- b8 black
  - b8 -- d8 black
  - h10 -- ANT_A
  - h8 -- ANT_B
notes:
  - text m10: A
  - text m8: B
```

</details>

- T1 is the balun of two wires wound on a toroidal core (FT-37-61). **d10→h10 is the first wire (L1),
  d8→h8 the second (L2)**. Line up the start of both windings on the same side (column d). Reversing one
  stops the differential signal
- Solder the left and right elements of the dipole directly to l10 (A) and l8 (B)
- To measure the in-phase Z, tie d10 to d8 and h10 to h8 with short wires,
  and connect the column-h side to CH1 (you may also add a second SMA from J1 to CH1)

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 50 MHz–250 MHz (the self-resonance and 144 MHz fall near the middle) |
| Points | 201 |
| Calibration | SOLT (both CH0 and CH1, including Thru) |
| Display | S21 Log Mag |

The **screen you should see** with the in-phase Z inserted in series (the equivalent circuit of Fig. 2).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/08-balun.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50M-250M 201
title: Fig. 4 Choke — S21 −28.9 dB at 144 MHz (about 2.8 kΩ)
dut:
  - series L 2u esr 180 cp 1p
traces:
  - S21 logmag
markers:
  - 112.5M
  - 144M
notes:
  - text 200M -21dB: below this (−21 dB) is 1 kΩ or more
```

</details>

- At the self-resonance (112.5 MHz) the S21 dip is deepest (−41.1 dB)
- At 144 MHz it is still −28.9 dB. As \|Z\| this is about 2.8 kΩ, well above the 1 kΩ rough guide

## Values to check

The in-phase Z values are calculated (the equivalent circuit of Fig. 2; R1 and C1 are assumed).

| Frequency | In-phase Z | \|Z\| | S21 |
| --- | --- | --- | --- |
| 50 MHz | 278 + j763 Ω | 812 Ω | −18.6 dB |
| 112.5 MHz (self-resonance) | 11.1 k − j1.35 kΩ | 11.2 kΩ | −41.1 dB |
| 144 MHz | 416 − j2733 Ω | 2.76 kΩ | −28.9 dB |
| 250 MHz | 12 − j798 Ω | 798 Ω | −18.1 dB |

How to compare with and without the balun (the dipole of 7-6, 144 MHz, watching the S11 SWR):

| What to try | Without balun | With balun |
| --- | --- | --- |
| grip the middle of the coax by hand | the depth and position of the SWR dip move | hardly moves |
| change the routing of the coax (length, direction) | moves likewise | hardly moves |
| clamp one clip-on ferrite onto the coax shield | the movement decreases (evidence that shield current was flowing) | no change |

When you connect the dipole and watch the SWR, **radio waves are emitted**. The upper limit for a very-low-power radio station that needs no license is
500 µV/m at a distance of 3 m (322 MHz or below) and 35 µV/m
(322 MHz–10 GHz) (Article 6 of the Enforcement Regulations for the Radio Act). Even an output below 1 mW (0-3) can exceed this when it
leaves an antenna, so **sweep only while measuring, and do not keep sweeping with the antenna connected**.

- Whether it moves or not tells you whether in-phase current is flowing. How much it moves depends on the antenna and
  the length of the coax, so **measure your own combination and write it into the table**
- Inserting the balun does not change the minimum SWR (1.40 at 144 MHz) — **a balun is not matching**
  (it is 1:1, so 70 Ω stays 70 Ω). Matching is done with the L network of 7-4
- Whether the differential signal passes straight through can be seen by connecting 51 Ω to the outputs l10 and l8 and looking at S11.
  If the SWR is nearly 1 at 144 MHz, it passes straight through (if the winding is too long, it departs from that as a transmission line)

## Verification with LTspice

`sim/08-balun.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 4 | 112.5 MHz | S21 | −41.06 dB | −41.06 dB | Agrees |
| Fig. 4 | 144 MHz | S21 | −28.89 dB | −28.89 dB | Agrees |

</details>

Both points agree with the figure readings.

## Sources

Original work. The A<sub>L</sub> of the FT-37-61 (55 nH/turn², ±20 %) is the value from the table of the ferrite core vendor (the Amidon family).
The rough guide of making the choke \|Z\| around 1 kΩ or more is a rule of thumb widely used in explanations of baluns for amateur radio,
and is treated here as a rough guide.
The upper limit of field strength for very-low-power radio stations (at a distance of 3 m, 500 µV/m at 322 MHz or below and 35 µV/m at 322 MHz–10 GHz) is from
[Article 6, paragraph 1, item 1 of the Enforcement Regulations for the Radio Act](https://laws.e-gov.go.jp/law/325M50080000014).
