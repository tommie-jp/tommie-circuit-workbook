---
book: nanovna
chapter: 11
id: 11-15
title: Measuring the self-resonance of a loop antenna with the NanoVNA — four ways to read S11 and S21
tier: 300
source: 自作
board: —
device: SA
ja: 15c4025e831fed03749ff758dff9a6edf550abcc
---

# 11-15 Measuring the self-resonance of a loop antenna with the NanoVNA — four ways to read S11 and S21

11-14 received very-low-power radio in the medium-wave band with a small loop of a few turns and estimated the field strength with the tinySA.
Unless the self-resonance of that loop is placed well above the band, the reading rises (Part 1 of 11-14).
In this exercise the self-resonance of the loop you made is measured with the NanoVNA. The example is the 6-turn loop of Fig. 3 of 11-14.

What is measured is the loop (antenna) itself, and there is no circuit to put on a breadboard, so there is no wiring diagram.
It is an exercise that looks at S-parameters, so it does not use AD3 or oscilloscope figures (they are vna figures).

## How to measure

The stray capacitance of 20 pF assumed in 11-14 is a rough guide; the real stray capacitance changes with how the loop is wound and how the wire is run. Measure the self-resonance of the loop you made
with S11 (one port) of the NanoVNA before using it.

1. Set the sweep to 100 kHz–30 MHz, and calibrate Open, Short and Load at the SMA port the loop connects to (the end of the adapter)
2. Connect both ends of the loop to that port with wires as short as possible. Use the same wires and the same routing as when connecting to the tinySA
3. Set the display to the Smith chart and the reactance X (or |Z|)

| Where to read | How it looks | What it gives |
| --- | --- | --- |
| Low frequencies (below the medium-wave band) | X is positive and grows roughly in proportion to frequency | L = X / (2πf) (π (pi)) |
| Self-resonance f<sub>SRF</sub> | \|Z\| peaks, and the sign of X changes from + to −. On the Smith chart it crosses the real axis near the right end | f<sub>SRF</sub> |
| From the two above | — | Stray capacitance C<sub>s</sub> = 1 / ((2π f<sub>SRF</sub>)² L) |

At the self-resonance the impedance is high and |Γ| (Γ (gamma)) is almost 1, so the value of |Z| itself is coarse.
It is good enough for reading the frequency. The loop is also an antenna, so while measuring it may pick up a nearby broadcast station
and the trace may wobble. Increase averaging, or measure at a time with less wobble.

Calculating the 6-turn loop (Fig. 3 of 11-14) with a model of 20 pF stray capacitance (an assumption) and 2 Ω winding resistance (rough guide),
the screen of the NanoVNA looks like Fig. 1 (calculated values).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/vna/15-loop-self-resonance-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100k-10M 401
title: Fig. 1 6-turn loop, L from X at 500 kHz, SRF 5.03 MHz
dut:
  - series L 50u esr 2 cp 20p
  - short
traces:
  - S11 smith
  - S11 x
markers:
  - 500k
  - 5.03M
```

</details>

| Reading (Fig. 1, calculated value) | Value | What it gives |
| --- | --- | --- |
| Marker 1: X at 500 kHz | +j158.6 Ω | L = 158.6 / (2π × 500 kHz) ≈ 50.5 µH |
| Marker 2: where X changes sign | about 5.03 MHz | f<sub>SRF</sub> |
| From the two above | — | C<sub>s</sub> = 1 / ((2π × 5.03 MHz)² × 50.5 µH) ≈ 19.8 pF (back to the assumed 20 pF) |

Read L well below f<sub>SRF</sub>. Read at 1 MHz, X is 327 Ω and L comes out 4 % large at 52 µH
(raised by C<sub>s</sub>). Near f<sub>SRF</sub> X goes beyond the ±10 kΩ frame and is cut off, but
all you read is the frequency where the sign changes.

**How to read the Smith chart.** The Smith chart draws z, the impedance Z divided by 50 Ω, inside a circle.
The left end is a short (z = 0), the center is 50 Ω, the right end is an open (z = ∞), the upper half is inductive (X > 0) and the lower half capacitive (X < 0).
The closer to the outer edge, the smaller the loss (reflection close to 1). Read the trace of Fig. 1 as follows.

| Frequency | Where the trace is | Meaning |
| --- | --- | --- |
| 100 kHz (start) | Upper half, toward the left, near the outer edge. z ≈ 0.04 + j0.63 (calculated value) | Almost a pure coil. The 2 Ω resistance is small compared with 50 Ω |
| 100 kHz → 5 MHz | Moves clockwise along the outer edge from the top to the right | X grows with frequency, and z approaches ∞ |
| Marker 1 (500 kHz) | Upper half, between j2 and j5. z ≈ 0.04 + j3.17 | X = +158.6 Ω. Read L here |
| Marker 2 (5.03 MHz) | Right next to the open point (∞) at the right end | Self-resonance. A parallel resonance of L and the stray capacitance, where Z becomes very large |
| 5 MHz → 10 MHz | Goes past the right end into the lower half and moves along the outer edge | Capacitive above the self-resonance. The loop no longer works as a coil |

- **The trace does not leave the outer edge** because the winding resistance (2 Ω) is small. If the trace of a real loop moves inward,
  the loss is large (Q is low). Use thicker wire, or move it away from nearby metal
- **Where the trace passes ∞ at the right end is the self-resonance**. It is the same frequency as where the sign changes on the graph of the reactance X.
  The X graph goes out of the frame near the resonance, but on the Smith chart even infinity fits into one point at the right end, so
  the behavior before and after the resonance can be seen on one chart
- In the medium-wave band (0.53–1.6 MHz) the trace is near the outer edge of the upper half (j3.4 at 531 kHz, j6.5 at 1 MHz, j11 at 1.6 MHz. Calculated values).
  The closer this is to the right end, the closer the self-resonance is to the band, and the more the reading has risen

## Reading with the phase of S11

When the Smith chart or X is hard to display, read with the phase (PHASE) of S11. Set the display to `PHASE` of `S11`, and
the phase crosses 0° at the self-resonant frequency (Fig. 2, calculated values).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/vna/15-loop-self-resonance-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 300k-10M 401
title: Fig. 2 S11 phase crosses 0° at 5.03 MHz (the open point)
dut:
  - series L 50u esr 2 cp 20p
  - short
traces:
  - S11 phase
markers:
  - 1M
  - 5.03M
```

</details>

| Reading (Fig. 2, calculated value) | Value | Meaning |
| --- | --- | --- |
| Marker 1: phase at 1 MHz | 17.38° | Positive. Working as a coil (upper half) |
| Marker 2: where the phase crosses 0° | 5.030 MHz | f<sub>SRF</sub>. The same as the right end of the Smith chart (the open point) |

- **Phase 0° is the open point.** The phase of the reflection coefficient is ±180° for a short and 0° for an open.
  A coil goes, with frequency, from the short side (near +180°) around the upper half toward the open (0°), and
  past the self-resonance it goes around into the lower half (negative phase). The frequency where it crosses 0° is f<sub>SRF</sub>
- **LOGMAG (|S11| in dB) is not suited to this use.** A low-loss loop reflects almost everything, both at low frequencies close to a short
  and at the self-resonance close to an open. |S11| is −0.017 dB at 1 MHz and −0.0007 dB at 5.03 MHz (calculated values), and
  on a 10 dB/division frame both stick to 0 dB at the top, so no sign of the self-resonance is visible. Look at the phase, not the size
- **The slope near 0° is gentle** (it moves only about 6° from 3 to 7 MHz, calculated value). A wobble of just 0.1° in phase
  shifts the frequency read by about 70 kHz. That is because in a parallel resonance, where Z becomes very large, the phase sticks close to 0° from before the resonance.
  **Use the phase to grasp "roughly where it resonates", and pin down the frequency with the sign change of X or
  with S21 below**. Move the marker to 0° and read the frequency.
  The sweep starts at 300 kHz because below that the phase rises steeply at the left end and the region near 0° is squashed flat

## Inserting it in series with S21

To measure with two ports, put the loop in series between CH0 and CH1 (Fig. 3). It is the same connection as the series fixture of 3-1.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/circuit/15-loop-self-resonance-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 The loop in series between CH0 and CH1
parts:
  X1:
    type: device
    at: 1,2
    label: NanoVNA
    pins: [CH0, GND]
    turn: mirror
  L1: inductor 5,2 8,2 50u
  C1: capacitor 5,4 8,4 20p
  X2:
    type: device
    at: 12,2
    label: NanoVNA
    pins: [CH1, GND]
  G1: ground 4,5
  G2: ground 11,5
wires:
  - X1.CH0 -| 5,2
  - 5,2 -- 5,4
  - 8,2 -- 8,4
  - 8,2 -| X2.CH1
  - X1.GND -| 4,5
  - X2.GND -| 11,5
notes:
  - text 6.5,1.5: loop (6 turns)
  - text 6.5,5.5: C1 is stray C (assumed)
```

</details>

- L1 and C1 are the loop itself (C1 is the stray capacitance of the winding, not a part that is added. The 20 pF is an assumption)
- Calibrate with SOLT (Open, Short, Load and Through) at the ends of the CH0 and CH1 cables.
  Connect the loop to the ends of the cables with wires as short as possible

At the self-resonance Z becomes very large through the parallel resonance of L and the stray capacitance, and almost nothing passes from CH0 to CH1.
The transmission with a series Z in a 50 Ω two-port is |S21| = 2 · 50 / |100 + Z|, which gives a deep dip as in Fig. 4 (calculated values).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/vna/15-loop-self-resonance-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100k-10M 401
title: Fig. 4 S21 with the loop in series, deep dip at 5.03 MHz
dut:
  - series L 50u esr 2 cp 20p
traces:
  - S21 logmag
markers:
  - 1M
  - 5.03M
```

</details>

| Reading (Fig. 4, calculated value) | Value | Check by formula |
| --- | --- | --- |
| Marker 1: 1 MHz | −10.70 dB | 2 · 50 / \|100 + Z\| with Z ≈ 327 Ω (almost +jX) |
| Marker 2: 5.03 MHz | −79.28 dB | 100 / 0.92 MΩ ≈ 1.1 × 10⁻⁴ with Z ≈ 0.92 MΩ |

- **The bottom of the dip is f<sub>SRF</sub>.** Read the frequency of the bottom with a marker. The depth of the dip is set by the loss of the winding, and
  on a real loop the bottom may look flat, buried in the noise of the NanoVNA (around −80 dB, rough guide). Read the frequency at the middle of the shape of both sides of the dip
- The dip is clearer than in S11, so it is hard to misread
- **It reads low by the capacitance of the connecting wires.** The capacitance of the wires and fixture adds in parallel to the stray capacitance of the loop.
  Adding 2 pF makes 22 pF, and f<sub>SRF</sub> drops to about 4.80 MHz (calculated value). Keep the wires short, and
  measure with the same routing as when connecting to the tinySA

## Loose coupling with S21 (the same idea as a dip meter)

It can also be measured without wiring to the loop. Attach a small 1-turn loop
(3–4 cm diameter) to each of CH0 and CH1, and place them near the loop to be measured (Fig. 5). It is the same idea as a dip meter bringing a coil
close to find a resonance.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/circuit/15-loop-self-resonance-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 5 Loose coupling with two small loops
parts:
  X1:
    type: device
    at: 1,2
    label: NanoVNA
    pins: [CH0, GND]
    turn: mirror
  L1: inductor 5,2 5,4 0.1u
  L2: inductor 8,2 8,4 50u
  C1: capacitor 10,2 10,4 20p
  L3: inductor 13,2 13,4 0.1u
  X2:
    type: device
    at: 16,2
    label: NanoVNA
    pins: [CH1, GND]
  G1: ground 4,5
  G2: ground 5,5
  G3: ground 13,5
  G4: ground 15,5
wires:
  - X1.CH0 -| 5,2
  - X1.GND -| 4,5
  - 5,4 -- 5,5
  - 8,2 -- 10,2
  - 8,4 -- 10,4
  - 13,2 -| X2.CH1
  - 13,4 -- 13,5
  - X2.GND -| 15,5
notes:
  - text 9,1: loop under test (not wired)
  - text 6.5,5.5: coupling
  - text 11.5,5.5: coupling
```

</details>

- L1 and L3 are the small loops, and L2 and C1 are the loop being measured (C1 is the stray capacitance, an assumption). L1 and L2, and L2 and L3, are
  coupled by the magnetic field. A schematic cannot draw mutual inductance, so it is shown with notes
- If L1 and L3 are brought close to each other directly, signal leaks from CH0 to CH1 without going through the loop. Keep the two apart, on opposite sides of the loop being measured

### Making L1 and L3 (probes)

Make two identical L1 and L3. The value of L need not be matched exactly. The only job of a probe is to couple loosely through the magnetic
field, so any circle 2–4 cm in diameter works the same way (Fig. 6).

![Fig. 6 Making and placing L1 and L3 (probes)](15-probe-loop.svg)

| Item | Recommended | Reason |
| --- | --- | --- |
| Shape | A 1-turn circle 3–4 cm in diameter | By the 1-turn approximation L ≈ µ0 r (ln(8r/a) − 2), about 0.1 µH at 4 cm diameter (calculated value) |
| Wire | Tinned wire of about φ1 mm (φ (phi)) | Can be bent by hand and keeps its shape |
| Ends | Solder one end to the center pin of an SMA (panel-mount type) and the other to its body | Connects straight to the NanoVNA by coax. The leads are short, so no extra L is added |
| Calibration | Do Thru at the ends of the CH0 and CH1 cables | Treat the probes as parts attached to the ends of the cables |

| Diameter (φ1 mm wire) | L (calculated value) |
| --- | --- |
| 2.5 cm | about 52 nH |
| 3 cm | about 66 nH |
| 4 cm | about 95 nH (≈ 0.1 µH) |

- **A shielded loop is even better.** A bare 1 turn picks up a little electric field besides the magnetic field. Make the circle from thin coax (RG-174 and so on),
  and at the top of the circle cut only the outer braid for a few mm (do not cut the center conductor). The braid blocks the electric field, and the loop
  receives mainly the magnetic field. It is built the same way as an EMC near-field magnetic probe
- **Placement.** Put the two probes at opposite sides of the loop being measured, 1–3 cm from the side. Align the plane of each probe with the plane of
  the loop being measured. The farther away they are, within the range where the peak is visible, the smaller the pulling of the resonance (the difference between 5.008 MHz and 5.03 MHz in Fig. 7)
- **Look at the floor first.** Remove the loop being measured and look at S21 to check that the direct leak from L1 to L3 is well below the peak

Only at the frequency where the loop being measured resonates does the signal pass CH0 → L2 → CH1, so S21 shows a peak (Fig. 7).
The model of the vna fence cannot write coupled coils, so Fig. 7 is a **rough-guide model** that replaces the coupling with a small 0.1 pF.
The height of the peak is set by the strength of the coupling, and on the real thing it changes by tens of dB with placement.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/vna/15-loop-self-resonance-4.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 4.9M-5.15M 401
title: Fig. 7 Loose-coupled S21 peak at 5.01 MHz (rough model)
dut:
  - series C 0.1p
  - shunt L 50u esr 2 cp 20p
  - series C 0.1p
traces:
  - S21 logmag
markers:
  - 5.008M
```

</details>

| Reading (Fig. 7, calculated value of the rough-guide model) | Value | Meaning |
| --- | --- | --- |
| Marker 1: top of the peak | 5.008 MHz, −58.25 dB | f<sub>SRF</sub> (pulled 0.4 % from 5.03 MHz by the coupling) |

- **The weaker the coupling, the smaller the pulling.** With the coupling strengthened to 0.5 pF in the same model, the peak is higher at −31 dB, but
  the frequency drops to 4.91 MHz (calculated value). Move the small loops away and read at **the farthest point where the peak is still clearly
  visible above the noise**
- Outside the peak the trace sticks to the bottom at −80 dB. On the real instrument this is the noise level of the NanoVNA
- No wires are connected, so the capacitance of connecting wires is not added. It reads **the value closest to the f<sub>SRF</sub> of the loop (antenna)
  itself as it is used**

## Which display and connection to read with

| Display / method | How it looks | Suitability |
| --- | --- | --- |
| LOGMAG of S11 | Flat near 0 dB at low frequencies and at the self-resonance | Not suitable. No sign visible |
| X of S11, Smith chart (Fig. 1) | X changes sign; the trace passes the right end | Suitable. Easy with one port |
| Phase of S11 (Fig. 2) | The phase crosses 0° | Suitable for finding the rough position. The slope near 0° is gentle, too coarse to pin down the frequency |
| Inserting in series with S21 (Fig. 3, Fig. 4) | A deep dip | The dip is clear and accurate. Reads low by the capacitance of the wires |
| Loose coupling with S21 (Fig. 5–Fig. 7) | A small peak | No wires connected, so closest to the loop as used. Keep the coupling weak |

First get a rough idea with the phase of S11 or the Smith chart, and confirm the value used for the antenna with loosely coupled S21.

## Rough guide to the self-resonance for each number of turns

Calculated values (the stray capacitance is assumed) as a rough guide to where the self-resonance falls.

| Loop | L | Stray capacitance (assumption) | f<sub>SRF</sub> (calculated value) | Rise of the reading at the top of the medium-wave band, 1.6 MHz |
| --- | --- | --- | --- | --- |
| 1 turn | 1.4 µH | 10 pF | about 43 MHz | almost 0 dB |
| 6 turns (Fig. 3 of 11-14) | 50 µH | 20 pF | about 5.0 MHz | about +0.9 dB |
| 10 turns | 140 µH | 20 pF | about 3.0 MHz | about +3 dB (1 / (1 − (f/f<sub>SRF</sub>)²)) |
| 15 turns | 324 µH | 20 pF | about 2.0 MHz | Too strong an effect inside the band; cannot be used untuned |

- For **loops used untuned ((a), (b))**, f<sub>SRF</sub> should be at least 3 times the top of the medium-wave band (5 MHz).
  10 turns do not reach it, and 6 turns just reach it (on the assumption of 20 pF stray capacitance). The stray capacitance changes with how the loop is wound, so
  if the measurement falls short, reduce the number of turns or space the turns apart to reduce the capacitance. If some rise remains,
  correct it with the formula above
- In a **tuned loop ((c))**, the stray capacitance adds in parallel to the polyvaricon. With 15 turns and 20 pF of stray capacitance,
  even with the variable capacitor at its minimum of 30 pF the total is 50 pF, and the top reaches only about 1.25 MHz (calculated value).
  Add the measured C<sub>s</sub> and calculate first whether both ends of the band can be reached. If not, reduce the number of turns,
  switch fixed capacitors, and split the band into two for tuning (11 turns + 220 pF in Fig. 5 of 11-14)
- The method of measuring the self-resonance of a coil itself is the same as 4-4

## Values to check

The values read from the figures with the model of the 6-turn loop (L 50 µH, stray capacitance 20 pF (assumption), winding resistance 2 Ω (rough guide)) are summarized here (calculated values).

| Where to read | Value | What it gives |
| --- | --- | --- |
| Marker 1 of Fig. 1: X at 500 kHz | +j158.6 Ω | L ≈ 50.5 µH |
| Marker 2 of Fig. 1: where X changes sign | about 5.03 MHz | f<sub>SRF</sub> |
| From the two above | — | C<sub>s</sub> ≈ 19.8 pF |
| Marker 1 of Fig. 2: phase at 1 MHz | 17.38° | Working as a coil |
| Marker 2 of Fig. 2: where the phase crosses 0° | 5.030 MHz | f<sub>SRF</sub> |
| Markers 1 and 2 of Fig. 4: S21 inserted in series | −10.70 dB (1 MHz), −79.28 dB (5.03 MHz) | The bottom of the dip is f<sub>SRF</sub> |
| Marker 1 of Fig. 7: peak of loosely coupled S21 | 5.008 MHz, −58.25 dB | f<sub>SRF</sub> (pulled 0.4 % by the coupling) |

## Verification with LTspice

The self-resonance of the loop and the S21 figures were checked with `sim/15-loop-self-resonance.cir` (the `dut:` models put through an LTspice AC analysis. The resonance is sharp (Q ≈ 8000), so only the frequency points read were solved with `.ac list`).
The loop L 50 µH, stray capacitance 20 pF and winding resistance 2 Ω are the rough-guide values in the text, not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| X at 500 kHz in Fig. 1 | +j158.6 Ω | +j158.64 Ω | Agrees |
| (same) X at 1 MHz | 327 Ω | 327.1 Ω | Agrees |
| (same) X at 531 kHz and 1.6 MHz (j3.4 and j11 as z = X / 50) | j3.4, j11 | 168.7 Ω (j3.37), 559.2 Ω (j11.2) | Agrees |
| Self-resonance (X changes sign) | about 5.03 MHz | between 5.030 and 5.035 MHz (by arithmetic 1 / (2π√(50 µH × 20 pF)) = 5.033 MHz) | Agrees |
| Phase / \|S11\| at 1 MHz in Fig. 2 | 17.38° / −0.017 dB | 17.38° / −0.017 dB | Agrees |
| S21 in Fig. 4, 1 MHz / 5.03 MHz | −10.70 dB / −79.28 dB | −10.70 dB / −79.28 dB | Agrees |
| Adding 2 pF of wire capacitance (22 pF) | S21 dip at about 4.80 MHz | 4.800 MHz (−80.4 dB) | Agrees |
| Peak of Fig. 7 (coupling 0.1 pF) | 5.008 MHz, −58.25 dB | 5.008 MHz, −58.25 dB | Agrees |
| Peak with 0.5 pF coupling | about −31 dB, 4.91 MHz | 4.910 MHz, −32.2 dB (5 kHz steps. Arithmetic with 1 kHz steps gives 4.912 MHz, −31.2 dB) | Agrees |

</details>

## Sources

Original work. The approximate formula for the inductance of a loop (1 turn, L ≈ µ0 r (ln(8r/a) − 2)) and the LC parallel resonance f = 1 / (2π√(LC)) are
standard results found in textbooks of electromagnetism and antenna engineering.

See also: [Smith chart (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%B9%E3%83%9F%E3%82%B9%E3%83%81%E3%83%A3%E3%83%BC%E3%83%88)
