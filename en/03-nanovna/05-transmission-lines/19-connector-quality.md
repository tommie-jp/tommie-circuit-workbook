---
book: nanovna
chapter: 5
id: 5-19
title: Connector quality (brass vs gold-plated) at GHz
tier: 200
source: 自作
board: —
device: V2
ja: 59465b0879925f0f42109561312df2e0e1b01200
---

# 5-19 Connector quality (brass vs gold-plated) at GHz

SMA adapters (short female-female (J-J) adapters) range from a few tens of yen to several thousand yen. Cheap ones are brass
with nickel plating (silver colored); good ones have a center pin of beryllium copper or brass with gold plating, and their
dimensional tolerances are specified. As seen in 5-9, a joint looks like a small **series inductance**, and the
reflection grows at GHz. Insert one cheap adapter and one rated adapter in turn between CH0 and CH1 and compare **reflection and repeatability**.

The conclusion first: what makes the difference at GHz is not the color of the plating but **dimensional accuracy** (the thickness of the center pin,
the step in the dielectric, how far the pin sticks out). The plating matters for **stable contact (whether the value stays the same after plugging and unplugging)**.

## Equations checked in this experiment

Treating the joint as a series L (50 Ω (ohm) on both sides), the reflection coefficient is **Γ (gamma) = jωL / (100 + jωL)** (ω (omega) = 2π (pi) f, as in 5-9).
SWR = (1 + |Γ|) / (1 − |Γ|).

Here the following are **assumptions** (rough guides. They differ from item to item, and measuring and reading them is this exercise):

| Adapter | Equivalent L | SWR at 3 GHz |
| --- | --- | --- |
| Cheap brass (nickel plated, no specification given) | 1 nH | 1.45 |
| Gold-plated rated part (the datasheet gives an upper limit of SWR) | 0.2 nH | 1.08 |

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/19-connector-quality.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 One SMA adapter, CH0 to CH1 (equivalent circuit)
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 6,2 1n
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 5,2.8 center: adapter (1 nH or 0.2 nH)
```

</details>

- L1 is the **equivalent circuit** of the adapter (assumed 1 nH for a cheap one and 0.2 nH for a rated one). The delay of the adapter's length (about 15 mm)
  disappears if an adapter of the same shape is used as the Thru in calibration
- For the calibration Thru, use **a separate good adapter** (or the cables joined directly), not either of the two under test. Calibrating
  with the adapter under test absorbs that adapter's discontinuity into the calibration, and it can no longer be seen

## Sweep settings

The instrument is the VNA. The figures in this exercise are drawn for the NanoVNA V2 (a historical model); the standard LiteVNA64 measures with the same procedure (3 GHz is outside the range of the H4). The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: a commercial adapter is inserted between the CH0 and CH1 cables, and there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 50 MHz–3 GHz |
| Points | 301 |
| Calibration | SOLT, at the ends of the CH0 and CH1 cables (the Thru as noted above) |
| Display | S11 Log Mag |

The screen you should see for the cheap brass adapter (assumed 1 nH) (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/19-connector-quality-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50M-3G 301
title: Fig. 2 Brass, 1 nH — S11 −14.7 dB, SWR 1.45 at 3 GHz
dut:
  - series L 1n
traces:
  - S11 logmag
markers:
  - 1G
  - 2.4G
  - 3G
```

</details>

The gold-plated rated part (assumed 0.2 nH). Sweep and markers are the same as Fig. 2.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/19-connector-quality-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50M-3G 301
title: Fig. 3 Gold, 0.2 nH — S11 −28.5 dB, SWR 1.08 at 3 GHz
dut:
  - series L 0.2n
traces:
  - S11 logmag
markers:
  - 1G
  - 2.4G
  - 3G
```

</details>

## Values to check

Calculated values (from the assumptions above).

| Frequency | S11 of cheap brass | S11 of rated part | Difference |
| --- | --- | --- | --- |
| 1 GHz | −24.05 dB | −38.02 dB | 14 dB |
| 2.4 GHz | −16.53 dB | −30.42 dB | 14 dB |
| 3 GHz | **−14.65 dB** | **−28.48 dB** | 14 dB |

- With 1/5 of the L, |Γ| is also nearly 1/5, so **the difference is 14 dB at every frequency**. When the frequency doubles, both S11 values
  rise by about 6 dB (|Γ| is nearly proportional to ω)
- The drop in S21 of the cheap adapter is 0.15 dB at 3 GHz (the part sent back by reflection). **Reflection matters before loss**.
  One adapter is small, but with three stages of adapters the reflections add up, and at some frequencies S21 ripples by 0.5 dB or more (rough guide)
- Some gold-colored parts have poor dimensions too. Choose **parts whose datasheet gives an upper limit of SWR (for example 1.2 or less up to 6 GHz)**

**Repeatability** (where the plating matters). Plug and unplug the same adapter 5 times and write down S21 and S11 at 3 GHz.
Tighten it with a torque wrench the same way all 5 times (0-2).

| What to look at | Rated part (rough guide) | Cheap brass (rough guide) |
| --- | --- | --- |
| Spread of S21 over 5 times (3 GHz) | ±0.01 dB | ±0.05 dB |
| Spread of S11 over 5 times (3 GHz) | ±1 dB | ±3 dB |

- Nickel and brass surfaces oxidize and the contact resistance wanders, and the spring of the pin's slit is weak too. The value changes
  every time it is plugged in. Gold does not oxidize, so the value comes back
- Nickel is magnetic, so at GHz the layer the current flows in becomes thinner and the loss grows. But over the length of one adapter
  it is on the order of 0.01 dB, much smaller than the differences in reflection and repeatability (rough guide)
- **Do not attach a cheap adapter directly to a calibration kit or an instrument port**. A center pin out of dimension spreads the slit of
  the mating jack and damages it (0-2)

## Verification with LTspice

`sim/19-connector-quality.cir` runs the `dut:` model of the figures through an LTspice AC analysis (50 Ω source and 50 Ω termination. The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other, not measurements.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 (1 nH) | 1 GHz | S11 | −24.05 dB | −24.05 dB | Agrees |
| Fig. 2 | 2.4 GHz | S11 | −16.53 dB | −16.53 dB | Agrees |
| Fig. 2 | 3 GHz | S11 / S21 | −14.65 dB / −0.15 dB | −14.65 dB / −0.15 dB | Agrees |
| Fig. 3 (0.2 nH) | 1 GHz | S11 | −38.02 dB | −38.02 dB | Agrees |
| Fig. 3 | 2.4 GHz | S11 | −30.42 dB | −30.42 dB | Agrees |
| Fig. 3 | 3 GHz | S11 | −28.48 dB | −28.48 dB | Agrees |

</details>

.meas gives magnitudes as linear values, so they were converted to dB with 20 log₁₀. The SWR (1.45, 1.08) and the repeatability table are from the equation and rough guides, not checked with LTspice.

## Sources

Original work.

See also: [SMA connector (Wikipedia)](https://en.wikipedia.org/wiki/SMA_connector), [Standing wave ratio (Wikipedia)](https://en.wikipedia.org/wiki/Standing_wave_ratio)
