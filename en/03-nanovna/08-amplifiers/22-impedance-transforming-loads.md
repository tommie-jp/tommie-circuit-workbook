---
book: nanovna
chapter: 8
id: 8-22
title: Making 50 Ω Look High with the Collector Load — Comparing the S21 Gain and Bandwidth of an LC Tuned Circuit and a Broadband Transformer (1.9 MHz Band)
tier: 100
source: 自作
board: BB
device: LV64
ja: 621b4dc314d23f50cad519487de1502b7b67c9e0
---

# 8-22 Making 50 Ω Look High with the Collector Load — Comparing the S21 Gain and Bandwidth of an LC Tuned Circuit and a Broadband Transformer (1.9 MHz Band)

Replace the collector load of the stage of 8-20 (2SC1815 common emitter, Ic ≈ 4.3 mA) with an **LC tuned circuit** and a **broadband transformer**, and compare S21.
The resistor and the choke of 8-20 connect straight to 50 Ω, so their gain stayed at 22–23 dB.

- **The only way to raise the gain is to raise the resistance seen from the collector, and that is the job of the transformer and the tuned circuit**. They make 50 Ω look like a high resistance by the square of the turns ratio (impedance transformation). The tuned circuit has a higher gain in return for a narrower band
- The frequency is the 1.9 MHz band (1.8–1.9 MHz, the 160 m band). It is below 3 MHz, so it can be built on a breadboard

> **The figures of this exercise are values calculated from an ideal model (the same hybrid-π (pi) equivalent circuit as 8-1). They have not been measured on hardware.**

## Equations checked in this experiment

The common stage, re′ ≈ 6.05 Ω and the 1.89 times (+5.5 dB) at the base are the same as in 8-20. The collector voltage gain Av = R<sub>L</sub>′ / re′ is also the same, and the voltage at the
secondary (50 Ω side) of the transformer or tuned circuit is Av / n, divided by the turns ratio n. So **the rough guide for S21 = 20 log (1.89 × Av / n)**.

| Load | R<sub>L</sub>′ seen from the collector | Av | n | Rough S21 | DC voltage drop | Bandwidth (calculated) |
| --- | --- | --- | --- | --- | --- | --- |
| C LC tuned (14 turns on FT37-61 + 680 pF, 3-turn link) | 50 × 4.67² = 1.09 kΩ, with the coil loss 12.9 kΩ and r<sub>o</sub> 23 kΩ in parallel, **963 Ω** | 159 | 4.67 | 36.2 dB | 0 V | narrow. Q<sub>L</sub> = 963 / 126 = 7.6 → 3 dB width about 250 kHz |
| D broadband transformer (12:6 turns on FT37-43) | 50 × 2² = 200 Ω (∥ 23 kΩ) | 32.8 | 2 | 29.8 dB | 0 V | the bottom starts at 530 kHz, where the X<sub>L</sub> of the primary (60 µH) = 200 Ω. The top is set by f<sub>T</sub> |

- For C, **the tuned circuit (14 turns on FT37-61 = about 10.8 µH, 680 pF) has f<sub>0</sub> = 1 / (2π√(LC)) ≈ 1.857 MHz**.
  The coil loss is R<sub>p</sub> = Q<sub>u</sub> × X<sub>L</sub> ≈ 12.9 kΩ, assuming Q<sub>u</sub> ≈ 100 (measure the real part with the method of 4-14).
  **The Q<sub>L</sub> of the load = R<sub>L</sub>′ / X<sub>L</sub>**, and the 3 dB width is f<sub>0</sub> / Q<sub>L</sub>

**Upper limit of the output** (set the same way as in 8-20; calculated values):

| Load | Upper limit of the collector amplitude | Amplitude into 50 Ω | Power |
| --- | --- | --- | --- |
| D broadband transformer | Ic × 200 Ω = 0.86 V | 0.43 V<sub>p</sub> | about +2.7 dBm |
| C LC tuned | Ic × 963 Ω = 4.1 V and the Vce headroom 3.9 V are almost the same → 3.9 V | 0.84 V<sub>p</sub> | about +8.5 dBm |

The power that can be taken out is largest when R<sub>L</sub>′ = 3.9 V / 4.3 mA ≈ 900 Ω, where the current and voltage limits apply at the same time
(½ × 4.3 mA × 3.9 V ≈ 8.4 mW, +9.2 dBm). **The 963 Ω of C is almost that value** — the turns ratio of a tuned load sets not only the gain but also the upper limit of the output
(8-21 varies the turns ratio).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/22-impedance-transforming-loads-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Tuned load (FT37-61 14 t + 680 pF, 3 t link to 50 Ω)
parts:
  J1: sma 2,4 mirror CH0
  C1: capacitor 3,4 5,4 0.1u
  R1: resistor 5,1 5,4 8k2
  R2: resistor 5,4 5,6 3k9
  Q1: npn 7,4
  Ct: capacitor 8,1 8,3 680p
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

- The primary of T1 (A1-A2, 14 turns, about 10.8 µH) and Ct (680 pF) form the tuned circuit. One end of the primary is at +5 V and the other at the collector.
  **The +5 V line is GND for AC** (it is tied down by the power supply capacitor), so the tuned circuit is effectively between the collector and GND
- The secondary (B1-B2, a 3-turn link) goes to the 50 Ω CH1 (turns ratio 14:3).
  **The fewer the link turns, the higher the resistance seen from the collector, the higher the gain and the narrower the band** (8-21)
- No coupling capacitor C2 is needed (the transformer blocks DC)

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/22-impedance-transforming-loads-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 Transformer load (FT37-43 12:6 t, 4:1, 50 Ω to 200 Ω)
parts:
  J1: sma 2,4 mirror CH0
  C1: capacitor 3,4 5,4 0.1u
  R1: resistor 5,1 5,4 8k2
  R2: resistor 5,4 5,6 3k9
  Q1: npn 7,4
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

- Ct is removed from Fig. 1, and T1 is changed to **12:6 turns on an FT37-43 (a high-permeability ferrite)**. The primary is about 60 µH, and
  its X<sub>L</sub> at 1.9 MHz ≈ 720 Ω. That is well above the reflected 200 Ω, so the transformation ratio is close to the square of the turns ratio (4:1)
- It is not tuned, so it looks like the same 200 Ω from the hundreds of kHz up to the tens of MHz (the bottom is set by the X<sub>L</sub> of the primary, the top by the winding capacitance and f<sub>T</sub>).
  **A standard in home-built radio for raising the gain while keeping the band wide** (the bidirectional amplifier of the BITX, the driver stage of a QRP transmitter and so on)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/breadboard/22-impedance-transforming-loads.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Tuned load (drop Ct, swap T1 for xfmr load)
board: half
parts:
  PS:
    type: device
    at: top
    label: PSU 5V
    pins: [+5V, GND]
  VNA:
    type: device
    at: top
    label: VNA (cables with 20 dB pads)
    pins: [CH0, GND, CH1]
  C1: capacitor/ceramic c2 c7 100n
  R1: resistor b7 b11 8k2
  Q1: transistor g7(B) g8(C) g9(E) 2SC1815 cap=left
  R2: resistor i7 i3 3k9
  Re: resistor i9 i13 200
  Ce: capacitor/ceramic h9 h13 1u cap=above:1,0
  T1: transformer/toroid e15(A2) e18(A1) e21(B1) e24(B2) FT37-61 14t:3t
  Ct: capacitor/ceramic b15 b18 680p
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t1 black
  - VNA.GND -- -t3 black
  - VNA.CH0 -- a2 orange
  - VNA.CH1 -- a21 blue
  - +t11 -- a11 red
  - +t18 -- a18 red
  - -t24 -- a24 black
  - -t30 -- -b30 black
  - j3 -- -b3 black
  - j13 -- -b13 black
  - e7 -- f7 orange
  - e8 -- f8 gray
  - d8 -- d15 gray
```

</details>

- The common stage is the same as Fig. 2 of 8-20, and the load changes to **T1 (an FT37-61 toroid) and Ct (680 pF)**
- **Winding T1**: 14 turns of 0.32 mm polyurethane wire (UEW) on an FT37-61 (gray ferrite, 9.5 mm outer diameter).
  The number of turns is the number of times the wire passes through the inside of the core. The 3-turn link is wound over the primary **in the same direction**, with the starts (A1, B1) together.
  Scrape the insulation off the wires and tin them; if they are thin and pull out easily, join on 0.5 mm tinned wire
- **For the transformer load of Fig. 3, pull out Ct and replace T1 with one wound 12:6 turns on an FT37-43 (same outer diameter, gray)** (the order of the wires is the same)
- The spread of A<sub>L</sub> (±25 %) moves f<sub>0</sub> by ±12 %. **Before inserting them, measure T1 and Ct alone with the method of Fig. 4**; if it is low, change Ct to 560 pF, if high to 820 pF (both E12), or add or remove one turn of the primary
- The stray capacitance of the breadboard (a few pF between columns) is small compared with 680 pF, and f<sub>0</sub> hardly moves

## Sweep settings

The instrument is the VNA (LiteVNA64). The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 100 kHz–30 MHz, 201 points (the same range as the loads of 8-20). Look again at the peak of the tuned load with 1.5–2.2 MHz, 351 points |
| Calibration | SOLT and THRU. **Put a 20 dB SMA pad on the CH0 side and a 20 dB SMA pad on the CH1 side, and calibrate at the ends of the pads** (take THRU with the two pads connected directly). For the tuned load, make the CH0 side 30 dB |
| Display | Log Mag of S21 |

The reason for the two pads is the same as in 8-20. The tuned load has a gain of 34 dB, so make the CH0 side 30 dB to keep the base at 10 mV or less. **The pads are included in the calibration, so the S21 reading is the amplifier gain as it is**.

**Before inserting the load, measure the tuned circuit (primary of T1 + Ct) alone**. Put **in series** between CH0 and CH1, the Z of the parallel resonance is largest at f<sub>0</sub> and makes a deep dip.
The width 3 dB up from the bottom of the dip is f<sub>0</sub> / Q<sub>u</sub>, so the coil's Q<sub>u</sub> can be read too.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/22-impedance-transforming-loads.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: litevna64
sweep: 1.5M-2.2M 351
title: Fig. 4 Tuned circuit in series (dip at f0, Qu from width)
dut:
  - series L 10.8u cp 680p rp 12.9k
traces:
  - S21 logmag
markers:
  - 1.857M
  - 1.848M
  - 1.866M
```

</details>

- The bottom of the dip is f<sub>0</sub> = 1.857 MHz (calculated). The depth of −42 dB is the ratio of R<sub>p</sub> ≈ 12.9 kΩ (assuming Q<sub>u</sub> 100) to 100 Ω (the 50 Ω on each side)
- The points 3 dB up from the bottom are ±9 kHz (1.848 and 1.866 MHz). **A width of 18.6 kHz = f<sub>0</sub> / Q<sub>u</sub>** → Q<sub>u</sub> ≈ 100. Real mix 61 is about 100–150 at 1.9 MHz
- **If f<sub>0</sub> is set here, the peak in the amplifier drops only 1–2 % from the transistor capacitances**

## Values to check

Calculated values (the same model as 8-20; S21 after including the pads in the calibration).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/graph/22-impedance-transforming-loads.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 S21, loads A-D (calc.), C tall and narrow, D wide
x: Frequency Hz log 100k..30M
y: S21 dB -25..40
lines:
  A resistor dB:
    - 100k 21.7
    - 133.4k 21.9
    - 177.8k 21.9
    - 237.1k 22.0
    - 316.2k 22.0
    - 421.7k 22.0
    - 562.3k 22.0
    - 749.9k 21.9
    - 1M 21.9
    - 1.334M 21.8
    - 1.778M 21.5
    - 1.857M 21.5
    - 2.371M 21.2
    - 3.162M 20.6
    - 4.217M 19.8
    - 5.623M 18.6
    - 7.499M 17.0
    - 10M 15.1
    - 13.34M 13.0
    - 17.78M 10.8
    - 23.71M 8.4
    - 30M 6.5
  B choke dB:
    - 100k 22.4
    - 133.4k 22.9
    - 177.8k 23.2
    - 237.1k 23.3
    - 316.2k 23.4
    - 421.7k 23.4
    - 562.3k 23.4
    - 749.9k 23.4
    - 1M 23.3
    - 1.334M 23.2
    - 1.778M 23.0
    - 1.857M 23.0
    - 2.371M 22.6
    - 3.162M 22.1
    - 4.217M 21.2
    - 5.623M 20.0
    - 7.499M 18.4
    - 10M 16.6
    - 13.34M 14.5
    - 17.78M 12.2
    - 23.71M 9.8
    - 30M 7.9
  C tuned dB:
    - 100k -7.5
    - 133.4k -4.8
    - 177.8k -2.2
    - 237.1k 0.4
    - 316.2k 3.0
    - 421.7k 5.7
    - 562.3k 8.6
    - 749.9k 11.8
    - 1M 15.7
    - 1.334M 21.6
    - 1.445M 24.0
    - 1.514M 25.8
    - 1.585M 27.9
    - 1.66M 30.4
    - 1.738M 33.1
    - 1.82M 34.5
    - 1.857M 34.1
    - 1.905M 32.9
    - 1.995M 30.0
    - 2.089M 27.5
    - 2.188M 25.3
    - 2.291M 23.5
    - 2.399M 22.0
    - 3.162M 15.3
    - 4.217M 10.4
    - 5.623M 6.0
    - 7.499M 1.6
    - 10M -2.9
    - 13.34M -7.5
    - 17.78M -12.3
    - 23.71M -17.2
    - 30M -21.2
  D transformer dB:
    - 100k 14.6
    - 133.4k 17.1
    - 177.8k 19.5
    - 237.1k 21.7
    - 316.2k 23.7
    - 421.7k 25.4
    - 562.3k 26.7
    - 749.9k 27.6
    - 1M 28.2
    - 1.334M 28.5
    - 1.778M 28.5
    - 1.857M 28.4
    - 2.371M 28.2
    - 3.162M 27.5
    - 4.217M 26.5
    - 5.623M 25.2
    - 7.499M 23.4
    - 10M 21.4
    - 13.34M 19.3
    - 17.78M 16.9
    - 23.71M 14.5
    - 30M 12.5
notes:
  - mark 1.857M
  - mark 10M
  - band 1.8M 1.9M: 1.9 MHz band
```

</details>

| Load | 1 MHz | 1.857 MHz | 5 MHz | 10 MHz | 30 MHz | Peak, 3 dB width |
| --- | --- | --- | --- | --- | --- | --- |
| A resistor 270 Ω (8-20) | 21.9 dB | 21.5 dB | 19.1 dB | 15.1 dB | 6.5 dB | flat |
| C LC tuned | 15.7 dB | 34.1 dB | 7.8 dB | −2.9 dB | −21.2 dB | **34.5 dB, 1.82 MHz**. 3 dB width 1.69–1.95 MHz (257 kHz, Q<sub>L</sub> ≈ 7.1) |
| D broadband transformer | 28.2 dB | 28.4 dB | 25.8 dB | 21.4 dB | 12.5 dB | 28.5 dB, 1.5 MHz. 3 dB width 0.43–5.3 MHz |

- **D is 6.5 dB higher than A of 8-20**. This is what the 2:1 turns ratio gains by making 50 Ω look like 200 Ω (it agrees with the estimate 200 / 42 = 4.7 times = 6.8 dB). The shape is the same as A, and the bottom falls off at 430 kHz
- **C is 34.5 dB at the peak, 13 dB higher than A, but at 10 MHz it is 18 dB lower than A**. A tuned circuit buys "gain" and "selectivity" at the same time.
  The peak is at 1.82 MHz rather than 1.857 MHz because the capacitance of C<sub>ob</sub> and the Miller effect adds to the 680 pF (2 %).
  It is 1.7 dB below the rough 36.2 dB because the Miller effect loads the base input and the voltage at the base falls from 1.89 times to 1.6 times
- After measuring, put the Touchstone file next to the exercise and overlay it on Fig. 4 with `data:` (compare the amplifier's S21 with the table and Fig. 5)

## Verification with LTspice

`sim/22-impedance-transforming-loads-tank.cir` runs the `dut:` model of Fig. 4 through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 4 | 1.857 MHz | S21 | −42.28 dB | −42.28 dB | Agrees |
| Fig. 4 | 1.848 MHz | S21 | −39.21 dB | −39.21 dB | Agrees |
| Fig. 4 | 1.866 MHz | S21 | −39.40 dB | −39.40 dB | Agrees |

The amplifier's S21 was solved with the same hybrid-π model as 8-20 in `sim/22-impedance-transforming-loads-tuned.cir` and `-transformer.cir` (Fig. 5 and the table in "Values to check" are those values). The toroid is an ideal transformer with a coupling coefficient of 1, with the coil loss (R<sub>p</sub>) added in parallel.

| Load | Rough S21 (equation in the text) | LTspice (1.857 MHz) | Verdict |
| --- | --- | --- | --- |
| C LC tuned | 36.2 dB (peak) | 34.5 dB (peak, 1.82 MHz) | 1.7 dB lower. The part from the input being loaded by the Miller effect (text) |
| D broadband transformer | 29.8 dB | 28.4 dB | Agrees (1.4 dB lower, from r<sub>o</sub> and f<sub>T</sub>) |

</details>

Even with f<sub>T</sub> at 200 MHz (C<sub>π</sub> 129 pF), the value at 1.857 MHz changes by no more than 1 dB (within +0.5 dB for D, +0.8 dB for C; the fall-off above 5 MHz changes a lot).

## Sources

Original work. The common stage and the equivalent circuit are from 8-1 and 8-20, and the A<sub>L</sub> of the toroidal cores is the same value as in 4-14 (FT37-61 55 nH/turn², FT37-43 420 nH/turn², both ±25 %).

See also: [Impedance matching (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/インピーダンス整合), [Toroidal inductors and transformers (Wikipedia)](https://en.wikipedia.org/wiki/Toroidal_inductors_and_transformers)
