---
book: nanovna
chapter: 4
id: 4-24
title: A cable as a component — capacitance / m and inductance / m
tier: 200
source: 自作
board: —
device: H4
ja: 81833d445e1373e439ea0e75269c8fc811b299a3
---

# 4-24 A cable as a component — capacitance / m and inductance / m

Chapter 5 measures coaxial cable as a **transmission line**. Here the same cable is seen as **a component, when it is much shorter than the wavelength**.
A coax of length l looks like a **capacitor** between the center conductor and the shield (C = C′·l) when its end is open, and like a
one-turn **coil** formed by the center conductor and the shield (L = L′·l) when its end is shorted. Knowing C′ (capacitance per meter) and L′ (inductance per meter) gives

- characteristic impedance Z₀ = √(L′ / C′)
- propagation speed v = 1 / √(L′C′), velocity factor vf = v / c

This exercise checks how the datasheet entry "capacitance 100 pF/m" is tied to Z₀ and vf.

The model used in this exercise is 1 m of lossless 50 Ω coax with vf 0.66 (the `3D-2V` or RG-58 kind).

| Quantity | Equation | Value (calculated value) |
| --- | --- | --- |
| C′ | 1 / (Z₀ · vf · c) | 101.1 pF/m |
| L′ | Z₀ / (vf · c) | 252.7 nH/m |
| Frequency where the cable is λ/4 (λ, lambda) | vf · c / (4 l) | 49.47 MHz |

This exercise looks at S parameters, so it has no AD3 figure and no oscilloscope figure (the figures are VNA screens).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/24-cable-lc-per-meter.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 1 m cable, end open or shorted, Z measured from CH0
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 3,2 6,2 50 l=$\mathrm{TL}_1$
  S1: switch 7,2 7,4
  G1: ground 2,3
  G2: ground 7,4
wires:
  - J1.1 -- 3,2
  - 6,2 -- 7,2
  - J1.2 -- 2,3
notes:
  - text 4.5,2.7 center: 1 m, vf 0.66
```

</details>

- S1 stands for "the end is open (switch open) or shorted (switch closed)" (drawn as in 5-10). No real switch is used:
  leave the SMA at the end empty (open) or plug in the Short of the calibration kit (shorted)
- Use a ready-made 1 m cable with SMA (male) at both ends, connected directly to the end of the CH0 cable (the calibrated plane)

This exercise has no wiring diagram — the cable connects directly to CH0, and there is no circuit to put on a board.

## Parts

| Part | Value | Reason, caution |
| --- | --- | --- |
| TL1 | 1 m of 50 Ω coax (the `3D-2V` or RG-58 kind, SMA at both ends) | measure the length from connector tip to connector tip with a tape measure. vf 0.66 is a rough guide for solid PE |
| Short | the Short of the calibration kit | for open, plug in nothing |

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures it with the same procedure.

| Item | Value |
| --- | --- |
| Range | 2 MHz–22 MHz |
| Points | 201 (every 0.1 MHz) |
| Calibration | SOLT. Open / Short / Load at the end of the CH0 cable (just before TL1 plugs in) |
| Display | \|Z\| of S11 (logarithmic scale) and Smith. Read the sign of X (− for open, + for shorted) from the Smith reading |

Read at **5 MHz**. That is 1/10 of λ/4 (49.47 MHz), where the cable still looks like a "component".
Lower than that, the \|X\| of the open end exceeds 1 kΩ (1.6 kΩ at 1 MHz) and the X of the shorted end drops below 2 Ω,
and both become hard to read with a reflection measurement. 20 MHz is the point where you watch the "component" view start to break down.

End open — the screen you should see.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/24-cable-lc-per-meter-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 2M-22M 201
title: Fig. 2 End open — X = −312 Ω at 5 MHz (101.9 pF)
dut:
  - line 50 1m vf 0.66
  - open
traces:
  - S11 z
  - S11 smith
markers:
  - 5M
  - 20M
```

</details>

End shorted — the sweep and markers are the same as Fig. 2.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/24-cable-lc-per-meter-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 2M-22M 201
title: Fig. 3 End shorted — X = +8.0 Ω at 5 MHz (255 nH)
dut:
  - line 50 1m vf 0.66
  - short
traces:
  - S11 z
  - S11 smith
markers:
  - 5M
  - 20M
```

</details>

## Values to check

Calculated values (an ideal lossless line, R is 0 Ω). From the readings, take C = −1 / (2πf X) (π, pi) and L = X / (2πf).

| Frequency | X, open | Apparent C | X, shorted | Apparent L | √(L/C) | vf from 1/√(LC) |
| --- | --- | --- | --- | --- | --- | --- |
| 5 MHz | −312.3 Ω | 101.9 pF | +8.0 Ω | 254.9 nH | 50.0 Ω | 0.654 |
| 20 MHz | −67.8 Ω | 117.3 pF | +36.8 Ω | 293.2 nH | 50.0 Ω | 0.569 |

The 5 MHz readings give C′ = 101.9 pF/m and L′ = 254.9 nH/m per meter. They come out **0.8% larger** than the model values (101.1 pF/m, 252.7 nH/m).
This is not a measurement error. It is the difference from replacing the short-line equation Zoc = −jZ₀ cot βl (β, beta, βl = 2πl/λ) with the component
equation 1/(jωC) (ω, omega): the apparent C is C′l × tan(βl)/βl ≈ C′l × (1 + (βl)²/3).

What it shows:

- **A short cable is a capacitor when open and a coil when shorted.** Connecting 1 m of coax to an instrument input
  loads it with 100 pF by itself (this is why bringing out a high-resistance circuit over coax cuts its frequency response)
- **√(L/C) is 50.0 Ω at every frequency.** It is the same equation as √(Zoc·Zsc) in 5-10, and the errors (tan and cot) cancel in the division.
  If you want only Z₀, any frequency will do
- **The speed (vf), on the other hand, breaks down with frequency.** 0.654 at 5 MHz (−1% from the model's 0.66), 0.569 at 20 MHz (−14%).
  The cable can be treated as a "component" to within 1% up to a length of about 1/40 of λ
  (at 5 MHz, λ = 39.6 m, and 1 m is 1/40 of that). To measure vf properly, read it at the λ/4 dip of 5-2
- The capacitance entry of a datasheet (around 100 pF/m for `3D-2V`) is not independent of Z₀ and vf.
  C′ = 1 / (Z₀ · vf · c): 101 pF/m for 50 Ω and vf 0.66, and 83 pF/m for 50 Ω with foamed PE (vf around 0.8)
- A real coax has loss, so the R of the shorted end does not reach 0 Ω (on the order of 0.1 Ω for 1 m at 5 MHz, rough guide).
  Reading X alone gives C and L

## Verification with LTspice

`sim/24-cable-lc-per-meter.cir` runs the `dut:` model of each figure through an LTspice AC analysis (a lossless T element of 50 Ω with 5.054 ns delay,
CH0 driven from a 50 Ω source. Z seen from CH0 = 50·V(n0) / (Vs − V(n0))). This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 5 MHz | R / \|X\| | 0.0 Ω / 312.3 Ω (Smith reading) | 0.0 Ω / 312.26 Ω | Agrees |
| Fig. 2 | 20 MHz | R / \|X\| | 0.0 Ω / 67.8 Ω | 0.0 Ω / 67.85 Ω | Agrees |
| Fig. 3 | 5 MHz | R / \|X\| | 0.0 Ω / 8.0 Ω | 0.0 Ω / 8.006 Ω | Agrees |
| Fig. 3 | 20 MHz | R / \|X\| | 0.0 Ω / 36.8 Ω | 0.0 Ω / 36.85 Ω | Agrees |

</details>

All 4 points agree with the figure readings. The LTspice .meas output does not show the sign of X, so the magnitudes were compared
(the sign is − for open and + for shorted, as in the figure readings and the equations).

## Sources

Original work.

See also: [Coaxial cable (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/同軸ケーブル), [Telegrapher's equations (Wikipedia)](https://en.wikipedia.org/wiki/Telegrapher%27s_equations)
