---
book: nanovna
chapter: 6
id: 6-2
title: LC High-Pass
tier: 50
source: 自作
board: PF
device: H4
ja: b8becc9a7105767aabb2f4ab457aeab497d5231a
---

# 6-2 LC High-Pass

The **dual** of the low-pass (6-1). Swap series and shunt, and swap capacitors and coils, and you get
a high-pass that removes low frequencies and passes high ones. A 3rd-order Butterworth
aims at a cutoff of 10 MHz.

## Equations checked in this experiment

The g values of a 3rd-order Butterworth are g1 = g3 = 1.000, g2 = 2.000 (the order is odd, so the g at both ends are equal).
The dual transformation of the low-pass π (pi) type (shunt C1 - series L2 - shunt C3)
gives the high-pass **shunt L1 - series C2 - shunt L3**.

**L = R / (2π f_c g)**, **C = 1 / (2π f_c R g)** (R = 50 Ω, f_c = 10 MHz)

Calculated values: L1 = L3 = 795.8 nH, C2 = 159.2 pF. Rounded to the E12 series they become
L1 = L3 = 820 nH, C2 = 150 pF.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/02-lc-highpass.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 3rd-order LC high-pass (L-C-L)
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 4,4 820n
  C1: capacitor 5,2 7,2 150p
  L2: inductor 8,2 8,4 820n
  J2: sma 10,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 8,4
  G4: ground 10,3
wires:
  - J1.1 -- 4,2 -- 5,2
  - 7,2 -- 8,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 10,3
```

</details>

- The two shunt elements (to ground) are coils, the one series element is a capacitor. Exactly the opposite of
  the low-pass (6-1)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/02-lc-highpass.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Built on perfboard (2 edge SMA connectors)
parts:
  J1: sma/female-edge a10 09
  L1: inductor c10 c8 820n
  C1: capacitor e10 h10 150p
  L2: inductor j10 j8 820n
  J2: sma/female-edge x10 y9
wires:
  - a10 -- c10
  - c10 -- e10
  - h10 -- j10
  - j10 -- x10
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- c7 black
  - c7 -- c8 black
  - c7 -- j7 black
  - j7 -- j8 black
  - j7 -- q7 black
  - y9 -- q9 black
  - q9 -- q7 black
```

</details>

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–50 MHz (the transition band, 1–15 MHz, takes the left 30 % of the screen) |
| Points | 201 |
| Calibration | SOLT |
| Display | S21 Log Mag, S11 Log Mag |

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/02-lc-highpass.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-50M 201
title: Fig. 3 3rd-order high-pass (E12) — −3 dB at 10.3 MHz
dut:
  - shunt L 820n
  - series C 150p
  - shunt L 820n
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 1M
  - 10.3M
  - 30M
notes:
  - band 10.3M 50M
  - text 48M -45dB: band is the passband (from −3 dB up)
```

</details>

- The actual cutoff (−3 dB) with the rounded values is **about 10.3 MHz** (the design is 10 MHz. It rises because C2 was rounded down from 159 pF to 150 pF)
- At 1 MHz it is down by a good −60 dB. It suits uses that cut the medium-wave band and the low end of shortwave
  and pass everything above

## Values to check

Calculated values.

| Frequency | S21 (calculated) | What it shows |
| --- | --- | --- |
| 1 MHz | −60.0 dB | stopband. Medium wave is strongly reduced |
| 5 MHz | −18.3 dB | transition band |
| 10.3 MHz | −3.0 dB | actual cutoff |
| 15 MHz | −0.52 dB | entering the passband |
| 30 MHz | −0.02 dB | almost 0 dB |

Compared with the low-pass (6-1), only pass and stop are swapped between high and low frequencies;
the ideas of order and steepness are the same.

## Verification with LTspice

`sim/02-lc-highpass.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice puts on a coil is fixed at 1 µΩ).
This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 MHz | S21 / S11 | −60.00 dB / 0.00 dB | −60.00 dB / 0.00 dB | Agrees |
| Fig. 3 | 10.3 MHz | S21 / S11 | −3.02 dB / −3.00 dB | −3.02 dB / −3.00 dB | Agrees |
| Fig. 3 | 30 MHz | S21 / S11 | −0.02 dB / −23.47 dB | −0.02 dB / −23.47 dB | Agrees |

</details>

All 3 points agree with the figure readings.

## Sources

Original work. The g values of the 3rd-order Butterworth and the equations of the dual transformation come from standard filter design tables.

See also: [High-pass filter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ハイパスフィルタ), [Butterworth filter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バターワースフィルタ)
