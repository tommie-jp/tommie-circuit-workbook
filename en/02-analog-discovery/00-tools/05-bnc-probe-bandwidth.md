---
book: analog-discovery
chapter: 0
id: 0-5
title: The BNC adapter and the 10:1 probe — 9 MHz versus 30 MHz of bandwidth
tier: 100
source: 自作 (帯域の数値は Digilent の Analog Discovery 3 の公式仕様)
board: —
ja: 213f7a45e7ae8a65a7f2a147b75f12399e78b3fc
---

# 0-5 The BNC adapter and the 10:1 probe — 9 MHz versus 30 MHz of bandwidth

The Analog Discovery 3 (AD3) can measure with the supplied **wires** (flying leads), but with the separately sold
**BNC adapter** in between, connecting coaxial cables or a 10:1 probe, the bandwidth becomes much
wider. Here only the wires are used: a sine wave runs through the loopback (0-3), its frequency is
raised, and the drop in amplitude around the nominal bandwidth (9 MHz) is checked. The BNC adapter itself does not change the meaning of pins
such as `1+` / `W1`, so it is not drawn in the figure (only the connector changes).

This exercise checks the nominal bandwidth (9 MHz), so the frequency is raised beyond 3 MHz. No circuit is built (loopback).

No wiring diagram is given. No board is used: the measurement is only the loopback (0-3), W1 connected straight to 1+ with the supplied wire. What is looked at is how the amplitude falls with frequency, so a graph is given instead of an oscilloscope screen.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/circuit/05-bnc-probe-bandwidth.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback wiring (same as 0-3)
parts:
  W1: sine 1,1 1,3 1
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

The wiring is the same as 0-3. The amplitude stays at 1 V (Vpp 2 V) and only the frequency changes.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, amplitude 1 V, frequency switched 100 kHz → 0.8 MHz → 2.9 MHz → 9 MHz |
| Scope (CH1) | DC, Range about ±2 V, Auto trigger |

## Values to check

With the supplied wires (flying leads) on the 2×15 header, the official documents
(the Analog Discovery 3 Specifications, the Bandwidth item) give **the same numbers for the oscilloscope (Scope)
and the signal generator (Wavegen)**:
**9 MHz @ −3 dB, 2.9 MHz @ −0.5 dB, 0.8 MHz @ −0.1 dB**.
The loopback reads the W1 output with CH1, so **the attenuation of two stages, the generator and the oscilloscope,
applies**. It is the product of the frequency responses of the stages, so the dB values add. 100 kHz is
low enough compared with the bandwidth, so the Vpp there (2.00 V) is the reference.

| Frequency | Specified attenuation of one stage (each instrument) | Attenuation of the loopback (two stages) | Expected Vpp (calculated) | Ratio to 100 kHz |
| --- | --- | --- | --- | --- |
| 100 kHz | 0 dB (reference) | 0 dB | 2.00 V | 100% |
| 0.8 MHz | −0.1 dB | −0.2 dB | about 1.95 V | about 97.7% |
| 2.9 MHz | −0.5 dB | −1.0 dB | about 1.78 V | about 89.1% |
| 9 MHz | −3 dB | −6 dB | about 1.00 V | about 50.1% |

The three points of the specification are typical values, so measurements normally differ a little from these calculated values (not verified).
Even so, Vpp starts to fall visibly above about 1 MHz and is
about half at 9 MHz.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/graph/05-bnc-probe-bandwidth.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 2 Loopback Vpp falls to 1.0 V at 9 MHz
x: Frequency Hz log 100k..20M
y: Amplitude Vpp V 0..2.2
lines:
  From the spec V:
    - 100k 2.00
    - 800k 1.954
    - 2.9M 1.783
    - 9M 1.002
notes:
  - mark 800k
  - mark 2.9M
  - mark 9M
  - level 1.0V
```

</details>

The −3 dB of one stage is at 9 MHz (about 30 % less voltage), so the loopback is about half at 9 MHz.
This is a bandwidth limit on the side of the supplied wires, not a fault of the Analog Discovery 3 itself (the breakdown of the cause
is not given in the specification, and whether it comes from parasitic inductance and capacitance is not verified).
To read the attenuation of the Scope stage alone, a source other than Wavegen is needed.

**With the BNC adapter in between**, the same document gives an oscilloscope bandwidth of
**30 MHz+ @ −3 dB, 15 MHz @ −0.5 dB, 6 MHz @ −0.1 dB** (the signal generator also widens to
**12 MHz @ −3 dB, 4 MHz @ −0.5 dB, 1 MHz @ −0.1 dB**). The standard in this textbook is
the value with the BNC adapter. The 9 MHz straight from the header is a note saying "this far without the adapter."
In the loopback the generator and the oscilloscope are in series, so
with the wires both fall around the same 9 MHz and the combination gives the table above, but with the BNC adapter
**the signal generator's 12 MHz becomes the bottleneck of the whole** (lower than the oscilloscope's 30 MHz+). This measurement through the BNC adapter
is not done here, where no real adapter is used. 0-6 compares the same 5 MHz square wave
on wires and on coax, and 2-9 covers compensating the 10:1 probe.

The 10:1 probe is used together with the BNC adapter (the probe itself plugs in at a BNC end).
Many commercial 10:1 probes have a bandwidth of tens to a hundred MHz or more, and when correctly compensated
the bandwidth of the oscilloscope itself (30 MHz+ with the BNC adapter) is kept as it is. **When the probe compensation
is off, not just the bandwidth but the shape of the waveform itself is distorted**. That is the theme of 2-9.

## Verification with LTspice

`sim/05-bnc-probe-bandwidth.cir` treats the generator and the Scope each as a first-order low-pass filter with f<sub>−3dB</sub> = 9 MHz and stacks the two stages with a buffer between them.
This model is an assumption, **not a measurement** (the three points of the specification, −0.1, −0.5 and −3 dB, do not sit exactly on the shape of a first-order low-pass).

<details><summary>Results table</summary>

| Frequency | Text (calculated from the spec, two stages) | LTspice (one stage / two stages) | Verdict |
| --- | --- | --- | --- |
| 0.8 MHz | −0.2 dB, about 1.95 V | −0.03 dB / −0.07 dB | the spec's −0.1 dB is larger than the first-order shape. The text uses the spec's numbers as they are (the safe side) |
| 2.9 MHz | −1.0 dB, about 1.78 V | −0.43 dB / −0.86 dB | as above. First order stops 0.1 dB short of the spec (−0.5 dB) |
| 9 MHz | −6 dB, about 1.00 V | −3.01 dB / −6.02 dB | agrees |
| −3 dB point of two stages | not in the text | 5.8 MHz (= 9 MHz × 0.64) | for reference. The loopback reaches −3 dB below 9 MHz |

</details>

The text's "−6 dB (about half) at 9 MHz" agrees with the first-order model too. The 0.8 and 2.9 MHz rows use the three points of the spec as they are and fall 0.1–0.2 dB more than the first-order model. That matches the note in the text that these are rough guides before measurement.

## Sources

Original work. The bandwidth figures are from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Bandwidth items of the oscilloscope and the signal generator, two columns, with and without the BNC adapter).
Fig. 2 is calculated from the three points of this specification and the 100 kHz reference, not measured.
