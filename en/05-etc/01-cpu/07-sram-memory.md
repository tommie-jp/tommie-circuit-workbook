---
book: etc
chapter: 1
id: 1-7
title: Building the memory from SRAM — splitting the bus with a 74HC245 and writing by hand
tier: 300
scale: large
source: 自作
board: BB
ja: de6025a511e9dec3409cd25f3d1c1fca838c3a29
---

# 1-7 Building the memory from SRAM — splitting the bus with a 74HC245 and writing by hand

This exercise replaces the memory (diode ROM) of the CPU-like circuit of [1-1](01-cpu-like.md) with **SRAM**.
The DIP switch memory of [1-6](06-dip-switch-memory.md) could rewrite only address 5, but SRAM can hold a word at all 16 addresses.
The counter, LEDs and clock (board 1, Figs. 1, 3 and 4 of 1-1) stay as in 1-1, and the names of the lines from the memory back to board 1 and of the address lines do not change.
The table comparing the 3 memories is in 1-6.

**This exercise is "Advanced (large-scale)".** There are 22 signals between the boards (4 address, 8 data, 8 switch, 2 control), more than this textbook's limit on circuit size (12).
With the board of 1-1 there are 3 breadboards, exactly the limit. Build 1-1 first and get it running, change to the DIP switch memory in 1-6, and then add the SRAM and 74HC245 boards in this exercise.
If it does not work, follow the "writing procedure" under Instrument settings: write in PROG while checking the addresses one by one on the LEDs, then go back to RUN and check reading from the way the LEDs advance (0 1 2 3 4 5 3 …). Where it goes wrong narrows the fault down to either the write side (74HC245, switches) or the read side (SRAM, the lines back to board 1).

The 74HC154 and the diodes are replaced with an **SRAM (AS6C62256-55PCN, 32K × 8 bits)**. The counter address A0–A3 goes to the SRAM address inputs, and
6 bits of the 8-bit word that comes out (DQ0–DQ5 = ENT, CLR, LDn, P0, P1, P2) go back to board 1 just as with the ROM.
The words are **written by hand**. The upper address bits (A4–A14) are connected to GND, and only 16 words are used.

**There are 2 modes.** S3 (a slide switch) selects between them.

| Mode | S3 | SRAM | 74HC245 (U4) | What it does |
| --- | --- | --- | --- | --- |
| RUN (run the program) | RUN | output enabled (OEn = L) | stopped (Yn = H) | the word for the address appears on DQ and drives the counter |
| PROG (write) | PROG | output stopped (OEn = H) | active (Yn = L) | the 8 bits of the switches appear on DQ. Pressing WRITE (S2) writes them to that address |

## Schematic

The schematic is split into 4 figures. Terminals with the same name (A0–A3, ENT, LDn, P0–P2, DQ1, DQ6, DQ7, SD0–SD7, OEn, WEn, Yn, CLR) are the same wire across the figures.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/07-sram-memory-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 SRAM (AS6C62256) and data lines
parts:
  U3: ic 14,10 62256
  A0: port 6,6.5
  A1: port 7,7
  A2: port 8,7.5
  A3: port 9,8
  GA: ground 10,15
  VCC: vcc 20,3 5V
  R11: resistor 20,5 20,7 10k
  ENT: port 22,8.5
  VCC: vcc 23,3 5V
  R12: resistor 23,5 23,7 10k
  DQ1: port 25,9
  VCC: vcc 26,3 5V
  R13: resistor 26,5 26,7 10k
  LDn: port 28,9.5
  VCC: vcc 29,3 5V
  R14: resistor 29,5 29,7 10k
  P0: port 31,10
  VCC: vcc 32,3 5V
  R15: resistor 32,5 32,7 10k
  P1: port 34,10.5
  VCC: vcc 35,3 5V
  R16: resistor 35,5 35,7 10k
  P2: port 37,11
  VCC: vcc 38,3 5V
  R17: resistor 38,5 38,7 10k
  DQ6: port 40,11.5
  VCC: vcc 41,3 5V
  R18: resistor 41,5 41,7 10k
  DQ7: port 43,12
  VCC: vcc 14.5,4.5 5V
  GV: ground 14,18
  OEn: port 17,19
  WEn: port 18,18
wires:
  - U3.A0 -| 6,6.5
  - U3.A1 -| 7,7
  - U3.A2 -| 8,7.5
  - U3.A3 -| 9,8
  - U3.A4 -| 10,15
  - U3.A5 -| 10,15
  - U3.A6 -| 10,15
  - U3.A7 -| 10,15
  - U3.A8 -| 10,15
  - U3.A9 -| 10,15
  - U3.A10 -| 10,15
  - U3.A11 -| 10,15
  - U3.A12 -| 10,15
  - U3.A13 -| 10,15
  - U3.A14 -| 10,15
  - U3.DQ0 -| 20,8.5
  - 20,3 -- 20,5
  - 20,7 -- 20,8.5
  - 20,8.5 -- 22,8.5
  - U3.DQ1 -| 23,9
  - 23,3 -- 23,5
  - 23,7 -- 23,9
  - 23,9 -- 25,9
  - U3.DQ2 -| 26,9.5
  - 26,3 -- 26,5
  - 26,7 -- 26,9.5
  - 26,9.5 -- 28,9.5
  - U3.DQ3 -| 29,10
  - 29,3 -- 29,5
  - 29,7 -- 29,10
  - 29,10 -- 31,10
  - U3.DQ4 -| 32,10.5
  - 32,3 -- 32,5
  - 32,7 -- 32,10.5
  - 32,10.5 -- 34,10.5
  - U3.DQ5 -| 35,11
  - 35,3 -- 35,5
  - 35,7 -- 35,11
  - 35,11 -- 37,11
  - U3.DQ6 -| 38,11.5
  - 38,3 -- 38,5
  - 38,7 -- 38,11.5
  - 38,11.5 -- 40,11.5
  - U3.DQ7 -| 41,12
  - 41,3 -- 41,5
  - 41,7 -- 41,12
  - 41,12 -- 43,12
  - U3.VCC |- 14.5,4.5
  - U3.VSS |- 14,18
  - U3.CE |- 14,18
  - U3.OE |- 17,19
  - U3.WE |- 18,18
style:
  grid: off
  pitch: 1.2
```

</details>

- **Fig. 1 is the SRAM itself**. U3 (AS6C62256) has 28 pins. On the left are the address inputs (pins 10 to 7 are A0–A3), on the right the data (DQ0–DQ7),
  at the bottom VSS (pin 14), CE (pin 20), OE (pin 22) and WE (pin 27), and at the top VCC (pin 28). Address bits A4–A14 are tied to GND, and so is CE
  (always selected). No input pin is left open
- Each of the 8 DQ lines is pulled high with 10 kΩ. The high output of the SRAM is guaranteed only to be 2.4 V or more at 1 mA, which may not reach the
  high input threshold of the 74HC163 (3.15 V or more). The pull-up lifts the output to 5 V. The low output of the SRAM is 0.4 V or less at 2 mA,
  which is ample for the 0.5 mA of the pull-up
- OEn is the terminal that goes to OE (pin 22) of the SRAM, and WEn the one that goes to WE (pin 27). The mode sets them (Fig. 4)

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/07-sram-memory-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Write side of the data (74HC245)
parts:
  U4: dip20 16,10 74HC245
  SD0: port 7,8.6
  SD1: port 8,9
  SD2: port 9,9.4
  SD3: port 10,9.8
  SD4: port 11,10.2
  SD5: port 12,10.6
  SD6: port 13,11
  SD7: port 14,11.4
  VCC: vcc 13,5 5V
  VCC: vcc 17.5,5 5V
  GN: ground 15,15
  ENT: port 18,9
  DQ1: port 19,9.4
  LDn: port 20,9.8
  P0: port 21,10.2
  P1: port 22,10.6
  P2: port 23,11
  DQ6: port 24,11.4
  DQ7: port 25,11.8
  Yn: port 27,8.6
wires:
  - U4.A1 -| 7,8.6
  - U4.A2 -| 8,9
  - U4.A3 -| 9,9.4
  - U4.A4 -| 10,9.8
  - U4.A5 -| 11,10.2
  - U4.A6 -| 12,10.6
  - U4.A7 -| 13,11
  - U4.A8 -| 14,11.4
  - U4.DIR -| 13,5
  - U4.VCC -| 17.5,5
  - U4.GND -| 15,15
  - U4.B1 -| 18,9
  - U4.B2 -| 19,9.4
  - U4.B3 -| 20,9.8
  - U4.B4 -| 21,10.2
  - U4.B5 -| 22,10.6
  - U4.B6 -| 23,11
  - U4.B7 -| 24,11.4
  - U4.B8 -| 25,11.8
  - U4.OE -| 27,8.6
style:
  grid: off
  pitch: 1.2
```

</details>

- **Fig. 2 is the write bus**. A1–A8 (pins 2–9) of U4 (74HC245, an 8-bit bus transceiver) connect to SD0–SD7 of the switches (Fig. 3), and
  B1–B8 (pins 18 to 11) to DQ0–DQ7. DIR (pin 1) is at +5 V, which fixes the direction from A to B.
  OE (pin 19) is Yn. **Only while Yn is low** do the switch values appear on DQ. When it is high the outputs float (high impedance) and do not
  fight the SRAM outputs

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/07-sram-memory-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 Data switches (2 DIP switches)
parts:
  VCC: vcc 4,4 5V
  R19: resistor 4,5 4,7 10k
  SW1a: switch 4,8 4,10
  SD0: port 6,7
  VCC: vcc 7,4 5V
  R20: resistor 7,5 7,7 10k
  SW1b: switch 7,8 7,10
  SD1: port 9,7
  VCC: vcc 10,4 5V
  R21: resistor 10,5 10,7 10k
  SW1c: switch 10,8 10,10
  SD2: port 12,7
  VCC: vcc 13,4 5V
  R22: resistor 13,5 13,7 10k
  SW1d: switch 13,8 13,10
  SD3: port 15,7
  VCC: vcc 16,4 5V
  R23: resistor 16,5 16,7 10k
  SW2a: switch 16,8 16,10
  SD4: port 18,7
  VCC: vcc 19,4 5V
  R24: resistor 19,5 19,7 10k
  SW2b: switch 19,8 19,10
  SD5: port 21,7
  VCC: vcc 22,4 5V
  R25: resistor 22,5 22,7 10k
  SW2c: switch 22,8 22,10
  SD6: port 24,7
  VCC: vcc 25,4 5V
  R26: resistor 25,5 25,7 10k
  SW2d: switch 25,8 25,10
  SD7: port 27,7
  GS: ground 25,11
wires:
  - 4,4 -- 4,5
  - 4,7 -- 4,8
  - 4,10 -- 4,11
  - 4,7 -- 6,7
  - 7,4 -- 7,5
  - 7,7 -- 7,8
  - 7,10 -- 7,11
  - 7,7 -- 9,7
  - 10,4 -- 10,5
  - 10,7 -- 10,8
  - 10,10 -- 10,11
  - 10,7 -- 12,7
  - 13,4 -- 13,5
  - 13,7 -- 13,8
  - 13,10 -- 13,11
  - 13,7 -- 15,7
  - 16,4 -- 16,5
  - 16,7 -- 16,8
  - 16,10 -- 16,11
  - 16,7 -- 18,7
  - 19,4 -- 19,5
  - 19,7 -- 19,8
  - 19,10 -- 19,11
  - 19,7 -- 21,7
  - 22,4 -- 22,5
  - 22,7 -- 22,8
  - 22,10 -- 22,11
  - 22,7 -- 24,7
  - 25,4 -- 25,5
  - 25,7 -- 25,8
  - 25,10 -- 25,11
  - 25,7 -- 27,7
  - 4,11 -- 25,11
notes:
  - text 4,14 small: "SW1 and SW2 are DIP switches. ON (closed) is 0, OFF is 1"
  - text 4,15 small: "8 bits, SD0 to SD7. 6 of them go back to the counter"
style:
  grid: off
  pitch: 1.2
```

</details>

- **Fig. 3 shows the switches that make a word**. Switches 1–4 of SW1 (4-position) are SD0–SD3, and switches 1–4 of SW2 (4-position) are SD4–SD7.
  SD0 = ENT, SD1 = CLR, SD2 = LDn, SD3 = P0, SD4 = P1, SD5 = P2; SD6 and SD7 are not used (DQ6 and DQ7: nothing happens when they are written or read).
  **ON (closed) is 0 and OFF (open) is 1**. All OFF is `FF`, in the same order as the DIP switch memory of [1-6](06-dip-switch-memory.md) (turning ON switch 3 of SW1 and switch 2 of SW2 gives `B3`).
  SD0–SD7 are pulled high with 10 kΩ, so the inputs of U4 never float

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/07-sram-memory-4.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 4 Mode switch (RUN / PROG), write button, CLR
parts:
  VCC: vcc 6,4 5V
  R29: resistor 6,5 6,7 10k
  WEn: port 4,7
  VCC: vcc 10,4 5V
  R28: resistor 10,5 10,7 10k
  Yn: port 12,7
  VCC: vcc 14,4 5V
  R27: resistor 14,5 14,7 10k
  OEn: port 16,7
  S2: button 6,9 10,9
  S3: spdt 17,14 mirror
  GS: ground 19,17
  VCC: vcc 22,4 5V
  R30: resistor 22,5 22,7 10k
  CLR: port 24,8
  S1: button 22,9 22,11
  GC: ground 22,12
  D7: diode 22,7 20,7
  DQ1: port 18,7
wires:
  - 6,4 -- 6,5
  - 6,7 -- 6,9
  - 6,7 -- 4,7
  - 10,4 -- 10,5
  - 10,7 -- 10,9 -- 10,12
  - 10,7 -- 12,7
  - 14,4 -- 14,5
  - 14,7 -- 14,12
  - 14,7 -- 16,7
  - S3.1 -| 14,12
  - S3.2 -| 10,12
  - S3.in -| 19,17
  - 22,4 -- 22,5
  - 22,7 -- 22,8
  - 22,8 -- 22,9
  - 22,11 -- 22,12
  - 22,8 -- 24,8
  - 20,7 -- 18,7
notes:
  - text 4,1 small: "S3 drawn in RUN position (OEn low, R28 holds Yn high)"
style:
  grid: on
  pitch: 1.2
```

</details>

- **Fig. 4 is the mode switch and CLR**. S3 is an SPDT slide switch with its common pin at GND. The RUN side takes OEn (OE of the SRAM) low, and
  the PROG side takes Yn (OE of U4) low. **While it is on neither side (in the middle of switching), R27 and R28 hold both OEn and Yn high, and
  the outputs of both the SRAM and U4 are off**. The figure is drawn in the RUN position
- **WRITE (S2)** is a button between WEn and Yn. Pressing it takes WEn low only in PROG, where Yn is low. In RUN Yn is high, so
  pressing it does nothing (a mistaken press in RUN does not write)
- **CLR is made with S1 and a diode**. The SRAM drives its outputs strongly both high and low, so S1 cannot pull the column low as it did with the ROM.
  Instead the CLR line is pulled high with 10 kΩ (R30), S1 takes it to GND, and when DQ1 is low the diode D7 (1N4148, cathode on the DQ1 side)
  takes CLR low. When DQ1 is high, D7 is reverse biased and CLR stays high. The low level of CLR (pin 1) is about 0.65 V (the low of DQ1 + the diode)

## Wiring diagram

**Breadboards**: board 1 (half) stays as in Fig. 4 of 1-1. The memory is split over 2 boards, **board 2 (full)** and **board 3 (half)**.
Board 2 holds the SRAM (U3), the data switches (SW1, SW2 and the resistor network RN1), the mode switch (S3), WRITE (S2) and CLR (S1).
Board 3 holds the 74HC245 (U4), the DQ pull-ups (RN2) and D7. Boards 1 and 2 are joined by 12 jumper wires, boards 2 and 3 by 20 (tables below).

The AS6C62256-55PCN is a **600 mil (0.6 inch wide) DIP**, and Fig. 5 is drawn with the fence's wide DIP placement (`dip28/wide`, with the pin rows in rows d and h).
The pin rows are 6 holes apart across the gap, and nothing can be plugged into rows e, f and g under the body. Only 5 rows are left for wiring: rows a–c at the top and rows i and j at the bottom.
With 16 wires in these 5 rows, taking the 8 DQ lines of U3 to U4 and the 8 SD lines of the switches to U4, the wires overlap and cannot be followed.
So the design moves on to the next step in the order of breadboards (half → full → full + half), **full + half**, which makes **2 half boards and 1 full board** with board 1.

Board 2 receives A0–A3 (bottom box), ENT and LDn (bottom box), P0–P2 (top box), and CLR and power (top right box) from board 1.
It passes DQ0–DQ7, SD0–SD7, Yn, CLR and power to board 3. Connect the pins with the same name (in the boxes of board 2 that go to board 3 and the boxes of board 3 that come from board 2) one by one. Fig. 5 shows these 2 boards one above the other in one figure.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/breadboard/07-sram-memory.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 5 SRAM memory, 2 breadboards
sheets:
  - name: board2
    board: full
    parts:
      P1:
        type: device
        at: top
        label: From board 1 power
        pins: [CLR, GND, +5V]
      P3:
        type: device
        at: top
        label: Board 3 power
        pins: [+5V, GND, CLR]
      T13:
        type: device
        at: top
        label: From board 1, to board 3 (top)
        pins: [DQ6, DQ7, DQ5, P2, P1, DQ4, P0, DQ3]
      TSD:
        type: device
        at: top
        label: To board 3 (SD)
        pins: [SD0, SD1, SD2, SD3, SD4, SD5, SD6, SD7]
      B13:
        type: device
        at: bottom
        label: From board 1, to board 3 (bottom)
        pins: [Yn, A3, A2, A1, A0, DQ0, ENT, DQ1, LDn, DQ2]
      U3: dip28/wide @ d15 AS6C62256-55PCN
      S3: slide-switch h6 h7 h8
      R27: resistor j6 +b6 10k
      S2: button @ e8
      R29: resistor a8 +t8 10k
      R28: resistor j10 +b10 10k
      SW1: dip8 @ e34 l=DIP1
      SW2: dip8 @ e38 l=DIP2
      RN1: sip9 @ b33 l=10k-8
      S1: button @ e54
      R30: resistor a56 +t56 10k
    wires:
      - P1.+5V -- +t61 red
      - P1.GND -- -t60 black
      - P1.CLR -- c54 white
      - P3.CLR -- b54 white
      - P3.+5V -- +t49 red
      - P3.GND -- -t50 black
      - +t62 -- +b62 red
      - -t59 -- -b59 black
      - j54 -- -b54 black
      - j7 -- -b7 black
      - a15 -- +t15 red
      - a17 -- -t17 black
      - a18 -- -t18 black
      - a19 -- -t19 black
      - a20 -- -t20 black
      - a22 -- -t22 black
      - a23 -- -t23 black
      - b21 -- b6 green
      - c6 -- g6 green
      - c16 -- c10 green
      - T13.DQ7 -- a24 orange [v40, h157, v66]
      - T13.DQ6 -- c25 orange [v46, h177, v100]
      - T13.DQ5 -- b26 orange [v34, h137, v92]
      - T13.P2 -- a26 white [v28, h117, v78]
      - T13.DQ4 -- b27 orange [v16, h77, v110]
      - T13.P1 -- a27 white [v22, h97, v84]
      - T13.DQ3 -- c28 orange [v4, h37, v142]
      - T13.P0 -- a28 white [v10, h57, v96]
      - j15 -- -b15 black
      - j16 -- -b16 black
      - j17 -- -b17 black
      - j18 -- -b18 black
      - j19 -- -b19 black
      - j20 -- -b20 black
      - j28 -- -b28 black
      - B13.Yn -- i8 blue
      - B13.A3 -- j21 purple [v-38, h94, v-64]
      - B13.A2 -- j22 purple [v-31, h74, v-71]
      - B13.A1 -- j23 purple [v-24, h54, v-78]
      - B13.A0 -- j24 purple [v-17, h34, v-85]
      - B13.ENT -- j25 purple [v-10, h-6, v-92]
      - B13.DQ0 -- i25 orange [v-10, h14, v-116]
      - B13.DQ1 -- j26 orange [v-24, h-26, v-78]
      - B13.LDn -- j27 purple [v-31, h-46, v-71]
      - B13.DQ2 -- i27 orange [v-38, h-66, v-88]
      - a33 -- +t33 red
      - TSD.SD0 -- a34 yellow
      - TSD.SD1 -- a35 yellow
      - TSD.SD2 -- a36 yellow
      - TSD.SD3 -- a37 yellow
      - TSD.SD4 -- a38 yellow
      - TSD.SD5 -- a39 yellow
      - TSD.SD6 -- a40 yellow
      - TSD.SD7 -- a41 yellow
      - j34 -- -b34 black
      - j35 -- -b35 black
      - j36 -- -b36 black
      - j37 -- -b37 black
      - j38 -- -b38 black
      - j39 -- -b39 black
      - j40 -- -b40 black
      - j41 -- -b41 black
  - name: board3
    board: half
    parts:
      PW:
        type: device
        at: top
        label: Board 2
        pins: [+5V, GND, CLR]
      TA:
        type: device
        at: top
        label: Board 2 (Yn DQ0-3)
        pins: [Yn, DQ0, DQ1, DQ2, DQ3]
      TB:
        type: device
        at: top
        label: Board 2 (DQ4-7)
        pins: [DQ4, DQ5, DQ6, DQ7]
      BB:
        type: device
        at: bottom
        label: Board 2 (SD)
        pins: [SD0, SD1, SD2, SD3, SD4, SD5, SD6, SD7]
      U4: dip20 @ e8 74HC245
      RN2: sip9 @ b10 r180 l=10k-8
      D7: diode a3(K) a7(A)
    wires:
      - PW.+5V -- +t1 red
      - PW.GND -- -t2 black
      - PW.CLR -- b7 white
      - +t30 -- +b30 red
      - -t30 -- -b30 black
      - a8 -- +t8 red
      - j8 -- +b8 red
      - j17 -- -b17 black
      - TA.Yn -- a9 blue [v4, h7, v102]
      - TA.DQ0 -- a10 orange [v4, h7, v102]
      - TA.DQ1 -- a11 orange [v4, h-13, v102]
      - TA.DQ2 -- a12 orange [v4, h-33, v102]
      - TA.DQ3 -- a13 orange [v11, h-53, v95]
      - TB.DQ4 -- a14 orange [v18, h-90, v88]
      - TB.DQ5 -- a15 orange [v25, h-112, v81]
      - TB.DQ6 -- a16 orange [v32, h-134, v74]
      - TB.DQ7 -- a17 orange [v39, h-156, v67]
      - a18 -- +t18 red
      - d11 -- d3 orange
      - BB.SD0 -- j9 yellow
      - BB.SD1 -- j10 yellow
      - BB.SD2 -- j11 yellow
      - BB.SD3 -- j12 yellow
      - BB.SD4 -- j13 yellow
      - BB.SD5 -- j14 yellow
      - BB.SD6 -- j15 yellow
      - BB.SD7 -- j16 yellow
```

</details>

- **U3 (AS6C62256) is in columns 15–28** (`@ d15`), notch on the left. The upper row (row d) runs from pin 28 (VCC, column 15) to pin 15 (DQ3, column 28), and
  the lower row (row h) from pin 1 (A14, column 15) to pin 14 (VSS, column 28). The pin numbers are at the edge of the body, with the names just inside them
- **Power and GND are single vertical wires**: VCC goes from `a15` to the + rail (red). For GND, A13, A8, A9, A11, A10 and CE in the upper row (`a17`–`a20`, `a22`, `a23`) go to the top − rail, and
  A14, A12, A7, A6, A5 and A4 (`j15`–`j20`) and VSS (`j28`) in the lower row go to the bottom − rail (black). This is the schematic (Fig. 1) with A4–A14 and CE tied to GND
- **Address**: A0–A3 of board 1 come from the bottom box to columns 24 to 21 of the lower row (`j24` to `j21`, pins 10 to 7) (purple)
- **DQ**: DQ0–DQ2 in the lower row (columns 25–27) and DQ3–DQ7 in the upper row (columns 28 to 24) go to the B side of U4 on board 3 (orange).
  In the lower row each column has only 2 holes, `i` and `j`, so the board 1 wires (ENT in column 25, LDn in column 27, purple) and the DQ wires (orange) take one each.
  In the columns of DQ3–DQ5 in the upper row (28, 27, 26), P0, P1 and P2 of board 1 (white) go in row `a`, and the DQ wires (orange) in `c28`, `b27` and `b26`.
  The wires of DQ6 and DQ7 (columns 25 and 24) go in `c25` and `a24` (holes chosen so that the wires to the box do not cross).
  The 10 kΩ pull-ups (R11–R18 of Fig. 1) are on the B side of U4 on board 3
- **OE and WE**: from `b21` of OE (pin 22, column 21) a green wire goes to column 6 (`b6`), and from `c6` a vertical wire across the gap takes it to the lower half of column 6 (`g6`).
  From `c16` of WE (pin 27, column 16) a green wire goes to the column of the upper pin of S2 (column 10)
- **S3 (slide switch)** is in columns 6–8 (`h6`–`h8`): pin 1 is the RUN side (OEn), pin 2 the common (GND, from `j7` to the bottom − rail), and pin 3 the PROG side (Yn).
  R27 (pulls OEn high) stands between `j6` and the + rail, and R28 (pulls Yn high) between `j10` and the + rail
- **S2 (WRITE)** is in columns 8–10 (`e8`). The columns of its upper pins (upper columns 8 and 10) are WEn, and R29 is between `a8` and the top + rail.
  The columns of its lower pins (lower columns 8 and 10) are Yn, the same group as pin 3 of S3 (column 8). The Yn wire to board 3 is at `i8`.
  Pressing it takes WEn low only in PROG, where Yn is low (as in Fig. 4 of the schematic)
- **S1 (CLR)** is in columns 54–56 (`e54`). The columns of its upper pins are CLR, and those of its lower pins GND (from `j54` to the bottom − rail).
  R30 is between `a56` and the top + rail. The 2 CLR wires, `c54` from board 1 and `b54` to board 3, go in separate holes of the same column
- **Data switches**: SW1 is in columns 34–37 and SW2 in columns 38–41 (notch on the left). Switch n joins the upper and lower groups of the nth column.
  The upper groups are SD0–SD7 and the lower groups GND (from `j34`–`j41` to the − rail, 8 black wires).
  The resistor network RN1 (10 kΩ × 8, R19–R26 of Fig. 3) plugs in with its 9 pins from `b33`; its common pin (pin 1, column 33) goes from `a33` to the + rail, and
  the other 8 are in the SD columns (upper columns 34–41). The SD wires go from `a34`–`a41` to board 3
- **Power**: +5 V and GND of board 1 come from the top right box to `+t61` and `-t60`. Power for board 3 leaves from `+t49` and `-t50`.
  The top and bottom rails are joined by the wires `+t62`–`+b62` for + and `-t59`–`-b59` for −. **Red is used only for +5 V wires and black only for GND wires**

- **U4 (74HC245) is in columns 8–17** (`@ e8`), notch on the left. The upper row has pin 20 (VCC, column 8), pin 19 (OE = Yn, column 9) and pins 18 to 11 (B1–B8, columns 10–17);
  the lower row has pin 1 (DIR, column 8), pins 2–9 (A1–A8, columns 9–16) and pin 10 (GND, column 17). VCC goes from `a8` to the + rail,
  DIR from `j8` to the bottom + rail (fixed in the direction A to B), and GND from `j17` to the bottom − rail, one vertical wire each
- **Wires from board 2**: from the top 2 boxes, Yn goes to `a9` (the OE column) and DQ0–DQ7 to `a10`–`a17` (the B1–B8 columns); from the bottom box, SD0–SD7 go to `j9`–`j16` (the A1–A8 columns)
- **The DQ pull-ups RN2** (10 kΩ × 8, R11–R18 of Fig. 1) plug in above the B columns (`b10`, turned around). The common pin (pin 1) is at the right end in column 18 and
  goes from `a18` to the + rail (red). The other 8 pins are in columns 17 to 10 (B8 to B1)
- **D7 (1N4148)** goes in with its cathode (striped side) in column 3 (`a3`) and its anode in column 7 (`a7`).
  The cathode column (column 3) is joined by an orange wire (`d3` and `d11`) to the column of B2 = DQ1 (column 11). The CLR wire of board 2 (white) goes to the anode column (column 7) at `b7`

### Wires between the breadboards, and how they match the schematic

From board 1 to board 2 (12 wires, with the pin names of the box in Fig. 4 of 1-1):

| Pin of board 1 | Box on board 2 | Hole on board 2 |
| --- | --- | --- |
| A0, A1, A2, A3 | From board 1, to board 3 (bottom) | `j24`, `j23`, `j22`, `j21` (pins 10, 9, 8, 7 of U3) |
| ENT, LDn | From board 1, to board 3 (bottom) | `j25`, `j27` (the DQ0 and DQ2 columns of U3) |
| P0, P1, P2 | From board 1, to board 3 (top) | `a28`, `a27`, `a26` (the DQ3, DQ4 and DQ5 columns of U3) |
| CLR | From board 1 power | `c54` (the column of the upper pin of S1) |
| +5 V, GND | From board 1 power | `+t61`, `-t60` |

From board 2 to board 3 (20 wires, one for each pair of pins with the same name):

| Name | Hole on board 2 | Hole on board 3 |
| --- | --- | --- |
| DQ0, DQ1, DQ2 | `i25`, `j26`, `i27` (the columns of pins 11, 12, 13 of U3) | `a10`, `a11`, `a12` (B1, B2, B3 of U4) |
| DQ3–DQ7 | `c28`, `b27`, `b26`, `c25`, `a24` (the columns of pins 15–19 of U3) | `a13`–`a17` (B4–B8 of U4) |
| SD0–SD7 | `a34`–`a41` (the upper groups of the SWs, RN1) | `j9`–`j16` (A1–A8 of U4) |
| Yn | `i8` (the column of the lower pin of S2 and pin 3 of S3) | `a9` (OE of U4) |
| CLR | `b54` (the column of the upper pin of S1) | `b7` (the column of the anode of D7) |
| +5 V, GND | `+t49`, `-t50` | `+t1`, `-t2` |

How the lines of the schematic match the holes of the breadboards:

| Line name | Schematic | Board 2 | Board 3 |
| --- | --- | --- | --- |
| A0–A3 | Fig. 1 U3 pins 10 to 7 | lower columns 24 to 21 (pins 10 to 7) | — |
| DQ0 (ENT) | Fig. 1 U3 pin 11, R11; Fig. 2 U4 B1 | lower column 25 (pin 11) | upper column 10 (B1, RN2) |
| DQ1 | Fig. 1 U3 pin 12, R12; Fig. 2 U4 B2; Fig. 4 D7 | lower column 26 (pin 12) | upper column 11 (B2, RN2, to the cathode of D7) |
| DQ2 (LDn) | Fig. 1 U3 pin 13, R13; Fig. 2 U4 B3 | lower column 27 (pin 13) | upper column 12 (B3, RN2) |
| DQ3–DQ5 (P0–P2) | Fig. 1 U3 pins 15–17, R14–R16; Fig. 2 U4 B4–B6 | upper columns 28 to 26 (pins 15–17) | upper columns 13–15 (B4–B6, RN2) |
| DQ6, DQ7 | Fig. 1 U3 pins 18 and 19, R17, R18; Fig. 2 U4 B7, B8 | upper columns 25 and 24 (pins 18 and 19) | upper columns 16 and 17 (B7, B8, RN2) |
| OEn | Fig. 1 U3 pin 22; Fig. 4 R27, S3 | upper column 21 (pin 22), column 6 (pin 1 of S3, R27) | — |
| WEn | Fig. 1 U3 pin 27; Fig. 4 R29, S2 | upper column 16 (pin 27), upper columns 8 and 10 (S2, R29) | — |
| Yn | Fig. 2 U4 OE; Fig. 4 R28, S2, S3 | lower columns 8 and 10 (S2, R28), column 8 (pin 3 of S3) | upper column 9 (OE of U4) |
| SD0–SD7 | Fig. 2 U4 A1–A8; Fig. 3 R19–R26, switches | upper columns 34–41 (RN1, switches) | lower columns 9–16 (A1–A8) |
| CLR | Fig. 4 R30, S1, anode of D7; CLR of U1 | upper columns 54 and 56 (S1, R30) | upper column 7 (anode of D7) |

The netlist printed by `breadboard-fence check` was as in this table. With the two figures put together (box pins of the same name taken as one wire), it matched Figs. 1 to 3 of the schematic.
For example, the DQ0 line of board 2 was `B13.ENT, B13.DQ0, U3.DQ0`, OEn was `U3.OE, S3.1, R27.1`, Yn was `B13.Yn, S3.3, S2.2a, S2.2b, R28.1`, and
the DQ1 line of board 3 was `TA.DQ1, U4.B2, RN2.8, D7.K`. On the breadboard, one line of the schematic becomes several holes ("the U3 pin, the wire to board 1, the wire to board 3"),
gathered in separate holes of the same column. For S3, pin 1 (RUN) and the common (GND) of the schematic are pins 1 and 2 on the breadboard, and the PROG side is pin 3.

## Instrument settings

The instrument and its settings for running (Supplies, Wavegen and Logic of the AD3) are the same as in "Instrument settings" of [1-1](01-cpu-like.md), and the AD3 connects to board 1 (Fig. 4 of 1-1).
The oscilloscope and logic analyzer screens are the same as Figs. 5 and 6 of 1-1, so they are not shown here (a figure identical to one in an earlier exercise is not repeated).
Only for writing, W1 is set to put out one period at a time (procedure below).

**Writing procedure** (writes the sample program `FF FF FF FF FF B3 FF …`)

First set W1 of the AD3 Wavegen so that **each press puts out just one clock period** (Square, Amplitude 2.5 V, Offset 2.5 V,
repeat once (Burst 1), one period for each press of Run. The setting names have not been checked in WaveForms). Each clock advances the address of the PC by one.

1. Set Supplies to 5 V and turn it on. **Set S3 to PROG**. Leave all the switches (SW1, SW2) OFF (= `FF`). Do not press WRITE
2. **While holding S1, put out W1 once**. CLR takes effect and the address becomes 0 (all LEDs go off)
3. Press and release WRITE (S2). **`FF` has been written to address 0**
4. Put out W1 once. The address advances by one (check it on the LEDs). Press and release WRITE. Repeat 3 and 4 to **write `FF` to all of addresses 0–15**
   (16 writes and 15 advances; after address 15 it returns to 0)
5. While holding S1, put out W1 once to return the address to 0, then put out W1 5 times to reach address 5 (the LEDs show 0101)
6. **Turn ON switch 3 of SW1 (LDn) and switch 2 of SW2 (P2)** (= `B3`). Press and release WRITE. `B3` has been written to address 5
7. Run it: **set S3 to RUN**. While holding S1, put out W1 once to return the address to 0. Set W1 back to **continuous 1 Hz** (the instrument settings of 1-1) and release S1.
   The LEDs advance 0 1 2 3 4 5 3 4 5 3 … (the same as Fig. 5 of 1-1)

Rules to keep while writing:

- **When you put out W1 (advance the address), switches 1, 2 and 3 of SW1 (ENT, CLR, LDn) must be OFF**. During PROG the switch values appear on DQ and
  go straight to ENT, CLR, LDn and P0–P2 of the counter on board 1, so if you put out W1 with a word whose LDn is 0, such as `B3`, still set on the switches,
  the counter jumps instead of advancing. This is why `B3` is written to address 5 last
- Do not move the switches while WRITE is pressed. Press, release, and then move them
- Do not press WRITE when changing S3
- To read the words back, set S3 to RUN, put out W1 once while holding S1, set W1 to 1 Hz and watch the LEDs. To look at the addresses one at a time,
  stop W1 before returning to PROG

## Values to check

While running, the address moves as in the table of "Values to check" of 1-1 (0 1 2 3 4 5 3 4 5 3 …).

### Why the bus does not clash, and why a 74HC245 was chosen

- Only two things can drive the DQ lines, the SRAM (when OE is low) and U4 (when Yn is low), and **S3 never enables both at once**
  (RUN enables only the SRAM, PROG only U4, and in between both are off). When OE of the SRAM goes high, its outputs stop within tOHZ = 20 ns.
  The outputs of U4 appear within 46 ns after OE goes low (the maximum of ten of the SN74HC245, 25 °C). A hand takes tens of ms to move the switch, so they do not overlap.
  For S3, choose **a type that touches neither side in the middle of switching** (break before make). This depends on the product (not checked)
- **When WRITE takes WE low, the SRAM outputs stop regardless of OE** (the truth table of the datasheet: a write is CE = L and WE = L, and the outputs become inputs).
  When OE is high, the condition tWP > tWHZ + tDW (a note for when OE is low) does not apply
- **Connecting the switches to DQ through series resistors (1 kΩ or so) was not adopted**. In RUN, a closed switch would pull the SRAM output toward GND.
  The high output of the SRAM is guaranteed only to be 2.4 V or more at 1 mA, and pulling it to GND through 1 kΩ draws 2.4 mA, so the high level could fall below the input threshold of the 74HC163
  (3.15 V or more). To keep the switches from having any effect in RUN, a gate (U4) is needed

**Datasheet times and the margins of this circuit** (AS6C62256-55, 5 V)

| Item | Datasheet | This circuit |
| --- | --- | --- |
| tAA address → data | 55 ns or less | in RUN the data settles 55 ns after the address changes |
| tOHZ OE → outputs off | 20 ns or less | the SRAM outputs stop 20 ns after S3 is set to PROG (far faster than a hand) |
| tAW address → end of write | 50 ns or more | the address is set with W1 before WRITE is pressed (several ms or more) |
| tWP write pulse width | 45 ns or more | the time the button is held (several ms or more). Even if contact bounce produces short pulses, the data and address are the same, so the last long pulse writes the same word |
| tDW time the data is set before the end of the write | 25 ns or more | the switches are not moved (set them before pressing) |
| tDH / tWR / tAS | 0 ns or more | move the switches after releasing WRITE |

The upper limit of RUN is CLK → Q of U1, 41 ns (maximum of the 74HC163, 25 °C) + tAA of the SRAM, 55 ns + the time for the CLR line to return high (10 kΩ of R30 × about 45 pF ≈ 0.45 µs, and
about 0.38 µs from 0.7 V to 3.15 V) + the setup time of CLR of U1, 32 ns ≈ 0.51 µs, so **the estimated upper limit is about 2 MHz** (not measured.
The capacitance is an assumption that adds up the input capacitance, the diode and the stray capacitance of the breadboard). ENT and LDn go straight from the SRAM outputs to U1, so they are faster than this.
Making R30 4.7 kΩ would raise the limit, but this exercise runs at 1 Hz, so it stays at 10 kΩ.

**Current**: ICC of the SRAM is at most 45 mA (at the shortest cycle, datasheet). The 4 LEDs are 3.8 mA × 4 ≈ 15 mA.
Even with all 20 of the 10 kΩ pull-ups (8 for DQ, 8 for SD0–SD7, and 4 for OEn, Yn, WEn and CLR) low, they take 0.5 mA × 20 = 10 mA.
The quiescent currents of the 74HC163 and the 74HC245 are a few µA to tens of µA. **The total is about 70 mA at most**, well below the limits of 500 mA for the whole breadboard and 200 mA per hole
(the largest single wire is the 45 mA of the SRAM's +5 V).

**Turning the power off erases the contents of the SRAM**. An SRAM cannot remember its words unless the supply is at least 1.5 V (the minimum data retention voltage in the datasheet), and
this circuit has no battery. **Each time you turn the power on, write the 16 words again (at least addresses 0–5)**.
This is why the diode ROM, the DIP switch memory and real ROMs exist. A 6116 (2K × 8, 24 pins, 0.6 inch wide) can be used in the same way
(addresses A4–A10 to GND, data on IO0–IO7). It is not built in this exercise (availability has not been checked).

## Parts

The parts of board 1 are as in the parts table of [1-1](01-cpu-like.md) (U1, D1–D4, R1–R4).

| Symbol | Part | Value, part number | Qty |
| --- | --- | --- | --- |
| U3 | SRAM 32K × 8 (DIP-28, **0.6 inch wide**) | AS6C62256-55PCN (Alliance Memory) | 1 |
| U4 | 8-bit bus transceiver (DIP-20) | 74HC245 (SN74HC245N or similar) | 1 |
| SW1, SW2 | 4-position DIP switch (DIP-8, 0.3 inch wide) | same as 1-6 (2.54 mm pitch; a product in which switch n joins pin n and pin 9−n) | 2 |
| RN1, RN2 | resistor network (9-pin SIL, with a common pin) | 10 kΩ × 8 (RN1 = R19–R26 of Fig. 3, RN2 = R11–R18 of Fig. 1) | 2 |
| R27–R30 | resistor (1/4 W) | 10 kΩ | 4 |
| D7 | small-signal diode | 1N4148 | 1 |
| S1 | tactile switch (CLR) | 6 mm | 1 |
| S2 | tactile switch (WRITE) | 6 mm | 1 |
| S3 | slide switch (SPDT) | a type that touches neither side in the middle of switching (break before make) | 1 |
| — | breadboard | 2 half boards (boards 1 and 3), 1 full board (board 2) | 3 |

- The AS6C62256-55PCN is a 28-pin 600 mil PDIP, drawn in Fig. 5 with the fence's wide DIP placement. Its supply is 2.7–5.5 V. The SOP (330 mil) version does not fit a breadboard. Availability has not been checked

## Verification with LTspice

The logic of the SRAM, 74HC245 and counter is outside the scope of SPICE and rests on the tables in the text and the datasheet values. The analog values were checked with the same `sim/01-cpu-like.cir` as 1-1 (not measured).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| SRAM version (10 kΩ × 45 pF, 0.7 V to 3.15 V) | about 0.38 µs | 0.38 µs | Agrees |

</details>

## Sources

Original work. The propagation delay (CLK → Q, 41 ns maximum), the CLR setup time (32 ns), the input thresholds and the quiescent current of the 74HC163 are from TI's SN74HC163 datasheet (SCLS298D) (the same as 1-1).

SRAM figures:

- AS6C62256 (Alliance Memory, March 2016, rev 1.2):
  [https://www.alliancememory.com/wp-content/uploads/AS6C62256-23-March-2016-rev1.2.pdf](https://www.alliancememory.com/wp-content/uploads/AS6C62256-23-March-2016-rev1.2.pdf).
  tAA 55 ns or less, tOE 30 ns or less, tOHZ 20 ns or less, tAW 50 ns or more, tWP 45 ns or more, tDW 25 ns or more, tDH, tWR and tAS 0 ns or more,
  tWHZ 20 ns or less, VIL 0.6 V or less, VIH 2.4 V or more, VOH 2.4 V or more (−1 mA), VOL 0.4 V or less (2 mA), ICC 45 mA maximum (shortest cycle),
  supply 2.7–5.5 V, data retention voltage 1.5 V or more, 28-pin 600 mil PDIP (part number AS6C62256-55PCN), truth table (a write is CE = L and WE = L)
- SN74HC245 (TI, SCLS131F):
  [https://www.ti.com/lit/ds/symlink/sn74hc245.pdf](https://www.ti.com/lit/ds/symlink/sn74hc245.pdf).
  Guaranteed output ±6 mA (VOH 3.84 V or more, VOL 0.33 V or less), ten 46 ns maximum and tdis 40 ns maximum (25 °C, 4.5 V), quiescent current
- The part numbers and ratings of the resistor networks, DIP switches and slide switch, the Wavegen setting that puts out just one period, and the availability of the AS6C62256 have not been checked
- The upper limit of the clock (about 2 MHz) is an estimate calculated from the datasheet values above, not measured
