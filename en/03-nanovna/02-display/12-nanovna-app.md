---
book: nanovna
chapter: 2
id: 2-12
title: NanoVNA-App
tier: 200
source: 自作 (画面の欄の名前は NanoVNA-App のソース)
board: —
device: H4
ja: 8cd70f55f4f28e7c82dcb34d5b7d31490427612d
---

# 2-12 NanoVNA-App

**NanoVNA-App** is Windows PC software that connects to the NanoVNA-H / H4 and also to the V2 and others.
Like NanoVNA-Saver (2-4) it sweeps, calibrates and saves, and in addition it has many tools for comparing measured lines:
**storing traces and overlaying them**, **dividing by a reference (normalization)**,
and **suppressing noise with time averaging and a median**. Sweep the LC band-pass of 6-3 at 801 points and compare it with a stored trace.

The original author's (OneOfEleven) download site can no longer be opened. The source (C++Builder) has been taken over and
published by others ([owenduffy/NanoVNA-App](https://github.com/owenduffy/NanoVNA-App) and others).
The screen layout differs between versions, so this exercise uses **the field names** (as spelled in the source).

## Fields of the App and what they do

| Field (spelling in the source) | What it does |
| --- | --- |
| Start / Stop / Center / Span (MHz) | the sweep range (2-3) |
| Number of points | the points. For the H4 it offers choices from 51 to 25601. Past the unit's limit for one sweep (401 points on the H4 with the DiSlord version), the App splits the range and sweeps it in several parts (segments) |
| Point RBW (Hz) | the bandwidth for measuring one point. The same as IF BANDWIDTH on the unit. The narrower, the less noise and the slower (2-9) |
| Time averaging | averages several sweeps (the same idea as the averaging of 2-9) |
| Median filter | removes a single point that sticks out, using the median of the neighboring points |
| Trace smoothing | smooths the line with the neighboring points. It also rounds narrow peaks and dips, so do not overdo it |
| Set memory / Clear memory | stores the current trace and overlays it on later sweeps |
| Set Norm / Enable Norm | takes the current trace as the reference and divides later sweeps by it (normalization) |
| e-delay (ps) | adds or subtracts electrical length (port extension, 1-10) |
| S1P / S2P / CSV | Touchstone (2-5) and table export |
| Save image / Copy image | an image of the screen (2-10) |

The graph format is chosen from S11 Return Loss, VSWR, Smith, Series R / X / L / C, Parallel R / X / L / C,
Quality Factor and Group Delay, S21 Gain, Phase, Group Delay and others, and up to 4 graphs are shown side by side.

The calibration window has Open, Short, Load/Isoln and Through buttons and Average, Median and Smoothing fields.
The calibration measurements can be averaged several times before being used for the correction (because noise in the calibration values also ends up in the correction).

## Memory or normalization

| | Set memory (memory) | Set Norm (normalization) |
| --- | --- | --- |
| What it does | keeps the earlier line and **overlays** it on the current one | **divides** the current line by the earlier one (subtraction in dB) |
| Where to use it | comparing before and after changing a part, or before and after changing the temperature | looking only at the difference with the loss of the fixture and cables removed |
| Caution | keep the same sweep range and points | the divisor does not replace SOLT. Errors in the reflection (S11) are not corrected |

Normalization does the same as the response calibration that "divides by the Thru" (1-3). Use it on top of an SOLT calibration
when you want to magnify **only the change** (for example, reading the difference before and after spreading the turns of a coil as a deviation
from the 0 dB line).

## Schematic

The same DUT as 6-3.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/circuit/12-nanovna-app.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Three-resonator band-pass (same as 6-3)
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 4,4 39n
  C1: capacitor 7,2 7,4 1500p
  L2: inductor 9,2 11,2 6.8u
  C2: capacitor 11,2 13,2 8.2p
  L3: inductor 16,2 16,4 39n
  C3: capacitor 19,2 19,4 1500p
  J2: sma 21,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 7,4
  G4: ground 16,4
  G5: ground 19,4
  G6: ground 21,3
wires:
  - J1.1 -- 4,2 -- 7,2 -- 9,2
  - 13,2 -- 16,2 -- 19,2 -- 21,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 21,3
```

</details>

This exercise has no wiring diagram: it uses the perfboard of 6-3 as it is and only adds how to use the PC software (the figure is Fig. 2 of 6-3).

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure
(the App supports the LiteVNA too, depending on the version). The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 16 MHz–26 MHz (same as Fig. 4 of 6-3) |
| Points | 801 (the App's Number of points; with 401 points on the unit it sweeps in segments) |
| Point RBW | 1000 Hz (rough guide; narrower is slower) |
| Calibration | SOLT in the App's calibration window. Average 4 (rough guide) |
| Display | S21 Gain, S11 Return Loss |

**The screen you should see.** The markers are the same 4 points as Fig. 4 of 6-3, and the shaded part is the −3 dB band of S21.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/12-nanovna-app.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 16M-26M 801
title: Fig. 2 6-3 band-pass at 801 points, S11 −45.4 dB at peak
dut:
  - shunt L 39n
  - shunt C 1500p
  - series L 6.8u
  - series C 8.2p
  - shunt L 39n
  - shunt C 1500p
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 20.04M
  - 21.22M
  - 21.91M
  - 22.3M
notes:
  - band 20.04M 22.3M
expect:
  - match: S11 LOGMAG
    why: the deep S11 dip is narrow. The main point is S21 on the same range as Fig. 4 of 6-3
```

</details>

- With 801 points, neighboring points are 10 MHz ÷ 800 = 12.5 kHz apart. Even so, the S11 dip (21.91 MHz) is sharp, and
  the line joining the points only goes down to about −40 dB. The reading of −45.4 dB is the model calculated at the marker
  frequency; a marker on the unit shows the −40.3 dB (calculated value) of the nearest point (21.9125 MHz)
- At the band edges (20.04 MHz and 22.3 MHz) S21 and S11 cross, both at about −3 dB. In a lossless
  model, all the power that does not pass through goes back to CH0 (|S11|² + |S21|² = 1)

## Procedure for storing and comparing

| # | Action | What to see |
| --- | --- | --- |
| 1 | Sweep as in Fig. 2 and press Set memory | the stored line stays in another color |
| 2 | Spread the turns of L2 (6.8 µH) on the board a little with a finger (for an axial part, just bringing a finger near the neighboring part is enough) | the current line shifts sideways from the stored line |
| 3 | Read the peak positions and the −3 dB widths of the 2 lines with markers | the spread in part values and placement (6-11) becomes visible |
| 4 | Make the stored line Set Norm and the current line Enable Norm | only the difference appears, as a deviation from the 0 dB line |
| 5 | Save both as S2P | they can be compared later with scikit-rf (10-2) |

## Values to check

Calculated values (assuming no loss).

| Marker | S21 | S11 | What it shows |
| --- | --- | --- | --- |
| 20.04 MHz | −3.00 dB | −3.02 dB | the lower edge of the passband |
| 21.22 MHz | −0.89 dB | −7.33 dB | a dip inside the band caused by rounding to E12 (6-3) |
| 21.91 MHz | 0.00 dB | −45.4 dB | the passband peak, where the match is best |
| 22.3 MHz | −2.95 dB | −3.07 dB | the upper edge of the passband |

What it shows:

- The App's tools (averaging, median, smoothing) all **change the measured line**. When comparing with the readings of a figure,
  write in the record which ones were on (2-10)
- Strong smoothing (Trace smoothing) makes the S11 dip at 21.91 MHz (−45 dB) shallower. Turn it off in exercises that
  read the depth of a dip

## Verification with LTspice

`sim/12-nanovna-app.cir` puts the `dut:` model of Fig. 2 through an LTspice AC analysis (a 50 Ω source and
a 50 Ω termination; the default series resistance of a coil is fixed at 1 µΩ). This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- |
| 20.04 MHz | S21 / S11 | −3.00 dB / −3.02 dB | −3.00 dB / −3.02 dB | Agrees |
| 21.22 MHz | S21 / S11 | −0.89 dB / −7.33 dB | −0.89 dB / −7.33 dB | Agrees |
| 21.91 MHz | S21 / S11 | 0.00 dB / −45.4 dB | 0.00 dB / −45.40 dB | Agrees |
| 22.3 MHz | S21 / S11 | −2.95 dB / −3.07 dB | −2.95 dB / −3.07 dB | Agrees |

</details>

All 8 values agree with the figure readings. The point spacing of 12.5 kHz is (26 − 16) MHz ÷ 800, and the S11 of −40.3 dB at the nearest point (21.9125 MHz) is the same model calculated in Python (arithmetic).

## Sources

Original work. The field names and the choices of points are from the source of [NanoVNA-App](https://github.com/owenduffy/NanoVNA-App)
(`Unit1.dfm`, `Unit1.cpp`, `CalibrationUnit.dfm`). The original author is OneOfEleven.
