---
book: nanovna
chapter: 9
id: 9-4
title: Dynamic range by band — measuring the H4 (70 / 60 / 40 dB) and the V2
tier: 100
source: 自作。H4 のダイナミックレンジは販売元の仕様の値
board: —
device: V2
ja: 4eb29b76f3372a577412d290a06307cbd1d40108
---

# 9-4 Dynamic range by band — measuring the H4 (70 / 60 / 40 dB) and the V2

**Dynamic range** is the difference between the smallest value S21 can read (the floor) and 0 dB. Attenuation or isolation
deeper than this is buried in the floor (noise) and cannot be read.

The NanoVNA-H4 makes frequencies above 300 MHz from **harmonics** of the si5351 (0-1), so the floor
rises in steps from one frequency band to the next. The specified values are **70 dB (up to 300 MHz), 60 dB (up to 900 MHz) and 40 dB (up to 1.5 GHz)**.
The V2 uses the fundamental, so it has no steps. The published values for the V2 differ between versions, so **measure your own unit**.

There are 2 ways to measure.

1. **Look at the floor directly**: put a Load on both ports (do not connect CH0 and CH1) and read S21.
   The reading is noise that wobbles at random, and its upper edge is the floor
2. **Read a known attenuation**: connect SMA fixed attenuators of 20 + 20 + 10 = **50 dB** and read S21.
   If the floor is 10 dB or more below, −50 dB reads cleanly; as it nears the floor the reading wobbles; and below the floor
   the floor value appears instead of −50 dB

## Equations checked in this experiment

Condition for reading: **attenuation < dynamic range − margin (about 10 dB)**.

| Band | H4 floor (specification) | Can 50 dB be read (H4)? |
| --- | --- | --- |
| 50 kHz–300 MHz | −70 dB | yes (20 dB margin) |
| 300–900 MHz | −60 dB | yes (10 dB margin; it settles with averaging) |
| 900 MHz–1.5 GHz | −40 dB | **no** (a floor of around −40 dB appears) |

Use commercial SMA fixed attenuators (DC to a few GHz). The perfboard pads (8-3) drift in value
above 300 MHz (3-6), so they are not used in this exercise.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/circuit/04-dynamic-range.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 From CH0 through 20 + 20 + 10 dB to CH1
parts:
  J1: sma 2,3 mirror CH0
  A1:
    type: ic3
    at: 4,3
    label: 20dB
    pins: [IN, GND, OUT]
  A2:
    type: ic3
    at: 7,3
    label: 20dB
    pins: [IN, GND, OUT]
  A3:
    type: ic3
    at: 10,3
    label: 10dB
    pins: [IN, GND, OUT]
  J2: sma 12,3 CH1
  GJ1: ground 2,4
  GA1: ground 4,4
  GA2: ground 7,4
  GA3: ground 10,4
  GJ2: ground 12,4
wires:
  - J1.1 -- A1.IN
  - J1.2 -- 2,4
  - A1.OUT -- A2.IN
  - A2.OUT -- A3.IN
  - A3.OUT -- J2.1
  - A1.GND -- 4,4
  - A2.GND -- 7,4
  - A3.GND -- 10,4
  - J2.2 -- 12,4
```

</details>

- A1–A3 are SMA fixed attenuators (male-female barrels). Calibrate at the end of the cables, then
  stack the attenuators directly onto each other
- To look at the floor directly, remove the attenuators and put a Load on each of J1 and J2 (the cable ends)

## Sweep settings

The instrument is the VNA. The figures in this exercise are drawn for the NanoVNA V2 (a historical model), and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

This exercise has no wiring diagram: it measures commercial SMA attenuators and Loads, and there is no circuit to put on a board (the perfboard pads drift in value above 300 MHz and are not used).

| Item | Value |
| --- | --- |
| Range | 50 kHz–1.5 GHz on the H4, 50 kHz–3 GHz on the V2 |
| Points | 301 |
| Calibration | SOLT (at the end of the cables; redo it for each model and range, 1-4) |
| Display | S21 Log Mag |
| Averaging, bandwidth | measure once with the defaults, then once more with more averaging (or a narrower IF bandwidth). Also read how many dB the floor drops |

The screen you should see when measuring 50 dB on the **H4**. The floor of each band (the specified value) is written in as notes.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/vna/04-dynamic-range-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50k-1.5G 301
title: Fig. 2 50 dB on the H4 — floor wins above 900 MHz
dut:
  - series R 40.91
  - shunt R 10.1
  - series R 40.91
  - series R 40.91
  - shunt R 10.1
  - series R 40.91
  - series R 25.97
  - shunt R 35.14
  - series R 25.97
traces:
  - S21 logmag
markers:
  - 100M
  - 600M
  - 1.2G
notes:
  - band 900M 1.5G: floor −40 dB
  - text 150M -70dB: floor −70 dB
  - text 600M -60dB: floor −60 dB
```

</details>

- The ideal line is −50 dB everywhere. On the real unit, −50 dB can be read at 100 MHz and 600 MHz, and
  **the reading at 1.2 GHz scatters around −40 dB** (buried in the floor)
- The floor steps at 300 MHz and 900 MHz because that is where the order of the harmonic changes (0-1; the steps themselves are measured in 9-10)

The screen you should see when measuring the same 50 dB on the **V2**. Only the model and range are changed in the settings.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/vna/04-dynamic-range-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50k-3G 301
title: Fig. 3 50 dB on the V2 — floor has no steps
dut:
  - series R 40.91
  - shunt R 10.1
  - series R 40.91
  - series R 40.91
  - shunt R 10.1
  - series R 40.91
  - series R 25.97
  - shunt R 35.14
  - series R 25.97
traces:
  - S21 logmag
markers:
  - 100M
  - 1.2G
  - 2.4G
notes:
  - band 1.5G 3G: band the H4 cannot reach
```

</details>

- If the V2 can read −50 dB even at 1.2 GHz, it has 10 dB or more than the H4 in the same band
- Check whether it can read at 2.4 GHz too, and if not, what the floor is, with the two-Load method, and write it into
  the table

## Values to check

| Frequency | Ideal for 50 dB (calculated value) | H4 reading (expected) | V2 reading |
| --- | --- | --- | --- |
| 100 MHz | −50.0 dB | −50 dB (floor −70) | measure and write in |
| 600 MHz | −50.0 dB | −50 dB, wobbling a little (floor −60) | measure and write in |
| 1.2 GHz | −50.0 dB | wobbles around −40 dB (floor −40) | measure and write in |
| 2.4 GHz | −50.0 dB | not available (out of range) | measure and write in |

- **In exercises that measure a deep S21 (isolation, stopband), know this floor first**. Readings below −60 dB in 8-7 and 8-8,
  or the bottom of a filter's stopband (Chapter 6), are just the floor value if they are below the floor
- The floor drops with more averaging. A rough guide is that 4 times the averaging halves the noise (6 dB lower)

## Verification with LTspice

`sim/04-dynamic-range.cir` puts the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; a one-port `dut:` ends in a short or an open; the default series resistance LTspice gives a coil is fixed at 1 µΩ). This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2, Fig. 3 (20 + 20 + 10 dB pads) | 100 MHz, 600 MHz, 1.2 GHz, 2.4 GHz | S21 | −50.0 dB | −50.00 dB | Agrees |
| same | same | S11 | (ideal) | −119.9 dB (below the detection limit) | Agrees |

</details>

The H4 floor (70 / 60 / 40 dB) and the figure of 6 dB for 4 times the averaging (10 log₁₀ 4 = 6.02 dB) are instrument specifications and outside the scope of SPICE (the latter agrees by arithmetic).

## Sources

- The dynamic range of the NanoVNA-H4 (70 / 60 / 40 dB) is the specified value on the seller's product page
- The published values for the V2 differ between versions, so this exercise measures them

See also: [Dynamic range (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ダイナミックレンジ), [Network analyzer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ネットワークアナライザ)
