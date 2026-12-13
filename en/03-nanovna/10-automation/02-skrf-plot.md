---
book: nanovna
chapter: 10
id: 10-2
title: Plotting Touchstone with scikit-rf
tier: 200
source: 自作 (関数は scikit-rf のドキュメント)
board: —
device: H4
ja: 2ffee6b2eefd0728ac5e6088d9ba4817af77f1ba
---

# 10-2 Plotting Touchstone with scikit-rf

Read a saved Touchstone file (2-5) with the Python package **scikit-rf** (`import skrf`) and plot it. Reading is just
opening it with `rf.Network` and taking out the array of S parameters; the main subject of this exercise is **the figure to paste into a report**.
Unlike a copy of the Saver screen (2-10), you decide the axes, the scale and the lines to overlay, and you can overlay the ideal line on the same figure.

The example is the seventh-order LC low-pass of 6-1. Read the measured `6-1-lpf.s2p`, calculate the **ideal** built in scikit-rf from the part values of 6-1
at the same frequencies, and overlay the measurement as a solid line and the ideal as a dashed line. The S21 at the 3 frequencies of "Values to check" in 6-1
is also printed as a table, measured and ideal side by side.

This exercise has no schematic and no wiring diagram: it only reads the Touchstone file measured in 6-1, and there is nothing new to build
(the circuit is Fig. 1 of 6-1, the board Fig. 2 of 6-1).

## Sweep settings

The instrument is the VNA (measure 6-1 on the NanoVNA-H4 or the standard LiteVNA64 and save with Saver). The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–100 MHz (same as 6-1) |
| Points | 201 |
| Calibration | SOLT, at the SMA planes of the fixture (6-1) |
| Saving | Files ... → Save 2-Port file (S2P), named `6-1-lpf.s2p` (with the exercise number at the front) |

The ideal VNA screen, to compare with the figure drawn in Python. The markers are the 3 frequencies of the table.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/10-automation/vna/02-skrf-plot.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-100M 201
title: Fig. 1 Ideal low-pass of 6-1 — Python's dashed line
dut:
  - shunt C 47p
  - series L 330n
  - shunt C 200p
  - series L 560n
  - shunt C 200p
  - series L 330n
  - shunt C 47p
traces:
  - S21 logmag
  - S11 smith
markers:
  - 20M
  - 28.4M
  - 40M
```

</details>

## Plotting script

Install scikit-rf and matplotlib (`pip install scikit-rf matplotlib`). Save the following as `plot_lpf.py` and
type `python plot_lpf.py 6-1-lpf.s2p`: `6-1-lpf.png` appears in the same place, and the 3 lines of the table are printed.

```python
import sys

import matplotlib
matplotlib.use("Agg")                      # write only the PNG, without opening a window
import matplotlib.pyplot as plt
import skrf as rf

READ_AT = [20e6, 28.4e6, 40e6]   # frequencies of the table in the text [Hz] (Values to check of 6-1)


def ideal(freq):
    """Build the 7th-order low-pass of 6-1 (rounded values) by cascading ideal parts."""
    m = rf.media.DefinedGammaZ0(frequency=freq, z0_port=50)
    return (m.shunt_capacitor(47e-12) ** m.inductor(330e-9) ** m.shunt_capacitor(200e-12)
            ** m.inductor(560e-9) ** m.shunt_capacitor(200e-12) ** m.inductor(330e-9)
            ** m.shunt_capacitor(47e-12))


def main():
    meas = rf.Network(sys.argv[1])         # the measured .s2p
    meas.frequency.unit = "mhz"            # horizontal axis in MHz
    meas.name = "measured"              # legend text (English letters: matplotlib's default font has no Japanese)
    model = ideal(meas.frequency)          # build the ideal at the same frequencies as the measured points
    model.name = "ideal"

    fig, (ax_db, ax_sm) = plt.subplots(1, 2, figsize=(11, 4.5))
    meas.plot_s_db(m=1, n=0, ax=ax_db)                     # S21 (measured, solid)
    model.plot_s_db(m=1, n=0, ax=ax_db, linestyle="--")    # S21 (ideal, dashed)
    meas.plot_s_db(m=0, n=0, ax=ax_db)                     # S11 (measured)
    model.plot_s_db(m=0, n=0, ax=ax_db, linestyle="--")    # S11 (ideal)
    ax_db.set_ylim(-80, 5)
    ax_db.set_title("S21 / S11 (dB)")
    meas.plot_s_smith(m=0, n=0, ax=ax_sm, draw_labels=True)
    ax_sm.set_title("S11 (Smith)")
    fig.tight_layout()
    fig.savefig("6-1-lpf.png", dpi=150)

    at = rf.Frequency.from_f(READ_AT, unit="Hz")
    a, b = meas.interpolate(at), ideal(at)  # measured: linear interpolation from neighboring points; ideal: calculated at that frequency
    for k, f in enumerate(READ_AT):
        print(f"{f/1e6:5.1f} MHz  S21 measured {a.s_db[k, 1, 0]:7.2f} dB  ideal {b.s_db[k, 1, 0]:7.2f} dB"
              f"  diff {a.s_db[k, 1, 0] - b.s_db[k, 1, 0]:+.2f} dB")


if __name__ == "__main__":
    main()
```

- `rf.Network()` decides from the extension whether the file is one-port or two-port, and reads the format and reference impedance from the `# HZ S RI R 50` line.
  It reads `RI`, `MA` and `DB` all the same (a hand-written reader would need separate code for each format)
- In `s_db[frequency, output side, input side]`, `[k, 1, 0]` is S21 and `[k, 0, 0]` is S11. `plot_s_db(m=1, n=0)` uses the same order
- The ideal joins `shunt_capacitor` and `inductor` of `DefinedGammaZ0` (a medium of ideal 50 Ω line) with `**` (cascade).
  It corresponds one to one with the order of the `dut:` lines (Fig. 1), written from the CH0 side
- The frequencies of the table are not on measured points (the spacing of 201 points is 0.495 MHz). `interpolate()` interpolates linearly from the 2 neighboring points.
  Where the curve is steep (near 28.4 MHz it moves about 1 dB per MHz), the interpolation error is about 0.03 dB. More points reduce it
- The legend is in English letters because matplotlib's default font has no Japanese characters and they turn into tofu (□).
  For Japanese, install a Japanese font and write its name in `plt.rcParams["font.family"]`

This script has **not yet been run** on a file saved by a NanoVNA (not verified on hardware). On a PC, a 201-point `6-1-lpf.s2p` was made in the same form as Saver's,
from the S parameters calculated for the parts of 6-1 with "coils of Q about 50 at 28.4 MHz" (series resistances of 1.18 Ω on 330 nH and 2.0 Ω on 560 nH; assumption),
plus noise with a standard deviation of 0.0005 on the real and imaginary parts, and the script was run with scikit-rf 2.2.0 and matplotlib 3.11.2.
In the PNG the measured solid line and the ideal dashed line overlap, and
below −50 dB the solid line scatters by the amount of the noise. The table came out as follows.

| Frequency | Measured (synthetic `.s2p`, interpolated) | Ideal | Difference |
| --- | --- | --- | --- |
| 20 MHz | −0.55 dB | −0.06 dB | −0.49 dB |
| 28.4 MHz | −3.67 dB | −2.98 dB | −0.68 dB |
| 40 MHz | −19.84 dB | −19.55 dB | −0.29 dB |

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| — | thing to measure | the seventh-order LC low-pass of 6-1 (perfboard) |
| — | instruments | NanoVNA-H4 (or LiteVNA64), PC (NanoVNA-Saver, Python 3, scikit-rf, matplotlib) |
| — | power supply | not used |

## Values to check

The ideal column is calculated values. Fill in the measured column by measuring 6-1.

| Frequency | Ideal S21 | Reading of Fig. 1 | Measured (fill in) | What it shows |
| --- | --- | --- | --- | --- |
| 20 MHz | −0.06 dB | −0.06 dB | | the loss in the passband. The Q of the coils lowers it by about 0.5 dB (6-1) |
| 28.4 MHz | −2.98 dB | −2.98 dB | | the cutoff point. If it is off, the −3 dB frequency moves |
| 40 MHz | −19.55 dB | −19.55 dB | | the slope of the rejection. The tolerances of the parts (6-11) matter |

- **That the ideal column gives the same numbers in both Fig. 1 (the VNA screen) and Python** confirms that the script builds the ideal the same way as `dut:`
- If the difference between measured and ideal exceeds 1 dB in the passband, suspect the calibration plane (the SMA of the fixture). If the difference has the same sign at every frequency
  and grows with frequency, it has the shape of coil loss (Q)
- Before plotting, check that the measured files are all there (all present, named with the exercise number)

## Verification with LTspice

`sim/02-skrf-plot.cir` puts the seventh-order low-pass of 6-1 through an AC analysis. Circuit a is the ideal (Fig. 1 and the ideal of the script),
and circuit b is the synthetic "measurement" used for the test (1.18 Ω and 2.0 Ω in series with the coils; assumption). Neither is a measurement.

<details><summary>Results table</summary>

| Frequency | Ideal in the text | LTspice (a) | Interpolated synthetic measurement | LTspice (b) | Verdict |
| --- | --- | --- | --- | --- | --- |
| 20 MHz | −0.06 dB | −0.06 dB | −0.55 dB | −0.54 dB | Agrees |
| 28.4 MHz | −2.98 dB | −2.98 dB | −3.67 dB | −3.64 dB | Agrees (the 0.03 dB difference is the error of linear interpolation) |
| 40 MHz | −19.55 dB | −19.55 dB | −19.84 dB | −19.85 dB | Agrees |

</details>

The 3 ideal values are also the same as the LTspice table of 6-1 (−0.06, −2.98, −19.55 dB). Q about 50 is 2π (π is pi) × 28.4 MHz × 330 nH ÷ 1.18 Ω = 49.9 (arithmetic).

## Sources

Original work. The functions (`Network`, `DefinedGammaZ0`, `interpolate`, `plot_s_db`, `plot_s_smith`) are from the
[scikit-rf Documentation](https://scikit-rf.readthedocs.io/en/latest/).

See also: [Touchstone file (Wikipedia)](https://en.wikipedia.org/wiki/Touchstone_file), [Matplotlib](https://matplotlib.org/)
