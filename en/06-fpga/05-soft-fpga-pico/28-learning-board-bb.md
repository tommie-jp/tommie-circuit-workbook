---
book: fpga
chapter: 5
id: 5-28
title: Building a learning board on breadboards — four 7-segment digits, 8 LEDs and 8 switches
tier: 200
source: 自作 (入出力の並びは Digilent Basys 3 を参考にした)
board: BB
device: PICO
ja: 625c03b8551694134478a0cec09eacadf0531557
---

# 5-28 Building a learning board on breadboards — four 7-segment digits, 8 LEDs and 8 switches

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes lint, and the Pico 2 program was built as far as the `.uf2`.
> The main loop was moved to a PC and checked with a model of the two 74HC595 stages ("Verification by simulation").
> The currents, the brightness and the SPI waveforms are calculated or expected values, not measured ones.

An FPGA learning board (such as the Digilent Basys 3) carries switches, LEDs, push buttons and a 7-segment display, so Verilog can be tried by hand as soon as it is written.
This exercise gives the Soft-FPGA of the Pico 2 the same things. Here it is built on breadboards and every input and output is checked; the next exercise, 5-29, moves it to a perfboard.

| Input / output | Qty | Connection | GPIO |
| --- | --- | --- | --- |
| LED | 8 | direct (330 Ω) | GP2–GP9 |
| Slide switch | 4 | to GND, internal pull-up | GP10–GP13 |
| Push button | 4 | to GND, internal pull-up | GP14–GP17 |
| 7-segment display, 4 digits | 1 | two 74HC595 stages (3 wires) | GP18–GP20 |
| USB serial | — | USB of the Pico 2 (5-14) | no wiring |

Connecting everything directly would take 12 + 8 + 4 + 4 = 28 wires, more than the GPIO pins of the Pico 2 (26). So only the 7-segment display is hidden behind the 74HC595s.
The Verilog side keeps its 12 lines, `seg` and `dig`, and does not know about the shift registers (the same idea as "Verilog does not know the pin numbers" in 5-3).
Pull-downs are not used for the switches (RP2350-E9, see 5-3).

## Schematic

Fig. 1 is the Pico 2 and the directly connected inputs and outputs, and Fig. 2 the drive of the 7-segment display. Terminals with the same name are connected.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/28-learning-board-bb-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Pico 2 with 8 LEDs, switches and buttons to GND
parts:
  U1: pico2 6,6 mirror
  R7: resistor 9.6,6.8 9.6,8.2 330
  D7: led 9.6,8.2 9.6,9.6
  GL7: ground 9.6,9.6
  R6: resistor 10.8,6.4 10.8,7.8 330
  D6: led 10.8,7.8 10.8,9.2
  GL6: ground 10.8,9.2
  R5: resistor 12,6 12,7.4 330
  D5: led 12,7.4 12,8.8
  GL5: ground 12,8.8
  R4: resistor 13.2,5.6 13.2,7 330
  D4: led 13.2,7 13.2,8.4
  GL4: ground 13.2,8.4
  R3: resistor 14.4,4.8 14.4,6.2 330
  D3: led 14.4,6.2 14.4,7.6
  GL3: ground 14.4,7.6
  R2: resistor 15.6,4.4 15.6,5.8 330
  D2: led 15.6,5.8 15.6,7.2
  GL2: ground 15.6,7.2
  R1: resistor 16.8,4 16.8,5.4 330
  D1: led 16.8,5.4 16.8,6.8
  GL1: ground 16.8,6.8
  R0: resistor 18,3.6 18,5 330
  D0: led 18,5 18,6.4
  GL0: ground 18,6.4
  SW0: port 8.6,7.6
  SW1: port 8.6,8
  SW2: port 8.6,8.4
  SW3: port 8.6,8.8
  BTN0: port 8.6,9.6
  BTN1: port 8.6,10
  BTN2: port 3.4,10
  BTN3: port 3.4,9.6
  SRCLK: port 3.4,8.8
  SER: port 3.4,8.4
  RCLK: port 3.4,8
  V0: vcc 2.2,2.6 3.3V
  G0: ground 1.4,11
  SW0: port 2,12.6
  S0: slide-switch 2,13.6 r90
  GS0: ground 2.25,15
  SW1: port 4,12.6
  S1: slide-switch 4,13.6 r90
  GS1: ground 4.25,15
  SW2: port 6,12.6
  S2: slide-switch 6,13.6 r90
  GS2: ground 6.25,15
  SW3: port 8,12.6
  S3: slide-switch 8,13.6 r90
  GS3: ground 8.25,15
  BTN0: port 11,12.6
  B0: button 11,12.6 11,14.4
  GB0: ground 11,14.4
  BTN1: port 13,12.6
  B1: button 13,12.6 13,14.4
  GB1: ground 13,14.4
  BTN2: port 15,12.6
  B2: button 15,12.6 15,14.4
  GB2: ground 15,14.4
  BTN3: port 17,12.6
  B3: button 17,12.6 17,14.4
  GB3: ground 17,14.4
wires:
  - U1.GP9 -- 9.6,6.8
  - U1.GP8 -- 10.8,6.4
  - U1.GP7 -- 12,6
  - U1.GP6 -- 13.2,5.6
  - U1.GP5 -- 14.4,4.8
  - U1.GP4 -- 15.6,4.4
  - U1.GP3 -- 16.8,4
  - U1.GP2 -- 18,3.6
  - U1.GP10 -- 8.6,7.6
  - U1.GP11 -- 8.6,8
  - U1.GP12 -- 8.6,8.4
  - U1.GP13 -- 8.6,8.8
  - U1.GP14 -- 8.6,9.6
  - U1.GP15 -- 8.6,10
  - U1.GP16 -- 3.4,10
  - U1.GP17 -- 3.4,9.6
  - U1.GP18 -- 3.4,8.8
  - U1.GP19 -- 3.4,8.4
  - U1.GP20 -- 3.4,8
  - U1.3V3 -| 2.2,2.6
  - U1.GND28 -| 1.4,11
  - 2,12.6 -- S0.in
  - S0.1 |- 2.25,15
  - 4,12.6 -- S1.in
  - S1.1 |- 4.25,15
  - 6,12.6 -- S2.in
  - S2.1 |- 6.25,15
  - 8,12.6 -- S3.in
  - S3.1 |- 8.25,15
style:
  pitch: 1.2
```

</details>

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/28-learning-board-bb-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Two 74HC595s, U3 selects the digit, U2 the segments
parts:
  SER: port 3.4,4.5
  SRCLK: port 3.4,5
  RCLK: port 3.4,5.5
  U3: ic 7,5 74HC595
  V3: vcc 7,1.8 3.3V
  G3: ground 7,8.4
  DRV1: port 10.4,3.5
  DRV2: port 10.4,4
  DRV3: port 10.4,4.5
  DRV4: port 10.4,5
  SER2: port 10.4,7
  SER2: port 3.4,12.5
  SRCLK: port 3.4,13
  RCLK: port 3.4,13.5
  U2: ic 7,13 74HC595
  V2: vcc 7,9.8 3.3V
  G2: ground 7,16.4
  SG: port 10.4,11
  SC: port 10.4,11.5
  SDP: port 10.4,12
  SD: port 10.4,12.5
  SE: port 10.4,13
  SA: port 10.4,13.5
  SF: port 10.4,14
  SB: port 10.4,14.5
  DS1: seg7x4 18.2,8.1 OSL40562-LR
  SA: port 12.4,1.6
  Ra: resistor 12.4,1.6 13.8,1.6 220
  SB: port 12.4,2.6
  Rb: resistor 12.4,2.6 13.8,2.6 220
  SC: port 12.4,3.6
  Rc: resistor 12.4,3.6 13.8,3.6 220
  SD: port 12.4,4.6
  Rd: resistor 12.4,4.6 13.8,4.6 220
  SE: port 12.4,5.6
  Re: resistor 12.4,5.6 13.8,5.6 220
  SF: port 12.4,6.6
  Rf: resistor 12.4,6.6 13.8,6.6 220
  SG: port 12.4,7.6
  Rg: resistor 12.4,7.6 13.8,7.6 220
  SDP: port 12.4,8.6
  Rdp: resistor 12.4,8.6 13.8,8.6 220
  DIG1: port 15,9.3
  DIG2: port 15,9.7
  DIG3: port 15,10.1
  DIG4: port 15,10.5
  DRV1: port 11.5,14.4
  RB1: resistor 11.5,14.4 12.8,14.4 1k
  Q1: npn 13.4,14.4 2SC1815
  DIG1: port 13.4,13
  GQ1: ground 13.4,15.8
  DRV2: port 15.3,14.4
  RB2: resistor 15.3,14.4 16.6,14.4 1k
  Q2: npn 17.2,14.4 2SC1815
  DIG2: port 17.2,13
  GQ2: ground 17.2,15.8
  DRV3: port 19.1,14.4
  RB3: resistor 19.1,14.4 20.4,14.4 1k
  Q3: npn 21,14.4 2SC1815
  DIG3: port 21,13
  GQ3: ground 21,15.8
  DRV4: port 22.9,14.4
  RB4: resistor 22.9,14.4 24.2,14.4 1k
  Q4: npn 24.8,14.4 2SC1815
  DIG4: port 24.8,13
  GQ4: ground 24.8,15.8
  AD:
    type: device
    at: 2,18.6
    label: AD3
    pins: [DIO0, DIO1, DIO2, GND]
    turn: mirror
  SRCLK: port 4.6,18.2
  SER: port 4.6,18.6
  RCLK: port 4.6,19
  GA: ground 4.6,20
wires:
  - U3.SER |- 3.4,4.5
  - U3.SRCLK |- 3.4,5
  - U3.RCLK |- 3.4,5.5
  - U3.VCC |- 7,1.8
  - U3.SRCLR |- 7.5,1.8
  - 7,1.8 -- 7.5,1.8
  - U3.GND |- 7,8
  - 7,8 -- 7,8.4
  - U3.OE |- 7.5,8
  - 7.5,8 -- 7,8
  - U3.QB |- 10.4,3.5
  - U3.QC |- 10.4,4
  - U3.QD |- 10.4,4.5
  - U3.QE |- 10.4,5
  - U3.QH' |- 10.4,7
  - U2.SER |- 3.4,12.5
  - U2.SRCLK |- 3.4,13
  - U2.RCLK |- 3.4,13.5
  - U2.VCC |- 7,9.8
  - U2.SRCLR |- 7.5,9.8
  - 7,9.8 -- 7.5,9.8
  - U2.GND |- 7,16
  - 7,16 -- 7,16.4
  - U2.OE |- 7.5,16
  - 7.5,16 -- 7,16
  - U2.QA |- 10.4,11
  - U2.QB |- 10.4,11.5
  - U2.QC |- 10.4,12
  - U2.QD |- 10.4,12.5
  - U2.QE |- 10.4,13
  - U2.QF |- 10.4,13.5
  - U2.QG |- 10.4,14
  - U2.QH |- 10.4,14.5
  - 13.8,1.6 -- 15.8,1.6 -- 15.8,6.1 -- DS1.a
  - 13.8,2.6 -- 15.6,2.6 -- 15.6,6.5 -- DS1.b
  - 13.8,3.6 -- 15.4,3.6 -- 15.4,6.9 -- DS1.c
  - 13.8,4.6 -- 15.2,4.6 -- 15.2,7.3 -- DS1.d
  - 13.8,5.6 -- 15,5.6 -- 15,7.7 -- DS1.e
  - 13.8,6.6 -- 14.8,6.6 -- 14.8,8.1 -- DS1.f
  - 13.8,7.6 -- 14.6,7.6 -- 14.6,8.5 -- DS1.g
  - 13.8,8.6 -- 14.4,8.6 -- 14.4,8.9 -- DS1.dp
  - DS1.DIG1 -- 15,9.3
  - DS1.DIG2 -- 15,9.7
  - DS1.DIG3 -- 15,10.1
  - DS1.DIG4 -- 15,10.5
  - 12.8,14.4 -- Q1.B
  - 13.4,13 -- Q1.C
  - Q1.E -- 13.4,15.8
  - 16.6,14.4 -- Q2.B
  - 17.2,13 -- Q2.C
  - Q2.E -- 17.2,15.8
  - 20.4,14.4 -- Q3.B
  - 21,13 -- Q3.C
  - Q3.E -- 21,15.8
  - 24.2,14.4 -- Q4.B
  - 24.8,13 -- Q4.C
  - Q4.E -- 24.8,15.8
  - AD.DIO0 -- 4.6,18.2
  - AD.DIO1 -- 4.6,18.6
  - AD.DIO2 -- 4.6,19
  - AD.GND -| 4.6,20
style:
  pitch: 1.2
```

</details>

- The chain is `SER` → U3 → `SER2` → U2. The 8 bits sent first pass through U3 and stay in U2
- The 8 outputs of U2 go to the segments through 220 Ω. Which output drives which segment was chosen so that the wires rarely cross in the wiring diagram below (Table 1)
- QB–QE of U3 go through 1 kΩ to the bases of the 2SC1815s. Each transistor takes the common cathode of a digit to GND (the same as 2-15)
- On both 74HC595s, SRCLR is tied to +3.3 V and OE to GND (the same as 7-18)
- Each slide switch has its common (C) on the Pico 2 pin and terminal 1 on GND; terminal 2 is left open. Sliding it to the terminal 1 side turns it ON

| Table 1 | QA | QB | QC | QD | QE | QF | QG | QH |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| U2 (segments) | g | c | dp | d | e | a | f | b |
| U3 (digits) | — | DIG1 | DIG2 | DIG3 | DIG4 | — | — | — |

## Parts

| Part | Value, part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | Runs the Soft-FPGA. Powered from USB |
| U2, U3 | 74HC595 (16-pin DIP) | 2 | Drive the 7-segment display |
| DS1 | OSL40562-LR (0.56 inch, 4 digits, common cathode, red) | 1 | Display |
| Q1–Q4 | 2SC1815 (NPN) | 4 | Take the digit cathodes to GND |
| D0–D7 | 5 mm LED, red | 8 | `led[0]`–`led[7]` |
| R0–R7 | 330 Ω (E24), 1/4 W | 8 | Set the LED current |
| Ra–Rg, Rdp | 220 Ω (E24), 1/4 W | 8 | Set the segment current |
| RB1–RB4 | 1 kΩ (E24), 1/4 W | 4 | Set the base current |
| S0–S3 | slide switch (3 pins) | 4 | `sw[0]`–`sw[3]` |
| B0–B3 | tactile switch, 6 mm | 4 | `btn[0]`–`btn[3]` |
| — | breadboard (full, 63 columns) | 2 | |
| AD | Analog Discovery 3 | 1 | Measures 3 lines with Logic |

- The supply is **3.3 V**, not the default 5 V (do not put 5 V on a Pico 2 pin; see 0-3). The supply voltage range of the 74HC595 is 2 V to 6 V
- The LED current is (3.3 − 2.0) ÷ 330 ≈ 3.9 mA, and 31 mA for 8 (calculated values, with the forward voltage taken as 2.0 V)
- The segment current is (3.3 − 2.0) ÷ 220 ≈ 5.9 mA. At most 47 mA of one digit gathers in its transistor. Each digit has a duty cycle of 1/4, so the average per segment is about 1.5 mA (calculated values)
- The base current is (3.3 − 0.7) ÷ 1 k ≈ 2.6 mA. Passing 47 mA needs a current gain of 18, which is within the range of the 2SC1815 (calculated value)

## Wiring diagram

The circuit is split over two breadboards. The first holds the Pico 2 and the directly connected inputs and outputs, the second the drive of the 7-segment display. The only wires between the boards are the 3 signals `SER`, `SRCLK` and `RCLK` and the power supply.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/28-learning-board-bb.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Built on two breadboards
board: full
sheets:
  - name: io
    points:
      ser: b18
      srclk: a19
      rclk: a17
    parts:
      U1: pico2 @ h3
      B0: button @ e33
      B1: button @ e30
      B2: button @ e27
      B3: button @ e24
      S0: slide-switch c45(1) c46(C) c47(2)
      S1: slide-switch c42(1) c43(C) c44(2)
      S2: slide-switch c39(1) c40(C) c41(2)
      S3: slide-switch c36(1) c37(C) c38(2)
      R0: resistor e63 f63 330
      D0: led a63(A) -t63(K) i=3.9mA vf=2.0V
      R1: resistor e61 f61 330
      D1: led a61(A) -t61(K) i=3.9mA vf=2.0V
      R2: resistor e59 f59 330
      D2: led a59(A) -t59(K) i=3.9mA vf=2.0V
      R3: resistor e57 f57 330
      D3: led a57(A) -t57(K) i=3.9mA vf=2.0V
      R4: resistor e55 f55 330
      D4: led a55(A) -t55(K) i=3.9mA vf=2.0V
      R5: resistor e53 f53 330
      D5: led a53(A) -t53(K) i=3.9mA vf=2.0V
      R6: resistor e51 f51 330
      D6: led a51(A) -t51(K) i=3.9mA vf=2.0V
      R7: resistor e49 f49 330
      D7: led a49(A) -t49(K) i=3.9mA vf=2.0V
    wires:
      - b7 -- +t7 red
      - a5 -- -t5 black
      - a35 -- -t35 black
      - a32 -- -t32 black
      - a29 -- -t29 black
      - a26 -- -t26 black
      - a21 -- g24 green [h40, v160]
      - b22 -- h27 green [h10, v160]
      - i22 -- i30 green
      - j21 -- j33 green
      - a45 -- -t45 black
      - f46 -- e46 blue
      - j16 -- j46 blue [v29, h600]
      - a42 -- -t42 black
      - f43 -- e43 blue
      - j17 -- j43 blue [v22, h520]
      - a39 -- -t39 black
      - f40 -- e40 blue
      - j18 -- j40 blue [v15, h440]
      - a36 -- -t36 black
      - f37 -- e37 blue
      - j19 -- j37 blue [v8, h360]
      - j6 -- j63 orange [v73, h1140]
      - j7 -- j61 yellow [v68, h1080]
      - j8 -- j59 orange [v63, h1020]
      - j9 -- j57 yellow [v58, h960]
      - j11 -- j55 orange [v53, h880]
      - j12 -- j53 yellow [v48, h820]
      - j13 -- j51 orange [v43, h760]
      - j14 -- j49 yellow [v38, h700]
  - name: 7seg
    points:
      ser2: d4
      rclk2: c6
      srclk2: b7
    parts:
      U3: dip16 @ e2 74HC595
      U2: dip16 @ e12 r180 74HC595
      DS1: seg7x4 @ c39
      Rc: resistor e26 f26 220 cap=above:-0.8,0
      Rdp: resistor e27 f27 220 cap=below:-0.8,0
      Rd: resistor e28 f28 220 cap=above:0.8,0
      Re: resistor e29 f29 220 cap=below:0.8,0
      Rg: resistor i18 i22 220
      Ra: resistor a35 a40 220 cap=above
      Rf: resistor b36 b41 220 cap=below
      Rb: resistor b44 b48 220 cap=above
      Q4: transistor d52(B) d53(C) d54(E) 
      RB4: resistor e52 f52 1k cap=below:0.3,0
      Q3: transistor d55(B) d56(C) d57(E) 
      RB3: resistor e55 f55 1k cap=below:0.3,0
      Q2: transistor d58(B) d59(C) d60(E) 
      RB2: resistor e58 f58 1k cap=below:0.3,0
      Q1: transistor d61(B) d62(C) d63(E) 
      RB1: resistor e61 f61 1k cap=below:0.3,0
      AD:
        type: device
        at: top
        label: AD3 Logic
        pins: [DIO1, DIO2, DIO0, GND]
    wires:
      - a2 -- +t2 red
      - a8 -- +t8 red
      - a5 -- -t5 black
      - j9 -- -b9 black
      - a12 -- -t12 black
      - j13 -- +b13 red
      - j19 -- +b19 red
      - j16 -- -b16 black
      - c7 -- g14 brown [h60, v110, h20]
      - d6 -- h15 gray [h100, v110, h60]
      - b9 -- i17 purple [h50, v170, h110]
      - d19 -- d26 yellow [h140]
      - c18 -- c27 yellow [h180]
      - b17 -- b28 yellow [h220]
      - a16 -- a29 yellow [h260]
      - i29 -- i39 yellow
      - j28 -- j40 yellow
      - j27 -- j41 yellow [v12]
      - j26 -- j42 yellow [v20]
      - j22 -- j43 yellow [v28]
      - a15 -- b35 orange [v-62, h400]
      - a14 -- a36 orange [v-68, h440]
      - a13 -- a48 orange [v-74, h700]
      - a54 -- -t54 black
      - a57 -- -t57 black
      - a60 -- -t60 black
      - a63 -- -t63 black
      - e53 -- f53 white
      - j53 -- j44 white [v12]
      - a56 -- a43 white [v-42, h-260]
      - a59 -- a42 white [v-48, h-340]
      - a62 -- a39 white [v-54, h-460]
      - j5 -- j52 green [v62, h940]
      - j4 -- j55 green [v68, h1020]
      - j3 -- j58 green [v74, h1100]
      - j2 -- j61 green [v80, h1180]
      - AD.DIO1 -- a4 green
      - AD.DIO2 -- a6 green
      - AD.DIO0 -- a7 green
      - AD.GND -- -t10 black
links:
  - io.ser 7seg.ser2 purple
  - io.srclk 7seg.srclk2 brown
  - io.rclk 7seg.rclk2 gray
  - io.+t 7seg.+t 7seg.+b
  - io.-t 7seg.-t 7seg.-b
```

</details>

- First board: the Pico 2 is plugged in at `@ h3` with its USB connector on the left. GP2–GP13 of the lower row run around the bottom of the breadboard to the right, nested so that the wires do not cross
- The LEDs go from row a to the − rail, and each resistor crosses the gap in the same column. From the left they are `led[7]` to `led[0]`, the same order as reading the number
- The common (C) of each slide switch is fed from the lower half by a short blue wire across the gap
- The push buttons have GND on the upper side and the signal on the lower side. Only GP16 and GP17 are in the upper row of the Pico 2, so their wires go around its right end to the lower half
- Second board: U3 on the left is the first stage and U2 on the right the second. The orange wires are segments a, f and b, running along the top of the breadboard into the upper row of the 7-segment display
- The bottom rails of the second board are joined to the top rails by the wires on the left of the figure
- The total current is about 80 mA (calculated value) and the fastest signal is 1 MHz. This is within the range of a breadboard (3 MHz or less)

## Verilog

There are two files: `board_test.v` (written in this exercise) and `seg7_decoder.v` (1-8).

```verilog
// board_test.v: checks every input and output of the learning board
//   LED      : the lower 4 copy the slide switches, the upper 4 the push buttons
//   7-segment: digit k shows the presses of BTNk (hex 0 to F). The point (dp) is SWk
module board_test (
    input  wire       clk,       // 1 kHz (the timer of 5-7)
    input  wire       rst,
    input  wire [3:0] sw,        // 1 = ON
    input  wire [3:0] btn,       // 1 = pressed
    output wire [7:0] led,       // 1 = lit
    output wire [7:0] seg,       // {dp, g, f, e, d, c, b, a}. 1 = lit
    output wire [3:0] dig,       // only the digit at 1 lights. dig[3] is the leftmost
    output reg [15:0] cnt        // counts of the 4 digits {BTN3, BTN2, BTN1, BTN0}
);
    // 4-bit counter. The lower 2 bits are the digit to light; the buttons are read once every 16 clocks (16 ms)
    reg  [3:0] div;
    reg  [3:0] btn_q;            // buttons at the previous reading
    wire       smp   = (div == 4'd15);
    wire [3:0] press = smp ? (btn & ~btn_q) : 4'b0000;

    always @(posedge clk)
        if (rst) begin
            div   <= 4'd0;
            btn_q <= 4'b0000;
            cnt   <= 16'h0000;
        end else begin
            div <= div + 4'd1;
            if (smp) btn_q <= btn;
            if (press[0]) cnt[3:0]   <= cnt[3:0]   + 4'd1;
            if (press[1]) cnt[7:4]   <= cnt[7:4]   + 4'd1;
            if (press[2]) cnt[11:8]  <= cnt[11:8]  + 4'd1;
            if (press[3]) cnt[15:12] <= cnt[15:12] + 4'd1;
        end

    // turn the count of the lit digit pos into the 7-segment pattern (1-8)
    wire [1:0] pos = div[1:0];
    wire [3:0] shown = cnt[{pos, 2'b00} +: 4];
    wire [6:0] abc;
    seg7_decoder dec (.d(shown), .seg(abc));

    assign seg = {sw[pos], abc};
    assign dig = 4'b0001 << pos;
    assign led = {btn, sw};
endmodule
```

- `led` copies the switches and buttons as they are. It is the easiest output for checking the wiring
- The lower 2 bits of `div` are the digit to light. It moves to the next digit every clock (1 ms) and goes around in 4 ms
- The buttons are read only once every 16 clocks (16 ms). If the contact bounce is shorter than 16 ms, one press counts as one
- `cnt` is an output for the test to read. It does not go to a pin

Lint gives no warnings (Verilator 5.048).

```bash
#!/bin/sh
# verilate.sh: turn the Verilog into C++ (type inside the sfa-dev container)
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc
verilator --cc --no-timing --no-trace -Wall --top-module board_test --prefix Vboard_test --Mdir v_board_test board_test.v seg7_decoder.v
```

## Pico 2 program

The build is as in ["Files" and "Build it" of 5-1](01-verilator-on-pico.md#files). Replace the last line of `CMakeLists.txt` with these two lines.

```cmake
add_soft_fpga(board528 board528.cpp board_test)
target_link_libraries(board528 hardware_spi)
```

`board528.cpp`:

```cpp
// 5-28 Learning board — runs board_test.v at 1 kHz and sends the 7-segment data to two 74HC595s over SPI
#include "pico/stdlib.h"
#include "hardware/spi.h"
#include "Vboard_test.h"

constexpr int64_t HALF_US = 500;     // half period 500 µs → clock 1 kHz (5-7)
constexpr uint LED0  = 2;            // GP2 to GP9   = led[0] to led[7]
constexpr uint SW0   = 10;           // GP10 to GP13 = sw[0] to sw[3]   (L when ON)
constexpr uint BTN0  = 14;           // GP14 to GP17 = btn[0] to btn[3] (L when pressed)
constexpr uint SRCLK = 18;           // SCK of SPI0 → SRCLK of the 74HC595
constexpr uint SER   = 19;           // TX of SPI0  → SER of the 74HC595
constexpr uint RCLK  = 20;           // plain GPIO  → RCLK of the 74HC595
constexpr uint32_t LED_MASK = 0xFFu << LED0;

// which output of U2 (QA to QH) drives segments a b c d e f g dp (ordered so that the wires rarely cross)
constexpr uint SEG_Q[8] = {5, 7, 1, 3, 4, 6, 0, 2};
// which output of U3 drives dig[0] to dig[3] (QE QD QC QB)
constexpr uint DIG_Q[4] = {4, 3, 2, 1};

static Vboard_test top;
static unsigned g_clk = 0;

// 1. Read: the 8 inputs are L when ON or pressed. Invert them to 1
static void read_inputs() {
    uint32_t in = ~gpio_get_all();
    top.sw  = (in >> SW0)  & 0xFu;
    top.btn = (in >> BTN0) & 0xFu;
}

// 3. Write: the LEDs directly; for the 7-segment display, send 16 bits to the 74HC595s, then copy them with RCLK
static void write_outputs() {
    gpio_put_masked(LED_MASK, (uint32_t)top.led << LED0);
    uint32_t seg_byte = 0, dig_byte = 0;
    for (int i = 0; i < 8; i++) if ((top.seg >> i) & 1u) seg_byte |= 1u << SEG_Q[i];
    for (int i = 0; i < 4; i++) if ((top.dig >> i) & 1u) dig_byte |= 1u << DIG_Q[i];
    uint16_t word = (uint16_t)((seg_byte << 8) | dig_byte);  // the upper 8 bits, sent first, pass through U3 and stay in U2
    spi_write16_blocking(spi0, &word, 1);                    // 16 µs at 1 MHz. Does not return until all is sent
    gpio_put(RCLK, 1);
    busy_wait_us_32(1);                                      // keep RCLK high for 1 µs
    gpio_put(RCLK, 0);
}

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;
    if (g_clk) read_inputs();        // read the inputs before the rising edge
    top.clk = g_clk;
    top.eval();                      // 2. eval
    if (g_clk) write_outputs();
    return true;
}

int main() {
    gpio_init_mask(LED_MASK);
    gpio_set_dir_out_masked(LED_MASK);
    for (uint p = SW0; p < BTN0 + 4; p++) {     // GP10 to GP17 are inputs. Internal pull-ups (pull-downs are not used, see 5-3)
        gpio_init(p);
        gpio_set_dir(p, GPIO_IN);
        gpio_pull_up(p);
    }
    gpio_init(RCLK);
    gpio_set_dir(RCLK, GPIO_OUT);

    spi_init(spi0, 1000 * 1000);                                  // 1 MHz
    spi_set_format(spi0, 16, SPI_CPOL_0, SPI_CPHA_0, SPI_MSB_FIRST);   // 16 bits as one word
    gpio_set_function(SRCLK, GPIO_FUNC_SPI);
    gpio_set_function(SER, GPIO_FUNC_SPI);

    top.rst = 1;                     // reset for one clock only
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
    top.rst = 0;

    repeating_timer_t timer;
    add_repeating_timer_us(-HALF_US, on_half, nullptr, &timer);
    while (true) tight_loop_contents();
}
```

Built with the steps of 5-1, `build/board528.uf2` is 97 280 bytes, with text 52 280 and bss 2 456 bytes (Verilator 5.048, Pico SDK 2.2.0). **It has not been run on hardware.**

- The clock is fixed at 1 kHz with the timer of 5-7. "Read → eval → write" runs inside the interrupt
- The 16 bits are sent as one word (the 16 in `spi_set_format`). Sending 8 bits twice leaves a gap between the words
- SPI mode 0 fits the 74HC595 exactly, which reads SER on the rising edge of SRCLK
- At 1 MHz this takes 16 µs. That is less than 2 % of the 1 ms of one clock, and does not disturb the fixed 1 kHz

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0 = SRCLK, DIO1 = SER, DIO2 = RCLK. The DIO are 3.3 V. Join the grounds (0-4) |
| Time base | 2.5 µs/div. Sampling 10 MS/s (10 samples per SRCLK period) |
| Trigger | Rising edge of DIO0 (SRCLK). Show 2 µs before the trigger |

## Expected Logic screen

This is the one word that shows `0` on the rightmost digit (`dig[0]`) just after reset, with no switch or button touched. Reordering `seg` = 0x3F by Table 1 gives 0xFA for U2, and `dig` = 0001 gives 0x10 for U3, so the word is 0xFA10.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/28-learning-board-bb.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Send 0xFA10, then copy it out with RCLK
device: ad3
time: 2.5us/div
start: -2us
sample: 10MHz
signals:
  SRCLK: dio0 edges -2us=0 0.5us=1 1us=0 1.5us=1 2us=0 2.5us=1 3us=0 3.5us=1 4us=0 4.5us=1 5us=0 5.5us=1 6us=0 6.5us=1 7us=0 7.5us=1 8us=0 8.5us=1 9us=0 9.5us=1 10us=0 10.5us=1 11us=0 11.5us=1 12us=0 12.5us=1 13us=0 13.5us=1 14us=0 14.5us=1 15us=0 15.5us=1 16us=0
  SER: dio1 edges -2us=0 0s=1 5us=0 6us=1 7us=0 11us=1 12us=0
  RCLK: dio2 edges -2us=0 17us=1 18us=0
cursors: [0.5us, 15.5us]
trigger: SRCLK rising at 0.5us
```

</details>

- SRCLK has 16 pulses with a period of 1 µs. The 15 µs between the cursors is the spacing of the 16 rising edges
- Read SER at the rising edges of SRCLK. From the start it is 1111 1010 0001 0000 = 0xFA10
- The 16 bits are copied to the outputs at the moment RCLK goes high. While they are being sent, the previous display stays
- The time from the end of the transfer to RCLK is set by how long the program waits for the SPI FIFO to empty. The figure assumes 1 µs (the RCLK high width of 1 µs is the value of `busy_wait_us_32(1)`). Measure and write

## Values to check

These are simulation values and calculated values. They have not been measured on hardware.

| What to look at | Value | Hardware (measure and write) |
| --- | --- | --- |
| 7-segment display just after power-on | `0000`, no points | |
| Switch SWk ON | `led[k]` lights, and the point of digit k lights | |
| While button BTNk is pressed | `led[4+k]` lights | |
| Button BTNk pressed once | the number in digit k goes up by 1 (hexadecimal, 0 after F) | |
| Switching of digits | every 1 ms, around in 4 ms (250 Hz) | |
| Period of SRCLK | 1 µs (1 MHz) | |
| Time to send one word | 16 µs | |
| Period of the words (spacing of RCLK) | 1 ms | |

If it does not work, check one board at a time.

1. **First board only**: if the switches and buttons light the LEDs, the Pico 2 and the first board work
2. **The SPI wires**: look with the Logic of the AD3 for the shape of Fig. 4. If it is not there, the cause is the pins of the first board or the wires between the boards
3. **Second board**: look at QB–QE of U3 and QA–QH of U2 with the AD3. If the waveforms are there but nothing lights, the cause is beyond the resistors

## Verification by simulation

The `board528.cpp` of the text was run on a PC with stand-in GPIO (`sim/pcstub/`) and a model of the two 74HC595 stages, and the pattern of the lit digit was read at each rising edge of RCLK (`sim/28-learning-board.v`, `sim/28-learning-board-pc.cpp`). The `.uf2` was built with the Docker image of the text.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | no warnings | 0 warnings (Verilator 5.042 and 5.048) | Agrees |
| BTN3 10 times | the leftmost digit is A | 0x77 (A) | Agrees |
| BTN1 3 times | 3 | 0x4F (3) | Agrees |
| Bouncing presses (L, H, L, H, L) on BTN2 15 times, with 16 offsets from the reading time | counted as 15 (F) | 0xF1 (F with the point) | Agrees |
| SW0 and SW2 ON | the points of the rightmost and the third digit from the right light | the point bit is set in 0x86 and 0xF1 | Agrees |
| LEDs (SW0 and SW2 ON, BTN0 held) | 0x15 | 0x15 | Agrees |
| Number of SPI words | 1 word per ms | 3 055 words in 3 055 ms | Agrees |
| Words that light two digits at once | 0 | 0 | Agrees |
| Order of the digits | to the next digit every 1 ms | the next digit all 3 054 times | Agrees |
| Connections of the parts in the two schematic figures and the wiring diagram | match | all 56 sets match (AD3 excluded) | Agrees |
| Size of the `.uf2` | 97 280 bytes, text 52 280, bss 2 456 | same | Agrees |

What could not be checked:

- Operation on hardware, the SPI waveforms (the time of RCLK in Fig. 4), the brightness of the 7-segment display, the currents, and how long the contacts really bounce

`npm run parity` compares only the parts that one wiring diagram and one schematic figure have in common, so the comparison with the two schematic figures put together was done separately ("Connections of the parts" in the table above).

## Sources

Original work. The arrangement of the inputs and outputs follows the [Digilent Basys 3 document](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Basys-3_Datasheet_0525.pdf), which places the LEDs above the switches.
The function, pins and voltage range of the 74HC595 are from the Texas Instruments [SN74HC595 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc595.pdf).
Multiplexing is in 2-15, driving a 74HC595 over SPI in 7-18, and `seg7_decoder` in 1-8.
The pin numbers of the Pico 2 are from [Pico-2-Pinout.pdf](https://datasheets.raspberrypi.com/pico/Pico-2-Pinout.pdf). The SPI calls are from `hardware_spi` of [raspberrypi/pico-sdk](https://github.com/raspberrypi/pico-sdk).
