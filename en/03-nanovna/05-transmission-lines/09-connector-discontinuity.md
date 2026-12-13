---
book: nanovna
chapter: 5
id: 5-9
title: A connector discontinuity (TDR)
tier: 100
source: 自作
board: —
device: H4
ja: 6382a2218137513cc4169850034613bc9247dd6a
---

# 5-9 A connector discontinuity (TDR)

A joint partway along a cable (an adapter or an inline connector) is not a perfect 50 Ω (ohm)
line. A spot where the center conductor narrows, or a loosely tightened one, looks like a small
**series inductance** and reflects a little. This exercise joins two 1 m cables with an inline connector,
terminates the far end in 50 Ω, and checks that **only the joint** shows up as a peak in the TDR.
It is also practice in reading a peak an order of magnitude smaller than the open and short of 5-4.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/09-connector-discontinuity.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 1 m + joint + 1 m into a 50 Ω Load (joint as equiv.)
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 3,2 5,2 50 l=$\mathrm{TL}_1$
  L1: inductor 6,2 8,2 5n
  TL2: tline 9,2 11,2 50 l=$\mathrm{TL}_2$
  R1: resistor 12,2 12,4 50
  G1: ground 2,3
  G2: ground 12,4
wires:
  - J1.1 -- 3,2
  - 5,2 -- 6,2
  - 8,2 -- 9,2
  - 11,2 -- 12,2
  - J1.2 -- 2,3
notes:
  - text 4.5,2.7 center: 1 m
  - text 10.5,2.7 center: 1 m
  - text 7.5,2.7 center: joint
```

</details>

- TL1 and TL2 are cables with vf 0.66, as in 5-2. For R1, plug the Load (50 Ω) of the calibration kit onto
  the far end
- L1 is the **equivalent circuit** of the joint. Here it is **assumed** that a joint of two SMA-to-BNC adapters with a BNC
  inline connector between them looks like a 5 nH series inductance (the real value depends on the parts and on
  how they are tightened. Measuring and reading it is this exercise). 5 nH is **a rough guide for the bad case** of stacked cheap adapters,
  and gives SWR 1.75 at 900 MHz. Good adapters stay around SWR 1.2 at 900 MHz (equivalent to
  1.6 nH), and the peak is about 1/3 as high

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: it measures cables and the adapters at the joint, so there is no circuit to build (the joint in the figure is an equivalent circuit).

| Item | Value |
| --- | --- |
| Range | 1 MHz–900 MHz (same as 5-1 and 5-4) |
| Points | 401 (TDR needs an evenly spaced sweep) |
| Calibration | SOLT. Open / Short / Load / Thru at the root of TL1 (the SMA of CH0) |
| Display | S11 TDR (velocity factor 0.66) and Log Mag |

The screen you should see (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/09-connector-discontinuity-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-900M 401
title: Fig. 2 Small peak at the 1 m joint only, 50 Ω end (2 m) flat
dut:
  - line 50 1m vf 0.66
  - series L 5n
  - line 50 1m vf 0.66
  - series R 50
  - short
traces:
  - S11 tdr vf 0.66
  - S11 logmag
markers:
  - 100M
  - 450M
  - 900M
```

</details>

For comparison, remove R1 and leave the far end **open** (a total-reflection peak alongside serves as a yardstick
for size). The sweep is the same as in Fig. 2. Log Mag is left out because with total reflection it only sticks at 0 dB.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/09-connector-discontinuity-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-900M 401
title: Fig. 3 Far end open — joint peak small next to the 2 m one
dut:
  - line 50 1m vf 0.66
  - series L 5n
  - line 50 1m vf 0.66
  - open
traces:
  - S11 tdr vf 0.66
```

</details>

## Values to check

Calculated values. With a series L partway along a 50 Ω line, the reflection coefficient is
**Γ (gamma) = jωL (ω is omega) / (100 + jωL)** (50 Ω on both sides). The higher the frequency, the larger ωL, and
the larger the reflection.

| Item | Value |
| --- | --- |
| TDR peak in Fig. 2 | **0.989 m** (the position of the joint. Height about 0.14) |
| 2 m in Fig. 2 (the 50 Ω end) | no peak (no reflection) |
| S11 in Fig. 2 (100 MHz) | −30.06 dB (ωL = 3.1 Ω) |
| S11 in Fig. 2 (450 MHz) | −17.08 dB (ωL = 14.1 Ω) |
| S11 in Fig. 2 (900 MHz) | −11.31 dB (ωL = 28.3 Ω) |
| Highest peak in Fig. 3 | **2.020 m** (the open end. It lies beyond the joint, so it comes slightly later than 2 m) |
| Small peaks at 1 m and 3 m in Fig. 3 | the joint peak (the same height as in Fig. 2), and an "echo": the wave returned from the far end reflects again at the joint and makes another round trip to the far end (1 m + 2 × 1 m = 3 m) |

What this shows:

- **TDR separates the reflections into one peak per place**. S11 Log Mag says only "something
  reflects somewhere", but TDR shows that the joint at 1 m is bad and the termination at the far end
  is good
- The joint peak is **about 1/7** the height of the open far end (total reflection). So as not to miss it,
  learn the size of the scale first from the open peak, as in Fig. 3
- When the far end reflects strongly, **a peak (an echo) stands even at 3 m, where there is nothing**.
  Do not be alarmed that there is a peak although the cable is only 2 m long. Terminating the far end makes it disappear
- The reflection from an inductance grows with frequency (−11 dB at 900 MHz). **The higher in the
  H4 range (hundreds of MHz) a cable is used, the fewer joints it should have**. Stacking adapters
  several deep may not matter at low frequency, but it does at GHz (covered in 5-19)
- The peak position 0.989 m is off from 1 m slightly by the same 401-point discretization as in 5-1

## Verification with LTspice

`sim/09-connector-discontinuity.cir` runs the `dut:` model of the figures through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 100 MHz | S11 | −30.06 dB | −30.06 dB | Agrees |
| Fig. 2 | 450 MHz | S11 | −17.08 dB | −17.08 dB | Agrees |
| Fig. 2 | 900 MHz | S11 | −11.31 dB | −11.31 dB | Agrees |

</details>

All 3 points agree with the figure readings.

The positions of the TDR peaks (0.989 m, 2.020 m, the echo at 3 m) do not come out of an AC analysis, so they were checked by arithmetic. The one-way delay of 1 m of lossless line is 1 / (0.66 × 2.998×10<sup>8</sup>) = 5.05 ns; the 10.1 ns round trip is 1 m, and the 2 m far end corresponds to a 20.2 ns round trip. The delay of the joint's coil (5 nH) is a little under 0.01 m, which agrees with the far-end peak appearing slightly farther, at 2.020 m.

## Sources

Original work.

See also: [SMA connector (Wikipedia)](https://en.wikipedia.org/wiki/SMA_connector), [Reflection coefficient (Wikipedia)](https://en.wikipedia.org/wiki/Reflection_coefficient)
