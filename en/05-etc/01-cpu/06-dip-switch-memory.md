---
book: etc
chapter: 1
id: 1-6
title: Memory from DIP switches — rewriting the word at address 5 with switches
tier: 300
source: 自作
board: BB
ja: 47d3a3996b139b8b0bbda7e674c20ebcb616bf2e
---

# 1-6 Memory from DIP switches — rewriting the word at address 5 with switches

The memory of the CPU-like circuit of [1-1](01-cpu-like.md) is a diode ROM, and changing the word at address 5 meant replugging a diode pin.
This exercise replaces only that memory with **4-position DIP switches**. Just flipping switches rewrites the word at address 5 to JUMP, HALT, CLR or
another jump address. No soldering and no plugging or unplugging of pins is needed.
The counter, the LEDs and the clock (board 1, Figs. 1, 3 and 4 of 1-1) stay as in 1-1, and the names of the lines that return from the memory to board 1 (ENT, CLR, LDn, P0–P2) and of
the address lines that come from board 1 (A0–A3) do not change either. A memory in which all 16 addresses are rewritten by hand (SRAM) is built in [1-7](07-sram-memory.md).

Comparison of the 3 memories:

| | Diode ROM (Figs. 2 and 4 of 1-1) | DIP switches (Figs. 1 and 2) | SRAM (Figs. 1–3 of [1-7](07-sram-memory.md)) |
| --- | --- | --- | --- |
| Rewriting a word | replug a diode pin | flip switches | make the word with switches and write it with a button |
| Addresses that can be rewritten | all, if diodes are added | **address 5 only** (more if rows are added) | all 16 addresses |
| When the power is turned off | kept | kept (the switch positions) | **lost (write it again)** |
| Breadboards | half + full | half + full | half + full + half |
| Main parts | 74HC154, 1N4148 | 74HC154, two 4-position DIP switches | AS6C62256, 74HC245 |
| Current (estimated maximum) | about 20 mA | about 20 mA | about 70 mA |
| Clock limit (calculated) | about 2 MHz | about 2 MHz | about 2 MHz |

All of them run on 5 V, and board 1 is the one half board of Fig. 4 of 1-1. The memory takes one full board (board 2) for the diodes and for the DIP switches, and one full board (board 2) and one half board (board 3) for the SRAM. The current is well below the limits of 200 mA per hole and 500 mA for the whole breadboard.
The circuit is used at 1 Hz, within the 3 MHz limit for a circuit built on a breadboard (the estimate of the upper limit is in each exercise).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/06-dip-switch-memory.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 DIP switch memory (only address 5 can be rewritten)
parts:
  U2: ic 14,12 74HC154
  A0: port 6,11.5
  A1: port 7,12
  A2: port 6,12.5
  A3: port 7,13
  VCC: vcc 14.5,6.5 5V
  GU: ground 14,18
  VCC: vcc 22,4 5V
  R5: resistor 22,5 22,7 10k
  SW1a: switch 22,8 22,10
  ENT: port 24,7
  VCC: vcc 25,4 5V
  R6: resistor 25,5 25,7 10k
  SW1c: switch 25,8 25,10
  LDn: port 27,7
  VCC: vcc 28,4 5V
  R7: resistor 28,5 28,7 10k
  SW1d: switch 28,8 28,10
  P0: port 30,7
  VCC: vcc 31,4 5V
  R8: resistor 31,5 31,7 10k
  SW2a: switch 31,8 31,10
  P1: port 33,7
  VCC: vcc 34,4 5V
  R9: resistor 34,5 34,7 10k
  SW2b: switch 34,8 34,10
  P2: port 36,7
  VCC: vcc 37,4 5V
  R10: resistor 37,5 37,7 10k
  SW1b: switch 37,8 37,10
  CLR: port 43,7
  S1: button 39,8 39,10
  GS: ground 39,10
wires:
  - U2.A0 -| 6,11.5
  - U2.A1 -| 7,12
  - U2.A2 -| 6,12.5
  - U2.A3 -| 7,13
  - U2.VCC |- 14.5,6.5
  - U2.GND |- 14,18
  - U2.E1 |- 14,18
  - U2.E2 |- 14,18
  - U2.Y5 -| 18,11
  - 18,11 -- 37,11
  - 22,4 -- 22,5
  - 22,7 -- 22,8
  - 22,10 -- 22,11
  - 22,7 -- 24,7
  - 25,4 -- 25,5
  - 25,7 -- 25,8
  - 25,10 -- 25,11
  - 25,7 -- 27,7
  - 28,4 -- 28,5
  - 28,7 -- 28,8
  - 28,10 -- 28,11
  - 28,7 -- 30,7
  - 31,4 -- 31,5
  - 31,7 -- 31,8
  - 31,10 -- 31,11
  - 31,7 -- 33,7
  - 34,4 -- 34,5
  - 34,7 -- 34,8
  - 34,10 -- 34,11
  - 34,7 -- 36,7
  - 37,4 -- 37,5
  - 37,7 -- 37,8
  - 37,10 -- 37,11
  - 37,7 -- 39,7 -- 43,7
  - 39,7 -- 39,8
notes:
  - text 22,14 small: "SW1 and SW2, 4-position DIP switches (SW1 1-4, SW2 1-2 used)"
  - text 22,15 small: "A column with its switch ON (closed) goes low at address 5"
  - text 22,16 small: "With the switch OFF (open), the resistor keeps it high (1)"
style:
  grid: off
  pitch: 1.2
```

</details>

- Y5 of the 74HC154 (pin 6, the row that goes low at address 5) connects through 6 switches to 6 columns.
  As in Fig. 2 of 1-1, the columns are pulled high by 10 kΩ pull-ups. **Only a column whose switch is ON (closed) goes low (0) at address 5.**
  A column whose switch is OFF (open) stays high (1), so the word at address 5 is `FF` with a 0 for each switch that is ON
- The switches are the DIP switches SW1 (4 positions) and SW2 (4 positions). Switches 1–4 of SW1 are ENT, CLR, LDn and P0, and switches 1 and 2 of SW2 are P1 and P2.
  Switches 3 and 4 of SW2 are not used (in the figure, `SW1a` is switch 1 of SW1, `SW1b` switch 2, and so on). One word is the upper 3 instruction bits (ENT, CLR, LDn) and
  the lower 3 operand bits (P0–P2)
- **Why no diodes are used**: with only one row, Y5, when Y5 is high (the address is not 5) a closed switch
  only connects the high Y5 to a high column, and nothing happens. When Y5 is low, a closed switch makes the column low.
  The low level is the low output of Y5 (0.26 V or less at 4 mA in the 74HC154 datasheet), lower than the roughly 0.65 V of the diode ROM.
  The current into the Y5 output is 0.5 mA × 6 = 3 mA even with all 6 columns low, within the guaranteed 4 mA
- **Why diodes are needed when rows are added**: if switches of 2 rows are connected to the same column, the selected row (low) and an unselected row (high)
  are joined through the 2 closed switches and the column, and a high output and a low output push against each other. Estimating the output resistances from the output guarantees of the datasheet
  (high is 3.98 V or more at 4 mA, low is 0.26 V or less at 4 mA) as about 130 Ω and about 65 Ω gives
  4.5 V ÷ 195 Ω ≈ 23 mA (calculated). A real output has a lower resistance, so this can exceed the absolute maximum of ±25 mA per output.
  **If you add rows, put a 1N4148 in series with each switch** (cathode on the row side, anode on the column side,
  the same direction as in the diode ROM). A high row can then no longer lift the column, and only the low row pulls it down.
  Each address needs two 4-position switches and 6 diodes

## Wiring diagram

**Wiring diagram (Fig. 2)**: board 1 stays as in Fig. 4 of 1-1, and the 74HC154, 2 DIP switches and the resistor network are built on board 2. The breadboards are half + full,
the same as the diode version. In a 4-position DIP switch (DIP-8), switch n connects pin n and pin 9−n.
These 2 pins are in **the same column** on either side of the gap, so one switch connects "the group of 5 holes above the gap" and "the group of 5 holes below the gap".
The upper group is **the column line** (the wires from the pull-up and from UQ), and the lower group is **Y5**.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/breadboard/06-dip-switch-memory.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 DIP switch memory
sheets:
  - name: board1
    board: half
    parts:
      AD:
        type: device
        at: top
        label: Analog Discovery 3
        pins: [V+, GND, W1, DIO4, DIO0, DIO1, DIO2, DIO3]
      UP:
        type: device
        at: top
        label: To board 2 (top)
        pins: [ENT, LDn, A3, A2, A1, A0, GND, +5V]
      DN:
        type: device
        at: bottom
        label: To board 2 (bottom)
        pins: [CLR, P0, P1, P2]
      U1: dip16 @ e10 74HC163
      R4: resistor e18 g18 820 cap=right
      D4: led h18(A) h19(K) red i=3.8mA vf=1.9V
      R3: resistor e21 g21 820
      D3: led h21(A) h22(K) red i=3.8mA vf=1.9V
      R2: resistor e24 g24 820
      D2: led h24(A) h25(K) red i=3.8mA vf=1.9V
      R1: resistor e27 g27 820
      D1: led h27(A) h28(K) red i=3.8mA vf=1.9V
    wires:
      - AD.V+ -- +t1 red
      - AD.GND -- -t2 black
      - -t1 -- -b1 black
      - +t30 -- +b30 red
      - UP.+5V -- +t29 red
      - UP.GND -- -t28 black
      - a10 -- +t10 red
      - j15 -- -b15 black
      - j16 -- +b16 red
      - j17 -- -b17 black
      - j19 -- -b19 black
      - j22 -- -b22 black
      - j25 -- -b25 black
      - j28 -- -b28 black
      - AD.W1 -- a9 yellow [v40, h81, v66]
      - AD.DIO4 -- b9 orange [v32, h62, v94]
      - c9 -- g9 yellow
      - h9 -- h11 yellow
      - b12 -- b27 green [v-10, h300]
      - b13 -- b24 green
      - c14 -- c21 green
      - d15 -- d18 green
      - AD.DIO0 -- a12 orange [v24, h63, v82]
      - AD.DIO1 -- a13 orange [v16, h45, v90]
      - AD.DIO2 -- a14 orange [v8, h26, v98]
      - AD.DIO3 -- a15 orange [v8, h7, v98]
      - UP.A0 -- a27 blue [v8, h19, v98]
      - UP.A1 -- a24 blue [h-2, v106]
      - UP.A2 -- a21 blue [v8, h-23, v98]
      - UP.A3 -- a18 blue [v16, h-45, v90]
      - UP.ENT -- a16 purple [h-7, v106]
      - UP.LDn -- a17 purple [v8, h-26, v98]
      - DN.CLR -- i10 white [v-8, h5, v-118]
      - DN.P0 -- i12 white [v-8, h5, v-118]
      - DN.P1 -- i13 white [v-8, h5, v-118]
      - DN.P2 -- i14 white [v-8, h-15, v-118]
  - name: board2
    board: full
    parts:
      UQ:
        type: device
        at: top
        label: From board 1
        pins: [A0, A1, A2, A3, ENT, CLR, LDn, P0, P1, P2, GND, +5V]
      U2: dip24 @ e3 74HC154
      SW1: dip8 @ e21 l=DIP1
      SW2: dip8 @ e25 l=DIP2
      RN1: sip9 @ b20 l=10k-8
      S1: button @ e31
    wires:
      - UQ.+5V -- +t61 red
      - UQ.GND -- -t60 black
      - -t1 -- -b1 black
      - a3 -- +t3 red
      - a8 -- -t8 black
      - a9 -- -t9 black
      - j14 -- -b14 black
      - UQ.A0 -- a4 blue [v8, h-183, v98]
      - UQ.A1 -- a5 blue [v16, h-203, v90]
      - UQ.A2 -- a6 blue [v24, h-223, v82]
      - UQ.A3 -- a7 blue [v32, h-243, v74]
      - UQ.ENT -- a21 purple [h-3, v106]
      - UQ.CLR -- a22 white [h-3, v106]
      - UQ.LDn -- a23 purple [v8, h-23, v98]
      - UQ.P0 -- a24 white [v16, h-43, v90]
      - UQ.P1 -- a25 white [v24, h-63, v82]
      - UQ.P2 -- a26 white [v32, h-83, v74]
      - a20 -- +t20 red
      - i8 -- i21 orange
      - g21 -- g22 orange
      - h22 -- h23 orange
      - g23 -- g24 orange
      - h24 -- h25 orange
      - g25 -- g26 orange
      - d22 -- d31 gray
      - j31 -- -b31 black
```

</details>

- U2 (74HC154) is in the same columns 3–14 as on board 2 of Fig. 4 of 1-1 (the 0.3 inch wide type). Y5 is pin 6 (below column 8), and an orange wire (`i8` → `i21`) takes it to the lower group of the switches
- SW1 is in columns 21–24 and SW2 in columns 25–28 (notch on the left). Switch n connects the upper and lower sides of its nth column.
  The lower groups are joined by 5 short orange wires (between `g21`–`g26` and `h22`–`h25`), which carry Y5 to all 6 columns (4 columns of SW1 and 2 columns of SW2)
- The 10 kΩ resistors are one **resistor network (SIL, 9 pins, common pin at +5 V)**. Plug the common pin (pin 1) into column 20 and the other 8 pins into the upper groups of columns 21–28 (row b), and
  run a red wire from the column of the common pin to the + rail (`a20` → `+t20`). Each hole takes one pin or wire. 6 separate resistors do the same, but
  there is no hole for a resistor in the same columns as the switches, and the resistor network needs shorter wiring
- The wires from UQ bring ENT, CLR, LDn, P0, P1 and P2 to the upper holes of columns 21–26 (`a21`–`a26`). S1 does the same job as on board 2 of Fig. 4 of 1-1:
  a gray wire goes from hole `d22` of the CLR column (column 22) to the upper pin of S1 in column 31, and the lower pin goes to the − rail

In the netlist from `breadboard-fence check`, Y5 is `U2.Y5, SW1.1, SW1.2, SW1.3, SW1.4, SW2.1, SW2.2` and
the CLR column is `UQ.CLR, SW1.7, RN1.3, S1.1a, S1.1b`, and so on, which agrees with the schematic in Fig. 1. Pins 1–4 of a switch are on the Y5 side (the lower group), and
pins 5–8 on the column side (the upper group).

**Checking the limits of the breadboard (DIP switch version)**: the voltage is 5 V. The current is 3.8 mA × 4 ≈ 15 mA with all 4 LEDs lit, 0.5 mA × 6 = 3 mA with all 6 columns low, and
a few µA of IC quiescent current, so **the total is about 20 mA at most** (the same as the diode version). The clock limit is also the same. It is set by the time for a column to return high
(10 kΩ × 30 pF of breadboard stray capacitance ≈ 0.3 µs) and is estimated at about 2 MHz (calculated from datasheet maximums, not measured).
The contact resistance and the rating of a DIP switch depend on the product. This circuit passes only 0.5 mA at 5 V, which should be within the range of ordinary DIP switches, but
the rating of the product you choose has not been checked.

## Instrument settings

The instrument and its settings (Supplies, Wavegen and Logic of the AD3) are the same as in "Instrument settings" of [1-1](01-cpu-like.md), and the AD3 connects to board 1 of Fig. 2.
The oscilloscope and logic analyzer screens are the same as Figs. 5 and 6 of 1-1, so they are not shown here (a figure identical to one in an earlier exercise is not repeated).

## Values to check

Rewriting table (only the switches to turn ON are listed; the others are OFF):

| Instruction | Word | Switches to turn ON | Address sequence |
| --- | --- | --- | --- |
| NEXT | `FF` | (all OFF) | +1 at address 5 too (goes 0 1 2 3 4 5 6 7 … 15 0 …) |
| **JUMP 3** (original) | `B3` | SW1 switch 3 (LDn), SW2 switch 2 (P2) | 0 1 2 3 4 5 3 4 5 3 … |
| JUMP 7 | `B7` | SW1 switch 3 (LDn) | 0 1 2 3 4 5 7 8 9 … 15 0 … (after 7 it goes on to 8, and after 15 it returns to 0) |
| JUMP 0 | `B0` | SW1 switch 3 (LDn), SW1 switch 4 (P0), SW2 switch 1 (P1), SW2 switch 2 (P2) | 0 1 2 3 4 5 0 1 2 … (6 seconds per round) |
| HALT | `E3` | SW1 switch 1 (ENT), SW2 switch 2 (P2) | 0 1 2 3 4 5 and stops |
| CLR | `D3` | SW1 switch 2 (CLR), SW2 switch 2 (P2) | 0 1 2 3 4 5 0 1 2 3 4 5 … |

- The jump address is limited to 0–7 (because D = P3, pin 6 of U1, is connected to GND). The bit of a switch that is ON becomes 0.
  Switches 3 and 4 of SW2 are free
- The words at addresses other than 5 stay `FF` (NEXT). To rewrite the words at other addresses too, use the build described under "when rows are added" above

## Parts

The parts of board 1 are as in the parts table of [1-1](01-cpu-like.md) (U1, D1–D4, R1–R4). The 2 diodes D5 and D6 of 1-1 are not needed.

| Symbol | Part | Value, part number | Qty |
| --- | --- | --- | --- |
| U2 | 4 → 16 decoder (DIP-24, 0.3 inch wide) | 74HC154 (CD74HC154EN or similar. The `E` type is 0.6 inch wide and does not fit on the breadboard) | 1 |
| SW1, SW2 | 4-position DIP switch (DIP-8, 0.3 inch wide) | 2.54 mm pitch. A type where switch n connects pin n and pin 9−n | 2 |
| RN1 | resistor network (SIL 9 pins, with common) | 10 kΩ × 8 (also serves as the 6 resistors R5–R10 of Fig. 1; the other 2 are free) | 1 |
| S1 | tactile switch | 6 mm | 1 |
| — | breadboard | one half board (board 1), one full board (board 2) | 2 |

## Verification with LTspice (not applicable)

The logic of the 74HC154 and the switches is outside the scope of SPICE and rests on the tables in the text and on datasheet values.
The time for a column to return high (10 kΩ × 30 pF) and the current estimate come from the same build as the diode ROM and rest on "Verification with LTspice" of 1-1.
The low level of a column in the DIP switch version (the low output of Y5, 0.26 V or less) is a datasheet value and was not simulated.

## Sources

Original work. The pin arrangement and truth table of the 74HC154, its output guarantee (VOH 3.98 V or more and VOL 0.26 V or less at 4 mA) and absolute maximum (output ±25 mA) are from
TI's [CD74HC154 datasheet](https://www.ti.com/lit/ds/symlink/cd74hc154.pdf) (SCHS152D). The behavior of the 74HC163 is as in the sources of [1-1](01-cpu-like.md).

- The part numbers and ratings of the resistor network and DIP switches have not been checked
- The clock limit (about 2 MHz) and the current when outputs push against each other (about 23 mA) are estimates calculated from datasheet values and were not measured
