---
book: etc
chapter: 1
id: 1-4
title: A CPU-like circuit — adding an ACC and an adder to the PC and ROM to do sums
tier: 300
source: 自作
board: BB
ja: 747aee590879c6ec7eded40278d76060fb0d4a35
---

# 1-4 A CPU-like circuit — adding an ACC and an adder to the PC and ROM to do sums

The CPU-like circuit of [1-1 (in Japanese)](../../../05-etc/01-cpu/01-cpu-like.md) only moved through addresses and did no calculation.
This exercise takes the program counter (PC, 74HC163) and the diode ROM (74HC154) of 1-1, adds the register of
[1-3](03-register.md) as an **ACC (accumulator, the register that holds the answer of a calculation)**, and puts
the adder (74HC283) of [1-2](02-alu-like.md) in front of the ACC.
With one more instruction in the instruction table, **ADD (add the operand to the ACC)**, the program `73 72 B1`

- adds 3 to the ACC at address 0,
- adds 2 at address 1,
- jumps to address 1 at address 2,

and repeats on a 1 Hz clock. Follow by eye how the ACC on the LEDs goes 0 → 3 → 5 → 5 → 7 → 7 → 9 …, rising by 2 every 2 clocks,
and how after 15 it returns to 17 − 16 = 1.

**Fetching an instruction, decoding it and executing it** all happen within one clock.
This is the smallest form of a CPU. Subtraction (the SUB of 1-2) and conditional jumps on the value of the ACC are not built.

What we look at is 0 or 1 and the order of the values, so the screen is a logic analyzer screen, not an oscilloscope.

## Overall structure

Fig. 1 is the block diagram of the whole. It takes 3 breadboards.

- **Board 1**: the PC (74HC163), the clock (AD3 W1) and the address LEDs. **Exactly as in Figs. 1, 3 and 4 of 1-1**; not one wire changes
- **Board 2**: the memory (74HC154 and diodes). Board 2 of Figs. 2 and 4 of 1-1 is rebuilt for the new program and the ADDn column (Figs. 2 and 6)
- **Board 3**: the ACC (74HC273), the adder (74HC283), the 74HC157 and the ACC LEDs. Built new (Figs. 3, 4 and 7)

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/plantuml/04-cpu-mimic.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "Clock\nAD3 W1 (1 Hz)" as CLK #FFF8E1
rectangle "PC (board 1)\n74HC163\naddress A0-A3" as PC #E8F0FE
rectangle "Memory (board 2)\n74HC154 + diodes\nword = 4-bit instruction + operand" as ROM #FDECEA
rectangle "Adder (board 3)\n74HC283\nACC + operand" as ADD #E6F4EA
rectangle "Select (board 3)\n74HC157\nsum when ADDn is 0" as MUX #E6F4EA
rectangle "ACC (board 3)\n74HC273\n4 bits" as ACC #F3E5F5

CLK --> PC : CLK
CLK --> ACC : CLK
PC --> ROM : A0-A3
ROM --> PC : ENT, CLR, LDn, P0-P2
ROM --> ADD : P0-P2 (operand)
ROM --> MUX : ADDn
ADD --> MUX : sum S0-S3
MUX --> ACC : D
ACC --> ADD : ACC0-ACC3
ACC --> MUX : ACC0-ACC3 (present value)
@enduml
```

</details>

1. At the rising clock edge, the PC advances the address (or jumps), and at the same time the ACC takes in the value on D
2. The memory outputs the word at the address. The upper 4 bits of the word are the instruction and the lower 4 bits the operand
3. Of the 4 instruction lines (ENT, CLR, LDn, ADDn), 3 go to the PC and ADDn goes to the 74HC157. The operand lines P0–P2 go to both the PC and the adder
4. The adder calculates ACC + operand, and the 74HC157, following ADDn, chooses "the sum" or "the present ACC" and puts it into D of the ACC
5. **At the next rising edge, the PC and the ACC take their new values at the same time**

## Instruction table

The instruction codes of 1-1 have the form "only one line is 0", and the top instruction bit Op3 was unused.
**This Op3 becomes ADDn (0 adds).** The 0 bit itself is the control line, so again no decoding gate IC is needed.

| Instruction | Code (upper 4 bits) | ADDn (Op3) | LDn (Op2) | CLR (Op1) | ENT (Op0) | PC at the next clock | ACC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| NEXT | F = 1111 | 1 | 1 | 1 | 1 | increases by 1 | unchanged |
| HALT | E = 1110 | 1 | 1 | 1 | **0** | stops | unchanged |
| CLR | D = 1101 | 1 | 1 | **0** | 1 | becomes 0 | unchanged |
| JUMP | B = 1011 | 1 | **0** | 1 | 1 | becomes the operand | unchanged |
| **ADD (new)** | **7 = 0111** | **0** | 1 | 1 | 1 | increases by 1 | **ACC + operand** |

- The behavior of the PC is the same as in the decoding table of 1-1 and is decided by Op0–Op2 alone. The behavior of the ACC is decided by Op3 (ADDn) alone
- So a code with two 0 bits does two instructions at once. For example 3 = 0011 "adds and then jumps to the operand address", and
  6 = 0110 "adds on every clock while the PC stays stopped". The program of this exercise does not use them
- **The operand is 3 bits (0–7).** As in 1-1, D of the 74HC163 (pin 6) is connected to GND, and B3 of the adder is also GND.
  ADD can add 0–7, and JUMP can jump to addresses 0–7

## Program (ROM contents)

| Address | Word | Instruction | Operand | Diodes (at the 0 bits) |
| --- | --- | --- | --- | --- |
| 0 | `73` | ADD 3 | 3 = 011 | D14 (ADDn), D11 (P2) |
| 1 | `72` | ADD 2 | 2 = 010 | D15 (ADDn), D16 (P0), D12 (P2) |
| 2 | `B1` | JUMP 1 | 1 = 001 | D17 (LDn), D18 (P1), D13 (P2) |
| 3–15 | `FF` | NEXT | not used | none (these addresses are never reached) |

- There are 8 diodes in all. **Remove D5 and D6 at address 5 of 1-1** (address 5 is never reached, but left in place they would keep the word at `B3`)
- `73` = 0111 0011. The 0 bits are Op3 (ADDn) and bit 2 of the operand (P2). Bit 3 of the operand is always 0 (GND), so it needs no diode
- `B1` = 1011 0001. The 0 bits are Op2 (LDn) and bits 1 (P1) and 2 (P2) of the operand

## Design decisions

1. **Board 1 stays as it is.** The PC, the clock and the address LEDs are wired as in Fig. 4 of 1-1, and the lines to board 2 carry the same names.
   Only the clock for board 3 is added: one wire from the free hole `c9` above column 9 of board 1 (the column of W1)
2. **The ACC is the register of 1-3 (74HC273 + 74HC157).** In 1-3, LOAD was a switch. Here ADDn from the ROM takes the place of LOAD.
   But the sense is reversed: **when ADDn is 0, the sum is chosen**. The 74HC157 selects A when its select input is low, so with the sum on A and the present ACC on B no inverter is needed
3. **The adder is just the 74HC283 of 1-2.** The subtraction XOR (74HC86) and the overflow V are left out, because the only instruction is ADD.
   CIN and B3 are tied to GND, and COUT is not used
4. **The PC and the ACC share one clock.** As written in 1-3, the write enable is made by feeding back to D, so no gate to stop the clock is needed.
5. **The switch S2 that clears the ACC is separate, on board 3.** The CLR of the 74HC273 is asynchronous (0 the moment it is pressed), while the CLR of the 74HC163 is synchronous (at the next rising edge).
   If the CLR column of the ROM were connected to the 74HC273, then when the output of the 74HC154 glitches very briefly at the moment the address changes (when the row of a CLR instruction is selected for an instant),
   the ACC could be cleared to 0. A glitch that has no effect on the synchronous 74HC163 does affect an asynchronous CLR
6. **One AD3 is the only instrument.** DIO0–DIO4 are as in 1-1 (the address and CLK), and DIO5–DIO8 go to the ACC on board 3

## Schematic

The schematic of the PC and the clock is **Fig. 1 of 1-1**, and the address LEDs are **Fig. 3 of 1-1**, unchanged. This exercise has 3 schematic figures: Fig. 2 is the memory, Fig. 3 the ACC and the adder, Fig. 4 the display of the ACC.
**Terminals with the same name (A0–A3, ENT, CLR, LDn, P0–P2, ADDn, ACC0–ACC3, CLK) are the same wire across the figures.** They also connect to the terminals of the same name in Fig. 1 of 1-1.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/04-cpu-mimic-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Memory (74HC154 + 8 diodes) and instruction lines
parts:
  U2: ic 6,8 74HC154
  A0: port 2,7.5
  A1: port 3,8
  A2: port 2,8.5
  A3: port 3,9
  VCC: vcc 6,3 5V
  GU: ground 6,14
  VCC: vcc 14,2 5V
  R10: resistor 14,2 14,4 10k
  D11: diode 15,8 15,6
  D12: diode 15,11 15,9
  D13: diode 15,14 15,12
  P2: port 14,14
  VCC: vcc 18,2 5V
  R11: resistor 18,2 18,4 10k
  D14: diode 19,8 19,6
  D15: diode 19,11 19,9
  ADDn: port 18,11
  VCC: vcc 22,2 5V
  R8: resistor 22,2 22,4 10k
  D16: diode 23,11 23,9
  P0: port 22,11
  VCC: vcc 26,2 5V
  R7: resistor 26,2 26,4 10k
  D17: diode 27,14 27,12
  LDn: port 26,14
  VCC: vcc 30,2 5V
  R9: resistor 30,2 30,4 10k
  D18: diode 31,14 31,12
  P1: port 30,14
  VCC: vcc 34,2 5V
  R5: resistor 34,2 34,4 10k
  ENT: port 34,6
  VCC: vcc 38,2 5V
  R6: resistor 38,2 38,4 10k
  S1: button 40,6 40,8
  GS: ground 40,8
  CLR: port 38,8
wires:
  - U2.A0 -| 2,7.5
  - U2.A1 -| 3,8
  - U2.A2 -| 2,8.5
  - U2.A3 -| 3,9
  - U2.VCC |- 6,3
  - U2.GND |- 6,14
  - U2.E1 |- 6,14
  - U2.E2 |- 6,14
  - U2.Y0 -| 11,6
  - U2.Y1 -| 10,9
  - U2.Y2 -| 9,12
  - 14,8 -- 15,8
  - 14,11 -- 15,11
  - 14,14 -- 15,14
  - 14,4 -- 14,8 -- 14,11 -- 14,14
  - 18,8 -- 19,8
  - 18,11 -- 19,11
  - 18,4 -- 18,8 -- 18,11
  - 22,11 -- 23,11
  - 22,4 -- 22,11
  - 26,14 -- 27,14
  - 26,4 -- 26,14
  - 30,14 -- 31,14
  - 30,4 -- 30,14
  - 34,4 -- 34,6
  - 38,6 -- 40,6
  - 38,4 -- 38,6 -- 38,8
  - 11,6 -- 15,6 -- 19,6
  - 10,9 -- 15,9 -- 19,9 -- 23,9
  - 9,12 -- 15,12 -- 27,12 -- 31,12
notes:
  - text 2,16 small: "E1 and E2 (pins 18 and 19) to GND, always enabled"
style:
  grid: on
  pitch: 1.2
```

</details>

- U2 (74HC154) is the same as in Fig. 2 of 1-1. At addresses 0–2, only one of Y0–Y2 (pins 1, 2, 3) goes low
- The 3 horizontal lines are rows (Y0, Y1, Y2) and the 7 vertical lines are columns (P2, ADDn, P0, LDn, P1, ENT, CLR). **Every column is pulled up to +5 V through 10 kΩ**, and
  only where there is a diode does the column go low (0) when that row is low. Where a row and a column cross without a dot, they are not connected
- The diodes face the same way as in 1-1: the cathode (the side with the band) to the row, the anode to the column
- The only new column is ADDn (R11). R5–R10 are the same resistors as in Fig. 2 of 1-1, and the columns have the same names
- The ENT and CLR columns have no diodes in this program. S1 is, as in 1-1, the switch that sets the PC to 0

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/04-cpu-mimic-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 ACC 74HC273, adder 74HC283 and selector 74HC157
parts:
  U3: ic 8,8 CD74HC283
  VCC: vcc 8,4 5V
  GU3: ground 8,12
  ACC0: port 4,6
  P0: port 2,6.5
  ACC1: port 4,7
  P1: port 2,7.5
  ACC2: port 4,8
  P2: port 2,8.5
  ACC3: port 4,9
  GB3: ground 5,9.5 r90
  GCI: ground 5,10 r90
  U4: ic 20,8 74HC157
  VCC: vcc 20,4 5V
  GU4: ground 20,13
  ADDn: port 15,6
  ACC0: port 16,7
  ACC1: port 16,8
  ACC2: port 16,9
  ACC3: port 16,10
  U5: ic 30,9.5 74HC273
  VCC: vcc 30,5 5V
  GU5: ground 30,13
  GD5: ground 26,9.5 r90
  GD6: ground 26,10 r90
  GD7: ground 26,10.5 r90
  GD8: ground 26,11 r90
  CLK: port 26,11.5
  VCC: vcc 34,4 5V
  R12: resistor 34,4 34,6 10k
  S2: button 34,6 37,6
  GS2: ground 37,6
  ACC0: port 34,8
  ACC1: port 36,8.5
  ACC2: port 34,9
  ACC3: port 36,9.5
wires:
  - U3.VCC |- 8,4
  - U3.GND |- 8,12
  - U3.A0 -| 4,6
  - U3.B0 -| 2,6.5
  - U3.A1 -| 4,7
  - U3.B1 -| 2,7.5
  - U3.A2 -| 4,8
  - U3.B2 -| 2,8.5
  - U3.A3 -| 4,9
  - U3.B3 -| 5,9.5
  - U3.CIN -| 5,10
  - U3.S0 -| 12,6.5
  - 12,6.5 -| U4.1A
  - U3.S1 -- U4.2A
  - U3.S2 -| 13,8.5
  - 13,8.5 -| U4.3A
  - U3.S3 -| 11,9.5
  - 11,9.5 -| U4.4A
  - U4.VCC |- 20,4
  - U4.GND |- 20,13
  - U4.G |- 20,13
  - U4.A/B -| 15,6
  - U4.1B -| 16,7
  - U4.2B -| 16,8
  - U4.3B -| 16,9
  - U4.4B -| 16,10
  - U4.1Y -- U5.1D
  - U4.2Y -- U5.2D
  - U4.3Y -- U5.3D
  - U4.4Y -- U5.4D
  - U5.5D -| 26,9.5
  - U5.6D -| 26,10
  - U5.7D -| 26,10.5
  - U5.8D -| 26,11
  - U5.CLK -| 26,11.5
  - U5.VCC |- 30,5
  - U5.GND |- 30,13
  - U5.CLR |- 34,6
  - U5.1Q -| 34,8
  - U5.2Q -| 36,8.5
  - U5.3Q -| 34,9
  - U5.4Q -| 36,9.5
notes:
  - text 2,14 small: "B3 and CIN of U3 are GND. The operand is 3 bits, P0 to P2"
  - text 2,15 small: "U4 picks A (sum) if ADDn is 0, B (present ACC) if 1"
style:
  grid: on
  pitch: 1.2
```

</details>

- A of U3 (74HC283) takes the ACC and B the operand (P0–P2, with B3 at GND); the sum comes out on S0–S3. CIN is GND
- A of U4 (74HC157) takes the sum and B the present ACC. **ADDn = 0 selects A (the sum), 1 selects B (the present ACC)**
- U5 (74HC273) is connected as in Fig. 2 of 1-3, and its Q outputs become ACC0–ACC3. CLK is the same line as W1 on board 1
- Pressing S2 pulls CLR of U5 low, and the ACC goes to 0 without waiting for the clock. R12 (10 kΩ) pulls CLR up to +5 V
- The 4 sum lines of U3 (S0–S3) are spaced half a grid square apart and the A inputs of U4 one square apart, so the wires step across

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/04-cpu-mimic-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 4 Showing the ACC (4 LEDs)
parts:
  ACC0: port 2,2
  R21: resistor 3,2 6,2 820
  D21: led 6,2 9,2 red
  GA1: ground 9,2
  ACC1: port 2,4
  R22: resistor 3,4 6,4 820
  D22: led 6,4 9,4 red
  GA2: ground 9,4
  ACC2: port 2,6
  R23: resistor 3,6 6,6 820
  D23: led 6,6 9,6 red
  GA3: ground 9,6
  ACC3: port 2,8
  R24: resistor 3,8 6,8 820
  D24: led 6,8 9,8 red
  GA4: ground 9,8
wires:
  - 2,2 -- 3,2
  - 2,4 -- 3,4
  - 2,6 -- 3,6
  - 2,8 -- 3,8
style:
  grid: on
  pitch: 1.2
```

</details>

- Connect an 820 Ω resistor and a red LED to each of ACC0–ACC3. 1 lights the LED. The current is (5 − 1.9) ÷ 820 ≈ 3.8 mA (a forward voltage of 1.9 V is an assumption)

## Wiring diagram

**Three breadboards** (one half, two full). Board 1 is the half board of Fig. 4 (board 1) of 1-1; boards 2 and 3 are full boards.
The 3 ICs (26 columns) and 4 LEDs (12 columns) of board 3 do not fit in the free space of board 2, so one more full board is added.

**Board 1** is built exactly as in [Fig. 4 of 1-1 (in Japanese)](../../../05-etc/01-cpu/01-cpu-like.md). The only addition is one wire from the free hole `c9` in the W1 column to CLK on board 3.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/breadboard/04-cpu-mimic-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 6 Board 2 — memory (74HC154 and 8 diodes)
board: full
parts:
  UP:
    type: device
    at: top
    label: From board 1
    pins: [A0, A1, A2, A3, P0, P2, LDn, P1, ENT, CLR, GND, +5V]
  DN:
    type: device
    at: bottom
    label: To board 3
    pins: [GND, P0, ADDn, P2, P1, +5V]
  U2: dip24 @ e3 74HC154
  R8: resistor a16 +t16 10k
  R11: resistor a22 +t22 10k
  R10: resistor a28 +t28 10k cap=left
  R7: resistor a35 +t35 10k cap=left
  R9: resistor a38 +t38 10k cap=left
  R5: resistor a41 +t41 10k cap=left
  R6: resistor a44 +t44 10k cap=left
  D16: diode b16(A) b19(K)
  D15: diode c22(A) c19(K) cap=above
  D14: diode b22(A) b25(K)
  D11: diode c28(A) c25(K) cap=above
  D12: diode d28(A) d19(K)
  D13: diode c29(A) c32(K)
  D17: diode b35(A) b32(K)
  D18: diode d38(A) d32(K)
  S1: button @ e46
wires:
  - UP.+5V -- +t61 red [v2]
  - UP.GND -- -t60 black [v10]
  - DN.+5V -- +b40 red
  - DN.GND -- -b15 black
  - +t62 -- +b62 red
  - -t1 -- -b1 black
  - a3 -- +t3 red
  - a8 -- -t8 black
  - a9 -- -t9 black
  - j14 -- -b14 black
  - j46 -- -b46 black
  - UP.A0 -- a4 blue
  - UP.A1 -- a5 blue
  - UP.A2 -- a6 blue
  - UP.A3 -- a7 blue
  - h3 -- h25 orange
  - e25 -- f25 orange
  - i4 -- i19 orange
  - e19 -- f19 orange
  - g5 -- g32 orange
  - e32 -- f32 orange
  - e28 -- f28 yellow
  - e29 -- f29 yellow
  - h28 -- h29 yellow
  - UP.P0 -- c16 white
  - UP.P2 -- b28 yellow
  - UP.LDn -- c35 purple [v42, h115]
  - UP.P1 -- b38 green [v34, h135]
  - UP.ENT -- c41 purple [v26, h155]
  - UP.CLR -- b44 brown [v18, h175]
  - c44 -- c46 brown
  - e16 -- f16 white
  - e22 -- f22 pink
  - e38 -- f38 green
  - DN.P0 -- j16 white
  - DN.ADDn -- j22 pink
  - DN.P2 -- j28 yellow
  - DN.P1 -- j38 green
```

</details>

- As in 1-1, power comes in from board 1 (from the top box to columns 61 and 60 of the top rails) and is passed on to board 3 (from `+b40` and `-b15` of the bottom rails to the bottom box). **Red is used only for +5 V wires and black only for GND wires**
- U2 (74HC154, 0.3 inch wide) is in columns 3–14, as on board 2 of Fig. 4 of 1-1. Y0, Y1 and Y2 are pins 1, 2 and 3 (lower columns 3, 4, 5)
- **Rows**: Y0 runs right on the orange wire `h3` → `h25`, Y1 on `i4` → `i19` and Y2 on `g5` → `g32`, and each goes up to the upper group with a short wire across the gap (`e25 -- f25` and so on).
  Column 25 is the Y0 row, column 19 the Y1 row and column 32 the Y2 row
- **Columns**: column 16 = P0, column 22 = ADDn, columns 28 and 29 = P2 (both columns go down to the lower group with short wires across the gap and are joined by `h28 -- h29`), column 35 = LDn, column 38 = P1, column 41 = ENT, column 44 = CLR.
  The 10 kΩ resistor of each column goes from row a to the top + rail
- **Diodes** (1N4148) lie flat in rows b, c and d, with the anode in the column and the cathode (the side with the band) in the row's column.
  D12 (column 28 → column 19) and D18 (column 38 → column 32) are long and pass over the row d holes of the columns between. Nothing goes into the holes they pass over
- S1 is in columns 46–48. Its upper group is joined to the CLR column (column 44) by a brown wire, and its lower group goes down to the bottom − rail
- **Box wires**: the top box (from board 1) plugs down into `a4`–`a7`, `c16`, `b28`, `c35`, `b38`, `c41` and `b44`. For the bottom box (to board 3), P0, ADDn, P2 and P1
  are brought down to the lower group by short wires across the gap (`e16 -- f16`, `e22 -- f22`, `e28 -- f28`, `e38 -- f38`) and leave downward from `j16`, `j22`, `j28` and `j38`. The wires of the two boxes do not cross
- Of the column resistors, R10, R7, R9, R5 and R6 have their labels written vertically to the left of the resistor, so that wires coming down from above do not run over the labels
- Wire colors: white = P0, green = P1, yellow = P2, purple = LDn and ENT, brown = CLR, pink = ADDn, blue = address, orange = rows

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/breadboard/04-cpu-mimic-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 7 Board 3 — ACC 74HC273, adder 74HC283, 74HC157, LEDs
board: full
parts:
  IN:
    type: device
    at: top
    label: From boards 1, 2
    pins: [P0, P1, P2, +5V, GND, ADDn, CLK]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (DIO5-8)
    pins: [GND, DIO8, DIO7, DIO6, DIO5]
  U3: dip16 @ e3 74HC283
  U4: dip16 @ e14 74HC157
  U5: dip20 @ e26 74HC273
  S2: button @ e22
  R12: resistor j26 +b26 10k
  R24: resistor e43 g43 820
  D24: led c43(A) c44(K) red i=3.8mA vf=1.9V
  R23: resistor e46 g46 820
  D23: led c46(A) c47(K) red i=3.8mA vf=1.9V
  R22: resistor e49 g49 820
  D22: led c49(A) c50(K) red i=3.8mA vf=1.9V
  R21: resistor e52 g52 820
  D21: led c52(A) c53(K) red i=3.8mA vf=1.9V
wires:
  - IN.+5V -- +t5 red
  - IN.GND -- -t6 black
  - AD.GND -- -b40 black
  - +t63 -- +b63 red
  - -t63 -- -b63 black
  - a3 -- +t3 red
  - a8 -- -t8 black
  - a14 -- +t14 red
  - a15 -- -t15 black
  - a26 -- +t26 red
  - a28 -- -t28 black
  - a29 -- -t29 black
  - a32 -- -t32 black
  - a33 -- -t33 black
  - a22 -- -t22 black
  - a44 -- -t44 black
  - a47 -- -t47 black
  - a50 -- -t50 black
  - a53 -- -t53 black
  - j9 -- -b9 black
  - j10 -- -b10 black
  - j21 -- -b21 black
  - j35 -- -b35 black
  - IN.P0 -- a1 white
  - e1 -- f1 white
  - j1 -- j8 white
  - IN.P1 -- a2 green
  - e2 -- f2 green
  - h2 -- h4 green
  - IN.P2 -- a4 yellow
  - IN.ADDn -- a12 pink
  - e12 -- f12 pink
  - j12 -- j14 pink
  - IN.CLK -- a35 purple
  - a9 -- a16 orange [v10, h140]
  - b5 -- b20 blue
  - c6 -- c19 orange
  - d7 -- d17 blue
  - a17 -- b40 blue [v10, h460]
  - b21 -- b38 green
  - c20 -- c41 blue
  - d18 -- d37 green
  - e37 -- f37 green
  - e38 -- f38 green
  - e40 -- f40 blue
  - e41 -- f41 blue
  - g3 -- g18 orange
  - h5 -- g19 blue [v-10, h280]
  - h6 -- h15 orange
  - i7 -- i16 blue
  - h16 -- h27 blue
  - i17 -- h28 green [v-10, h220]
  - i19 -- i30 blue
  - j20 -- j29 green [v-10, h180]
  - g24 -- g26 brown
  - g27 -- h52 blue [v10, h500]
  - h30 -- h49 blue [v10, h380]
  - g31 -- g41 blue
  - h32 -- h38 green
  - i33 -- j37 green [v10, h80]
  - i34 -- i40 blue
  - h40 -- h43 blue
  - i41 -- i46 blue
  - AD.DIO8 -- j43 orange
  - AD.DIO7 -- j46 orange
  - AD.DIO6 -- j49 orange
  - AD.DIO5 -- j52 orange
```

</details>

- Power: the +5 V and GND of the top box (from board 2) go into columns 5 and 6 of the top rails, and the top and bottom rails are joined at the right end (column 63)
- **IC orientation**: all 3 have the notch on the left. U3 (74HC283) is in columns 3–10, U4 (74HC157) in columns 14–21, U5 (74HC273) in columns 26–35
- B3 of U3 (upper column 8) goes to the top − rail and CIN (lower column 9) to the bottom − rail. G of U4 (upper column 15) goes to the top − rail. 5D–8D of U5 (upper columns 28, 29, 32, 33) go to the top − rail
- **Wires that change groups**: ACC2, ACC3, 3Y and 4Y have their pins in the upper group on the U3/U4 side and in the lower group on the U5 side. Wires in the upper group carry them over U5 to columns 37–41,
  short wires across the gap bring them down to the lower group, and they come back to the pins of U5 (column 37 = 4Y → 4D, column 38 = 3Y → 3D, column 40 = ACC3, column 41 = ACC2)
- P0, P1 and ADDn of the top box go to pins in the lower group of U3 and U4, so they plug into row a of free columns (columns 1, 2 and 12) and come down to the lower group with short wires across the gap
  (`j1 -- j8`, `h2 -- h4`, `j12 -- j14`)
- S2 is in columns 22–24, between U4 and U5. Its lower group is joined to CLR of U5 (lower column 26) by `g24 -- g26`, and its upper group goes from `a22` to the top − rail. R12 (10 kΩ) stands from `j26` to the bottom + rail
- **LEDs**: from column 43, every 3 columns, ACC3, ACC2, ACC1, ACC0 (the left is the higher digit). The ACC lines arrive in the lower group, so the resistor (820 Ω) bridges from the lower group to the upper,
  and the LED plugs into row c with its cathode taken to the top − rail
- DIO5–DIO8 of the AD3 go from the bottom box to row j of the LED columns (`j52`, `j49`, `j46`, `j43`)
- The wires are laid out so that they do not cross. Where the end of another wire sits in a hole between two destinations, the wire is drawn between the rows of holes (`a9 -- a16`, `h5 -- g19` and so on). On the real board, simply join the holes in the table below one wire each
- Wire colors: blue = ACC0–ACC3, orange = sum (S0–S3), green = Y → D, white = P0, green = P1 (from the top box), yellow = P2, pink = ADDn, purple = CLK, brown = CLR

### Wires between breadboards

| Line | Board 1 | Board 2 | Board 3 |
| --- | --- | --- | --- |
| A0–A3 | top box (Fig. 4 of 1-1) | `a4`–`a7` (A0–A3 of U2) | — |
| ENT, LDn, CLR | top box, bottom box | `c41`, `c35`, `b44` | — |
| P0 | bottom box | `c16` (from board 1), `j16` (to board 3) | top box → `a1` → `j8` (B0 of U3) |
| P1 | bottom box | `b38`, `j38` | top box → `a2` → `h4` (B1 of U3) |
| P2 | bottom box | `b28`, `j28` | top box → `a4` (B2 of U3) |
| ADDn | — | `j22` | top box → `a12` → `j14` (A/B of U4) |
| CLK | `c9` (W1 column) | — | top box → `a35` (CLK of U5) |
| +5 V, GND | top box | `+t61`, `-t60` (from board 1), `+b40`, `-b15` (to board 3) | `+t5`, `-t6` |

### Wires of board 3 and their correspondence with the schematic

| Line name | Schematic (Fig. 3) | Board 3 (start → end) |
| --- | --- | --- |
| S0 / S1 | U3 pin 4 / 1 → U4 1A / 2A (pins 2, 5) | `h6` → `h15`, `g3` → `g18` |
| S2 / S3 | U3 pin 13 / 10 → U4 3A / 4A (pins 11, 14) | `c6` → `c19`, `a9` → `a16` |
| ACC0 | U5 1Q (pin 2) → U3 A0 (pin 5), U4 1B (pin 3), R21 | `i7` → `i16`, `h16` → `h27`, `g27` → `h52` |
| ACC1 | U5 2Q (pin 5) → U3 A1 (pin 3), U4 2B (pin 6), R22 | `h5` → `g19`, `i19` → `i30`, `h30` → `h49` |
| ACC2 | U5 3Q (pin 6) → U3 A2 (pin 14), U4 3B (pin 10), R23 | `b5` → `b20`, `c20` → `c41`, `e41` → `f41`, `g41` → `g31`, `i41` → `i46` |
| ACC3 | U5 4Q (pin 9) → U3 A3 (pin 12), U4 4B (pin 13), R24 | `d7` → `d17`, `a17` → `b40`, `e40` → `f40`, `i40` → `i34`, `h40` → `h43` |
| 1Y → 1D / 2Y → 2D | U4 pin 4 / 7 → U5 pin 3 / 4 | `i17` → `h28`, `j20` → `j29` |
| 3Y → 3D | U4 pin 9 → U5 pin 7 | `b21` → `b38`, `e38` → `f38`, `h38` → `h32` |
| 4Y → 4D | U4 pin 12 → U5 pin 8 | `d18` → `d37`, `e37` → `f37`, `j37` → `i33` |
| CLR (ACC) | U5 pin 1, R12, S2 | `g24` → `g26` (R12 is `j26`, S2 is columns 22–24) |

The netlists of the 3 boards from `breadboard-fence check` matched these tables (for example the Y1 row of board 2 is
`U2.Y1, D16.K, D15.K, D12.K` and the ACC2 line of board 3 is `AD.DIO7, U3.A2, U4.3B, U5.3Q, R23.2`).
**The 3 netlists were joined into one by the pin names of the boxes**, the behavior of the 74HC163, 74HC154, diodes, 74HC283, 74HC157 and 74HC273 was applied in Python, and
20 clocks were run. The sequences of the PC and the ACC agreed with the table "Behavior clock by clock" below (not measured on hardware).

### Checking the limits of the breadboard

The voltage is 5 V (12 V or less). The current is at most about 20 mA for board 1 as in 1-1 (in this program the A2 and A3 LEDs stay dark),
at most 3 column pull-ups of board 2 low at once, 0.43 mA × 3 ≈ 1.3 mA, 3.8 mA × 4 ≈ 15 mA with all 4 LEDs of board 3 lit,
and a few µA of IC quiescent current, so **the total for the 3 boards is about 37 mA at most**. That is well below the limits of 200 mA per hole and 500 mA per breadboard.
The frequency is the **1 Hz** clock, well within the 3 MHz limit.

The upper limit of this circuit is set by the time from the rising edge until D of the ACC settles: CLK → Q of U1 (41 ns) + A → Y of U2 (35 ns) +
the time for a column to return high (10 kΩ × 30 pF of breadboard stray capacitance ≈ 0.3 µs) + B → S of U3 (53 ns) + A → Y of U4 (25 ns) + the setup time of U5 (20 ns) ≈ 0.47 µs,
so **the estimated upper limit is about 2 MHz**, almost the same as 1-1 (calculated from datasheet maximums at 25 °C and 4.5 V, not measured).

## Instrument settings

**One Analog Discovery 3 (AD3) is the only instrument.** The power, the clock and the watching of the address are as in 1-1, and the 4 ACC lines are added to Logic.

| Instrument | Setting |
| --- | --- |
| Supplies | set V+ to 5 V and turn on Master Enable (passed from board 1 to boards 2 and 3) |
| Wavegen | W1: **Square**, Frequency **1 Hz**, Amplitude **2.5 V**, Offset **2.5 V** (0–5 V), Symmetry 50 % (as in 1-1) |
| Logic | **DIO0–DIO3 = A0–A3 (PC), DIO4 = CLK** (board 1), **DIO5–DIO8 = ACC0–ACC3** (board 3). Group DIO0–DIO3 into the bus "PC" and DIO5–DIO8 into the bus "ACC", both shown in decimal. Time base **2 s/div** (20 s window), Mode Record, Sample rate 1 kHz. Trigger on **the rising edge of DIO4 (CLK)**. The WaveForms item names have not been checked |
| Connection | AD3 GND to the − rail of board 1 (as in 1-1). The GND of the bottom box of board 3 is the same AD3 GND |

How to start:

1. Turn on Supplies. Leave W1 at 1 Hz
2. **Hold S1 (board 2) and S2 (board 3) down together** and wait for one rising clock edge. All address LEDs and ACC LEDs go dark (PC = 0, ACC = 0)
3. **Before the next rising edge (within 1 second), release S2, then S1.** At the next rising edge the PC becomes 1 and the ACC 3
4. If you release too late and a rising edge passes, an extra 3 is added to the ACC (even while S1 is held, the ADD 3 at address 0 acts on every clock). In that case start again from step 2

t = 0 in Fig. 8 is aligned with the rising edge at which the PC became 0 in step 2.

## Instrument screen

Fig. 8 is the Logic screen that should appear (an ideal shape made by calculation, not measured).
The address (PC) cycles 0 → 1 → 2 → 1 → 2 …, and the ACC increases **at the rising edge after the ADD 2 at address 1 has been executed**.
The cursors are at **X1 = 12.5 s** and **X2 = 14.5 s** (where 15 + 2 = 17 did not fit in 4 bits and returned to 1). CLK is low at both.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/logic/04-cpu-mimic.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 8 PC goes 0 1 2 1 2, ACC +2 per 2 clocks
device: ad3
time: 2s/div
sample: 1kHz
signals:
  CLK: dio4 clock 1Hz
  A: dio0..dio3 counter on CLK rising sequence 0 1 2 1 2 1 2 1 2 1 2 1 2 1 2 1 2 1 2 1
  ACC: dio5..dio8 counter on CLK rising sequence 0 3 5 5 7 7 9 9 11 11 13 13 15 15 1 1 3 3 5 5
buses:
  PC: A3..A0 dec
  ACCbus: ACC3..ACC0 dec
cursors: [12.5s, 14.5s]
trigger: CLK rising at 0s
```

</details>

## Values to check (rough guide)

### Behavior clock by clock

The table below was calculated in Python one clock at a time from the connections of Figs. 2 and 3 (the output of the code below). Not measured on hardware.
**The "PC" and "ACC" of a row are the values shown on the LEDs during that second**, and "next PC" and "next ACC" are taken in at the following rising edge.

| Clock | Time in Fig. 8 | PC | Word read | Instruction | ACC | Adder sum | Next PC | Next ACC |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | 0–1 s | 0 | `73` | ADD 3 | 0 | 3 | 1 | **3** |
| 1 | 1–2 s | 1 | `72` | ADD 2 | 3 | 5 | 2 | **5** |
| 2 | 2–3 s | 2 | `B1` | JUMP 1 | 5 | 6 | **1** | 5 (unchanged) |
| 3 | 3–4 s | 1 | `72` | ADD 2 | 5 | 7 | 2 | **7** |
| 4 | 4–5 s | 2 | `B1` | JUMP 1 | 7 | 8 | **1** | 7 (unchanged) |
| 5 | 5–6 s | 1 | `72` | ADD 2 | 7 | 9 | 2 | **9** |
| 6 | 6–7 s | 2 | `B1` | JUMP 1 | 9 | 10 | **1** | 9 (unchanged) |
| 7 | 7–8 s | 1 | `72` | ADD 2 | 9 | 11 | 2 | **11** |
| 8 | 8–9 s | 2 | `B1` | JUMP 1 | 11 | 12 | **1** | 11 (unchanged) |
| 9 | 9–10 s | 1 | `72` | ADD 2 | 11 | 13 | 2 | **13** |
| 10 | 10–11 s | 2 | `B1` | JUMP 1 | 13 | 14 | **1** | 13 (unchanged) |
| 11 | 11–12 s | 1 | `72` | ADD 2 | 13 | 15 | 2 | **15** |
| 12 | 12–13 s | 2 | `B1` | JUMP 1 | 15 | 0 (carry 1) | **1** | 15 (unchanged) |
| 13 | 13–14 s | 1 | `72` | ADD 2 | 15 | 1 (carry 1) | 2 | **1** |
| 14 | 14–15 s | 2 | `B1` | JUMP 1 | 1 | 2 | **1** | 1 (unchanged) |
| 15 | 15–16 s | 1 | `72` | ADD 2 | 1 | 3 | 2 | **3** |

- Even during JUMP the adder outputs a sum (ACC + 1). The 74HC157 chooses "the present ACC", so the sum does not enter the ACC
- The ACC increases **by 2 once every 2 clocks** and returns to the same sequence after 16 clocks (16 seconds)
- At the rising edge from 13 to 14, 15 + 2 = 17, but only 1 remains in 4 bits. COUT of the 74HC283 becomes 1, but it is not connected, so it is thrown away
- **Cursors** of Fig. 8: X1 (12.5 s) shows PC = 2, ACC = 15; X2 (14.5 s) shows PC = 2, ACC = 1. ΔX (Δ is delta) = 2.000 s
- The sequence of the ACC in Fig. 8 is `0@0 s 3@1 s 5@2 s 7@4 s 9@6 s 11@8 s 13@10 s 15@12 s 1@14 s 3@16 s 5@18 s`, and
  the PC is `0@0 s 1@1 s 2@2 s 1@3 s 2@4 s …` (the readings of `logic-fence check`)
- The address LEDs (board 1) go 0000 → 0001 → 0010 → 0001 → 0010 …; only A0 and A1 move

| Voltage, current, time (calculated) | Value |
| --- | --- |
| Current of one LED | (5 − 1.9) ÷ 820 ≈ 3.8 mA (the forward voltage is an assumption) |
| Total current of the 3 boards | about 37 mA at most |
| From the rising edge until D of the ACC settles | about 0.47 µs (the estimated clock limit is about 2 MHz) |

### Running it to check

The Python below advances the ROM, the PC (with the priorities of the 74HC163), the adder, the 74HC157 and the 74HC273 one clock at a time, connected as in the figures.

```python
rom = [0xFF] * 16
rom[0], rom[1], rom[2] = 0x73, 0x72, 0xB1   # ADD 3, ADD 2, JUMP 1

pc, acc = 0, 0                               # just cleared to 0 with S1 and S2
for clock in range(16):
    word = rom[pc]
    op, p = word >> 4, word & 0b0111         # the operand is 3 bits (P3 and B3 are GND)
    ent, clr, ldn, addn = (op >> 0) & 1, (op >> 1) & 1, (op >> 2) & 1, (op >> 3) & 1
    total = (acc + p) & 0xF                  # 74HC283 (CIN = 0, COUT thrown away)
    next_acc = acc if addn else total        # 74HC157: ADDn = 0 gives the sum, 1 the present ACC
    if not clr:                              # 74HC163: CLR > LOAD > count
        next_pc = 0
    elif not ldn:
        next_pc = p
    elif ent:
        next_pc = (pc + 1) & 0xF
    else:
        next_pc = pc
    print(clock, pc, f"{word:02X}", acc, next_pc, next_acc)
    pc, acc = next_pc, next_acc
```

### Changing the program

Swapping diodes gives a different calculation. Every sequence below was calculated with the same Python (not measured on hardware).

| Change | Words | ACC sequence (clock by clock) |
| --- | --- | --- |
| original | `73 72 B1` | 0 3 5 5 7 7 9 9 11 … (up by 2 every 2 clocks) |
| make address 1 ADD 1 (move the anode of D16 from the P0 column to the P1 column) | `73 71 B1` | 0 3 4 4 5 5 6 6 7 … (up by 1 every 2 clocks) |
| make address 2 JUMP 0 (add one diode between the P0 column and the Y2 row) | `73 72 B0` | 0 3 5 5 8 10 10 13 15 … (up by 5 every 3 clocks) |
| make address 2 HALT (move the anode of D17 from the LDn column to the ENT column) | `73 72 E1` | 0 3 5 5 5 5 … (stops at 5) |

## Parts

The power supply is V+ of the AD3 (5 V). The parts of board 1 are as in the parts table of 1-1 (U1 74HC163, 4 LEDs, four 820 Ω resistors).

**Board 2** (what changes from board 2 of 1-1)

| Symbol | Part | Value, part number | Qty |
| --- | --- | --- | --- |
| U2 | 4 → 16 decoder (DIP-24, 0.3 inch wide) | 74HC154 (same as 1-1) | 1 |
| D11–D18 | small-signal diode | 1N4148 (8 including D5 and D6 of 1-1) | 8 |
| R5–R10 | resistor (1/4 W) | 10 kΩ (same as 1-1) | 6 |
| R11 | resistor (1/4 W) | 10 kΩ (the ADDn column; newly added) | 1 |
| S1 | tactile switch | 6 mm (same as 1-1) | 1 |

**Board 3** (built new)

| Symbol | Part | Value, part number | Qty |
| --- | --- | --- | --- |
| U3 | 4-bit full adder (DIP-16) | 74HC283 | 1 |
| U4 | quad 2 → 1 selector (DIP-16) | 74HC157 | 1 |
| U5 | octal D flip-flop with clear (DIP-20) | 74HC273 | 1 |
| R12 | resistor (1/4 W) | 10 kΩ | 1 |
| R21–R24 | resistor (1/4 W) | 820 Ω | 4 |
| D21–D24 | LED 5 mm | red | 4 |
| S2 | tactile switch | 6 mm | 1 |
| — | breadboard | one full board (3 in all, with the half board of board 1 and the full board of board 2) | 1 |
| — | jumper wires | red, black, assorted colors | as needed |

- The availability of the part numbers has not been checked

## Verification with LTspice

The logic of the CPU-like circuit (counter, ROM, adder, register) is outside the scope of SPICE and rests on the behavior tables in the text and on datasheet values. The arithmetic of the currents and delays was checked with .meas in `sim/04-cpu-mimic.cir` (V<sub>F</sub> of 1.9 V is an assumption, not measured).

<details><summary>Results table</summary>

| Item | Value in the text | Arithmetic | Verdict |
| --- | --- | --- | --- |
| Current of one LED (820 Ω) | about 3.8 mA | 3.78 mA | agrees |
| Total current of the 3 boards | about 37 mA at most | 36.4 mA | agrees |
| From the clock until D of the ACC settles (41 + 35 + 300 + 53 + 25 + 20 ns) | about 0.47 µs | 0.474 µs | agrees |

</details>

## Sources

Original work. The instruction table of 1-1 was extended. The function, pin arrangement and propagation delays of the 74HC163 and 74HC154 are as in the sources of [1-1 (in Japanese)](../../../05-etc/01-cpu/01-cpu-like.md).
The propagation delay of the 74HC283 (An, Bn → Sn at most 53 ns) is from TI's CD74HC283 datasheet (SCHS176E),
the truth table and propagation delay (at most 25 ns) of the 74HC157 from TI's SN74HC157 datasheet (SCLS113F), and
the asynchronous clear and setup time (20 ns) of the 74HC273 from TI's SN74HC273 datasheet (SCLS136F) (all at 25 °C, VCC = 4.5 V).

- [https://www.ti.com/lit/ds/symlink/cd74hc283.pdf](https://www.ti.com/lit/ds/symlink/cd74hc283.pdf)
- [https://www.ti.com/lit/ds/symlink/sn74hc157.pdf](https://www.ti.com/lit/ds/symlink/sn74hc157.pdf)
- [https://www.ti.com/lit/ds/symlink/sn74hc273.pdf](https://www.ti.com/lit/ds/symlink/sn74hc273.pdf)
- That the output of the 74HC154 can glitch very briefly when the address changes (design decision 5) is a caution about decoders in general and was not checked against datasheet figures
- The availability of the part numbers and the item names of WaveForms Logic have not been checked
- The clock limit (about 2 MHz) is an estimate calculated from datasheet values and an assumed stray capacitance (30 pF), not measured
