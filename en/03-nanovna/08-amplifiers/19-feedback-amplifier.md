---
book: nanovna
chapter: 8
id: 8-19
title: Broadband Feedback Amplifier — Bringing the Input and Output to 50 Ω with a Feedback Resistor and an Emitter Resistor (2N5109, 4:1 Transformer)
tier: 200
source: 自作
board: PF
device: LV64
ja: 25bfc78ba7752b3629e3aa455e5009da51e0c251
---

# 8-19 Broadband Feedback Amplifier — Bringing the Input and Output to 50 Ω with a Feedback Resistor and an Emitter Resistor (2N5109, 4:1 Transformer)

> **All values come from simulation (LTspice) and have not been measured on hardware.** The 2N5109 model is an assumption built from rough guide values of hFE 80, f<sub>T</sub> 1.2 GHz and C<sub>ob</sub> 3 pF.
> The coupling coefficient of the transformer (0.995) is also an assumption and changes with how it is wound.

The amplifier stage used most often in home-built radios is this **broadband feedback amplifier**. A single common-emitter transistor gets
two kinds of negative feedback: a **feedback resistor R<sub>F</sub> from the collector back to the base** (shunt feedback) and an **unbypassed emitter resistor R<sub>E1</sub>** (series feedback).
Then not only is the gain set by R<sub>F</sub> and R<sub>E1</sub>, but **both the input and the output come close to 50 Ω**,
and 1–30 MHz is flat without any tuned circuit. The same form appears, with different values, as the post-mixer amplifier of a receiver, the buffer of a VFO and the driver of a transmitter.
This exercise builds it with a 2N5109 (a TO-39 metal can, a standard part in home-built radio)
and looks with the VNA at **how flat S21 is and how well S11 and S22 match 50 Ω**.

## Equations checked in this experiment

Taking the transistor as ideal (large g<sub>m</sub>, large β (beta)), the input resistance seen at the base and the output resistance seen at the collector
are both set by the combination of R<sub>F</sub> and R<sub>E</sub>:

- **Input resistance** R<sub>in</sub> = R<sub>E</sub> (R<sub>F</sub> + R<sub>L</sub>′) / (R<sub>E</sub> + R<sub>L</sub>′)
- **Output resistance** R<sub>out</sub> = R<sub>E</sub> (R<sub>F</sub> + R<sub>S</sub>) / (R<sub>E</sub> + R<sub>S</sub>)
- **Gain** (base → collector) A<sub>v</sub> = −(1 / R<sub>E</sub> − 1 / R<sub>F</sub>) / (1 / R<sub>F</sub> + 1 / R<sub>L</sub>′)

R<sub>E</sub> is R<sub>E1</sub> plus the transistor's internal r<sub>e</sub> (26 mV / I<sub>E</sub>), R<sub>S</sub> is the signal source (50 Ω),
and R<sub>L</sub>′ is the load the collector sees. **If 50 Ω is connected straight to the collector without a transformer**, R<sub>S</sub> = R<sub>L</sub>′ = 50 Ω,
and the condition that brings the input and output to 50 Ω takes the neat form **R<sub>F</sub> × R<sub>E</sub> = 50² = 2500 Ω²**; the gain is then about R<sub>F</sub> / 50 times
(20 dB for R<sub>F</sub> 500 Ω).

Here a **4:1 transformer** goes at the output (turns ratio 2:1, so the collector sees a load of 4 × 50 = 200 Ω). The collector current swing is only a quarter,
so the same power supply can deliver a larger output without distortion; this form is common between the stages of a radio. Put in the numbers with R<sub>L</sub>′ = 200 Ω:

- Set I<sub>E</sub> ≈ 20 mA (about 0.94 V across R<sub>E2</sub> 47 Ω and 0.2 V across R<sub>E1</sub> 10 Ω). r<sub>e</sub> = 26 mV / 20 mA ≈ 1.3 Ω, R<sub>E</sub> = 11.3 Ω
- R<sub>F</sub> = 750 Ω: R<sub>in</sub> = 11.3 × (750 + 200) / (11.3 + 200) ≈ **51 Ω**. With R<sub>2</sub> (470 Ω) at the base in parallel, **about 46 Ω**
- R<sub>out</sub> (collector) = 11.3 × (750 + 46) / (11.3 + 46) ≈ 157 Ω. The transformer divides it by 4 to **about 39 Ω** (S22 ≈ −19 dB)
- A<sub>v</sub> = −(1 / 11.3 − 1 / 750) / (1 / 750 + 1 / 200) ≈ **−13.8 times**. The transformer halves the voltage (6.9 times), and since the input is 46 Ω
  the base gets 0.48 times (= 46 / 96) the CH0 wave. **S21 ≈ 2 × 6.9 × 0.48 ≈ 6.6 times ≈ 16.4 dB** (calculated; 15.9 dB in LTspice)

R<sub>F</sub> also sets the bias. The DC resistance of the transformer is nearly 0, so the collector is at 5 V, and the divider of R<sub>F</sub> and R<sub>2</sub> puts the base at
about 1.86 V (4.2 mA in R<sub>F</sub>, 4.0 mA in R<sub>2</sub>, base current 0.25 mA). The emitter is at 1.14 V, I<sub>E</sub> ≈ 20 mA.
The collector dissipation is 20 mA × 3.9 V ≈ 77 mW, so a TO-39 needs no heat sink.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/19-feedback-amplifier.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 2N5109 feedback amp, RF 750 Ω, RE1 10 Ω, 4:1 xfmr
parts:
  J1: sma 2,5 mirror CH0
  GJ1: ground 2,6
  C1: capacitor 3,5 5,5 0.1u
  RF: resistor 5,2 5,5 750
  R2: resistor 6,5 6,8 470
  G2: ground 6,8
  Q1: npn 8,5 2N5109
  RE1: resistor 8,7 8,9 10
  RE2: resistor 8,9 8,11 47
  G3: ground 8,11
  CE: capacitor 10,9 10,11 1u
  T1: transformer 11,4 FT37-43
  VCC: vcc 12,2 5V
  CV: capacitor 13,2 13,4 0.1u
  GV: ground 13,4
  COUT: capacitor 12,6 14,6 0.1u
  J2: sma 15,6 CH1
  GJ2: ground 15,7
wires:
  - J1.1 -- 3,5
  - J1.2 -- 2,6
  - 5,5 -- 6,5
  - 5,2 -- 8,2
  - 8,2 -- 8,4
  - 6,5 -- Q1.B
  - 8,4 -- Q1.C
  - 8,4 -| T1.A1
  - T1.B1 |- 12,2
  - 12,2 -- 13,2
  - T1.A2 -| 11,6
  - T1.B2 -| 11,6
  - 11,6 -- 12,6
  - 14,6 -- J2.1
  - J2.2 -- 15,7
  - Q1.E -- 8,7
  - 8,9 -- 10,9
  - 8,11 -- 10,11
style:
  grid: on
  pitch: 1.2
```

</details>

- **R<sub>F</sub> (750 Ω) is the feedback from the collector to the base, and R<sub>E1</sub> (10 Ω) is the emitter feedback**. R<sub>E2</sub> (47 Ω) only sets the DC operating point
  and is bypassed by C<sub>E</sub> (1 µF) (the same split of the emitter resistor as in 2-21)
- **T1 is a 4:1 autotransformer**. Wind two wires side by side (bifilar) 10 turns on an FT37-43, and join the end of the first wire to the start of the second
  to make a 20-turn winding with a center tap. The figure draws it as two coils (A and B) joined at their lower ends. **The collector goes to one end of the winding (20 turns),
  +5 V to the other end, and the output is taken from the center tap (10 turns)**. A turns ratio of 2:1 gives an impedance ratio of 4:1
- C<sub>V</sub> (0.1 µF) ties the +5 V end to GND at RF. The +5 V side of the transformer is the AC ground, so if it floats, both the gain and the match fall apart
- C<sub>OUT</sub> blocks the DC (5 V) at the center tap

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/perfboard/19-feedback-amplifier.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 5x7cm
  h: 1.6mm
  material: FR-4
  slots: on
title: Fig. 2 Perfboard (component side, 2 edge SMAs)
parts:
  J1: sma/female-edge f1 g0
  C1: capacitor f2 f4 100n
  RF: resistor d4 d7 750
  R2: resistor f5 i5 470
  Q1: transistor g8 f7 e8 2N5109
  RE1: resistor h8 j8 10
  RE2: resistor k9 n9 47
  CE: capacitor k11 m11 1u
  T1: transformer/toroid d12 f12 f14 d14 FT37-43 10t:10t
  CV: capacitor c16 e16 100n
  COUT: capacitor g15 g17 100n
  J2: sma/female-edge g18 h19
  PSU:
    type: device
    at: -c17
    label: PSU 5V (USB)
    pins: + -
wires:
  - f1 -- f2
  - f4 -- f5
  - f5 -- f7
  - d4 -- f4
  - d7 -- d8
  - e8 -- d8
  - d8 -- d10
  - d10 -- c10
  - c10 -- c12
  - c12 -- d12
  - f12 -- g12
  - g12 -- g14
  - g14 -- f14
  - g14 -- g15
  - g17 -- g18
  - d14 -- c14 red
  - c14 -- b14 red
  - b14 -- b16 red
  - b16 -- b17 red
  - b16 -- c16 red
  - PSU.+ -- a17 red
  - a17 -- b17 red
  - PSU.- -- a18 black
  - a18 -- d18 black
  - d18 -- e18 black
  - e16 -- e18 black
  - e18 -- f18 black
  - f18 -- f19 black
  - g8 -- h8
  - j8 -- j9
  - j9 -- k9
  - j9 -- j11
  - j11 -- k11
  - n9 -- o9 black
  - m11 -- o11 black
  - i5 -- o5 black
  - g0 -- g1 black
  - g1 -- o1 black
  - o1 -- o5 black
  - o5 -- o9 black
  - o9 -- o11 black
  - o11 -- o18 black
  - h19 -- h18 black
  - h18 -- o18 black
```

</details>

- The signal goes from the left SMA (CH0) to the right SMA (CH1). **The two arms of each edge SMA (`g0`, `f19`, `h19` and so on) are GND** and are soldered to the copper at the edge of the board
- **On the TO-39 2N5109, E and C face each other (0.2 inch apart) and B comes out between them at a right angle**. Insert Q1 in an L shape at `g8` (E), `f7` (B), `e8` (C)
  (when the part number is given, the holes are matched in the order E, B, C). The pin next to the tab is E. **The datasheet does not say which pin the can is connected to,
  so check with a multimeter before building**, and do not run wires where the can might touch them
- **T1 is a toroid standing upright with its 4 wires in a 2 × 2 set of holes**. `d12` and `f12` are the first wire (A), `f14` and `d14` the second (B).
  After winding bifilar, join the end of the first wire (`f12`) and the start of the second (`f14`) with a wire in row G — this is the center tap, and it goes from here to `COUT`.
  The collector goes to `d12` (one end of the winding) and +5 V to `d14` (the other end)
- The +5 V strip is at the top (row B) and the GND strip at the bottom (row O). C<sub>V</sub> drops from the right end of the +5 V strip to the arm of the SMA (GND) by the shortest path
- Because the measurement goes above 10 MHz, it is built on a **perfboard** (beyond the 3 MHz range of a breadboard). Up to 30 MHz, leaded parts and short wires go somewhat beyond
  the range of a perfboard (10 MHz as a rough guide), but if the GND strip is made wide and short, the trend can be seen.
  To measure seriously above 50 MHz, use a copper-clad board (9-3)

## Sweep settings

The instrument is the VNA (LiteVNA64). This exercise looks at S parameters, so the AD3 and the oscilloscope are not used.

| Item | Value |
| --- | --- |
| Range | 1 MHz–100 MHz (from the flat part to where it starts to fall) |
| Points | 201 |
| Calibration | SOLT. Calibrate **with a 20 dB SMA attenuator left on CH0** (also for THRU) |
| Display | LOGMAG of S21 and LOGMAG of S11. S22 is measured as S11 with the board turned around (as in 8-2) |

**Why the attenuator goes on CH0**: if the VNA output (smaller than 0 dBm; 0-3) is fed in directly, a gain of 16 dB makes the amplifier output
about +9 dBm, close to the upper limit of the collector swing (about +15 dBm). Dropping 20 dB and feeding −27 dBm gives an output of −11 dBm,
so the amplifier stays small-signal and is also far from the upper limit of CH1 (0-3). The attenuator is included in the calibration, so the S21 reading does not change.

Fig. 3 is the screen calculated for the input side (S11) with an equivalent circuit: about 51 Ω set by the feedback, in parallel with R<sub>2</sub> (470 Ω),
with the base input capacitance (about 40 pF from the Miller effect on C<sub>ob</sub>) also in parallel.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/19-feedback-amplifier.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: litevna64
sweep: 1M-100M 201
title: Fig. 3 Input S11 (model), below −12 dB up to 30 MHz
dut:
  - shunt C 40p
  - shunt R 470
  - shunt R 51
  - open
traces:
  - S11 logmag
  - S11 smith
markers:
  - 1M
  - 7M
  - 30M
```

</details>

- At 1–10 MHz, S11 is below −20 dB (1 % reflection or less), and the Smith point is right next to the center (50 Ω). **The feedback matches the input to 50 Ω**
- At 30 MHz the input capacitance (130 Ω for 40 pF) takes effect and it rises to about −13 dB. The same trend as the LTspice S11 (table below)
- S21 has gain, so it cannot be drawn with `dut:`. Fig. 4 below has the lines calculated with LTspice

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/graph/19-feedback-amplifier.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 S21, S11, S22 (calculated with LTspice)
x: Frequency Hz log 1M..100M
y:
  - dB
lines:
  S21 dB:
    - 1M 15.88
    - 1.5M 15.90
    - 2M 15.91
    - 3M 15.92
    - 3.5M 15.92
    - 5M 15.92
    - 7M 15.91
    - 10M 15.90
    - 14M 15.87
    - 21M 15.82
    - 30M 15.70
    - 50M 15.31
    - 70M 14.70
    - 100M 13.42
  S11 dB:
    - 1M -19.96
    - 1.5M -21.7
    - 2M -22.5
    - 3M -23.0
    - 3.5M -23.0
    - 5M -22.6
    - 7M -21.7
    - 10M -20.1
    - 14M -18.2
    - 21M -15.3
    - 30M -12.6
    - 50M -8.7
    - 70M -6.3
    - 100M -4.3
  S22 dB:
    - 1M -17.7
    - 1.5M -19.2
    - 2M -19.9
    - 3M -20.4
    - 3.5M -20.5
    - 5M -20.5
    - 7M -20.4
    - 10M -20.0
    - 14M -19.3
    - 21M -17.8
    - 30M -15.9
    - 50M -12.2
    - 70M -9.3
    - 100M -6.2
notes:
  - level 15.9dB
  - level -15dB
  - mark 3.5M
  - mark 30M
```

</details>

- **S21 is 15.7–15.9 dB over 1–30 MHz** (within 0.2 dB). The −3 dB point is 110 MHz (calculated). The f<sub>T</sub> of the 2N5109 (1.2 GHz) is high, so
  where it starts to fall is set by the leakage inductance of the transformer and the Miller effect on C<sub>ob</sub>
- **S11 is below −18 dB over 1–14 MHz, and S22 is below −16 dB over 1–30 MHz**. The input is limited by R<sub>2</sub> and the Miller capacitance, the output by the leakage of the transformer,
  and both match worse as the frequency goes up
- S11 rises a little at 1 MHz (−20 dB) because the magnetizing inductance of the transformer (140 µH for 10 + 10 turns, 880 Ω at 1 MHz) comes in parallel with the 200 Ω load
  and changes R<sub>L</sub>′. More turns bring it down

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | NPN RF transistor (TO-39) | 2N5109 (the datasheet does not say which pin the can connects to; check with a multimeter) |
| RF | resistor (1/4 W) | 750 Ω (feedback resistor; also sets the bias) |
| R2 | resistor (1/4 W) | 470 Ω |
| RE1 | resistor (1/4 W) | 10 Ω (unbypassed emitter resistor) |
| RE2 | resistor (1/4 W) | 47 Ω (bypassed by CE; sets the DC operating point) |
| C1, COUT, CV | multilayer ceramic capacitor | 0.1 µF |
| CE | multilayer ceramic capacitor | 1 µF |
| T1 | toroidal core FT37-43 | bifilar 10 turns (two #28 polyurethane wires wound side by side). Join the end of the first wire to the start of the second |
| J1, J2 | SMA connector (edge mount) | — |
| — | power supply | 5 V (USB adapter, about 25 mA) |

The 2N5109 datasheet is in `datasheets.md`. If it cannot be found, the circuit can also be built with a 2N3866 (the same TO-39, the same pin order).

## Values to check

DC with a multimeter. S parameters with the VNA.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| base voltage | about 1.86 V | the divider of RF and R2 |
| emitter voltage (top of RE1) | about 1.14 V | IE ≈ 1.14 V / 57 Ω ≈ 20 mA |
| collector voltage | about 5.0 V | the DC resistance of the transformer is nearly 0 |
| S21 (1–30 MHz) | about +16 dB, flat | the gain is set by RF and RE1 (no tuned circuit) |
| S11 (1–14 MHz) | below −18 dB | the input matches 50 Ω |
| S22 (1–30 MHz, measured turned around) | below −16 dB | the output also matches 50 Ω |

Calculated values (LTspice):

| Frequency | S21 | S11 | S22 |
| --- | --- | --- | --- |
| 1 MHz | +15.9 dB | −20.0 dB | −17.7 dB |
| 3.5 MHz | +15.9 dB | −23.0 dB | −20.5 dB |
| 7 MHz | +15.9 dB | −21.7 dB | −20.4 dB |
| 14 MHz | +15.9 dB | −18.2 dB | −19.3 dB |
| 30 MHz | +15.7 dB | −12.6 dB | −15.9 dB |

**What moves when you change what**: raising R<sub>F</sub> raises the gain and also the input resistance (the match is set by the product R<sub>F</sub> × R<sub>E</sub>).
Raising R<sub>E1</sub> lowers the gain and raises the input resistance. To change the gain, move the two together while keeping the product.
With a 1:1 transformer (50 Ω connected directly), R<sub>F</sub> 500 Ω and R<sub>E</sub> 5 Ω is the 50 Ω match point, and the gain is 20 dB.

## Verification with LTspice

`sim/19-feedback-amplifier.cir` runs Fig. 1 with `.ac` and reads S21 (= V(out), with the signal source set to 2 V so the incident wave is 1) and S11 (= V(in) − 1).
S22 is from `sim/19-feedback-amplifier-s22.cir` (the same calculation with the signal source on the output side), and the operating point from `sim/19-feedback-amplifier-op.cir`.
The 2N5109 model is an assumption built from rough guide values of hFE 80, f<sub>T</sub> about 1.2 GHz and C<sub>ob</sub> 3 pF, and T1 is assumed to be 35 µH + 35 µH with a coupling of 0.995. These are not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| base voltage | about 1.86 V | 1.856 V | Agrees |
| emitter voltage | about 1.14 V | 1.138 V | Agrees |
| emitter current | about 20 mA | 19.96 mA | Agrees |
| current in R<sub>F</sub> | about 4.2 mA | 4.19 mA | Agrees |
| input resistance (1 MHz) | about 46 Ω | 45.9 Ω | Agrees |
| output resistance (1 MHz, after the transformer) | about 39 Ω | 41.0 Ω | Agrees |
| S21 (1 MHz) | about 16.4 dB (calculated) | 15.9 dB | Close (the equation is for an ideal transistor; β 80 and r<sub>bb′</sub> lower it by 0.5 dB) |
| −3 dB point of S21 | — | 110 MHz | as in Fig. 4 |
| S11 (3.5 MHz) | below −20 dB | −23.0 dB | Agrees |
| S22 (3.5 MHz) | −19 dB (calculated) | −20.5 dB | Agrees |

</details>

The equivalent circuit of Fig. 3 (40 pF ∥ 470 Ω ∥ 51 Ω) gives −27 dB at 1 MHz, better than the −20 dB of LTspice. The difference at 1 MHz is the magnetizing inductance of the transformer
(not in the equivalent circuit); at 3.5–30 MHz the two agree within 1 dB.

## Sources

Original work. The equations of the feedback amplifier are the standard analysis of a single amplifier stage combining shunt and series feedback (y parameters solved for an ideal transistor).
This form of amplifier stage is called a "feedback amplifier" in amateur radio design books and is known for its match condition R<sub>F</sub> × R<sub>E</sub> = Z<sub>0</sub>².

See also: [Negative-feedback amplifier (Wikipedia)](https://en.wikipedia.org/wiki/Negative-feedback_amplifier), [2N5109 datasheet (Advanced Power Technology)](https://www.electrokit.com/upload/product/40325/40325109/2N5109_REV.pdf)
