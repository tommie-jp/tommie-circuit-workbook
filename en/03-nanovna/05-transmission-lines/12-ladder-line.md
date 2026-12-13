---
book: nanovna
chapter: 5
id: 5-12
title: Parallel two-wire line (ladder line)
tier: 100
source: 自作
board: —
device: H4
ja: 8d95b9cb061326c288b376a1a6c78ff11f73043a
---

# 5-12 Parallel two-wire line (ladder line)

Besides coax, the other kind of feed line is the **parallel two-wire line**: two wires laid side by side. One held by an
insulator with open windows looks like a ladder, so it is called **ladder line**.
The dielectric is mostly air, so **the loss is small and the velocity factor is high**, but the characteristic impedance
is large, several hundred Ω. Measure 1 m of commercial 450 Ω ladder line with the method of 5-10 (far end open and
shorted), and read Z₀ and the velocity factor.

## Equations checked in this experiment

- Z₀ = √(Zoc · Zsc) (5-10). At the frequency where the length is λ/8 (λ is lambda), |X| is Z₀ itself
- From the frequency where X passes through 0 with the end open (length λ/4), **vf = 4 · l · f / c**

Here Z₀ = 450 Ω and vf = 0.91 are **assumed** (values often seen in catalogs of commercial products;
they vary from about 0.88 to 0.95 between products). For 1 m, λ/8 is at 34.10 MHz and λ/4 at 68.20 MHz.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/12-ladder-line.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 1 m of 450 Ω ladder line on CH0, end open or shorted
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 3,2 6,2 450 l=$\mathrm{TL}_1$
  S1: switch 7,2 7,4
  G1: ground 2,3
  G2: ground 7,4
wires:
  - J1.1 -- 3,2
  - 6,2 -- 7,2
  - J1.2 -- 2,3
notes:
  - text 4.5,2.7 center: two-wire line, 1 m
```

</details>

- The GND in the figure is "one of the two wires". A parallel two-wire line has no outer shield, and the two wires are equal
  (balanced). Connect one wire to the center conductor of the CH0 SMA and the other to its outer conductor, each with a short
  wire of 1 cm or less (an SMA female to screw terminal adapter is handy)
- S1 stands for "leaving the far end open (switch open) or shorting it (switch closed)". To short it, just join the two ends
  with a short wire
- **Stretch the line straight and keep it at least 10 cm away from metal (desk legs, wiring inside the walls)**.
  A parallel two-wire line is easily affected by things around it

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: it measures the ladder line itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 1 MHz–100 MHz (with λ/8 and λ/4 inside) |
| Points | 199 (every 0.5 MHz) |
| Calibration | SOLT. Open / Short / Load at the end of the CH0 cable (just before the SMA to screw terminal adapter is plugged in) |
| Display | S11 reactance (X) and Smith |

The screen you should see (ideal model). First with the far end open.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/12-ladder-line-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-100M 199
title: Fig. 2 End open — X −450 Ω at λ/8, 0 at λ/4 (68.2 MHz)
dut:
  - line 450 1m vf 0.91
  - open
traces:
  - S11 x
  - S11 smith
markers:
  - 34.1M
  - 68.2M
```

</details>

With the far end shorted. When shorted, X jumps to infinity at λ/4 (68.2 MHz), the scale of the X frame widens to
thousands of Ω, and 450 Ω can no longer be read. So **the sweep is narrowed to around λ/8
(20–50 MHz)** (only the sweep and the number of markers differ from Fig. 2).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/12-ladder-line-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 20M-50M 61
title: Fig. 3 End shorted (20–50 MHz) — X +450 Ω at λ/8
dut:
  - line 450 1m vf 0.91
  - short
traces:
  - S11 x
  - S11 smith
markers:
  - 34.1M
```

</details>

## Values to check

Calculated values (an ideal lossless line).

| Marker | Frequency | X open | X shorted | What it shows |
| --- | --- | --- | --- | --- |
| 1 | 34.1 MHz (λ/8) | −450 Ω | +450 Ω | Z₀ = √(450 × 450) = **450 Ω** |
| 2 | 68.2 MHz (λ/4) | 0 Ω | very large (parallel resonance, outside the sweep of Fig. 3) | vf = 4 × 1 m × 68.2 MHz / c = **0.91** |

- On the Smith chart both go around the outer circle (no loss, so R = 0). But 450 Ω is 9 times
  50 Ω, so the λ/8 point (on the ±j9 circle) sits very close to the right edge and is hard to read.
  **Read the numbers from the X frame and the marker table**
- For the same 1 m, λ/4 of coax (vf 0.66, 5-7) is at 49.47 MHz, and of ladder line
  (vf 0.91) at 68.2 MHz. **The closer the dielectric is to air, the faster the wave travels, and the same length becomes
  electrically shorter**

What this shows:

- A parallel two-wire line follows the same equations as coax (Zoc and Zsc, the inversion at λ/4). Only the size of Z₀
  and vf differ
- Z₀ is large, so measured directly on the 50 Ω NanoVNA the reflection is large, and S21 or SWR make the
  characteristics hard to grasp. **Reading X with the end open and shorted suits it**
- On a real line, the instrument side is unbalanced (coax), so current flowing on the outside of the wires (common mode)
  can ride on it and shift the values. If the shift matters, put a 1:1 current balun
  (covered in 7-8) at the root

## Verification with LTspice

`sim/12-ladder-line.cir` runs the `dut:` model of the figures through an LTspice AC analysis (50 Ω source and 50 Ω termination. The default series resistance that LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 34.1 MHz | X | −450.0 Ω | −450.0 Ω | Agrees |
| Fig. 2 | 68.2 MHz | X | 0.0 Ω | −0.0288 Ω | Agrees |
| Fig. 3 | 34.1 MHz | X | 450.0 Ω | 450.0 Ω | Agrees |

</details>

All three points agree with the readings in the figures.

## Sources

Original work.

See also: [Ladder line (Wikipedia)](https://en.wikipedia.org/wiki/Ladder_line), [Feed line (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/フィーダー線)
