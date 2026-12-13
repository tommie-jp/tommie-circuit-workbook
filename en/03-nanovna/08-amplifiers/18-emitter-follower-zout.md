---
book: nanovna
chapter: 8
id: 8-18
title: Output Impedance of an Emitter Follower
tier: 200
source: 自作
board: PF
device: H4
ja: 5234dc96ba4bd7a1ca84bb3c95d69cbd9b1ea00a
---

# 8-18 Output Impedance of an Emitter Follower

> **The values come from equations and LTspice, not from measurement on hardware.** The 2SC1815 model (hFE 200, f<sub>T</sub> about 80–90 MHz) is an assumption.

An **emitter follower** (common collector) has a voltage gain of 1 and a low output impedance. It is used as a buffer to drive low-resistance loads and 50 Ω
lines. But its output impedance **rises with frequency, and looks like a coil** (inductive).
With a capacitive load on the output, this coil resonates with it and causes ringing or oscillation.
In this exercise the VNA looks directly into the emitter with CH0 (one-port S11) and reads the resistive and inductive parts of the output impedance.

## Equations checked in this experiment

Let R<sub>s</sub> be the source resistance on the base side (here R<sub>B</sub> = 1 kΩ; the R1/R2 divider is grounded for AC by C<sub>B</sub>) and β (beta) the current gain of the transistor.

- **At low frequency**: Z<sub>out</sub> ≈ r<sub>e</sub> + (R<sub>s</sub> + r<sub>bb′</sub>) / β<sub>0</sub>, with r<sub>e</sub> = 26 mV / I<sub>E</sub>
- **As the frequency rises**, β falls as f<sub>T</sub> / f, so the term (R<sub>s</sub> + r<sub>bb′</sub>) / β turns into jω (ω is omega) (R<sub>s</sub> + r<sub>bb′</sub>) / ω<sub>T</sub>.
  **Z<sub>out</sub> ≈ r<sub>e</sub> + (R<sub>s</sub> + r<sub>bb′</sub>) / β<sub>0</sub> + jω L<sub>eq</sub>**, **L<sub>eq</sub> = (R<sub>s</sub> + r<sub>bb′</sub>) / (2π (π is pi) f<sub>T</sub>)**

Putting in the numbers (I<sub>E</sub> = 8.5 mA, β<sub>0</sub> = 200, r<sub>bb′</sub> = 30 Ω, f<sub>T</sub> = 90 MHz):

- r<sub>e</sub> = 26 mV / 8.5 mA = **3.1 Ω** and (1000 + 30) / 200 = **5.2 Ω**. Adding the 1 Ω emitter resistance (in the model) gives about 9.3 Ω, and in parallel with R<sub>E</sub> (180 Ω) **about 8.9 Ω**
- **L<sub>eq</sub> = 1030 / (2π × 90 MHz) ≈ 1.8 µH**. 11 Ω at 1 MHz and 114 Ω at 10 MHz (it levels off in parallel with R<sub>E</sub>)

**R<sub>s</sub> sets L<sub>eq</sub>**: with R<sub>B</sub> at 51 Ω, L<sub>eq</sub> = 81 / (2π × 90 MHz) ≈ 0.14 µH, 1/13 as much.
Driving an emitter follower from a low-impedance source is how this inductance is kept small.

**Bias**: with R1 and R2 (10 kΩ each) the base is at about 2.24 V and the emitter at about 1.54 V, so I<sub>E</sub> = 1.54 / 180 ≈ 8.5 mA (LTspice).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/18-emitter-follower-zout.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Looking into the emitter with CH0 (RB 1 kΩ)
parts:
  VCC: vcc 2,1 5V
  R1: resistor 2,2 2,4 10k
  R2: resistor 2,6 2,8 10k
  CB: capacitor 4,6 4,8 100n
  RB: resistor 5,5 6.2,5 1k
  Q1: npn 7,5 2SC1815
  RE: resistor 7,8 7,10 180
  Cout: capacitor 8,7 9,7 1u
  J1: sma 11,7 CH0
  CV: capacitor 9,1 9,3 100n
  G1: ground 2,8
  G2: ground 4,8
  G3: ground 7,10
  G4: ground 11,8
  G5: ground 9,3
wires:
  - 2,1 -- 2,2
  - 2,1 -- 7,1 -- 9,1
  - 2,4 -- 2,5 -- 2,6
  - 2,5 -- 4,5 -- 5,5
  - 4,5 -- 4,6
  - 6.2,5 -- Q1.B
  - Q1.C |- 7,1
  - Q1.E -- 7,7
  - 7,7 -- 7,8
  - 7,7 -- 8,7
  - 9,7 -- J1.1
  - J1.2 -- 11,8
style:
  pitch: 1.2
```

</details>

- The left of the figure is the base side (bias and R<sub>B</sub>), the right is the emitter output. In normal use the signal flows from left to right; the VNA looks in the opposite direction from J1 on the right
- C<sub>B</sub> (0.1 µF) grounds the R1/R2 divider for AC, so the source resistance the base sees is R<sub>B</sub> alone
- C<sub>out</sub> (1 µF) blocks the DC of the emitter (1.5 V) from CH0. 1.6 Ω at 100 kHz
- C<sub>V</sub> (0.1 µF) grounds the collector for AC (common collector)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/perfboard/18-emitter-follower-zout.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  h: 1.6mm
  material: FR-4
  silk: board
  slots: on
title: Fig. 2 Built on perfboard (part side, emitter to left SMA)
parts:
  J1: sma/female-edge a10 09
  Cout: capacitor c10 e10 1u
  RE: resistor g10 g7 180
  Q1: transistor i10 j10 k10 2SC1815
  RB: resistor l10 o10 1k
  R1: resistor o11 o14 10k
  R2: resistor p10 p7 10k
  CB: capacitor q10 q7 100n
  CV: capacitor s12 s10 100n
  PSU:
    type: device
    at: s21
    label: PSU 5V
    pins: ["+", "-"]
wires:
  - a10 -- c10
  - e10 -- g10
  - g10 -- i10
  - k10 -- l10
  - o10 -- o11
  - o10 -- p10
  - p10 -- q10
  - j10 -- j14 red
  - j14 -- o14 red
  - o14 -- s14 red
  - s14 -- s12 red
  - PSU.+ -- s18 red
  - s18 -- s14 red
  - PSU.- -- t18 black
  - t18 -- t6 black
  - 09 -- b9 black
  - b9 -- b6 black
  - b6 -- g6 black
  - g7 -- g6 black
  - g6 -- p6 black
  - p7 -- p6 black
  - p6 -- q6 black
  - q7 -- q6 black
  - q6 -- s6 black
  - s10 -- s6 black
  - s6 -- t6 black
```

</details>

- J1 (CH0) is on the left edge, and the emitter output goes to the SMA by the shortest path. Q1 (2SC1815) is in the order `i10` (E), `j10` (C), `k10` (B) (E, C, B with the printed face toward you)
- **Replace R<sub>B</sub> with 51 Ω** and measure again (the second set in the table below). Only the one part at `l10`–`o10` is replaced
- C<sub>V</sub> goes at the end of the 5 V strip of the collector. If this floats, the collector is not grounded for AC, and Z<sub>out</sub> departs from the equation above

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | NPN transistor (TO-92) | 2SC1815 |
| R1, R2 | resistor (1/4 W) | 10 kΩ |
| RB | resistor (1/4 W) | 1 kΩ (and 51 Ω for replacing it) |
| RE | resistor (1/4 W) | 180 Ω |
| CB, CV | multilayer ceramic capacitor | 0.1 µF (104) |
| Cout | multilayer ceramic capacitor | 1 µF (105) |
| J1 | SMA connector (edge mount) | — |
| — | power supply | 5 V (about 9 mA) |

## Sweep settings

The instrument is a VNA (NanoVNA-H4, the same with the LiteVNA64). Only one port (S11) is used. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 100 kHz–5 MHz (Fig. 3). Then widen it to 30 MHz to see the resistance rise and level off at the top |
| Points | 201 |
| Calibration | SOL at the end of the CH0 cable |
| Display | S11 R and X (real and imaginary parts of the impedance) and Smith |

**Watch the size of the CH0 output**: the CH0 wave (0 dBm or less) is applied directly to the emitter. When the AC emitter current (a few mA) approaches I<sub>E</sub> (8.5 mA),
the transistor nearly cuts off and the reading moves. On a model whose output can be lowered, lower it.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/18-emitter-follower-zout.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100k-5M 201
title: Fig. 3 Emitter Z (model, RB 1 kΩ), 9 Ω and 1.8 µH
dut:
  - series C 1u
  - shunt R 180
  - series R 9.75 esl 1.8u
  - short
traces:
  - S11 r
  - S11 x
  - S11 smith
markers:
  - 100k
  - 1M
  - 3M
```

</details>

- The equivalent circuit is R<sub>E</sub> (180 Ω) in parallel with 9.75 Ω + 1.8 µH in series (the two terms of the equation above). **At 1 MHz X is about the same as R, and above that it behaves as a coil**
- Above a few MHz, the way β falls in a real transistor departs from the simple equation (see the LTspice table below). The equivalent circuit is a rough guide up to about 3 MHz

## Values to check

LTspice values (the Z of the emitter seen from CH0, including C<sub>out</sub> and R<sub>E</sub>).

| Frequency | Z (R<sub>B</sub> 1 kΩ) | Z (R<sub>B</sub> 51 Ω) |
| --- | --- | --- |
| 100 kHz | 9.3 − j0.5 Ω | 4.5 − j1.6 Ω |
| 1 MHz | 10.3 + j11.5 Ω | 4.5 + j0.8 Ω |
| 10 MHz | 68 + j65 Ω | 6.2 + j9.1 Ω |
| 30 MHz | 127 + j40 Ω | 16.7 + j21.5 Ω |

- **Read L<sub>eq</sub> from X at 1 MHz**: 11.5 Ω / (2π × 1 MHz) = 1.8 µH. This agrees with the 1.8 µH of the equation. Conversely, f<sub>T</sub> follows from the measured L<sub>eq</sub> and R<sub>s</sub>
  (f<sub>T</sub> = (R<sub>s</sub> + r<sub>bb′</sub>) / (2π L<sub>eq</sub>))
- With R<sub>B</sub> at 51 Ω, X at 10 MHz falls from 65 Ω to 9 Ω. **If a capacitance (a cable or the input of the next stage) goes on the output, the smaller R<sub>B</sub> is less likely to resonate**
- r<sub>e</sub> and β can be read from the resistive part at low frequency (9.3 Ω, 4.5 Ω). Changing I<sub>E</sub> (by changing R<sub>E</sub>) moves it by the change in r<sub>e</sub>

## Verification with LTspice

`sim/18-emitter-follower-zout.cir` puts Fig. 1 through `.ac` from CH0 and reads Z = V(o) / I (a 2 V, 50 Ω source). R<sub>B</sub> was run two ways, 1 kΩ and 51 Ω.
The 2SC1815 model (Q1815) uses the same assumed values as 8-1 and others. This is not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| emitter voltage, I<sub>E</sub> | about 1.54 V, 8.5 mA | 1.535 V (8.53 mA) | Agrees |
| real part of Z (100 kHz, R<sub>B</sub> 1 kΩ) | about 8.9 Ω (equation) | 9.25 Ω | Close (the equation rounded r<sub>e</sub> with 26 mV) |
| L<sub>eq</sub> (from X at 1 MHz) | 1.8 µH (equation) | 1.82 µH (11.45 Ω) | Agrees |
| real part of Z (100 kHz, R<sub>B</sub> 51 Ω) | about 4.3 Ω (equation, 3.0 + 0.4 + 1 Ω) | 4.47 Ω | Agrees |
| equivalent circuit of Fig. 3 (100 kHz, 1 MHz) | 9.3 − j0.6 Ω, 9.9 + j10.0 Ω | 9.25 − j0.50 Ω, 10.28 + j11.45 Ω | Close (the equivalent circuit gives X 13 % smaller at 1 MHz) |

</details>

## Sources

Original work. That the output impedance of an emitter follower becomes inductive is a standard result of the hybrid-π equivalent circuit of the transistor.

See also: [Common collector (Wikipedia)](https://en.wikipedia.org/wiki/Common_collector)
