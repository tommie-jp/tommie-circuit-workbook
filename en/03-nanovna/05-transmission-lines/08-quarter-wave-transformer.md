---
book: nanovna
chapter: 5
id: 5-8
title: The λ/4 transformer
tier: 100
source: 自作
board: —
device: H4
ja: 4e41153fb2678424728b1a3357feb978f543c732
---

# 5-8 The λ/4 transformer

A line exactly λ/4 long (λ is lambda) makes the load Z_L at its far end look like **Z₀² / Z_L** at its entrance
(the same property that swapped open and short in 5-7). With it, one cable and no added parts can match
a load other than 50 Ω (ohm). Here a 100 Ω load is matched to the 50 Ω system by putting **50 cm of 75 Ω
TV coaxial cable (3C-2 V)** in between.

## Equations checked in this experiment

The Z at the entrance is **Z_in = Z₀² / Z_L** (at the frequency where the length is λ/4). The Z₀ that matches 100 Ω to 50 Ω
exactly is √(50 × 100) = 70.7 Ω, but no such coaxial cable is sold, so the 75 Ω cable you can get takes its place.

- Z_in = 75² / 100 = **56.25 Ω** → SWR = 56.25 / 50 = **1.125**
- The frequency where the length is λ/4: f₀ = vf·c / (4L) = 0.67 × 2.998×10⁸ / (4 × 0.5 m) ≈ **100.4 MHz**
  (3C-2 V has solid polyethylene, assumed vf ≈ 0.67. Measure it first with the method of 5-2)

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/08-quarter-wave-transformer.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A 100 Ω load to CH0 through 50 cm of 75 Ω coax
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 3,2 6,2 75 l=$\mathrm{TL}_1$
  R1: resistor 7,2 7,4 100
  G1: ground 2,3
  G2: ground 7,4
wires:
  - J1.1 -- 3,2
  - 6,2 -- 7,2
  - J1.2 -- 2,3
notes:
  - text 4.5,2.7 center: 3C-2V, 50 cm
```

</details>

| Part | Value | Note |
| --- | --- | --- |
| TL1 | 3C-2 V (75 Ω) 50 cm | the near end goes to CH0 with an F plug and an F-to-SMA adapter |
| R1 | 100 Ω (1/4 W metal film) | soldered between the center conductor and the shield at the far end, pins cut to 2–3 mm |

- 100 Ω alone connected straight to CH0 gives SWR = 2 (Fig. 3 of 5-5). TL1 brings it down
- The few cm of the F-to-SMA adapter also become part of the line and lower the λ/4 frequency a little
  (as a rough guide, a few MHz lower than in the table of values to check)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/perfboard/08-quarter-wave-transformer.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 The 100 Ω load on perfboard (behind the edge SMA)
points:
  GND: b7
parts:
  J2: sma/female-edge a10 011 09
  R1: resistor e10 e7 100
wires:
  - a10 -- e10
  - e7 -- GND black
  - 09 -- b9 black
  - b9 -- GND black
```

</details>

Connect the 75 Ω, 50 cm coaxial cable (TL1) to J2 and the other end of TL1 to CH0 of the NanoVNA. TL1 is a cable, not a part in the figure; only the R1 (100 Ω) load goes on the board.
The current through the perfboard is a few mA or less, because the NanoVNA output is 0 dBm or less, which is within the range of the perfboard (200 mA per hole).

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 10 MHz–250 MHz (includes f₀ and twice f₀) |
| Points | 241 (every 1 MHz) |
| Calibration | SOLT. Open / Short / Load at the end of the CH0 cable (before the F-to-SMA adapter) |
| Display | S11 SWR and Smith |

The screen you should see (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/08-quarter-wave-transformer.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-250M 241
title: Fig. 3 SWR 1.125 at λ/4 (100.4 MHz), back to 2 at 2f₀
dut:
  - line 75 50cm vf 0.67
  - series R 100
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 10M
  - 62.4M
  - 100.43M
  - 200.87M
notes:
  - band 62.4M 138.5M: SWR 1.5 or less
```

</details>

## Values to check

Calculated values (an ideal lossless line).

| Marker | Frequency | Line length | Z_in | SWR |
| --- | --- | --- | --- | --- |
| 1 | 10 MHz | λ/40 (short) | 98.1 − j8.8 Ω | 1.98 (nearly 100 Ω as it is) |
| 2 | 62.4 MHz | 0.16λ | 65.2 − j17.7 Ω | 1.50 (lower edge of the band) |
| 3 | 100.43 MHz | **λ/4** | **56.25 Ω** | **1.125** (1.13 on the screen) |
| 4 | 200.87 MHz | λ/2 | 100 Ω | 2.00 (the far end shows through unchanged) |

- The band with SWR 1.5 or less is **62.4–138.5 MHz** (±38 % of the center). The λ/4 transformer is not
  a narrowband match: it works over a fairly wide range
- If there were a 70.7 Ω line, SWR would be 1.00 at f₀ and the band 61.1–139.8 MHz.
  **The only cost of using 75 Ω instead is that the SWR at f₀ rises to 1.125**; the width of the band
  hardly changes

What this shows:

- **On the Smith chart, Z starts from the 100 Ω point (right of the center), reaches
  56.25 Ω (just right of the center) at λ/4 and comes back to 100 Ω at λ/2.** It goes once around the circle whose diameter
  has 100 Ω and 56.25 Ω at its ends, as the frequency rises. A line turns Z according to its length
- It tolerates length errors: even if the λ/4 frequency is off by ±30 %, SWR stays within 1.5.
  So a misjudged vf (0.66 versus 0.67) causes no trouble
- On the same idea, two λ/4 pieces of 75 Ω coax in parallel make a 37.5 Ω line, which raises
  25 Ω (two 50 Ω antennas in parallel) to 56 Ω.
  This is one way to build the feed line when two antennas are placed side by side

## Verification with LTspice

`sim/08-quarter-wave-transformer.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 10 MHz | SWR | 1.98 | 1.98 | Agrees |
| Fig. 3 | 62.4 MHz | SWR | 1.50 | 1.50 | Agrees |
| Fig. 3 | 100.43 MHz | SWR | 1.13 | 1.13 | Agrees |
| Fig. 3 | 200.87 MHz | SWR | 2.00 | 2.00 | Agrees |

</details>

All 4 points agree with the figure readings.

## Sources

Original work.

See also: [Quarter-wave impedance transformer (Wikipedia)](https://en.wikipedia.org/wiki/Quarter-wave_impedance_transformer), [Impedance matching (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/インピーダンス整合)
