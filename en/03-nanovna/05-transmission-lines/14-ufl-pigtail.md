---
book: nanovna
chapter: 5
id: 5-14
title: Loss of a U.FL pigtail
tier: 200
source: 自作
board: —
device: V2
ja: dff31c3ce0f7695d42b9e92a6049a224510673a4
---

# 5-14 Loss of a U.FL pigtail

The antenna terminal of a radio module (Wi-Fi, GPS, LoRa) is often a small **U.FL** (also called IPEX).
From the U.FL on the board to the SMA on the case, a **pigtail** of thin 1.13 mm outer-diameter coax
(a short cable with U.FL at one end and SMA at the other) makes the connection. Thin cable has a large loss at GHz (5-13).
Measure the loss of a 10 cm pigtail **from one end only**.

There is no fixture that plugs a U.FL plug straight into a VNA. So plug the SMA end into CH0, leave the U.FL end
**open**, and measure S11. At the open end everything bounces back, so the wave travels the cable **there and back**.
The drop in S11 is **twice** the one-way loss.

## Equations checked in this experiment

With the one-way loss A (dB), the S11 returned from the open end is |S11| = −2A (dB).
The attenuation per meter is estimated with the same equations as 5-13 (skin effect of the conductors and dielectric loss tangent).

The dimensions of the 1.13 mm cable are **assumed** (they differ between makers): the dielectric is FEP (relative permittivity 2.1, velocity factor 0.69),
outer diameter 0.66 mm (inner radius of the outer conductor b = 0.33 mm). The center conductor has the thickness that gives 50 Ω (diameter 0.20 mm).
The dielectric loss tangent is 2 × 10⁻⁴.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/14-ufl-pigtail.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 10 cm U.FL pigtail on CH0 (U.FL end open)
points:
  open: 7,2
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 4,2 open 50 l=$\mathrm{TL}_1$
  G1: ground 2,3
wires:
  - J1.1 -- 4,2
  - J1.2 -- 2,3
notes:
  - text 5.5,2.7 center: 1.13 mm, 10 cm
  - text 7.2,2 left: U.FL plug (open)
```

</details>

- J1 is the SMA end of the pigtail (often an SMA jack. If CH0 is an SMA jack, put one J-P adapter in between
  and calibrate beyond it)
- Plug nothing into the U.FL end. **Keep fingers and metal away from the center pin of the open end** (capacitance is added and the reading moves)
- check says the end of TL1 is "connected to nothing". **Leaving the end open is intended**

## Sweep settings

The instrument is the VNA. The figures in this exercise are drawn for the NanoVNA V2 (a historical model); the standard LiteVNA64 measures with the same procedure (2.4 GHz is outside the range of the H4). The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: a commercial pigtail is just plugged into CH0, and there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 50 MHz–3 GHz |
| Points | 301 |
| Calibration | SOL (1 port). Open / Short / Load at the SMA where the pigtail is plugged in |
| Display | S11 Log Mag (0.1 dB/div). Averaging 4–8 times (rough guide) |

The ideal `line` model has no loss, so the screen you should see (ideal) **stays on the 0 dB top edge**.
The circles are the round-trip loss (twice the one-way loss) calculated with the equations above; a measurement sinks to around here (a real cable 1.5–2 times lower).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/14-ufl-pigtail.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50M-3G 301
title: Fig. 2 S11 of 10 cm, end open, circles round-trip loss
dut:
  - line 50 10cm vf 0.69
  - open
traces:
  - S11 logmag 0.1dB
markers:
  - 900M
  - 1.5G
  - 2.4G
notes:
  - mark 900M -0.29dB
  - mark 1.5G -0.37dB
  - mark 2.4G -0.47dB
```

</details>

## Values to check

Calculated values (from the assumed dimensions, not measured). The marker readings are from the ideal model, so all three are 0.00 dB.

| Frequency | 1.13 mm per meter | One way A for 10 cm | S11 (round trip −2A) | S11 of the line with loss (LTspice) |
| --- | --- | --- | --- | --- |
| 900 MHz | 1.43 dB | 0.14 dB | **−0.29 dB** | −0.32 dB |
| 1.5 GHz | 1.86 dB | 0.19 dB | **−0.37 dB** | −0.36 dB |
| 2.4 GHz | 2.36 dB | 0.24 dB | **−0.47 dB** | −0.44 dB |

- Per meter, at 2.4 GHz it is **about 4 times** RG-58 (0.62 dB, 5-13). The outer diameter is about 1/4, which fits the equation
  where α<sub>c</sub> (alpha, the conductor loss) is roughly proportional to 1/b. For 10 cm it is only 0.24 dB, but a real cable, with stranded wire and
  braid, comes out 1.5–2 times this (rough guide), and the U.FL and SMA connections add to it. If you read **about 0.5 dB for one
  pigtail at 2.4 GHz**, it roughly agrees
- A 30 cm pigtail triples it. **Use the shortest pigtail that reaches**
- The right column is the line with loss itself solved in LTspice. It differs from −2A by ±0.04 dB.
  The Z₀ of a lossy line is slightly complex, and the small reflection at the entrance and the reflection at the open end
  add and cancel with frequency. **Do not read a single point; read the middle of the ripple over the points around it**

Notes on measuring:

- The open end radiates a little, and the capacitance at the end also moves the phase. For a pin of about 0.4 mm up to 3 GHz,
  the radiation loss does not affect the reading (rough guide). If the reading comes out large, measure again away from your hands and the desk (9-5)
- A U.FL has a limited number of mating cycles (a few tens in the makers' documents). **Do not unplug and replug it
  for every measurement**. When bending the pigtail, hold the U.FL at its base
- Once the one-way loss is known, you can **subtract it directly** in calculations of the module's antenna gain and transmitted power

## Verification with LTspice

`sim/14-ufl-pigtail.cir` checks two things. This compares ideal models with each other; it is not a measurement.

1. S11 of the `dut:` of Fig. 2 (a lossless T element, end open)
2. A line with loss (LTspice LTRA, 10 cm). The R per meter is set from α<sub>c</sub> + α<sub>d</sub> (Np/m) with
   R = 2 Z₀ (α<sub>c</sub> + α<sub>d</sub>) (LTRA cannot have G, so the dielectric loss is also moved into R).
   R changes with frequency, so one line is placed for each frequency

<details><summary>Results table</summary>

| Figure or model | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 (lossless) | 2.4 GHz | S11 | 0.00 dB | 0.00 dB | Agrees |
| LTRA (10 cm) | 900 MHz | S11 | −0.29 dB (−2A) | −0.32 dB | Off by the ripple (explained in the text) |
| LTRA (10 cm) | 1.5 GHz | S11 | −0.37 dB | −0.36 dB | Agrees |
| LTRA (10 cm) | 2.4 GHz | S11 | −0.47 dB | −0.44 dB | Off by the ripple (explained in the text) |

</details>

.meas gives \|S11\| as a linear value (0.963, 0.960, 0.950), so it was converted to dB with 20 log₁₀. Solving the same line in Python with
ABCD matrices also gives −0.32 / −0.36 / −0.44 dB, which agrees with LTspice. The −2A equation is an approximation that ignores the reflection at the entrance,
and the difference stays within ±0.04 dB.

## Sources

Original work. The attenuation estimate is calculated with the equations for the skin effect and the dielectric loss tangent. U.FL is the name of a small coaxial connector made by Hirose Electric.

See also: [Hirose U.FL (Wikipedia)](https://en.wikipedia.org/wiki/Hirose_U.FL), [Return loss (Wikipedia)](https://en.wikipedia.org/wiki/Return_loss)
