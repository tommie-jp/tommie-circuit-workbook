---
book: nanovna
chapter: 8
id: 8-20
title: Swapping the Collector Load — Comparing the S21 Gain and Bandwidth of a Resistor and a Choke (1.9 MHz Band)
tier: 100
source: 自作
board: BB
device: LV64
ja: 00c9a3034fcf92577dc981f458f24213ab518f8c
---

# 8-20 Swapping the Collector Load — Comparing the S21 Gain and Bandwidth of a Resistor and a Choke (1.9 MHz Band)

Take the common-emitter stage of 8-1 (2SC1815, Ic ≈ 4.3 mA) as it is, **swap only the collector load**, and compare S21.
The collector loads that appear in home-built radio fall into roughly four kinds: **resistor**, **RF choke (RFC)**, **LC tuned circuit** and **broadband transformer**.
The choice sets the gain, the bandwidth and the upper limit of the output. This exercise compares a resistor and a choke connected straight to 50 Ω.
The LC tuned circuit and the broadband transformer, which make 50 Ω look like a high resistance to raise the gain, are split out into 8-22.

- The output connects straight to the 50 Ω VNA. **With the resistor and with the choke, the load seen from the collector is close to 50 Ω in both cases**, and the gain stays at 22–23 dB. The differences are the DC voltage drop (the upper limit of the amplitude) and the lower end of the band
- The frequency is the 1.9 MHz band (1.8–1.9 MHz, the 160 m band). It is below 3 MHz, so it can be built on a breadboard

> **The figures of this exercise are values calculated from an ideal model (the same hybrid-π (pi) equivalent circuit as 8-1). They have not been measured on hardware.**

## Equations checked in this experiment

The common stage is the same as in 8-1: Vcc = 5 V, R1 = 8.2 kΩ, R2 = 3.9 kΩ, Re = 200 Ω, Ic ≈ 4.3 mA,
**re′ = 26 mV / Ic ≈ 6.05 Ω**. The base input (R1 ∥ R2 ∥ h<sub>FE</sub>re′ ≈ 830 Ω) is much higher than 50 Ω, so
almost twice the wave coming from CH0 (1.89 times, +5.5 dB) appears at the base.

With R<sub>L</sub>′ the AC load seen from the collector, **the collector voltage gain is Av = R<sub>L</sub>′ / re′**. Since the output connects straight to 50 Ω,
**the rough guide for S21 = 20 log (1.89 × Av)**.

| Load | R<sub>L</sub>′ seen from the collector | Av | Rough S21 | DC voltage drop | Bandwidth (calculated) |
| --- | --- | --- | --- | --- | --- |
| A resistor Rc 270 Ω | 270 ∥ 50 = 42 Ω | 7.0 | 22.4 dB | 1.2 V (Rc × Ic) | wide. The top falls off with f<sub>T</sub> (8-1) |
| B choke RFC 100 µH | 1.2 kΩ ∥ 50 = 48 Ω (X<sub>L</sub> = 1.2 kΩ at 1.9 MHz) | 7.9 | 23.5 dB | 0 V | the bottom starts at 80 kHz, where X<sub>L</sub> = 50 Ω. The top is set by f<sub>T</sub> and self-resonance (about 9 MHz) |

- A is 8-1 itself. **B only replaces Rc with an inductor**; at 1.9 MHz, X<sub>L</sub> = 2π × 1.9 MHz × 100 µH ≈ 1.2 kΩ is in parallel with 50 Ω, so the gain is almost the same as A.
  The difference is DC — the inductor drops no voltage, so the collector sits at 5 V and has more room for amplitude

**Upper limit of the output**: the collector current cannot go below 0 (a limit of Ic × R<sub>L</sub>′), and the voltage can swing only as far as the Vce headroom (5 − 0.86 − 0.2 ≈ 3.9 V). The smaller one is the limit (calculated values).

| Load | Upper limit of the collector amplitude | Amplitude into 50 Ω | Power |
| --- | --- | --- | --- |
| A resistor | Ic × 42 Ω = 0.18 V (set by the current) | 0.18 V<sub>p</sub> | about −5 dBm |
| B choke | Ic × 50 Ω = 0.22 V (set by the current; the 3.9 V voltage headroom cannot be used) | 0.22 V<sub>p</sub> | about −3 dBm |

A and B are limited by the current and cannot use up the voltage headroom. The load that does use it up (about 900 Ω) is the tuned load of 8-22.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/20-collector-loads-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Resistor load (Rc 270 Ω, same stage as 8-1)
parts:
  J1: sma 2,3 mirror CH0
  C1: capacitor 3,3 5,3 0.1u
  R1: resistor 5,1 5,3 8k2
  R2: resistor 5,3 5,5 3k9
  Q1: npn 7,3
  Rc: resistor 7,1 7,2 270
  C2: capacitor 7,2 9,2 0.1u
  Re: resistor 7,4 7,6 200
  Ce: capacitor 9,4 9,6 1u
  J2: sma 11,2 CH1
  V1: vcc 5,1 5V
  G1: ground 2,4
  G2: ground 5,5
  G3: ground 7,6
  G4: ground 9,6
  G5: ground 11,3
wires:
  - J1.1 -- 3,3
  - J1.2 -- 2,4
  - 5,1 -- 7,1
  - 5,3 -- Q1.B
  - Q1.C |- 7,2
  - Q1.E |- 7,4
  - 7,4 -- 9,4
  - 7,6 -- 9,6
  - 9,2 -- 11,2 -- J2.1
  - J2.2 -- 11,3
```

</details>

- The same as the stage of 8-1 (R1, R2, Re, Rc). The difference is that the emitter bypass Ce is changed from a 10 µF electrolytic to a **1 µF multilayer ceramic**
  (at MHz the ESL of an electrolytic takes effect and it no longer bypasses; 1 µF is 0.08 Ω at 1.9 MHz)
- The output attenuator that was on the board in 8-1 becomes, in this exercise, an **SMA pad at the end of the cable**, included in the calibration ("Sweep settings").
  So the S21 reading is the amplifier gain as it is
- The outer shells of J1 and J2 are GND. The power supply is drawn with the +5 V symbol; on the breadboard it goes into the top rail

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/20-collector-loads-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 Choke load (RFC 100 µH)
parts:
  J1: sma 2,3 mirror CH0
  C1: capacitor 3,3 5,3 0.1u
  R1: resistor 5,1 5,3 8k2
  R2: resistor 5,3 5,5 3k9
  Q1: npn 7,3
  RFC: inductor 7,1 7,2 100u l=$\mathrm{RFC}$
  C2: capacitor 7,2 9,2 0.1u
  Re: resistor 7,4 7,6 200
  Ce: capacitor 9,4 9,6 1u
  J2: sma 11,2 CH1
  V1: vcc 5,1 5V
  G1: ground 2,4
  G2: ground 5,5
  G3: ground 7,6
  G4: ground 9,6
  G5: ground 11,3
wires:
  - J1.1 -- 3,3
  - J1.2 -- 2,4
  - 5,1 -- 7,1
  - 5,3 -- Q1.B
  - Q1.C |- 7,2
  - Q1.E |- 7,4
  - 7,4 -- 9,4
  - 7,6 -- 9,6
  - 9,2 -- 11,2 -- J2.1
  - J2.2 -- 11,3
```

</details>

- Rc is simply replaced with a 100 µH axial inductor (the same part as in the bias tee of 8-4). **It passes DC (the collector is at 5 V) and is a high Z of 1.2 kΩ for AC**, so it hands the current to the 50 Ω load
- A 100 µH axial inductor has a self-resonance around 9 MHz (Fig. 3 of 8-4). Above that it looks like a capacitor (about 3 pF) rather than an inductor, but
  it is still 1.8 kΩ at 30 MHz, so within the range of this exercise it does not get in the way of the load. **The upper limit of the choke is reached by the f<sub>T</sub> of the transistor before the self-resonance**

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/breadboard/20-collector-loads.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Resistor load (Rc → RFC gives choke load)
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
  Rc: resistor b15 b19 270 cap=below:1,0
  C2: capacitor/ceramic e15 e21 100n
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t1 black
  - VNA.GND -- -t3 black
  - VNA.CH0 -- a2 orange
  - VNA.CH1 -- a21 blue
  - +t11 -- a11 red
  - +t19 -- a19 red
  - -t30 -- -b30 black
  - j3 -- -b3 black
  - j13 -- -b13 black
  - e7 -- f7 orange
  - e8 -- f8 gray
  - d8 -- d15 gray
```

</details>

- On the left is the common stage (C1, R1, R2, Q1, Re, Ce), and **from column 15 to the right is the load**. The gray wire (column 8 → 15) carries the collector to the load.
  At 1.9 MHz a wire 7 holes long (18 mm) is no problem
- **For the choke load of Fig. 3, just replace Rc (columns 15–19) with a 100 µH axial inductor**. C2 and the wires stay as they are
- Q1 is a 2SC1815 (E, C, B from the left with the flat face toward you). The figure has B, C, E in columns 7, 8, 9, so **insert it with the flat face away from you**
- The power supply is the 5 V at the top left (USB, or 4.5 V from 3 batteries). It goes into the top + rail, and red wires come down vertically from columns 11 and 19 to R1 and Rc.
  GND is the top and bottom − rails (joined at column 30)
- The VNA's CH0 (orange) goes to column 2 (left of C1) and CH1 (blue) to column 21 (right of C2). **Both with a 20 dB pad on the end of the cable**
  ("Sweep settings"). The GND of CH0 (black) goes to the − rail. The cable shells and the power supply GND are joined by this one wire
- The black wire across the top and bottom − rails (column 30) and the GND of R2 and Re (columns 3, 13) go to the bottom − rail

## Sweep settings

The instrument is the VNA (LiteVNA64). The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 100 kHz–30 MHz, 201 points (the same range as the loads of 8-22) |
| Calibration | SOLT and THRU. **Put a 20 dB SMA pad on the CH0 side and a 20 dB SMA pad on the CH1 side, and calibrate at the ends of the pads** (take THRU with the two pads connected directly) |
| Display | Log Mag of S21 |

**Why two pads**: the 20 dB on the CH0 side keeps the base swing to a few mV so the measurement is small-signal (as in 8-4;
if adding 10 dB more pad does not change the S21 reading, the measurement is small-signal). The 20 dB on the CH1 side keeps the amplifier output, which is stronger than
the VNA's own output, from reaching the upper limit of CH1 (0-3). **The pads are included in the calibration, so the S21 reading is the amplifier gain as it is**.

The amplifier's S21 cannot be drawn with the vna fence's `dut:` (it contains a transistor), so the S21 that should appear is shown by calculation in Fig. 4 under "Values to check".

## Values to check

Calculated values (hybrid-π equivalent circuit, f<sub>T</sub> 80 MHz, h<sub>FE</sub> 200; S21 after including the pads in the calibration).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/graph/20-collector-loads.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 S21 (calc.), choke load 1.5 dB above resistor
x: Frequency Hz log 100k..30M
y: S21 dB 0..30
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
notes:
  - mark 1.857M
  - mark 10M
  - band 1.8M 1.9M: 1.9 MHz band
```

</details>

| Load | 1 MHz | 1.857 MHz | 5 MHz | 10 MHz | 30 MHz | Peak, 3 dB width |
| --- | --- | --- | --- | --- | --- | --- |
| A resistor 270 Ω | 21.9 dB | 21.5 dB | 19.1 dB | 15.1 dB | 6.5 dB | flat (the top falls off with f<sub>T</sub>, as in 8-1) |
| B choke 100 µH | 23.3 dB | 23.0 dB | 20.5 dB | 16.6 dB | 7.9 dB | flat. 1.5 dB higher than A (no 270 Ω in parallel) |

- **A and B are almost the same curve**. As long as the output connects straight to 50 Ω, the kind of load does not change the gain. The value of B is that it has no DC voltage drop (the upper limit of the output rises by 2 dB), and the power consumption
- If the real f<sub>T</sub> is higher than 80 MHz, every load falls off more gently above 5 MHz (8-1). The value at 1.9 MHz hardly changes
- After measuring, put the Touchstone file next to the exercise file and compare S21 with the table and Fig. 4

## Verification with LTspice

The amplifier's S21 cannot be expressed with `dut:` (it contains a transistor), so `sim/20-collector-loads-resistor.cir` and `-choke.cir` were solved with
the same hybrid-π model as 8-1 (g<sub>m</sub> 0.165 S, r<sub>π</sub> 1.2 kΩ, C<sub>π</sub> 327 pF, C<sub>µ</sub> 2 pF, r<sub>bb′</sub> 50 Ω, r<sub>o</sub> 23 kΩ).
Fig. 4 and the table in "Values to check" are those values. They are not measurements.

<details><summary>Results table</summary>

| Load | Rough S21 (equation in the text) | LTspice (1.857 MHz) | Verdict |
| --- | --- | --- | --- |
| A resistor | 22.4 dB | 21.5 dB | Agrees (r<sub>bb′</sub>, r<sub>o</sub>, and the f<sub>T</sub> roll-off already starting at 1.9 MHz) |
| B choke | 23.5 dB | 23.0 dB | Agrees |

</details>

Even with f<sub>T</sub> at 200 MHz (C<sub>π</sub> 129 pF), the value at 1.857 MHz changes by no more than +0.5 dB for both A and B (the fall-off above 5 MHz changes a lot).

## Sources

Original work. The common stage and the equivalent circuit are from 8-1, and the self-resonance of the choke (100 µH axial) is from 8-4.

See also: [Common-emitter circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/エミッタ接地回路), [Choke (electronics) (Wikipedia)](https://en.wikipedia.org/wiki/Choke_(electronics))
