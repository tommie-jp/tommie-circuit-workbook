---
book: nanovna
chapter: 9
id: 9-5
title: Effect of hands, body and desk — when measuring things that radiate
tier: 100
source: 自作。微弱無線局の許容値は電波法施行規則 第 6 条による
board: —
device: V2
ja: 78758869f820a9620037bc078ed7a463775ad83d
---

# 9-5 Effect of hands, body and desk — when measuring things that radiate

For **things that emit radio waves**, such as antennas (Chapter 7), the objects around them become part of the circuit too.
When a hand, a body or a desk comes near, a dielectric (a body full of water, a desk of wood or plastic) enters the electric field around the antenna,
and **the resonant frequency drops and the resistance rises by what the body absorbs**. In the GHz range the wavelength is short
(12.5 cm at 2.4 GHz), so even a distance of a few cm has an effect.

The example is a 2.4 GHz stick antenna for Wi-Fi (SMA or RP-SMA; for RP-SMA, fit an adapter and
calibrate with it) mounted directly on CH0 of the V2. Measure the same antenna in 3 ways: with hands away, placed on a desk, and held
in the hand.

## Equations checked in this experiment

Represent the feed point of the antenna near resonance by **an equivalent circuit of R, L and C in series** (the values are assumptions):

| State | R | Resonance f<sub>0</sub> | L | C |
| --- | --- | --- | --- | --- |
| nothing nearby | 50 Ω | 2.45 GHz | 18.8 nH | 0.2245 pF |
| placed on a desk | 55 Ω | 2.40 GHz (−2 %) | 18.8 nH | 0.234 pF |
| held in the hand | 70 Ω | 2.35 GHz (−4 %) | 18.8 nH | 0.244 pF |

**f<sub>0</sub> = 1 / (2π (π is pi) √(LC))**. The surrounding dielectric increases the capacitance C of the antenna, so f<sub>0</sub> drops.
The power absorbed by the body shows up as an increase in R (it is **loss**, not radiation resistance, so even if the SWR looks good,
no radio wave is going out). L was chosen so that the SWR 2 width is about ±150 MHz around 2.45 GHz.

**Radio waves go out**: when an antenna is connected and swept, the NanoVNA output becomes a radio wave as it is.
In Japan, the limit for a license-free **very-low-power radio station** from 322 MHz to 10 GHz is **35 µV/m at a distance of 3 m**
(Article 6 of the Enforcement Regulations for the Radio Act). Even the NanoVNA output (less than 0 dBm, 0-3) can exceed
this limit once it leaves an antenna (even −30 dBm gives about 2 mV/m at 3 m, calculated value). **Sweep only while measuring, and
do not keep sweeping with the antenna connected**. The 2.4 GHz band is shared with wireless LAN, and the surrounding radio waves
also ride on the measuring side (9-12).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/circuit/05-hand-body-desk.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 2.4 GHz antenna mounted directly on CH0 of the V2
parts:
  M1:
    type: device
    at: 2,4.12
    label: NanoVNA V2
    pins: [CH0, CH1]
    turn: mirror
  E1: antenna 7,4
wires:
  - M1.CH0 -| 7,4
notes:
  - text 8,3 blue left: hand, body, desk come near
```

</details>

- Mounting it directly on CH0 without a cable reduces the effect of current flowing along the outside of the cable shield (which also radiates).
  If you use a cable, calibrate at the end of the cable and do not touch the cable
- CH1 is not used (only the reflection is seen)

## Sweep settings

The instrument is the VNA. The figures in this exercise are drawn for the NanoVNA V2 (a historical model), and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

This exercise has no wiring diagram: it measures the antenna itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 2.0 GHz–2.9 GHz (V2; 3 times the 300 MHz SWR 2 width) |
| Points | 181 |
| Calibration | SOLT (at the CH0 connector; the antenna mounts directly, so the reference plane is the base of the antenna) |
| Display | S11 SWR and Smith |
| Order of measurement | ① at least 30 cm from the desk, with your body 1 m away → ② lay it on the desk → ③ grip it in your hand from base to tip |

The screen you should see with **nothing nearby**.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/vna/05-hand-body-desk-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2G-2.9G 181
title: Fig. 2 Nothing nearby — SWR 1.0 at 2.45 GHz (model)
dut:
  - series R 50
  - series L 18.8n
  - series C 0.2245p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 2.35G
  - 2.45G
notes:
  - band 2.4G 2.4835G: 2.4 GHz band
```

</details>

The screen you should see when **held in the hand**. The settings are the same as Fig. 2.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/vna/05-hand-body-desk-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2G-2.9G 181
title: Fig. 3 Held in hand — dip at 2.35 GHz, SWR 1.4 (R 70 Ω)
dut:
  - series R 70
  - series L 18.8n
  - series C 0.244p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 2.35G
  - 2.45G
notes:
  - band 2.4G 2.4835G: 2.4 GHz band
```

</details>

- Fig. 2 dips at 2.45 GHz (SWR 1.0). On the Smith chart it passes through the center
- In Fig. 3 the dip moves 100 MHz down, and the bottom of the dip rises to 1.4. The loop on the Smith chart shifts right of the center (to the larger-R side).
  The SWR at 2.45 GHz gets worse, from 1.0 to 1.67
- The effect of the hand **changes every time with the grip and the distance**. Grip it again a few times and also read how much the dip frequency scatters

## Values to check

Calculated values (the values of the equivalent circuit are assumptions; replace this table with measurements).

| State | Dip frequency | SWR at the dip | SWR at 2.40 GHz | SWR at 2.45 GHz | SWR at 2.4835 GHz |
| --- | --- | --- | --- | --- | --- |
| nothing nearby | 2.45 GHz | 1.00 | 1.27 | 1.00 | 1.17 |
| placed on a desk | 2.40 GHz | 1.10 | 1.10 | 1.28 | 1.46 |
| held in the hand | 2.35 GHz | 1.40 | 1.48 | 1.67 | 1.84 |

- **Measure an antenna placed the same way as when it is used**. An antenna tuned on a desk
  is 100 MHz off when held in the hand (with these assumed values)
- The SWR of 1.4 when held in the hand looks like "a good match", but the increase in R is power absorbed by the body.
  **SWR alone does not tell how well it radiates**
- To reduce the effect of your own body, sweep from the PC with NanoVNA-Saver (2-4) and, while measuring, take your hands away and
  step back at least 1 m

## Verification with LTspice

`sim/05-hand-body-desk.cir` puts the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; a one-port `dut:` ends in a short or an open; the default series resistance LTspice gives a coil is fixed at 1 µΩ). This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| State | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- |
| nothing nearby (R 50 Ω, C 0.2245 pF) | dip / SWR at the dip | 2.45 GHz / 1.00 | 2.45 GHz / 1.00 | Agrees |
| same | SWR at 2.40 / 2.45 / 2.4835 GHz | 1.27 / 1.00 / 1.17 | 1.27 / 1.00 / 1.17 | Agrees |
| desk (55 Ω, 0.234 pF) | SWR at 2.40 / 2.45 / 2.4835 GHz | 1.10 / 1.28 / 1.46 | 1.10 / 1.28 / 1.46 | Agrees |
| hand (70 Ω, 0.244 pF, Fig. 3) | SWR at 2.35 GHz (dip) | 1.40 | 1.40 | Agrees |
| same | SWR at 2.40 / 2.45 / 2.4835 GHz | 1.48 / 1.67 / 1.84 | 1.48 / 1.67 / 1.84 | Agrees |

</details>

The resonance f₀ = 1 / (2π√(18.8 nH × C)) agrees: 2.45 GHz with 0.2245 pF, 2.40 GHz with 0.234 pF and 2.35 GHz with 0.244 pF (arithmetic).
The limit for very-low-power radio stations (35 µV/m at 3 m) is a legal figure and outside the scope of SPICE.

## Sources

- Article 6 of the [Enforcement Regulations for the Radio Act](https://laws.e-gov.go.jp/law/325M50080000014) (the permitted field strength of very-low-power radio stations)
- The values of the antenna's equivalent circuit are assumptions; replace them with measurements
