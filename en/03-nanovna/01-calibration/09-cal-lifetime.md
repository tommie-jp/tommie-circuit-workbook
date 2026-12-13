---
book: nanovna
chapter: 1
id: 1-9
title: How long a calibration stays valid — temperature and time
tier: 100
source: 自作
board: —
device: H4
ja: 911304b57b53a9e0d78531c64a93192366a5d57b
---

# 1-9 How long a calibration stays valid — temperature and time

A calibration remembers the errors of "the NanoVNA and cables as they were when calibrated" and subtracts them (1-1).
The circuits inside the NanoVNA and the cables **change their characteristics slightly when the temperature changes**.
If the temperature moves after calibration, the remembered errors and the present errors drift apart, and that difference rides on the measured values.
A calibration is not right forever. **Decide when to recalibrate by measuring the Load and the Thru
again**.

## What moves

| What moves | Cause | How it looks on the screen |
| --- | --- | --- |
| circuits inside the NanoVNA | the inside warms up just after power-on. Changes in room temperature | the reflection of the Load grows little by little. S21 of the Thru moves off 0 dB |
| cables | temperature changes their length and dielectric. Re-bending changes their shape (5-18) | the phase shifts, more at higher frequencies (cable temperature is in 5-11) |
| connectors | the tightening changes every time you reconnect (0-2) | the value jumps only where you reconnected |

## Rough guide for recalibrating (a decision of this book)

| Situation | What to do |
| --- | --- |
| just after power-on | **wait 10–15 minutes before calibrating** (let the inside warm up and settle. Rough guide) |
| before starting to measure, and every hour | measure the Load and the Thru again and check them against the verdict table below |
| the room temperature moved by 5 °C or more (heating turned on, window opened) | recalibrate |
| cable replaced or re-bent | recalibrate (the reference plane changes, 1-5) |
| range or point count changed | recalibrate (1-4) |
| a saved slot recalled after a long time | measure the Load and the Thru again before using it (1-6) |

The numbers are rough guides and change with the unit, the cables and the room. **Measure once how your own unit actually changes,
with "How to check" below.**

## Schematic

For the verdict, connect the Load used for calibration to CH0 again (the Thru is connected as in 1-3).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/circuit/09-cal-lifetime.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Measure the Load used for calibration again
parts:
  M1:
    type: device
    at: 2,2
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  R1: resistor 5,1.88 5,3.88 50
  G1: ground 5,3.88
wires:
  - M1.CH0 -| 5,1.88
notes:
  - text 5.5,3.5 blue: Load
```

</details>

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it is a procedure for measuring the Load used for calibration again, and there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz (the range of slot 0, 1-6) |
| Points | 101 |
| Calibration | SOLT over the whole range. Then measure the Load and the Thru again after some time |
| Display | S11 Log Mag, S11 Smith chart |

Just after calibration, S11 of the Load is below −40 dB (the center of the Smith chart). With time
it rises. The figure below shows how **the −30 dB boundary for recalibrating** looks on the screen,
using the model of a resistor slightly off 50 Ω (53 Ω) (an example of how the drift looks; the real
drift changes in size with frequency).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/09-cal-lifetime.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 2 Recalibrate here — Load reading up to −30 dB
dut:
  - series R 53
  - short
traces:
  - S11 logmag
  - S11 smith
markers:
  - 100M
notes:
  - text 120M -20dB: recalibrate when it goes above −30 dB
```

</details>

- The reading is −30.71 dB, 53.0 Ω + j0.0 Ω on the Smith chart. As SWR it is 1.06
- Record it next to the reading just after calibration (below −40 dB), and you can see how far it moved

## Verdict table (rough guide of this book)

| What to measure again | Just after calibration | Still fine | Recalibrate |
| --- | --- | --- | --- |
| S11 of the Load (largest in the range) | below −40 dB | below −30 dB | **above −30 dB** |
| S21 of the Thru | 0.00 dB | within ±0.1 dB | **beyond ±0.1 dB** |
| phase of S21 of the Thru | 0° | within ±1° | **beyond ±1°** |

−30 dB is where the Load reading shows a departure equal to 53 Ω (the figure above). This departure rides on the reflection
of what you measure at almost the same size (the same reasoning as 1-7), so if you are looking at an antenna with an SWR around 1.1,
recalibrate before reaching it.

## How to check

1. Do SOLT right after turning the power on (on purpose, before it warms up)
2. Immediately measure the Load and the Thru, and note S11 and S21 at 100 MHz
3. Keep measuring the same points every 10 minutes for an hour and note them (how to write the record is in 2-10)
4. After an hour, recalibrate and do the same for another hour
5. Compare how the values moved in the first hour and in the second hour

If the calibration taken right after power-on moves more, that unit needs time to warm up.
If even the second hour goes above −30 dB, make the recalibration interval shorter than an hour.

## Values to check

| Measure | Value | What it shows |
| --- | --- | --- |
| S11 at 100 MHz in Fig. 2 | −30.71 dB (calculated value) | how the recalibration boundary looks |
| Smith reading in Fig. 2 | 53.0 Ω + j0.0 Ω (calculated value) | the same as a Load 3 Ω off |
| S11 of the Load just after calibration | below −40 dB (rough guide) | the calibration went well |
| S11 of the Load after an hour | measure on your own unit | sets the recalibration interval |

## Verification with LTspice

In `sim/09-cal-lifetime.cir`, the `dut:` model of the figure was put through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. A one-port `dut:` ends in a short or an open. The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 (53 Ω) | 100 MHz | S11 | −30.71 dB | −30.71 dB | Agrees |
| same | 100 MHz | SWR / Smith | 1.06 / 53.0 Ω + j0.0 Ω | 1.06 / 53.00 Ω + j0.00 Ω | Agrees |

</details>

The amounts that move with temperature and time (±0.1 dB and ±1° in the verdict table) are instrument specifications, outside the scope of SPICE.

## Sources

Original work.

References: [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical)), [scikit-rf Documentation: Calibration](https://scikit-rf.readthedocs.io/en/latest/tutorials/Calibration.html)
