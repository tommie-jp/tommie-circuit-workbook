---
book: nanovna
chapter: 9
id: 9-1
title: Above 1.5 GHz — a thru to 3 GHz (how many dB the cables and connectors lose)
tier: 50
source: 自作
board: —
device: H4
ja: b91d7a65f73c6569ec2498cca6545b0bf5d721e6
---

# 9-1 Above 1.5 GHz — a thru to 3 GHz (how many dB the cables and connectors lose)

The planned model is the H4, but **the H4 only goes up to 1.5 GHz**. This exercise itself checks
"what it takes to go above 1.5 GHz", so the actual sweep from 1.5 to 3 GHz
is done **after switching to the V2**. What the H4 can do is only the preliminary check up to 1.5 GHz.
(The preface says "all the Essential exercises can be done on the H4"; that is about the 50 exercises as a whole, and this exercise
needs the V2 as an exception because it deals with the limit of the model itself.)

Sweep a "thru", just 2 cables joined with a barrel adapter, from 50 kHz to
3 GHz, and see how much the cables and connectors lose.

## Equations checked in this experiment

The loss of a coaxial cable is **roughly proportional to the square root of the frequency** (the skin effect is the main cause).
If the loss α_ref (α is alpha) [dB/m] at some frequency f_ref is known, the approximation **α(f) ≈ α_ref × √(f / f_ref)**
can be used.

Taking a rough-guide loss of **α_ref ≈ 0.75 dB/m** at 1 GHz for a thin coax (RG316 and the like),
the calculated values for 1 m (2 cables of 0.5 m) are:

| Frequency | Calculated value (cable loss only) |
| --- | --- |
| 1.5 GHz | 0.92 dB |
| 2.0 GHz | 1.06 dB |
| 3.0 GHz | 1.30 dB |

The loss of the connectors (4 SMA and 1 barrel adapter) comes on top of this. A rough guide is
0.05–0.1 dB per pair; it is not included in the calculated values here (look at it as the extra in the measurement).

## Schematic

No board is used: just 2 cables joined directly with a barrel adapter.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/circuit/01-past-1-5ghz.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two cables joined directly with a barrel adapter
parts:
  J1: sma 2,2 mirror CH0
  J2: sma 10,2 CH1
  G1: ground 2,3
  G2: ground 10,3
wires:
  - J1.1 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 10,3
notes:
  - text 6,1 center: Barrel adapter (the 2 cables join here)
```

</details>

- As a schematic it is no different from a single line (a coaxial cable is a transmission line, and the
  circuit fence of this book has no dedicated symbol for it; it is drawn as a plain wire, and a note
  shows only the position of the adapter)

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

This exercise has no wiring diagram: it measures cables and an adapter joined directly, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 50 kHz–3 GHz (**only the V2 goes above 1.5 GHz**) |
| Points | 401 |
| Calibration | SOLT (calibrate again after switching to the V2; see 1-4) |
| Display | S21 Log Mag |

**Limitation of the fence**: `dut: line` in the fences of this book is **an ideal transmission line that ignores
loss**, so it cannot draw the real screen that slopes down to the right with cable loss. Here the figure shows
**the ideal (lossless) screen**, correct only in phase, and the attenuation actually expected is given by the calculated values in the table above.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/vna/01-past-1-5ghz.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50k-3G 401
title: Fig. 2 Thru of 2 cables (1 m in all), ideal, no loss
dut:
  - line 50 0.5m vf 0.66
  - line 50 0.5m vf 0.66
traces:
  - S21 logmag
markers:
  - 1.5G
  - 3G
notes:
  - band 1.5G 3G: V2 only
  - text 2.85G 0dB: Calculated loss −0.92 / −1.30 dB
```

</details>

- The ideal screen has no loss, so S21 stays flat at 0 dB (the limitation of the fence).
  **Measured on a NanoVNA-V2, it should slope down to the right as in the table above**
- The H4 cannot sweep above 1.5 GHz at all, so this screen (1.5–3 GHz) appears
  only on the V2

## Values to check

Calculated values (√f approximation, from the rough guide of manufacturers' published values).

| Frequency | Model to use | S21 (calculated value, cable loss only) |
| --- | --- | --- |
| 500 MHz | either H4 or V2 | −0.53 dB |
| 1.5 GHz | the H4 limit; up to here on the H4 | −0.92 dB |
| 2.0 GHz | needs the V2 | −1.06 dB |
| 3.0 GHz | near the V2 limit | −1.30 dB |

- **The H4's limit is 1.5 GHz.** To see above it, switch to the V2 (up to 3 GHz) or the Plus4 (up to 4.4 GHz)
  (see 0-1)
- Cable loss grows as the frequency rises, but for about 1 m up to 3 GHz it is
  about 1.3 dB, small enough to ignore in many measurements. To handle the GHz band strictly,
  subtract the cable with de-embedding (3-8)

## Verification with LTspice

`sim/01-past-1-5ghz.cir` puts the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; a one-port `dut:` ends in a short or an open; the default series resistance LTspice gives a coil is fixed at 1 µΩ). This compares ideal models with each other; it is not a measurement.

Fig. 2 is a lossless line, so in `sim/01-past-1-5ghz.cir` S21 = 0.00 dB and S11 is below the detection limit from 50 kHz to 3 GHz (agreeing with "the ideal is flat" in the figure). The cable loss table is not modeled in LTspice either, because `dut: line` has no loss. It was checked by arithmetic:

<details><summary>Results table</summary>

| Frequency | Number in the text (α_ref = 0.75 dB/m @ 1 GHz, 1 m) | Arithmetic 0.75 × √(f / 1 GHz) | Verdict |
| --- | --- | --- | --- |
| 500 MHz | −0.53 dB | −0.53 dB | Agrees |
| 1.5 GHz | −0.92 dB | −0.92 dB | Agrees |
| 2.0 GHz | −1.06 dB | −1.06 dB | Agrees |
| 3.0 GHz | −1.30 dB | −1.30 dB | Agrees |

</details>

## Sources

Original work. That the loss of a coaxial cable is roughly proportional to the square root of the frequency is a common approximation based on the
[skin effect (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/表皮効果) (α_ref is assumed from the rough guide of values in manufacturers' datasheets).

See also: [Network analyzer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ネットワークアナライザ)
