---
book: nanovna
chapter: 6
id: 6-15
title: 2.4 GHz Band-pass (Interdigital / Hairpin)
tier: 200
source: 自作
board: CB
device: V2
ja: 322a00a9e0fc6dd78fdb58d7feb7781a586e5e93
---

# 6-15 2.4 GHz Band-pass (Interdigital / Hairpin)

Build a band-pass for the 2.4 GHz band (Wi-Fi, Bluetooth) from lines on a copper-clad board alone, without a single part.
The resonator is a **half-wavelength (λ (lambda)/2) line**, and folding it into a U shape gives a **hairpin**. The arms of neighboring Us
lie side by side across a gap and couple through the electric and magnetic fields. Quarter-wave resonators with one end grounded, lined up
alternately like the teeth of a comb, make an **interdigital** filter, and the idea is the same (this exercise uses the hairpin, which needs no vias).
Design a 3-section hairpin, cut it, and measure it with the NanoVNA V2 up to 3 GHz.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures instead).

## Equations checked in this experiment

The target is a 3-section Chebyshev with a center of 2.45 GHz, 0.1 dB ripple and a 200 MHz bandwidth (fractional bandwidth FBW = 0.2 / 2.45 = 8.2 %).
The g values are g1 = g3 = 1.032 and g2 = 1.147. In coupled-filter design these values are turned into two numbers.

| Quantity | Equation | Value |
| --- | --- | --- |
| Coupling coefficient k with the neighboring resonator | FBW / √(g1 g2) | 0.0750 |
| Input/output external Q (Q<sub>e</sub>) | g0 g1 / FBW | 12.6 |

**Coupling → gap**: Seeing neighboring arms as a λ/4 coupled line, the ratio of the even-mode and odd-mode Z0 (Z<sub>0e</sub>, Z<sub>0o</sub>) must satisfy
(Z<sub>0e</sub> − Z<sub>0o</sub>) / (Z<sub>0e</sub> + Z<sub>0o</sub>) = J / (1 + J²), with J = (π (pi)/2) k = 0.118.
Laying 3.06 mm wide (50 Ω) lines side by side on FR4 1.6 mm thick with a relative permittivity of 4.4, the approximations of Garg and Bahl give
a **gap of 2.0 mm** (Z<sub>0e</sub> = 55.6 Ω, Z<sub>0o</sub> = 44.0 Ω).

**External Q → tap position**: Attach the 50 Ω input and output lines directly partway along the resonator (a tap). The middle of the resonator (the center of the bottom of the U)
is at zero voltage, and attaching at a point an electrical angle θ (theta) away from it gives Q<sub>e</sub> = (π/2) / sin²θ (when the resonator is also 50 Ω; derived by arithmetic).
For Q<sub>e</sub> = 12.6, **θ = 20.6°**, which is 3.8 mm from the center in length. Half the bottom of the U is 3.0 mm, so the tap is **0.8 mm above the root of the outer arm**.

**Resonator length**: The effective relative permittivity of the line is 3.33, and the guided wavelength at 2.45 GHz is 67.0 mm. λ/2 is 33.5 mm;
subtracting the open-end extension (0.62 mm per end, Hammerstad equation) gives **32.3 mm along the center line** (6 mm for the bottom of the U + 13.1 mm × 2 for the arms).

The gap, tap and length are all values from approximations; no electromagnetic field calculation was done. Build it as a **rough guide** and adjust by measuring ("How to adjust" below).

## Schematic

A hairpin line cannot be drawn with SPICE or schematic symbols, so the figure shows an **LC equivalent circuit with the same band and loss** (made the same way as 6-12;
a rough guide to the shape). The loss was put in by estimating the Q of a line resonator on FR4 at 70 (rough guide).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/15-hairpin-bpf.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 3-section hairpin equivalent (3 coupled resonators)
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 4,4 0.257n
  C1: capacitor 6,2 6,4 16.42p
  L2: inductor 7,2 9,2 45.65n
  C2: capacitor 9,2 11,2 0.09243p
  L3: inductor 12,2 12,4 0.257n
  C3: capacitor 14,2 14,4 16.42p
  J2: sma 16,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 6,4
  G4: ground 12,4
  G5: ground 14,4
  G6: ground 16,3
wires:
  - J1.1 -- 4,2 -- 6,2 -- 7,2
  - 11,2 -- 12,2 -- 14,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 16,3
```

</details>

- The three resonances (L1 and C1, L2 and C2, L3 and C3) correspond to R1, R2 and R3 of Fig. 2. All resonate at 2.45 GHz
- The real board has no such L and C parts. The length and gaps of the copper lines do this job

## Wiring diagram

2.4 GHz is far above the rough guide for perfboard (300 MHz), and lines of a set Z0 are themselves the parts, so the filter is cut into a copper-clad board.
Above 1 GHz, FR4 has more loss and more spread. It is cheap and easy to get, though, so it is built on FR4 and the loss (Q 70, rough guide) is included in the figure.
Double-sided FR4 (1.6 mm, relative permittivity 4.4), with solid copper (GND) on the whole back. Cut 58 mm × 30 mm from a 5×7 cm board.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/copper/15-hairpin-bpf.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 58x30mm
  ground: back
title: Fig. 2 Hairpin band-pass (3 sections, 2.45 GHz)
f: 2.45G
copper:
  IN: line 0,21.16 14.94,21.16 3.06mm
  R1: line 14.94,8.86 14.94,22 20.94,22 20.94,8.86 3.06mm
  R2: line 26,8.86 26,22 32,22 32,8.86 3.06mm
  R3: line 37.06,8.86 37.06,22 43.06,22 43.06,8.86 3.06mm
  OUT: line 43.06,21.16 58,21.16 3.06mm
parts:
  J1: sma left 21.16 CH0
  J2: sma right 21.16 CH1
notes:
  - dim 14.94,4 20.94,4
```

</details>

| What | Dimensions and placement (measured at the line center) |
| --- | --- |
| Line width | 3.06 mm for all (50 Ω, figure label) |
| R1–R3 | 6 mm between arm centers (dimension line in the figure), arms 13.1 mm (y = 8.86–22), bottom of the U at y = 22 |
| Gap | 2.0 mm between the arms of neighboring Us (`s2mm` in the figure) |
| Tap | IN and OUT attach to the outer arms at y = 21.16 (0.84 mm above the center line of the bottom of the U) |
| Edge SMA | at y = 21.16 on the left and right edges. The outer shell's legs go to the solid copper on the back at the edge |

- The 173° on the figure's labels is the electrical length of the center line of R1–R3 (at 2.45 GHz). Adding the open-end extensions makes it 180°
- The tips of the arms (the open ends) are where the voltage is highest. Bringing a hand or tool near them shifts the center (9-5)

**How to adjust**: If the measured center is low, trim the tips of all 6 arms by the same amount (shortening the 33.5 mm resonator by 1 mm raises it by about 3 %; 0.5 mm per arm; rough guide).
The bandwidth is set by the gap and cannot be fixed by trimming. It is quickest to **make 3 boards with gaps of 1.5, 2.0 and 2.5 mm first and compare them**.

## Sweep settings

The instrument is a VNA. 2.4 GHz is outside the H4's range (up to 1.5 GHz), so the figure of this exercise is drawn for the NanoVNA V2 (up to 3 GHz).
The standard LiteVNA64 measures it with the same procedure.

| Item | Value |
| --- | --- |
| Range | 1.8–3.0 GHz |
| Points | 241 (every 5 MHz) |
| Calibration | SOLT, at the end of the cables (9-2) |
| Display | Log Mag of S21 and S11 |

The **expected screen** of the equivalent circuit (Fig. 1). The shaded band is 2.4–2.4835 GHz (the 2.4 GHz band).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/15-hairpin-bpf.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 1.8G-3G 241
title: Fig. 3 3-section equivalent (Q 70) — −2.4 dB at 2.45 GHz
dut:
  - shunt L 257p esr 0.0565
  - shunt C 16.42p
  - series L 45.65n esr 10
  - series C 92.43f
  - shunt L 257p esr 0.0565
  - shunt C 16.42p
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 2.35G
  - 2.45G
  - 2.55G
  - 2.7G
notes:
  - band 2.4G 2.4835G
```

</details>

## Values to check

Calculated values (from the equivalent circuit).

| Marker | Frequency | S21 | S11 | Meaning |
| --- | --- | --- | --- | --- |
| 1 | 2.35 GHz | −3.60 dB | −14.68 dB | near the lower edge of the band |
| 2 | 2.45 GHz | **−2.41 dB** | −23.95 dB | center; the loss comes from the resonator Q (70) |
| 3 | 2.55 GHz | −3.19 dB | −15.75 dB | near the upper edge of the band |
| 4 | 2.70 GHz | −17.90 dB | −0.69 dB | 250 MHz above the center |

- Within the 2.4 GHz band (the shaded band), S21 is −2.41 to −2.65 dB. The −3 dB width is 2.32–2.59 GHz (calculated value)
- **The 2.4 dB of loss comes from the Q of a resonator on FR4 (70, rough guide)**. A low-loss substrate (such as PTFE) raises the Q and reduces the loss
- The hairpin resonator is λ/2, so **it passes again around twice the frequency, 4.9 GHz**. That cannot be seen with the V2's 3 GHz.
  To remove the 2nd harmonic of a 2.4 GHz transmitter, add a low-pass (of the form of 6-14)

What it shows:

- The line length sets the center frequency, the gap sets the bandwidth, and the tap position sets the input/output match.
  **The three act separately**, so comparing boards that change one at a time shows what sets what
- If the measured S11 is worse than −10 dB within the band, the tap position is off (Q<sub>e</sub> does not match).
  Moving the tap away from the bottom of the U lowers Q<sub>e</sub> (stronger coupling), and moving it closer raises it

## Verification with LTspice

`sim/15-hairpin-bpf.cir` puts the equivalent circuit of the figure's `dut:` through an LTspice AC analysis (50 Ω source and 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement. The coupled lines themselves (gap and tap) cannot be handled in SPICE, so they were checked by the arithmetic of the equations above.

<details><summary>Results table</summary>

| Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- |
| 2.35 GHz | S21 / S11 | −3.60 dB / −14.68 dB | −3.60 dB / −14.68 dB | Agrees |
| 2.45 GHz | same | −2.41 dB / −23.95 dB | −2.41 dB / −23.95 dB | Agrees |
| 2.55 GHz | same | −3.19 dB / −15.75 dB | −3.19 dB / −15.75 dB | Agrees |
| 2.70 GHz | same | −17.90 dB / −0.69 dB | −17.90 dB / −0.69 dB | Agrees |

</details>

Arithmetic: k = 0.082 / √(1.032 × 1.147) = 0.0750, Q<sub>e</sub> = 1.032 / 0.082 = 12.6, sin²θ = π / (2 × 12.6) → θ = 20.6°.
The center-line length of R1–R3, 6 + 13.14 × 2 = 32.3 mm, agrees with the electrical length of 173° in Fig. 2 (the copper fence's calculation).

## Sources

Original work. Design by coupling coefficient and external Q is the standard method for coupled-resonator filters; the Z<sub>0e</sub> and Z<sub>0o</sub> of coupled microstrip come from
the approximations of Garg and Bahl (1979), and the line Z0 and the open-end extension from the Hammerstad equations. The tap equation was derived from the slope of the
susceptance of a λ/2 open resonator.

See also: [Hairpin filter (Wikipedia)](https://en.wikipedia.org/wiki/Hairpin_filter), [Interdigital filter (Wikipedia)](https://en.wikipedia.org/wiki/Interdigital_filter), [Distributed-element filter (Wikipedia)](https://en.wikipedia.org/wiki/Distributed-element_filter)
