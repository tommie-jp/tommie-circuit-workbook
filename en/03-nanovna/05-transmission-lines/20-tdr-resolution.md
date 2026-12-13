---
book: nanovna
chapter: 5
id: 5-20
title: TDR resolution and bandwidth (H4 vs V2)
tier: 200
source: 自作
board: —
device: V2
ja: caaba3767f7edfb557ed4f74cf80c2b7c936b347
---

# 5-20 TDR resolution and bandwidth (H4 vs V2)

2-7 says that the narrowness of a TDR peak (the distance resolution) is set by **the width of the sweep range**. The top end of the range
is set by the model: 1.5 GHz for the H4, 3 GHz for the V2 and 6.3 GHz for the LiteVNA64. This exercise makes **two reflections only 7 cm
apart** on the same cable and checks that they merge into one peak with the H4 range (1.5 GHz) and split into
two with the V2 range (3 GHz).

The two reflections are made by putting a 7 cm piece of **75 Ω** cable beyond a 1 m 50 Ω (ohm) cable (5-6).
At the entrance of the 75 Ω piece Γ (gamma) = (75 − 50) / (75 + 50) = **+0.2**, and at its exit (into the 50 Ω Load) **−0.2**.

## Equations checked in this experiment

| What it sets | Equation | H4 (1 MHz–1.5 GHz) | V2 (1 MHz–3 GHz) |
| --- | --- | --- | --- |
| Distance resolution (rough guide) | VF × c / (2 × range) | 0.066 m | 0.033 m |
| Width of the windowed peak (rough guide) | about twice the above | 0.13 m | 0.066 m |
| Upper limit of the visible distance | VF × c / (2 × Δf) (401 points. Δ is delta) | 26.4 m | 13.2 m |

VF is the velocity factor (0.66), c the speed of light and Δf the point spacing. The two reflections are 7 cm apart,
**narrower than the peak width of the H4 (0.13 m) and a little wider than the peak width of the V2 (0.066 m)**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/20-tdr-resolution.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 1 m (50 Ω) + 7 cm (75 Ω), 50 Ω Load at the end
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 3,2 6,2 50 l=$\mathrm{TL}_1$
  TL2: tline 7,2 9,2 75 l=$\mathrm{TL}_2$
  R1: resistor 10,2 10,4 50
  G1: ground 2,3
  G2: ground 10,4
wires:
  - J1.1 -- 3,2
  - 6,2 -- 7,2
  - 9,2 -- 10,2
  - J1.2 -- 2,3
notes:
  - text 4.5,2.7 center: 1 m
  - text 8,2.7 center: 7 cm
```

</details>

- TL1 is the same 1 m cable as 5-1 (RG-58 equivalent, velocity factor 0.66)
- TL2 is a 75 Ω coaxial cable (`3C-2V` or similar, velocity factor around 0.67) cut to 7 cm with SMA on both ends.
  Make it 7 cm including the length inside the connectors. The figure is drawn with the velocity factor set to 0.66 for both
- R1 is the Load of the calibration kit (50 Ω)

## Sweep settings

The instrument is the VNA. This exercise compares the ranges of the NanoVNA-H4 and the V2 (both historical models). With the standard LiteVNA64, set the range to 1.5 GHz and 3 GHz to make the same comparison. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: cables are connected and measured, and there is no circuit to build.

| Item | Fig. 2 (H4 range) | Fig. 3 (V2 range) |
| --- | --- | --- |
| Range | 1 MHz–1.5 GHz | 1 MHz–3 GHz |
| Points | 401 | 401 |
| Calibration | SOLT, at the root of TL1 (the SMA of CH0), for each range | same as left |
| Display | S11 TDR (velocity factor 0.66) and Log Mag | same as left |

The H4 range (the screen you should see, ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/20-tdr-resolution-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-1.5G 401
title: Fig. 2 H4, to 1.5 GHz — two reflections merge at 1.031 m
dut:
  - line 50 1m vf 0.66
  - line 75 7cm vf 0.66
  - series R 50
  - short
traces:
  - S11 tdr vf 0.66
  - S11 logmag
markers:
  - 500M
  - 1G
  - 1.5G
```

</details>

The V2 range. The cable and markers are the same as Fig. 2; only the range is widened to 3 GHz.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/20-tdr-resolution-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 1M-3G 401
title: Fig. 3 V2, to 3 GHz — split at 0.99 m and 1.07 m
dut:
  - line 50 1m vf 0.66
  - line 75 7cm vf 0.66
  - series R 50
  - short
traces:
  - S11 tdr vf 0.66
  - S11 logmag
markers:
  - 500M
  - 1G
  - 1.5G
```

</details>

## Values to check

Calculated values (ideal model).

| Item | Fig. 2 (H4) | Fig. 3 (V2) |
| --- | --- | --- |
| TDR peaks | **one** (1.031 m, height 0.32) | **two** (0.992 m, and about 1.07 m read from the figure. Height 0.19 each, the valley between them 0.05) |
| S11 (500 MHz) | −9.12 dB | −9.12 dB |
| S11 (1 GHz) | −10.05 dB | −10.05 dB |
| S11 (1.5 GHz) | −21.99 dB | −21.99 dB |

- The Log Mag over frequency has the same value at the same frequency whatever the model (it is the same cable). Only **the TDR** differs
- The single peak of Fig. 2 sits between the two reflections (1.031 m), and its height (0.32) matches neither |Γ| = 0.2.
  **Reading a merged peak as one reflection gets both the place and the size wrong**. If a peak is wider than other peaks (such as the open end in 5-1),
  suspect that it is merged
- The spacing of the two peaks in Fig. 3, read from the figure, is 0.07–0.08 m, which agrees with 7 cm (offset a little by the time step of the points). The
  **length** of the 75 Ω line can be read from the TDR
- S11 has a valley at 1.41 GHz (where the 7 cm of 75 Ω is λ (lambda)/2). A λ/2 line looks the same Z at both ends (as in 5-16)
- In exchange for the higher resolution, the upper limit of the visible distance shrinks from 26.4 m to 13.2 m (with the same number of points, Δf doubles).
  To see far along a long cable, increase the number of points (2-7)
- Sweeping to 6.3 GHz on the LiteVNA64 gives a resolution of about 0.016 m (1.6 cm). Even the steps inside a single connector start to show separately

## Verification with LTspice

`sim/20-tdr-resolution.cir` runs the `dut:` model of the figures through an LTspice AC analysis (50 Ω source, 50 Ω Load at the end, lossless T element). This compares ideal models with each other, not measurements. Fig. 2 and Fig. 3 have the same `dut:`, so one circuit checks both.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 and Fig. 3 | 500 MHz | S11 | −9.12 dB | −9.12 dB | Agrees |
| Fig. 2 and Fig. 3 | 1 GHz | S11 | −10.05 dB | −10.05 dB | Agrees |
| Fig. 2 and Fig. 3 | 1.5 GHz | S11 | −21.99 dB | −21.99 dB | Agrees |

</details>

.meas gives \|S11\| as a linear value (0.350, 0.314, 0.0795), so it was converted to dB with 20 log₁₀.

The TDR peaks do not come out of an AC analysis, so they were checked by arithmetic. The difference in round-trip time of the two reflections is 2 × 0.07 / (0.66 × 2.998 × 10⁸) = 0.71 ns.
That is about the same as 0.67 ns, the reciprocal of the H4 range (1.499 GHz), and both reflections fall inside the peak widened by the window (about twice that), so they merge.
With the V2 range (2.999 GHz) the reciprocal is 0.33 ns, and even widened by the window a valley forms within the 0.71 ns. The values of the resolution table are arithmetic from VF × c / (2 × range).

## Sources

Original work.

See also: [Time-domain reflectometer (Wikipedia)](https://en.wikipedia.org/wiki/Time-domain_reflectometer), [Window function (Wikipedia)](https://en.wikipedia.org/wiki/Window_function)
