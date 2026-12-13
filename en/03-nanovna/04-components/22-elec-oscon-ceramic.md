---
book: nanovna
chapter: 4
id: 4-22
title: Electrolytic vs OS-CON vs ceramic
tier: 200
source: 自作
board: PF
device: H4
ja: f6cbe03b7d13c6fb0f96b71a9a0a41593154c205
---

# 4-22 Electrolytic vs OS-CON vs ceramic

A large capacitance for power supply decoupling or the output of a switching power supply is chosen mainly from three kinds:
**aluminum electrolytic** (liquid electrolyte), aluminum solid electrolytic capacitors with a conductive polymer such as **OS-CON**, and **multilayer ceramic** (MLCC).
Even at the same "100 µF" or "10 µF", their \|Z\| (magnitude of impedance) at high frequencies differs by orders of magnitude.
In 4-3 the 0.8 Ω ESR (equivalent series resistance) of an electrolytic was read from \|Z\| in S11. The ESR of an OS-CON is a few tens of mΩ and that of a ceramic a few mΩ, which
S11 cannot read. So the **parallel fixture** (shunt) of 3-2 reads them from S21, and the three are compared on the same scale.

## Equations checked in this experiment

All three are written as C, ESR and ESL (equivalent series inductance) in series.

- \|Z\| = √(ESR² + (2πf·ESL − 1 / (2πf·C))²) (π, pi). At SRF (self-resonant frequency) = 1 / (2π√(ESL·C)), \|Z\| = ESR
- Shunt S21 = 2Z / (2Z + 50). If Z is well below 25 Ω, \|S21\| ≈ \|Z\| / 25, that is, **\|Z\| = 25·\|S21\|**
  (each −20 dB drop in S21 is 1/10 in \|Z\|)

| Capacitor (model, rough guide) | C | ESR | ESL | SRF |
| --- | --- | --- | --- | --- |
| Aluminum electrolytic (general purpose, 16 V) | 100 µF | 0.8 Ω | 8 nH | 177.9 kHz |
| OS-CON (conductive polymer, 16 V) | 100 µF | 25 mΩ | 5 nH | 225.1 kHz |
| Multilayer ceramic (X7R, leaded, 25 V) | 10 µF | 5 mΩ | 3 nH | 918.9 kHz |

The electrolytic values are the same as in 4-3. The OS-CON and ceramic values are rough guides matched to the orders of magnitude often seen in datasheets for parts of this size,
not the values of a particular part number. Compare them with the ESR (100 kHz) in the datasheet of the part you bought.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/22-elec-oscon-ceramic.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Capacitor to GND in the parallel fixture (swap each)
parts:
  J1: sma 2,2 mirror CH0
  J2: sma 8,2 CH1
  C1: ecap 5,2.75 5,4.25 100u
  G1: ground 2,3
  G2: ground 8,3
  G3: ground 5,4.75
wires:
  - J1.1 -- 5,2 -- J2.1
  - 5,2 -- 5,2.75
  - 5,4.25 -- 5,4.75
  - J1.2 -- 2,3
  - J2.2 -- 8,3
```

</details>

- C1 is swapped between the electrolytic, the OS-CON and the ceramic one at a time. The polarized electrolytic and OS-CON go with + on top (the signal line side)
- No DC voltage is applied (only the NanoVNA output). The capacitance of a ceramic drops with DC voltage, but this measurement does not show it

## Wiring diagram

Insert C1 in place of R1 in the parallel fixture of 3-2 (placed as in 4-8).

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/22-elec-oscon-ceramic.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 C1 in the perfboard parallel fixture (OS-CON fitted)
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  C1: capacitor/electrolytic h10 h7 100u v=16V
wires:
  - a10 -- h10
  - h10 -- x10
  - 09 -- b9 black
  - b9 -- GND black
  - GND -- h7 black
  - h7 -- o7 black
  - o7 -- o9 black
  - o9 -- y9 black
```

</details>

- Seat the body of C1 on the board and cut its wires as short as possible. The OS-CON is drawn as a part of the same shape as an aluminum electrolytic (the figure has no OS-CON part type)
- **Keep the GND return short**: the length of the black wire from the − wire of C1 (h7) to the shells of J1 and J2 adds directly to the ESL.
  This measurement reads mΩ, so run the GND bus on row 7 to the SMA connectors on both sides with thick wire

## Parts

| Part | Value | Note |
| --- | --- | --- |
| C1 (first) | 100 µF 16 V, aluminum electrolytic (general purpose) | E6. The same one as in 4-3 will do |
| C1 (second) | 100 µF 16 V, OS-CON (conductive polymer aluminum solid electrolytic) | E6 |
| C1 (third) | 10 µF 25 V, X7R, leaded multilayer ceramic | E6 |
| J1, J2 | edge-mount SMA (female) | 2 |
| Board | 5×7 cm perfboard | the fixture of 3-2 |

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures it with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 50 kHz–2 MHz (to see the dip), 50 kHz–50 MHz (up to the ESL slope) |
| Points | 401 |
| Calibration | SOLT, at the cable ends (just before they plug into the fixture's SMA connectors). After Thru, check that the fixture **with nothing inserted** gives S21 = 0 dB |
| Display | Log Mag of S21 (10 dB/div). Averaging 4 times or more |

- **The dynamic range of the H4 is 70 dB up to 300 MHz** (the lower limit of S21 is about −70 dB). The ceramic's dip (−74 dB) is below the limit and
  is buried in the noise floor and cannot be read (it comes out shallower than the calculated value)
- When reading mΩ at low frequency, current through the shields of the CH0 and CH1 cables mixes into the measurement (the shield resistance appears added to \|Z\|).
  Wind the CH1 cable a few times through a ferrite core, and check that the dip depth does not change (rough guide)

The screen you should see for the OS-CON (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/22-elec-oscon-ceramic.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 50k-2M 401
title: Fig. 3 OS-CON 100 µF — −60 dB dip at 225 kHz (ESR 25 mΩ)
dut:
  - shunt C 100u esr 0.025 esl 5n
traces:
  - S21 logmag
expect:
  - match: S21 LOGMAG
    why: the top of LOGMAG is fixed at 0 dB, and 10 dB/div is needed to fit the −60 dB dip in the frame. Read the dip depth with the marker
markers:
  - 100k
  - 225.1k
  - 1M
```

</details>

The three \|Z\| curves overlaid on logarithmic axes (values calculated from the models, not a NanoVNA screen).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/graph/22-elec-oscon-ceramic.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 |Z| of the three capacitors (calculated values)
x: Frequency Hz log 50k..50M
y: Impedance Ω log 0.001..10
lines:
  Electrolytic 100µF Ω: sqrt(0.8^2 + (2*pi*x*8n - 1/(2*pi*x*100u))^2)
  OS-CON 100µF Ω: sqrt(0.025^2 + (2*pi*x*5n - 1/(2*pi*x*100u))^2)
  Ceramic 10µF Ω: sqrt(0.005^2 + (2*pi*x*3n - 1/(2*pi*x*10u))^2)
notes:
  - mark 100k
  - mark 1M
  - mark 10M
```

</details>

## Values to check

Calculated values (models in the table above). S21 is from the shunt equation.

| Capacitor | \|Z\| / S21 at 100 kHz | \|Z\| / S21 at 1 MHz | \|Z\| / S21 at 10 MHz | \|Z\| / S21 at the dip (SRF) |
| --- | --- | --- | --- | --- |
| Electrolytic | 0.800 Ω / −30.17 dB | 0.801 Ω / −30.15 dB | 0.945 Ω / −28.73 dB | 0.8 Ω / −30.17 dB (177.9 kHz) |
| OS-CON | 28.1 mΩ / −59.00 dB | 38.9 mΩ / −56.16 dB | 315 mΩ / −38.00 dB | 25 mΩ / −60.01 dB (225.1 kHz) |
| Ceramic | 157 mΩ / −44.02 dB | 5.8 mΩ / −72.70 dB | 187 mΩ / −42.53 dB | 5 mΩ / −73.98 dB (918.9 kHz) |

What it shows:

- **The electrolytic is a 0.8 Ω resistor over most of 50 kHz–10 MHz**. The OS-CON, at the same 100 µF, is **1/30** of that (25 mΩ).
  The ripple at a power supply output is the product of this \|Z\| and the current through it, so for the same current the ripple is also 1/30
- **The ceramic, though its capacitance is 1/10, has the smallest \|Z\| of the three above 452 kHz** (calculated value, because its ESL and ESR are the smallest). At 100 kHz, however,
  its smaller capacitance gives 157 mΩ, more than the OS-CON. Large capacitance handles the low frequencies, and small ESL and ESR handle the high frequencies (in parallel, as in 4-8)
- **Above 10 MHz all three are set by ESL** (electrolytic 8 nH, OS-CON 5 nH, ceramic 3 nH). The wire length and
  placement matter more than the kind (4-7)
- The smaller the ESR, the more easily \|Z\| jumps up at the resonance (anti-resonance) of ESL and C. When you put an OS-CON and a ceramic in parallel, watch for the anti-resonance peak of 4-8
- The ceramic's dip is deeper than the lower limit of the H4 (−70 dB), so in a measurement it looks cut flat around −70 dB. That is the limit of the instrument, not of the part

## Verification with LTspice

`sim/22-elec-oscon-ceramic.cir` runs the three models in shunt through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination.
The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (OS-CON) | 100 kHz | S21 | −59.00 dB | −59.00 dB | Agrees |
| Fig. 3 (OS-CON) | 1 MHz | S21 | −56.16 dB | −56.16 dB | Agrees |
| Fig. 3 (OS-CON) | 225.1 kHz | S21 | −60.01 dB | −60.01 dB | Agrees |
| Table (OS-CON) | 10 MHz | S21 | −38.00 dB | −38.00 dB | Agrees |
| Table (electrolytic) | 1 MHz | S21 | −30.15 dB | −30.15 dB | Agrees |
| Table (ceramic) | 1 MHz | S21 | −72.70 dB | −72.69 dB | Agrees |
| Table (ceramic) | 10 MHz | S21 | −42.53 dB | −42.53 dB | Agrees |

</details>

All 7 points agree. The \|Z\| of Fig. 4 uses the same equations, so the \|Z\| in the table was matched against the figure readings (arithmetic).

## Sources

Original work.

See also: [Electrolytic capacitor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/電解コンデンサ), [Polymer capacitor (Wikipedia)](https://en.wikipedia.org/wiki/Polymer_capacitor), [Ceramic capacitor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/セラミックコンデンサ)
