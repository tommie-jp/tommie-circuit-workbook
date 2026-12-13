---
book: nanovna
chapter: 2
id: 2-9
title: Calibration and averaging in NanoVNA-Saver
tier: 100
source: 自作 (ソフトの操作は NanoVNA-Saver の README とソース)
board: —
device: H4
ja: 63e66336bd5712a39e4cb7b270da67d8c6786f01
---

# 2-9 Calibration and averaging in NanoVNA-Saver

NanoVNA-Saver (2-4) can **calibrate on the PC**, separately from the calibration of the unit, and can measure the same point
many times and **average** it. Saver calibrates on Saver's sweep (many points from segments laid side by side),
so the correction works on finer points than the 101–401 points of the unit. Averaging helps when the value being
measured is small and nearly buried in noise. Check this with a 40 dB attenuator.

## Saver calibration procedure

Saver's README asks that **the unit also be in a reasonably calibrated state**
(calibrating the unit over the whole sweep and saving it to slot 0 is enough). The values from a unit that has not been calibrated
at all can fall outside the range Saver accepts.

| # | Action (name on the Saver screen) | Content |
| --- | --- | --- |
| 1 | SOLT on the unit and save to slot 0 (1-1, 1-6) | over a wide range that includes Saver's range |
| 2 | Set Start, Stop and Segments in Saver | the same for calibration and measurement (for the same reason as 1-4) |
| 3 | Calibration ... → Calibration assistant | connect Short, Open, Load and Through and sweep, as the screen instructs |
| 4 | Write the conditions in Notes | kit, cable, temperature and so on (2-10) |
| 5 | Apply | the correction is applied at once to the latest sweep |
| 6 | Save calibration | saved to a file. Next time, read it with Load calibration |

- In the **Calibration standards** field you can choose whether the standards are ideal (Use ideal values) or given by
  coefficients (Use coefficients). The coefficients include the Load Resistance (Ω).
  Entering **the Load value read with a multimeter in 1-8** here lets the calibration make up
  for the error of the Load (the README says the capacitance of the Load is not supported)
- Offset delay is the electrical length beyond the standard. The same idea as port extension (1-10)
- At the top of Saver's calibration window it shows which calibration is in effect (the unit's or Saver's)

## Averaging

In the Sweep settings ... window choose **Averaged sweep** and enter these 2 values.

| Item | Meaning |
| --- | --- |
| Number of measurements to average | how many times one point is measured (N) |
| Number to discard | how many outlying values are thrown away (D) |

Saver's window says "common values are 3/0, 5/2, 9/4 and 25/6". If the noise is
random (not correlated), averaging the remaining N − D measurements reduces the noise fluctuation to
1 / √(N − D) (rough guide).

| N / D | Measurements left in the average | Fluctuation (standard deviation) | In dB | Sweep time |
| --- | --- | --- | --- | --- |
| 1 / 0 (no averaging) | 1 | 1 | 0 dB | 1 times |
| 3 / 0 | 3 | 0.58 | −4.8 dB | 3 times |
| 5 / 2 | 3 | 0.58 | −4.8 dB | 5 times |
| 9 / 4 | 5 | 0.45 | −7.0 dB | 9 times |
| 25 / 6 | 19 | 0.23 | −12.8 dB | 25 times |

(Calculated values. What is thrown away is outliers, so in practice it works a little better than this. **The time is proportional to N**.)

- The unit has IF BANDWIDTH (DISPLAY → IF BANDWIDTH), which works in a similar way. Narrowing it
  spends more time on each point and reduces the noise
- Averaging reduces **noise**. It does not reduce calibration error, cable movement or temperature change (1-9)

## Schematic

The DUT is a 40 dB attenuator made of two of the 20 dB pads of 0-3 (43 Ω, 11 Ω, 43 Ω, E24) connected
in a row.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/circuit/09-saver-calibration-averaging.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two 20 dB pads in a row (about 40 dB)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 3,2 4,2 43
  R2: resistor 5,2 5,4 11
  R3: resistor 6,2 7,2 43
  R4: resistor 8,2 9,2 43
  R5: resistor 10,2 10,4 11
  R6: resistor 11,2 12,2 43
  J2: sma 13,2 CH1
  G1: ground 2,3
  G2: ground 5,4
  G3: ground 10,4
  G4: ground 13,3
wires:
  - J1.1 -- 3,2
  - 4,2 -- 5,2 -- 6,2
  - 7,2 -- 8,2
  - 9,2 -- 10,2 -- 11,2
  - 12,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 13,3
```

</details>

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/perfboard/09-saver-calibration-averaging.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 9x7cm
  silk: board
  slots: on
title: Fig. 2 40 dB pad on perfboard (two 20 dB stages)
points:
  GND: b15
parts:
  J1: sma/female-edge a18 019 017
  R1: resistor c18 f18 43
  R2: resistor h18 h16 11
  R3: resistor j18 m18 43
  R4: resistor o18 r18 43
  R5: resistor t18 t16 11
  R6: resistor v18 y18 43
  J2: sma/female-edge ah18 ai17
wires:
  - a18 -- c18
  - f18 -- h18
  - h18 -- j18
  - m18 -- o18
  - r18 -- t18
  - t18 -- v18
  - y18 -- ah18
  - h16 -- h15 black
  - h15 -- GND black
  - t16 -- t15 black
  - t15 -- h15 black
  - 017 -- b17 black
  - b17 -- GND black
  - ai17 -- ad17 black
  - ad17 -- ad15 black
  - ad15 -- t15 black
```

</details>

Connect the CH0 cable to J1 and the CH1 cable to J2. Connect two 43, 11, 43 Ω T pads in a row, and join the bottoms of the two 11 Ω resistors with a GND wire.
The resistors are 0.25 W parts. The NanoVNA output is 0 dBm or less (1 mW or less), and the current through the perfboard stays at a few mA or less.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 404 (4 segments of 101 points in Saver, 2-4) |
| Calibration | slot 0 on the unit; in Saver, the same range and points with the Calibration assistant |
| Averaging | Averaged sweep, 9 / 4 |
| Display | S21 Log Mag, S11 Log Mag |

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/09-saver-calibration-averaging.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 404
title: Fig. 3 The 40 dB pad gives a flat S21 of −39.50 dB
dut:
  - series R 43
  - shunt R 11
  - series R 43
  - series R 43
  - shunt R 11
  - series R 43
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 100M
notes:
  - text 110M -60dB: Measured S21 wobbles with noise
```

</details>

- The ideal is a flat S21 = −39.50 dB. A measurement wobbles finely around this line with noise.
  Compare how much the 100 MHz reading moves over several sweeps before and after averaging (9 / 4)
- S11 is −31.10 dB (the error from rounding to E24; almost the same as the −31.19 dB of the single-stage pad of 0-3)
- The smaller S21, the more visible the effect of averaging. A Thru near 0 dB shows almost no difference

## Values to check

| What to look at | Value | What it shows |
| --- | --- | --- |
| S21 at 100 MHz (ideal) | −39.50 dB (calculated value) | the attenuation of the two-stage pad |
| S11 at 100 MHz (ideal) | −31.10 dB (calculated value) | the match at the input of the pad |
| S21 fluctuation without averaging | measure it yourself (5 sweeps, maximum − minimum) | the size of the noise |
| S21 fluctuation with 9 / 4 | about 0.45 times the above (rough guide) | the effect of averaging |
| sweep time with 9 / 4 | about 9 times that without averaging | the price of averaging |

## Verification with LTspice

`sim/09-saver-calibration-averaging.cir` puts the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; a one-port `dut:` ends in a short or an open; the default series resistance LTspice gives a coil is fixed at 1 µΩ). This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (40 dB pad) | 100 MHz | S21 | −39.50 dB (flat) | −39.50 dB (at 1, 100 and 300 MHz) | Agrees |
| same | 100 MHz | S11 | −31.10 dB | −31.10 dB (input 52.87 Ω) | Agrees |
| single stage | 100 MHz | S21 / S11 | −19.76 dB / −31.19 dB | −19.76 dB / −31.19 dB | Agrees |

</details>

The table of averaging fluctuation (1 / √(N − D)) was checked by arithmetic: 1/√3 = 0.58 (−4.8 dB), 1/√5 = 0.45 (−7.0 dB), 1/√19 = 0.23 (−12.8 dB). The size of the noise is a property of the instrument and outside the scope of SPICE.

## Sources

Original work. The names on the Saver screen and the example averaging values are from the README and the source of
[NanoVNA-Saver](https://github.com/NanoVNA-Saver/nanovna-saver)
(the calibration and sweep settings windows).
