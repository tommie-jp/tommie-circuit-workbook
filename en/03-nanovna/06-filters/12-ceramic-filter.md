---
book: nanovna
chapter: 6
id: 6-12
title: Ceramic Filters 455 kHz / 10.7 MHz
tier: 100
source: 自作。フィルタの規格は Murata CERAFIL のカタログ (Cat.No.P50E の SFELF10M7FA00-B0、Cat.No.P05E-16 の CFULA455KE4A-B0)
board: PF
device: H4
ja: c4293bb492ec2d63fe814d7939c34172161cd229
---

# 6-12 Ceramic Filters 455 kHz / 10.7 MHz

The intermediate frequency (IF) of a radio uses a **ceramic filter**, a band-pass for a fixed
frequency made into a single part. FM radios use **10.7 MHz** and AM radios **455 kHz**.
It has 3 pins (input, GND, output) and gives steep skirts without building many LC stages.
Its input and output impedance is not 50 Ω, though (330 Ω for the 10.7 MHz type, 1.5 kΩ for the
455 kHz type), so to connect it to the NanoVNA **match the terminations with series resistors**.
Measure both types and compare the bandwidth and loss with the datasheet.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures instead).

## Equations checked in this experiment

A ceramic filter takes its specified shape when both sides are terminated with a fixed resistance.
The datasheet test circuit is "source internal resistance Rg + series R1 = load R2 = input/output
impedance". On the NanoVNA, Rg = 50 Ω and the load is the 50 Ω of CH1, so
**put R = Z − 50 Ω in series at the input and at the output**.

| Filter | Input/output Z | Series R (E24) | Termination (R + 50 Ω) |
| --- | --- | --- | --- |
| SFELF10M7FA00 (10.7 MHz) | 330 Ω | 280 Ω → **270 Ω** | 320 Ω |
| CFULA455KE4A (455 kHz) | 1.5 kΩ | 1.45 kΩ → **1.5 kΩ** | 1.55 kΩ |

The series R divides the voltage, so S21 drops by that much (even if the filter had zero loss).
By calculation it is **16.1 dB for the 10.7 MHz type and 29.8 dB for the 455 kHz type**. The measured S21
minus this amount is the loss of the filter itself.

Datasheet specifications (excerpt):

| Part | Center | Bandwidth | Stop side | Insertion loss | Input/output Z |
| --- | --- | --- | --- | --- | --- |
| SFELF10M7FA00-B0 | 10.700 MHz ± 30 kHz | 3 dB width 280 ± 50 kHz | 20 dB width 650 kHz or less; spurious 30 dB or more (9–12 MHz) | 4.0 ± 2.0 dB | 330 Ω |
| CFULA455KE4A-B0 | 455 kHz ± 1.5 kHz | 6 dB width ±7.5 kHz or more | 40 dB width ±15 kHz or less; stopband 27 dB or more (within ±100 kHz) | 6.0 dB or less | 1.5 kΩ |

The pin order of both is **① input, ② GND, ③ output** (outline drawing in the catalog).
The test circuit of both is "Rg + R1 = R2 = input/output Z"; for the 10.7 MHz type it gives Rg 50 Ω,
R1 280 Ω, R2 330 Ω.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/12-ceramic-filter-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 10.7 MHz ceramic filter (270 Ω on each side)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 3,2 5,2 270
  U1: ceramic-filter 7,2 SFELF10M7
  R2: resistor 9,2 11,2 270
  J2: sma 13,2 CH1
  G1: ground 2,3
  G2: ground 7,4
  G3: ground 13,3
wires:
  - J1.1 -- 3,2
  - 5,2 -- U1.IN
  - U1.OUT -- 9,2
  - 11,2 -- J2.1
  - U1.GND -- 7,4
  - J1.2 -- 2,3
  - J2.2 -- 13,3
```

</details>

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/12-ceramic-filter-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 455 kHz ceramic filter (1.5 kΩ on each side)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 3,2 5,2 1.5k
  U1: ceramic-filter 7,2 CFULA455KE4A
  R2: resistor 9,2 11,2 1.5k
  J2: sma 13,2 CH1
  G1: ground 2,3
  G2: ground 7,4
  G3: ground 13,3
wires:
  - J1.1 -- 3,2
  - 5,2 -- U1.IN
  - U1.OUT -- 9,2
  - 11,2 -- J2.1
  - U1.GND -- 7,4
  - J1.2 -- 2,3
  - J2.2 -- 13,3
```

</details>

- The pin order is ① input, ② GND, ③ output. When you change to another part, **check it on the datasheet
  drawing before** inserting it
- Do not apply DC to a ceramic filter (a datasheet caution). The NanoVNA puts out no DC,
  so this setup is fine as it is, but when you build it into a circuit, put a capacitor at the output

## Wiring diagram

Seen from the component side. The two boards differ only in the resistors and the filter; the layout is the same.
**U1 is drawn in place of the real part as a 3-pin part (TO-92 shape)**. The real part is a flat box.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/12-ceramic-filter-1.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 3 Building the 10.7 MHz type on perfboard
parts:
  J1: sma/female-edge a10 09
  R1: resistor c10 f10 270
  U1: ic3 h10 i10 j10 SFELF10M7
  R2: resistor l10 o10 270
  J2: sma/female-edge x10 y9
wires:
  - a10 -- c10
  - f10 -- h10
  - j10 -- l10
  - o10 -- x10
  - i10 -- i7 black
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- i7 black
  - i7 -- o7 black
  - y9 -- o9 black
  - o9 -- o7 black
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/12-ceramic-filter-2.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 4 Building the 455 kHz type on perfboard
parts:
  J1: sma/female-edge a10 09
  R1: resistor c10 f10 1k5
  U1: ic3 h10 i10 j10 CFULA455
  R2: resistor l10 o10 1k5
  J2: sma/female-edge x10 y9
wires:
  - a10 -- c10
  - f10 -- h10
  - j10 -- l10
  - o10 -- x10
  - i10 -- i7 black
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- i7 black
  - i7 -- o7 black
  - y9 -- o9 black
  - o9 -- o7 black
```

</details>

- Take the middle pin (GND) of U1 by the shortest path to the GND strip right below it (row l)

## Sweep settings

| Item | 10.7 MHz type | 455 kHz type |
| --- | --- | --- |
| Range | 9.7–11.7 MHz (2 MHz wide) | 425–485 kHz (60 kHz wide) |
| Points | 201 (every 10 kHz) | 121 (every 500 Hz) |
| Calibration | SOLT; calibrate again for each range (1-4) | Same |
| Display | Log Mag of S21 | Same |

The figure's model is a 4-section LC band-pass **equivalent circuit** made to match the specified bandwidth
(a rough guide to the shape, not what is inside the real part). Resistors are put in the series resonators so that
the loss is 4 dB, the middle of the specification. The **expected screen** for the 10.7 MHz type:

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/12-ceramic-filter-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 9.7M-11.7M 201
title: Fig. 5 10.7 MHz (equiv.) — center −20.1 dB, 3 dB 282 kHz
dut:
  - series R 270
  - shunt L 209.8n
  - shunt C 1055p
  - series L 277.3u esr 187
  - series C 0.7979p
  - shunt L 86.89n
  - shunt C 2546p
  - series L 114.9u esr 187
  - series C 1.926p
  - series R 270
traces:
  - S21 logmag
markers:
  - 10.56M
  - 10.7M
  - 10.8425M
  - 11.2M
notes:
  - band 10.56M 10.8425M
```

</details>

The 455 kHz type:

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/12-ceramic-filter-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 425k-485k 121
title: Fig. 6 455 kHz (equiv.) — center −33.8 dB, 6 dB 16 kHz
dut:
  - series R 1500
  - shunt L 24.11u
  - shunt C 5076p
  - series L 27.57m esr 907
  - series C 4.438p
  - shunt L 9.985u
  - shunt C 12250p
  - series L 11.42m esr 907
  - series C 10.71p
  - series R 1500
traces:
  - S21 logmag
markers:
  - 446.9k
  - 455k
  - 463.3k
  - 480k
notes:
  - band 446.9k 463.3k
```

</details>

## Values to check

Calculated values (from the equivalent circuit above).

| Fig. | Marker | Frequency | S21 | Meaning |
| --- | --- | --- | --- | --- |
| Fig. 5 | 1 | 10.560 MHz | −23.12 dB | lower edge of the 3 dB width |
| Fig. 5 | 2 | 10.700 MHz | **−20.12 dB** | center; 16.1 dB of the resistors + 4.0 dB of the filter |
| Fig. 5 | 3 | 10.8425 MHz | −23.12 dB | upper edge of the 3 dB width (282 kHz wide) |
| Fig. 5 | 4 | 11.200 MHz | −53.13 dB | 500 kHz above the center |
| Fig. 6 | 1 | 446.9 kHz | −39.89 dB | lower edge of the 6 dB width |
| Fig. 6 | 2 | 455.0 kHz | **−33.83 dB** | center; 29.8 dB of the resistors + 4.0 dB of the filter |
| Fig. 6 | 3 | 463.3 kHz | −39.85 dB | upper edge of the 6 dB width (16.4 kHz wide) |
| Fig. 6 | 4 | 480.0 kHz | −69.65 dB | 25 kHz above the center |

- Subtracting the share of the series resistors (16.1 dB, 29.8 dB) from the measured S21 gives the insertion loss
  of the filter itself. The specification for both is 6 dB or less
- The skirts of the equivalent circuit are gentler than the specification. The 20 dB width of the 10.7 MHz type is 646 kHz (specification 650 kHz or less), and the 40 dB width of the 455 kHz type is 55 kHz (specification 30 kHz or less). **The skirts of the real part
  should be steeper than the figure**; judge pass or fail by the datasheet numbers

What it shows:

- **A single part gives a band-pass narrower and steeper than multi-stage LC (6-3)**. The center
  frequency is set at the factory and needs no adjustment
- The specified bandwidth and loss are **values measured with a fixed termination**. Connected straight to 50 Ω, the shape
  breaks down (the load on the internal resonators changes). When you try a part, match the termination first
- Matching with series resistors is simple, but S21 drops by 16–30 dB. That much less of the NanoVNA's
  dynamic range (roughly 70 dB as a rough guide) is left for looking at the skirts.
  Low-loss ways of matching (L network matching, transformers) are treated in 6-21

## Verification with LTspice

`sim/12-ceramic-filter.cir` puts the `dut:` model of the figure through an LTspice AC analysis (50 Ω source and 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 5 | 10.56 MHz | S21 | −23.12 dB | −23.14 dB | Agrees |
| Fig. 5 | 10.7 MHz | S21 | −20.12 dB | −20.17 dB | Agrees |
| Fig. 5 | 10.8425 MHz | S21 | −23.12 dB | −23.12 dB | Agrees |
| Fig. 5 | 11.2 MHz | S21 | −53.13 dB | −53.12 dB | Agrees |
| Fig. 6 | 446.9 kHz | S21 | −39.89 dB | −39.91 dB | Agrees |
| Fig. 6 | 455 kHz | S21 | −33.83 dB | −33.86 dB | Agrees |
| Fig. 6 | 463.3 kHz | S21 | −39.85 dB | −39.88 dB | Agrees |
| Fig. 6 | 480 kHz | S21 | −69.65 dB | −69.65 dB | Agrees |

</details>

All 8 points agree with the figure readings.

The widths in the text (3 dB width 282 kHz and 20 dB width 646 kHz in Fig. 5; 6 dB width 16.4 kHz and 40 dB width 55 kHz in Fig. 6) were recounted by sweeping the equivalent circuit finely, and agree at 282.6 / 646.1 / 16.4 / 55.3 kHz.

## Sources

Original work. The ceramic filter specifications and test circuits come from the Murata catalogs
"CERAFIL (Filters/Traps/Discriminators) for Audio/Visual" (Cat.No.P50E, the SFELF10M7FA00-B0 row) and
"Ceramic Filters (CERAFIL) / Ceramic Discriminators" (Cat.No.P05E-16, the CFULA455KE4A-B0 row).

See also: [Ceramic filter (Wikipedia)](https://en.wikipedia.org/wiki/Ceramic_filter)
