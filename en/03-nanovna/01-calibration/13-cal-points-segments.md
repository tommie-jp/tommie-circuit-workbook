---
book: nanovna
chapter: 1
id: 1-13
title: Calibration point count (101 vs 1001) and the segmented sweep of Saver
tier: 200
source: 自作 (補間の仕方は NanoVNA-D と NanoVNA-Saver のソース)
board: —
device: H4
ja: ba739aa32c70160b542623dc77262037c7e78ed5
---

# 1-13 Calibration point count (101 vs 1001) and the segmented sweep of Saver

Calibration remembers the correction coefficients (error terms) **for each point of the sweep** (1-1). If the points you measure at are the same as
the calibration points, the coefficients of those points are used as they are. If you change the range or point count and the points shift, the coefficients are
**interpolated with a straight line** from the two nearest points. This interpolation matters when the calibration cable is long. Decide from the length of the cable
how many points are enough for calibration.

## Where interpolation happens

| Situation | What happens |
| --- | --- |
| on the instrument (H4, DiSlord version), measuring with the same range and point count as the calibration | no interpolation. The calibration mark on the left of the screen is a capital **C** |
| on the instrument, sweep narrowed or point count changed within the range | straight-line interpolation from the two neighboring points. The mark is a lowercase **c** (its color changes too) |
| on the instrument, outside the calibration range | the coefficients of the end point keep being used (the way it goes wrong in 1-4) |
| NanoVNA-Saver calibration (2-9), measuring with the same range and number of segments | no interpolation |
| in Saver, measuring at points different from the calibration | straight-line interpolation between the calibration points (`slinear` in the source) |

The point limit on the instrument is 401 for the H4 with the DiSlord version (choose from 51, 101, 201, 301 and 401). To calibrate more
finely than that, line up 101-point segments in Saver (10 segments give 1010 points. 2-4).

## Why a long cable makes interpolation matter

The error terms contain **the round-trip delay from the bridge inside the instrument to the end of the calibration cable (the reference plane)**.
For a cable of length L and velocity factor VF, the round-trip delay is 2τ (τ is tau) = 2L ÷ (VF × c), and the phase of the coefficients rotates with frequency
at a rate of 360° × f × 2τ. Between neighboring calibration points (spacing Δf (Δ is delta)), the phase differs by

Δφ (φ is phi) = 360° × Δf × 2τ

Join two values of magnitude 1 that differ in phase by Δφ with a straight line, and the middle point falls inside the circle;
its magnitude shrinks to cos(Δφ ÷ 2). **The reflection reading comes out smaller, at most by 1 − cos(Δφ ÷ 2), midway between points**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/circuit/13-cal-points-segments.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Calibration cable (1 m, VF 0.66) open at the end
parts:
  M1:
    type: device
    at: 2,2
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  T1: tline 4,2 8,2 50 l=$\mathrm{1m}$
  J1: sma 9,2
  G1: ground 9,3
wires:
  - M1.CH0 -- 4,2
  - 8,2 -- J1.1
  - J1.2 -- 9,3
notes:
  - text 9,1 blue center: reference plane (open)
```

</details>

T1 is the calibration cable. Its round-trip delay is 2 × 1 m ÷ (0.66 × c) = 10.1 ns. With the end of the cable open,
the way the phase of the error terms rotates shows up in S11 as it is.

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it decides the calibration point count, and there is nothing to build (what is measured is the open at the end of the calibration cable).

| Item | Value |
| --- | --- |
| Range | 1 MHz–900 MHz (Fig. 2 and Fig. 3 zoom into 55–145 MHz with the same point spacing) |
| Points | 101 and 1001 (in Saver, 10 segments of 101 points give 1010). Fig. 2 uses 11 points and Fig. 3 uses 101 points for the same spacing |
| Calibration | off for Fig. 2 and Fig. 3 (to see the rotation of the cable). SOLT with 101 points in the checking procedure |
| Display | S11 phase and polar |

The open at the end of the 1 m cable, seen at points every 9 MHz, the same spacing as a 101-point sweep of 1–900 MHz (ideal model, zoomed into 55–145 MHz only). The phase rotates 32.7° between points.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/13-cal-points-segments-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 55M-145M 11
title: Fig. 2 Every 9 MHz (as 101 points), polar is a polygon
dut:
  - line 50 1m vf 0.66
  - open
traces:
  - S11 phase
  - S11 polar
markers:
  - 100M
  - 104.5M
  - 109M
```

</details>

The same thing every 0.9 MHz, the same spacing as 1001 points. The phase between points becomes 3.3°, and the line is smooth.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/13-cal-points-segments-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 55M-145M 101
title: Fig. 3 Every 0.9 MHz (as 1001 points), 3.3° between points
dut:
  - line 50 1m vf 0.66
  - open
traces:
  - S11 phase
  - S11 polar
markers:
  - 100M
  - 104.5M
  - 109M
```

</details>

- The phase makes one turn every 99 MHz (1 ÷ 10.1 ns). Every 9 MHz draws one turn with about 11 points, so
  in the polar plot (right) the circle of radius 1 becomes an **11-sided polygon**. The middle of each side falls inside the circle — this is the shrink from interpolation.
  The calibration coefficients too are joined between points by straight lines like these sides
- Every 0.9 MHz (Fig. 3) gives a 110-sided polygon, and the difference from the circle is invisible to the eye
- The markers at 100 MHz, 104.5 MHz and 109 MHz are values calculated from the model in both figures (−3.9°, −20.3°, −36.6°).
  Measure 104.5 MHz with a 101-point calibration and the coefficients are made from the two points near 100 MHz and near 109 MHz

## How many points to calibrate with

For a calibration of 1–900 MHz, the phase Δφ between points and the fraction by which the reflection reading shrinks at the middle point (worst case, calculated values).

| Calibration cable (VF 0.66) | Round-trip delay | 101 points (every 8.99 MHz) | 401 points (every 2.25 MHz) | 1010 points (Saver, every 0.89 MHz) |
| --- | --- | --- | --- | --- |
| 30 cm | 3.03 ns | 9.8°, 0.37 % (−0.032 dB) | 2.5°, 0.02 % | 1.0°, 0.00 % |
| 1 m | 10.1 ns | 32.7°, 4.05 % (−0.36 dB) | 8.2°, 0.25 % (−0.022 dB) | 3.2°, 0.04 % |
| 3 m | 30.3 ns | 98.1°, 34.5 % (−3.67 dB) | 24.5°, 2.28 % (−0.20 dB) | 9.7°, 0.36 % (−0.031 dB) |

**The decision of this book**: calibrate with a point count that makes the phase Δφ between points 10° or less (a shrink of 0.4 % or less).
The rough guide is "point count ≥ 36 × range × round-trip delay" (from the Δφ formula above). For 30 cm, 101 points are enough;
for 1 m, 401 points; for 3 m, 1010 points in Saver. **When you want to narrow the sweep and zoom in, the surest way is to recalibrate
over the narrowed range** (1-4).

## Checking procedure

1. With the 1 m calibration cable, do SOLT over 1–900 MHz with 101 points (the mark is C)
2. Connect the supplied Short and narrow the sweep to 95–115 MHz (the mark changes to c)
3. Look at S11 Log Mag at 0.1 dB/division. You see a wave with a 9 MHz period: 0 dB at the calibration points (99.9 MHz and 108.9 MHz), dipping to
   at most −0.36 dB midway between them (around 104.4 MHz)
4. Repeat the same with a 401-point calibration and check that the wave becomes as small as about −0.02 dB

## Values to check

| Item | Value |
| --- | --- |
| round-trip delay of the 1 m cable | 10.1 ns (the phase makes one turn in 99 MHz) |
| S11 phase in Fig. 2 and Fig. 3 (100 / 104.5 / 109 MHz) | −3.9° / −20.3° / −36.6° (the same in both figures. Calculated from the model) |
| phase Δφ between points for 101 points | 32.7° (Fig. 2) |
| phase Δφ between points for 1001 points | 3.3° (Fig. 3. 3.2° for 1010 points) |
| reading of the Short midway between points after a 101-point calibration | at most −0.36 dB (shrinks by 4.05 %) |
| the same after a 401-point calibration | at most −0.022 dB |

## Verification with LTspice

In `sim/13-cal-points-segments.cir`, the model of Fig. 2 and Fig. 3 (a 1 m, VF 0.66 line open at the end) was put through an LTspice AC analysis. An ideal model, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| S11 phase (100 / 104.5 / 109 MHz) | −3.9° / −20.3° / −36.6° | −3.89° / −20.26° / −36.64° | Agrees |
| phase difference between neighboring 101-point calibration points (99.89 MHz and 108.88 MHz) | 32.7° | 32.71° | Agrees |
| magnitude midway along the straight line joining those two values | shrinks by 4.05 % (−0.36 dB) | 0.9595 (−0.359 dB) | Agrees |

</details>

The midway magnitude is arithmetic, averaging the complex values of the two LTspice points (the interpolation calculation itself is outside the scope of LTspice).
The rows of the table for 30 cm, 3 m, 401 points and 1010 points are arithmetic with the Δφ formula and 1 − cos(Δφ ÷ 2).

## Sources

Original work. The way of interpolating, the calibration marks (C and c) and the point limit are from the source of
[NanoVNA-D (the DiSlord firmware, GitHub)](https://github.com/DiSlord/NanoVNA-D)
(`cal_interpolate` in `main.c`, `plot.c`, `nanovna.h`), and the interpolation of Saver is from the source of
[NanoVNA-Saver (GitHub)](https://github.com/NanoVNA-Saver/nanovna-saver) (`Calibration.py`).
