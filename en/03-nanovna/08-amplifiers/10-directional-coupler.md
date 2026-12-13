---
book: nanovna
chapter: 8
id: 8-10
title: Directional Coupler
tier: 200
source: 自作
board: CB
device: H4
ja: 35050a8cf833a9d1d4af85dc0c6650c134b21b24
---

# 8-10 Directional Coupler

> **The values come from simulation (LTspice) and equations, not from measurement on hardware.** The AL value of the toroid (350 nH/turn²) and
> the coupling coefficient of the windings (0.99) are assumptions, and they change with how the windings are wound.

A **directional coupler** is a four-port part that takes out, at a fixed ratio, **only the wave going in one direction** of the waves passing along the main line.
SWR meters, through-line power meters and the ALC of transmitters work with it, and inside a VNA it is the heart of the reflection measurement.
In this exercise a **two-transformer coupler** (20 dB coupling) that works in the HF band (1–30 MHz) is built on a copper-clad board by the Manhattan method,
and the VNA measures three quantities: **coupling, isolation and directivity**.

| Port | Name | Function |
| --- | --- | --- |
| P1 | IN | entrance of the main line |
| P2 | OUT | exit of the main line |
| P3 | FWD | 1/10 of the wave going P1 → P2 (forward wave) comes out |
| P4 | REF | 1/10 of the wave going P2 → P1 (reflected wave) comes out |

## Equations checked in this experiment

Let V be the voltage of the main line and I its current (Z<sub>0</sub> = 50 Ω).

- **T1 (the transformer that senses current)**: the main line is 1 turn, and the secondary is 20 turns with a center tap. A current of I / 20 flows in the secondary and passes through the 50 Ω of P3 and P4
  in opposite directions, so +50 I / 20 appears at P3 and −50 I / 20 at P4
- **T2 (the transformer that senses voltage)**: 20 turns from the main line to GND, and 1 turn to the center tap of T1. V / 20 rides on the center tap and appears at both P3 and P4 in the same direction
- Adding them gives **V<sub>3</sub> = (V + 50 I) / 20** and **V<sub>4</sub> = (V − 50 I) / 20**

For a wave entering at P1 and going to P2, V = 50 I, so V<sub>3</sub> = V / 10 and V<sub>4</sub> = 0. For a wave in the opposite direction, V = −50 I, so V<sub>3</sub> = 0 and V<sub>4</sub> = V / 10.

| Quantity | Definition | Ideal value |
| --- | --- | --- |
| Coupling C | S31 (P1 → P3) | 20 log (1/10) = **−20 dB** |
| Isolation I | S32 (P2 → P3) | −∞ dB |
| Directivity D | I − C (difference in dB) | ∞ dB |
| Insertion loss | S21 | 1 % of the power goes to P3, so **−0.044 dB** |

In a real part, the 1-turn winding of the main line leaks flux (coupling coefficient k < 1). The leakage takes effect with frequency, and **the isolation breaks down first**.
Directivity is the upper limit of "how many dB of reflection can be read correctly". Reading SWR 1.2 (return loss 21 dB) with a coupler of 20 dB directivity,
the leakage is as large as the reflection, and the reading can be off by a factor of 2.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/10-directional-coupler.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two-transformer directional coupler (20 dB, FT37-43)
parts:
  J1: sma 2,3 mirror P1
  T1: transformer-ct 4,4.5 FT37-43
  J3: sma 8,3 P3
  J4: sma 8,6 P4
  J2: sma 12,8 P2
  T2: transformer 10,10 FT37-43
  GJ1: ground 2,4
  GJ3: ground 8,4
  GJ4: ground 8,7
  GJ2: ground 12,9
  GT2A: ground 9.55,11
  GT2B: ground 10.45,11
wires:
  - J1.1 -| T1.A1
  - J1.2 -- 2,4
  - T1.A2 |- 9.55,8
  - 9.55,8 -- J2.1
  - 9.55,8 -| T2.A1
  - T2.A2 |- 9.55,11
  - T2.B2 |- 10.45,11
  - T1.B1 -| 6,3
  - 6,3 -- J3.1
  - T1.B2 -| 5,6
  - 5,6 -- J4.1
  - T1.CT -| 6.5,9
  - 6.5,9 -| T2.B1
  - J3.2 -- 8,4
  - J4.2 -- 8,7
  - J2.2 -- 12,9
notes:
  - text 10,11.6 small center: left 20 t, right 1 t
```

</details>

- **T1**: wind the 20-turn secondary on an FT37-43 (10 turns of 0.3 mm polyurethane wire, bring out a center tap, then 10 more turns), and **pass one wire of the main line through the hole** (this is the 1 turn).
  The left coil of T1 in the figure is the 1 turn of the main line, the right one is 10 + 10 turns, and the center tap (CT) goes to T2
- **T2**: wind 20 turns on an FT37-43, one end to the main line (P2 side) and the other to GND. **Pass one wire from the center tap through the hole** and drop it to GND (this is the 1 turn, on the right of T2 in the figure)
- If the winding direction of the two transformers is mixed up, the roles of P3 and P4 swap (the reflected wave comes out at P3). If P3 does not measure −20 dB, pass the 1-turn wire of T2 through the other way
- The figure crosses wires at two places (where there is no black dot they are not connected)

## Wiring diagram

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/copper/10-directional-coupler.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
title: Fig. 2 Manhattan build, each winding drawn as a coil
board:
  size: 60x40mm
  ground: front
style:
  back: off
copper:
  S1: pad 2.5,10 5x2mm
  S2: pad 57.5,10 5x2mm
  A: pad 15,10 4x4mm
  B: pad 35,10 4x4mm
  P3N: pad 10,26 4x4mm
  CT: pad 22,26 4x4mm
  P4N: pad 34,26 4x4mm
  S3: pad 10,37.5 2x5mm
  S4: pad 34,37.5 2x5mm
parts:
  J1: sma left 10 P1
  J2: sma right 10 P2
  J3: sma bottom 10 P3
  J4: sma bottom 34 P4
  T1A: inductor A B 1t
  T1B: inductor P3N CT 10t
  T1C: inductor CT P4N 10t
  T2A: inductor B 48,22 20t
  T2B: inductor CT 22,34 1t
wires:
  - S1 -- A
  - B -- S2
  - P3N -- S3
  - P4N -- S4
```

</details>

- The front of a single-sided copper-clad board (60 mm × 40 mm) is GND as it is, and islands (small 4 mm square pieces of board) are glued on. The center pins of the four edge SMAs sit on the edge islands (S1–S4)
- **A toroid cannot be drawn, so each winding is drawn as a coil.** T1A (the 1 turn of the main line) and T1B and T1C (10 turns each) are on one FT37-43 core,
  and T2A (20 turns) and T2B (1 turn) on the other core. The core of T1 sits between islands A and B, and the wire from island A to island B (T1A) passes through the hole of the core
- The GND end of T2A and the GND end of T2B are soldered directly to the copper outside the islands (the GND on the front)
- At 30 MHz the wavelength is 10 m, so the length of the wires between islands (a few cm) does not matter. What matters is **the leakage of the windings**, which the board cannot fix

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| T1 | toroidal core FT37-43 | secondary 10 + 10 turns (center tap brought out), main line passed through once |
| T2 | toroidal core FT37-43 | 20 turns, the wire from the center tap passed through once |
| J1–J4 | SMA connector (edge mount) | — |
| — | 50 Ω SMA termination | 2 (on the ports not being measured) |
| — | single-sided copper-clad board | 60 mm × 40 mm, and small 4 mm square pieces for islands |

## Sweep settings

The instrument is a VNA (NanoVNA-H4, the same with the LiteVNA64). It is a two-port VNA, so **connect two of the four ports to CH0 and CH1, close the other two with 50 Ω terminations**,
and measure three times with different combinations. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Quantity | CH0 | CH1 | Closed with 50 Ω | Screen |
| --- | --- | --- | --- | --- |
| insertion loss S21, S11 | P1 | P2 | P3, P4 | Fig. 3 |
| coupling S31 | P1 | P3 | P2, P4 | coupling in Fig. 4 |
| isolation S32 | P2 | P3 | P1, P4 | isolation in Fig. 4 |

| Item | Value |
| --- | --- |
| Range | 500 kHz–50 MHz |
| Points | 201 |
| Calibration | SOLT, at the ends of the CH0 and CH1 cables. The range is the same all three times |

The main line (Fig. 3) is a passive screen, so it can be drawn with an equivalent circuit. The 100 Ω on the T1 secondary (P3 and P4 in series) becomes 1/20² of that, a **series 0.25 Ω** in the main line;
the 25 Ω seen at the 1 turn of T2 (P3 and P4 in parallel) becomes 20² times that, a **parallel 10 kΩ**; and the inductance of the 20 turns of T2 (**140 µH**) comes in parallel.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/10-directional-coupler.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 500k-50M 201
title: Fig. 3 Main line, 0.05 dB loss, S11 −31 dB at 1 MHz
dut:
  - series R 0.25
  - shunt R 10k
  - shunt L 140u
traces:
  - S21 logmag 0.01dB
  - S11 smith
markers:
  - 1M
  - 7M
  - 30M
expect:
  - match: S21 LOGMAG
    why: the main-line loss is nearly flat, the figure does not show the small slope below 1 MHz
```

</details>

- S21 drops by only 0.04–0.06 dB. **A coupler with 20 dB coupling takes only 1 % of the power passing through**
- S11 rises below 1 MHz (the Smith point moves up away from the center) because the 140 µH of T2 lets the main line escape to GND. The low end is set by the number of turns of T2

Coupling and isolation are four-port quantities, so `dut:` cannot draw them. Fig. 4 shows the lines calculated with LTspice.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/graph/10-directional-coupler.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Coupling S31 and isolation S32 (LTspice, k assumed)
x: Frequency Hz log 500k..50M
y:
  - dB
lines:
  Coupling S31 (k 0.99) dB:
    - 500k -20.20
    - 1M -20.13
    - 2M -20.13
    - 3.5M -20.18
    - 7M -20.41
    - 14M -21.15
    - 21M -22.02
    - 30M -23.00
    - 50M -24.39
  Isolation S32 (k 0.99) dB:
    - 500k -38.39
    - 1M -42.16
    - 2M -42.81
    - 3.5M -40.63
    - 7M -36.11
    - 14M -31.48
    - 21M -29.36
    - 30M -28.04
    - 50M -26.97
  Isolation S32 (k 0.999) dB:
    - 500k -39.08
    - 1M -44.67
    - 2M -49.69
    - 3.5M -52.36
    - 7M -52.45
    - 14M -49.02
    - 21M -46.09
    - 30M -43.28
    - 50M -39.14
notes:
  - mark 1M
  - mark 7M
  - mark 30M
```

</details>

- **The coupling is −20.1 to −20.4 dB over 1–7 MHz.** It falls to −23 dB at 30 MHz because the leakage of the 1-turn main line of T1 reduces the current reading
- **The isolation bottoms out at −43 dB at 2 MHz** and rises both above and below. Below, the inductance of the 20 turns of T2 is not enough and the voltage reading falls;
  above, it is the leakage. When the balance of the two quantities breaks down, part of the reflected wave that should cancel is left over
- With a coupling coefficient of 0.999 (the windings lying tightly on the core), the isolation goes down to −52 dB at 7 MHz

## Values to check

Values calculated with LTspice (assuming a coupling coefficient of 0.99). Directivity = isolation − coupling.

| Frequency | S21 (insertion loss) | S11 | Coupling S31 | Isolation S32 | Directivity |
| --- | --- | --- | --- | --- | --- |
| 1 MHz | −0.05 dB | −30.8 dB | −20.1 dB | −42.2 dB | 22.0 dB |
| 7 MHz | −0.04 dB | −43.0 dB | −20.4 dB | −36.1 dB | 15.7 dB |
| 30 MHz | −0.03 dB | −38.4 dB | −23.0 dB | −28.0 dB | 5.0 dB |

- **The directivity exceeds 20 dB only at 1–2 MHz**, and at 30 MHz it is only 5 dB. With a coupling coefficient of 0.999 it is 32 dB at 7 MHz and 23 dB at 30 MHz (LTspice).
  **The directivity of a real part is set by the coupling of the windings**, so read from the measured directivity "up to what frequency it can be trusted as an SWR meter"
- P4 (REF) can be measured the same way (P2 → P4 is the coupling, P1 → P4 the isolation). If the two values do not match, the winding direction or the position of the center tap is off
- The CH0 output can be used as it is for the measurement. The part is passive, so it does not reach the upper limit of CH1 (0-3)

## Verification with LTspice

`sim/10-directional-coupler.cir` puts Fig. 1 through `.ac` and reads the results when driven from P1 (S21, S31, S41, S11) and when driven from P2 (S32).
A 2 V, 50 Ω source makes the incident wave 1, and the ports not being measured are terminated in 50 Ω. The AL value of the FT37-43 (350 nH/turn²) and the coupling coefficients (0.99, 0.999) are assumptions,
and the core loss (material 43 is lossy above 10 MHz) is not included. This is not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| coupling S31 (1 MHz, k 0.99) | −20 dB (equation) | −20.13 dB | Agrees |
| coupling S31 (7 MHz, k 0.999) | −20 dB (equation) | −20.03 dB | Agrees |
| insertion loss S21 (7 MHz) | −0.044 dB (equation) | −0.041 dB | Agrees |
| P1 → P4 (S41, 7 MHz, k 0.99) | 0 (equation, ideal) | −36.2 dB | The leakage. Almost the same as S32 (−36.1 dB) |
| directivity (7 MHz, k 0.99) | — | 15.7 dB | As in Fig. 4 |
| S21 of Fig. 3 (1 MHz, equivalent circuit) | −0.05 dB | −0.046 dB | Agrees |
| S11 of Fig. 3 (1 MHz, equivalent circuit) | 49.8 + j2.8 Ω (−31.0 dB) | −30.8 dB | Agrees |

</details>

## Sources

Original work. Taking out the current and the voltage with two separate transformers and adding and subtracting them is one of the directional couplers widely used in SWR meters and in the reflection bridges of VNAs.

See also: [Power dividers and directional couplers (Wikipedia)](https://en.wikipedia.org/wiki/Power_dividers_and_directional_couplers), [SWR meter (Wikipedia)](https://en.wikipedia.org/wiki/SWR_meter)
