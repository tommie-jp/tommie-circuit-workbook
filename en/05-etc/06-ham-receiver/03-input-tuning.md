---
book: etc
chapter: 6
id: 6-3
title: Input tuned circuit — tuning a T37-2 toroidal coil to 7 MHz with the NanoVNA
tier: 300
source: 自作
board: PF
ja: 38e378871f5b390fc8c13c80d9a3203e2ceb3688
---

# 6-3 Input tuned circuit — tuning a T37-2 toroidal coil to 7 MHz with the NanoVNA

The wire antenna of [6-2](02-wire-antenna.md) carries, besides the 7 MHz band signals, every strong medium-wave broadcast and shortwave station.
The **input tuned circuit** placed at the front of the receiver passes only the region around 7 MHz to the mixer (SA612).
In this exercise the tuned circuit alone is built on a perfboard, its transmission (S21) and reflection (S11) are looked at with the LiteVNA64,
and the peak is brought to 7.1 MHz with a trimmer capacitor. The turns and values decided here are used as they are from the receiver of [6-5](05-direct-conversion.md) on.

- The circuit is a single parallel resonance. The coil is hand-wound on a T37-2 iron-powder toroidal core (the differences between materials are in [03-nanovna 4-14](../../03-nanovna/04-components/14-toroid-materials.md))
- The antenna (50 Ω) connects through a 4-turn **link winding**, and the SA612 input (1.5 kΩ) connects across the whole secondary
- The fixture is built the same way as in [03-nanovna 3-6](../../03-nanovna/03-fixtures/06-fixture-limit.md) (perfboard + edge-mount SMA). That fixture can be trusted up to 30 MHz, so 7 MHz is within range
- No breadboard is used. 7 MHz is above 3 MHz, and the capacitance between rows of holes (a few pF) would shift the tuning

## The numbers this exercise decides

The parallel resonant frequency of a coil L and capacitor C is **f<sub>0</sub> = 1 / (2π√(LC))**.
The inductance of a toroidal core is proportional to the square of the number of turns N: **L = A<sub>L</sub> × N²**.
The A<sub>L</sub> of the T37-2 is 4.0 nH/turn² (the value in the maker's table; usable range 2–30 MHz).

| What is decided | Value | Reason |
| --- | --- | --- |
| secondary turns | 32 turns → L = 4.0 nH × 32² = **4.10 µH** | reactance at 7.1 MHz X<sub>L</sub> = 2πf<sub>0</sub>L = 183 Ω. The size that gives a Q of about 5 with the SA612's 1.5 kΩ connected |
| tuning capacitance | **123 pF** in total (7.1 MHz) | C1 100 pF (fixed) + TC1 (trimmer, about 20 pF) + stray and SA612 input (about 3 pF) |
| link turns | **4 turns** (turns ratio 8) | table below. A compromise between selectivity and loss |

**Loaded Q and bandwidth.** At resonance three resistances sit in parallel across the secondary:
the antenna's 50 Ω raised by the square of the turns ratio, 50 Ω × 8² = 3.2 kΩ; the SA612's 1.5 kΩ; and the coil's own loss (estimating the unloaded Q at 150, 150 × 183 Ω = 27.4 kΩ).
Together R = 985 Ω, so **Q<sub>L</sub> = R ÷ X<sub>L</sub> = 5.4**, and the −3 dB width is f<sub>0</sub> ÷ Q<sub>L</sub> = **1.3 MHz**.
This width takes in both the 7 MHz band (7.0–7.2 MHz) and the shortwave broadcasts used for test reception (7.2–7.45 MHz) without retuning.

**Choosing the link turns** (calculated values; load is the SA612's 1.5 kΩ, coupling coefficient 1, unloaded Q 150).

| Link | Resistance seen from the antenna side | Q<sub>L</sub> | −3 dB width | Loss (shortfall from matching and coil) |
| --- | --- | --- | --- | --- |
| 3 turns | 12.5 Ω | 6.2 | 1.14 MHz | 2.2 dB |
| **4 turns** | **22.2 Ω** | **5.4** | **1.32 MHz** | **0.9 dB** |
| 6 turns | 50.0 Ω | 3.9 | 1.82 MHz | 0.2 dB |

6 turns matches 50 Ω exactly, but the width spreads and stations outside the band pass more easily. 3 turns increases the loss.
In a shortwave receiver the noise from outside is much larger than the receiver noise, so 1 dB of loss does not affect what you hear. **Take selectivity with 4 turns.**
It can be changed just by rewinding the link, so after building 6-5 you may try 3 and 6 turns (the same idea checked with an amplifier load is [03-nanovna 8-21](../../03-nanovna/08-amplifiers/21-tuned-load-link.md)).

**How much it rejects** (attenuation from the resonant peak; calculated values).

| Frequency | What is there | Attenuation from the peak |
| --- | --- | --- |
| 1 MHz | medium-wave broadcasting (with a transmitter nearby, it is detected inside the receiver and heard everywhere on the dial) | 31.7 dB |
| 14.2 MHz | 2nd harmonic | 18.4 dB |
| 21.3 MHz | 3 times the 7.1 MHz local oscillator (a square-wave local oscillator mixes at the 3rd harmonic too) | 23.4 dB |

With a single resonance, the roll-off at distant frequencies is gentle (6 dB per octave far away). Even so, rejecting medium wave by 30 dB is the main job of this one stage.

### Winding the coil

- The wire is φ0.3 mm polyurethane copper wire (UEW). Cut 45 cm for the secondary and 10 cm for the link (one turn is about 12 mm: 39 cm for 32 turns and 5 cm for 4 turns, plus the ends)
- **Each pass through the hole counts as one turn**, not the number of times around the outside. Lay the 32 turns side by side, without overlap, over about 3/4 of the core's circumference
  (on the 16.4 mm inner circumference, secondary and link take 36 turns × 0.33 mm = 11.9 mm)
- Wind the 4 link turns over or next to the **GND end** of the secondary. Keeping it away from the hot side (the end connected to C1) reduces leakage through the capacitance between windings
- Strip about 5 mm at the ends of the wire. With UEW, holding the soldering iron on melts the insulation and the solder takes (if not, scrape it with sandpaper)
- Squeezing the turns together raises L by a few %, spreading them lowers it. If it is far off, move it with the turn spacing before using the trimmer

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/circuit/03-input-tuning.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Tuned input on a VNA fixture (T37-2, 32 t, link 4 t)
parts:
  J1: sma 2,3.55 mirror CH0
  T1: transformer 5,4
  C1: capacitor 8,3.55 8,5.5 100p
  TC1: capacitor-var 10,3.55 10,5.5 50p l=$\mathrm{TC}_1$
  R1: resistor 11,3.55 13,3.55 1k5
  J2: sma 15,3.55 CH1
  G1: ground 2,4.55
  G2: ground 4,5.5
  G3: ground 6,5.5
  G4: ground 8,5.5
  G5: ground 10,5.5
  G6: ground 15,4.55
wires:
  - J1.1 -- 4,3.55 -| T1.A1
  - T1.A2 -| 4,5.5
  - 7,3.55 -| T1.B1
  - 7,3.55 -- 8,3.55 -- 10,3.55 -- 11,3.55
  - T1.B2 -| 6,5.5
  - 13,3.55 -- J2.1
  - J1.2 -- 2,4.55
  - J2.2 -- 15,4.55
notes:
  - text 4.2,2.8 small: link 4t
  - text 6,2.8 small: sec. 32t
  - text 12,2.6 small: stands in for SA612 input 1.5kΩ
  - text 9,2.6 small blue: hot side
```

</details>

- **J1 (CH0)** stands for the antenna terminal. The primary of T1 (A1-A2) is the 4-turn link, the secondary (B1-B2) is 32 turns
- **C1 and TC1** resonate in parallel with the secondary. C1 is a C0G (CH) ceramic whose value does not move with temperature
- **R1 (1.5 kΩ) stands in for the SA612 input.** CH1 of the VNA is 50 Ω, so connected directly the tuned circuit is crushed by 50 Ω and the peak disappears.
  With R1 in series, the load seen from the secondary is 1.5 kΩ + 50 Ω = 1.55 kΩ, giving almost the same Q as with the SA612 connected
  (the SA612's 3 pF input capacitance is replaced by turning TC1 a little higher)
- In exchange, only the voltage divided by R1 and 50 Ω reaches CH1. Of the power into the load, 50 ÷ 1550 reaches CH1, so
  **S21 reads 10 log(1550 ÷ 50) = 14.9 dB low**. This is an apparent loss of the fixture, absent once built into the receiver

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/perfboard/03-input-tuning.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  h: 1.6mm
  material: FR-4
  slots: on
title: Fig. 2 On a perfboard (component side, 2 edge SMA)
parts:
  J1: sma/female-edge a10 09
  T1: transformer/toroid f10 f7 j10 j7 T37-2 4t:32t
  C1: capacitor l10 l7 100p
  TC1: capacitor/trimmer n10 n8 50p
  R1: resistor p10 s10 1k5
  J2: sma/female-edge x10 y9
wires:
  - a10 -- f10
  - j10 -- l10
  - l10 -- n10
  - n10 -- p10
  - s10 -- x10
  - 09 -- b9 black
  - b9 -- b5 black
  - b5 -- f5 black
  - f5 -- j5 black
  - j5 -- l5 black
  - l5 -- n5 black
  - n5 -- w5 black
  - f7 -- f5 black
  - j7 -- j5 black
  - l7 -- l5 black
  - n8 -- n5 black
  - y9 -- w9 black
  - w9 -- w5 black
notes:
  - text h14 yellow bold center: left link 4t, right secondary 32t
  - arrow h13 h12 yellow
```

</details>

- The 5×7 cm board is used sideways. Row 10 is the signal path, row 5 the GND strip (black). The shells of the SMA connectors at both ends are taken down from row 9 to row 5
- **T1** has the link in column F (F10 to J1, F7 to GND) and the secondary in column J (J10 the hot side, J7 GND). Lay the core flat; do not lift it off the board
- **TC1 is a trimmer capacitor** (N10, N8; the pin spacing is 5 mm, so skip one hole).
  Put the rotor side into N8 (GND) and take N8 down to the GND at N5 with a black wire. With the rotor at GND, touching it with a screwdriver hardly moves the tuning
- The hot side (J10–P10) is only 7 holes long. All stray capacitance here adds to the tuning capacitance, so do not lengthen the wires
- This board is a measuring fixture; the receiver of 6-5 is built on another board. **T1, C1 and TC1 may be removed and moved to 6-5** (moving them changes the stray capacitance, so tune TC1 again on the receiver)

## Instrument settings

The instrument is the LiteVNA64. **No Analog Discovery 3 or oscilloscope figure is included** (this exercise looks at S-parameters, so the figures are vna).
If the AD3 Scope is clipped straight onto the hot side, its input of about 24 pF adds to the tuning capacitance and the resonance drops from 7.1 MHz to 6.49 MHz (calculated value).
Remember that the hot side of a tuned circuit is a place you cannot measure by touching an instrument to it directly.

| Item | Fig. 3 (wide view) | Fig. 4 (tuning) |
| --- | --- | --- |
| range | 1–30 MHz | 5.6–8.8 MHz |
| points | 581 (every 50 kHz) | 321 (every 10 kHz) |
| calibration | SOLT and Thru (at the ends of the cables) | the same (redo it when the range changes) |
| display | S21 LOGMAG (10 dB/div) | S21 LOGMAG (4 dB/div) and S11 SWR (5/div) |

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/vna/03-input-tuning-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: litevna64
sweep: 1M-30M 581
title: Fig. 3 1–30 MHz — peak at 7.1 MHz, 1 MHz is 32 dB down
dut:
  - shunt L 64n rp 428.3
  - shunt C 7.8513n
  - shunt R 27.68
  - series R 143.75
traces:
  - S21 logmag
markers:
  - 1M
  - 7.1M
  - 14.2M
  - 21.3M
notes:
  - band 7M 7.2M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/vna/03-input-tuning-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: litevna64
sweep: 5.6M-8.8M 321
title: Fig. 4 SWR dip moved to 7.1 MHz (width 1.29 MHz)
dut:
  - shunt L 64n rp 428.3
  - shunt C 7.8513n
  - shunt R 27.68
  - series R 143.75
traces:
  - S21 logmag 4dB
  - S11 swr 5
markers:
  - 6.485M
  - 7.1M
  - 7.45M
  - 7.775M
notes:
  - band 7M 7.45M: range received
```

</details>

The band in Fig. 4 is the range received (the 7 MHz band, 7.0–7.2 MHz, and shortwave broadcasting, 7.2–7.45 MHz).

**The `dut:` of Fig. 3 and Fig. 4 is the equivalent circuit of Fig. 1 referred to the primary side (CH0 side)**. The vna fence model has no transformer, so
it is taken as an ideal transformer with turns ratio 8 (coupling coefficient 1), and the secondary-side values are divided by 8² = 64 (capacitors multiplied by 64).

| `dut:` line | What it is in Fig. 1 |
| --- | --- |
| `shunt L 64n rp 428.3` | the secondary's 4.096 µH ÷ 64. `rp` is the coil loss 27.4 kΩ ÷ 64 |
| `shunt C 7.8513n` | the tuning capacitance 122.68 pF × 64 |
| `shunt R 27.68` and `series R 143.75` | R1 and the 50 Ω of CH1. A combination that looks like 1550 Ω ÷ 64 = 24.2 Ω from the primary and makes the voltage reaching CH1 8 × 50 ÷ 1550 times |

With this conversion S21 and S11 are the same as for the circuit of Fig. 1 (compared with the coupled-coil circuit in "Verification with LTspice" below).

### Tuning procedure

1. Sweep the range of Fig. 3. You should see one peak around 7 MHz. If not, the insulation has not come off the wire ends of T1
2. Change to the range of Fig. 4 and calibrate again. The S21 peak is flat (it is 1.3 MHz wide), so **tune on the SWR dip**
3. Turn TC1 with a plastic or ceramic screwdriver and bring the SWR dip (marker 2) to 7.1 MHz. The dip is about 2.2 deep and does not go down to 1
   (4 link turns do not fully match 50 Ω; table above)
4. If TC1 does not reach even at the end of its travel, squeeze the turns together (lower) or spread them (higher). If it still does not reach, unwind one turn to make 31 turns (about 3 % higher)

## Values to check

Calculated values (coupling coefficient 1, estimated coil unloaded Q 150). **Not built on hardware (not measured).**

| Measure | Expected value | What it shows |
| --- | --- | --- |
| peak frequency (turning TC1) | 7.1 MHz, with TC1 at about 20 pF | if TC1 spans 6–50 pF it can move 7.5–6.4 MHz (with 3 pF stray) |
| S21 at the peak | −15.8 dB | the apparent loss of R1, 14.9 dB, + the loss of the tuned circuit, 0.9 dB |
| SWR at the peak | 2.18 (S11 is −8.6 dB) | 22.9 Ω seen from CH0. The mismatch of 4 link turns |
| −3 dB width | 6.48–7.77 MHz = 1.29 MHz | Q<sub>L</sub> = 5.5 (load 1.55 kΩ; 5.4 with the SA612's 1.5 kΩ) |
| 7.45 MHz (top end of the shortwave broadcasts) | 1.1 dB below the peak | test reception works without retuning |
| 1 MHz | −47.5 dB (31.7 dB below the peak) | how medium-wave broadcasting is rejected |
| 14.2 MHz / 21.3 MHz | −34.2 dB / −39.2 dB (18.4 dB / 23.4 dB below the peak) | how the 2nd and 3rd harmonics are rejected |
| voltage across the secondary (cannot be measured on the fixture) | 4.9 times (+13.8 dB) that of the antenna terminal loaded with 50 Ω | the link raises the voltage before handing it to the SA612 |

- If the unloaded Q is lower than 150, the peak drops and widens. At Q 100 the peak drops by only about 0.2 dB; the 1.5 kΩ load dominates, so the difference is small
- The coupling coefficient is less than 1 (the link has only 4 turns, and the iron-powder core has low permeability). Taking 0.9 gives a peak of −16.2 dB and a width of 1.21 MHz (LTspice).
  If the measured width is narrower than calculated, read it as weak coupling
- The roll-off toward 30 MHz levels off because of the capacitance between the fixture wiring and the windings. Above 20 MHz in Fig. 3 is a rough guide

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| T1 | T37-2 toroidal core (iron powder, red; outer diameter 9.5 mm) | secondary 32 turns (about 4.1 µH), link 4 turns. 45 cm and 10 cm of φ0.3 mm UEW |
| C1 | 100 pF ceramic (C0G / CH, marked 101) | temperature-compensating type. TC1 takes up any value error |
| TC1 | trimmer capacitor, max 40–50 pF (min 10 pF or less) | at about 20 pF for 7.1 MHz. Rotor on the GND side |
| R1 | 1.5 kΩ (1/4 W metal film) | used only on the fixture. Stands in for the SA612 input |
| J1, J2 | edge-mount SMA (female) | soldered to the edge of the board |
| board | perfboard 5×7 cm (1.6 mm, FR-4, double-sided plated through-holes) | used sideways |

- No power supply is needed (passive circuit only)
- Values are E12 (100 pF) and E24 (1.5 kΩ). The number of turns is decided by hand

## Verification with LTspice

In `sim/03-input-tuning.cir`, Fig. 1 was run as an AC analysis with its **coupled coils** as they are (primary 64 nH, secondary 4.096 µH, coupling coefficient 1),
and compared with the readings of the `dut:` of Fig. 3 and Fig. 4 referred to the primary side (a 50 Ω source and a 50 Ω termination; the coil loss is 27.4 kΩ in parallel with the secondary).
This compares ideal models with each other, not a measurement. The same numbers were also produced by `sim/03-input-tuning.py` (arithmetic).

<details><summary>Results table</summary>

| What is checked | Value in the figure / text | LTspice | Verdict |
| --- | --- | --- | --- |
| peak frequency and S21 | 7.1 MHz, −15.80 dB | 7.100 MHz, −15.80 dB | Agrees |
| resistance seen from CH0 at the peak | 22.9 Ω (SWR 2.18) | 22.9 Ω | Agrees |
| −3 dB points | 6.485 MHz, 7.775 MHz (width 1.29 MHz) | 6.484 MHz, 7.774 MHz | Agrees |
| S21 at 7.45 MHz | −16.87 dB | −16.87 dB | Agrees |
| S21 at 1 MHz | −47.47 dB | −47.47 dB | Agrees |
| S21 at 14.2 MHz and 21.3 MHz | −34.20 dB, −39.15 dB | −34.20 dB, −39.15 dB | Agrees |
| voltage across the secondary (fixture, source EMF 1 V) | — | 2.51 V (with the 1.55 kΩ load) | Reference |
| with coupling coefficient 0.9 | peak −16.2 dB, width 1.21 MHz | −16.18 dB, 6.521–7.734 MHz | Estimate |

</details>

Not checked: the coil's unloaded Q (150 is an estimate), the real coupling coefficient, the stray capacitance between windings and of the board, and the real range of the trimmer. All are settled by measuring the real thing.

## Sources

Original work. The A<sub>L</sub> of the T37-2 (4.0 nH/turn²) and its usable frequencies (2–30 MHz) are from [Amidon's T37-2 table](https://www.amidoncorp.com/t37-2/),
the input impedance of the SA612A (1.5 kΩ ∥ 3 pF) is from the NXP datasheet (SA612A in [datasheets.md (in Japanese)](../../../datasheets.md)),
and the input of the Analog Discovery 3 (1 MΩ ∥ 24 pF) is from its specification.

See also: [LC circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/LC%E5%9B%9E%E8%B7%AF), [Q factor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Q%E5%80%A4),
[Preselector (Wikipedia)](https://en.wikipedia.org/wiki/Preselector), [Toroidal inductors and transformers (Wikipedia)](https://en.wikipedia.org/wiki/Toroidal_inductors_and_transformers)
