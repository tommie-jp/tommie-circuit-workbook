---
book: nanovna
chapter: 5
id: 5-13
title: Cable loss at GHz (2.4 GHz)
tier: 200
source: 自作
board: —
device: V2
ja: 8ceae1d14fcf19c98d14f1539a5dd71f30ff7ddf
---

# 5-13 Cable loss at GHz (2.4 GHz)

In 5-3 the loss of 1 m of coaxial cable (RG-58 class) was looked at up to 430 MHz. Here the same 1 m is
swept **up to 3 GHz**, and you read how much it drops at 2.4 GHz, the band of wireless LAN (Wi-Fi, Bluetooth).
The H4 stops at 1.5 GHz, so the V2 measures it. For comparison, the thin RG-174 (often used for SMA pigtails)
is measured at the same length.

At GHz the make-up of the loss changes. The skin-effect loss of the conductors grows with the square root of the frequency,
but the dielectric loss grows **in proportion to the frequency**, so the higher you go, the larger the dielectric's share.

## Equations checked in this experiment

The attenuation per meter α (alpha, dB/m) is the sum of the conductor loss α<sub>c</sub> and the dielectric loss α<sub>d</sub>.

- α<sub>c</sub> = 8.686 × R<sub>s</sub> / (2η) × (1/a + 1/b) / ln(b/a), with η (eta). R<sub>s</sub> = √(π f µ₀ / σ), with π (pi) and σ (sigma) (µ₀ (mu) is the permeability of vacuum, σ the conductivity of copper),
  η = 376.7 Ω / √ε<sub>r</sub> (epsilon. ε<sub>r</sub> is the relative permittivity of the dielectric). a is the radius of the center conductor, b the inner radius of the outer conductor
- α<sub>d</sub> = 8.686 × π f √ε<sub>r</sub> tan δ / c, with δ (delta)

The dimensions are the same as in 5-3 (RG-58: a = 0.405 mm, b = 1.43 mm, ε<sub>r</sub> = 2.30, tan δ = 2 × 10⁻⁴ assumed).
For RG-174 the outer diameter of the dielectric is assumed to be 1.52 mm (b = 0.76 mm), and the calculation uses the center conductor that gives 50 Ω (a = 0.215 mm).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/13-cable-loss-ghz.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 1 m of cable between CH0 and CH1 (RG-58 or RG-174)
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 4,2 7,2 50 l=$\mathrm{TL}_1$
  J2: sma 9,2 CH1
  G1: ground 2,3
  G2: ground 9,3
wires:
  - J1.1 -- 4,2
  - 7,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 9,3
notes:
  - text 5.5,2.7 center: 1 m, SMA at both ends
```

</details>

- TL1 is a cable with SMA plugs at both ends. **Do not measure a BNC cable with adapters added**
  (a single adapter adds reflection and loss at 2.4 GHz that cannot be separated from the cable's loss. 5-9, 5-19)

## Sweep settings

The instrument is the VNA. The figures in this exercise are drawn for the NanoVNA V2 (a historical model); the standard LiteVNA64 measures with the same procedure (2.4 GHz is outside the range of the H4). The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: it measures the cable itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 50 MHz–3 GHz |
| Points | 301 |
| Calibration | SOLT, at the ends of the cables coming from CH0 and CH1 (where TL1 is plugged in). Thru with an SMA barrel (J-J) |
| Display | S21 Log Mag (0.2 dB/div). Averaging 4–8 times (rough guide) |

The ideal `line` model has no loss, so the screen you should see (ideal) **stays on the 0 dB top edge**.
The circles are the RG-58 loss calculated with the equations above; a measurement sinks to around these circles (a real cable 1.5–2 times lower).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/13-cable-loss-ghz.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50M-3G 301
title: Fig. 2 S21 of 1 m, ideal 0 dB, circles are RG-58 loss
dut:
  - line 50 1m vf 0.66
traces:
  - S21 logmag 0.2dB
markers:
  - 900M
  - 1.5G
  - 2.4G
notes:
  - mark 900M -0.36dB
  - mark 1.5G -0.48dB
  - mark 2.4G -0.62dB
```

</details>

## Values to check

Values calculated from the equations above (per meter, not measured). The marker readings are from the ideal model, so all three are 0.00 dB.

| Frequency | RG-58 α<sub>c</sub> | RG-58 α<sub>d</sub> | RG-58 total | RG-174 total |
| --- | --- | --- | --- | --- |
| 900 MHz | 0.34 dB | 0.03 dB | **0.36 dB** | 0.66 dB |
| 1.5 GHz | 0.44 dB | 0.04 dB | **0.48 dB** | 0.86 dB |
| 2.4 GHz | 0.55 dB | 0.07 dB | **0.62 dB** | 1.11 dB |

- From 430 MHz in 5-3 (0.25 dB) to 2.4 GHz (5.6 times the frequency), the conductor loss grows √5.6 = 2.4 times.
  The dielectric loss grows 5.6 times, from 0.01 dB to 0.07 dB, and at 2.4 GHz it is more than a tenth of the total
- A real RG-58, with a stranded center conductor and a braided outer conductor, comes out **1.5–2 times** this estimate (rough guide).
  If you read about 1 dB per meter at 2.4 GHz, it roughly agrees
- RG-174 is about half the outer diameter, and its loss is **nearly twice** as large. α<sub>c</sub> is roughly proportional to 1/b, so
  the thinner the cable, the more it loses at GHz. 2 dB for 1 m of RG-174 at 2.4 GHz is four tenths of the transmitted power
- A 5 m run to the antenna loses 3–5 dB at 2.4 GHz even with RG-58 (rough guide). That is why **feed lines at GHz are short and thick**,
  and why you choose low-loss cable with a foamed dielectric

Notes on measuring:

- You are reading a small drop of about 0.5 dB, so **the loss of the barrel used for the Thru calibration** and the ripple from the
  reflections of the SMA at the ends (about ±0.05 dB, rough guide) matter. Read the middle between the peaks and valleys of the ripple
- Lower the S21 noise of the V2 by averaging (9-9). Look at the points around the frequency you read, and write down the spread as well
- Moving a cable shifts its phase and amplitude slightly (5-17, 5-18). After calibration, do not move the cables on the CH0 and CH1 side

## Verification with LTspice

`sim/13-cable-loss-ghz.cir` checks two things. This compares ideal models with each other; it is not a measurement.

1. S21 of the `dut:` of Fig. 2 (a lossless T element, 50 Ω source and 50 Ω termination)
2. A line with loss (LTspice LTRA). The R per meter is set from α<sub>c</sub> + α<sub>d</sub> (Np/m) of the equations above with
   R = 2 Z₀ (α<sub>c</sub> + α<sub>d</sub>). LTRA cannot have G, so the dielectric loss is also moved into R
   (when the loss is small, the attenuation is the same). R changes with frequency, so one line is placed for each frequency

<details><summary>Results table</summary>

| Figure or model | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 (lossless) | 900 MHz | S21 | 0.00 dB | 0.00 dB | Agrees |
| Fig. 2 | 2.4 GHz | S21 | 0.00 dB | 0.00 dB | Agrees |
| LTRA (RG-58) | 900 MHz | S21 | −0.36 dB | −0.36 dB | Agrees |
| LTRA (RG-58) | 1.5 GHz | S21 | −0.48 dB | −0.48 dB | Agrees |
| LTRA (RG-58) | 2.4 GHz | S21 | −0.62 dB | −0.62 dB | Agrees |

</details>

.meas gives \|S21\| as a linear value (0.959, 0.946, 0.931), so it was converted to dB with 20 log₁₀. Replacing the α of the equations with the R of a line gives the same attenuation.

## Sources

Original work. The attenuation estimate is calculated with the equations for the skin effect and the dielectric loss tangent.

See also: [Skin effect (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/表皮効果), [Dielectric loss (Wikipedia)](https://en.wikipedia.org/wiki/Dielectric_loss)
