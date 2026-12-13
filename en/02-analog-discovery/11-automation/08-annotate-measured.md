---
book: analog-discovery
chapter: 11
id: 11-8
title: Putting measured values on a tommie-fence figure as annotations
tier: 200
source: 自作 (図は tommie-fence の graph・scope フェンス)
board: —
ja: 250c4fa376a4672d81f8a333e8b9db9ac4c6fde1
---

# 11-8 Putting measured values on a tommie-fence figure as annotations

Every figure in this textbook is drawn as "the screen you should see" (ideal). Once you have built and measured, **overlay the measured values on the same figure**, and **write the numbers of the table in the text on the figure as annotations** too.
With the ideal line and the measured points side by side in one figure, where they agree and where they differ catches the eye before the text does. This exercise goes through the procedure using the sweep table of 11-1 as the example.

1. Make a CSV of the measured values and put it in the same folder as the exercise `.md` (`data:` reads only files in the same folder)
2. Add `data: <file name>` to the figure's fence (in graph they become ○ points; in scope and spectrum they overlay as solid lines, and the ideal becomes dashed)
3. With `mark` and `text` under `notes:`, write the numbers of "Values to check" in the text on the figure
4. Compare the `check` readings with the table in the text. If they do not agree, change the text to match the measurement and write the reason for the difference in one line
5. Write `measured: <date measured>` in the front matter (the section on writing in CONTRIBUTING.md). Commit the measured CSV

This exercise uses no board (nothing is built. It deals only with the procedure and how to write the figures; the circuit to measure is Fig. 1 and Fig. 2 of 11-1).

## Instrument settings

No instrument is used. Convert the output of the 11-1 Script (a tab-separated table) into a CSV that the graph fence can read. In graph `data:`,
**the first column is x and the text in parentheses in the header is the unit** (`Frequency (Hz)`); a column is matched to the line whose unit and name agree (`Theory dB`).

```python
import csv
import sys

# Convert the 11-1 Script table (tab-separated) into a CSV read by data: of the graph fence
src, dst = sys.argv[1], sys.argv[2]
with open(src, encoding="utf-8") as fin, open(dst, "w", newline="", encoding="utf-8") as fout:
    w = csv.writer(fout)
    w.writerow(["Frequency (Hz)", "Gain (dB)"])      # the text in parentheses is the unit. It matches the line key "Theory dB" by unit
    for row in csv.reader(fin, delimiter="\t"):
        if row and row[0][0].isdigit():
            w.writerow([row[0], row[3]])
```

The CSV made by `python tsv2csv.py sweep.tsv 11-1-sweep.csv` begins like this.

```text
Frequency (Hz),Gain (dB)
100,-0.02
300,-0.15
1000,-1.45
```

Add the `data:` line and an annotation to the fence of Fig. 4 of 11-1 (`text` has the form "position: text", where the position is x and y with its unit).

```yaml
x: Frequency Hz log 100..300k
y: Gain dB -50..0
lines:
  Theory dB: -10*log10(1+(x/1.5915k)^2)
data: 11-1-sweep.csv
notes:
  - level -3dB
  - mark 3k
  - text 60k -14dB: −6.58 dB at 3 kHz (table value)
```

For now, before measuring, there is no CSV, so drawing it without `data:` gives Fig. 1. The `text` copies the number in the table in the text; if the table changes, fix the figure as well.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/graph/08-annotate-measured.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 1 Fig. 4 of 11-1 annotated — data adds the measured ○
x: Frequency Hz log 100..300k
y: Gain dB -50..0
lines:
  Theory dB: -10*log10(1+(x/1.5915k)^2)
notes:
  - level -3dB
  - mark 3k
  - text 60k -14dB: −6.58 dB at 3 kHz (table value)
```

</details>

Scope and spectrum follow the same flow. The WaveForms Scope export (the Export CSV) and the 2-column CSV of Spectrum are read by `data:` as they are
(the section on measured values in the fence syntax). In scope, show the numbers of the text with `cursors:` and `measure:`, and write `text` under `notes:` with a **time voltage** position.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/11-automation/scope/08-annotate-measured.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 The 3 kHz screen of 11-1 with the table value noted
time: 100us/div
trigger: ch1 rising 0V
ch1: {wave: sine 3kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | rc 100us, range: 500mV/div}
measure: [vpp]
notes:
  - text ch2 141us 0.469V: CH2 0.469 V (−6.58 dB)
```

</details>

After measuring, add the line `data: 11-1-3k.csv`. When you overlay a CSV made by calculation, write a legend name after the file name (`data: x.csv calculated`)
so that the legend does not say "Measured". 10-8 of the NanoVNA book does the same procedure with Touchstone (`.s2p`) and the vna fence.

The Python in this section was run on a PC with a `sweep.tsv` holding the 11-1 table (the 8 theoretical points), and it was confirmed that the graph fence, given the resulting CSV in `data:`, plots 8 ○ points
on the theory line (the reading at 3 kHz is −6.58 dB). It has not yet been run on a table measured with the AD3 (not verified on hardware).

## Values to check

Calculated. Comparing the readings of Fig. 1 and Fig. 2 (`check`) with the numbers in the text.

| Figure | `check` reading | Number in the text | When they do not agree |
| --- | --- | --- | --- |
| Fig. 1 (mark 3k) | −6.58 dB | 11-1 table −6.58 dB | fix the line equation or the mark frequency |
| Fig. 2 (Vpp) | CH2 0.94 Vpp (twice 0.469 V) | 0.469 V | fix the `rc` time constant (R × C = 100 µs (microseconds)) |
| after adding data | a "Measured (11-1-sweep.csv)" column is added | measured value | if the measured value is right, change the table in the text to match the measurement and write the reason for the difference in one line |

- The CSV of `data:` must be a file in the same folder as the `.md`. A path to another place with `/` or `..` is not read
- An annotation cannot contain `,`. To list numbers, separate them with the middle dot (U+30FB)
- Do not delete the measured CSV: commit it (it is the source of the figure). Do not commit the figure SVG or PNG (`out/`)

## Verification with LTspice (not applicable)

This exercise is about writing figures and adds no circuit, so it is outside the scope of SPICE. For the numbers in the figures, see the 11-1 LTspice table (−6.583 dB at 3 kHz, 0.469 times).
The CH2 amplitude of Fig. 2 was checked by arithmetic: 1 V ÷ √(1 + (2π (π is pi) × 3 kHz × 100 µs)²) = 0.469 V.

## Sources

Original work. The way the figure fences are written follows the graph and scope fence syntax of [tommie-fence](https://github.com/tommie-jp/tommie-fence).
