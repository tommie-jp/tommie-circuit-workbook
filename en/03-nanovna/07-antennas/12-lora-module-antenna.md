---
book: nanovna
chapter: 7
id: 7-12
title: Antennas for 433 / 920 MHz modules (LoRa)
tier: 100
source: 自作
board: —
device: H4
ja: ea4d211adc4d8164b2cfab64c5804edf0f875e06
---

# 7-12 Antennas for 433 / 920 MHz modules (LoRa)

Measure the small SMA whips (rod, rubber-covered, spring) fitted to radio modules such as LoRa.
They all look alike, but **they are made for different frequencies: 433 MHz, 868 MHz, 915 MHz and 920 MHz**,
and often carry no marking. Looking at the resonant frequency with the NanoVNA tells you
which band the antenna in your hand is for.

**Before using one in Japan (Radio Act)**:

- The LoRa you can use without a license is **specified low-power radio in the 920 MHz band** (antenna power 20 mW or less;
  unit-channel center frequencies 920.6–928.0 MHz, every 200 kHz; ARIB STD-T108).
  You cannot transmit unless the module **has the technical conformity certification (Giteki)**
- In Japan, 433 MHz lies **inside the 430 MHz amateur radio band**, and you cannot transmit there without a license.
  A 433 MHz LoRa module made for overseas cannot be used as it is in Japan
- For antennas made for 868 MHz (Europe) or 915 MHz (USA), decide after measuring how well they work at 920 MHz
  (the main subject of this exercise)

## Equations checked in this experiment

| Equation | Meaning |
| --- | --- |
| **l ≈ 71.5 / f[MHz] [m]** | rough guide to the length of a quarter-wavelength whip (same as 7-3). 7.7 cm at 924 MHz, 16.5 cm at 433 MHz |
| **\|Γ (gamma)\| = (SWR − 1) / (SWR + 1)** | reflection coefficient from the SWR |
| **fraction lost to reflection = \|Γ\|²** | at SWR 2, \|Γ\| = 1/3, which is 11 % (0.51 dB) |

The GND of the module board takes the place of the radials, so the R at the feed point is taken as **about 36 Ω**,
the same as the whip of 7-3 (rough guide; moves with the size of the board).

## Schematic

The whip is represented by the equivalent circuit of its feed point (series R-L-C). The only difference between the 920 MHz type and the 868 MHz type is
C1 (the element length). No board is used; the whip screws directly onto CH0 of the NanoVNA.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/12-lora-module-antenna.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Module whip feed point (series RLC equivalent)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 36
  L1: inductor 6,2 8,2 37n
  C1: capacitor 8,2 10,2 l=$C_1$
  G1: ground 2,3
  G2: ground 10,3
wires:
  - J1.1 -- 4,2
  - 10,2 -- 10,3
  - J1.2 -- 2,3
```

</details>

| Antenna | C1 | Resonance f<sub>0</sub> |
| --- | --- | --- |
| for 920 MHz (Japan) | 0.802 pF | 924 MHz |
| for 868 MHz (Europe) | 0.909 pF | 868 MHz |

L1 = 37 nH is an **equivalent-circuit** value chosen to give Q ≈ 6 (about the same as the whip of 7-3).

## Sweep settings

The instrument is the VNA. The figures of this book are drawn with the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

This exercise has no wiring diagram — it measures the antenna itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 800 MHz–1000 MHz (covers both 868 MHz and the 920 MHz band) |
| Points | 201 (every 1 MHz) |
| Calibration | SOLT (with this range and number of points, at the CH0 connector) |
| Display | S11 SWR, reactance X |

**Radio waves are emitted**: When you sweep with an antenna connected, the output of the NanoVNA is radiated as it is.
The limit for a very-low-power radio station, which needs no license, is 500 µV/m at a distance of 3 m (322 MHz or below) and 35 µV/m
(322 MHz–10 GHz) (Article 6 of the Enforcement Regulations for the Radio Act). Even an output below 1 mW (0-3) can exceed this once it
leaves an antenna, so **sweep only while you measure, and do not keep sweeping with the antenna connected**.

Above 300 MHz the H4 measures with harmonics, so its dynamic range drops and
**the harmonic order changes at 900 MHz** (0-1). A small step may appear in the trace, but
it is good enough for reading the SWR of an antenna.

The **screen you should see** for the 920 MHz antenna.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/12-lora-module-antenna-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 800M-1000M 201
title: Fig. 2 920 MHz type — SWR 1.39 in the 920 MHz band
dut:
  - series R 36
  - series L 37n
  - series C 0.802p
  - short
traces:
  - S11 swr
  - S11 x
markers:
  - 868M
  - 920.6M
  - 928M
notes:
  - band 920.6M 928M: 920 MHz band
```

</details>

The **screen you should see** for the 868 MHz antenna (for Europe) (same settings as Fig. 2; only C1 differs).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/12-lora-module-antenna-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 800M-1000M 201
title: Fig. 3 868 MHz type — SWR 1.90–2.02 in the 920 MHz band
dut:
  - series R 36
  - series L 37n
  - series C 0.909p
  - short
traces:
  - S11 swr
  - S11 x
markers:
  - 868M
  - 920.6M
  - 928M
notes:
  - band 920.6M 928M: 920 MHz band
```

</details>

- The SWR frame has the same scale in both figures. The scale of the X frame is chosen automatically for each figure, so compare X by the readings
- In Fig. 2 the SWR is flat at 1.39 inside the 920 MHz band. X crosses 0 inside the band
- In Fig. 3 the dip is at 868 MHz, and the 920 MHz band sits on the right slope of the dip. X inside the band is +24 to +27 Ω
  (inductive = too long)

## Values to check

Calculated values (equivalent circuit; R = 36 Ω is a rough guide).

| Antenna | 868 MHz | 920.6 MHz | 928 MHz | Width with SWR 2 or less |
| --- | --- | --- | --- | --- |
| for 920 MHz | 36 − j26.8 Ω, SWR 2.01 | 36 − j1.5 Ω, SWR 1.39 | 36 + j1.9 Ω, SWR 1.39 | 868.6–982.7 MHz |
| for 868 MHz | 36 + j0.1 Ω, SWR 1.39 | 36 + j23.8 Ω, SWR 1.90 | 36 + j27.1 Ω, SWR 2.02 | 812.6–926.8 MHz |

- **Used at 920 MHz, the 868 MHz antenna slightly exceeds SWR 2 at the top end of the band**. The loss to reflection is
  about 11 % (0.5 dB), not enough to stop communication. But the transmitter circuit of the module is
  designed for 50 Ω, so choose an antenna with **SWR below 2 inside the 920 MHz band**
- The 915 MHz type (for the USA) has its dip a little below the 920 MHz band, so it is usually better than the 868 MHz type.
  **Even with the same shape, measuring shows the difference**
- Connect a 433 MHz antenna to a 920 MHz module and its length (about 16.5 cm) is about half a wavelength
  at 920 MHz; the feed point becomes a high impedance and the SWR becomes large (several to more than 10)
  (rough guide). Sweep this range and you can tell from the absence of any dip
- A rod whip can be cut to tune it (cutting raises the resonance). For a spring (helical) or rubber-covered whip
  the length inside is unknown, so measuring and choosing is quicker

## Verification with LTspice

`sim/12-lora-module-antenna.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 868 MHz | SWR / X | 2.01 / −26.8 Ω | 2.01 / −26.8 Ω | Agrees |
| Fig. 2 | 920.6 MHz | SWR / X | 1.39 / −1.5 Ω | 1.39 / −1.54 Ω | Agrees |
| Fig. 2 | 928 MHz | SWR / X | 1.39 / 1.9 Ω | 1.39 / 1.9 Ω | Agrees |
| Fig. 3 | 868 MHz | SWR / X | 1.39 / 0.1 Ω | 1.39 / 0.0766 Ω | Agrees |
| Fig. 3 | 920.6 MHz | SWR / X | 1.90 / 23.8 Ω | 1.90 / 23.8 Ω | Agrees |
| Fig. 3 | 928 MHz | SWR / X | 2.02 / 27.1 Ω | 2.02 / 27.1 Ω | Agrees |

</details>

All 6 points agree with the figure readings.

## Sources

Original work. The frequencies and antenna power of specified low-power radio in the 920 MHz band come from the unit-channel table of ARIB STD-T108
(920 MHz-band telemeter, telecontrol and data transmission radio equipment, version 1.3)
(center 920.6–928.0 MHz, 20 mW or less). That 430–440 MHz is an amateur radio
allocation follows the frequency assignment plan of the Ministry of Internal Affairs and Communications. The rough guide to the R at the feed point (about 36 Ω) is the same as 7-3.
The field-strength limits for a very-low-power radio station (at a distance of 3 m, 500 µV/m at 322 MHz or below and 35 µV/m at 322 MHz–10 GHz) follow
[Article 6, Paragraph 1, Item 1 of the Enforcement Regulations for the Radio Act](https://laws.e-gov.go.jp/law/325M50080000014).
