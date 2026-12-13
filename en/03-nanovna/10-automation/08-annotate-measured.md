---
book: nanovna
chapter: 10
id: 10-8
title: Putting measured values on a tommie-fence figure as annotations
tier: 200
source: 自作 (図は tommie-fence の vna フェンス)
board: —
device: H4
ja: 8d4bd7311f287c63d789dd14cbe10ff46a0a930d
---

# 10-8 Putting measured values on a tommie-fence figure as annotations

The main exercise is 11-8 of the Analog Discovery book with the same title, which overlays a CSV on graph and scope fences. This exercise describes only
**what changes when overlaying a VNA Touchstone file (`.s2p`) on a vna fence**. The example is the third-order low-pass of 10-7.

| | 11-8 of the Analog Discovery book | This exercise (VNA) |
| --- | --- | --- |
| File to overlay | CSV (column 1 is x, the parentheses in the header are the unit) | Touchstone (`.s1p` / `.s2p`), read as Saver wrote it, without editing |
| How to overlay | one `data:` line. ○ in graph, a solid line in scope | one `data:` line. The measurement is a solid line, the ideal (`dut:`) a dashed line |
| Putting the numbers of the text on the figure | `mark` and `text` under `notes:`; `cursors:` and `measure:` in scope | **`markers:` makes the readings table** (it reads the measurement if there is one). The address of a `text` under `notes:` is "frequency value" |
| Marker readings | — | on a measurement **they snap to the nearest point**. On the ideal (`dut:`) they are calculated at the frequency written |

The procedure is the same as 11-8:

1. Put the measured `.s2p` in the same folder as the exercise `.md` (`data:` reads only files in the same folder; `/` and `..` cannot be written)
2. Add `data: <file name>.s2p` to the vna fence. The heading of the readings table changes to "Readings — Measured (file name)"
3. Copy the marker readings into the "Values to check" table of the text, and also write the numbers needed on the figure with `text` under `notes:`
4. Compare with the ideal numbers; if they do not agree, change the text to match the measurement and write the reason for the difference in one line
5. Write `measured: <date measured>` in the front matter (the section on writing in CONTRIBUTING.md). Commit the `.s2p`

This exercise has no schematic and no wiring diagram: it is about how to write the figure, and what is measured is the low-pass of Fig. 1 and Fig. 2 of 10-7.

## Sweep settings

The instrument is the VNA (NanoVNA-H4; the standard LiteVNA64 works the same). The AD3 and the oscilloscope are not used (this exercise looks at S parameters). The settings are the same as 10-7.

| Item | Value |
| --- | --- |
| Range | 1 MHz–10 MHz |
| Points | 91 (every 0.1 MHz; the markers at 3, 5, 7 and 10 MHz fall exactly on points) |
| Calibration | SOLT, at the end of the cables |
| Saving | `10-7-lpf.s2p` (with the exercise number at the front) |

**Put the markers on sweep points.** A measured reading snaps to the nearest point, so a marker between points reads the value at a different frequency.
The ideal reading is calculated at the frequency written, so a marker off the points makes the ideal and the measurement speak of different frequencies. Choose the range and points so that
(stop − start) ÷ (points − 1) is a round number (here 9 MHz ÷ 90 = 0.1 MHz).

The figure before measuring. Write the ideal numbers in the annotation text, and replace them with the measured numbers once measured.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/10-automation/vna/08-annotate-measured.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-10M 91
title: Fig. 1 The low-pass of 10-7 — ideal numbers before measuring
dut:
  - shunt C 680p
  - series L 3.3u
  - shunt C 680p
traces:
  - S21 logmag
  - S11 smith
markers:
  - 3M
  - 5M
  - 7M
  - 10M
notes:
  - text 1.5M -40dB: −0.24 dB at 3 MHz (ideal)
  - text 1.5M -48dB: −3.67 dB at 5 MHz (ideal)
  - text 1.5M -56dB: −10.51 dB at 7 MHz (ideal)
  - text 1.5M -64dB: −19.51 dB at 10 MHz (ideal)
```

</details>

Once measured, add the following line to the fence of Fig. 1 and change the annotations to the measured numbers (keep `dut:`; the ideal stays as a dashed line to compare with the measurement).

```yaml
data: 10-7-lpf.s2p
notes:
  - text 1.5M -40dB: −0.41 dB at 3 MHz (measured)
  - text 1.5M -48dB: −3.79 dB at 5 MHz (measured)
  - text 1.5M -56dB: −10.53 dB at 7 MHz (measured)
  - text 1.5M -64dB: −19.59 dB at 10 MHz (measured)
```

(The numbers above are the values of the synthetic file used in the test below, not measurements.)

- To overlay an `.s2p` made by calculation (a simulator, scikit-rf, a manufacturer's S parameters), write a name after the file name
  (`data: 10-7-sim.s2p calculated`). The legend and the readings heading become "calculated (…)", so it is not mistaken for a measurement
- An annotation cannot contain `,`. To list numbers, separate them with the middle dot (U+30FB) (the same as 11-8)
- The S12 and S22 columns of the `.s2p` are not drawn (the VNA measures only S11 and S21). A file with 0 written in them, like the one from the script of 10-6, can be read too

## Script that makes the table and annotation lines

The marker readings are the same numbers as the table that the fence's `check` prints, copied into the table and annotations of the text. Copying by hand invites digit mistakes, so
read the `.s2p` **with the same choice as the fence (the nearest point)**, and print the table lines of the text and the `notes:` lines in a form that can be pasted as they are.
`python marker_notes.py 10-7-lpf.s2p` (scikit-rf, 10-2).

```python
import math
import sys

import skrf as rf

MARKERS = [3e6, 5e6, 7e6, 10e6]   # the same frequencies as the markers of the figure [Hz]
TEXT_AT = "1.5M"                  # frequency at which the annotation text is placed (the empty space on the left of the figure)


def minus(x, fmt):
    """Make the sign of a negative number the same minus as the text (U+2212)."""
    return format(x, fmt).replace("-", "−")


def main():
    ntw = rf.Network(sys.argv[1])
    print("| Frequency | S21 (measured) |")
    print("| --- | --- |")
    rows = []
    for f in MARKERS:
        i = min(range(len(ntw.f)), key=lambda k: abs(ntw.f[k] - f))   # snap to the nearest point, like the vna fence
        db = 20 * math.log10(abs(ntw.s[i, 1, 0]))
        rows.append((ntw.f[i], db))
        print(f"| {ntw.f[i] / 1e6:g} MHz | {minus(db, '.2f')} dB |")
    print("notes:")
    for k, (f, db) in enumerate(rows):
        y = -40 - 8 * k                                   # shift the text down 8 dB at a time so the lines do not overlap
        print(f"  - text {TEXT_AT} {y}dB: {minus(db, '.2f')} dB at {f / 1e6:g} MHz (measured)")


if __name__ == "__main__":
    main()
```

This script has **not yet been run** on a file saved by a NanoVNA (not verified on hardware). On a PC, a 91-point `10-7-lpf.s2p` was made from the S parameters of the low-pass of 10-7 with a 1.5 Ω series resistance added to the coil
(assumption) plus noise with a standard deviation of 0.0005, and the script was run (scikit-rf 2.2.0), giving the 4 `notes:` lines above.
When a trial figure overlaying the same file on the fence of Fig. 1 as `data: 10-7-lpf.s2p synthetic` was drawn in a scratch location, the readings of
the vna fence (0.10.0) `check` came out under the heading "Readings — synthetic (10-7-lpf.s2p)" as −0.41, −3.79, −10.53 and −19.59 dB at 3, 5, 7 and 10 MHz,
the same as the script's 4 values down to the last digit. The PNG also showed the measurement as a solid line over the dashed ideal.

## Values to check

Calculated values. Comparing the readings of Fig. 1 (`check`) with the numbers in the text.

| Marker | `check` reading (ideal) | Number in the text (table of 10-7) | Once measured |
| --- | --- | --- | --- |
| 3 MHz | −0.24 dB | −0.24 dB | copy the measured reading into the table and the annotation |
| 5 MHz | −3.67 dB | −3.67 dB | same as above |
| 7 MHz | −10.51 dB | −10.51 dB | same as above |
| 10 MHz | −19.51 dB | −19.51 dB | same as above |

- If the difference between ideal and measured goes the same way (down) at every frequency and looks smaller in the passband, it is coil loss (in the test above, 1.5 Ω lowered 3 MHz by 0.17 dB)
- If the readings heading stays "Ideal" after adding `data:`, the file is not in the same folder or the name is different (a notice appears in the band under the figure)
- Do not delete the measured `.s2p`: commit it (it is the source of the figure). Do not commit the figure SVG or PNG

## Verification with LTspice (not applicable)

This exercise adds no circuit and is about how to write the figure, so it is outside the scope of SPICE. The ideal numbers of Fig. 1 are the same as the LTspice table of 10-7 (`sim/07-ad-vs-vna.cir`,
−0.24, −3.67, −10.51, −19.51 dB). The point spacing is (10 − 1) MHz ÷ (91 − 1) = 0.1 MHz, and 3, 5, 7 and 10 MHz fall exactly on points (arithmetic).

## Sources

Original work. How to write the figure fence (`data:`, `markers:`, `notes:`, how readings are chosen) follows the grammar of the vna fence of [tommie-fence](https://github.com/tommie-jp/tommie-fence).
The functions (`Network`) are from the [scikit-rf Documentation](https://scikit-rf.readthedocs.io/en/latest/).
