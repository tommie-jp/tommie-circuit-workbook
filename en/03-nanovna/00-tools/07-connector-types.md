---
book: nanovna
chapter: 0
id: 0-7
title: Connector types (SMA / RP-SMA / U.FL / BNC / N) and adapters
tier: 200
source: 自作
board: —
device: H4
ja: 80d317b4acfad78ece524b93c6832e0bf1456e03
---

# 0-7 Connector types (SMA / RP-SMA / U.FL / BNC / N) and adapters

The ports of the NanoVNA are female SMA. But the things you want to measure carry RP-SMA on a Wi-Fi antenna,
U.FL on a module, BNC on an instrument and N on an outdoor antenna.
**An adapter connects them physically, but every adapter adds electrical length and reflection**.
This exercise sets out the differences between the connectors in a table, and shows how the screen changes when an adapter is inserted.

## Five connectors

| Connector | Characteristic impedance | Usable frequency (rough guide) | Mating | Mating cycles | Where you see it |
| --- | --- | --- | --- | --- | --- |
| SMA | 50 Ω | DC–18 GHz | thread | 500 (tightened with a torque wrench) | NanoVNA, tinySA, fixtures |
| RP-SMA | 50 Ω | same as SMA | thread | same as SMA | Wi-Fi routers and antennas |
| U.FL | 50 Ω | DC–6 GHz | push-on | about 30 | on the board of a radio module |
| BNC | **two kinds, 50 Ω and 75 Ω** | up to 4 GHz (most up to 2 GHz) | bayonet (push and turn) | — | oscilloscopes, signal generators, video |
| N | 50 Ω (75 Ω also exists) | DC–11 GHz | thread | — | outdoor antennas, high power |

- **RP-SMA (reverse-polarity SMA)** keeps the thread as it is but **swaps the center pin and socket**.
  The center of an RP-SMA female (outer thread) is a pin, and the center of an RP-SMA male (inner thread) is a socket.
  **SMA and RP-SMA thread together, but the centers do not connect** (Fig. 4 below). An SMA male and an RP-SMA female
  push pin against pin and can bend the pin
- **U.FL** is a "fit it and leave it" connector good for only about 30 mating cycles. Leave a U.FL–SMA adapter cable
  attached and take the calibration on the SMA side. To unplug it, pull straight up (pulling at an angle tears the pad off the board with it)
- **The 50 Ω and 75 Ω BNC are hard to tell apart from the outside**. The 75 Ω BNC belongs to video equipment, and mixed into a 50 Ω system
  it causes reflection (Fig. 3)
- **N** is large and sturdy, common at the feed point of outdoor antennas. Connect it to the NanoVNA with an N–SMA adapter

## Decisions when adapting

1. **Use few adapters.** Each one adds electrical length (1-10) and a small reflection. For a round trip such as SMA→BNC→SMA,
   first look for a way that avoids BNC
2. **Calibrate at the end of the adapter** (move the reference plane to the end of the adapter. 1-5). If that end does not take the shape of the calibration kit (SMA),
   take the calibration before the adapter and remove the adapter with port extension (1-10). Only the
   electrical length is removed; the reflection of the adapter remains
3. **When you measure a 75 Ω item (TV antenna, F connector, 75 Ω BNC) in the 50 Ω system, say so**.
   The NanoVNA reading is referred to 50 Ω and differs from the SWR in a 75 Ω system (5-6)
4. **Tighten**: SMA to the torque of 0-2; BNC turned all the way, checking that it locks. Half locked,
   the contact wobbles and the reading changes from sweep to sweep (0-8)

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/circuit/07-connector-types.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two adapters between CH0 and CH1 (SMA-BNC-SMA)
parts:
  M1:
    type: device
    at: 2,2
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  J1: sma 4,2
  T1: tline 5,2 7,2 50 l=$\mathrm{25mm}$
  L1: inductor 7,2 8,2 0.5n
  T2: tline 8,2 10,2 50 l=$\mathrm{25mm}$
  J2: sma 11,2
  G1: ground 4,3
  G2: ground 11,3
wires:
  - M1.CH0 -- J1.1
  - J1.1 -- 5,2
  - 10,2 -- J2.1
  - J1.2 -- 4,3
  - J2.2 -- 11,3
notes:
  - text 7.5,3 blue center: model of two adapters (BNC joint assumed 0.5 nH)
  - text 11.6,2 blue left: to CH1
```

</details>

T1 and T2 are the 50 Ω lines inside the adapters (25 mm each, PTFE with VF 0.7), and L1 is the inductance left at the
BNC joint. Both are **assumed values** and differ from adapter to adapter.

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — commercial adapters are inserted into the Thru after calibration, and there is nothing to build on a board.

| Item | Value |
| --- | --- |
| Range | 10 MHz–1.5 GHz |
| Points | 150 |
| Calibration | SOLT at the ends of both cables (Thru is female–female) |
| What is measured | Fig. 2: two adapters, SMA→BNC and BNC→SMA (50 Ω). Fig. 3: 3 cm of 75 Ω line in the middle of an SMA line. Fig. 4: a joint where SMA and RP-SMA are mixed up |
| Display | S11 Log Mag and S21 Log Mag (Fig. 3 shows S11 SWR in place of S21) |

The **screen you should see** with a 50 Ω BNC inserted (assumed model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/vna/07-connector-types-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-1.5G 150
title: Fig. 2 SMA→BNC→SMA — S11 rises to −26.5 dB at 1.5 GHz
dut:
  - line 50 25mm vf 0.7
  - series L 0.5n
  - line 50 25mm vf 0.7
traces:
  - S11 logmag
  - S21 logmag
markers:
  - 100M
  - 500M
  - 1G
  - 1.5G
notes:
  - text 700M -60dB: 10 times the frequency, +20 dB of reflection
```

</details>

- S21 stays at almost 0 dB (−0.01 dB at 1.5 GHz). **Looking only at transmission, you do not notice the effect of the adapters**
- S11 rises from −50 dB at 100 MHz to −26.5 dB at 1.5 GHz. This becomes the
  "lowest reflection you can read" with the adapters inserted (the same idea as the Load of 1-7)

With 3 cm of 75 Ω line (the inside of a 75 Ω BNC, for example) mixed in. Settings as for Fig. 2.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/vna/07-connector-types-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-1.5G 150
title: Fig. 3 3 cm of 75 Ω line inserted — S11 −8.5 dB at 1.5 GHz
dut: line 75 3cm vf 0.7
traces:
  - S11 logmag
  - S11 swr 0.5
markers:
  - 100M
  - 500M
  - 1G
  - 1.5G
```

</details>

- Even 3 cm gives S11 −10.2 dB (SWR 1.9) at 1 GHz. This reflection comes from the different Z0, so
  **port extension does not remove it**
- When the line becomes λ/4 (λ is lambda; for this length 1.75 GHz, outside the H4 range), 50 Ω looks like 75² ÷ 50 = 112.5 Ω and the reflection is at its largest

What you get when an RP-SMA adapter is mixed in on one side of what was meant to be an SMA Thru (**assuming** the centers do not connect,
and the joint couples only through a capacitance of about 0.1 pF).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/00-tools/vna/07-connector-types-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-1.5G 150
title: Fig. 4 RP-SMA mix-up, open — S21 −44 dB at 100 MHz
dut: series C 0.1p
traces:
  - S11 logmag
  - S21 logmag
markers:
  - 100M
  - 500M
  - 1G
  - 1.5G
notes:
  - text 300M -70dB: S11 almost 0 dB (open)
expect:
  - match: S11 LOGMAG
    why: a figure that shows S11 stuck at 0 dB for an open
```

</details>

- S21 is −44 dB at 100 MHz and −20.6 dB at 1.5 GHz. **The joint couples through a capacitance, so a little gets through
  as the frequency rises**. If S21 rises to the right and S11 sticks at 0 dB, suspect the center connection first
- If you mix up RP-SMA when measuring an antenna, S11 measures an open, not the antenna (almost 0 dB at every
  frequency, with no resonance dip)

## Values to check

Calculated values (assumed models).

| Frequency | Fig. 2 S11 of the BNC round trip | Fig. 3 S11 / SWR of 3 cm of 75 Ω | S21 of 3 cm of 75 Ω (not in the figure) | Fig. 4 S21 of the RP mix-up |
| --- | --- | --- | --- | --- |
| 100 MHz | −50.06 dB | −28.55 dB / 1.08 | −0.01 dB | −44.04 dB |
| 500 MHz | −36.08 dB | −14.99 dB / 1.43 | −0.14 dB | −30.06 dB |
| 1 GHz | −30.06 dB | −10.18 dB / 1.90 | −0.44 dB | −24.05 dB |
| 1.5 GHz | −26.54 dB | −8.49 dB / 2.21 | −0.66 dB | −20.55 dB |

**Three ways to tell them apart**: with 50 Ω adapters, S11 rises slowly with frequency (Fig. 2). With 75 Ω mixed in,
S11 swings widely (Fig. 3; the longer, the lower the frequency where it starts). With an open center, S21 rises to the right and S11 is 0 dB (Fig. 4).

## Verification with LTspice

In `sim/07-connector-types.cir`, the `dut:` models of Fig. 2 to Fig. 4 were put through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination, the transmission lines as lossless T elements, the series resistance of the inductor 1 µΩ). This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 (BNC round trip) | 100 MHz / 500 MHz / 1 GHz / 1.5 GHz | S11 | −50.06 / −36.08 / −30.06 / −26.54 dB | −50.06 / −36.08 / −30.06 / −26.54 dB | Agrees |
| same | 1.5 GHz | S21 | −0.01 dB | −0.010 dB | Agrees |
| Fig. 3 (75 Ω 3 cm) | same | S11 | −28.55 / −14.99 / −10.18 / −8.49 dB | −28.55 / −14.99 / −10.18 / −8.49 dB | Agrees |
| same | same | S21 | −0.01 / −0.14 / −0.44 / −0.66 dB | −0.006 / −0.140 / −0.438 / −0.664 dB | Agrees |
| Fig. 4 (0.1 pF) | same | S21 | −44.04 / −30.06 / −24.05 / −20.55 dB | −44.04 / −30.06 / −24.05 / −20.55 dB | Agrees |

</details>

## Sources

Original work. The frequency ranges of the connectors, the mating cycles, the center orientation of RP-SMA and the 50 Ω and 75 Ω BNC are from
[SMA connector (Wikipedia)](https://en.wikipedia.org/wiki/SMA_connector),
[Hirose U.FL (Wikipedia)](https://en.wikipedia.org/wiki/Hirose_U.FL),
[BNC connector (Wikipedia)](https://en.wikipedia.org/wiki/BNC_connector) and
[N connector (Wikipedia)](https://en.wikipedia.org/wiki/N_connector). The values of the adapter models are assumptions.
