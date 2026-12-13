---
book: nanovna
chapter: 8
id: 8-21
title: Matching 50 Ω with the Link Winding of a Tuned Load — the Turns Ratio Changes the Selectivity (Q), and the Gain Has an Optimum Number of Turns (7 MHz)
tier: 200
source: 自作
board: PF
device: LV64
ja: 7b7484d7f1a910b51693022afb5f60733dafa26e
---

# 8-21 Matching 50 Ω with the Link Winding of a Tuned Load — the Turns Ratio Changes the Selectivity (Q), and the Gain Has an Optimum Number of Turns (7 MHz)

Move the tuned load of 8-22 to the 7 MHz band (the 40 m band) and **change the link (secondary) to 2, 4 and 8 turns**, so that the resistance seen from the collector takes three values:
6.6 kΩ, 1.65 kΩ and 413 Ω. The fewer the turns, the higher Q<sub>L</sub> and the narrower the band, but
**the gain does not keep rising** — it is largest at the number of turns where the reflected resistance equals the resistance on the transistor side (here 4 turns).
This is what "matching to 50 Ω with a tuned load" really is, and it is the design of the RF and IF stages of a receiver and the driver stage of a transmitter.

A **tap** taken from partway along the coil does the same (turns ratio = total turns / turns up to the tap). A link is easier to rewind than a tap and isolates the secondary from DC, so this exercise uses a link.

7 MHz is above 3 MHz, so the circuit is built on a perfboard with edge SMAs (the same construction as the fixture of 3-6).

> **The figures of this exercise are values calculated from an ideal model (the same hybrid-π (pi) equivalent circuit as 8-1). They have not been measured on hardware.** The frequency is close to 1/10 of the f<sub>T</sub> of the 2SC1815 (80 MHz minimum), so
> the capacitances of the transistor affect the result a lot. The text calculates with both f<sub>T</sub> 80 MHz and 200 MHz to show the spread.

## Equations checked in this experiment

The common stage is the same as in 8-20 (Ic ≈ 4.3 mA, re′ ≈ 6.05 Ω). The tuned circuit is **23 turns on a T37-2 (iron powder, A<sub>L</sub> 4.0 nH/turn²) = about 2.12 µH** and Ct = 220 pF.

- **f<sub>0</sub> = 1 / (2π√(LC)) = 7.37 MHz** (the tuned circuit alone). In the amplifier, the capacitances of the transistor (C<sub>ob</sub> and the Miller effect) lower it by about 0.2 MHz, into 7.0–7.2 MHz (calculated)
- X<sub>L</sub> = 2π × 7.07 MHz × 2.12 µH ≈ 94 Ω. Assuming a coil Q<sub>u</sub> ≈ 150, R<sub>p</sub> = Q<sub>u</sub> × X<sub>L</sub> ≈ 15 kΩ (mix 2 has a higher Q than mix 61; measure the real part with the method of 4-14)
- With a link of n turns, the 50 Ω of CH1 looks like **50 × (23 / n)²** from the collector

For 2, 4 and 8 turns, the reflected resistance R<sub>r</sub> is **6.6 kΩ, 1.65 kΩ and 413 Ω**.

**The transistor side has a resistance too.** At 7 MHz the 2SC1815 behaves **as if a resistance of about 1.5 kΩ were connected in parallel with the collector**
(the reason is in [side note: why the Q of 8-21 levels off at 11 (in Japanese)](../../../03-nanovna/08-amplifiers/21-q-limit/README.md)). Together with the coil loss of 15 kΩ and r<sub>o</sub> of 23 kΩ, the transistor side is about 1.3 kΩ. Two things follow from this.

- **The gain is largest at 4 turns.** When R<sub>r</sub> equals the 1.3 kΩ of the transistor side, the power delivered to the load is largest (a match).
  The 1.65 kΩ of 4 turns is the closest. With 2 turns R<sub>r</sub> is too large and much of the current flows into the transistor side; with 8 turns it is too small and the collector voltage cannot swing
- **Q<sub>L</sub> levels off at 11.** Even if the link is reduced to raise R<sub>r</sub>, the parallel resistance at the collector does not go above 1.5 kΩ. So the width does not get fully narrow

| Link | Parallel resistance at the collector | Q<sub>L</sub> | 3 dB width | Rough S21 |
| --- | --- | --- | --- | --- |
| 2 turns | 1.08 kΩ | 11.5 | 620 kHz | about 23 dB |
| 4 turns | 724 Ω | 7.7 | 920 kHz | about 27 dB |
| 8 turns | 313 Ω | 3.3 | 2.1 MHz | about 27 dB |

The rough S21 is 1.89 × (parallel resistance / re′) / turns ratio, minus the input loss at 7 MHz (the drop of the base voltage from C<sub>π</sub> and the Miller effect, 4–6 dB).

**Upper limit of the output** (set by the Vce headroom of 3.9 V and by Ic × R; calculated values): 2 turns is limited by the voltage, 3.9 V → 0.34 V<sub>p</sub> into 50 Ω (about +0.6 dBm);
4 turns is 3.1 V → 0.54 V<sub>p</sub> (about +4.6 dBm); 8 turns is 1.35 V → 0.47 V<sub>p</sub> (about +3.4 dBm). **The upper limit of the output is also largest at 4 turns**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/21-tuned-load-link.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Tuned load (T37-2 23 t, 220 pF), link of 2/4/8 t
parts:
  J1: sma 2,4 mirror CH0
  C1: capacitor 3,4 5,4 10n
  R1: resistor 5,1 5,4 8k2
  R2: resistor 5,4 5,6 3k9
  Q1: npn 7,4
  Ct: capacitor 8,1 8,3 220p
  T1: transformer 10,2
  J2: sma 13,2 CH1
  Re: resistor 7,5 7,7 200
  Ce: capacitor 9,5 9,7 1u
  V1: vcc 5,1 5V
  G1: ground 2,5
  G2: ground 5,6
  G3: ground 7,7
  G4: ground 9,7
  G5: ground 11,4
  G6: ground 13,3
wires:
  - J1.1 -- 3,4
  - J1.2 -- 2,5
  - 5,1 -- 8,1
  - 5,4 -- Q1.B
  - Q1.C |- 8,3
  - Q1.E |- 7,5
  - 7,5 -- 9,5
  - 7,7 -- 9,7
  - 8,1 -| T1.A1
  - 8,3 -| T1.A2
  - T1.B1 |- 13,2 -- J2.1
  - T1.B2 -| 11,4
  - J2.2 -- 13,3
```

</details>

- The same form as Fig. 1 of 8-22, with T1 being 23 turns on a T37-2 (about 2.12 µH) and Ct 220 pF. The secondary (B1-B2) is rewound to **2, 4 and 8 turns** for three measurements
- The input coupling C1 is 10 nF (a leaded 0.1 µF part is close to self-resonance at 7 MHz; the X<sub>C</sub> of 10 nF at 7 MHz is 2.3 Ω).
  The emitter bypass Ce is a 1 µF multilayer ceramic (as in 8-20)
- The +5 V line is GND for AC, so the tuned circuit is effectively between the collector and GND. A DC current of 4.3 mA flows in the primary of T1, but
  a T37-2 (iron powder) does not saturate at this level

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/perfboard/21-tuned-load-link.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Perfboard (component side, rewind the link)
parts:
  J1: sma/female-edge a10 09
  BAT: battery d16 a16 5
  Cd: capacitor e15 e14 10u
  C1: capacitor c10 e10 10n
  R1: resistor j16 j12 8k2
  R2: resistor h10 h5 3k9
  Q1: transistor l9 k9 j9
  Re: resistor m8 m5 200
  Ce: capacitor n8 n5 1u
  Ct: capacitor m12 m15 220p
  T1: transformer/toroid n12 n15 r12 r9 T37-2 23t:4t
  J2: sma/female-edge x10 y9
wires:
  - d16 -- e16 red
  - e16 -- j16 red
  - j16 -- n16 red
  - e15 -- e16 red
  - n15 -- n16 red
  - m15 -- n15 red
  - a16 -- a14 black
  - a14 -- a11 black
  - a11 -- 011 black
  - e14 -- a14 black
  - a10 -- c10
  - e10 -- h10
  - h10 -- j10
  - j10 -- j9
  - j12 -- j10
  - k9 -- k12
  - k12 -- m12
  - m12 -- n12
  - l9 -- l8
  - l8 -- m8
  - m8 -- n8
  - r12 -- v12
  - v12 -- v10
  - v10 -- x10
  - 09 -- b9 black
  - b9 -- b5 black
  - b5 -- h5 black
  - h5 -- m5 black
  - m5 -- n5 black
  - n5 -- r5 black
  - r5 -- u5 black
  - r9 -- r5 black
  - y9 -- u9 black
  - u9 -- u5 black
```

</details>

- The same 7 × 5 cm board as 8-4 (landscape) with edge SMAs on the left and right. **The +5 V strip is row 16 (red) and the GND strip row 5 (black)**.
  The battery (BAT, 5 V) is at the top left, and Cd (10 µF) decouples the power supply
- The signal runs from left to right: J1 → C1 (10 nF) → base (j9). R1 (j16 → j12) comes from the +5 V strip, and R2 (h10 → h5) goes to the GND strip.
  Q1 is a TO-92 on a breakout board as in 8-4, with its pins at l9, k9, j9 to match the real part (1 = E, 2 = C, 3 = B)
- The collector (k9) goes up to k12 and on to m12 (Ct) and n12 (A2 of T1). A1 of T1 (n15) and the top of Ct (m15) go to the +5 V strip.
  **The secondary's B1 (r12) goes right through v12 → v10 to J2, and B2 (r9) to the GND strip**
- **Winding T1**: 23 turns of 0.32 mm UEW on a T37-2 (red iron-powder core, 9.5 mm outer diameter). The secondary goes over the primary in the same direction, 4 turns.
  **To change to 2 or 8 turns, rewind only the secondary and put it back in the same holes (r12, r9)**. Keep the wires short
- When winding the primary, do not spread it evenly over the whole circumference; **leave a little gap between the start and the end** (keep it to about 3/4 of the core). If the ends are close, the winding capacitance rises and f<sub>0</sub> drops
- 7 MHz is within the range of a perfboard (10 MHz or less). The GND strip is short, and the wire from the collector to T1 (k9 → n12) is kept to 3 holes

## Sweep settings

The instrument is the VNA (LiteVNA64). The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 3–15 MHz, 401 points (the shape of the peak and skirts). For the dip of the tuned circuit alone, 6.5–8.5 MHz, 401 points |
| Calibration | SOLT and THRU. **Put a 20 dB SMA pad on both the CH0 side and the CH1 side, and calibrate at the ends of the pads** (as in 8-20) |
| Display | Log Mag of S21 |

The gain is at most about 31 dB, so 20 dB on the CH0 side is enough (the base swing is 10 mV or less). If adding 10 dB more pad does not change S21, the measurement is small-signal.

**First, the tuned circuit alone** (primary of T1 + Ct, with the secondary left open) goes in series between CH0 and CH1 to look at the dip (the same measurement as Fig. 4 of 8-22).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/21-tuned-load-link.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: litevna64
sweep: 6.5M-8.5M 401
title: Fig. 3 Tuned circuit in series (dip at f0, Qu from width)
dut:
  - series L 2.12u cp 220p rp 15.3k
traces:
  - S21 logmag
markers:
  - 7.37M
  - 7.345M
  - 7.395M
```

</details>

- The bottom of the dip is f<sub>0</sub> = 7.37 MHz (calculated). The depth of −44 dB is the ratio of R<sub>p</sub> ≈ 15.3 kΩ (assuming Q<sub>u</sub> 150) to 100 Ω
- The points 3 dB up from the bottom are ±25 kHz (7.345 and 7.395 MHz). **A width of 49 kHz = f<sub>0</sub> / Q<sub>u</sub>** → Q<sub>u</sub> ≈ 150. A real T37-2 is about 150–200 at 7 MHz
- The A<sub>L</sub> of an iron-powder core is ±5–10 %, so f<sub>0</sub> should fall within 7.2–7.6 MHz. In the amplifier it drops by about 0.2 MHz (next section), so
  if the dip is at 7.3–7.5 MHz, insert it as it is. If it is off, change Ct to 180 pF or 270 pF (E12)

## Values to check

Calculated values (hybrid-π equivalent circuit, f<sub>T</sub> 80 MHz, h<sub>FE</sub> 200, coil Q<sub>u</sub> 150, coupling coefficient 1; S21 after including the pads in the calibration).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/graph/21-tuned-load-link.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 S21 (calc.), link 4t highest, 2t narrow, 8t wide
x: Frequency Hz log 3M..15M
y: S21 dB -10..30
lines:
  link 2 turns dB:
    - 3M 0.8
    - 3.289M 1.7
    - 3.607M 2.8
    - 3.955M 4.0
    - 4.336M 5.3
    - 4.755M 6.8
    - 5.213M 8.8
    - 5.586M 10.6
    - 5.716M 11.4
    - 5.85M 12.2
    - 5.986M 13.1
    - 6.125M 14.1
    - 6.268M 15.2
    - 6.414M 16.6
    - 6.563M 18.2
    - 6.716M 20.0
    - 6.873M 22.1
    - 7.033M 24.0
    - 7.07M 24.3
    - 7.196M 24.5
    - 7.364M 23.0
    - 7.536M 20.7
    - 7.711M 18.4
    - 7.891M 16.4
    - 8.075M 14.7
    - 8.263M 13.2
    - 8.455M 11.9
    - 8.652M 10.7
    - 8.854M 9.5
    - 9.06M 8.5
    - 9.934M 5.1
    - 10.89M 2.2
    - 11.94M -0.2
    - 13.1M -2.5
    - 14.36M -4.6
    - 15M -5.5
  link 4 turns dB:
    - 3M 6.8
    - 3.289M 7.8
    - 3.607M 8.8
    - 3.955M 10.0
    - 4.336M 11.3
    - 4.755M 12.8
    - 5.213M 14.7
    - 5.586M 16.5
    - 5.716M 17.2
    - 5.85M 18.0
    - 5.986M 18.8
    - 6.125M 19.7
    - 6.268M 20.8
    - 6.414M 21.9
    - 6.563M 23.2
    - 6.716M 24.6
    - 6.873M 25.9
    - 7.033M 26.9
    - 7.07M 27.0
    - 7.196M 27.0
    - 7.364M 26.2
    - 7.536M 24.8
    - 7.711M 23.2
    - 7.891M 21.6
    - 8.075M 20.1
    - 8.263M 18.8
    - 8.455M 17.5
    - 8.652M 16.4
    - 8.854M 15.3
    - 9.06M 14.4
    - 9.934M 11.0
    - 10.89M 8.2
    - 11.94M 5.7
    - 13.1M 3.5
    - 14.36M 1.4
    - 15M 0.5
  link 8 turns dB:
    - 3M 12.7
    - 3.289M 13.7
    - 3.607M 14.7
    - 3.955M 15.8
    - 4.336M 17.0
    - 4.755M 18.4
    - 5.213M 20.1
    - 5.586M 21.5
    - 5.716M 22.0
    - 5.85M 22.5
    - 5.986M 23.0
    - 6.125M 23.6
    - 6.268M 24.1
    - 6.414M 24.6
    - 6.563M 25.1
    - 6.716M 25.4
    - 6.873M 25.7
    - 7.033M 25.8
    - 7.07M 25.8
    - 7.196M 25.7
    - 7.364M 25.4
    - 7.536M 25.0
    - 7.711M 24.4
    - 7.891M 23.7
    - 8.075M 23.0
    - 8.263M 22.2
    - 8.455M 21.4
    - 8.652M 20.6
    - 8.854M 19.8
    - 9.06M 19.1
    - 9.934M 16.3
    - 10.89M 13.7
    - 11.94M 11.4
    - 13.1M 9.3
    - 14.36M 7.3
    - 15M 6.4
notes:
  - mark 7.07M
  - band 7M 7.2M: 7 MHz band
```

</details>

| Link | Peak | Peak frequency | 3 dB width | Q<sub>L</sub> | S21 at 7.07 MHz | S21 at 10 MHz |
| --- | --- | --- | --- | --- | --- | --- |
| 2 turns | 24.6 dB | 7.15 MHz | 6.83–7.47 MHz (640 kHz) | 11.2 | 24.3 dB | 4.9 dB |
| 4 turns | **27.1 dB** | 7.13 MHz | 6.66–7.61 MHz (960 kHz) | 7.5 | 27.0 dB | 10.8 dB |
| 8 turns | 25.8 dB | 7.03 MHz | 5.92–8.12 MHz (2.2 MHz) | 3.2 | 25.8 dB | 16.1 dB |

- **The peak is highest at 4 turns**; 2 turns is 2.5 dB lower and 8 turns 1.3 dB lower. As the matching equation says, the top is where the reflected resistance (1.65 kΩ) is close to the parallel resistance on the transistor side (about 1.3 kΩ)
- **The fewer the turns, the narrower the width** (640 kHz → 960 kHz → 2.2 MHz), but 2 turns stops at a Q<sub>L</sub> of 11. The coil's Q<sub>u</sub> of 150 cannot be put to use (the reason is in [side note: why the Q of 8-21 levels off at 11 (in Japanese)](../../../03-nanovna/08-amplifiers/21-q-limit/README.md))
- The peak drops from 7.37 MHz (the tuned circuit alone) to 7.03–7.15 MHz. This is the part that C<sub>ob</sub> (2 pF) and the Miller effect add to the 220 pF,
  plus the part of the secondary's 50 Ω reflected into the primary. The heavier the reflection (8 turns), the more it drops
- Read at the same 7.07 MHz, the values are 24.3, 27.0 and 25.8 dB. **7–10 dB higher than the resistor load of 8-20 (17 dB at 7 MHz)**. This is what the tuned circuit gains by making 50 Ω look like 400 Ω to 7 kΩ
- If the real f<sub>T</sub> is 200 MHz, the peaks are 29.0, 31.2 and 29.5 dB (the fT 200 columns). **4 turns is highest at either f<sub>T</sub>**, and the order of the widths does not change
- After measuring, put the Touchstone file next to the exercise file and overlay it on Fig. 3 with `data:` (the amplifier itself cannot be drawn with `dut:`, so compare S21 with the table and Fig. 4)

## Why Q levels off at 11

Q<sub>L</sub> stops at 11 even when the link is reduced because the feedback through the collector-base capacitance C<sub>ob</sub> acts as if a resistance of about 1.5 kΩ were connected in parallel with the collector. The calculation is split out into [side note: why the Q of 8-21 levels off at 11 (in Japanese)](../../../03-nanovna/08-amplifiers/21-q-limit/README.md). To raise the Q, change to common base, a cascode or neutralization.

## Verification with LTspice

`sim/21-tuned-load-link-tank.cir` runs the `dut:` model of Fig. 3 through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 7.370 MHz | S21 | −43.75 dB | −43.75 dB | Agrees |
| Fig. 3 | 7.345 MHz | S21 | −40.57 dB | −40.57 dB | Agrees |
| Fig. 3 | 7.395 MHz | S21 | −40.42 dB | −40.42 dB | Agrees |

All three points agree with the readings in the figure.

The amplifier's S21 cannot be expressed with `dut:` (it contains a transistor), so `sim/21-tuned-load-link-2t.cir`, `-4t.cir` and `-8t.cir` were solved with the same hybrid-π model as 8-1
(f<sub>T</sub> 80 MHz, C<sub>π</sub> 327 pF). Fig. 4 and the table above are those values. `-2t-ft200.cir` and the others are the f<sub>T</sub> 200 MHz versions with C<sub>π</sub> set to 129 pF.
The toroid is an ideal transformer with a coupling coefficient of 1, with the coil loss R<sub>p</sub> 15.3 kΩ added in parallel. These are not measurements.

| Link | Peak (rough value in the text) | Peak (LTspice, fT 80 MHz) | Peak (LTspice, fT 200 MHz) | 3 dB width (equation in the text) | 3 dB width (LTspice, fT 80) | 3 dB width (LTspice, fT 200) |
| --- | --- | --- | --- | --- | --- | --- |
| 2 turns | about 23 dB | 24.6 dB (7.15 MHz) | 29.0 dB (6.97 MHz) | 620 kHz | 640 kHz | 540 kHz |
| 4 turns | about 27 dB | 27.1 dB (7.13 MHz) | 31.2 dB (6.95 MHz) | 920 kHz | 960 kHz | 830 kHz |
| 8 turns | about 27 dB | 25.8 dB (7.03 MHz) | 29.5 dB (6.90 MHz) | 2.1 MHz | 2.2 MHz | 2.0 MHz |

</details>

With the equation in the text (1.5 kΩ in parallel with the collector), the widths agree within 5 %. Only the peak height for 8 turns is about 1 dB below the rough value (the roughness of taking the input loss as a flat 4–6 dB).
At f<sub>T</sub> 200 MHz, C<sub>π</sub> is smaller and the base voltage drops less, so every peak is about 4 dB higher.
The voltage at the base (V(b) / Vs) at 7.07 MHz is −6.5 dB (2 turns), −5.4 dB (4 turns) and −4.2 dB (8 turns). It is 4–6 dB down from the −0.5 dB at low frequencies,
and this is what the text calls the "input loss".

## Sources

Original work. The common stage and the equivalent circuit are from 8-1 and 8-20 (the tuned load from 8-22), and the A<sub>L</sub> of the T37-2 (4.0 nH/turn²) is the same value as in 4-14 and in the section "Part shapes and frequency ranges" (部品の形と周波数の範囲) of 01-circuits/rules.md.
The condition for maximum power at a match (reflected resistance = parallel resistance of the source) is common material in AC circuit textbooks.

See also: [Impedance matching (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/インピーダンス整合), [Q factor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Q値), [Miller effect (Wikipedia)](https://en.wikipedia.org/wiki/Miller_effect), [Toroidal inductors and transformers (Wikipedia)](https://en.wikipedia.org/wiki/Toroidal_inductors_and_transformers)
