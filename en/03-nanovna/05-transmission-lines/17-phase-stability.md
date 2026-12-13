---
book: nanovna
chapter: 5
id: 5-17
title: Phase stability of semi-rigid and flexible cables
tier: 200
source: 自作
board: —
device: V2
ja: 351235e83bfa56ccca9d9d3e924ea94d4aada23f
---

# 5-17 Phase stability of semi-rigid and flexible cables

In a GHz measurement, moving a cable after calibration **moves the phase of S21**. When a flexible cable is
bent, the center conductor and the braid shift a little against each other and the dielectric is pressed, so the
electrical length (the time the signal takes to pass) changes slightly. A **semi-rigid** cable (a cable whose outer
conductor is a copper tube) keeps its shape, and its electrical length hardly changes when it is moved. This exercise
compares two cables of the same 30 cm at 2.4 GHz.

| Cable | Outer conductor | Dielectric | Shape |
| --- | --- | --- | --- |
| RG-316 (flexible) | braid | PTFE (velocity factor around 0.70) | bends freely |
| Semi-rigid (outer diameter about 3.6 mm, sold as UT-141) | copper tube | PTFE (the same) | bent only once, with a tool. Once bent, it keeps the shape |

## Equations checked in this experiment

The same as 5-11. For length l and velocity factor vf, the transit time is τ (tau) = l / (vf × c), and the phase lag is
φ (phi) = 360° × f × τ. When the electrical length grows by a fraction k, the phase lags by an extra **Δφ (delta phi) = 360° × f × τ × k**.

Here the following are **assumptions** (rough guides. They differ widely with the cable and the way it is bent, and measuring that is this exercise):

- 30 cm, vf 0.70 → τ = 1.430 ns. At 2.4 GHz, φ = 1235.1° (3 turns and 155.1°)
- Winding RG-316 once around a tube 3 cm in diameter makes the electrical length **0.1 % longer** (k = 0.001) → Δφ = **1.24°**
- For the semi-rigid cable, moving the CH0 or CH1 side while it stays connected changes it by **0.01 % or less** (k ≤ 0.0001) → Δφ ≤ **0.12°**

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/17-phase-stability.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 30 cm cable, CH0 to CH1 (RG-316 or semi-rigid)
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
  - text 5.5,2.7 center: 30 cm, SMA on both ends
```

</details>

- Plug TL1 **straight into** the SMA of CH0 and CH1, **with no adapter in between** (loop it into a U). Tape the CH0 and CH1
  cables used for calibration (if you use them) to the desk, and move only TL1

## Sweep settings

The instrument is the VNA. The figures in this exercise are drawn for the NanoVNA V2 (a historical model); the standard LiteVNA64 measures with the same procedure (2.4 GHz is outside the range of the H4). The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: a commercial cable is plugged into CH0 and CH1 and moved, and there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 2.395 GHz–2.405 GHz (10 MHz centered on 2.4 GHz) |
| Points | 101 |
| Calibration | SOLT, at the place where TL1 plugs in (the SMA of CH0 and CH1) |
| Display | S21 phase (1°/div, center −156°). Averaging 4–8 times (rough guide) |

Procedure: (1) lay TL1 in a U and read the phase at 2.4 GHz → (2) move TL1 (wind RG-316 once around a tube 3 cm
in diameter; for the semi-rigid cable, hold the CH1 side and push it without twisting) → (3) read the phase →
(4) put it back in the original shape and read again. The difference between (1) and (4) is the **repeatability** on return.

The screen you should see when the cable is straight (in a U) (ideal model, loss ignored).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/17-phase-stability-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2.395G-2.405G 101
title: Fig. 2 30 cm laid in a U — phase −155.14° at 2.4 GHz
dut:
  - line 50 30cm vf 0.70
traces:
  - S21 phase 1deg at -156deg
markers:
  - 2.4G
```

</details>

RG-316 wound around the tube (assuming the electrical length grew by 0.1 %). Sweep, scale and marker are the same as Fig. 2.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/17-phase-stability-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2.395G-2.405G 101
title: Fig. 3 RG-316 on a tube — phase lags 1.24° more
dut:
  - line 50 30cm vf 0.6993
traces:
  - S21 phase 1deg at -156deg
markers:
  - 2.4G
```

</details>

## Values to check

Calculated values (from the assumptions above).

| Item | In a U (Fig. 2) | RG-316 wound (Fig. 3) | Semi-rigid pushed |
| --- | --- | --- | --- |
| Phase at 2.4 GHz | −155.14° | −156.38° | within 0.12° of −155.14° |
| Difference | — | **−1.24°** | 0.12° or less |

- Over the 10 MHz sweep the phase slopes by 5.1° (0.51°/MHz, τ = 1.43 ns). The line of Fig. 3 is the line of Fig. 2
  **shifted straight down by 1.24°**. At twice the frequency the difference doubles too: 3.1° on a 6 GHz LiteVNA64
- The jitter of the S21 phase on the V2 is about 0.1–0.2° with averaging (rough guide). **The change of the semi-rigid cable is buried in this jitter,
  and the change of RG-316 reads clearly**. Fix the jitter of the reading beforehand as the spread of 3 measurements made without touching TL1
- On return (step 4), RG-316 may not come back to its original phase (the braid does not return to its original position).
  This failure to return is a reason to calibrate again
- The change in amplitude (S21 Log Mag) is about 0.01 dB; the phase is far more sensitive (as with temperature in 5-11)

What this shows:

- In measurements that match phase (feeding two antennas, matching the electrical length of cables, a resonance read by phase as in
  5-15, and so on), **do not move the cable beyond the calibration plane**, or use a cable that keeps its shape
- The **calibration cables** that stay on the instrument are worth making phase-stable ones (semi-rigid, or a
  test cable sold as phase-stable). If you use flexible RG-316, tape it down and do not move it
- Phase moving with bending continues in 5-18 (what bending changes). Temperature is 5-11

## Verification with LTspice

`sim/17-phase-stability.cir` runs the `dut:` model of the figures through an LTspice AC analysis (50 Ω (ohm) source and 50 Ω termination, lossless T element). This compares ideal models with each other, not measurements.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 (vf 0.70) | 2.4 GHz | S21 phase | −155.14° | 155.14° (magnitude) | Agrees |
| Fig. 3 (vf 0.6993) | 2.4 GHz | S21 phase | −156.38° | 156.38° (magnitude) | Agrees |
| Fig. 2 | 2.4 GHz | \|S21\| | 0.00 dB | 1.000 (0.00 dB) | Agrees |

</details>

ph() in .meas returns the value without its sign, so the magnitudes were compared (the sign is negative, as it is a lag). The difference of 1.24° and
the 0.12° of the semi-rigid cable (k = 0.0001) are arithmetic from the Δφ equation.

## Sources

Original work.

See also: [Semi-rigid coaxial cable (Wikipedia)](https://en.wikipedia.org/wiki/Semi-rigid_coaxial_cable), [Electrical length (Wikipedia)](https://en.wikipedia.org/wiki/Electrical_length)
