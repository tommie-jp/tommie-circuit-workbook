---
book: nanovna
chapter: 4
id: 4-3
title: ESR vs Frequency of an Electrolytic Capacitor
tier: 50
source: 自作
board: PF
device: H4
ja: c7a19291d5a62e29aa769b4efb23f2258b6a17e7
---

# 4-3 ESR vs Frequency of an Electrolytic Capacitor

Because an electrolytic capacitor has a large capacitance, its series resistance (ESR) cannot be ignored either. A 100 µF
aluminum electrolytic capacitor is plugged into the series fixture of 3-1, and for each frequency you tell whether |Z| is dominated by the capacitance, the ESR or the
inductance of the pins (ESL).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/03-electrolytic-capacitor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 An electrolytic capacitor in the series fixture
parts:
  J1: sma 2,2 mirror CH0
  C1: ecap 4,2 6,2 100u
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
```

</details>

C1 has polarity. The pin written first (the J1 side) is +.

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/03-electrolytic-capacitor.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Aluminum electrolytic in the series fixture
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  C1: capacitor/electrolytic f10 i10 100u v=16V
wires:
  - a10 -- f10
  - i10 -- x10
  - 09 -- y9 black
```

</details>

An electrolytic capacitor with pins has a larger ESL than a multilayer ceramic. Here the
ESR is estimated at ≈ 0.8 Ω (a typical value for a general-purpose part) and the ESL at ≈ 8 nH.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 50 kHz–50 MHz |
| Points | 401 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (the SMA of the fixture) |
| Display | \|Z\| of S11 (logarithmic). End in a short to make it a one-port Z measurement |

The screen you should see (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/03-electrolytic-capacitor.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50k-50M 401
title: Fig. 3 100 µF electrolytic — flat at ESR, up from 15.9 MHz
dut:
  - series C 100u esr 0.8 esl 8n
  - short
traces:
  - S11 z
markers:
  - 1M
  - 15.9M
  - 50M
notes:
  - text 1M 0.4Ω: flat at the 0.8 Ω ESR from 178 kHz (SRF) to 1 MHz
```

</details>

## Values to check

Calculated values. It moves from capacitive through the ESR dip (SRF = 1 / (2π√(ESL·C)) (π is pi)) to inductive.

| Frequency | \|Z\| | Dominant component |
| --- | --- | --- |
| 178 kHz (SRF) | 0.80 Ω | ESR only (bottom of the dip) |
| 1 MHz | 0.80 Ω | almost all ESR (X is still 0.05 Ω) |
| 15.9 MHz (X = ESR) | 1.13 Ω | ESR and ESL of the same size |
| 50 MHz | 2.64 Ω | inductive (ωL (ω is omega)) |

The frequency at which capacitive turns to ESR (the point where Xc = ESR) is
1 / (2π·C·ESR) ≈ 2 kHz, **below the lower limit of the H4 (50 kHz)**. So with this combination of capacitance and
ESR, the ESR (or the ESL) dominates almost from the start of the range the H4 can sweep,
and the capacitive downward slope lies outside the sweep.

What this shows:

- **An electrolytic capacitor with a large capacitance behaves as "just a resistor (the ESR)" over most of the
  low frequencies.** This is why |Z| is almost constant regardless of frequency
- Around 178 kHz–1 MHz is the region where the ESR can be read directly. This is why datasheets give the ESR at
  a single frequency (100 kHz or 120 Hz)
- Above 15.9 MHz the ESL starts to take effect, and the electrolytic capacitor can no longer be used as a
  decoupling capacitor for high frequencies. This leads to the parallel decoupling of 4-8

## Verification with LTspice

In `sim/03-electrolytic-capacitor.cir`, the `dut:` model of the figure was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 MHz | \|Z\| | 0.8 Ω | 0.801 Ω | Agrees |
| Fig. 3 | 15.9 MHz | \|Z\| | 1.1 Ω | 1.13 Ω | Agrees |
| Fig. 3 | 50 MHz | \|Z\| | 2.6 Ω | 2.64 Ω | Agrees |

</details>

All 3 points agree with the figure readings.

## Sources

Original work.

See also: [Electrolytic capacitor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/電解コンデンサ), [Equivalent series resistance (Wikipedia)](https://en.wikipedia.org/wiki/Equivalent_series_resistance)
