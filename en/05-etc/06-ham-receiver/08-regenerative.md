---
book: etc
chapter: 6
id: 6-8
title: Regenerative receiver — hearing shortwave broadcasts and CW with a one-transistor regenerative detector and an LM386
tier: 300
source: 自作
board: PF
ja: afb777870bd3b052a0e2e22800e7ed9128bd02b6
---

# 6-8 Regenerative receiver — hearing shortwave broadcasts and CW with a one-transistor regenerative detector and an LM386

A **regenerative receiver** cancels the loss of the tuned circuit with positive feedback from a transistor, raising the Q (sharpness of resonance) by tens of times.
The [direct-conversion receiver of 6-5](05-direct-conversion.md) used a mixer IC and a microcontroller local oscillator;
here one transistor (2SC1815) does three jobs: RF amplification, detection and local oscillator. It has the fewest parts, but
it has the quirk of needing two knobs (tuning and regeneration) adjusted together. The tuning coil is the same 32 turns on a T37-2 as in [6-3](03-input-tuning.md),
and the audio stage uses the LM386 of [6-4](04-audio-lm386.md) as it is (the circuit is explained in 6-4; here it is only drawn in the figure).

The flow of this exercise is as follows.

- The principle of regeneration, and the difference in listening below oscillation (AM) and once oscillating (CW, SSB)
- The schematic (Fig. 1), and what makes the regeneration come in smoothly
- The perfboard wiring diagram (Fig. 2)
- Testing with the Analog Discovery 3 (AD3) (Fig. 3 to Fig. 5), and the size of the oscillation leaking to the antenna terminal (Fig. 6)

> [!WARNING]
> **While you listen to CW, this receiver is itself oscillating at 7 MHz.** Part of the oscillation leaks to the antenna through the coupling capacitor C1.
> The license-free range for a very-low-power radio station at 322 MHz or below is 500 µV/m or less at a distance of 3 m.
> Stop the regeneration just above the edge of oscillation, and do not make C1 larger (the estimate is Fig. 6 in "Instrument settings"). Transmitting is covered in Chapter 7.

## The principle of regeneration

The Q of the tuned circuit alone (L1 with C2, C3 and VC1), with the antenna connected, is about 135 (calculated). Its bandwidth at 7.15 MHz is 53 kHz,
which can separate neither shortwave broadcasts spaced every 5 kHz nor CW signals spaced every few hundred Hz.

Connect the base of a transistor to the tuned circuit and return the emitter to the junction of C5 and C6 (Colpitts form), and seen from the tuned circuit
a **negative resistance** appears in parallel. Its size is proportional to the transistor's transconductance g<sub>m</sub> (= collector current ÷ 26 mV), so
**the more current, the more the loss is cancelled and the higher the Q**. The current at which the loss is exactly 0 is the edge of oscillation; beyond it, the circuit oscillates by itself.

| Regeneration setting | What happens | Signals you can hear |
| --- | --- | --- |
| well below the edge | Q as it was. Low sensitivity and selectivity | strong broadcasts only |
| just below the edge | Q rises to several thousand and the bandwidth narrows to a few kHz. The signal is multiplied tens to hundreds of times in the tuned circuit | AM (shortwave broadcasting) |
| just above the edge | it oscillates weakly. The difference between the oscillation and signal frequencies becomes a tone (beat) | CW, SSB |
| well above the edge | oscillation grows stronger, sensitivity drops and leakage increases | not used |

The same transistor does the detection. The relation between base-emitter voltage and current is curved, so when the RF amplitude changes,
the average collector current changes and audio appears across R3. When it is oscillating, the oscillation itself becomes the local oscillator and multiplies with the signal
(the mixer and local oscillator of 6-5 combined in one transistor).

**How it differs from circuits with similar names.** The [superregenerative receiver of 01-circuits 9-6](../../01-circuits/09-rf/06-superregen-fm.md) deliberately stops and restarts oscillation
tens of thousands of times a second; it has a wide bandwidth and suits FM broadcasting. It cannot hear CW beats.
The [reflex receiver of 01-circuits 9-5](../../01-circuits/09-rf/05-reflex-radio.md) uses one transistor twice, for RF and audio amplification;
it applies no positive feedback, so the Q does not rise. A regenerative receiver does **not stop** oscillation but **keeps it** near the edge.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/circuit/08-regenerative-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Regenerative receiver (2SC1815 detector, LM386)
parts:
  J1: sma 1,11
  C1: capacitor 1.5,11 3,11 4.7p
  L1: inductor 3,12 3,14 4.1u
  C2: capacitor 5,12 5,14 62p
  C3: capacitor 7,11 7,13 22p
  VC1: capacitor-var 7,13 7,15 260p
  C4: capacitor 9.5,11 11.5,11 47p
  C5: capacitor 13,11 13,13 220p
  C6: capacitor 13,13 13,15 470p
  Q1: npn 14.5,11
  R1: resistor 12,6 12,8 100k
  R2: resistor 15.5,13 15.5,15 4.7k
  R3: resistor 14.5,5 14.5,7 22k
  R4: resistor 8.5,3 8.5,5 51k
  VR1: potentiometer 8.5,5 8.5,7
  R5: resistor 8.5,7 8.5,9 10k
  C8: ecap 10,6 10,8 10u
  C9: ecap 11,3 11,5 100u
  R6: resistor 15.5,3 17.5,3 220
  C7: capacitor 16,9 16,11 2.2n
  C10: capacitor 17.5,9 19.5,9 10n
  U1: ic 23,8.2 LM386
  C11: ecap 23,5 25,5 10u
  C12: ecap 24.5,11 24.5,13 10u
  C13: ecap 27,9 29,9 220u
  R7: resistor 27,9 27,11 10
  C14: capacitor 27,11 27,13 47n
  C16: capacitor 18.5,3 18.5,5 100n
  C15: ecap 21,3 21,5 100u
  J2: speaker 30.5,9 30.5,11
  V5: vcc 22.5,2 5V
  G1: ground 15.5,15
  G2: ground 8.5,9
  G3: ground 10,8
  G4: ground 11,5
  G5: ground 16,11
  G6: ground 18.5,5
  G7: ground 21,5
  G8: ground 23,12
  G9: ground 24.5,13
  G10: ground 27,13
  G11: ground 30.5,11
  G12: ground 20.4,8.2
wires:
  - J1.1 -- 1.5,11
  - 3,11 -- 9.5,11
  - 3,11 -- 3,12
  - 3,14 -- 3,15
  - 5,11 -- 5,12
  - 5,14 -- 5,15
  - J1.2 |- 3,15
  - 3,15 -- 15.5,15
  - 11.5,11 -- 12,11
  - 12,11 -- 13,11
  - 13,11 -- Q1.B
  - 12,8 -- 12,11
  - 13,13 -- 14.5,13
  - Q1.E -- 14.5,13
  - 14.5,13 -- 15.5,13
  - VR1.w -| 10,6
  - 10,6 -- 12,6
  - 8.5,3 -- 15.5,3
  - Q1.C -- 14.5,9
  - 14.5,9 -- 14.5,7
  - 14.5,5 -- 14.5,3
  - 14.5,9 -- 17.5,9
  - 19.5,9 -| U1.-INPUT
  - U1.+INPUT -| 20.4,8.2
  - 17.5,3 -- 22.5,3
  - 22.5,2 -- 22.5,3
  - U1.VS |- 22.5,3
  - U1.GAIN1 |- 23,5
  - 25,5 -- 25,5.75
  - 25,5.75 -| U1.GAIN8
  - U1.GND |- 23,12
  - U1.BYPASS |- 24.5,11
  - U1.VOUT -| 27,9
  - 29,9 -- 30.5,9
notes:
  - text 1,9.5 blue: antenna
  - text 30,8 blue: phones
  - text 6.3,6 small: 10kΩ (B)
  - text 15,11.7 small: 2SC1815
  - text 1.2,15.8 blue: L1 32t on T37-2
  - text 8.3,14.5 blue: polyvaricon
style:
  pitch: 1.2
```

</details>

- **Tuned circuit**: L1 is 32 turns of φ0.3 mm UEW on a T37-2 (4.1 µH, the same as the secondary of 6-3; no link is wound).
  C2 (62 pF) and the polyvaricon VC1 (260 pF) with C3 (22 pF) in series are in parallel with it. C3 is in series to shrink VC1's change (about 5–260 pF)
  to 4–20 pF, spreading one turn of the knob over about 6.9–7.4 MHz (calculated, taking the wiring's stray capacitance as 5 pF).
  It covers the 7.0–7.2 MHz amateur band and the 7.2–7.45 MHz shortwave broadcasts
- **The antenna is coupled lightly through C1 (4.7 pF)**. Its reactance at 7 MHz is 4.7 kΩ, so connecting a 50 Ω antenna hardly lowers the Q of the tuned circuit,
  and the oscillation leakage is small. It also reduces how much the tuning shifts with the antenna's length and direction
- **Q1 (2SC1815) is in Colpitts form**. Tuned circuit → C4 (47 pF) → base, C5 (220 pF) between base and emitter, C6 (470 pF) between emitter and GND.
  C4 is small to weaken the feedback and put the edge of oscillation at an emitter current of about 0.09 mA (leaving out C4 and connecting the base directly
  puts the edge at a few µA, so it oscillates at the end of the knob and cannot be adjusted). This is within the range for using a 2SC1815 as an oscillator and detector (27 MHz or below)
- **The regeneration knob VR1 (10 kΩ B)** changes the DC voltage at the base (0.70–1.40 V, set between R4 and R5), moving the emitter current
  between 0.03 and 0.16 mA. The edge (1.05 V) falls near the middle of the knob. C8 (10 µF) removes the noise when the knob is turned
- **R2 (4.7 kΩ) is not bypassed**. As the oscillation grows, the average emitter voltage rises and throttles the current, so the oscillation amplitude
  grows smoothly with the knob (table below). Bypassing R2 with a large capacitor makes the oscillation intermittent (this also happened in simulation)
- **The detector output** is the collector. C7 (2.2 nF) sends 7 MHz to GND and audio remains across R3 (22 kΩ) (C7 and R3 make a low-pass at about 3.3 kHz)
- **R6 (220 Ω) and C9 (100 µF)** separate the detector stage's supply from the LM386's. If the LM386 output current makes the 5 V wobble,
  it returns to the base through VR1 and oscillates with a low tone (motorboating)
- **The audio stage U1 (LM386N-1)** has the same gain of 200 as in 6-4 (C11 10 µF between pins 1 and 8). The detector output is single-ended, so it goes through C10 (10 nF) into **−INPUT (pin 2)**,
  and **+INPUT (pin 3) goes to GND**. The corner of the 50 kΩ input resistance and C10 is 318 Hz, as in 6-4. −INPUT is used because
  pin 3 of the DIP is next to GND pin 4, so no wires need to cross on the board (the output phase is inverted, but it sounds the same to the ear)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/perfboard/08-regenerative.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
unused: [J3.D+, J3.D-]
title: Fig. 2 Built on a 7×9 cm perfboard (component side)
board:
  size: 9x7cm
  h: 1.6mm
  material: FR-4
  slots: on
parts:
  J1: sma/female-edge a12 011
  C1: capacitor/ceramic e12 g12 4.7p
  L1: inductor/toroid h12 h9 T37-2 32t
  C2: capacitor/ceramic j12 j9 62p
  C3: capacitor/ceramic l12 l9 22p
  VC1: capacitor m9 m6 260p
  C4: capacitor/ceramic o12 q12 47p
  C5: capacitor/ceramic q10 t10 220p
  C6: capacitor/ceramic u10 u7 470p
  Q1: transistor t12 s12 r12 2SC1815
  R1: resistor q16 q13 100k
  R2: resistor v10 v6 4.7k
  R3: resistor s17 s13 22k
  R4: resistor m21 m18 51k
  R5: resistor h19 h23 10k
  VR1: potentiometer/knob k18 j18 i18 10k
  C8: capacitor/electrolytic f16 f19 10u
  C9: capacitor/electrolytic o21 o23 100u
  R6: resistor k21 k25 220
  C7: capacitor/ceramic w13 w10 2.2n
  C10: capacitor/ceramic x8 aa8 10n
  U1: dip8 z12 LM386
  C11: capacitor/electrolytic y9 y12 10u
  C12: capacitor/electrolytic aa13 aa16 10u
  C13: capacitor/electrolytic ae5 ae2 220u
  R7: resistor ad12 ad9 10
  C14: capacitor/ceramic ad8 ad6 47n
  C15: capacitor/electrolytic x25 x23 100u
  C16: capacitor/ceramic u25 u23 100n
  J3: usb-c/female a20 a21 a22 a23
  PH:
    type: device
    at: ad-2
    label: Phones 32Ω
    pins: GND TIP
wires:
  - a20 -- c20 black
  - c20 -- c13 black
  - c13 -- 013 black
  - b6 -- h6 black
  - h6 -- j6 black
  - j6 -- m6 black
  - m6 -- u6 black
  - u6 -- v6 black
  - v6 -- w6 black
  - w6 -- ab6 black
  - ab6 -- ac6 black
  - ac6 -- ad6 black
  - 011 -- b11 black
  - b11 -- b6 black
  - h9 -- h6 black
  - j9 -- j6 black
  - u7 -- u6 black
  - w10 -- w6 black
  - ac9 -- ac8 black
  - ab9 -- ab8 black
  - ab8 -- ac8 black
  - ab8 -- ab6 black
  - c20 -- c23 black
  - c23 -- f23 black
  - f23 -- h23 black
  - h23 -- o23 black
  - o23 -- u23 black
  - u23 -- x23 black
  - x23 -- aa23 black
  - f19 -- f23 black
  - aa16 -- aa23 black
  - ad9 -- ad8 black
  - a23 -- a25 red
  - a25 -- k25 red
  - k25 -- u25 red
  - u25 -- x25 red
  - x25 -- ab25 red
  - ab25 -- ab12 red
  - k21 -- m21 red
  - m21 -- o21 red
  - o21 -- s21 red
  - s21 -- s17 red
  - k18 -- m18 orange
  - i18 -- h18 orange
  - h18 -- h19 orange
  - j18 -- j16 orange
  - j16 -- f16 orange
  - j16 -- q16 orange
  - a12 -- e12 white
  - g12 -- h12 yellow
  - h12 -- j12 yellow
  - j12 -- l12 yellow
  - l12 -- o12 yellow
  - l9 -- m9 yellow
  - q12 -- r12 blue
  - q12 -- q13 blue
  - q12 -- q10 blue
  - t12 -- u12 green
  - u12 -- u10 green
  - t10 -- u10 green
  - u10 -- v10 green
  - s12 -- s13 white
  - s13 -- w13 white
  - w13 -- x13 white
  - x13 -- x8 white
  - aa8 -- aa9 white
  - y9 -- z9 yellow
  - y12 -- z12 yellow
  - aa12 -- aa13 blue
  - ac12 -- ad12 white
  - ad12 -- ae12 white
  - ae12 -- ae5 white
  - PH.TIP -- ae2 white
  - PH.GND -- ad6 black
notes:
  - text d21 red large bold: IN 5V
  - mark ae2 yellow
  - text ac3 red large bold: 1+
  - mark z6 yellow
  - text z5 red large bold center: 1-
```

</details>

- The board is 7×9 cm (31 columns × 26 rows, with edge pads). On 5×7 cm, leaving room around the tuned circuit, everything up to the LM386 would not fit on one board.
  7 MHz is within the perfboard range (10 MHz or below, short wiring). A breadboard is not used because the capacitance between its holes (a few pF) is of the same order as C1 and C3
- **Row 6 at the bottom and row 23 at the top are GND strips** (black), **row 25 is the 5 V strip** (red). The upper and lower GNDs are joined by the recessed metal body of J1 (SMA).
  The upper strip comes down column C to the upper tip of the recess (column 0, row 13), and the lower strip goes up column B to the lower tip (column 0, row 11). The recess is one piece of metal, so this joins top and bottom, and no wires cross anywhere.
  The detector stage's supply (the end of R6) is the red wire in row 21
- **The yellow wire is the hot side of the tuned circuit** (G12–O12). Bringing a finger or screwdriver near it shifts the tuning, so keep the wire short and away from other wires
- The white wire from the center conductor of J1 (SMA) to C1 (A12–E12) crosses no wire. The USB-C is placed at the upper left so that the vertical power wire does not pass to the left of C1
- R6 stands across the GND strip (row 23) (K25–K21), crossing the wire with the resistor's own pins
- **VC1 is a polyvaricon**. The figure draws it as a fixed capacitor (M9–M6). Fix the real one to the edge of the board with double-sided tape and connect its 2 terminals with short wires
  to M9 and M6. If the tuning moves when a hand comes near the knob shaft, put the rotor side (the terminal joined to the shaft) on M6 (GND)
- **VR1 (regeneration) stands on the board** (K18, J18, I18). For finer adjustment, use a multi-turn part
- Q1 has **T12 as E, S12 as C and R12 as B** (E is brought out to U12 and down). The pins of the 2SC1815, with the flat (printed) face toward you, are E, C, B from the left, so plug it in with the flat face toward the top of the figure (the row 26 side). Check the orientation by these hole names, not by the body shape in the figure
- The headphones use a 3.5 mm jack off the board, with L and R in parallel, connected to AE2 (TIP) and AD6 (GND)
- The yellow circles are the points to clip the AD3 onto: **1+ is AE2** (headphone signal), **1− is Z6** (GND). W1 does not connect directly to the board; it goes into J1 through the attenuator of Fig. 3
- Power is 5 V from the USB-C at the upper left (the breakout board plugs in sideways along the left edge; A23 is V, A20 GND. About 5 mA when silent, mostly the LM386's quiescent current)

## Instrument settings

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/circuit/08-regenerative-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 AD3 test (W1 down 40 dB into J1, output on 1+)
parts:
  AD:
    type: device
    at: 3,4
    label: Analog Discovery 3
    pins: [W1, GND, 1-, 1+]
    turn: mirror
  R8: resistor 6,3.6 8,3.6 5.1k
  R9: resistor 9,3.6 9,5.6 51
  RX:
    type: device
    at: 14,4
    label: RX
    pins: [J1, TIP, GND]
  G1: ground 9,5.6
  G2: ground 5.5,6
  G3: ground 12,5.5
wires:
  - AD.W1 -- 6,3.6
  - 8,3.6 -- 9,3.6
  - 9,3.6 -- RX.J1
  - AD.GND -- 5.5,4
  - 5.5,4 -- 5.5,4.4
  - AD.1- -- 5.5,4.4
  - 5.5,4.4 -- 5.5,6
  - AD.1+ -- 5,4.8
  - 5,4.8 -- 5,7
  - 5,7 -- 11.5,7
  - 11.5,7 -- 11.5,4
  - 11.5,4 -- RX.TIP
  - RX.GND -- 12,4.4
  - 12,4.4 -- 12,5.5
notes:
  - text 9.5,2.8 blue: 1/100 at J1 (-40 dB)
  - text 13.2,2.8 blue: Fig. 1 RX
style:
  pitch: 1.2
```

</details>

The AD3 W1 can output a sine in the 7 MHz range. As it is, it is far too large, so R8 (5.1 kΩ) and R9 (51 Ω) bring it down to about 1/100 (−40.1 dB) before it
goes into J1. Solder the attenuator directly to the SMA plug and place it right in front of J1 (run through a long wire, the wire becomes an antenna and the attenuation does not work).

| Item | AM test (Fig. 4) | CW test (Fig. 5) |
| --- | --- | --- |
| Wavegen W1 | sine 7.15 MHz, amplitude 100 mV, AM modulation 1 kHz, 30 % | sine (unmodulated), amplitude 10 mV. Frequency 700 Hz above the receiver's oscillation |
| level into J1 | about 1 mV<sub>p</sub> | about 100 µV<sub>p</sub> |
| regeneration VR1 | below oscillation (wiper around 1.00 V) | just above oscillation (around 1.10 V) |
| Scope 1+ | headphone terminal (AE2). 100 mV/div, 500 µs/div | same. 50 mV/div |
| Supplies | not used (power from the USB-C) | same |

**Do not put an AD3 probe on the tuned circuit.** Its input capacitance (about 20 pF) is of the same order as C3; the tuning shifts a lot and regeneration no longer comes in.
Look only at the audio output.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/scope/08-regenerative-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 AM detection, phones about 0.36 Vpp (calc.)
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 180mV, range: 100mV/div}
cursors: [0, 1ms]
measure: [vpp, freq]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/scope/08-regenerative-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 CW beat, about 0.2 Vpp (calc.)
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 700Hz 100mV, range: 50mV/div}
cursors: [0, 1.4286ms]
measure: [vpp, freq]
```

</details>

Fig. 4 is AM detection with W1 at 7.15 MHz, 100 mV, 1 kHz and 30 %; Fig. 5 is the CW beat with W1 unmodulated at 10 mV, 700 Hz above the oscillation.
Both are the detector outputs obtained by simulation (1.8 mVpp for AM, about 1 mVpp for CW) multiplied by the LM386's 200 times.
On real hardware they move by several times with the regeneration setting (larger closer to the edge). The cursors span one period.

**Oscillation leaking to the antenna terminal.** Connect the tinySA Ultra to J1 (antenna removed) and turn the regeneration to see where the oscillation line stands up.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/spectrum/08-regenerative.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 6 Oscillation leaking out of J1 (VW 1.10 V, calculated)
device: tinysa-ultra
center: 7.15MHz
span: 200kHz
points: 450
rbw: 1kHz
ref: -20dBm
unit: dBm
signal:
  - sine 7.15MHz -45.4dBm
markers: [peak]
```

</details>

| tinySA item | Setting | Reason |
| --- | --- | --- |
| center / span | 7.15 MHz / 200 kHz | the line stays on screen even when the tuning moves |
| RBW | 1 kHz | the line stands up thin. The floor is about −117 dBm |
| reference level | −20 dBm | the line (−45 dBm) is 2.5 divisions from the top |

| Wiper voltage | Oscillation in the tuned circuit | Leak into J1 (50 Ω) |
| --- | --- | --- |
| 1.06 V (just above the edge) | 0.14 Vpp | −52.7 dBm (5 nW) |
| 1.10 V | 0.32 Vpp | −45.4 dBm (29 nW) |
| 1.20 V | 0.58 Vpp | −40.3 dBm (94 nW) |
| 1.40 V (top end of the knob) | 0.95 Vpp | −36.0 dBm (250 nW) |

500 µV/m at a distance of 3 m, converted to power radiated equally in all directions, is about 75 nW (−41 dBm; P = (E × d)² ÷ 30). **Up to 1.10 V,
it is within the limit even if all the leaked power became radio waves** (estimate). An indoor wire ([6-2](02-wire-antenna.md)) has low efficiency and gives more margin, but
do not connect it to a large outdoor antenna with the knob turned to the top end. How to think about measuring it is in
[03-nanovna 11-14](../../03-nanovna/11-spectrum-analyzer/14-field-strength.md).

## Values to check

Calculated values (LTspice). **Not built on hardware (not measured).** The 2SC1815 model is a substitute, and the edge voltage is expected to move by about ±0.1 V on the real part.

| Measure | Expected value |
| --- | --- |
| tuning range (VC1 from end to end) | about 6.9–7.4 MHz (estimate taking stray capacitance as 5 pF) |
| Q and bandwidth with regeneration fully down (7.15 MHz) | 135, 53 kHz |
| edge of oscillation | wiper 1.05 V, emitter current 0.093 mA, collector about 3.0 V |
| 1.00 V, below the edge | Q 1,470, bandwidth 4.9 kHz, 57 times from J1 to the tuned circuit |
| 1.04 V, below the edge | Q 9,300, bandwidth 0.77 kHz, 361 times |
| tuning shift when turning the regeneration | about −1 kHz per 0.1 V of wiper |
| output in the AM test (Fig. 4) | 1 kHz, about 0.36 Vpp |
| output in the CW test (Fig. 5) | 700 Hz, about 0.2 Vpp |
| oscillation leakage (1.10 V, Fig. 6) | −45.4 dBm |

- **The bandwidth is proportional to the distance left to the edge**: about 100 Hz per 1 mV of wiper. 1 % of the knob's full 0.70 V moves it by 700 Hz, so
  when listening to AM, find the place just below the edge where the "hiss" suddenly increases, and back off a little
- **Moving the tuning moves the edge too**: at the same 1.00 V, Q is 980 at 6.94 MHz and 4,100 at 7.43 MHz (calculated). When you raise the frequency, back the regeneration off a little
- **The edge also moves with temperature**: the base-emitter voltage changes by about −2 mV per 1 °C, and near the edge the bandwidth changes by about 200 Hz.
  Readjust for a few minutes after power-on
- When listening to CW, set it oscillating and then turn the tuning slowly. Beats are heard on both sides of the signal, and the tone disappears in the middle (zero beat).
  Shift by 700 Hz to the side that gives a 700 Hz tone and stop
- **The audio gain is on the short side**: for AM the detection is square-law, so weak stations (a few tens of µV at J1) cannot be heard unless brought right up to just below the edge.
  For CW the oscillation acts as the local oscillator, so the same signal gives more than 10 times the output of AM. For more volume, add one stage of 2SC1815 audio amplification before C10

## Comparing with direct conversion (6-5)

| | Regenerative (this exercise) | Direct conversion (6-5) |
| --- | --- | --- |
| active parts | one 2SC1815 + LM386 | SA612 + Si5351 + Pico 2 + LM386 |
| signals you can hear | AM, CW, SSB | CW, SSB (AM can be heard if tuned to zero beat) |
| selectivity | set by the regeneration setting (can be narrowed to a few hundred Hz, but the narrower, the less stable) | set by the audio filter, does not move |
| frequency stability | LC oscillation. Moves with hands, temperature, the regeneration knob and the antenna | held by the accuracy of the crystal |
| frequency reading | cannot be read (only the knob scale) | known as a number |
| adjustment | tuning and regeneration together | tuning only |
| oscillation leakage | the tuned circuit connects directly to the antenna, so it leaks easily | small, with the isolation of the mixer |

The regenerative receiver wins on parts count, but for a first set 6-5 is recommended: fewer things to adjust, and you know the frequency. The regenerative receiver is a circuit in which you can
feel "raising the Q" and "the edge of oscillation" by hand, and is worth building as a study of tuned circuits.

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| Q1 | 2SC1815 (GR) | regenerative detector |
| U1 | LM386N-1 | audio stage (same as 6-4) |
| L1 | 4.1 µH | 32 turns of φ0.3 mm UEW on a T37-2 (same as 6-3; no link is wound) |
| VC1 | polyvaricon 260 pF | single gang for AM. With a two-gang part, use the side closer to 260 pF |
| C1, C2, C3, C4 | 4.7 pF, 62 pF, 22 pF, 47 pF | temperature-compensating ceramic (CH, C0G). Without C2, use 56 pF and tighten the turns of L1 |
| C5, C6 | 220 pF (221), 470 pF (471) | C0G |
| C7, C10, C14 | 2.2 nF (222), 10 nF (103), 47 nF (473) | ceramic or film |
| C8, C11, C12 | 10 µF | electrolytic |
| C9, C15 / C13 / C16 | 100 µF / 220 µF / 100 nF (104) | electrolytic / electrolytic / ceramic |
| R1, R2, R3 | 100 kΩ, 4.7 kΩ, 22 kΩ | base feed, emitter, collector load |
| R4, R5, R6, R7 | 51 kΩ, 10 kΩ, 220 Ω, 10 Ω | above and below VR1, supply separation, RC at the LM386 output |
| VR1 | 10 kΩ B | regeneration. Multi-turn is fine |
| R8, R9 | 5.1 kΩ, 51 Ω | test attenuator (Fig. 3). Not on the board |
| J1 / J3 | SMA (edge-mount) / USB-C breakout board | antenna / 5 V |
| headphones | 32 Ω, 3.5 mm jack | L and R in parallel |
| board | perfboard 7×9 cm | double-sided plated through-holes, FR-4, 1.6 mm |

- The power supply is the default 5 V
- In the fence figures, J2 (the speaker symbol in the schematic) corresponds to the "Phones" box in the board figure

## Verification with LTspice

The decks are `08-regen-*.cir` in `sim/`, and the procedure that builds them is `08-regen-lib.py`. The 2SC1815 is the same substitute model as in 05-etc Chapter 3
(h<sub>FE</sub> 250, f<sub>T</sub> about 80 MHz; not measured values). L1 is taken as unloaded Q 150 (1.22 Ω in series), the antenna as 50 Ω,
and the branch of C3 and VC1 as 18 pF in total (about 7.15 MHz).

<details><summary>Results table</summary>

| What is checked | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Q and bandwidth without regeneration (`.ac`, wiper 0.3 V) | 135, 53 kHz | 135, 52.9 kHz (7.1558 MHz) | Agrees |
| Q below the edge (1.00 V / 1.04 V / 1.05 V) | 1,470 / 9,300 / — | 1,468 / 9,309 / 27,855 (bandwidth 4.87 kHz / 768 Hz / 257 Hz) | Agrees |
| edge of oscillation | 1.05 V, 0.093 mA | the reciprocal of the `.ac` gain reaches 0 at 1.055 V. I<sub>E</sub> 93 µA in `.dc` (1.05 V) | Agrees |
| oscillation amplitude (1.06 / 1.10 / 1.20 / 1.40 V) | 0.14 / 0.32 / 0.58 / 0.95 Vpp | 0.138 / 0.322 / 0.580 / 0.947 Vpp. The same value 0.5 ms before and after (not intermittent) | Agrees |
| tuning range (branch 9.1 pF / 25.3 pF) | about 6.9–7.4 MHz | 7.43 MHz / 6.94 MHz | Agrees |
| tuning shift from regeneration | about −1 kHz per 0.1 V | 7.1503 → 7.1493 MHz from 0.9 → 1.0 V | Agrees |
| AM detector output (1 mV<sub>p</sub>, 30 %, 1.00 V) | 1.8 mVpp → 0.36 Vpp | 1.79 mVpp at the LM386 input | Agrees |
| CW beat (100 µV<sub>p</sub>, 1.10 V) | about 1 mVpp → about 0.2 Vpp | 0.7–1.2 mVpp near 700 Hz (4 ms window; coarse) | Estimate |
| leak into J1 | −52.7 / −45.4 / −40.3 / −36.0 dBm | 1.46 / 3.40 / 6.12 / 10.0 mVpp across 50 Ω | Agrees |

</details>

- The transient analysis was run with a 2 ns step, so the oscillation frequency comes out about 5 kHz lower than the `.ac` value (numerical integration error). The `.ac` value is taken as correct for frequency
- A version with the emitter R2 bypassed by an RF choke and 1 µF showed 27 Vpp intermittent oscillation in the tuned circuit and was discarded (the deck is not kept)
- Not looked at: the real stray capacitance, the Q of the polyvaricon, the shift when a hand comes near, LM386 noise, and pulling by strong stations

## Sources

Original work. See also: [Regenerative circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E5%86%8D%E7%94%9F%E5%9B%9E%E8%B7%AF),
[Colpitts oscillator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%B3%E3%83%AB%E3%83%94%E3%83%83%E3%83%84%E7%99%BA%E6%8C%AF%E5%9B%9E%E8%B7%AF);
the design idea for applying regeneration smoothly is from [C. Kitchin, "High Performance Regenerative Receiver Design" (QEX, November and December 1998)](https://www.arrl.org/files/file/Technology/tis/info/pdf/9811qex026.pdf)
(the circuit was not copied). The LM386 gain and pins are from the [TI LM386 datasheet](https://www.ti.com/lit/ds/symlink/lm386.pdf).
The very-low-power radio station limit is Article 6, Paragraph 1, Item 1 of the [Enforcement Regulations for the Radio Act (in Japanese)](https://laws.e-gov.go.jp/law/325M50080000014).
