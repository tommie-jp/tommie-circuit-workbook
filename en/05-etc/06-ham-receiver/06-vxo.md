---
book: etc
chapter: 6
id: 6-6
title: Replacing the local oscillator with a crystal VXO — pulling a 7.030 MHz crystal a few kHz without a microcontroller
tier: 300
source: 自作
board: PF
ja: bed0c494448f575ce1bcaa5368a13d0886d8958b
---

# 6-6 Replacing the local oscillator with a crystal VXO — pulling a 7.030 MHz crystal a few kHz without a microcontroller

The [direct-conversion receiver of 6-5](05-direct-conversion.md) made its local oscillator (LO) with an Si5351 module and a
Raspberry Pi Pico 2. Here those two are removed, and the local oscillator is made with **the oscillator transistor inside the SA612 and one 7.030 MHz crystal**.
Adding a coil and a polyvaricon in series with the crystal lets you move the oscillation frequency by just a few kHz. This circuit is called a
**VXO (Variable Crystal Oscillator)**. It adds 5 parts and needs no program.

- What you gain: a receiver with no microcontroller and no program. It receives from the moment power is applied, and there is no noise from a microcontroller clock
- What you lose: the receiving range. The Si5351 could go anywhere in 7.000–7.200 MHz, but the VXO moves only **about 5 kHz just below the marking on the crystal**
- Crystal oscillation itself is covered in [01-circuits 3-5 crystal oscillator](../../01-circuits/03-oscillators/05-crystal-oscillator.md),
  the Colpitts form in [01-circuits 3-10 Colpitts oscillator](../../01-circuits/03-oscillators/10-colpitts.md),
  and how to measure a crystal's equivalent circuit in [03-nanovna 4-6 crystal](../../03-nanovna/04-components/06-crystal.md)

The circuit only receives, so no license is needed. The local oscillator leaks slightly to the antenna terminal, but the SA612 oscillation is under 1 mW
and goes out backwards through the mixer and tuned circuit, so it stays within the very-low-power range (estimate; the size of the leak has not been measured).

## How the crystal is pulled

A crystal can be represented by a series L<sub>m</sub>, C<sub>m</sub>, R<sub>s</sub> (the branch for the mechanical vibration) with C<sub>0</sub> (the capacitance between the electrodes) in parallel.
This exercise takes the following values as typical of a 7 MHz HC-49/U. **They are not measured values** (estimates; to measure them, use the method of 03-nanovna 4-6).

| Constant | Assumed value | Meaning |
| --- | --- | --- |
| C<sub>m</sub> | 20 fF | sets how far it can be pulled. The low-profile HC-49/S is smaller, 10–15 fF |
| C<sub>0</sub> | 5 pF | capacitance of the electrodes and case |
| R<sub>s</sub> | 20 Ω | loss. The datasheet maximum is 100 Ω |
| marking | 7.030 MHz (with a load capacitance of 20 pF) | the load capacitance differs by product (18–32 pF) |
| series resonance f<sub>s</sub> | 7,027,189 Hz | calculated from the 4 above. L<sub>m</sub> = 25.65 mH, Q = 57,000 |

Connecting a capacitance C<sub>L</sub> in series with the crystal moves the oscillation frequency up from f<sub>s</sub>.

f = f<sub>s</sub> × (1 + C<sub>m</sub> ÷ (2 × (C<sub>0</sub> + C<sub>L</sub>)))

- **The smaller the series capacitance, the higher** it moves. But however large C<sub>L</sub> is made, it cannot go below f<sub>s</sub>
- **Adding a coil in series lets it go lower**. The coil's reactance ωL (ω (omega) = 2πf) cancels the capacitor's 1/(ωC<sub>L</sub>),
  and when the remainder turns inductive, C<sub>L</sub> in the equation acts as a **negative capacitance**. The effective capacitance is C<sub>Leff</sub> = 1 ÷ (ω × (1/(ωC<sub>L</sub>) − ωL))
- The closer C<sub>0</sub> + C<sub>Leff</sub> comes to 0, the more it moves. At the same time, **small changes in the coil and capacitance move the frequency a lot**

The C<sub>L</sub> of this circuit is VC1 (plus 10 pF of stray capacitance, estimate) in series with the Colpitts C<sub>A</sub> and C<sub>B</sub> (two 100 pF in series, 50 pF).
Oscillation frequency for different L1 (arithmetic and LTspice; "Verification with LTspice" below):

| L1 | VC1 = 10 pF | VC1 = 260 pF | Range | Shift when L1 rises 1 % (260 pF) |
| --- | --- | --- | --- | --- |
| none | 7.03083 MHz | 7.02868 MHz | 2.2 kHz | — |
| 22 µH | 7.02887 MHz | 7.02570 MHz | 3.2 kHz | −37 Hz |
| **47 µH** | **7.02549 MHz** | **7.01999 MHz** | **5.5 kHz** | **−147 Hz** |
| 68 µH | 7.02082 MHz | 7.01059 MHz | 10.2 kHz | −442 Hz |

**Use 47 µH.** It gives a range of 5.5 kHz, and a 1 % change in the coil moves it only about 150 Hz.
68 µH doubles the range, but temperature changes of the coil and a hand coming near have 3 times the effect, and the pitch of the CW tone (700 Hz) wanders.
Add more and the crystal can no longer set the frequency; it becomes just an LC oscillator circuit set by the coil and capacitance. **Not being greedy about range is the VXO way.**

**The range you can hear is 7.0200–7.0255 MHz.** Of the 7.000–7.030 MHz where CW mostly appears on the Japanese 7 MHz band, you get only 5.5 kHz.
A signal 700 Hz from the local oscillator becomes a 700 Hz tone, so in terms of signals it is 7.0193–7.0262 MHz. To change the range, change the crystal
(with a 7.010 MHz crystal the same circuit covers around 7.000–7.0055 MHz). **The frequency of the crystal you can get decides the receiving range.**
If the crystal's C<sub>m</sub> is 10 fF the range is 2.8 kHz, if 25 fF it is 6.9 kHz — it varies a lot between products too (calculated values).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/circuit/06-vxo-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 7 MHz direct-conversion receiver with a crystal VXO
parts:
  J1: sma 2,9.5 mirror
  GJ1: ground 2,12.5
  T1: transformer 5,10.25
  GT1: ground 4,12.5
  C1: capacitor 7.5,9.5 7.5,11.5 100p
  TC1: capacitor-var 10.5,9.5 10.5,11.5 50p l=$\mathrm{TC}_1$
  C2: capacitor 12,11.5 12,13.5 10n
  GC2: ground 12,13.5
  U1: ic 18,10 SA612
  GU1: ground 18,13
  VCC: vcc 18,6 5V
  C12: capacitor 16,6 16,8 100n
  GC12: ground 16,8
  C13: ecap 13.5,6 13.5,8 10u
  GC13: ground 13.5,8
  CA: capacitor 14,16 14,18 100p l=$\mathrm{C_A}$
  CB: capacitor 14,18 14,20 100p l=$\mathrm{C_B}$
  GCB: ground 14,20
  X1: crystal 12,16 10,16 7.03M
  L1: inductor 9,16 7,16 47u
  VC1: capacitor-var 6,16 6,18 260p l=$\mathrm{VC}_1$
  GVC: ground 6,18
  C5: capacitor 21,8.5 21,11.5 47n
  C3: capacitor 22,8.5 24,8.5 10n
  C4: capacitor 22,11.5 24,11.5 10n
  U2: ic 28,10 LM386
  GU2: ground 28,13
  VCC: vcc 27.5,2 5V
  C10: ecap 30,2 30,4 100u
  GC10: ground 30,4
  C11: capacitor 33,2 33,4 100n
  GC11: ground 33,4
  C6: ecap 28,6.5 30,6.5 10u
  C7: ecap 30,12.5 30,14.5 10u
  GC7: ground 30,14.5
  R1: resistor 32,10 32,12 10
  C9: capacitor 32,12 32,14 47n
  GC9: ground 32,14
  C8: ecap 33,10 35,10 220u
  J2: earphone 36.5,10 36.5,12 l=$\mathrm{J}_2$
  GJ2: ground 36.5,12
wires:
  - J1.1 -- 3,9.5 -| T1.A1
  - J1.2 -- 2,12.5
  - T1.A2 -| 4,12.5
  - T1.B1 |- 7.5,9.5
  - 7.5,9.5 -- 10.5,9.5
  - 10.5,9.5 -| U1.IN_A
  - T1.B2 |- 7.5,11.5
  - 7.5,11.5 -- 10.5,11.5
  - 10.5,11.5 -- 12,11.5
  - 12,11.5 |- U1.IN_B
  - U1.VCC |- 18,6
  - 13.5,6 -- 16,6
  - 16,6 -- 18,6
  - U1.GND |- 18,13
  - U1.OSC_B -| 14,16
  - U1.OSC_E -| 16,18
  - 16,18 -- 14,18
  - 14,16 -- 12,16
  - 10,16 -- 9,16
  - 7,16 -- 6,16
  - U1.OUT_A -| 20,8.5
  - 20,8.5 -- 21,8.5
  - 21,8.5 -- 22,8.5
  - U1.OUT_B -| 20,11.5
  - 20,11.5 -- 21,11.5
  - 21,11.5 -- 22,11.5
  - 24,8.5 -- 25,8.5 |- U2.+INPUT
  - 24,11.5 -- 25,11.5 |- U2.-INPUT
  - U2.VS |- 27.5,2
  - 27.5,2 -- 30,2
  - 30,2 -- 33,2
  - U2.GAIN1 |- 28,6.5
  - U2.GAIN8 |- 28.5,7.5
  - 28.5,7.5 -- 30,7.5 -- 30,6.5
  - U2.GND |- 28,13
  - U2.BYPASS |- 30,12.5
  - U2.VOUT -| 32,10
  - 32,10 -- 33,10
  - 35,10 -- 36.5,10
notes:
  - text 3.2,8 small left: "T1 is a T37-2, link 4t, secondary 32t"
  - text 7,18.6 small left: "L1 is 29t on an FT37-61"
  - box 4.6,15 16.8,20.8 blue
  - text 4.9,20.3 small blue left: "VXO (the 5 parts added here)"
style:
  pitch: 1.2
```

</details>

- **VXO (blue frame)**: putting C<sub>A</sub> between pin 6 (OSC_B, base of the oscillator transistor) and pin 7 (OSC_E, emitter) of the SA612, and C<sub>B</sub> between pin 7 and GND,
  makes a Colpitts oscillator circuit. Where the Colpitts of 3-10 has a coil, a **series string of crystal X1, L1 and VC1** is inserted.
  It oscillates at the frequency where the reactance of this branch exactly cancels the 50 pF series combination of C<sub>A</sub> and C<sub>B</sub>
- **VC1** is a single-gang 260 pF polyvaricon for medium-wave radios. One side connects to GND, so bringing a hand near the knob hardly moves the frequency.
  The 3.6 kHz from 7.0255 MHz down to 7.0219 MHz is covered between 10 and 50 pF (bunched at the start of the rotation). For fine tuning,
  fit a large dial to the knob
- **L1** is 29 turns of φ0.3 mm UEW (polyurethane copper wire) on an FT37-61 (ferrite toroidal core) (about 46 µH; core tolerance ±25 %).
  A 47 µH axial inductor has its self-resonance around 10 MHz and looks much larger at 7 MHz, so it is not used
  (core materials are in [03-nanovna 4-14](../../03-nanovna/04-components/14-toroid-materials.md)).
  **Set the range by the number of turns**: if the range is too low, or oscillation is unstable with VC1 fully meshed, unwind 2–3 turns
- **Connect the cold side of T1's secondary not to GND but to pin 2 (IN_B)**, and take IN_B to GND through C2.
  Pins 1 and 2 carry a bias voltage from inside the IC, so tying them straight to GND through the coil would pull the bias down.
  The tuned circuit itself is the same as in [6-3](03-input-tuning.md) (loaded Q 5.4, width 1.32 MHz)
- **The audio stage** is the same as in [6-4](04-audio-lm386.md). The coupling C3 and C4 are 10 nF and C5 across the differential pair is 47 nF; the passband is 214 Hz–1.70 kHz, 43.55 dB at 700 Hz
- The crystal oscillator of 3-5 (CMOS inverter) puts load capacitors on both sides of the crystal and oscillates at the marked frequency, with nothing to adjust.
  Here a coil and a variable capacitor are put in series on one side of the crystal, to pull it off the marking on purpose

**Parts that change from the 6-5 board** (written by function rather than by the 6-5 part numbers):

| 6-5 | This exercise | Reason |
| --- | --- | --- |
| Si5351 module and Pico 2, breadboard | remove | the local oscillator is made inside the SA612 |
| 1 kΩ + 100 Ω that bring the local oscillator down to 0.3 Vpp, and the 1 nF to OSC_B | remove | no external local oscillator goes in |
| — | add X1 (7.030 MHz), L1, VC1, C<sub>A</sub>, C<sub>B</sub> | the 5 parts of the VXO |
| OSC_E connected to nothing | to the midpoint of C<sub>A</sub> and C<sub>B</sub> | Colpitts feedback |
| around the tuned circuit, SA612 and LM386 | unchanged | — |

## Wiring diagram

The board is a 7×9 cm used sideways (31 columns × 26 rows, 1.6 mm FR-4, pads along the left and right edges). On a 5×7 cm the SA612, the LM386, the two toroids and the crystal
would not fit without more wire crossings, so the next standard size was used. 7 MHz is within the perfboard range (10 MHz or below, short wiring).
Addresses follow the print on the board: letters are columns (A–AE from the left), numbers are rows (1–26 from the bottom). Below it is the solder side (mirrored left to right).

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/perfboard/06-vxo.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
unused: [J3.D+, J3.D-]
title: Fig. 2 On a perfboard (yellow circles for AD3)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
parts:
  J1: sma/female-edge a13 014 012
  T1: transformer/toroid g13 g10 k13 k10 T37-2 4t:32t
  C1: capacitor/ceramic m13 m10 100p
  TC1: capacitor/trimmer o13 o11 50p
  C2: capacitor/ceramic q10 q7 10n
  U1: dip8 r16 SA612
  C12: capacitor/ceramic n17 n20 100n
  C13: capacitor/electrolytic l17 l19 10u v=16V
  CA: capacitor/ceramic t18 s18 100p
  CB: capacitor/ceramic r18 p18 100p
  X1: crystal/hc49 u18 u20 7.03M
  L1: inductor/toroid v22 y22 FT37-61 29t
  VC1:
    type: device
    at: y30
    label: VC1 var cap
    pins: [A, E]
  C5: capacitor/ceramic v15 v12 47n
  C3: capacitor/ceramic v11 w11 10n
  C4: capacitor/ceramic w15 w13 10n
  U2: dip8 y16 LM386
  C6: capacitor/electrolytic x13 x16 10u v=16V
  C7: capacitor/electrolytic z17 z19 10u v=16V
  R1: resistor ac16 ac13 10
  C9: capacitor/ceramic ac12 ac11 47n
  C8: capacitor/electrolytic ad16 ad14 220u v=16V
  J2: sip4 aa8 AE-PHONE-JACK-DIP blue
  C10: capacitor/electrolytic v6 v7 100u v=16V
  C11: capacitor/ceramic x6 x7 100n
  J3: usb-c/female b5 c5 d5 e5
wires:
  - e5 -- e6 red
  - e6 -- e16 red
  - e16 -- l16 red
  - l16 -- n16 red
  - n16 -- r16 red
  - l16 -- l17 red
  - n16 -- n17 red
  - e6 -- v6 red
  - v6 -- x6 red
  - x6 -- ae6 red
  - ae6 -- ae17 red
  - ae17 -- aa17 red
  - aa17 -- aa16 red
  - b5 -- b6 black
  - b6 -- b7 black
  - a7 -- b7 black
  - b7 -- g7 black
  - g7 -- q7 black
  - q7 -- t7 black
  - t7 -- v7 black
  - v7 -- x7 black
  - x7 -- z7 black
  - z7 -- ab7 black
  - ab7 -- ac7 black
  - 012 -- a12 black
  - a12 -- a7 black
  - 014 -- a14 black
  - a14 -- a24 black
  - a24 -- l24 black
  - l24 -- n24 black
  - n24 -- p24 black
  - p24 -- z24 black
  - g10 -- g7 black
  - t13 -- t7 black
  - l19 -- l24 black
  - n20 -- n24 black
  - p18 -- p24 black
  - z19 -- z24 black
  - ab8 -- ab7 black
  - ac8 -- ac7 black
  - ab13 -- ab10 black
  - ab10 -- z10 black
  - z10 -- z7 black
  - ac11 -- ac10 black
  - ac10 -- ab10 black
  - a13 -- g13 white
  - k13 -- m13 yellow
  - m13 -- o13 yellow
  - o13 -- r13 yellow
  - k10 -- m10 green
  - m10 -- o10 green
  - o10 -- q10 green
  - o11 -- o10 green
  - q10 -- s10 green
  - s10 -- s13 green
  - t16 -- t18 orange
  - t18 -- u18 orange
  - s16 -- s18 blue
  - s18 -- r18 blue
  - u20 -- u22 orange
  - u22 -- v22 orange
  - VC1.A -- y22 orange
  - VC1.E -- z24 black
  - u13 -- u11 white
  - u11 -- v11 white
  - v12 -- v11 white
  - w11 -- aa11 white
  - aa11 -- aa13 white
  - u16 -- v16 yellow
  - v16 -- v15 yellow
  - v15 -- w15 yellow
  - w13 -- w12 yellow
  - w12 -- z12 yellow
  - z12 -- z13 yellow
  - y13 -- x13 blue
  - y16 -- x16 blue
  - z16 -- z17 white
  - ab16 -- ac16 orange
  - ac16 -- ad16 orange
  - ac13 -- ac12 white
  - ad14 -- ad9 orange
  - ad9 -- ad8 orange
  - ad9 -- aa9 orange
  - aa9 -- aa8 orange
notes:
  - mark ad12 yellow
  - text ae12 red large bold right: 1+
  - mark i7 yellow
  - text i8 red large bold center: GND
style:
  back: on
```

</details>

- **Power**: from VBUS of the USB-C (J3) at e5, up column E to row 16, then right along row 16 to pin 8 of U1 (r16) (red).
  For U2 it runs along row 6 to the right edge, up column AE, and in from row 17 to pin 6 (aa16)
- **GND**: row 7 from end to end (black). A GND strip also runs along row 24 at the top, joined to row 7 through the metal body of J1 (012 and 014 are one piece of metal).
  The VXO's C<sub>B</sub> and VC1, U1's bypass capacitors (C12, C13) and U2's C7 are taken down to row 24
- **Tuned circuit**: T1 is in columns G–K. The link (4 turns) is g13 and g10, the secondary (32 turns) k13 and k10. The hot side runs along row 13 (yellow) to pin 1 of U1,
  the cold side round row 10 (green) to pin 2. TC1 is a trimmer (O13, O11; the pin spacing is 5 mm, so skip one hole and connect O11 to the green wire at O10 with a short wire)
- **VXO**: from pin 6 of U1 (t16) to C<sub>A</sub> at t18, then X1 in the next column (u18–u20) and L1 (v22–y22), laid out upward (orange). Pin 7 (s16) goes at s18 to C<sub>A</sub> and C<sub>B</sub> (blue).
  **Keep the wire from X1 to L1 short.** Here 1 pF of stray capacitance moves it 200 Hz (the VC1-unmeshed end; calculated value)
- **Mount VC1 on the panel and connect it to the board with 2 wires**. A (fixed vanes) to the end of L1 at y22, E (rotating vanes and shaft) to GND at z24. Keep the wires within 5 cm
- **J2** is the 3.5 mm jack breakout kit. Its pins are in row 8, with the mouth of the jack facing the bottom edge of the board.
  L and R are tied together by a wire in row 9 (it sounds in both ears of stereo headphones). The two GND pins drop to row 7 just below,
  and the GND of U2's pin 4 (ab13) reaches row 7 round row 10 and column Z (not crossing the tied wire).
  The kit's board sits up on its pin headers, so the power and GND wires pass under it
- **There are 3 crossings**: e7, where VBUS crosses the GND of row 7; e13, where the antenna wire crosses VBUS; and y24, where the wire from VC1's A crosses the GND of row 24.
  All are bridged with insulated wire
- When it does not work, look at it in 3 parts: ① does touching J2 with a finger (or feeding a 700 Hz from AD3 W1 into U2's input) make sound (audio stage);
  ② bringing another receiver or a tinySA near the board, is the local oscillator seen around 7.02 MHz (VXO); ③ is the AD3 signal below heard (tuning and mixer)

## Instrument settings

The Analog Discovery 3 (AD3) Wavegen can output a sine in the 7 MHz range, so it stands in for a weak radio signal.
The perfboard figure (Fig. 2) does not draw the AD3 as a box, but shows the holes to clip onto as yellow circles. The hookup is in the next figure.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/circuit/06-vxo-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 Test hookup, AD3 W1 via attenuator to antenna input
parts:
  AD:
    type: device
    at: 2,4
    label: AD3
    pins: [W1, GND, 1+, 1-]
    turn: mirror
  R2: resistor 6,3 8,3 5.1k
  R3: resistor 9,3 9,5 51
  G1: ground 9,6
  RX:
    type: device
    at: 13,4
    label: RX
    pins: [J1, GND, J2]
wires:
  - AD.W1 -| 6,3
  - 8,3 -- 9,3
  - 9,3 -| RX.J1
  - 9,5 -- 9,6
  - AD.GND -| 5,5.5
  - 5,5.5 -- 9,5.5
  - RX.GND -| 10.5,5.5
  - 10.5,5.5 -- 9,5.5
  - AD.1+ -| 4.5,7
  - 4.5,7 -- 11.5,7
  - 11.5,7 |- RX.J2
  - AD.1- -| 5,5.5
style:
  pitch: 1.2
```

</details>

- The RX box is the receiver of Fig. 1 (J1 is the antenna terminal, J2 the headphone output)
- R2 (5.1 kΩ) and R3 (51 Ω) are off the board, wired in the air at the end of the SMA cable. They bring the W1 amplitude down to about 1/100 (−40 dB), with an output resistance of about 50 Ω
- 1+ goes to the J2 output (yellow circle ad12 in Fig. 2), 1− and GND to the board's GND (i7). The headphones can stay plugged in
- **Do not put a probe on OSC_B (pin 6) or the crystal.** The probe's 10 pF or so goes straight into the circuit and moves the frequency.
  Read the local oscillator frequency as **the W1 frequency at which the tone goes to zero**, as in the procedure below

| Item | Setting | Reason |
| --- | --- | --- |
| Supplies | not used | power is 5 V from the USB-C |
| Wavegen W1 | sine, 7.0230 MHz, amplitude 10 mV | about 100 µV<sub>p</sub> open-circuit after the attenuator (−76 dBm into 50 Ω). A signal like a strong station |
| Scope CH1 | 100 mV/div, 500 µs/div, trigger on CH1 rising at 0 V | 3.5 periods of the 700 Hz tone fit on screen |
| measurements | frequency and Vpp | pitch and loudness of the tone |

1. Turn VC1 slowly. The difference between W1's 7.0230 MHz and the local oscillator becomes a tone, which gets lower as the local oscillator approaches. **Where the tone disappears (zero beat)**, the local oscillator is at 7.0230 MHz
2. Turn a little from there to get 700 Hz (the local oscillator is at 7.0223 MHz or 7.0237 MHz; either side gives the same tone)
3. Mesh VC1 fully (260 pF) and lower the W1 frequency to find the zero beat. This is the bottom end of the local oscillator (7.0200 MHz by calculation). Do the same at the fully unmeshed end
4. Turn T1's trimmer TC1 to where the tone is loudest (the width is 1.3 MHz, so the peak is gentle)

The frequency error of the AD3 goes straight into the reading (70 Hz at 10 ppm). For just listening to CW it does not matter.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/scope/06-vxo.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 J2 output — tone with W1 700 Hz above the LO
time: 500us/div
trigger: ch1 rising 0V
ch1: sine 700Hz 0.26V
cursors: [0, 1.4286ms]
measure: [vpp, freq]
```

</details>

The amplitude of 0.26 V<sub>p</sub> is an estimate: the voltage at the antenna terminal loaded with 50 Ω, 49.5 µV<sub>p</sub> × the tuned circuit's 4.9 times (6-3) × the SA612 conversion gain of 17 dB (typical) × the audio stage's 43.55 dB (6-4).
The SA612 gain moves by a few dB with the part and the supply.

## Values to check

Calculated values. **Not built on hardware (not measured).** The crystal constants are typical estimates, so expect the frequencies to be off by a few hundred Hz to 1 kHz.

| Measure | Expected value |
| --- | --- |
| top end of the local oscillator (VC1 fully unmeshed, 10 pF) | 7.0255 MHz |
| bottom end of the local oscillator (VC1 fully meshed, 260 pF) | 7.0200 MHz |
| range | 5.5 kHz (2.8–6.9 kHz if the crystal's C<sub>m</sub> is 10–25 fF) |
| VC1 = 50 pF, 100 pF | 7.0219 MHz, 7.0208 MHz |
| J2 with W1 700 Hz above the local oscillator, amplitude 10 mV | 700 Hz, 0.52 Vpp (estimate) |
| L1 with 2 turns unwound (27 turns, about 40 µH) | the bottom end rises by about 2 kHz (7.0219 MHz) and the range shrinks to about 4.6 kHz |
| bring a hand near the coil | the pitch changes. A few tens of Hz is normal; if it moves a few hundred Hz, L1 is too large |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/graph/06-vxo.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 VC1 vs frequency (offset from 7.030 MHz marking)
x: VC1 capacitance pF 0..260
y: Offset from marking kHz -11..1
lines:
  No L1 kHz:
    - 10 0.831
    - 20 0.146
    - 50 -0.635
    - 100 -1.027
    - 150 -1.182
    - 200 -1.264
    - 260 -1.323
  L1=22µH kHz:
    - 10 -1.135
    - 20 -2.115
    - 50 -3.263
    - 100 -3.852
    - 150 -4.086
    - 200 -4.212
    - 260 -4.302
  L1=47µH kHz:
    - 10 -4.512
    - 20 -6.132
    - 50 -8.121
    - 100 -9.184
    - 150 -9.613
    - 200 -9.845
    - 260 -10.013
notes:
  - mark 50
  - mark 260
  - level -2.811kHz
```

</details>

- All 3 lines flatten toward the right. At the large-VC1 end, the series 50 pF (C<sub>A</sub>, C<sub>B</sub>) dominates and the capacitance hardly changes
- The vertical axis is the offset from the 7.030 MHz marking. The red horizontal dashed line is the crystal's series resonance f<sub>s</sub> (−2.81 kHz). The 47 µH line runs from −4.5 kHz (7.0255 MHz) to −10.0 kHz (7.0200 MHz)
- Adding L1 moves the line **down as a whole** and makes it steeper. Lying below the series resonance f<sub>s</sub> (2.81 kHz below the marking) is what the coil pulls down
- The 47 µH line moves 3.6 kHz from 10 pF to 50 pF and only 1.9 kHz over the remaining 210 pF
- For a few minutes after power-on the frequency drifts slowly (temperature of the crystal and ferrite). Tune after the drift stops

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| U1 | SA612A (DIP8) | NE612 and NE602 are the same |
| U2 | LM386N-1 | same as 6-4 |
| X1 | crystal 7.030 MHz, HC-49/U | choose the tall HC-49/U (the HC-49/S pulls less). The marked frequency decides the receiving range |
| L1 | 29 turns of φ0.3 mm UEW on an FT37-61 (about 46 µH) | set the range by the number of turns |
| VC1 | polyvaricon, single gang 260 pF | the kind for medium-wave radios. Mounted on the panel |
| C<sub>A</sub>, C<sub>B</sub> | 100 pF (101), C0G | the two Colpitts capacitors. C0G (CH), which does not move with temperature |
| T1 | φ0.3 mm UEW on a T37-2, link 4 turns, secondary 32 turns | same as 6-3 |
| C1, TC1 | 100 pF (101, C0G), trimmer 50 pF | same as 6-3 |
| C2, C3, C4 | 10 nF (103) | IN_B bypass and audio coupling |
| C5, C9 | 47 nF (473) | audio low-pass filter and output oscillation suppression |
| C6, C7, C13 | 10 µF electrolytic | gain of 200, BYPASS, U1 supply |
| C8, C10 | 220 µF, 100 µF electrolytic | output coupling, U2 supply |
| C11, C12 | 100 nF (104) | supply bypass capacitors |
| R1 | 10 Ω | output oscillation suppression |
| J1, J2, J3 | edge-mount SMA, 3.5 mm jack breakout kit, USB-C breakout board | antenna, headphones (32 Ω), 5 V power |
| R2, R3 | 5.1 kΩ, 51 Ω | test attenuator (off the board) |

## Verification with LTspice

The decks are `sim/06-vxo-ac.cir` (oscillation frequency) and `sim/06-vxo-tran.cir` (start-up of oscillation); the arithmetic is `sim/06-vxo.py`.

<details><summary>Results table</summary>

| What is checked | Value in the text | LTspice / arithmetic | Verdict |
| --- | --- | --- | --- |
| f<sub>s</sub>, L<sub>m</sub>, Q | 7,027,189 Hz, 25.65 mH, 57,000 | 7,027,189.1 Hz, 25.6476 mH, 56,621 (arithmetic) | Agrees |
| top and bottom ends with L1 = 47 µH | 7.0255 MHz, 7.0200 MHz | 7,025,488 Hz, 7,019,987 Hz (AC analysis), 7,025,489 Hz, 7,019,988 Hz (arithmetic) | Agrees |
| range with no L1 and with 22 µH | 2.2 kHz, 3.2 kHz | 2,153 Hz, 3,166 Hz (AC analysis) | Agrees |
| range with L1 = 68 µH, sensitivity to 1 % of L1 | 10.2 kHz, −442 Hz; −147 Hz for 47 µH | 10,232 Hz, −442 Hz, −147 Hz (arithmetic) | Agrees (arithmetic only) |
| L1 at 27 turns (40.1 µH) | bottom end 7.0219 MHz, range 4.6 kHz | 7,021,942 Hz, 4,649 Hz (arithmetic) | Agrees (arithmetic only) |
| range with C<sub>m</sub> 10 fF and 25 fF | 2.8 kHz, 6.9 kHz | 2,758 Hz, 6,867 Hz (arithmetic) | Agrees (arithmetic only) |
| does oscillation start (L1 Q estimated at 80, 26 Ω in series) | it starts | loss is 35–42 Ω (from the current peak of the AC analysis), negative resistance −238 Ω (estimate with an emitter current of 0.12 mA). The transient analysis starts up within 2 ms for VC1 = 10, 100 and 260 pF | Agrees (model) |

</details>

- The AC analysis made the crystal, L1, VC1, C<sub>A</sub> and C<sub>B</sub> into one series loop and read the frequency of maximum current (the oscillation frequency is where the sum of reactances round this loop is 0)
- In the transient analysis the SA612 was **replaced by a generic small-signal NPN**. No public model of the internal constants exists, and the bias (base about 3.7 V, 25 kΩ at the emitter) is also an estimate.
  The model's OSC_B amplitude of 1.6–2.1 Vpp is not to be trusted. All that was checked is that "the negative resistance exceeds the loss and oscillation starts"
- The frequency was not read from the transient analysis (trapezoidal integration with a 2 ns step makes the resonance look about 0.06 % low)
- Not checked: the constants of a real crystal, the real value and Q of L1, stray capacitance, temperature drift, local oscillator leakage, and receiving sensitivity

## Sources

Original work. Using the SA612's built-in oscillator as a crystal Colpitts, and a VXO that pulls a crystal with a coil and variable capacitance in series, are standard circuits widely used in home-built amateur radio.
The ranges of crystal constants (C<sub>0</sub>, maximum series resistance, load capacitance) are from the [Abracon ABL series (HC-49 crystal) datasheet](https://www.abracon.com/Resonators/ABL.pdf),
and the LM386 from the [TI LM386 datasheet](https://www.ti.com/lit/ds/symlink/lm386.pdf).
A 7.03 MHz HC-49/U crystal is listed in [Sato Electric's list of crystals (in Japanese)](https://sato-electric.cocotte.jp/l.html) (checked 2026-11).

See also: [Crystal unit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/水晶振動子), [Crystal oscillator (Wikipedia)](https://en.wikipedia.org/wiki/Crystal_oscillator),
[Colpitts oscillator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/コルピッツ発振回路), [NE612 (Wikipedia)](https://en.wikipedia.org/wiki/NE612), [Variable capacitor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バリコン)
