---
book: nanovna
chapter: 5
id: 5-10
title: Measuring the characteristic impedance (from Zoc and Zsc)
tier: 100
source: 自作
board: —
device: H4
ja: ac6dc67293c441690a898f62970aba7a389af793
---

# 5-10 Measuring the characteristic impedance (from Zoc and Zsc)

When the printing on a coaxial cable has worn off and you cannot tell whether it is 50 Ω (ohm) or 75 Ω, you want to check on the spot.
Multiply **the Z measured with the far end open (Zoc)** by **the Z measured with the far end shorted (Zsc)** of the same cable
and take the square root: the length and the frequency cancel and only the **characteristic impedance Z₀**
remains. This exercise checks it with a 1 m cable of unknown type (actually 75 Ω).

## Equations checked in this experiment

The Z at the entrance of a line of length l is **Zoc = −jZ₀ cot βl (β is beta)** when the far end is open
and **Zsc = +jZ₀ tan βl** when it is shorted (the equations of 5-7). Multiplying them cancels cot and tan, and
**Z₀ = √(Zoc · Zsc)** remains (both are pure imaginary with opposite signs, so the product is a positive real number). Only near frequencies where the length is a multiple of λ/4 (λ is lambda)
(Zoc or Zsc is 0 or ∞) does the reading error grow, so avoid them.
The easiest frequency to read is the one where the length is **λ/8**: there
Zoc = −jZ₀ and Zsc = +jZ₀, so **the magnitude of the reactance is Z₀ itself**.
For 1 m and vf 0.66, λ/8 is at vf·c / (8 × 1 m) ≈ 24.73 MHz.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/10-z0-from-zoc-zsc.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Unknown 1 m cable with its far end open or shorted
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 3,2 6,2 75 l=$\mathrm{TL}_1$
  S1: switch 7,2 7,4
  G1: ground 2,3
  G2: ground 7,4
wires:
  - J1.1 -- 3,2
  - 6,2 -- 7,2
  - J1.2 -- 2,3
notes:
  - text 4.5,2.7 center: 1 m, Z0 unknown
```

</details>

- S1 stands for "leave the far end open (switch open) or short it (switch closed)". The real setup has no switch:
  plug nothing into the SMA at the far end (open) or plug in a short plug (short)
- The 75 Ω in the figure is the answer. The person measuring does not know it

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: it measures a coaxial cable with its far end open or shorted, so there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 1 MHz–60 MHz (λ/8 at 24.73 MHz near the middle) |
| Points | 119 (every 0.5 MHz) |
| Calibration | SOLT. Open / Short / Load at the end of the CH0 cable (before TL1 is plugged in) |
| Display | S11 reactance (X) and Smith |

The screen you should see (ideal model). First with the far end open.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/10-z0-from-zoc-zsc-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-60M 119
title: Fig. 2 Far end open (Zoc) — X −75 Ω at 24.73 MHz
dut:
  - line 75 1m vf 0.66
  - open
traces:
  - S11 x
  - S11 smith
markers:
  - 10M
  - 24.73M
```

</details>

Far end shorted. The sweep and markers are the same as in Fig. 2.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/10-z0-from-zoc-zsc-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-60M 119
title: Fig. 3 Far end shorted (Zsc) — X +75 Ω at 24.73 MHz
dut:
  - line 75 1m vf 0.66
  - short
traces:
  - S11 x
  - S11 smith
markers:
  - 10M
  - 24.73M
```

</details>

## Values to check

Calculated values (an ideal lossless line. R is 0 Ω).

| Marker | Frequency | Zoc (open) | Zsc (short) | √(Zoc·Zsc) |
| --- | --- | --- | --- | --- |
| 1 | 10 MHz | −j228.2 Ω | +j24.7 Ω | √(228.2 × 24.7) ≈ **75 Ω** (75.1 from rounding of the readings) |
| 2 | 24.73 MHz (λ/8) | −j75.0 Ω | +j75.0 Ω | **75.0 Ω** |

- At 10 MHz and at 24.73 MHz alike, **the two X values differ widely, yet the square root of their product is the same
  75 Ω**. You need to know neither the length nor the frequency
- A real cable has loss, so R does not become 0, and Zoc and Zsc are complex.
  Then multiply them as complex numbers, take the square root and read the real part (the imaginary part is small)

What this shows:

- **Even without printing, two measurements with the far end open and shorted give Z₀**.
  To tell 50 Ω from 75 Ω, one point is enough
- Read at a frequency away from multiples of λ/4. Near the point where X passes through 0 with the far end open
  (λ/4 = 49.47 MHz), Zoc is small and a slight misreading has a large effect
- This method also works on lines whose Z₀ is several hundred Ω, such as the parallel-wire line (5-12)

## Verification with LTspice

`sim/10-z0-from-zoc-zsc.cir` runs the `dut:` model of the figures through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 10 MHz | X | −228.2 Ω | −228.2 Ω | Agrees |
| Fig. 2 | 24.73 MHz | X | −75.0 Ω | −75.0 Ω | Agrees |
| Fig. 3 | 10 MHz | X | 24.7 Ω | 24.7 Ω | Agrees |
| Fig. 3 | 24.73 MHz | X | 75.0 Ω | 75.0 Ω | Agrees |

</details>

All 4 points agree with the figure readings.

## Sources

Original work.

See also: [Characteristic impedance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/特性インピーダンス), [Transmission line (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/伝送線路)
