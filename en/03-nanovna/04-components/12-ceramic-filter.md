---
book: nanovna
chapter: 4
id: 4-12
title: Ceramic Filter / SAW (as a Part)
tier: 100
source: 自作
board: PF
device: H4
ja: 2c6fdf817d6aefadde5bfd5278da51b28843ace7
---

# 4-12 Ceramic Filter / SAW (as a Part)

The **ceramic filter** for the intermediate frequency of an FM radio (10.7 MHz) is a 3-pin part that passes only a narrow band by the mechanical
resonance of a piezoelectric ceramic. Treating it as a filter built from coils and capacitors (Chapter 6) packed into
one part, look at the width it passes and how to handle its **input and output impedance, which is not 50 Ω**.
A part on the same idea is the **SAW filter** (surface acoustic wave), used from several hundred MHz to GHz.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures).

## Schematic

The ceramic filter is made for an input and output of **330 Ω**. Connected directly to the 50 Ω NanoVNA,
the shape of the passband breaks down. So **270 Ω in series** is inserted to make what the filter sees
50 + 270 = 320 Ω (≈ 330 Ω).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/12-ceramic-filter.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 10.7 MHz ceramic filter in 330 Ω via 270 Ω
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 3,2 5,2 270
  FL1:
    type: ic3
    at: 7,2
    label: SFELF10M7
    pins: [IN, GND, OUT]
  R2: resistor 9,2 11,2 270
  J2: sma 12,2 CH1
  G1: ground 2,3
  G2: ground 7,4
  G3: ground 12,3
wires:
  - J1.1 -- 3,2
  - 5,2 -- FL1.IN
  - FL1.GND -- 7,4
  - FL1.OUT -- 9,2
  - 11,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 12,3
```

</details>

| Part | Value | Caution |
| --- | --- | --- |
| FL1 | Murata SFELF10M7FA00-B0 (10.700 MHz ± 30 kHz, 3 dB width 280 ± 50 kHz, insertion loss 4.0 ± 2.0 dB, input and output 330 Ω) | pins are ① input, ② GND, ③ output (the outline drawing of the catalog. Same as 6-12) |
| R1, R2 | 270 Ω (E24) | the E24 value close to 330 − 50 = 280 Ω |

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/12-ceramic-filter.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Ceramic filter and two 270 Ω resistors
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  R1: resistor b10 f10 270
  FL1: ic3 g10 h10 i10 SFELF10M7
  R2: resistor j10 n10 270
wires:
  - a10 -- b10
  - f10 -- g10
  - i10 -- j10
  - n10 -- x10
  - h10 -- h7 black
  - 09 -- b9 black
  - b9 -- GND black
  - GND -- h7 black
  - h7 -- o7 black
  - y9 -- o9 black
  - o9 -- o7 black
```

</details>

- Drop the middle pin of FL1 (h10) to the GND of row 7 by the shortest path. If the GND pin is long, the attenuation outside the band
  gets shallower (the input and output couple through the GND wire)
- Put R1 and R2 right next to the pins of the filter. The 330 Ω that the filter sees is set at the position of these resistors

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 10.3 MHz–11.1 MHz (center 10.7 MHz, width 800 kHz. About 3 times the 3 dB width. Wider than this, the swing of the X of S11 sets the scale and the peak of R is squashed) |
| Points | 401 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable end (the SMA of the fixture) |
| Display | Log Mag of S21 and R, X of S11 |
| Model assumptions | equivalent circuit. The filter is taken as a 2-stage Butterworth in a 330 Ω system (center 10.7 MHz, width 280 kHz), with no loss |

The screen you should see (ideal model including R1 and R2).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/12-ceramic-filter.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10.3M-11.1M 401
title: Fig. 3 Ceramic filter — −16.1 dB at 10.7 MHz, 280 kHz wide
dut:
  - series R 270
  - series L 265.3u
  - series C 0.834p
  - shunt L 90.83n cp 2.436n
  - series R 270
traces:
  - S21 logmag
  - S11 r
  - S11 x
markers:
  - 10.56M
  - 10.7M
  - 10.84M
notes:
  - band 10.56M 10.84M
```

</details>

## SAW filters

A SAW filter (for the front end of receivers at 315 MHz, 433.92 MHz and so on) can be measured on the same idea.

- Most are **surface-mount** (a few mm square), so mount one on a breakout board before plugging it into the fixture of 3-1
- Many are made for an input and output of 50 Ω, and need no resistor like the 270 Ω (check the datasheet)
- Because the frequency is high, the length of the fixture's lines matters. **It is close to the limit of the fixture seen in 3-6 (about 300 MHz)**,
  so apply port extension (3-7) or de-embedding (3-8) before reading

## Values to check

Calculated values (from the equivalent circuit and R1, R2).

| Frequency | S21 | R + jX of S11 | How to read it |
| --- | --- | --- | --- |
| 10.56 MHz | −19.2 dB | 380.6 Ω − j316.4 Ω | lower edge of the band (−3 dB from the center) |
| 10.7 MHz | −16.1 dB | 590.0 Ω − j0.1 Ω | center |
| 10.84 MHz | −19.1 dB | 381.6 Ω + j312.5 Ω | upper edge of the band (−3 dB from the center) |

- **Even at the center, S21 is −16.1 dB.** The two 270 Ω resistors turn much of the power into heat
  (the price of making what the filter sees 330 Ω. S21 = 50 / 320 = 0.156). A real part adds the filter's own insertion loss
  (4.0 ± 2.0 dB in the catalog) and comes out below the ideal dashed line
- **Read the width of the band where it has fallen 3 dB from the center value** (not from 0 dB).
  Compare it with the "3 dB bandwidth" of the datasheet
- **S11 does not become small even at the center.** What the 270 Ω matches is the filter side; seen from the
  50 Ω of the NanoVNA it stays a 590 Ω (270 + 320) load at the center (S11 is −1.5 dB). To make S11 small, put an L-type matching network (7-4)
  between 50 Ω and 330 Ω
- If you remove the 270 Ω and connect directly to 50 Ω, peaks and dips (ripple) appear in the band and the width changes too.
  Measuring with and without them shows that this is **a part whose shape changes with the impedance it sees**

## Verification with LTspice

In `sim/12-ceramic-filter.cir`, the `dut:` model of the figure was put through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 10.56 MHz | S21 / R / X | −19.17 dB / 380.6 Ω / −316.4 Ω | −19.17 dB / 380.6 Ω / −316.4 Ω | Agrees |
| Fig. 3 | 10.7 MHz | S21 / R / X | −16.12 dB / 590.0 Ω / −0.1 Ω | −16.12 dB / 590.0 Ω / −0.0522 Ω | Agrees |
| Fig. 3 | 10.84 MHz | S21 / R / X | −19.11 dB / 381.6 Ω / 312.5 Ω | −19.11 dB / 381.6 Ω / 312.5 Ω | Agrees |

</details>

All 3 points agree with the figure readings.

## Sources

Original work. The values of the SFELF10M7FA00-B0 (center 10.700 MHz ± 30 kHz, 3 dB bandwidth 280 ± 50 kHz,
insertion loss 4.0 ± 2.0 dB, input and output 330 Ω) and the pin order are from the Murata catalog
"CERAFIL (Filters/Traps/Discriminators) for Audio/Visual" (Cat.No.P50E).

See also: [Piezoelectricity (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/圧電)
