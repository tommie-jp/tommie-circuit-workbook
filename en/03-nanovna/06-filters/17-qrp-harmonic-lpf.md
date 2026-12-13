---
book: nanovna
chapter: 6
id: 6-17
title: Harmonic Filter for a QRP Transmitter (7 MHz, Looking at the 2nd and 3rd Harmonics)
tier: 200
source: 自作
board: PF
device: H4
ja: 57d48db8c4a4d718e34bc9ef33c106482fc98e1e
---

# 6-17 Harmonic Filter for a QRP Transmitter (7 MHz, Looking at the 2nd and 3rd Harmonics)

The final stage of a small transmitter of 5 W or less (QRP) drives its transistor hard to gain efficiency, so the output loses its sine shape and
contains **2nd and 3rd harmonics**. For a 7 MHz transmitter they are at 14 MHz and 21 MHz, both of which fall on other amateur bands or
on the frequencies of other radio stations. A **low-pass filter** placed before the antenna removes only the harmonics.
Build a 5th-order Chebyshev for 7 MHz with T37-2 toroidal coils, and read with the NanoVNA **the loss at the fundamental and the attenuation at the 2nd and 3rd harmonics**.
The transmitter itself is not connected (only the filter is measured).

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses a vna figure).

## Equations checked in this experiment

The g values of a 5th-order Chebyshev (0.1 dB ripple) are g1 = g5 = 1.147, g2 = g4 = 1.371, g3 = 1.975.
For a π (pi) network (C-L-C-L-C) with cutoff f<sub>c</sub>, C = g / (2π f<sub>c</sub> × 50 Ω) and L = g × 50 Ω / (2π f<sub>c</sub>).
For f<sub>c</sub> = 8.6 MHz, C1 = C5 = 424 pF, L = 1.27 µH, C3 = 731 pF. These were rounded to values you can buy:

| Part | Calculated | Value used | Reason |
| --- | --- | --- | --- |
| C1 and C3 (ends) | 424 pF | **470 pF** | E12 |
| C2 (middle) | 731 pF | **820 pF** | E12 |
| L1 and L2 | 1.27 µH | **1.44 µH** | 19 turns on a T37-2 |

The coils are wound on the iron-powder toroidal core **T37-2** (A<sub>L</sub> = 4.0 nH/turn²). L = A<sub>L</sub> × N², so 19 turns give 4.0 × 361 = 1.444 µH.
Among combinations of rounded values, the one with S11 better than −26 dB in the passband and more attenuation at the 2nd harmonic was chosen by calculation (−3 dB at 8.6 MHz).
The Q of the coils at 7 MHz was estimated at 150 (a rough guide).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/17-qrp-harmonic-lpf.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 7 MHz harmonic filter (5th-order Chebyshev, pi)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 4,4 470p
  L1: inductor 5,2 7,2 1.44u
  C2: capacitor 8,2 8,4 820p
  L2: inductor 9,2 11,2 1.44u
  C3: capacitor 12,2 12,4 470p
  J2: sma 14,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 8,4
  G4: ground 12,4
  G5: ground 14,3
wires:
  - J1.1 -- 4,2 -- 5,2
  - 7,2 -- 8,2 -- 9,2
  - 11,2 -- 12,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 14,3
```

</details>

## Wiring diagram

7 MHz is well within the range of a perfboard (up to about 300 MHz). A 5×7 cm board is used sideways; row 10 is the signal path and row 7 is the GND strip.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/17-qrp-harmonic-lpf.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 On a perfboard (two T37-2 with 19 turns)
parts:
  J1: sma/female-edge a10 09
  C1: capacitor c9 c8 470p
  L1: inductor/toroid e10 h10 T37-2 19t
  C2: capacitor j9 j8 820p
  L2: inductor/toroid l10 o10 T37-2 19t
  C3: capacitor q9 q8 470p
  J2: sma/female-edge x10 y9
wires:
  - a10 -- c10
  - c10 -- e10
  - h10 -- j10
  - j10 -- l10
  - o10 -- q10
  - q10 -- x10
  - 09 -- b9 black
  - b9 -- b7 black
  - c10 -- c9
  - c8 -- c7 black
  - j10 -- j9
  - j8 -- j7 black
  - q10 -- q9
  - q8 -- q7 black
  - b7 -- c7 black
  - c7 -- j7 black
  - j7 -- q7 black
  - q7 -- w7 black
  - y9 -- w9 black
  - w9 -- w7 black
```

</details>

## Parts

| Part | Value or part number | Note |
| --- | --- | --- |
| C1 and C3 | 470 pF (471) | ceramic (C0G / NP0), rated 50 V or more |
| C2 | 820 pF (821) | same |
| L1 and L2 | 1.44 µH | 19 turns (about 30 cm) of φ0.4 (φ is phi) mm UEW on a T37-2 (iron powder, red, 9.5 mm outer diameter) |
| J1 and J2 | edge SMA (female) | on the left and right edges of the board |

- Use C0G capacitors, whose value does not move with temperature. High-permittivity types (B, X7R) heat up with the transmit power and change value
- Sending 5 W into 50 Ω gives a voltage of √(5 × 50) = 15.8 V (RMS value), 22.4 V at the peak, and a current of 0.32 A (arithmetic).
  Capacitors rated 50 V and a T37-2 are enough. The power when measuring with the NanoVNA is far smaller
- Changing the winding by one turn moves L by about 10 % (19 turns → 18 turns gives 1.30 µH). After winding, measure L by the method of 4-14 before mounting

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures it with the same procedure.

**Do not feed the output of the transmitter straight into the NanoVNA** (it far exceeds the maximum input of CH1, see 0-3). Measure only the filter with the NanoVNA.

| Item | Value |
| --- | --- |
| Range | 1–31 MHz (includes the 3rd harmonic at 21.3 MHz) |
| Points | 301 (every 100 kHz) |
| Calibration | SOLT (Thru connects the two cables directly) |
| Display | S21 and S11 Log Mag |

The **expected screen** of the model with a coil Q of 150 (0.43 Ω in series). The shaded band is 7.0–7.2 MHz (the 7 MHz band).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/17-qrp-harmonic-lpf.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-31M 301
title: Fig. 3 7 MHz harmonic filter — 2nd −31 dB, 3rd −51 dB
dut:
  - shunt C 470p
  - series L 1.444u esr 0.43
  - shunt C 820p
  - series L 1.444u esr 0.43
  - shunt C 470p
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 7.1M
  - 8.6M
  - 14.2M
  - 21.3M
notes:
  - band 7M 7.2M
```

</details>

## Values to check

Calculated values (model with a coil Q of 150).

| Marker | Frequency | S21 | S11 | Meaning |
| --- | --- | --- | --- | --- |
| 1 | 7.1 MHz | **−0.16 dB** | −31.56 dB | fundamental. The loss is 0.16 dB (0.18 W of the 5 W) |
| 2 | 8.6 MHz | −3.01 dB | −3.38 dB | cutoff |
| 3 | 14.2 MHz | **−31.09 dB** | −0.01 dB | 2nd harmonic |
| 4 | 21.3 MHz | **−50.72 dB** | 0.00 dB | 3rd harmonic |

- S11 over 7.0–7.2 MHz is −26 to −41 dB (SWR 1.1 or less, calculated values). Seen from the transmitter, it stays 50 Ω
- At the 2nd and 3rd harmonics S11 is 0 dB. **The harmonics do not vanish; they bounce back toward the transmitter** (the π network returns them with a Z close to a short, see 6-10)
- On the real board the attenuation at the 2nd and 3rd harmonics is shallower because of coupling between the coils and the length of the GND wiring. Keep the two toroidal cores 1 cm or more apart;
  turning one by 90° reduces the coupling (a rough guide)

What it shows:

- Even if the output of the final stage contains the 2nd harmonic at −20 dB (a rough guide), it is −51 dB after this filter. The 3rd harmonic drops a further 50 dB
- **The loss at the fundamental and the attenuation of the harmonics trade off through where the cutoff is placed**. The closer the cutoff is to 7.2 MHz, the deeper the 2nd harmonic drops,
  but S11 and the loss get worse at the edge of the passband. 8.6 MHz is 1.2 times 7.2 MHz, where the S11 at the fundamental is better than −26 dB
- The transmission rules (allowed spurious levels) and the checks before actually going on the air are covered in 7-1 of the extra projects

## Verification with LTspice

`sim/17-qrp-harmonic-lpf.cir` runs the `dut:` model of the figure through an LTspice AC analysis (50 Ω source and 50 Ω termination; the default series resistance LTspice gives a coil is fixed at 1 µΩ, and the part due to Q is put in as 0.43 Ω).
This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- |
| 7.1 MHz | S21 / S11 | −0.16 dB / −31.56 dB | −0.16 dB / −31.56 dB | Agrees |
| 8.6 MHz | S21 / S11 | −3.01 dB / −3.38 dB | −3.01 dB / −3.38 dB | Agrees |
| 14.2 MHz | S21 | −31.09 dB | −31.09 dB | Agrees |
| 21.3 MHz | S21 | −50.72 dB | −50.72 dB | Agrees |

</details>

All 4 points agree with the figure readings. L = 4.0 nH × 19² = 1.444 µH and 0.43 Ω = 2π × 7.1 MHz × 1.444 µH / 150 are arithmetic.

## Sources

Original work. The A<sub>L</sub> of the T37-2 (4.0 nH/turn²) is from [Amidon's T37-2 table](https://www.amidoncorp.com/t37-2/).
The g values of the 5th-order Chebyshev are from standard filter design tables.

See also: [Chebyshev filter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%83%81%E3%82%A7%E3%83%93%E3%82%B7%E3%82%A7%E3%83%95%E3%83%95%E3%82%A3%E3%83%AB%E3%82%BF), [Spurious emission (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%B9%E3%83%97%E3%83%AA%E3%82%A2%E3%82%B9)
