---
book: nanovna
chapter: 2
id: 2-4
title: Connecting to NanoVNA-Saver
tier: 50
source: 自作 (ソフトの操作は NanoVNA-Saver のドキュメント)
board: —
device: H4
ja: 9975984fac8bf5e2b2fb357c711ca0adb54117c1
---

# 2-4 Connecting to NanoVNA-Saver

**NanoVNA-Saver** is free PC software. It connects to the NanoVNA over USB (a virtual serial
port) and sweeps, calibrates and saves. Its screen is larger than the small screen on the unit,
and its big advantage is that **segmented sweeps raise the number of points**.

## How to connect

| # | Action |
| --- | --- |
| 1 | Connect the PC and the NanoVNA with a USB cable |
| 2 | Start NanoVNA-Saver, choose the serial port and press Connect |
| 3 | Set the start, stop and points (Segments) |
| 4 | Calibrate (the same procedure as 1-1, following the instructions on the screen; 2-9) |
| 5 | Press Sweep to sweep |

The unit has a limit on the number of points in one sweep (**it depends on the firmware version**: the original firmware
goes up to 101 points; on the H4 the DiSlord version lets you choose 51, 101, 201, 301 or 401 points, or enter 21–401 points
as a number). Saver splits the range into several
segments, sweeps each, and joins them together to get more points than the limit.
The number of points is "points per segment × number of segments": for example, 4 segments of 101 points
give 101 × 4 = **404 points** (the points at the segment boundaries do not overlap).

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

This exercise has no wiring diagram: it is about the screen and the PC software, and there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 404 (4 segments of 101 points; Saver's segmented sweep) |
| Calibration | SOLT in Saver (2-9) |
| Display | S21 Log Mag, S11 Log Mag |

With more points, even the same ideal Thru becomes a **smoother line** (the more points, the
less likely you are to miss a fine feature).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/04-nanovna-saver.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 404
title: Fig. 1 Thru seen with Saver's 404 points — ideal is flat
dut: series R 0
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 1M
  - 300M
notes:
  - text 20M -40dB: Ideal is flat (S21 0 dB, S11 −∞ below the frame)
```

</details>

## Values to check

| Points | Spacing between neighboring points (this sweep) | What it shows |
| --- | --- | --- |
| 101 (1 segment) | about 3.0 MHz | may miss sharp peaks and dips |
| 404 (Saver, 4 segments) | about 0.74 MHz | follows the same range 4 times more finely |

**The more points, the longer the sweep takes.** What happens when the number of calibration points is set too high
is covered in 1-13.

## Verification with LTspice (not applicable)

This exercise is about Saver's segmented sweep, and there is no circuit to calculate. The point spacing is (300 − 1) MHz ÷ 100 = 2.99 MHz ≈ 3.0 MHz (101 points)
and (300 − 1) MHz ÷ 403 = 0.742 MHz ≈ 0.74 MHz (404 points), which agrees with the table (arithmetic). The ideal of the 0 Ω thru in Fig. 1 is the same as the 0 Ω thru in the `sim/` of the other exercises.

## Sources

Original work. The software operation follows the documentation of
[NanoVNA-Saver](https://github.com/NanoVNA-Saver/nanovna-saver).
