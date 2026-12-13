---
book: nanovna
chapter: 1
id: 1-4
title: Recalibrate after changing the range — how it goes wrong if you do not
tier: 50
source: 自作
board: —
device: H4
ja: 1a6cfe82298b6ac8c9d548f61a9b99691a2c582c
---

# 1-4 Recalibrate after changing the range — how it goes wrong if you do not

The correction coefficients found by calibration are calculated for **exactly the frequency points
of the calibration**. If you change the start, stop or point count of the sweep, the new points no longer
line up with the calibrated points, and **the old calibration no longer corrects them properly**.

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it is a calibration procedure, and there is no circuit to build.

| Item | Value |
| --- | --- |
| Original range | 1 MHz–300 MHz, 101 points (the range calibrated in 1-1) |
| New range | 300 MHz–900 MHz, 101 points |
| Calibration | redo SOLT after changing the range |
| Display | S21 Log Mag, S11 Log Mag |

After changing the range and **redoing** the calibration, the Thru shows the same ideal as in the original range.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/04-recalibrate-range.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 300M-900M 101
title: Fig. 1 Thru after recalibrating at 300–900 MHz is flat
dut: series R 0
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 300M
  - 900M
notes:
  - text 340M -40dB: ideal is flat (S21 0 dB, S11 −∞ below the frame)
```

</details>

- After recalibration, S21 stays at 0 dB and S11 below the detection limit even with the range changed
- **If you only widen the range without recalibrating**, some of the new points (especially outside the original range)
  have no correction coefficients from the calibration. The NanoVNA fills them in from nearby points for display, so
  **the values become untrustworthy wherever they are outside the original range** — even a measured Thru
  can appear off 0 dB
- **Even inside the range, a different point count** adds error from fitting the correction coefficients
  to the new points again (interpolation). Narrowing the range has a small effect, but
  the more you widen it, the more the error shows

## Values to check

| Situation | S21 of the Thru (ideal) | What actually happens |
| --- | --- | --- |
| range changed and recalibrated | 0 dB | can be trusted |
| measured without changing the range | 0 dB | can still be trusted (same range, same calibration) |
| range widened and recalibration forgotten | should be 0 dB but the measurement is off | **must not be trusted** — especially outside the original range |

The firm rule is: **after changing the range, redo SOLT first**. Skip the trouble of checking each time whether
a calibration is needed, and the measured values themselves become meaningless.

## Verification with LTspice (not applicable)

This exercise is the procedure of recalibrating after changing the range, and has no circuit to calculate. The Thru after recalibration in Fig. 1 is a 0 Ω through, with S21 = 0 dB and S11 below the detection limit (arithmetic).

## Sources

Original work.

References: [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical)), [scikit-rf Documentation: Calibration](https://scikit-rf.readthedocs.io/en/latest/tutorials/Calibration.html)
