---
book: nanovna
chapter: 2
id: 2-5
title: Saving to Touchstone (.s1p / .s2p)
tier: 50
source: 自作
board: —
device: H4
ja: 658a576eb64c2868e2435b1dbe54729d0b7eeff8
---

# 2-5 Saving to Touchstone (.s1p / .s2p)

Measured S parameters can be saved in a common text format called **Touchstone**.
NanoVNA-Saver, NanoVNA-App and saving to the SD card on the unit all write the same family of
formats. Once saved, the data can be opened later in other software or overlaid on other
measurements.

## File types

| Extension | Content |
| --- | --- |
| `.s1p` | one port (S11 only). For a DUT measured at one terminal (the Z of a part and so on) |
| `.s2p` | two ports (S11, S21, S12, S22). For a DUT measured between CH0 and CH1 |

The content is text in which each line is **a frequency and a set of S-parameter numbers**. The numbers are written in one of 3 ways:
`RI` (real part, imaginary part), `MA` (magnitude, angle) and `DB` (dB, angle).
The reference impedance is written on the header line of the file, usually 50 Ω.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

This exercise has no wiring diagram: it is about the screen and the PC software, and there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | finish SOLT before saving |
| Display | S21 Log Mag, S11 Log Mag and Smith |

Take the example of 100 Ω placed in the series fixture of 3-1. **The ideal values can be calculated from the one
`dut:` line**, and if you put an actually saved Touchstone file next to this file and add it to `data:`,
the measurement is overlaid as a solid line (see 3-1).
This exercise has no measurement yet, so it shows only the ideal values.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/05-touchstone.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 1 Ideal fixture with 100 Ω in series (before saving)
dut: series R 100
traces:
  - S21 logmag
  - S11 logmag
  - S11 smith
markers:
  - 10M
  - 300M
notes:
  - text 20M -20dB: S21 and S11 overlap at −6.02 dB
```

</details>

## Values to check

| File | Content | If used in this exercise |
| --- | --- | --- |
| `2-5-100ohm.s2p` (once saved) | measured S11 and S21 with 100 Ω in place | put it next to this file and write it in `data:` |
| the `dut:` of the fence | ideal values (calculated) | the "Values to check" figure appears even without a saved file |

A saved Touchstone file can be read in Python (10-2, `scikit-rf`) or passed to a circuit
simulator (9-16). The advantage of the fences in this textbook is that **the ideal values before measuring and the
measurement afterwards** can be overlaid on the same figure.

## Verification with LTspice

`sim/05-touchstone.cir` puts the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; a one-port `dut:` ends in a short or an open; the default series resistance LTspice gives a coil is fixed at 1 µΩ). This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 1 (series 100 Ω) | 10 MHz, 300 MHz | S21 / S11 | −6.02 dB / −6.02 dB | −6.02 dB / −6.02 dB | Agrees |
| same | same | Smith | r = 3 (150 Ω) | 150.0 Ω + j0.0 Ω | Agrees |

</details>

## Sources

Original work.

See also: [Touchstone file (Wikipedia)](https://en.wikipedia.org/wiki/Touchstone_file), [scikit-rf Documentation](https://scikit-rf.readthedocs.io/en/latest/)
