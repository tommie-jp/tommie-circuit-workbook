---
book: nanovna
chapter: 0
id: 0-1
title: Models and ranges — LiteVNA64 (standard, up to 6.3 GHz) and H4 and V2 (for comparison), what each can measure
tier: 50
source: 自作
board: —
device: H4
ja: c757ec56e3d56616939a8563918d043905578617
---

# 0-1 Models and ranges — LiteVNA64 (standard, up to 6.3 GHz) and H4 and V2 (for comparison), what each can measure

The standard model of this book is the **LiteVNA64**, which measures 50 kHz–6.3 GHz.
The NanoVNA-H4 (up to 1.5 GHz) and the NanoVNA V2 (SAA-2N, Plus4 and others, up to 3–4.4 GHz) are
historical models, kept for comparison. Most figures are drawn for the H4 (marked `device: H4`), and
the LiteVNA64 measures them with the same procedure. **All 50 Essential exercises of this book can also be measured with the H4**.
First check in a table which model measures what, then see what happens when you set up a sweep beyond the range.

## Models

| | LiteVNA64 (standard) | NanoVNA-H4 | NanoVNA V2 (SAA-2N) | NanoVNA V2 Plus4 |
| --- | --- | --- | --- | --- |
| Frequency range | 50 kHz–6.3 GHz | 50 kHz–1.5 GHz | 50 kHz–3 GHz | 50 kHz–4.4 GHz |
| Method | — (not covered in this book) | harmonics of the si5351 (steps at 300 / 900 MHz) | ADF4350 + mixer | same as left |
| Mark in this book | `device: LV64` | `device: H4` | `device: V2` | `device: V2` |

**The H4 changes the harmonic order at 300 MHz and 900 MHz** (this step is measured in 9-10).
The V2 family uses the fundamental, so it has no such step.

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it is about choosing the range of a model, and there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 50 kHz–1.5 GHz (the whole range of the H4) |
| Points | 101 |
| Calibration | not needed (only the ideal of a 0 Ω through is shown) |
| Display | S21 Log Mag, S11 Log Mag |

Looking at the whole range of the H4 with a single through (0 Ω), **the ideal is flat from end to end**.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/vna/01-device-range-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50k-1.5G 101
title: Fig. 1 Ideal through is flat over 50 kHz–1.5 GHz (H4)
dut: series R 0
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 50k
  - 1.5G
notes:
  - text 100M -40dB: ideal is flat (S21 0 dB, S11 −∞ below the frame)
```

</details>

- At 50 kHz and at 1.5 GHz alike, S21 is 0 dB and S11 is below the detection limit (0 in practice).
  The sweep field shows no upper limit. The upper limit of the H4 is set by its electrical
  design, the way it makes harmonics
- On the real instrument too, a small deviation from this ideal confirms that "the H4 works properly within its range"

If you widen the range to 3 GHz and sweep with `device: h4` left as it is, the fence itself
says in a notice that the sweep is out of range.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/vna/01-device-range-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50k-3G 101
title: Fig. 2 H4 up to 3 GHz — above 1.5 GHz is out of range
dut: series R 0
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 50k
  - 3G
notes:
  - band 1.5G 3G: out of the H4 range
expect:
  - match: 1.5 GHz
    why: a figure that shows the out-of-range part
```

</details>

- The figure is drawn, but the fence says **"the NanoVNA-H4 goes up to 1.5 GHz"**. On the real instrument too,
  nothing above 1.5 GHz can be measured (how it looks is checked in 9-1)
- This figure shows the out-of-range part on purpose, so `expect:` holds part of the notice text (`match`) and
  the reason (`why`). The notice does not disappear: it is shown with an "as expected" mark and the reason.
  If you switch to `device: v2` and the notice no longer appears, the fence asks you to delete the `expect:` that no longer matches
- To measure up to 3 GHz, switch to `device: v2`. With the V2 the same figure is drawn without a notice

## Values to check

| Upper end of the sweep | `device: H4` | `device: V2` | LiteVNA64 (real instrument) |
| --- | --- | --- | --- |
| up to 1.5 GHz | no notice | no notice | in range |
| 1.5 GHz – 3 GHz | **a notice appears** (out of range. Fig. 2 shows it as expected through `expect:`) | no notice | in range |
| 3 GHz – 4.4 GHz | a notice appears | no notice (Plus4 only) | in range |
| 4.4 GHz – 6.3 GHz | a notice appears | a notice appears | in range |

All 50 Essential exercises stay at 1.5 GHz or below, so you can work through them with the standard LiteVNA64 or with the H4 alone. Exercises that need a V2 carry
the mark `device: V2` (Intermediate GHz-band exercises, collected in Chapter 9). The LiteVNA64 measures those too.

## Verification with LTspice (not applicable)

This exercise compares the frequency ranges of the models, and has no circuit to calculate. The 1.5 GHz wall of the H4 (the si5351 harmonic method) is an instrument specification and cannot be an LTspice model.
Only the 0 Ω through of Fig. 1 and Fig. 2 was solved in `sim/01-device-range.cir` at 50 kHz, 100 MHz, 1.5 GHz and 3 GHz. At every frequency S21 is 0.00 dB and S11 is below the detection limit, which agrees with "the ideal is flat" in the figure.

## Sources

Original work. The frequency ranges of the models are the values in each maker's product page and user guide.

References: [NanoVNA V2 Official Site](https://nanorfe.com/nanovna-v2.html), [LiteVNA](https://www.zeenko.tech/litevna) (50 kHz–6.3 GHz of the LiteVNA64)
