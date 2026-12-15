---
book: nanovna
chapter: 5
id: 5-15
title: Microstrip Z₀ and the permittivity of FR4
tier: 200
source: 自作
board: CB
device: V2
ja: 05e02f2be626c9b86bb74c0c6c210772dc6d72b6
---

# 5-15 Microstrip Z₀ and the permittivity of FR4

Leave a long narrow strip on the top of a double-sided copper-clad board (FR4) and make the whole back GND, and you have a **microstrip**
(9-3). That a width of 3.06 mm on 1.6 mm thickness gives 50 Ω comes from a calculation that **assumes** a relative permittivity of 4.4 for FR4;
real FR4 varies from about 4.0 to 4.8. Measure the **Z₀ of the line you made with the method of 5-10 (Zoc and Zsc)**, and from
the **resonant frequency** in the same measurement work back to the relative permittivity.

It is a copper-clad board because this exercise builds a transmission line whose Z₀ is set by the GND plane right under the line and the width of the line
(on perfboard the spacing between the line and GND is not defined. 9-3).

## Equations checked in this experiment

With Zoc the input Z of a line of length l with its end open, and Zsc with its end shorted (ignoring loss):

- Zoc = −j Z₀ cot βl, Zsc = j Z₀ tan βl (β (beta) is the phase constant, 2π f / (velocity factor × c), with π (pi))
- **Z₀ = √(Zoc × Zsc)** — independent of frequency (as in 5-10)
- At the frequency f₄ where the line is λ/4 (λ is lambda), Zoc becomes 0 (series resonance) and Zsc becomes ∞ (parallel resonance).
  **Effective relative permittivity ε<sub>eff</sub> (epsilon) = (c / (4 l f₄))²**

About half of the electric field of a microstrip passes through air, so ε<sub>eff</sub> is smaller than the relative permittivity ε<sub>r</sub> of the substrate.
ε<sub>r</sub> is worked back from ε<sub>eff</sub> with Hammerstad's equations (conversion table below).

| Substrate ε<sub>r</sub> | Z₀ (width 3.06 mm) | ε<sub>eff</sub> | Velocity factor | f₄ for 50 mm |
| --- | --- | --- | --- | --- |
| 4.0 | 52.2 Ω | 3.059 | 0.572 | 857 MHz |
| 4.2 | 51.1 Ω | 3.195 | 0.560 | 839 MHz |
| 4.4 | 50.1 Ω | 3.331 | 0.548 | **821 MHz** |
| 4.6 | 49.1 Ω | 3.467 | 0.537 | 805 MHz |
| 4.8 | 48.1 Ω | 3.603 | 0.527 | 790 MHz |

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/15-microstrip-z0-er.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 50 mm microstrip on CH0 (end open or shorted)
points:
  end: 7,2
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 4,2 end 50 l=$\mathrm{TL}_1$
  G1: ground 2,3
wires:
  - J1.1 -- 4,2
  - J1.2 -- 2,3
notes:
  - text 5.5,2.7 center: width 3.06 mm, 50 mm
  - text 7.2,2 left: open / short (copper tape)
```

</details>

- TL1 is the line on the board of Fig. 2. Measure the end (end) first open, then join it to the GND on the back with copper tape and measure it shorted
- When open, check says the end of TL1 is "connected to nothing". **Measuring it open is intended**

## Wiring diagram

Cut 50 mm × 30 mm from a 5×7 cm double-sided board and build it.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/copper/15-microstrip-z0-er.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 50x30mm
  ground: back
title: Fig. 2 50 mm microstrip (end at the right edge)
f: 821M
copper:
  L1: line 0,15 50,15 3.06mm
parts:
  J1: sma left 15 CH0
notes:
  - text 25,24: short with copper tape to back GND
```

</details>

| What | Dimensions and placement |
| --- | --- |
| Board | Double-sided FR4, 1.6 mm thick, 50 mm × 30 mm. The back is solid copper (GND) |
| Line | 3.06 mm wide in the middle of the top, 50 mm from the left edge to the right edge. Peel off all the top copper except the line (the background color in the figure) |
| Edge-mount SMA (J1) | Left edge. Solder the center pin to the end of the line and the shell pins to the back copper at the edge of the board |
| Short | Wrap copper tape about 5 mm wide round the right edge and solder the end of the line to the back copper (going down through a via adds the via's inductance. 5-21) |

- After cutting with a craft knife, **measure the width of the line with calipers and write it down**. If the width is 0.2 mm narrower, Z₀ rises by about 2 Ω (Hammerstad's equations, rough guide)
- Only the VNA output (0 dBm or less) flows

## Sweep settings

The instrument is the VNA. The figures in this exercise are drawn for the NanoVNA V2 (a historical model); the standard LiteVNA64 measures with the same procedure (the H4 reaches f₄ too, but seeing the next 3λ/4 at 2.46 GHz needs the V2). The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 100 MHz–1.5 GHz |
| Points | 281 (5 MHz steps) |
| Calibration | SOL (1 port), at the end of the CH0 cable, where the board's SMA is plugged in. The length inside the board's SMA is outside the calibration (an error of a few mm) |
| Display | S11 reactance X (the X of R + jX) |

End **open** (the screen you should see, ideal model. Edge effects are ignored).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/15-microstrip-z0-er-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 100M-1.5G 281
title: Fig. 3 Open — X −52.1 Ω at 400 MHz, X 0 at 821 MHz (λ/4)
dut:
  - line 50 50mm vf 0.548
  - open
traces:
  - S11 x
markers:
  - 400M
  - 821M
```

</details>

End **shorted** (sweep and markers as in Fig. 3).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/15-microstrip-z0-er-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 100M-1.5G 281
title: Fig. 4 Short — X +48.0 Ω at 400 MHz, ±∞ at 821 MHz
dut:
  - line 50 50mm vf 0.548
  - short
traces:
  - S11 x
markers:
  - 400M
  - 821M
```

</details>

## Values to check

Calculated values (assuming ε<sub>r</sub> = 4.4, ignoring loss and edge effects).

| Where to read | Open (Fig. 3) | Short (Fig. 4) | What you get |
| --- | --- | --- | --- |
| X at 400 MHz | −52.08 Ω | +48.00 Ω | Z₀ = √(52.08 × 48.00) = **50.0 Ω** |
| Frequency f₄ where X becomes 0 or ±∞ | 821 MHz (crosses 0) | 821 MHz (jumps. Reading 60.6 kΩ) | ε<sub>eff</sub> = (c / (4 × 0.05 × f₄))² = **3.33** → from the table ε<sub>r</sub> ≈ 4.4 |

- 400 MHz is read because the line is about λ/8 there (βl = 43.8°), Zoc and Zsc are both near 50 Ω, and reading errors are small.
  Reading near resonance (where X is near 0 or ∞) makes the error of the product large
- **Read f₄ on the shorted line**. The electric field spills out past the open end, and the line looks about 0.6 mm longer (an estimate from
  Hammerstad's open-end equation). The open f₄ drops to about 811 MHz, and reading it as it is overestimates ε<sub>eff</sub> by 2.5 %
- If the measured f₄ is 805 MHz, ε<sub>r</sub> ≈ 4.6; if 839 MHz, 4.2 (table). The row of the table also gives Z₀ for that case,
  which you can compare with the reading of √(Zoc Zsc). **If the two readings point to the same row, the measurement is right**
- The ε<sub>r</sub> of FR4 drops a little with frequency (the value at 1 MHz is larger than at 1 GHz). Check at which frequency the maker's value is given.
  Measuring two lines that differ only in length and taking the phase difference cancels the share of the SMA at both ends by subtraction

## Verification with LTspice

`sim/15-microstrip-z0-er.cir` runs the `dut:` model of the figures through an LTspice AC analysis (50 Ω source, end open with 1 GΩ or shorted with 1 µΩ). This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (open) | 400 MHz | X | −52.08 Ω | 52.09 Ω (magnitude) | Agrees |
| Fig. 4 (short) | 400 MHz | X | +48.00 Ω | 47.99 Ω | Agrees |
| Fig. 3 | — | Frequency where X crosses 0 | 821 MHz | 821.45 MHz | Agrees |

</details>

im() in .meas returns the value without its sign, so the open X is compared by magnitude (the sign is negative from Zoc = −j Z₀ cot βl).
√(52.09 × 47.99) = 50.0 Ω also agrees. The Z₀ and ε<sub>eff</sub> of the table and the 0.6 mm edge extension are arithmetic, solving Hammerstad's equations in Python.

## Sources

Original work. The Z₀ and effective relative permittivity of the [microstrip (Wikipedia)](https://en.wikipedia.org/wiki/Microstrip) are calculated with Hammerstad's approximations.

See also: [FR-4 (Wikipedia)](https://en.wikipedia.org/wiki/FR-4)
