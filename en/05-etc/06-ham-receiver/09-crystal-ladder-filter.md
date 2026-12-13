---
book: etc
chapter: 6
id: 6-9
title: Crystal ladder filter — a CW passband from four 4.9152 MHz crystals, measured with the NanoVNA
tier: 300
source: 自作
board: PF
ja: e762b9a0ca434c227f8fb6dc6bf8ca7f9fe209f2
---

# 6-9 Crystal ladder filter — a CW passband from four 4.9152 MHz crystals, measured with the NanoVNA

In the [direct-conversion receiver of 6-5](05-direct-conversion.md), a station 700 Hz above the local oscillator and one 700 Hz below give the same tone
and cannot be told apart. The [superheterodyne of 6-10](10-cw-superhet.md) first moves the signal to a 4.9152 MHz intermediate frequency (IF)
and puts **a band-pass filter about 500 Hz wide** there to pass only one side. In this exercise that IF filter is built and measured.

Four crystals of the same frequency are put in series, with capacitors of the same value from the junctions to GND. Because it has the shape of a ladder it is called a **crystal ladder filter**.
An introduction with 3 crystals is in [6-7 of 03-nanovna](../../03-nanovna/06-filters/07-crystal-ladder.md). What is added here is the following 3 things.

- 4 crystals, with all the capacitors the same value (Cohn's minimum-loss type). The parts are easy to choose
- The termination resistance is not 50 Ω but **200 Ω, which suits the filter**. The peak becomes flat and the loss drops
- A procedure to measure the crystals one at a time, work out their constants and choose 4 with matching frequencies

**No Analog Discovery 3 or oscilloscope figure is included.** The quantity looked at is an S-parameter (S21), swept near 5 MHz in 25 Hz steps, so
the only instrument used is the NanoVNA (the standard LiteVNA64). No power supply is needed either (passive circuit).

## Equivalent circuit of the crystal (estimate)

A crystal unit can be represented by a series L<sub>m</sub>, C<sub>m</sub>, R<sub>s</sub> with the electrode capacitance C<sub>0</sub> in parallel
([4-6 of 03-nanovna](../../03-nanovna/04-components/06-crystal.md)). The constants of a 4.9152 MHz HC-49/S (low-profile type) differ between products, so
the values below are **typical estimates**. All the numbers in this exercise are calculated from these estimates. Measure the real ones with the procedure in "Measuring and choosing the crystals", and redo the calculation.

| Constant | Estimated value | Meaning |
| --- | --- | --- |
| f<sub>s</sub> | 4.915200 MHz | series resonant frequency |
| C<sub>m</sub> | 15 fF | series (motional) capacitance. Sets the width of the passband |
| L<sub>m</sub> | 69.9 mH | set by f<sub>s</sub> and C<sub>m</sub>. L<sub>m</sub> = 1 ÷ ((2πf<sub>s</sub>)² × C<sub>m</sub>) |
| R<sub>s</sub> | 30 Ω | series loss. Sets the loss of the filter |
| C<sub>0</sub> | 4 pF | capacitance of the electrodes and case |
| Q | about 72,000 | 2πf<sub>s</sub>L<sub>m</sub> ÷ R<sub>s</sub> |

## Capacitor values and bandwidth

In the form of Fig. 1, all 5 capacitors have the same value C. **The larger C, the weaker the coupling between crystals and the narrower the passband** (the coupling strength is C<sub>m</sub> ÷ C).
The calculated values with a 200 Ω termination are as follows.

| C (all 5) | −3 dB width | −6 dB width | −60 dB width | Loss | Center (from f<sub>s</sub>) |
| --- | --- | --- | --- | --- | --- |
| 150 pF | 680 Hz | 765 Hz | 3.28 kHz | 2.7 dB | +447 Hz |
| 180 pF | 565 Hz | 645 Hz | 2.92 kHz | 3.2 dB | +378 Hz |
| **220 pF** | **461 Hz** | **534 Hz** | **2.58 kHz** | **4.0 dB** | **+314 Hz** |
| 270 pF | 376 Hz | 440 Hz | 2.30 kHz | 5.1 dB | +258 Hz |
| 330 pF | 305 Hz | 362 Hz | 2.06 kHz | 6.4 dB | +214 Hz |

This chapter uses **C = 220 pF with a 200 Ω termination**. The −3 dB width is 461 Hz, passing one station's 700 Hz CW tone.
The ratio of the −60 dB and −6 dB widths (shape factor) is 4.8.

- **The job of the series capacitors at both ends (C1, C5).** The inner crystals (X2, X3) have a C on both sides, the end crystals (X1, X4) on only one side.
  Left like that, only the end crystals resonate low and the passband tilts. Adding the same C in series at the ends lines up the resonances of all 4.
  Leaving out C1 and C5 narrows the −3 dB width to 332 Hz with the same 220 pF, and the peak shifts to one side (calculated value)
- **The termination resistance.** Below 200 Ω the peak becomes round and narrow; above it, waves (ripple) appear in the passband.
  Up to 270 Ω there are no waves; at 390 Ω the ripple is 1.1 dB, at 680 Ω 2.9 dB (calculated values)
- **Most of the loss is the crystals' R<sub>s</sub>.** With R<sub>s</sub> of 10 Ω the loss is 1.6 dB, 30 Ω 4.0 dB, 50 Ω 6.3 dB, 80 Ω 9.7 dB (calculated values).
  Some low-profile HC-49/S parts have a large R<sub>s</sub>, so measure and choose ones with a small value

## Schematic

To match the VNA's 50 Ω to the filter's 200 Ω, a **series 150 Ω** is put at each end (50 Ω + 150 Ω = 200 Ω).
R1 and R2 are parts for measuring and are not used in the receiver of 6-10.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/circuit/09-crystal-ladder-filter.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 4-crystal ladder filter, series R for 50 Ω test
parts:
  J1: sma 1,3 mirror CH0
  R1: resistor 2,3 4,3 150
  C1: capacitor 4,3 6,3 220p
  X1: crystal 6,3 8,3 4.9152M
  C2: capacitor 8,3 8,5 220p
  X2: crystal 8,3 10,3 4.9152M
  C3: capacitor 10,3 10,5 220p
  X3: crystal 10,3 12,3 4.9152M
  C4: capacitor 12,3 12,5 220p
  X4: crystal 12,3 14,3 4.9152M
  C5: capacitor 14,3 16,3 220p
  R2: resistor 16,3 18,3 150
  J2: sma 19,3 CH1
  G1: ground 1,4
  G2: ground 8,5
  G3: ground 10,5
  G4: ground 12,5
  G5: ground 19,4
wires:
  - J1.1 -- 2,3
  - 18,3 -- J2.1
  - J1.2 -- 1,4
  - J2.2 -- 19,4
notes:
  - text 3,1.8 blue center: R for measuring
  - text 17,1.8 blue center: R for measuring
  - text 10,1.2 center: the filter itself (C1 to C5)
```

</details>

- The signal flows from CH0 at the left (VNA output) to CH1 at the right (VNA input)
- X1–X4 are in series, C2, C3 and C4 in parallel to GND, C1 and C5 in series at the ends. All 5 capacitors are 220 pF
- The series 150 Ω resistors reduce the signal. 6.0 dB each at the input and output, **12.0 dB** in total, is added on top of the measured S21
  (the power ratio 50 ÷ 200, twice). The loss of the filter itself is "measured value − 12.0 dB"

## Wiring diagram

Seen from the component side. A 5×7 cm perfboard is used sideways, with the parts in one row from the edge-mount SMA at the left to the edge-mount SMA at the right.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/perfboard/09-crystal-ladder-filter.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
title: Fig. 2 Built on a perfboard (2 edge-mount SMA)
board:
  size: 7x5cm
  h: 1.6mm
  material: FR-4
  silk: board
  slots: on
parts:
  J1: sma/female-edge a10 09
  R1: resistor b10 b13 150
  C1: capacitor c13 d13 220p
  X1: crystal/hc49 e13 g13 4.9152M
  C2: capacitor h13 h10 220p
  X2: crystal/hc49 i13 k13 4.9152M
  C3: capacitor l13 l10 220p
  X3: crystal/hc49 m13 o13 4.9152M
  C4: capacitor p13 p10 220p
  X4: crystal/hc49 q13 s13 4.9152M
  C5: capacitor t13 u13 220p
  R2: resistor w13 w10 150
  J2: sma/female-edge x10 y9
wires:
  - a10 -- b10
  - b13 -- c13
  - d13 -- e13
  - g13 -- h13
  - h13 -- i13
  - k13 -- l13
  - l13 -- m13
  - o13 -- p13
  - p13 -- q13
  - s13 -- t13
  - u13 -- w13
  - w10 -- x10
  - 09 -- h9 black
  - h9 -- h10 black
  - h9 -- l9 black
  - l9 -- l10 black
  - l9 -- p9 black
  - p9 -- p10 black
  - p9 -- y9 black
```

</details>

- The signal row is row 13, the GND strip row 9. The GND joins the shells (edge pads) of the left and right SMA with one wire, and C2, C3 and C4 go down to it
- R1 and R2 stand upright right beside the SMA connectors. The input (left) and output (right) are kept apart at the two ends of the board to stop the signal leaking past the crystals.
  Leakage makes the stopband shallow
- It helps to solder the crystals' metal cases to the GND strip with offcuts of component pins (not drawn in the figure). It reduces leakage through the capacitance between cases
- 5 MHz is within the perfboard range (10 MHz or below, short wiring). As in the figure, connect to the next hole with the parts' own pins; do not route wires around

## Measuring and choosing the crystals

Before building, measure the crystals one at a time. Use the series fixture of [4-6 of 03-nanovna](../../03-nanovna/04-components/06-crystal.md) (one crystal between CH0 and CH1).
Do not buy exactly 4 crystals; buy **about 10 from the same bag** and choose.

1. **f<sub>s</sub> and R<sub>s</sub>**: the frequency of the S21 peak is f<sub>s</sub>. From the peak height, R<sub>s</sub> = 100 Ω × (1 ÷ |S21| − 1).
   For the estimated crystal the peak is −2.28 dB, giving R<sub>s</sub> = 30 Ω
2. **L<sub>m</sub>**: from the −3 dB width Δf (delta f) of the peak, L<sub>m</sub> = (100 Ω + R<sub>s</sub>) ÷ (2π × Δf).
   For the estimated crystal, Δf = 296 Hz gives 70 mH
3. **C<sub>m</sub>**: C<sub>m</sub> = 1 ÷ ((2πf<sub>s</sub>)² × L<sub>m</sub>). As a check, put 33 pF in series with the crystal, read the shift of the peak Δf<sub>s</sub>, and
   C<sub>m</sub> = 2 × Δf<sub>s</sub> × (33 pF + C<sub>0</sub>) ÷ f<sub>s</sub>. For the estimated crystal it shifts by 997 Hz, giving 15 fF
4. **Choose**: pick the 4 with the smallest difference in f<sub>s</sub>. Among them, prefer those with a small R<sub>s</sub>

**Why they must match.** The 4 resonances make one passband, so if f<sub>s</sub> is scattered the peak breaks up.
The calculated values with the 4 f<sub>s</sub> offset are as follows. Keep the difference within 1/10 of the bandwidth (about 50 Hz) as a rough guide.

| Spread of the 4 f<sub>s</sub> | Loss | −3 dB width | Passband ripple |
| --- | --- | --- | --- |
| ±10 Hz | 4.0 dB | 462 Hz | none |
| ±50 Hz | 4.7 dB | 485 Hz | none |
| ±150 Hz | 6.3 dB | 539 Hz | 3.2 dB |
| ±300 Hz | 9.5 dB | 680 Hz | 10.3 dB |

## Instrument settings

Connect CH0 of the LiteVNA64 to J1 and CH1 to J2 with SMA cables.

| Item | Setting | Reason |
| --- | --- | --- |
| range | 4.913 MHz–4.918 MHz (span 5 kHz) | about 10 times the passband (461 Hz wide). Both skirts fit in |
| points | 201 | 1 point = 25 Hz. 18 points fall within the −3 dB width |
| calibration | SOLT (including thru). Redo it **with this range and these points** | changing the range makes the calibration interpolated, which cannot be trusted in a narrow sweep |
| display | S21 Log Mag, 10 dB/div | look from the peak (−16 dB) down to the skirts (−70 dB or below) |
| bandwidth (IFBW, averaging) | narrow (slow the sweep) | "sweep speed" below |

A narrow sweep needs care in 3 ways.

- **Frequency step.** One point is 25 Hz, so the frequency reading is no finer than ±12.5 Hz. To read the band edges more finely,
  narrow the range to 1 kHz (1 point = 5 Hz) and calibrate again. On models where the VNA source's frequency step is coarser than 25 Hz, the points form steps
- **Sweep speed.** A crystal with a Q of 70,000 takes a few ms after the signal is applied for its swing to settle (time constant Q ÷ (π × f<sub>s</sub>) = about 4.7 ms).
  If the time spent on one point is shorter than this, the peak looks lower and smeared to the right. Narrow the VNA receiver bandwidth (IFBW) or increase averaging, and
  read **where slowing the sweep no longer changes the shape**
- **Absolute frequency.** An error of even 1 ppm in the VNA reference shifts it by 5 Hz. When setting the BFO of 6-10, compare values measured on the same VNA, or
  tune by ear once it is built into the receiver

The screen you should see (an ideal model of the circuit of Fig. 1 calculated with the estimated crystals).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/vna/09-crystal-ladder-filter.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
title: Fig. 3 4-crystal ladder — width 461 Hz, peak −16.0 dB
device: litevna64
sweep: 4.913M-4.918M 201
dut:
  - series R 150
  - series C 220p
  - series C 15f esl 69.8983m esr 30 cp 4p
  - shunt C 220p
  - series C 15f esl 69.8983m esr 30 cp 4p
  - shunt C 220p
  - series C 15f esl 69.8983m esr 30 cp 4p
  - shunt C 220p
  - series C 15f esl 69.8983m esr 30 cp 4p
  - series C 220p
  - series R 150
traces:
  - S21 logmag
markers:
  - 4.914814M
  - 4.915283M
  - 4.915514M
  - 4.915744M
notes:
  - band 4.915283M 4.915744M
```

</details>

## Values to check

Calculated values (with the estimated crystals). **Not built on hardware (not measured).** The readings table of the figure rounds the frequencies, so read the frequencies from this table.

| Marker | Frequency | S21 (Fig. 3, with series R) | Filter alone (minus the −12.0 dB) | Meaning |
| --- | --- | --- | --- | --- |
| 1 | 4.914814 MHz | −53.0 dB | −41.0 dB | 700 Hz below the center |
| 2 | 4.915283 MHz | −19.0 dB | −7.0 dB | lower edge of the passband (−3 dB from the peak) |
| 3 | 4.915514 MHz | **−16.0 dB** | **−4.0 dB** | peak (center) |
| 4 | 4.915744 MHz | −19.0 dB | −7.0 dB | upper edge of the passband |
| — | 4.916214 MHz | −57.7 dB | −45.7 dB | 700 Hz above the center (there are only 4 markers, so set the frequency and read it) |

| Item | Value |
| --- | --- |
| center | 4.915514 MHz (314 Hz above the crystals' f<sub>s</sub>) |
| −3 dB width | 461 Hz (4.915283–4.915744 MHz) |
| −6 dB / −60 dB width | 534 Hz / 2.58 kHz (shape factor 4.8) |
| passband ripple | none (one peak) |
| 1.4 kHz below the center (4.914114 MHz) | −58.6 dB from the peak |
| 1.4 kHz above the center (4.916914 MHz) | −69.2 dB from the peak |

- **The center shifts above the crystals' f<sub>s</sub>.** The series and parallel C pull the crystal resonance up. It does not land exactly on 4.9152 MHz
- **The upper skirt is steeper.** The crystals' C<sub>0</sub> makes a parallel resonance (a point that does not pass) above the passband.
  At the same 700 Hz away, the lower side is −37 dB and the upper side −42 dB (from the peak)
- **The deep part of the skirts levels off at the VNA's limit.** The peak is −16 dB, so 60 dB below the peak is −76 dB. That is close to the LiteVNA64 noise floor and board leakage,
  so it does not go down as calculated. Take it that you can see down to 50–60 dB below the peak
- If the peak is 3 dB or more below −16 dB, or the passband ripples, the crystals' R<sub>s</sub> is large or their f<sub>s</sub> do not match
- If the peak splits into 2 or 3, the termination is too high. Check that R1 and R2 are 150 Ω and that they connect through to the SMA center conductors

## Connecting it in 6-10

In 6-10, the filter has an SA612 before and after it. The SA612 output and input are both about 1.5 kΩ, which does not match the filter's 200 Ω.
**Put an L network (a series coil of 18 µH and a parallel capacitor of 47 pF on the SA612 side) at each end.**

| Part | Value | Where |
| --- | --- | --- |
| coil | 18 µH (18 turns on an FT37-61; 17.8 µH with A<sub>L</sub> 55 nH/turn²) | in series between the end of the filter (outside C1, C5) and the SA612 |
| capacitor | 47 pF (C0G) | between the SA612 pin and GND |

- With 18 µH and 47 pF, 1.5 kΩ looks like about 240–260 Ω from the filter side (236 Ω adding the SA612's 3 pF input). Within the no-ripple range (up to 270 Ω)
- With 1.5 kΩ at both ends, the calculated loss is **4.5 dB** (4.8 dB with a coil Q of 80), the −3 dB width **464 Hz**, the center **4.915514 MHz**, with no ripple
- Bringing it down with resistors (220 Ω in parallel at the SA612 pins) takes fewer parts, but the loss becomes 21.8 dB (calculated value). Too heavy for a receiver without an IF amplifier stage, so it is not used
- Remove the measuring resistors R1 and R2 (150 Ω)
- **Put the BFO above the passband** (around center + 700 Hz = 4.916214 MHz). The opposite-sideband signal then comes 1.4 kHz above the center in the IF, and drops on the steep upper skirt (−69 dB).
  Put below, it is −59 dB, 10 dB shallower

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| X1–X4 | crystal unit 4.9152 MHz (HC-49/S) | buy about 10 from the same bag and choose 4 by measuring. Example: [Sengoku Densho HC-49/S3 4.9152 MHz (in Japanese)](https://www.sengoku.co.jp/mod/sgk_cart/detail.php?code=EEHD-0B35) |
| C1–C5 | 220 pF (marked 221) | ceramic C0G (CH), whose value does not move with temperature. All 5 from the same bag |
| R1, R2 | 150 Ω | metal film, shortest pins. Resistors for measuring |
| J1, J2 | edge-mount SMA (female) | soldered to the edge of the board |
| board | perfboard 5×7 cm | 1.6 mm thick FR-4 |

- No power supply is used (passive circuit)
- 4.9152 MHz is a frequency made for communication baud rates; it is cheap and many parts have well-matched constants. Crystals of another frequency can be used with the same procedure, but
  recalculate the C values and termination from the constants (`sim/09_ladder_design.py`)

## Verification with LTspice

The numbers in the text were produced by ABCD-matrix arithmetic (`sim/09_ladder_design.py`, `sim/09_ladder_values.py`, `sim/09_ladder_match.py`), and
the same circuit was run as an AC analysis in LTspice for comparison (`sim/09-ladder-200ohm.cir` with the 200 Ω termination, `sim/09-ladder-jig50.cir` the 50 Ω fixture, as in Fig. 3).
This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| What is checked | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| loss at the peak (200 Ω termination, 4.915514 MHz) | 4.0 dB | 3.98 dB | Agrees |
| S21 at the peak (50 Ω fixture) | −16.0 dB | −16.02 dB | Agrees |
| −3 dB edges | 4.915283 / 4.915744 MHz | 4.915282 / 4.915745 MHz | Agrees |
| −3 dB width | 461 Hz | 463 Hz | Agrees (arithmetic in 1 Hz steps) |
| passband ripple | none | 0 dB | Agrees |
| 700 Hz below / above the center (200 Ω) | −41.0 / −45.7 dB | −40.99 / −45.68 dB | Agrees |
| 1.4 kHz below / above the center (from the peak) | −58.6 / −69.2 dB | −58.6 / −69.2 dB | Agrees |

</details>

Not checked in LTspice: the table of different C values, the table of crystal spread, and the numbers for the L network (arithmetic only).
The crystal constants themselves (C<sub>m</sub>, R<sub>s</sub>, C<sub>0</sub>) are estimates and are not settled until real crystals are measured.

## Sources

Original work. The 3-crystal form is from [6-7 of 03-nanovna](../../03-nanovna/06-filters/07-crystal-ladder.md), and how to measure crystals from [4-6 of 03-nanovna](../../03-nanovna/04-components/06-crystal.md).

See also: [Crystal Ladder Filters for All (Steder and Hardcastle, QEX, November and December 2009)](https://www.arrl.org/files/file/QEX_Next_Issue/Nov-Dec_2009/QEX_Nov-Dec_09_Feature.pdf),
[Crystal filter (Wikipedia)](https://en.wikipedia.org/wiki/Crystal_filter),
[Crystal unit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E6%B0%B4%E6%99%B6%E6%8C%AF%E5%8B%95%E5%AD%90),
[an example of an HC-49 crystal datasheet (Abracon ABL)](https://www.abracon.com/Resonators/ABL.pdf)
