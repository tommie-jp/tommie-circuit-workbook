---
book: analog-discovery
chapter: 11
id: 11-4
title: Turning a CSV into a graph (matplotlib)
tier: 200
source: 自作 (グラフは matplotlib)
board: —
ja: e0f99302424672ff6555b6ce09aae691cc0067ca
---

# 11-4 Turning a CSV into a graph (matplotlib)

Plot the sweep table that the 11-1 Script printed and the `batch.csv` that the 11-3 SDK wrote, with Python's **matplotlib**.
Redrawing from the table, rather than photographing the WaveForms screen, lets you choose the axes, units and theory line yourself, and the result goes straight into a report.
The measured values are drawn as **points** (not joined by lines) and the theory as a **line**, overlaid in the same figure. Check by eye whether the measured points lie on the theory line.

This exercise uses no board. **It reuses the boards and measured tables of 11-1 and 11-3 and adds only a program**, so the schematic, wiring diagram, AD3 and oscilloscope figures
are not repeated: see Fig. 1 to Fig. 3 of 11-1 and Fig. 1 to Fig. 3 of 11-3.

## Instrument settings

No instrument is used. The two tables read are these.

| File | How to make it | Contents |
| --- | --- | --- |
| `sweep.tsv` | Select all of the 11-1 Script output (the Output pane), copy it, and save it as text | Tab-separated. Four columns `f[Hz]` `Vin[V]` `Vout[V]` `Gain[dB]`. The last line is `-- done --` |
| `batch.csv` | Written by `batch.py` of 11-3 | Comma-separated. `number` `resistance (Ω)` `deviation (%)` |

Type `python plot_csv.py sweep.tsv batch.csv` and you get `sweep.png` and `batch.png`.

```python
import csv
import math
import sys

import matplotlib.pyplot as plt

R1, C1 = 1e3, 100e-9                 # RC low-pass of 11-1
FC = 1 / (2 * math.pi * R1 * C1)     # 1.59 kHz


def read_sweep(path):
    """Read the table printed by the 11-1 Script (tab-separated, the first line is the header)."""
    f_hz, gain_db = [], []
    with open(path, encoding="utf-8") as fp:
        for row in csv.reader(fp, delimiter="\t"):
            if not row or not row[0][0].isdigit():
                continue                 # skip the header and "-- done --"
            f_hz.append(float(row[0]))
            gain_db.append(float(row[3]))
    return f_hz, gain_db


def read_batch(path):
    """Read batch.csv of 11-3 (number, resistance, deviation)."""
    with open(path, encoding="utf-8") as fp:
        rows = list(csv.DictReader(fp))
    return [int(r["number"]) for r in rows], [float(r["resistance (Ω)"]) for r in rows]


def plot_sweep(f_hz, gain_db, out):
    fig, ax = plt.subplots(figsize=(6, 4))
    fs = [100 * 10 ** (k / 50) for k in range(0, 176)]          # 100 Hz to 300 kHz
    ax.semilogx(fs, [-10 * math.log10(1 + (f / FC) ** 2) for f in fs], label="theory")
    ax.semilogx(f_hz, gain_db, "o", label="measured")              # measured values as points, not joined by lines
    ax.axhline(-3, ls="--", lw=0.8)
    ax.set_xlabel("frequency / Hz (log)")
    ax.set_ylabel("gain / dB")
    ax.grid(True, which="both", lw=0.3)
    ax.legend()
    fig.savefig(out, dpi=150, bbox_inches="tight")


def plot_batch(no, ohm, out, nominal=1000.0, tol=0.05):
    fig, ax = plt.subplots(figsize=(6, 4))
    ax.axhspan(nominal * (1 - tol), nominal * (1 + tol), alpha=0.15, label="tolerance ±5 %")
    ax.plot(no, ohm, "o", label="measured")
    ax.set_ylim(0, nominal * 1.2)                                   # a magnitude axis starts at 0
    ax.set_xlabel("number")
    ax.set_ylabel("resistance / Ω")
    ax.legend()
    fig.savefig(out, dpi=150, bbox_inches="tight")


if __name__ == "__main__":
    plt.rcParams["font.family"] = "IPAexGothic"   # Japanese font (if missing, use the name of one you have)
    plot_sweep(*read_sweep(sys.argv[1]), "sweep.png")
    plot_batch(*read_batch(sys.argv[2]), "batch.png")
```

- `read_sweep()` skips lines whose first column does not start with a digit (the header, `-- done --`). You may copy the Script output together with the header
- `plot_sweep()` makes the horizontal axis logarithmic (`semilogx`) and the vertical axis dB, and draws a dashed line at −3 dB. The theory line is the 11-1 equation −10 log₁₀(1 + (f / f<sub>c</sub>)²)
- `plot_batch()` shades the tolerance band (±5 %) and starts the vertical axis at 0 (starting a magnitude axis partway up makes the spread look large)
- matplotlib's default font has no Japanese characters. On a PC without `IPAexGothic`, change it to the name of a Japanese font you have (`Yu Gothic` on Windows, `Hiragino Sans` on a Mac, and so on)

The figure that should appear in `sweep.png` is Fig. 1 (the theory line, with marks at the positions of the 8 points of the 11-1 table).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/graph/04-csv-matplotlib.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 1 sweep.png, 8 points on the theory line (calculated)
x: Frequency Hz log 100..300k
y: Gain dB -50..0
lines:
  Theory dB: -10*log10(1+(x/1.5915k)^2)
notes:
  - level -3dB
  - mark 1k
  - mark 3k
  - mark 10k
```

</details>

The code in this section was run with Python 3 (matplotlib 3.6) on a PC, with the table of values to check of 11-1 (the 8 theoretical points) as `sweep.tsv` and 3 made-up rows as `batch.csv`,
and it was confirmed that the 2 PNG files are produced. It has not yet been run on a table measured with the AD3 (not verified on hardware).

## Values to check

Calculated. The same as the 11-1 table.

| f | Theoretical gain | What to see in the graph |
| --- | --- | --- |
| 1 kHz | −1.45 dB | above the −3 dB dashed line |
| 1.59 kHz | −3.01 dB | where the dashed line crosses the theory line (f<sub>c</sub>) |
| 3 kHz | −6.58 dB | the point lies on the line |
| 10 kHz and above | −20 dB per factor of 10 | the points line up straight on the log horizontal axis |

- If all the points are off by about 1 dB in the same direction, the capacitance of C1 differs from its nominal value. If they are off only at high frequencies, it is the stray capacitance of the breadboard (Chapter 8)
- In `batch.png`, the points outside the band should match the numbers under "out of tolerance" in 11-3
- The same approach also plots the CSV exported (Export) from WaveForms Network or Scope. The leading `#` lines and the column order of the export can differ between versions (rough guide),
  so open the file and match the column numbers in `read_sweep()`

## Verification with LTspice (not applicable)

This is a program exercise that adds no circuit, so it is outside the scope of SPICE. The line in Fig. 1 is the 11-1 equation itself; see the 11-1 LTspice table (all 8 points agree).
Checked by arithmetic: `f_c` = 1 / (2π (π is pi) × 1 kΩ (kilohm) × 100 nF) = 1.5915 kHz, and at 1 kHz −10 log₁₀(1 + 0.395) = −1.45 dB.

## Sources

Original work.
See also: [matplotlib semilogx](https://matplotlib.org/stable/api/_as_gen/matplotlib.pyplot.semilogx.html), [matplotlib axhspan](https://matplotlib.org/stable/api/_as_gen/matplotlib.pyplot.axhspan.html)
