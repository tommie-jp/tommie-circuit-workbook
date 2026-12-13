---
book: etc
chapter: 6
id: 6-5
title: Direct-conversion receiver — hearing 7 MHz CW with an SA612, an Si5351 and an LM386
tier: 300
source: 自作 (SA612 と LM386 を差動でつなぐ形は G3RJV の Sudden 受信機などの定番による)
board: [PF, BB]
ja: 69f5296b0459915e78cd34ccb9ae001cd720dd0e
---

# 6-5 Direct-conversion receiver — hearing 7 MHz CW with an SA612, an Si5351 and an LM386

Put an SA612 mixer between the tuned circuit of [6-3](03-input-tuning.md) and the audio stage of [6-4](04-audio-lm386.md),
make the local oscillator (LO) with an Si5351A module and a Raspberry Pi Pico 2, and you have a receiver that can hear CW (Morse) on the 7 MHz band.
It has 2 ICs and one tuning adjustment, and is the first set of this chapter.

**Direct conversion** is a way of receiving that mixes in a local oscillator at a frequency just beside the signal and **turns the difference frequency directly into sound**.
Multiply a CW station at 7.0107 MHz by a 7.0100 MHz local oscillator and the difference, 700 Hz, comes out as sound. No intermediate frequency and no detector are needed.
That multiplication produces a sum and a difference is in [01-circuits/09-rf/12-balanced-mixer.md](../../01-circuits/09-rf/12-balanced-mixer.md),
and an example of the same method built with switches is in [01-circuits/14-iq/05-tayloe-detector.md](../../01-circuits/14-iq/05-tayloe-detector.md).

- **Put the local oscillator 700 Hz below or above the signal.** Moving the local oscillator changes the pitch; when the local oscillator and the signal coincide the tone goes to 0 Hz and disappears (zero beat)
- **The weakness is that above and below the local oscillator give the same tone.** Against a 7.0100 MHz local oscillator, a station at 7.0107 MHz and one at 7.0093 MHz are both heard at the same 700 Hz ("Verification with LTspice" below).
  On a crowded band the interference doubles. Making it one-sided with a crystal filter is [6-10](10-cw-superhet.md)
- **The audio stage carries the selectivity.** The width of the 7 MHz tuned circuit is about 1.3 MHz (6-3); what separates stations is the 214 Hz–1.70 kHz bandwidth of 6-4

The flow of this exercise is as follows.

- Two schematics: the receiver section (Fig. 1) and the local oscillator (Fig. 2)
- The receiver section is built on a perfboard (Fig. 3), the local oscillator with a Pico 2 and the module on a breadboard (Fig. 4), joined by a short coax
- How the Si5351A frequency is set, and the programs (C / C++ and MicroPython)
- Feed in 7.0107 MHz from the Analog Discovery 3 (AD3) and see 700 Hz come out (Fig. 5), then connect the antenna and listen

> [!NOTE]
> It only receives, so no license is needed. A little of the 7 MHz local oscillator leaks back from the SA612 input through the tuned circuit to the antenna.
> The SA612 is a balanced mixer and the leak is small, but do not route the local oscillator wire a long way; connect it with coax up to J2.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/circuit/05-direct-conversion-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Receiver section (tuned circuit, SA612, LM386)
parts:
  J1: sma 2,9 mirror ANT
  GJ1: ground 2,10
  TEST: port 3.5,6.5
  R4: resistor 3.5,6.5 3.5,8.5 5k1
  VR1: potentiometer 5,9 5,11
  GVR: ground 5,11
  T1: transformer 8,10
  GT1: ground 7,11.5
  C1: capacitor 10,9 10,11 100p
  TC1: capacitor-var 12.5,9 12.5,11 50p
  U1: ic 18.5,9.5 SA612
  C2: capacitor 14,11 14,12.5 10n
  GC2: ground 14,12.5
  GU1: ground 18.5,12
  V5: vcc 14.5,4.5 5V
  R1: resistor 14.5,5.5 16.5,5.5 100
  C5: ecap 17,5.5 17,7 10u
  GC5: ground 17,7
  C4: capacitor 20,5.5 20,7 100n
  GC4: ground 20,7
  J2: sma 2,15 mirror LO
  GJ2: ground 2,16
  R2: resistor 3.5,15 5.5,15 1k
  R3: resistor 6,15 6,17 100
  GR3: ground 6,17
  C3: capacitor 7,15 9,15 1n
  C7: capacitor 22.5,8 22.5,11 47n
  C8: capacitor 23.5,8 25,8 10n
  C9: capacitor 23.5,11 25,11 10n
  U2: ic 29,9.5 LM386
  V5: vcc 28.5,3.5 5V
  C12: ecap 26,4.5 26,6 100u
  GC12: ground 26,6
  C13: capacitor 23,4.5 23,6 100n
  GC13: ground 23,6
  C10: ecap 32,6 32,7 10u
  C11: ecap 30.5,12 30.5,13.5 10u
  GC11: ground 30.5,13.5
  GU2: ground 29,13.5
  C15: ecap 32.5,9.5 34,9.5 220u
  R5: resistor 34.5,9.5 34.5,11 10
  C14: capacitor 34.5,11 34.5,12.5 47n
  GC14: ground 34.5,12.5
  J3:
    type: device
    model: AE-PHONE-JACK-DIP
    at: 38.5,9
    pins: [R, L, GND]
  GJ3: ground 36.6,12.5
wires:
  - J1.1 -- 3.5,9 -- 5,9
  - J1.2 -- 2,10
  - 3.5,8.5 -- 3.5,9
  - VR1.w -| T1.A1
  - T1.A2 -| 7,11.5
  - T1.B2 -| 10,11
  - 10,11 -- 12.5,11 -- 14,11 -- 15.2,11
  - T1.B1 -| 10,9
  - 10,9 -- 12.5,9 -- 15,9
  - U1.IN_A -| 15,9
  - U1.IN_B -| 15.2,11
  - U1.GND |- 18.5,12
  - 14.5,4.5 -- 14.5,5.5
  - 16.5,5.5 -- 17,5.5 -- 18.5,5.5 -- 20,5.5
  - U1.VCC |- 18.5,5.5
  - J2.1 -- 3.5,15
  - J2.2 -- 2,16
  - 5.5,15 -- 6,15 -- 7,15
  - 9,15 -- 16.6,15
  - U1.OSC_B -| 16.6,15
  - U1.OUT_A -| 21,8
  - 21,8 -- 22.5,8 -- 23.5,8
  - U1.OUT_B -| 21,11
  - 21,11 -- 22.5,11 -- 23.5,11
  - 25,8 -- 26.5,8
  - U2.+INPUT -| 26.5,8
  - 25,11 -- 26.5,11
  - U2.-INPUT -| 26.5,11
  - U2.VS |- 28.5,4.5
  - 28.5,3.5 -- 28.5,4.5
  - 28.5,4.5 -- 26,4.5 -- 23,4.5
  - U2.GAIN1 |- 32,6
  - U2.GAIN8 |- 32,7
  - U2.BYPASS |- 30.5,12
  - U2.GND |- 29,13.5
  - U2.VOUT -| 32.5,9.5
  - 34,9.5 -- 34.5,9.5
  - 34.5,9.5 -- 36,9.5
  - 36,9.5 |- J3.R
  - 36,9.5 |- J3.L
  - J3.GND -| 36.6,12.5
notes:
  - text 3.5,5.8 small blue: test input (AD3 W1)
  - text 2,13.8 small blue left: from Si5351 CLK0 (about 3 Vpp square)
  - text 13,16 small blue: about 0.3 Vpp at OSC_B
  - text 9,7.8 small: link 4t, sec. 32t
  - text 39,7.6 small blue: headphones 32 Ω
  - text 3.6,11.3 small: 1 kΩ (B)
style:
  pitch: 1.2
```

</details>

- **Input**: the antenna comes in at J1. VR1 (1 kΩ) is the RF volume control; from its wiper the signal goes into the link (4 turns) of T1.
  The audio stage has a fixed gain, so turn it down here when a strong station distorts. T1, C1 and TC1 are the tuned circuit of 6-3 itself
- **SA612 input**: the secondary of T1 (32 turns) goes between IN_A and IN_B, and IN_B is taken to GND by C2 (10 nF).
  IN_A and IN_B are held at about 1.4 V inside the IC. Connecting one side of the secondary straight to GND would let the winding short this bias
- **Local oscillator input**: the Si5351A square wave (about 3.3 Vpp) comes in at J2, is brought down to 0.30 Vpp (0.38 Vpp for the fundamental) by R2 (1 kΩ) and R3 (100 Ω), and goes through C3 (1 nF) to OSC_B.
  The SA612 asks for 200–300 mVpp from an external local oscillator (datasheet). OSC_E is left open
- **Output**: the differential OUT_A and OUT_B is passed to the two LM386 inputs through the same C7 (47 nF), C8 and C9 (10 nF) as in 6-4. Everything around the LM386 is also as in 6-4
- **Power**: 5 V. The SA612 is fed separately through R1 (100 Ω) and C5 (10 µF) and C4.
  If the LM386's output current makes the supply wobble and that returns to the SA612, it oscillates with a low "pop-pop" (motorboating). R1 and C5 stop wobbles above 160 Hz
- **R4 (5.1 kΩ) and TEST** are the test input, used in "Instrument settings". When listening, connect nothing to it

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/circuit/05-direct-conversion-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Local oscillator (Pico 2 sets the Si5351A over I2C)
parts:
  U3: pico2 3,11 mirror
  M1:
    type: device
    at: 12,9
    model: ADAFRUIT-2045
    label: Si5351A
    pins: [VIN, SDA, SCL, GND, CLK0]
  V3V3: vcc 1,8 3.3V
  V3V3: vcc 9,7.4 3.3V
  SW1: button 7.5,14.6 9,14.6
  SW2: button 7.5,16 9,16
  G1: ground 9.5,17.5
  J5: sma 16,11.5 LO
  G2: ground 16,12.5
wires:
  - U3.3V3 -| 1,8
  - M1.VIN -| 9,7.4
  - U3.GP4 -| 6,8.6
  - M1.SDA -| 6,8.6
  - U3.GP5 -| 7,9
  - M1.SCL -| 7,9
  - U3.GND8 -| 9.5,10.2
  - M1.GND -| 9.5,10.2
  - 9.5,10.2 -- 9.5,14.6 -- 9.5,16 -- 9.5,17.5
  - U3.GP14 -| 7.5,14.6
  - U3.GP15 -| 6.5,16
  - 6.5,16 -- 7.5,16
  - 9,14.6 -- 9.5,14.6
  - 9,16 -- 9.5,16
  - M1.CLK0 -| 10.2,11.5
  - 10.2,11.5 -- J5.1
  - J5.2 -- 16,12.5
notes:
  - text 15.5,10.5 small blue: short coax to J2 of Fig. 1
  - text 8.2,13.9 small blue: UP
  - text 8.2,16.8 small blue: DOWN
style:
  pitch: 1.2
```

</details>

- The Si5351A module is a clock generator with 3 outputs; the Pico 2 writes the frequency over I2C (a two-wire bus for setting ICs). Only CLK0 is used
- On **I2C0**, SDA is GP4 (PIN 6) and SCL is GP5 (PIN 7). The module runs on 3.3 V (the Pico 2's 3V3, PIN 36). The pull-up resistors are on the module
- SW1 (UP, GP14) and SW2 (DOWN, GP15) are buttons that move the frequency. They use the Pico 2's internal pull-ups and read L when pressed
- The DDS (AD9833) of [9-16](../../01-circuits/09-rf/16-dds-sdr-module.md) in 01-circuits can do the same. The Si5351A was chosen because
  [6-10](10-cw-superhet.md) needs a second output (CLK1), and the transmitter of Chapter 7 uses the same module

## How the Si5351A frequency is set

The Si5351A raises a crystal (25 MHz on the module) to 600–900 MHz with a **PLL**, and **divides** that down for the output (datasheet).

f<sub>VCO</sub> = 25 MHz × (a + b ÷ c), f<sub>out</sub> = f<sub>VCO</sub> ÷ d

- **The output divider d is fixed at the even integer 120.** For 7.000–7.450 MHz, f<sub>VCO</sub> is 840–894 MHz, within range. An integer divider keeps the output wobble (jitter) small
- **The frequency is moved with the fraction a + b ÷ c on the PLL side.** With c fixed at 1,000,000, a step of 1 in b is 25 Hz of f<sub>VCO</sub>, **about 0.21 Hz** at the output
- For 7.0100 MHz, f<sub>VCO</sub> = 841.2 MHz and 841.2 ÷ 25 = 33.648, so **a = 33, b = 648,000**. To move by 100 Hz, move b by 480
- What is written to the IC is not a, b and c themselves but the three values P1 = 128a + ⌊128b ÷ c⌋ − 512, P2 = 128b − c × ⌊128b ÷ c⌋ and P3 = c (AN619).
  PLL A is registers 26–33 and the CLK0 divider registers 42–49; 8 bytes are written in the same order to each (P3 middle and low, P1 high, middle and low, P3 and P2 high, P2 middle and low)
- **When moving the frequency, rewrite only the 8 bytes of PLL A.** Reset the PLL (register 177) only once, at start-up. Resetting each time stops the output for a moment and puts a "click" in the sound

## Wiring diagram

The receiver section handles 7 MHz, so it is built on a perfboard with short wiring (the perfboard range is 10 MHz or below; the breadboard range 3 MHz or below).
The board is a **5×7 cm used sideways** (24 columns × 18 rows, 1.6 mm FR-4, copper along the left and right edges). Addresses follow the print on the board: letters are columns (A–X from the left), numbers are rows (1–18 from the bottom).

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/perfboard/05-direct-conversion.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
title: Fig. 3 Receiver section on a perfboard (component side)
unused: [J4.D+, J4.D-, U1.OSC_E, J3.3]
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
points:
  TEST: b13
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge a17 018 016
  J4: usb-c/female b5 c5 d5 e5
  R4: resistor b13 b10 5k1
  VR1: potentiometer/knob c10 c9 c8 1k
  T1: transformer/toroid f11 f8 i11 i9 T37-2 4t:32t
  C1: capacitor/ceramic j11 j9 100p
  TC1: capacitor/trimmer k11 k9 50p
  U1: dip8 m13 SA612
  C2: capacitor/ceramic m8 o8 10n
  R1: resistor e14 h14 100
  C5: capacitor/electrolytic i13 i15 10u
  C4: capacitor/ceramic k13 k15 100n
  R2: resistor b17 e17 1k
  R3: resistor e16 b16 100
  C3: capacitor/ceramic f17 i17 1n
  C7: capacitor/ceramic q10 q13 47n
  C8: capacitor/ceramic r10 r13 10n
  C9: capacitor/ceramic r15 t15 10n
  U2: dip8 w10 r180 LM386
  C10: capacitor/electrolytic x13 x10 10u
  C11: capacitor/electrolytic v9 v8 10u
  C12: capacitor/electrolytic p7 p6 100u
  C13: capacitor/ceramic r7 r6 100n
  C15: capacitor/electrolytic t5 t4 220u
  R5: resistor s4 p4 10
  C14: capacitor/ceramic o4 o6 47n
  J3: sip4 u2 AE-PHONE-JACK-DIP blue
wires:
  - b5 -- b6 black
  - a6 -- b6 black
  - b6 -- o6 black
  - o6 -- p6 black
  - p6 -- r6 black
  - r6 -- u6 black
  - u6 -- v6 black
  - v6 -- x6 black
  - a6 -- a8 black
  - a8 -- a9 black
  - 09 -- a9 black
  - 011 -- a11 black
  - a11 -- a15 black
  - a15 -- a16 black
  - 016 -- a16 black
  - b16 -- a16 black
  - a15 -- i15 black
  - i15 -- k15 black
  - a8 -- c8 black
  - c8 -- f8 black
  - o6 -- o8 black
  - o8 -- s8 black
  - o10 -- o8 black
  - s8 -- s13 black
  - s13 -- t13 black
  - v8 -- v6 black
  - v2 -- v6 black
  - e5 -- e7 red
  - e7 -- p7 red
  - p7 -- r7 red
  - r7 -- u7 red
  - u7 -- u10 red
  - e7 -- e14 red
  - h14 -- h13 orange
  - h13 -- i13 orange
  - i13 -- k13 orange
  - k13 -- m13 orange
  - a10 -- b10 white
  - b10 -- c10 white
  - c9 -- d9 white
  - d9 -- d11 white
  - d11 -- f11 white
  - i11 -- j11 yellow
  - j11 -- k11 yellow
  - k11 -- l11 yellow
  - l11 -- l10 yellow
  - l10 -- m10 yellow
  - i9 -- j9 white
  - j9 -- k9 white
  - k9 -- m9 white
  - m9 -- n9 white
  - m9 -- m8 white
  - n9 -- n10 white
  - a17 -- b17 green
  - e16 -- e17 green
  - e17 -- f17 green
  - i17 -- o17 green
  - o17 -- o13 green
  - p10 -- q10 blue
  - q10 -- r10 blue
  - r13 -- r14 blue
  - r14 -- u14 blue
  - u14 -- u13 blue
  - p13 -- q13 purple
  - q13 -- q15 purple
  - q15 -- r15 purple
  - t15 -- v15 purple
  - v15 -- v13 purple
  - w13 -- x13 white
  - w10 -- x10 white
  - v10 -- v9 white
  - t10 -- t9 pink
  - t9 -- t5 pink
  - s4 -- t4 pink
  - t4 -- t1 pink
  - t1 -- u1 pink
  - u1 -- u2 pink
  - u1 -- x1 pink
  - x1 -- x2 pink
  - p4 -- o4 white
notes:
  - mark b13 yellow
  - text b14 red large bold right: W1
  - mark x6 yellow
  - text x5 red large bold center: GND
  - mark s4 yellow
  - text r5 red large bold center: 1+
```

</details>

- **Two inputs on the left edge**: J2 at the top is the local oscillator, J1 at the bottom the antenna (both edge-mount SMA). The signal flows from left to right, and sound comes out of J3 (3.5 mm jack) at the lower right
- **Power comes from the USB-C (J4) at the lower left**. The red wire is 5 V: it runs right along row 7 to pin 6 of the LM386 (U2), and up column E through R1 to pin 8 of the SA612 (U1).
  The black wires are GND: rows 6 and 8 and column A at the left edge. Row 8 does not pass under the ring of T1; it stops at F8, and the right side is brought up from row 6 in column O. D+ and D− are not used
- **There are 6 crossings** (drawn as arcs). The 5 V in column E crosses GND (rows 6 and 8) and the antenna-side wire (row 11), the GND in column O crosses 5 V (row 7), and the audio output in column T crosses 5 V (row 7) and GND (row 6).
  All are between DC or low-impedance wires; the hot side of the tuned circuit (yellow) is not crossed. Bridge them with insulated wire
- **T1** occupies columns F–I. The link is F11 and F8, the secondary I11 (IN_A side) and I9 (IN_B side). **TC1** (K11, K9) is a trimmer capacitor. Its pin spacing is 5 mm, so plug it in skipping one hole
- **Plug U2 (LM386) in turned 180°** (notch to the right). Pin 1 is W13 at the upper right; the output (pin 5) and power (pin 6) come to the lower row, close to the power wire and J3
- **J3** is the Akizuki jack breakout kit, plugged into 2 rows of columns U–X, sticking out past the lower right corner of the board. L and R are joined by a wire in one row, giving the same sound in both ears
- **The yellow circles are the holes to clip the AD3 onto**: `W1` (B13, the end of R4), `1+` (S4, the audio output), `GND` (X6). Clip on only when measuring
- The area above U1 (columns L–P, rows 14–16) is left empty. That is where the parts of the crystal VXO are added in [6-6](06-vxo.md)

On the local oscillator side only I2C (100 kHz), 3.3 V and the buttons go through the breadboard, so a half breadboard is fine.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/breadboard/05-direct-conversion.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 Local oscillator on a breadboard (I2C and 3.3 V only)
board: half
parts:
  U3: pico2 @ h2
  W1:
    type: usb-cable
    from: U3.USB
  SW1: button @ e23
  SW2: button @ e26
  M1:
    type: device
    at: bottom
    model: ADAFRUIT-2045
    label: Si5351A module
    pins: [SDA, SCL, GND, VIN, CLK0]
  RX:
    type: device
    at: bottom
    label: RX J2 (SMA)
    pins: [LO, GND]
wires:
  - a6 -- +t6 red
  - a4 -- -t4 black
  - j9 -- -b9 black
  - +t30 -- +b30 red
  - -t29 -- -b29 black
  - M1.SDA -- j7 yellow
  - M1.SCL -- j8 green
  - M1.GND -- -b11 black
  - M1.VIN -- +b13 red
  - M1.CLK0 -- RX.LO orange
  - RX.GND -- -b19 black
  - j20 -- j23 white
  - i21 -- i26 blue
  - a25 -- -t25 black
  - a28 -- -t28 black
notes:
  - text c24 small: UP
  - text c27 small: DOWN
```

</details>

- U3 (Pico 2) plugs in at h2. 3V3 (PIN 36, column 6) goes to the upper + rail, GND (columns 4 and 9) to the − rail. The upper and lower rails are bridged at the right end
- M1 (Si5351A module) sits off the breadboard: SDA → j7 (GP4), SCL → j8 (GP5), VIN → + rail, GND → − rail.
  The pin order in the figure is the order in which the wires do not cross; check the real order against the print on the module
- **CLK0 does not go into the breadboard.** Connect it directly from the module's SMA (or the CLK0 and GND pins) to J2 of the receiver section with about 10 cm of coax (the orange wire in the figure).
  7 MHz does not pass through the breadboard, so it stays within the breadboard range (3 MHz or below). The GNDs of the two boards are joined by the shield of this coax
- SW1 (UP) comes from j20 (GP14), SW2 (DOWN) from i21 (GP15). Their other pins go to the upper − rail

## Instrument settings

### Program

C / C++ (Pico SDK) is first, MicroPython second. Both output **7.0100 MHz** at start-up, and while SW1 or SW2 is held they move it by 100 Hz every 0.1 second.
Holding for 1 second raises the step to 1 kHz. The range is 7.000–7.450 MHz (the top is the shortwave broadcast band used for test reception). The frequency is printed in Hz on the USB serial.
In the C version, sending `u` or `d` over the serial moves it by 10 kHz.

**C/C++ (Pico SDK)**. `lo7mhz.c`. The build procedure is the same as in 9-16, with the libraries in `CMakeLists.txt` set to `pico_stdlib hardware_i2c`.

```c
#include <stdio.h>
#include <stdint.h>
#include "pico/stdlib.h"
#include "hardware/i2c.h"

#define SI5351   0x60          // I2C address
#define XTAL     25000000u     // the module's crystal
#define DIV      120u          // output divider (fixed at an even integer)
#define PLL_C    1000000u      // denominator c of the fraction
#define F_MIN    7000000
#define F_MAX    7450000
#define PIN_SDA  4
#define PIN_SCL  5
#define PIN_UP   14
#define PIN_DOWN 15

static void reg_write(uint8_t reg, const uint8_t *data, size_t n) {
    uint8_t buf[9] = {reg};
    for (size_t i = 0; i < n; i++) buf[1 + i] = data[i];
    i2c_write_blocking(i2c0, SI5351, buf, n + 1, false);
}

static void reg1(uint8_t reg, uint8_t value) { reg_write(reg, &value, 1); }

// convert the ratio a + b/c to P1, P2, P3 and write 8 bytes from reg
static void write_divider(uint8_t reg, uint32_t a, uint32_t b, uint32_t c) {
    uint32_t fl = (uint32_t)((uint64_t)128 * b / c);
    uint32_t p1 = 128 * a + fl - 512, p2 = 128 * b - c * fl, p3 = c;
    uint8_t d[8] = {(uint8_t)(p3 >> 8), (uint8_t)p3, (uint8_t)((p1 >> 16) & 3), (uint8_t)(p1 >> 8), (uint8_t)p1,
                    (uint8_t)(((p3 >> 12) & 0xF0) | ((p2 >> 16) & 0x0F)), (uint8_t)(p2 >> 8), (uint8_t)p2};
    reg_write(reg, d, 8);
}

// rewrite only PLL A. Returns the frequency actually output (Hz)
static double set_freq(uint32_t f) {
    uint64_t vco = (uint64_t)f * DIV;                   // 841.2 MHz for 7.01 MHz
    uint32_t a = (uint32_t)(vco / XTAL);
    uint32_t b = (uint32_t)(vco % XTAL) / (XTAL / PLL_C);
    write_divider(26, a, b, PLL_C);
    return (double)XTAL * (a + (double)b / PLL_C) / DIV;
}

static void si5351_init(uint32_t f) {
    reg1(3, 0xFF);                    // stop all outputs
    reg1(17, 0x80);                   // power down CLK1 and CLK2
    reg1(18, 0x80);
    reg1(183, 0xD2);                  // crystal load capacitance 10 pF
    write_divider(42, DIV, 0, 1);     // CLK0 divider = 120
    set_freq(f);
    reg1(16, 0x4C);                   // CLK0: PLL A, integer divider, 2 mA
    reg1(177, 0xA0);                  // PLL reset (only at start-up)
    reg1(3, 0xFE);                    // output CLK0 only
}

int main(void) {
    stdio_init_all();
    i2c_init(i2c0, 100 * 1000);
    gpio_set_function(PIN_SDA, GPIO_FUNC_I2C);
    gpio_set_function(PIN_SCL, GPIO_FUNC_I2C);
    for (uint pin = PIN_UP; pin <= PIN_DOWN; pin++) {
        gpio_init(pin);
        gpio_set_dir(pin, GPIO_IN);
        gpio_pull_up(pin);            // L when pressed
    }

    int32_t f = 7010000;
    int held = 0;                     // how many times it has been held (every 0.1 s)
    si5351_init((uint32_t)f);
    printf("%.1f\n", set_freq((uint32_t)f));
    while (true) {
        int dir = (gpio_get(PIN_UP) ? 0 : 1) - (gpio_get(PIN_DOWN) ? 0 : 1);
        int32_t step = dir * (held >= 10 ? 1000 : 100);
        held = dir ? held + 1 : 0;
        int c = getchar_timeout_us(0);
        if (c == 'u') step += 10000;
        if (c == 'd') step -= 10000;
        if (step) {
            f += step;
            if (f < F_MIN) f = F_MIN;
            if (f > F_MAX) f = F_MAX;
            printf("%.1f\n", set_freq((uint32_t)f));
        }
        sleep_ms(100);
    }
}
```

**MicroPython**. Controlled by the buttons only (input from the serial is left out).

```python
from machine import Pin, I2C
import time

SI5351 = 0x60
XTAL = 25_000_000                 # the module's crystal
DIV = 120                         # output divider (fixed at an even integer)
PLL_C = 1_000_000                 # denominator c of the fraction
F_MIN, F_MAX = 7_000_000, 7_450_000

i2c = I2C(0, sda=Pin(4), scl=Pin(5), freq=100_000)
up = Pin(14, Pin.IN, Pin.PULL_UP)     # 0 when pressed
down = Pin(15, Pin.IN, Pin.PULL_UP)

def reg1(reg, value):
    i2c.writeto_mem(SI5351, reg, bytes([value]))

def write_divider(reg, a, b, c):      # convert a + b/c to P1, P2, P3 and write 8 bytes
    fl = 128 * b // c
    p1, p2, p3 = 128 * a + fl - 512, 128 * b - c * fl, c
    i2c.writeto_mem(SI5351, reg, bytes([
        (p3 >> 8) & 0xFF, p3 & 0xFF, (p1 >> 16) & 3, (p1 >> 8) & 0xFF, p1 & 0xFF,
        ((p3 >> 12) & 0xF0) | ((p2 >> 16) & 0x0F), (p2 >> 8) & 0xFF, p2 & 0xFF]))

def set_freq(f):                      # rewrite only PLL A. Returns the frequency actually output
    vco = f * DIV
    a = vco // XTAL
    b = (vco % XTAL) // (XTAL // PLL_C)
    write_divider(26, a, b, PLL_C)
    return XTAL * (a + b / PLL_C) / DIV

def si5351_init(f):
    reg1(3, 0xFF)                     # stop all outputs
    reg1(17, 0x80)                    # power down CLK1 and CLK2
    reg1(18, 0x80)
    reg1(183, 0xD2)                   # crystal load capacitance 10 pF
    write_divider(42, DIV, 0, 1)      # CLK0 divider = 120
    set_freq(f)
    reg1(16, 0x4C)                    # CLK0: PLL A, integer divider, 2 mA
    reg1(177, 0xA0)                   # PLL reset (only at start-up)
    reg1(3, 0xFE)                     # output CLK0 only

f = 7_010_000
held = 0
si5351_init(f)
print("%.1f" % set_freq(f))
while True:
    d = (1 - up.value()) - (1 - down.value())
    step = d * (1000 if held >= 10 else 100)
    held = held + 1 if d else 0
    if step:
        f = min(max(f + step, F_MIN), F_MAX)
        print("%.1f" % set_freq(f))
    time.sleep_ms(100)
```

**Not yet tested on hardware.** On a PC model it was checked that the frequency worked back from the registers written matches the values in the table ("Verification with the program" below).

### Getting 700 Hz with the AD3

Before connecting the antenna, use the AD3 signal generator (Wavegen) in place of a "station".

1. Screw a **50 Ω termination** (the LOAD of the VNA calibration kit) onto J1. It becomes the 50 Ω in place of the antenna
2. Clip W1 onto the `W1` hole (the end of R4). R4 (5.1 kΩ) and the termination make an attenuator of about −40 dB; converted to a 50 Ω source, the EMF is 1/108 of W1
3. Clip Scope 1+ onto `1+` (the L and R wire of J3), and 1− and GND onto `GND`. Connect headphones or a 33 Ω resistor to J3
4. Leave the local oscillator at 7.0100 MHz (as it starts up) and set W1 as in the table below. VR1 fully clockwise (maximum)

| Item | Setting | Reason |
| --- | --- | --- |
| Wavegen W1 | Sine, **7.0107 MHz**, amplitude 10 mV, offset 0 V | 700 Hz above the local oscillator. The EMF is 92.5 µV (amplitude) |
| Scope time base | 500 µs/div | one period of 700 Hz (1.43 ms) is a little under 3 divisions |
| Scope CH1 | 100 mV/div, AC coupling | the output is about 0.50 Vpp |
| trigger | CH1 rising, 0 V | — |
| Measurements | Peak-to-Peak, Frequency | the quantities of "Values to check" |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/scope/05-direct-conversion.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 Audio out (CH1), W1 7.0107 MHz 10 mV, 0.50 Vpp
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 700Hz 0.252V, range: 100mV/div}
cursors: [0, 1.4286ms]
measure: [vpp, freq]
```

</details>

Fig. 5 is calculated: with W1 at 7.0107 MHz and 10 mV, the audio output (CH1) is 700 Hz at 0.50 Vpp.

- Turn TC1 to where the amplitude is largest (if it was tuned with the VNA in 6-3, it is almost there already)
- With W1 at 7.0093 MHz (700 Hz below the local oscillator), the same 700 Hz comes out. On 7.0100 MHz the tone disappears (zero beat)
- The AD3 and the Si5351A have separate crystals, so the pitch may be off by a few tens of Hz (taking both errors as ±10 ppm, up to ±140 Hz at 7 MHz; estimate)

### Connecting the antenna and listening

Remove the termination and the AD3, and connect the wire antenna of [6-2](02-wire-antenna.md) to J1.

- **Check first with shortwave broadcasts.** Hold SW1 to raise the local oscillator to 7.2–7.45 MHz. An AM broadcast station sends its carrier continuously, so
  as you approach it you hear a "beep", and with the local oscillator on the carrier (zero beat) you hear the voice. A little off, the voice is muddy. If you hear this, the receiver works
- **CW is at 7.000–7.030 MHz.** Move the local oscillator in 100 Hz steps to where the keyed "beep, beep-beep" tone is about 700 Hz
- At night strong broadcast stations distort the sound. Turn VR1 down

## Values to check

Calculated values. The SA612 conversion gain is 17 dB (datasheet typical; minimum 14 dB), the audio stage the 43.55 dB of 6-4 (700 Hz). **Not built on hardware (not measured).**

| Measure | Expected value |
| --- | --- |
| first line on the serial | 7010000.0 (Hz) |
| press SW1 once (0.1 second) | 7010100.0 |
| frequency resolution | 0.21 Hz (25 MHz ÷ 1,000,000 ÷ 120) |
| local oscillator at J2 (seen on AD3 2+) | square wave of about 3.3 Vpp, 7.0100 MHz |
| local oscillator at OSC_B | 0.30 Vpp (0.38 Vpp for the fundamental) |
| DC at pin 8 of U1 | about 4.76 V (a drop of 2.4 mA × 100 Ω) |
| IN_A with W1 at 7.0107 MHz, 10 mV | 237 µV (amplitude) |
| audio output then (Fig. 5) | **700 Hz, 0.50 Vpp** (amplitude 252 mV) |
| with W1 at 7.0093 MHz | the same 700 Hz, the same size |
| with W1 at 7.0150 MHz | 5 kHz. Outside the audio stage's bandwidth, about 13 dB smaller than at 700 Hz (from the 1.13 kHz corner of 6-4) |

**Estimate of sensitivity.** The gain from the EMF of a 50 Ω source to the audio output is the tuned circuit's voltage step-up 8.2 dB + conversion gain 17 dB + audio stage 43.55 dB = **68.7 dB (about 2,700 times)**.
A station with an EMF of 1 µV becomes 2.7 mV at the output, loud enough to hear on 32 Ω headphones in a quiet room (estimate).
At 7 MHz the external noise picked up by the antenna is larger than the receiver noise, so this sensitivity is enough. What is lacking is selectivity.

- The conversion gain moves by about ±3 dB with the individual IC and the local oscillator level. An output of 0.35–0.7 Vpp is right (rough guide)
- The local oscillator is a square wave, so there is also a sensitivity of −9.5 dB near the 3rd harmonic, 21.03 MHz (calculated). The tuned circuit cuts this by about 24 dB (the single tuned circuit of 6-3 with Q 5.4; estimate)

### Common faults

| Symptom | Cause | Fix |
| --- | --- | --- |
| the same broadcast is heard wherever you tune | a strong medium-wave or shortwave broadcast is detected directly in the SA612 | turn VR1 down. Retune TC1. Shorten the antenna |
| a "hum" (its pitch does not change when the local oscillator moves) | supply ripple, or GND coupling | power the USB from a power bank. Check that C8 and C9 are 10 nF (6-4) |
| a muddy "hum" only when tuned to a station | leaked local oscillator is modulated by the power wiring and comes back (peculiar to direct conversion) | move the antenna away from the power wiring. Put the receiver section in a metal box |
| a "buzz" or "warble" | digital noise from the Pico 2 and USB | move the Pico 2 away from the receiver section and antenna. Disconnect it from the PC and run it on a battery |
| tapping the board makes a "clunk" | vibration of parts becomes electricity in the high-gain audio stage (microphonics) | fix T1 and C1 to the board. Keep wiring short |
| oscillation with a low "pop-pop" | feedback through the supply (motorboating) | check R1, C5 and C12. Check the battery is not run down |
| a "hiss" but no stations | no local oscillator arriving | look at the square wave at J2. The serial output, the module wiring |

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| U1 | SA612A (NE612 and NE602 are the same) | mixer. DIP 8 pins. If only a surface-mount part is available, mount it on a breakout board |
| U2 | LM386N-1 | audio stage. Same as 6-4 |
| U3 | Raspberry Pi Pico 2 | sets the local oscillator. Powered from USB |
| M1 | Si5351A module (Adafruit 2045, with 25 MHz crystal, I2C address 0x60) | the 7 pins, from the left of the print, are 0 (CLK0), 1 (CLK1), 2 (CLK2), SCL, SDA, GND, VIN (checked against Adafruit's board data). The board has a 3.3 V regulator and I2C level shifting, and VIN takes 3–5 V, so it runs on the Pico 2's 3.3 V (Adafruit's description). A purple compatible board with the same order (CJMCU-5351) is also fine. Akizuki's AE-Si5351A-B has 8 pins in a different order, and its supply is 3.3 V only |
| T1 | T37-2 with φ0.3 mm UEW, secondary 32 turns and link 4 turns | same as 6-3 (about 4.1 µH) |
| C1 | 100 pF (C0G, marked 101) | tuning |
| TC1 | trimmer capacitor, max 50 pF | trimming the tuning. About 123 pF in total at 7.1 MHz |
| C2 | 10 nF (103) | takes IN_B to GND for AC |
| C3 | 1 nF (102) | local oscillator coupling |
| C4, C13 | 100 nF (104) | supply bypass capacitors |
| C5, C10, C11 | 10 µF 16 V (electrolytic) | U1 supply, LM386 gain (pin 1 is +), BYPASS |
| C7 | 47 nF (473) | between OUT_A and OUT_B. Cuts the high side |
| C8, C9 | 10 nF (103) | coupling. Cut the low side |
| C12 | 100 µF 16 V (electrolytic) | LM386 supply |
| C14 | 47 nF (473) | Zobel |
| C15 | 220 µF 10 V (electrolytic) | blocks the DC of the output |
| R1 | 100 Ω | separates the SA612 supply |
| R2, R3 | 1 kΩ, 100 Ω | local oscillator attenuation |
| R4 | 5.1 kΩ | test input. About −40 dB together with the 50 Ω termination |
| R5 | 10 Ω | Zobel |
| VR1 | 1 kΩ (B taper) | RF volume control |
| SW1, SW2 | tactile switch | UP, DOWN |
| J1, J2 | SMA connector (female, edge-mount) | antenna, local oscillator |
| J3 | 3.5 mm stereo mini jack breakout kit (Akizuki AE-PHONE-JACK-DIP) | 32 Ω headphones |
| J4 | USB-C power breakout board | 5 V. A type with 5.1 kΩ on CC built in |
| termination | SMA 50 Ω | fitted to J1 only when testing |
| power supply | 5 V | the default supply. The local oscillator side uses the Pico 2's 3.3 V |

- The 51 Ω of the chapter's standard attenuator (5.1 kΩ + 51 Ω) is doubled by the 50 Ω termination fitted to J1. Leaving a 51 Ω on the board would throw away half the antenna signal when listening
- The Zobel (R5, C14) is placed after the output capacitor C15 for the convenience of the board wiring (in 6-4 it is before). 220 µF is the same as a short at high frequencies, so it works the same

## Verification with LTspice

This exercise is **outside the scope of SPICE**: there are no models for the SA612 and the Si5351A. The tuned circuit was run in LTspice in 6-3 and the audio stage in 6-4, so
here the remaining numbers were checked by arithmetic (Python) and an ideal multiplier (square-wave local oscillator × sine signal). `sim/05-direct-conversion.py`.

<details><summary>Results table</summary>

| What is checked | Value in the text | Arithmetic | Verdict |
| --- | --- | --- | --- |
| a, b for 7.0100 MHz and the output frequency | a = 33, b = 648,000, 7010000.0 Hz | the same (P1 = 3794, P2 = 944000) | Agrees |
| resolution, b for 100 Hz | 0.21 Hz, 480 | 0.2083 Hz, 480 | Agrees |
| f<sub>VCO</sub> for 7.000–7.450 MHz | 840–894 MHz | 840.0–894.0 MHz | Agrees |
| local oscillator attenuation | 0.30 Vpp, fundamental 0.38 Vpp | 0.300 Vpp, 0.382 Vpp | Agrees |
| test EMF and IN_A | 92.5 µV, 237 µV | 92.5 µV, 237 µV | Agrees |
| audio output | 0.50 Vpp (amplitude 252 mV) | 252 mV | Agrees |
| 700 Hz above and below the local oscillator | the same 700 Hz, the same size | 0.6366 and 0.6366 (ideal value 2/π) | Agrees |
| sensitivity at the 3rd harmonic | −9.5 dB | −9.5 dB | Agrees |
| a signal 5 kHz from the local oscillator | does not appear at 700 Hz | −100 dB or less | Agrees |

</details>

Not checked: the real conversion gain and noise of the SA612, local oscillator leakage, Pico 2 noise, and direct detection by strong broadcast stations. All are settled by listening to the real thing.

## Verification with the program

The programs in the text were run on a PC, and the frequency worked back from the registers written over I2C was compared with the table (`npm run pico:test`). **Not yet tested on hardware.**

| What was looked at | Result | Tool |
| --- | --- | --- |
| I2C settings | 100 kHz, GP4 SDA, GP5 SCL, address 0x60 | C: Pico SDK mock, MicroPython: `machine` stub |
| frequency output at start-up | 7010000.0 Hz (worked back from the PLL A and CLK0 divider registers). Only CLK0 is output, with divider 120 | same |
| holding SW1 | +100 Hz every 0.1 second 10 times, then +1 kHz | same |
| holding SW2 | stops at 7.000 MHz (the bottom end) | same |
| serial `u`, `d` (C version) | +10 kHz, −10 kHz | C: Pico SDK mock |
| PLL reset | only once, at start-up | C: Pico SDK mock |

Not looked at: the real output of the Si5351A (waveform, level, jitter), button bounce, and the behavior when I2C gets no response

## Sources

Original work. Connecting the differential outputs of the SA612 directly to the two inputs of the LM386 is a widely used standard form, starting with G3RJV's Sudden receiver (the figures and values were redrawn).
The PLL and divider ranges of the Si5351A are from the [Skyworks Si5351A/B/C datasheet](https://www.skyworksinc.com/-/media/Skyworks/SL/documents/public/data-sheets/Si5351-B.pdf),
the P1, P2, P3 formulas and register numbers from [AN619 (Si5351 register guide)](https://www.skyworksinc.com/-/media/Skyworks/SL/documents/public/application-notes/AN619.pdf),
the module pins from [Adafruit's description of the Si5351A Clock Generator Breakout](https://learn.adafruit.com/adafruit-si5351-clock-generator-breakout),
the LM386 from the [TI LM386 datasheet](https://www.ti.com/lit/ds/symlink/lm386.pdf),
the Pico 2 pins from the [Raspberry Pi Pico 2 datasheet](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf),
and MicroPython I2C from the [machine.I2C documentation](https://docs.micropython.org/en/latest/library/machine.I2C.html).
The conversion gain, input and output resistances and local oscillator level of the SA612A are from NXP's SA612A datasheet (the official URL has moved, so search by part number).
An explanation of the method is in [Direct-conversion receiver (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ダイレクトコンバージョン受信機).
