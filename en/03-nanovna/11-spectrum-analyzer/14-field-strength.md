---
book: nanovna
chapter: 11
id: 11-14
title: Estimating the field strength of very-low-power radio — antenna factor and cable loss
tier: 300
source: 自作
board: —
device: SA
ja: 96e21679e6ad6a4c5f252ba36a2a0a1fcda6a5be
---

# 11-14 Estimating the field strength of very-low-power radio — antenna factor and cable loss

When the NanoVNA is connected to an antenna in Chapter 7, the output of CH0 goes straight out as a radio wave.
The same is true of the FM transmitter of the circuits book. What may be transmitted without a license as a very-low-power radio station is limited to radio waves whose
**field strength at a distance of 3 m is 500 µV/m or less at 322 MHz or below, and 35 µV/m or less from 322 MHz to 10 GHz**
(Article 6, paragraph 1, item 1 of the Enforcement Regulations for the Radio Act).

In this exercise the field strength 3 m away is estimated with the tinySA, and you judge whether it is likely to stay within the limit.
There are two ways to receive. First comes the commonly used **method of receiving the magnetic field with a loop** (30 MHz and below, including the medium-wave band of the AM modulator 9-7 of the circuits book),
then the **method of receiving with a dipole** (VHF and UHF: the FM broadcast band and 144 and 430 MHz).
The procedure for measuring the self-resonance of the loop with the NanoVNA is split out into 11-15.
The numbers here are **estimates** and are not proof of compliance (the section "Uncertainty of the estimate").

## Equations used in this experiment

The field strength E is found by adding the antenna factor AF and the cable loss L to the voltage V read by the tinySA.

```text
E [dBµV/m] = V [dBµV] + AF [dB/m] + L [dB]
V [dBµV]   = P [dBm] + 107        (50 Ω system)
```

- **The cable loss L** is the amount by which the voltage received by the antenna drops before it reaches the tinySA.
  Add back what was lost
- The 107 from dBm to dBµV comes from 0 dBm = 1 mW = 0.2236 V = 107.0 dBµV at 50 Ω

In dB, the limits are 500 µV/m = 54.0 dBµV/m and 35 µV/m = 30.9 dBµV/m.

### Antenna factor of a loop (receiving the magnetic field)

A loop receives the magnetic field H (why it receives the magnetic field and not the electric field is in Part 1). The open-circuit voltage of a small loop of a few turns is

```text
V_oc = ω · N · A · μ0 · H        (N: number of turns, A: area [m²], μ0 = 4π × 10⁻⁷ H/m)
```

When measuring 30 MHz and below with a loop, there is a convention of comparing with the electric-field limit through the "equivalent electric field" E = Z0 · H, the measured H multiplied by Z0 = 377 Ω
(foreign standards' methods of measurement have the same conversion.
The loop method of CISPR 16 handles the magnetic field in dBµA/m as it is). This conversion is used knowing that **in the near field it is not the real electric field**.
The antenna factor of the loop is then

```text
AF_E = E / V_oc = Z0 / (ω · N · A · μ0)    [1/m]
```

### Antenna factor of a dipole

**The antenna factor AF** is the ratio AF = E / V [1/m] between the electric field E [V/m] received by an antenna and the voltage V [V] it puts into 50 Ω.
For a half-wave dipole AF = 9.73 / (λ √G) (λ (lambda)), with G = 1.64 (2.15 dBi).
The shorter the wavelength, the smaller the antenna, and the smaller the voltage for the same field, so AF grows with frequency.

## Measuring the loss of the cable

Disconnect the coax between the receiving antenna (loop or dipole) and the tinySA, connect it between CH0 and CH1 of the NanoVNA, and read S21.
L is the dB value of the |S21| read, with its sign reversed. The method is the same as 5-3 (cable loss), and
looking at antennas against each other with S21 is in 7-21.

- Read at the frequency you measure (to measure 100 MHz, S21 at 100 MHz)
- 3 m of RG-58 is around 0.5 dB at 100 MHz, and RG-174 around 1 dB (rough guide)
- In the examples below L = 1.0 dB (an assumption)

## Part 1 Receiving the magnetic field with a loop (the medium-wave band and others)

Some circuits, like the AM modulator of the circuits book (9-7), transmit in the medium-wave band (531–1602 kHz).
A half-wave dipole cannot be used here.

- **The wavelength is too long.** λ is 190–560 m, and a half-wave dipole would be 95–280 m long. It cannot be built
- **3 m is deep in the near field.** At 1 MHz, λ / 2π ≈ 48 m (π (pi)), and 3 m is only a sixteenth of that.
  In the near field the ratio of the electric field E to the magnetic field H is not the 377 Ω of the far field. The idea of getting a voltage from the electric field through AF does not hold
- What a small low-power transmitter (with a short wire or a small coil as its antenna) makes 3 m away is mainly a **magnetic** near field

So a small loop of a few turns receives the **magnetic field H**, and AF_E of "Equations used in this experiment" converts it to the equivalent electric field.
The open-circuit voltage of the loop is proportional to the number of turns N and the area A (Fig. 1).

![Fig. 1 Area A of the loop and the field H through it](14-loop-area.svg)

Calculated values comparing N = 1, 2, 6 and 10 with A = 0.1 m² (a square about 32 cm on a side) are shown.
"Read in 50 Ω" is the reading at exactly the limit of 54.0 dBµV/m, including the division between the inductance L of the loop and the 50 Ω input of the tinySA
(V ≈ V_oc · 50 / |50 + jωL| (ω (omega))).
L is a **rough guide** estimated for 1 mm wire, taken as L ≈ 1.4 µH × N² (1.4 µH for N = 1, 5.6 µH for 2, 50 µH for 6, 140 µH for 10).

| Frequency | Turns N | AF_E (calculated value) | V_oc at the limit | ωL (rough guide) | Read in 50 Ω (rough guide) |
| --- | --- | --- | --- | --- | --- |
| 0.6 MHz | 1 | 58.0 dB/m | equivalent to −111.0 dBm | 5.3 Ω | −111.1 dBm |
| 0.6 MHz | 2 | 52.0 dB/m | equivalent to −105.0 dBm | 21 Ω | −105.7 dBm |
| 0.6 MHz | 6 | 42.5 dB/m | equivalent to −95.5 dBm | 190 Ω | −107.3 dBm |
| 0.6 MHz | 10 | 38.0 dB/m | equivalent to −91.0 dBm | 528 Ω | −111.5 dBm |
| 1.0 MHz | 1 | 53.6 dB/m | equivalent to −106.6 dBm | 8.8 Ω | −106.7 dBm |
| 1.0 MHz | 2 | 47.6 dB/m | equivalent to −100.6 dBm | 35 Ω | −102.3 dBm |
| 1.0 MHz | 6 | 38.0 dB/m | equivalent to −91.0 dBm | 317 Ω | −107.2 dBm |
| 1.0 MHz | 10 | 33.6 dB/m | equivalent to −86.6 dBm | 880 Ω | −111.5 dBm |
| 1.5 MHz | 1 | 50.1 dB/m | equivalent to −103.1 dBm | 13 Ω | −103.3 dBm |
| 1.5 MHz | 2 | 44.0 dB/m | equivalent to −97.0 dBm | 53 Ω | −100.3 dBm |
| 1.5 MHz | 6 | 34.5 dB/m | equivalent to −87.5 dBm | 475 Ω | −107.1 dBm |
| 1.5 MHz | 10 | 30.1 dB/m | equivalent to −83.1 dBm | 1320 Ω | −111.5 dBm |

- Adding turns increases V_oc in proportion to N, but ωL also grows as N², and more is lost in the division with 50 Ω.
  The reading when connected straight to 50 Ω is **largest around ωL ≈ 50 Ω**, which in the medium-wave band falls at 2 to 3 turns
  ((a) below). With 10 turns connected directly, the reading is smaller than with 1 turn
- To make use of the open-circuit voltage of 6 or 10 turns, add a buffer or tune the loop. Which to choose is compared later in "Does the loop need a tuned circuit?"
- **Put the self-resonance of the loop well above the band.** With 10 turns and 20 pF of stray capacitance it resonates at about 3 MHz (rough guide), and
  the reading starts to rise even at 1.6 MHz. The fewer the turns, the higher the resonance
- The readings at the limit are small, −103 to −112 dBm. The floor of the tinySA Ultra is −102 dBm at RBW 30 kHz, and
  −145 dBm with the LNA on and RBW 200 Hz (specification). **Turn on the LNA and set RBW to 1 kHz or less**
- The input of the tinySA Ultra starts at 100 kHz (specification), so the medium-wave band is in range
- Nearby AM broadcast stations look strong. **Only the peaks that disappear when the transmitter is turned off** are what you measure.
  Avoid the frequencies of broadcast stations when measuring
- The official method of measurement for this band is also set by a public notice. The numbers here are an even rougher estimate than in the dipole case

### Measuring the self-resonance of the loop

The 20 pF above is a rough guide; the real stray capacitance changes with how the loop is wound and how the wire is run. Measure the self-resonance of the loop you made with the NanoVNA before using it.
The methods (X of S11, the Smith chart, the phase; S21 in between, loose coupling) and rough guides to the self-resonance for each number of turns are split out into 11-15.

### Does the loop need a tuned circuit? — three ways to receive

**Tuning is not required.** For an untuned loop the AF is set by the formula above, so it suits estimation.
Tuning raises sensitivity and selectivity, but the AF changes with Q and with the tuning, so it gives no numbers without calibration.
The recommended order is: **start with (a); if it is buried in the floor and does not reach, use (b); if it is buried by nearby broadcast stations, calibrate (c) and use it**.

The number of turns is decided by the way of connecting.

| Way of connecting | Recommended turns | Reason |
| --- | --- | --- |
| (a) Straight to the tinySA | 2 to 3 (Fig. 2 has 2) | The reading is largest at ωL ≈ 50 Ω. Too many turns lose it in the division |
| (b) JFET buffer | 5 to 8 (the side note example has 6) | The open-circuit voltage is proportional to N, but the self-resonance must be at least 3 times the top of the band (about 5 MHz) |
| (c) Tuned loop | 11 (the side note example) | A single-gang polyvaricon with switched 220 pF reaches both ends of the medium-wave band |

L ∝ N² is a rough guide, so the real optimum can be off by about ±1 turn. After making the loop, measure L and f<sub>SRF</sub> with the NanoVNA
(11-15).

| | (a) Untuned 2 turns, direct | (b) Untuned 6 turns + JFET buffer | (c) Tuned loop + link |
| --- | --- | --- | --- |
| AF | Set by the formula (the correction for the division is small) | Formula + gain of the buffer (measured with S21) | Changes with Q and tuning. Needs calibration |
| Reading at the limit (1 MHz) | −102.3 dBm (rough guide) | Open-circuit voltage equivalent to −91.0 dBm − loss of the buffer | Q times (+34 dB for Q = 50, rough guide) minus the coupling loss |
| Selectivity | None | None | Bandwidth f / Q (20 kHz at 1 MHz, Q = 50, rough guide) |
| Parts | Only the loop | JFET, resistors, capacitors, 5 V | Polyvaricon, link |

#### (a) Untuned 2 turns, connected directly

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/circuit/14-field-strength-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 (a) Untuned 2-turn loop straight to the tinySA
parts:
  L1: inductor 3,2 3,4 5.6u
  X1:
    type: device
    at: 5,2
    label: tinySA
    pins: [RF, GND]
  G1: ground 3,5
  G2: ground 4,5
wires:
  - 3,2 -| X1.RF
  - 3,4 -- 3,5
  - X1.GND -| 4,5
notes:
  - text 1,3: 2-turn loop
```

</details>

- L1 is the loop itself (a 32 cm square, 2 turns, about 5.6 µH, rough guide). It is not a part you buy
- The N = 2 rows of the table above apply as they are. At 1 MHz the reading at the limit is −102.3 dBm.
  With the LNA on and RBW 1 kHz, the floor is roughly −117 dBm or below, and the signal shows about 15 dB above it
- Comparing the reading for each number of turns with 1 turn gives the following (calculated values. The rough guide L = 1.4 µH × N², with the largest in each row in bold).
  Over most of the medium-wave band 2 turns is best, and below about 0.8 MHz 3 turns is better

| Frequency | 2 turns | 3 turns | 4 turns | 5 turns | 10 turns |
| --- | --- | --- | --- | --- | --- |
| 0.6 MHz | +5.4 dB | **+6.8 dB** | +6.2 dB | +5.0 dB | −0.5 dB |
| 1.0 MHz | **+4.4 dB** | +4.2 dB | +2.7 dB | +1.0 dB | −4.8 dB |
| 1.5 MHz | **+3.1 dB** | +1.6 dB | −0.4 dB | −2.2 dB | −8.1 dB |

#### (b) JFET buffer and (c) tuned loop

(b) the circuit and wiring diagram that receives an untuned 6-turn loop with a JFET source follower, and (c) the circuit, construction and calibration of a tuned loop tuned with a polyvaricon and taken out through a link, are split out into [side note: receiving the loop of 11-14 with a JFET and tuning it (in Japanese)](../../../03-nanovna/11-spectrum-analyzer/14-loop-buffer-tuned/README.md). (b) receives the open-circuit voltage of 6 turns (equivalent to −91.0 dBm at 1 MHz, calculated value) with a buffer. (c) raises it by Q times (+34 dB for Q = 50, rough guide), but the AF changes with the tuning, so it needs calibration.

The 2 turns of (a) and the dipole of Part 2 receive with the antenna itself, and there is no circuit to put on a breadboard, so there is no wiring diagram. The instrument is the tinySA Ultra. The AD3 is used only for the Wavegen (calibration and S21 measurement), and the oscilloscope is not used (an exercise that looks at the frequency domain).

## Part 2 Receiving with a dipole (VHF, UHF)

### Schematic

Place the transmitter and its antenna 3 m away, and connect the receiving dipole to the tinySA by coax.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/circuit/14-field-strength-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 Receive 3 m away, coax to the tinySA
parts:
  X1:
    type: device
    at: 1,2
    label: TX
    pins: [ANT, GND]
    turn: mirror
  ANT1: antenna 4,1
  ANT2: antenna 10,1
  X2:
    type: device
    at: 13,2
    label: tinySA
    pins: [RF, GND]
  G1: ground 4,3
  G2: ground 11,3
wires:
  - X1.ANT -| 4,1
  - X1.GND -| 4,3
  - 10,1 -| X2.RF
  - X2.GND -| 11,3
notes:
  - arrow 5,2 9,2
  - text 6,3: 3 m
  - text 10,2 small: coax (loss L)
```

</details>

- X1 (TX) is the transmitter being measured. It may be the NanoVNA + antenna of Chapter 7 or the FM transmitter of the circuits book
- ANT2 is the receiving half-wave dipole. Made the same way as 7-2, with its length set for the frequency measured
  (total length l ≈ 143 / f[MHz] m)
- Measure the loss L of the coax first with S21 of the NanoVNA (the section "Measuring the loss of the cable")

### Antenna factor and the tinySA reading at the limit

AF is a **calculated value** from the dipole formula of "Equations used in this experiment" (not the value of a calibrated antenna).
"Reading at the limit" is the value the tinySA shows when the field is exactly at the limit, taking the cable loss as 0 dB.
For the real judgment, use this value with the cable loss L further subtracted.

| Frequency | Wavelength λ | AF (calculated value) | Limit | Reading at the limit (L = 0 dB, calculated value) |
| --- | --- | --- | --- | --- |
| 50 MHz | 6.00 m | 2.1 dB/m | 54.0 dBµV/m | −55.1 dBm |
| 80 MHz | 3.75 m | 6.1 dB/m | 54.0 dBµV/m | −59.2 dBm |
| 100 MHz | 3.00 m | 8.1 dB/m | 54.0 dBµV/m | −61.1 dBm |
| 144 MHz | 2.08 m | 11.2 dB/m | 54.0 dBµV/m | −64.3 dBm |
| 300 MHz | 1.00 m | 17.6 dB/m | 54.0 dBµV/m | −70.6 dBm |
| 430 MHz | 0.70 m | 20.7 dB/m | 30.9 dBµV/m | −96.9 dBm |

- The limit drops by 23 dB at 322 MHz, so the reading at 430 MHz falls to nearly −97 dBm.
  The floor of the tinySA Ultra is about −102 dBm at RBW 30 kHz, so at 430 MHz the limit cannot be seen unless the RBW is narrowed to 10 kHz or less
- If the cable loss L is 1 dB, every row's reading drops by 1 dB (−62.1 dBm at 100 MHz)

### How to measure

1. Place the transmitter and antenna where there is no metal around. Put the receiving dipole 3 m away,
   1–4 m above the ground
2. Set the tinySA to center = the transmit frequency, span 2 MHz, RBW 100 kHz. Set the reference level 1–2 divisions above
   "Reading at the limit" in the table above (−50 dBm for 100 MHz)
3. Change the **orientation** (horizontal, vertical) and **height** of the receiving dipole and look for the largest reading.
   Because of the reflection from the ground, it changes by a few dB to more than 10 dB with height
4. Record the largest reading P [dBm], and convert it to field strength with E = P + 107 + AF + L

### Instrument settings

| General name | Value | tinySA Ultra menu |
| --- | --- | --- |
| Center and span | 100 MHz, 2 MHz | `FREQUENCY` → `CENTER` / `SPAN` |
| Points | 101 (20 kHz per point, so 100 MHz falls exactly on a point) | `SWEEP` → `POINTS` |
| RBW | 100 kHz | `FREQUENCY` → `RBW` |
| Reference level | −50 dBm | `LEVEL` → `REF LEVEL` |
| Marker | 100 MHz | `MARKER` |

**The screen you should see** for an example reading close to the limit (−65.0 dBm at 100 MHz).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/spectrum/14-field-strength.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 −65.0 dBm at 100 MHz, 2.9 dB below limit −62.1 dBm
device: tinysa-ultra
unit: dBm
center: 100MHz
span: 2MHz
points: 101
rbw: 100kHz
ref: -50dBm
signal: sine 100MHz -65dBm
markers: [100M]
```

</details>

### Example: 1 mW out of a dipole

Suppose 1 mW (0 dBm), more than the output of the NanoVNA, is put out of a half-wave dipole (G = 1.64) at 100 MHz.
Putting P = 1 mW and r = 3 m into the far-field formula E = √(30 · P · G) / r gives

| Item | Value (calculated value) |
| --- | --- |
| E (3 m) | 0.074 V/m = 74 mV/m |
| E (dB) | 97.4 dBµV/m |
| Difference from the limit (500 µV/m = 54.0 dBµV/m) | 43.4 dB over |

Even 1 mW is **about 150 times** (43 dB) the limit. To stay within the limit, the power going into the antenna must be lowered
by 43 dB or more from 1 mW (to 1/20000 or less). This is why Chapter 7 said "do not keep sweeping
while it is connected".

## Values to check

### Loop (Part 1)

Values when a field exactly at the limit (54.0 dBµV/m) is received at 1 MHz with a 32 cm square loop (A = 0.1 m²) (rough guide).

| Item | Value |
| --- | --- |
| Limit (322 MHz or below) | 54.0 dBµV/m (500 µV/m) |
| AF_E (1 MHz, 1 turn / 2 turns / 6 turns, calculated value) | 53.6 / 47.6 / 38.0 dB/m |
| (a) tinySA reading with 2 turns connected directly | −102.3 dBm |
| (b) Open-circuit voltage of 6 turns (before subtracting the loss of the buffer) | equivalent to −91.0 dBm |
| (c) Rise and bandwidth of the tuned loop (Q = 50) | +34 dB, 20 kHz |
| Floor of the tinySA Ultra (specification) | −102 dBm at RBW 30 kHz, −145 dBm with the LNA and RBW 200 Hz |
| Field of the transmitting loop for calibration (I = 10 mA, r = 0.5 m / 1 m, calculated value) | 93.6 / 75.6 dBµV/m |

### Dipole (Part 2)

Convert the reading of Fig. 4 to field strength.

| Item | Value |
| --- | --- |
| tinySA reading P (marker 1, 100 MHz) | −65.0 dBm |
| V = P + 107 | 42.0 dBµV |
| AF (100 MHz, calculated value) | 8.1 dB/m |
| Cable loss L (assumption) | 1.0 dB |
| E = V + AF + L | 51.1 dBµV/m (about 360 µV/m) |
| Limit (322 MHz or below) | 54.0 dBµV/m (500 µV/m) |
| Margin | 2.9 dB |

How to read the margin is in the section "How to read the margin".

### How to read the margin

Read the size of the margin (limit − E) as follows. It is the same for the loop and the dipole.

| Margin (limit − E) | How to read it |
| --- | --- |
| 10 dB or more | Almost certainly within. Even with all the uncertainties below added in the bad direction, it is unlikely to exceed the limit |
| 0–10 dB | Uncertain. The example of Fig. 4 in Part 2 (2.9 dB) falls here. It cannot be said to be within |
| Below 0 dB (over the limit) | Over. Lower the output (put in an attenuator), or make the antenna shorter and less efficient |

### Uncertainty of the estimate

The "Applies to" column shows whether it affects the loop, the dipole or both.

| Cause | Rough size | Direction | Applies to |
| --- | --- | --- | --- |
| Accuracy of the tinySA's power | ±2 dB (after power calibration. tinySA Ultra specification) | Either | Both |
| AF is obtained by calculation | A few dB (moves with the length of the dipole, the matching of the feed and whether there is a balun. Not a calibrated antenna) | Either | Dipole |
| Reflections from the ground and surrounding objects | A few dB to more than 10 dB with height | Moving the height and taking the maximum reduces the low-side error | Dipole |
| Near field at low frequencies | At 27 MHz λ ≈ 11 m, and 3 m is close to the boundary λ / 2π ≈ 1.8 m. The far-field formula and AF do not hold | Either | Dipole |
| Detection and RBW | The method of the public notice sets the detector and bandwidth. The default detector of the tinySA and RBW 100 kHz are not the same. For a signal spread by modulation the reading changes with RBW | Either | Both |
| Cable loss | 0.1–0.3 dB (wobble of the S21 reading, reconnecting) | Either | Both |

For the loop estimate, the rough guides to the number of turns, area and inductance, and for a tuned loop the calibration error, also count (Part 1).

Added together they can exceed ±5 dB. That is why **when the margin is less than 10 dB, do not say "within"**.

To say officially that it complies with the standard for very-low-power radio stations, it must be measured at a registered testing laboratory by the method of the public notice
(an anechoic chamber or open site, a calibrated antenna, the specified detector).
The estimate of this exercise is a rough guide before sending it there, or a way to know that it is "clearly over".

## Verification with LTspice

The table of loop readings was checked with `sim/14-field-strength-loop.cir`. The checks of the self-resonance of the loop and the S21 figures are split out into 11-15.
The loop L = 1.4 µH × N² is the rough-guide value in the text, not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Loop reading (exactly at the limit) 0.6 MHz, N = 1 / 2 / 6 / 10 | −111.1 / −105.7 / −107.3 / −111.5 dBm | −111.1 / −105.7 / −107.3 / −111.5 dBm | Agrees |
| (same) 1.0 MHz | −106.7 / −102.3 / −107.2 / −111.5 dBm | −106.7 / −102.3 / −107.2 / −111.5 dBm | Agrees |
| (same) 1.5 MHz | −103.3 / −100.3 / −107.1 / −111.5 dBm | −103.4 / −100.3 / −107.1 / −111.5 dBm | Agrees (the 0.1 dB for 1 turn is rounding) |
| AF_E and V<sub>oc</sub> (0.6 MHz, N = 1) | 58.0 dB/m, equivalent to −111.0 dBm | 58.0 dB/m, −111.0 dBm (arithmetic) | Agrees |

</details>

The following numbers are outside the scope of SPICE or were checked by arithmetic.

- AF of the dipole = 9.73 / (λ√1.64): 8.1 dB/m at 100 MHz, 20.7 dB/m at 430 MHz. Reading at the limit = 54.0 − 107 − AF = −61.1 dBm (100 MHz); at 430 MHz 30.9 − 107 − 20.7 = −96.8 dBm (the text says −96.9 dBm. A rounding difference).
- 1 mW dipole: E = √(30 × 1 mW × 1.64) ÷ 3 m = 74 mV/m = 97.4 dBµV/m (agrees with the text).
- Example of Fig. 4: −65.0 + 107 + 8.1 + 1.0 = 51.1 dBµV/m, a margin of 2.9 dB from the limit (agrees with the text).
- The floor of the tinySA and the effect of the LNA are specifications of the instrument, outside the scope of SPICE.

## Sources

Original work. The field-strength limits of very-low-power radio stations (at a distance of 3 m, 500 µV/m at 322 MHz or below and 35 µV/m from 322 MHz to 10 GHz) are from
[Article 6, paragraph 1, item 1 of the Enforcement Regulations for the Radio Act](https://laws.e-gov.go.jp/law/325M50080000014).
The power accuracy of the tinySA Ultra (±2 dB after power calibration) is from
[TinySA4.Specification on the tinySA Wiki](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification).
The antenna factor of a half-wave dipole AF = 9.73 / (λ √G) and the far-field electric field E = √(30 P G) / r are
standard formulas found in textbooks of antenna engineering and EMC measurement.
The open-circuit voltage of a loop V_oc = ω N A µ0 H (Faraday's law) and the approximate formula for the inductance of a square loop are also
standard results found in textbooks of electromagnetism and antenna engineering.
The near magnetic field on the axis of a small loop H = N I A / (2π r³) (magnetic dipole approximation) and the bandwidth of a tuned circuit f / Q are likewise standard results.
The frequency range of the tinySA Ultra (from 100 kHz) and its floor (−102 dBm at RBW 30 kHz, −145 dBm with the LNA and RBW 200 Hz) are also from
the same specification on the tinySA Wiki.
