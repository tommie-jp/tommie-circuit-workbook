---
book: etc
chapter: 6
id: 6-10
title: Superheterodyne for CW — removing opposite-sideband interference with two SA612s and a crystal ladder filter
tier: 300
source: 自作
board: PF
ja: 6193d53374c324b5044579e26a7d339c03f2120f
---

# 6-10 Superheterodyne for CW — removing opposite-sideband interference with two SA612s and a crystal ladder filter

The [direct-conversion receiver of 6-5](05-direct-conversion.md) turns both a station 700 Hz above the local oscillator and one 700 Hz below into the same 700 Hz tone.
A station on the opposite side of the one you want (the **opposite sideband**) is heard overlapping at the same strength. On a crowded band this is the biggest weakness.

In this exercise the signal is first moved to an intermediate frequency (IF) of about 4.9155 MHz and passed through the [crystal ladder filter of 6-9](09-crystal-ladder-filter.md) (464 Hz wide) before being turned into sound.
Only one side can pass the filter, so the opposite sideband drops by 67 dB by calculation. The idea of the superheterodyne is covered in [9-10 of 01-circuits](../../01-circuits/09-rf/10-superheterodyne.md),
and how a mixer works in [Chapter 3 of 05-etc](../03-mixer-2sc1815/01-mixer.md). The block diagram is in [6-1](01-block.md).

- The 1st mixer (SA612) moves 7 MHz to the IF. The local oscillator is CLK0 of the Si5351
- The crystal ladder filter passes only the 464 Hz width of the IF
- The 2nd mixer (SA612) turns the IF into a 700 Hz tone (**product detection**). Its partner oscillation is the BFO (beat frequency oscillator, CLK1 of the Si5351)
- The audio stage uses the breadboard of [6-4](04-audio-lm386.md) as it is

**Scale**: the new ICs are two SA612s (the Si5351 module and Pico 2 are reused from 6-5, the LM386 from 6-4; 5 in total).
The new boards are 2 perfboards (5×7 cm and 7×9 cm; 3 boards' worth converted to 5×7 cm), with 5 signals between boards (LO, BFO, IF, AFA, AFB), within the limits.

> [!WARNING]
> **Not built on hardware (not measured).** The numbers are arithmetic values, using the same crystal constant estimates as 6-9. Once built, measure the center of the passband with the procedure of 6-9,
> and set the local oscillator and BFO frequencies again from that value.

## Frequency plan

The IF is not the 4.9152 MHz printed on the crystals but **the center f<sub>0</sub> of the passband measured in 6-9**. With the estimated constants it is 4.915514 MHz (314 Hz above the crystals' series resonance).

| Receive frequency | 1st local oscillator (CLK0) = receive − f<sub>0</sub> | BFO (CLK1) = f<sub>0</sub> + 700 Hz |
| --- | --- | --- |
| 7.000 MHz | 2.084486 MHz | 4.916214 MHz |
| 7.030 MHz | 2.114486 MHz | 4.916214 MHz |
| 7.200 MHz | 2.284486 MHz | 4.916214 MHz |

When tuning, only the 1st local oscillator moves; the BFO does not.

### The image, and the option of putting the local oscillator above

A mixer outputs both the sum and the difference. With the local oscillator at 2.114486 MHz, two inputs fall on the IF.

- 7.030 MHz (difference: 7.030 − 2.114 = 4.916). The signal you want
- **2.801 MHz** (sum: 2.801 + 2.114 = 4.916). This is the **image**, the absolute value of receive frequency − 2 × f<sub>0</sub>

The only thing that rejects the image is the tuned circuit in front of the mixer ([6-3](03-input-tuning.md)). The local oscillator is the Si5351's square wave, so mixing also happens with its 3rd and 5th harmonic components.
The table below is the attenuation of the tuned circuit relative to 0 dB at 7.030 MHz, calculated with the equations of 6-3 (coupling coefficient 1, load 1.5 kΩ, loaded Q 5.4).

| Input frequency | What it is | Attenuation of the tuned circuit | Strength of mixing |
| --- | --- | --- | --- |
| 2.801 MHz | image of the low-side local oscillator | −21.2 dB | 0 dB |
| 1.428 MHz | difference with the 3rd harmonic of the local oscillator (**the medium-wave broadcast band**) | −28.2 dB | −9.5 dB |
| 5.657 MHz | difference with the 5th harmonic of the local oscillator | −8.5 dB | −14.0 dB |
| 9.886 MHz | difference with the 7th harmonic of the local oscillator (edge of the 31 m broadcast band) | −11.5 dB | −16.9 dB |
| 4.916 MHz | the IF itself (the part that passes straight through the mixer) | −12.4 dB | set by the SA612's balance |
| 16.861 MHz | image with a **high-side local oscillator** | −20.4 dB | 0 dB |
| 30.921 MHz | difference with the 3rd harmonic of the high-side local oscillator | −26.9 dB | −9.5 dB |

Putting the local oscillator above (receive + f<sub>0</sub> = 11.945514 MHz) leaves the image attenuation unchanged at about 20 dB. The difference is where the harmonic responses fall.

| | Low-side local oscillator (around 2.1 MHz; this exercise's standard) | High-side local oscillator (around 11.9 MHz) |
| --- | --- | --- |
| image | 2.8 MHz. A band that is quiet even at night | 16.9 MHz. By day, near a broadcast band (16 m) |
| harmonic responses | appear at 1.43 MHz (medium-wave broadcasting), 5.7 MHz and 9.9 MHz | above 30 MHz, well rejected by the tuned circuit |
| IF direction | not inverted (the IF rises as the receive frequency rises) | inverted |

**Where there is a strong medium-wave station nearby, switch to the high side.** Only the CLK0 numbers change; the circuit is the same. If you leave the BFO at f<sub>0</sub> + 700 Hz then,
only the direction of the pitch is reversed. The 21 dB of one tuned stage is not much to rely on, so if broadcasts mix in at night, the next step is to make the tuned circuit of 6-3 two stages.

### Which side to put the BFO on

The BFO is placed 700 Hz from the center of the passband. The pitch is the absolute value of "BFO − IF", so a signal 700 Hz on the opposite side of the BFO in the IF also becomes a 700 Hz tone.
This is the opposite sideband in a superheterodyne, 1.4 kHz from the filter center.

| BFO position | Where the opposite sideband falls in the IF | Opposite-sideband suppression (filter alone, 6-9) | With matching |
| --- | --- | --- | --- |
| **above (f<sub>0</sub> + 700 Hz)** | f<sub>0</sub> + 1.4 kHz | −69 dB | **−67 dB** |
| below (f<sub>0</sub> − 700 Hz) | f<sub>0</sub> − 1.4 kHz | −59 dB | −56 dB |

A ladder filter has a steeper upper skirt (the crystals' parallel resonance lies above), so **put the BFO above**. Then raising the receive frequency lowers the pitch.
The BFO position falls on the filter skirt at −40 dB. Even if the BFO itself leaks into the IF path, in the 2nd mixer it only becomes DC, not sound.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/graph/10-cw-superhet.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 Filter skirts and BFO (IF center at 0 Hz, 0 dB)
x: Offset from IF center Hz -2500..2500
y: Transmission dB -90..0
lines:
  Filter and matching dB:
    - -2500 -72.9
    - -2400 -71.8
    - -2300 -70.6
    - -2200 -69.4
    - -2100 -68.1
    - -2000 -66.7
    - -1900 -65.3
    - -1800 -63.7
    - -1700 -62.1
    - -1600 -60.3
    - -1500 -58.5
    - -1400 -56.4
    - -1300 -54.2
    - -1200 -51.8
    - -1100 -49.2
    - -1000 -46.3
    - -900 -43.0
    - -800 -39.4
    - -750 -37.3
    - -700 -35.2
    - -650 -32.9
    - -600 -30.3
    - -550 -27.6
    - -500 -24.6
    - -450 -21.3
    - -400 -17.6
    - -350 -13.4
    - -300 -8.9
    - -250 -4.4
    - -200 -1.2
    - -150 -0.2
    - -100 -0.0
    - -50 -0.0
    - 0 0.0
    - 50 -0.1
    - 100 -0.2
    - 150 -0.3
    - 200 -1.3
    - 250 -4.4
    - 300 -9.4
    - 350 -14.5
    - 400 -19.2
    - 450 -23.4
    - 500 -27.3
    - 550 -30.8
    - 600 -34.0
    - 650 -37.0
    - 700 -39.7
    - 750 -42.3
    - 800 -44.8
    - 900 -49.3
    - 1000 -53.4
    - 1100 -57.2
    - 1200 -60.7
    - 1300 -63.9
    - 1400 -67.0
    - 1500 -69.8
    - 1600 -72.6
    - 1700 -75.1
    - 1800 -77.6
    - 1900 -80.0
    - 2000 -82.3
    - 2100 -84.5
    - 2200 -86.6
    - 2300 -88.7
    - 2400 -90.7
    - 2500 -92.7
notes:
  - mark 0
  - mark 700
  - mark 1400
  - mark -1400
  - band -232 232: passband 464 Hz
  - text -800 -6dB: wanted signal
  - text 1050 -12dB: BFO
  - text 1950 -58dB: opposite sideband
```

</details>

The line of Fig. 5 is calculated (the SA612's 1.5 kΩ, the L network, 4 crystals). The −3 dB width of 464 Hz is shown as a band.
As sound, only signals with a pitch of 468–932 Hz are heard; stations that would give higher or lower tones get sharply quieter.

### The two Si5351 outputs use separate PLLs

The Si5351A has 2 PLLs (A and B). If you keep to the method of 6-5, "move the PLL finely with a fraction and fix the output divider at an even integer",
two frequencies from one PLL are tied to an integer ratio. The 1st local oscillator moves with tuning and the BFO does not, so **CLK0 uses PLL A and CLK1 uses PLL B**.

| Output | Frequency | PLL | VCO | Output divider | PLL multiplier a + b/1048575 | Step |
| --- | --- | --- | --- | --- | --- | --- |
| CLK0 (for 7.030 MHz) | 2.114486 MHz | A | 634.3458 MHz | 300 | 25 + 391991/1048575 | 0.079 Hz |
| CLK1 (BFO) | 4.916214 MHz | B | 737.4321 MHz | 150 | 29 + 521440/1048575 | 0.159 Hz |

Over all of 7.000–7.200 MHz, the VCO stays within 625–685 MHz with the divider left at 300 (the range is 600–900 MHz).

There are 3 changes from the program of [6-5](05-direct-conversion.md); the complete program is not given here.

1. Make the function that works out the PLL's a and b and the divider ratio from a frequency and writes them take **the PLL (A or B) and the output number (0 or 1)** as arguments.
   The registers written are 26–33 for PLL A, 34–41 for PLL B, 42–49 for the output 0 divider and 50–57 for output 1
2. In the output 1 control (register 17), make **the divider source PLL B** (bit 5 set to 1). In register 3, which enables outputs, output both CLK0 and CLK1.
   After writing, reset both PLLs (register 177)
3. When tuning, rewrite only PLL A. Display "CLK0 + f<sub>0</sub>" as the receive frequency, and gather f<sub>0</sub> and the BFO into constants so they can be changed to measured values

The register numbers and meanings are from Skyworks' AN619. **Not yet tested on hardware.**

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/circuit/10-cw-superhet-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Front-end board (input tuning and 1st mixer)
parts:
  J1: sma 2,6.25 mirror ANT
  G1: ground 2,9
  T1: transformer 5,7
  C1: capacitor 7.5,6 7.5,8 100p
  TC1: capacitor-var 10.5,6 10.5,8 50p
  C2: capacitor 12.5,8 12.5,10 10n
  G2: ground 12.5,10
  U1: ic 17,7 SA612
  VCC: vcc 17,2 5V
  C3: capacitor 15,3 15,4.5 100n
  G3: ground 15,4.5
  C4: ecap 12.5,3 12.5,4.5 10u
  G4: ground 12.5,4.5
  G5: ground 17,9.5
  LO: port 9,12
  R1: resistor 10,12 12,12 1k
  R2: resistor 12,12 12,14 100
  G6: ground 12,14
  C5: capacitor 12,12 14,12 1n
  C6: capacitor 20.5,7 20.5,9 47p
  G7: ground 20.5,9
  L1: inductor 21.5,7 23.5,7 18u
  IF: port 25,7
wires:
  - J1.1 -| T1.A1
  - J1.2 -- 2,9
  - T1.A2 -| 3.5,9
  - 3.5,9 -- 2,9
  - T1.B1 -| 6.5,6
  - 6.5,6 -- 7.5,6 -- 10.5,6 -- 14,6
  - 14,6 |- U1.IN_A
  - T1.B2 -| 6.5,8
  - 6.5,8 -- 7.5,8 -- 10.5,8 -- 12.5,8 -- 13.5,8
  - 13.5,8 |- U1.IN_B
  - U1.VCC |- 17,3
  - 17,2 -- 17,3
  - 17,3 -- 15,3 -- 12.5,3
  - U1.GND |- 17,9.5
  - 9,12 -- 10,12
  - 14,12 -- 14.5,12
  - U1.OSC_B -| 14.5,12
  - U1.OUT_A -| 20.5,7
  - 20.5,7 -- 21.5,7
  - 23.5,7 -- 25,7
notes:
  - text 5,5 small center: "T37-2 4t : 32t"
  - text 22.5,5.6 small center: "FT37-61 18t"
  - text 7,10.4 small left: "from Si5351 CLK0"
  - text 7,11 small blue left: "2.1145 MHz, about 3 Vpp"
  - text 15,12.6 small blue left: "about 0.3 Vpp"
  - text 24.5,8 small left: "to the IF board"
  - text 24.5,8.6 small blue left: "4.9155 MHz, about 240 Ω"
style:
  pitch: 1.2
```

</details>

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/circuit/10-cw-superhet-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 IF board (crystal ladder filter and 2nd mixer)
parts:
  IF: port 2,7
  C7: capacitor 3,7 5,7 220p
  X1: crystal 5,7 7.5,7 4.9152M
  X2: crystal 7.5,7 10,7 4.9152M
  X3: crystal 10,7 12.5,7 4.9152M
  X4: crystal 12.5,7 15,7 4.9152M
  C8: capacitor 7.5,7 7.5,9.5 220p
  C9: capacitor 10,7 10,9.5 220p
  C10: capacitor 12.5,7 12.5,9.5 220p
  G1: ground 10,9.5
  C11: capacitor 15,7 17,7 220p
  L2: inductor 17.5,7 19.5,7 18u
  C12: capacitor 20.5,7 20.5,9.5 47p
  C13: capacitor 23,7.5 23,9.5 10n
  U2: ic 27.5,7.5 SA612
  VCC: vcc 27.5,2.5 5V
  C14: capacitor 25.5,3.5 25.5,5 100n
  G3: ground 25.5,5
  C15: ecap 23,3.5 23,5 10u
  G4: ground 23,5
  G5: ground 27.5,10
  BFO: port 16,12.5
  R3: resistor 17,12.5 19,12.5 1k
  R4: resistor 19,12.5 19,14.5 100
  G6: ground 19,14.5
  C16: capacitor 19,12.5 21,12.5 1n
  AFA: port 31.5,7.5
  AFB: port 31.5,8
wires:
  - 2,7 -- 3,7
  - 17,7 -- 17.5,7
  - 7.5,9.5 -- 10,9.5 -- 12.5,9.5 -- 20.5,9.5 -- 23,9.5
  - 19.5,7 -- 20.5,7
  - 20.5,7 -| U2.IN_A
  - 23,7.5 -| U2.IN_B
  - U2.VCC |- 27.5,3.5
  - 27.5,2.5 -- 27.5,3.5
  - 27.5,3.5 -- 25.5,3.5 -- 23,3.5
  - U2.GND |- 27.5,10
  - 16,12.5 -- 17,12.5
  - 21,12.5 -- 25,12.5
  - U2.OSC_B -| 25,12.5
  - U2.OUT_A -| 31.5,7.5
  - U2.OUT_B -| 31.5,8
notes:
  - text 18.5,5.6 small center: "FT37-61 18t"
  - text 14.5,10.9 small left: "from Si5351 CLK1 (BFO)"
  - text 14.5,11.5 small blue left: "4.9162 MHz, about 3 Vpp"
  - text 25.5,13.1 small blue left: "about 0.3 Vpp"
  - text 2,8 small left: "about 240 Ω"
  - text 30.5,9 small left: "to the audio stage (6-4)"
  - text 30.5,9.6 small blue left: "700 Hz, differential"
style:
  pitch: 1.2
```

</details>

- **Input tuning (T1, C1, TC1)** is the same as in 6-3. The secondary winding goes between IN_A and IN_B of U1, and IN_B is taken to GND by C2 (10 nF).
  IN_A and IN_B are biased inside the IC, so do not tie one side of the winding straight to GND
- **The local oscillator inputs (R1, R2, C5 and R3, R4, C16)** have the same form as in 6-5. The Si5351's roughly 3 Vpp is brought to about 0.3 Vpp by 1 kΩ and 100 Ω and fed through 1 nF into OSC_B. OSC_E is left open
- **The L networks (C6, L1 and L2, C12)** use the values of "Connecting it in 6-10" in 6-9. They make the SA612's 1.5 kΩ look like about 240 Ω from the filter.
  The 18 µH is 18 turns on an FT37-61. The 220 pF at both ends of the filter (C7, C11) block DC, so no separate coupling capacitors are needed
- **The crystal ladder filter (X1–X4, C7–C11)** is the circuit of 6-9 with the measuring 150 Ω removed. Move the 4 crystals chosen in 6-9 and the 220 pF capacitors over as they are
- **OUT_B of U1 is not used** (left open). Only the single side OUT_A feeds the filter
- **OUT_A and OUT_B of U2 (AFA, AFB)** go differentially to the audio stage of 6-4. Remove R1 and R2 (the 1.5 kΩ standing in for the SA612) and R3 from the 6-4 breadboard,
  and connect AFA to point A (column 15) and AFB to point B (column 16). The 47 nF and the two 10 nF coupling capacitors are on the 6-4 board

### Gain distribution

| Stage | Gain (estimate) | Basis |
| --- | --- | --- |
| input tuned circuit | +7.8 dB (from the antenna's open-circuit voltage to IN_A) | equations of 6-3. Step-up of turns ratio 8 |
| 1st mixer | +17 dB | typical value in the SA612A datasheet |
| filter and matching | −4.8 dB | 6-9. Value with a coil Q of 80 (−4.5 dB if lossless) |
| 2nd mixer | +17 dB | same |
| audio stage | +43.55 dB (700 Hz) | 6-4 |
| **from IN_A to the audio output** | **about 72.8 dB** | 6-5 is 17 + 43.55 = 60.5 dB |

Neither an IF amplifier stage nor AGC (automatic gain control) is included. There are 3 reasons.

- With 2 mixers, 12 dB more gain than 6-5 is already obtained. At 7 MHz the noise from outside is larger than the receiver noise, so more gain would not add stations you can hear
- Adding an amplifier stage makes leakage around the filter (the part jumping from input to output across the board) matter, and the 67 dB skirt could not be kept
- Two new principles, the filter and the BFO, are enough. AGC is covered in [9-25 of 01-circuits](../../01-circuits/09-rf/25-agc.md)

The limits are also clear. On strong stations the LM386 clips first and the sound distorts (painful to the ears in headphones). There is nothing to change the volume, so
for strong stations insert an attenuator between it and the antenna. The lower half of the IF board is left empty for adding an amplifier stage or AGC.

## Wiring diagram

7 MHz and 4.9 MHz are within the perfboard range (10 MHz or below, short wiring). A breadboard is not used: the capacitance between its rows of holes (a few pF) upsets the tuned circuit and matching,
and leakage would make the filter skirts shallow. The circuit is split over 2 boards. The split is between L1 and C7, where the impedance is low at about 240 Ω and lengthening the wire hardly disturbs it.
To keep the filter's input and output apart, the IF board is a 7×9 cm used sideways with the signal in a straight line from left to right (on 5×7 cm it would have to fold back, bringing input and output close).

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/perfboard/10-cw-superhet-1.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
unused: [U1.OUT_B, U1.OSC_E]
title: Fig. 3 Front-end board (5×7 cm sideways)
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
points:
  VCC: 016
  GND: y2
  LO: w15
  IF: w9
parts:
  J1: sma/female-edge a10 09
  T1: transformer/toroid d10 d7 h10 h7 T37-2 4t:32t
  C1: capacitor/ceramic j10 j7 100p
  TC1: capacitor/trimmer l10 l8 50p
  C2: capacitor/ceramic n7 n4 10n
  U1: dip8 o13 SA612
  C3: capacitor/ceramic m16 m18 100n
  C4: capacitor/electrolytic k16 k18 10u v=16V
  R1: resistor t14 w14 1k
  R2: resistor s15 s18 100
  C5: capacitor/ceramic q14 s14 1n
  C6: capacitor/ceramic s9 s6 47p
  L1: inductor/toroid s10 w10 FT37-61 18t
wires:
  - a10 -- d10 white
  - h10 -- j10 yellow
  - j10 -- l10 yellow
  - l10 -- o10 yellow
  - h7 -- j7 blue
  - j7 -- l7 blue
  - l7 -- n7 blue
  - l8 -- l7 blue
  - n7 -- p7 blue
  - p7 -- p10 blue
  - 09 -- a9 black
  - a9 -- a2 black
  - a2 -- d2 black
  - d7 -- d2 black
  - d2 -- n2 black
  - n4 -- n2 black
  - n2 -- q2 black
  - q10 -- q2 black
  - q2 -- s2 black
  - s6 -- s2 black
  - s2 -- x2 black
  - x2 -- y2 black
  - x2 -- x18 black
  - x18 -- s18 black
  - s18 -- m18 black
  - m18 -- k18 black
  - VCC -- k16 red
  - k16 -- m16 red
  - m16 -- o16 red
  - o16 -- o13 red
  - LO -- w14 green
  - t14 -- s14 green
  - s14 -- s15 green
  - q14 -- q13 green
  - r10 -- s10 orange
  - s10 -- s9 orange
  - w10 -- IF orange
notes:
  - mark w9 yellow
  - text w8 red large bold center: 1+
  - mark x5 yellow
  - text w5 red large bold left: 1-
  - parts
style:
  back: on
```

</details>

- Addresses follow the print on the board (letters are columns, numbers rows from the bottom). J1 is an edge-mount SMA for the antenna or the test signal
- GND is the strips in row 2 (bottom) and row 18 (top), joined in column X at the right edge. C3, C4 and R2 go down to the upper strip
- +5 V goes from the copper along the left edge (row 16) to pin 8 of U1 with a red wire. LO (w15), IF (w9) and GND (y2) are holes for soldering the wires that leave the board
- T1 has the 4-turn link on the left (d10, d7) and the 32-turn secondary on the right (h10, h7). **TC1 is a trimmer capacitor** (L10, L8; the pin spacing is 5 mm, so skip one hole and connect L8 to the blue wire at L7 with a short wire)
- L1 (18 turns on an FT37-61) is between s10 and w10. C6 (47 pF) is right below pin 4 of U1
- The yellow circles are where the Analog Discovery 3 clips on (1+ is IF, 1− is GND). Do not solder there

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/perfboard/10-cw-superhet-2.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
unused: [U2.OSC_E]
title: Fig. 4 IF board (component side, 7×9 cm sideways)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
points:
  IF: 016
  GND: 013
  VCC: 022
  BFO: z24
  AFA: ad15
  AFB: ad20
parts:
  C7: capacitor/ceramic a16 c16 220p
  X1: crystal/hc49 d16 f16 4.9152M
  C8: capacitor/ceramic g16 g13 220p
  X2: crystal/hc49 h16 j16 4.9152M
  C9: capacitor/ceramic k16 k13 220p
  X3: crystal/hc49 l16 n16 4.9152M
  C10: capacitor/ceramic o16 o13 220p
  X4: crystal/hc49 q16 s16 4.9152M
  C11: capacitor/ceramic t16 u16 220p
  L2: inductor/toroid v16 z16 FT37-61 18t
  C12: capacitor/ceramic z15 z13 47p
  U2: dip8 aa19 SA612
  C13: capacitor/ceramic ab14 ac14 10n
  C14: capacitor/ceramic y22 y25 100n
  C15: capacitor/electrolytic w22 w25 10u v=16V
  C16: capacitor/ceramic ac20 ac22 1n
  R3: resistor ac23 z23 1k
  R4: resistor ad22 ad25 100
wires:
  - IF -- a16 orange
  - c16 -- d16 orange
  - f16 -- g16 orange
  - g16 -- h16 orange
  - j16 -- k16 orange
  - k16 -- l16 orange
  - n16 -- o16 orange
  - o16 -- q16 orange
  - s16 -- t16 orange
  - u16 -- v16 orange
  - z16 -- aa16 yellow
  - z16 -- z15 yellow
  - ab16 -- ab14 blue
  - GND -- a13 black
  - a13 -- g13 black
  - g13 -- k13 black
  - k13 -- o13 black
  - o13 -- z13 black
  - z13 -- ab13 black
  - ab13 -- ac13 black
  - ac16 -- ac14 black
  - ac14 -- ac13 black
  - ac13 -- ae13 black
  - ae13 -- ae25 black
  - ae25 -- ad25 black
  - ad25 -- y25 black
  - y25 -- w25 black
  - VCC -- w22 red
  - w22 -- y22 red
  - y22 -- aa22 red
  - aa22 -- aa19 red
  - BFO -- z23 green
  - ac23 -- ac22 green
  - ac22 -- ad22 green
  - ac20 -- ac19 green
  - ad16 -- AFA white
  - ad19 -- AFB white
notes:
  - mark ad15 yellow
  - text ad14 red large bold center: 1+
  - mark ae18 yellow
  - text ae18 red large bold right: 1-
  - text p8 yellow bold center: lower half free (room for an IF amplifier)
  - parts
style:
  back: on
```

</details>

- Row 16 is the signal strip. From the copper along the left edge (IF) come C7, X1–X4, C11 and L2, into pin 1 of U2 (aa16). The parallel 220 pF (C8–C10) go down to the GND strip in row 13
- Tying the 4 crystal cases together with thin wire and soldering them to the GND strip reduces the change when a hand comes near (not drawn in the figure)
- +5 V is the copper along the left edge (row 22), GND is row 13. The upper GND strip (row 25) is reached through column AE at the right edge
- The BFO goes from hole z24 through R3 and C16 to pin 6 of U2. From AFA (ad15) and AFB (ad20), run a twisted pair of wires to the 6-4 breadboard
- Between the 2 boards, connect the IF and GND wires twisted and short (within 5 cm). The LO and BFO come from the Si5351 on separate wires, each with a GND wire alongside
- 5 V is distributed to both boards from the + rail of the 6-4 audio-stage breadboard. Each SA612 draws only 2.4 mA (typical)

## Instrument settings

The signal generator is W1 of the Analog Discovery 3 (AD3) Wavegen. The receiver's gain is 12 dB higher than 6-5, so another stage of 510 Ω + 51 Ω is added
after the chapter's standard attenuator (5.1 kΩ + 51 Ω, −40 dB). With W1 at 20 mV<sub>p</sub>, about 16.5 µV<sub>p</sub> open-circuit goes into J1 (source resistance about 47 Ω).

| Item | Setting |
| --- | --- |
| Wavegen W1 | Sine, 7.030000 MHz, amplitude 20 mV, offset 0 V. Into J1 through the 2-stage attenuator |
| Si5351 | CLK0 = 2.114486 MHz, CLK1 = 4.916214 MHz |
| Scope CH1 | audio output of 6-4 (1+), GND (1−). 100 mV/div, 500 µs/div |
| Spectrum (when looking at the front end alone) | CH1 to the IF hole in Fig. 3. Center 4.9155 MHz, span 20 kHz, vertical axis dBm |

The AD3 is not drawn as a box in the board figure of Fig. 3 because it is a connection clipped on only when measuring (shown by the yellow circles). W1 goes into J1 through an SMA cable.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/scope/10-cw-superhet.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 6 Audio output, W1 at 7.030000 MHz
time: 500us/div
trigger: ch1 rising 0V
ch1: sine 700Hz 180mV
cursors: [0, 1.4286ms]
measure: [freq, vpp]
```

</details>

Fig. 6 is with W1 at 7.030000 MHz, the local oscillator at 2.114486 MHz and the BFO at 4.916214 MHz.

**Check one board at a time.** When it does not work, narrow the cause down to one board in this order.

1. **Audio stage alone**: check with the procedure of 6-4 that 700 Hz comes out (with R1–R3 plugged in)
2. **IF board alone**: pull R1–R3 out of 6-4 and connect AFA and AFB. Set W1 to 4.915514 MHz and feed it through one attenuator stage (−40 dB) into the IF copper.
   Output the BFO and you hear 700 Hz. Move W1 in 100 Hz steps, find the middle of the loud range (about 460 Hz wide), and note that frequency as f<sub>0</sub>.
   Rewrite the BFO to f<sub>0</sub> + 700 Hz. In this check the source is 50 Ω and mismatched, so the passband ripples (enough to find its position)
3. **Front-end board alone**: fit a temporary 240 Ω between the IF hole and GND, and set W1 to 7.030 MHz, 200 mV, through one attenuator stage.
   On the AD3 Spectrum a 4.9155 MHz line stands up at the IF hole (about 14 mV<sub>p</sub>; estimate). Turn TC1 to where the line is highest
4. **Connect everything**: remove the 240 Ω, use the settings in the table and listen to 700 Hz

The AD3 reference and the Si5351 crystal each have an error of a few tens of ppm. 30 ppm at 7 MHz is 210 Hz, close to half the passband width.
If no tone comes out at first, search by moving W1 within ±500 Hz.

## Values to check

Calculated values and estimates. **Not built on hardware (not measured).**

| Measure | Expected value |
| --- | --- |
| audio output (W1 = 7.030000 MHz) | a 700 Hz sine wave, about 0.18 V<sub>p</sub> (0.36 Vpp). The gain estimate has a spread of ±6 dB |
| raise W1 by 100 Hz (7.030100 MHz) | the tone **drops** to 600 Hz (because the BFO is above) |
| range where the tone is loud | W1 = 7.029768–7.030232 MHz (464 Hz wide). Pitch 932–468 Hz |
| **opposite sideband** (W1 = 7.031400 MHz) | the same 700 Hz tone but **67 dB weaker** (buried in noise; raising W1 by 40 dB gives only 8 mV<sub>p</sub>) |
| the same in 6-5 (700 Hz above and below the local oscillator) | the same size in 2 places. This difference is what this exercise achieves |
| image (W1 = 2.801 MHz) | 700 Hz comes out, but 21 dB weaker than at 7.030 MHz |
| change the BFO to f<sub>0</sub> − 700 Hz | the direction of the pitch reverses and the opposite-sideband suppression falls to 56 dB |
| supply current (2 boards) | about 5 mA (SA612 2.4 mA × 2; typical) |

- 0.18 V<sub>p</sub> is calculated as 16.5 µV × 2.45 (step-up of the tuned circuit) × 4365 (72.8 dB)
- 67 dB is the value with no leakage. If the input and output couple on the board, it gets shallower. If it is shallower than 50 dB, move the 2 boards apart and re-twist the IF wires
- When measuring the opposite sideband W1 is raised, so take the headphones off for the wanted side

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| U1, U2 | SA612A (DIP8) | 1st and 2nd mixers. NE602 and NE612 are the same |
| T1 | 4 turns : 32 turns on a T37-2 | same as 6-3. φ0.3 mm UEW |
| C1, TC1 | 100 pF (marked 101, C0G), trimmer 50 pF | same as 6-3 |
| L1, L2 | 18 µH — 18 turns on an FT37-61 | L network. φ0.3 mm UEW |
| C6, C12 | 47 pF (marked 470, C0G) | L network. Right next to the SA612 pins |
| X1–X4 | crystal unit 4.9152 MHz (HC-49/S) | the 4 measured and chosen in 6-9 |
| C7–C11 | 220 pF (marked 221, C0G) | the 5 of 6-9 |
| C2, C13 | 10 nF (marked 103) | IN_B to GND |
| C5, C16 | 1 nF (marked 102) | local oscillator and BFO coupling |
| R1, R3 / R2, R4 | 1 kΩ / 100 Ω | bring the local oscillator and BFO down to about 0.3 Vpp |
| C3, C14 / C4, C15 | 100 nF (marked 104) / 10 µF 16 V | supply decoupling |
| J1 | edge-mount SMA (female) | antenna and test input |
| boards | perfboards 5×7 cm and 7×9 cm | 1.6 mm thick FR-4 |
| test attenuator | 5.1 kΩ, 510 Ω, 51 Ω × 2, 240 Ω | built off the board. The 240 Ω is the temporary load of step 3 |
| power supply | 5 V | the default supply |

The Si5351 module and Pico 2 are those of 6-5, and the LM386 audio stage that of 6-4. The local oscillator is a square wave, but the part leaking to the antenna is kept small by the tuned circuit and the SA612's balance.
As long as no long wires leave the boards, it stays within the very-low-power range.

## Verification with LTspice

This exercise was **checked by arithmetic (Python)**. The numbers set by the circuit come from combining the crystal model of 6-9 and the tuned-circuit equations of 6-3, so they were calculated by calling the scripts of those exercises
(`sim/10-superhet.py`; `python3 -I 10-superhet.py`). There is no SPICE model of the inside of the mixer (SA612), so the datasheet typical value was used for the conversion gain.

<details><summary>Results table</summary>

| What is checked | Value in the text | Arithmetic | Verdict |
| --- | --- | --- | --- |
| filter and matching: loss, width, center | 4.5 dB (4.8 dB with Q 80), 464 Hz, 4.915514 MHz | 4.47 dB (4.78 dB), 464 Hz, 4.915514 MHz | Agrees (same as 6-9) |
| opposite sideband (BFO above / below), with matching | −67 dB / −56 dB | −67.0 dB / −56.4 dB | Agrees |
| local oscillator (7.000, 7.030, 7.200 MHz) | 2.084486, 2.114486, 2.284486 MHz | the same | Agrees |
| image (low side / high side) and tuned-circuit attenuation | 2.801 MHz −21.2 dB / 16.861 MHz −20.4 dB | the same | Agrees |
| tuned circuit: width and Q | 1.32 MHz and 5.4 of 6-3 | 1.32 MHz, 5.4 | Agrees (same as 6-3) |
| Si5351: a, b of CLK0 and CLK1 | 25 + 391991/1048575, 29 + 521440/1048575 | actual outputs 2114486.01 Hz, 4916214.07 Hz | Agrees |
| total gain | about 72.8 dB | 72.8 dB | Agrees (each stage is an estimate) |

</details>

Not checked: the SA612's conversion gain and balance, leakage on the boards, the constants of real crystals, and leakage between the two Si5351 outputs. All are things to measure on hardware.

## Sources

Original work. The SA612A input and output resistance of 1.5 kΩ, the typical conversion gain of 17 dB and how to feed an external local oscillator are from NXP's SA612A datasheet and application note AN1983;
the Si5351 PLL and divider rules are from the [Skyworks Si5351 datasheet](https://www.skyworksinc.com/-/media/Skyworks/SL/documents/public/data-sheets/Si5351-B.pdf) and
[AN619 (register tables)](https://www.skyworksinc.com/-/media/Skyworks/SL/documents/public/application-notes/AN619.pdf).
The filter and matching values are from [6-9](09-crystal-ladder-filter.md), the tuned circuit from [6-3](03-input-tuning.md), and the audio stage from [6-4](04-audio-lm386.md).

See also: [Superheterodyne receiver (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/スーパーヘテロダイン受信機),
[Beat frequency oscillator (Wikipedia)](https://en.wikipedia.org/wiki/Beat_frequency_oscillator),
[Crystal filter (Wikipedia)](https://en.wikipedia.org/wiki/Crystal_filter)
