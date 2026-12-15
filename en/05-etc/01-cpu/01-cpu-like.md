---
book: etc
chapter: 1
id: 1-1
title: A 4-bit CPU-like circuit — counter, memory and instructions
tier: 300
source: 自作
board: BB
ja: 629f6879fd4f838ee1238e9f3c05ac96f19eedb1
---

# 1-1 A 4-bit CPU-like circuit — counter, memory and instructions

A 4-bit counter (74HC163) serves as the **program counter (PC)**, and its address goes to
a small ROM made of diodes (74HC154 + 1N4148). In the 8-bit word the ROM returns,
**the upper 4 bits are the instruction and the lower 4 bits are the operand (the address to jump to)**.
The instruction decides what the PC itself does: count, stop, return to 0, or jump to the operand address.
The address appears on the LEDs. With the program `F F F F F B3` it goes
**0 1 2 3 4 5, then jumps to 3 and goes round and round, 3 4 5 3 4 5 …**.
Follow it by eye on a slow 1 Hz clock.

**It is called "CPU-like" because it has neither an arithmetic unit (ALU) nor a register.**
Only the address moves. The only part built from components is the part of a CPU that decides which address the next instruction is fetched from
(the fetch cycle). The ALU, which calculates with an adder, is covered in [1-2](02-alu-like.md), the register made of flip-flops in
[1-3](03-register.md), and a CPU that adds both of them to the PC and ROM of this exercise and does sums in [1-4](04-cpu-mimic.md).
The instruction table and the address sequence come from a model of the same name that the author made in Logisim-Evolution (March 2023),
replaced here with parts that can be built on a breadboard.

## Overall structure

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/plantuml/01-cpu-like.svg)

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
rectangle "U1 74HC163\nprogram counter (PC)\naddress A0-A3" as PC #E8F0FE
rectangle "U2 74HC154 + diodes\nmemory (ROM)\nword = 4-bit instruction + operand" as ROM #FDECEA
rectangle "4 LEDs (Fig. 3)\naddress display" as LED #E6F4EA

CLK --> PC : CLK
PC --> ROM : A0-A3
PC --> LED : A0-A3
ROM --> PC : ENT, CLR, LDn, P0-P2\n(upper = instruction, lower = operand)
@enduml
```

</details>

1. At the rising clock edge, U1 advances the address (A0..A3)
2. U2 pulls the row for that address low (Y5 for address 5)
3. A column with a diode goes low, and a column without one is pulled high by its 10 kΩ pull-up. This is the **word**
4. The upper 3 lines of the word (ENT, /CLR, /LD) and the lower 3 lines (P0–P2) return to U1 and take effect at **the next rising clock edge**

## Instruction table and decoding table

The instruction codes have the form **"only one line is 0"** (`F` = 1111 sets none to 0).
The 0 bit itself is the control line, so **no gate IC is needed for decoding**.
Connecting the ROM columns (Op0 = ENT, Op1 = /CLR, Op2 = /LD) to the pins of U1 is all it takes to
decode the instruction.

| Instruction | Code (upper 4 bits) | ENT (Op0) | /CLR (Op1) | /LD (Op2) | At the next clock |
| --- | --- | --- | --- | --- | --- |
| NEXT | F = 1111 | 1 | 1 | 1 | the address increases by 1 |
| HALT | E = 1110 | **0** | 1 | 1 | the address stops |
| CLR | D = 1101 | 1 | **0** | 1 | the address becomes 0 |
| JUMP | B = 1011 | 1 | 1 | **0** | the address becomes the operand |

This circuit does not use the top bit of the code (Op3).
Even for a code with two or more 0 bits, U1 does one thing. The table below is the whole decoding table (the truth table of the decoder),
and it is the same whether Op3 is 0 or 1.

| Op2 | Op1 | Op0 | /LD | /CLR | ENT | What happens at the next clock |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 1 | 1 | 1 | 1 | 1 | counts (NEXT, F) |
| 1 | 1 | 0 | 1 | 1 | 0 | stops (HALT, E) |
| 1 | 0 | 1 | 1 | 0 | 1 | goes to 0 (CLR, D) |
| 1 | 0 | 0 | 1 | 0 | 0 | goes to 0 (CLR beats ENT) |
| 0 | 1 | 1 | 0 | 1 | 1 | loads the operand (JUMP, B) |
| 0 | 1 | 0 | 0 | 1 | 0 | loads the operand (LD beats ENT) |
| 0 | 0 | 1 | 0 | 0 | 1 | goes to 0 (CLR beats LD) |
| 0 | 0 | 0 | 0 | 0 | 0 | goes to 0 |

The priority is **/CLR > /LD > ENT > count**. The 74HC163 datasheet says that clear sets the outputs to 0 at the next rising edge
"regardless of the levels of the enable inputs", and that load also takes in the data "regardless of the enable inputs".
It counts only when **both** ENP and ENT are high.
However, **the priority when /CLR and /LD are low at the same time (CLR wins)** is not in the text of the datasheet.
It is an assumption, written as the behavior of a standard 74HC163 (the last 2 rows of the table). The program of this exercise does not use it.

## Program (ROM contents)

| Address | Word | Instruction | Operand | Diodes (at the 0 bits) |
| --- | --- | --- | --- | --- |
| 0–4 | `FF` | NEXT | not used (set to F) | none |
| 5 | `B3` | JUMP 3 | 3 = 0011 | D5 (Op2 = 0), D6 (operand bit 2 = 0) |
| 6–15 | `FF` | NEXT | (these addresses are never reached) | none |

- **A place with a diode is 0 and a place without one is 1** (the pull-up resistor pulls the column high, and the diode passes the low level of the row
  to the column and makes it 0). The word `FF` is the "nothing written" state, and it is NEXT
- `B3` = 1011 0011. The 0 bits are Op2 and bits 2 and 3 of the operand. Bit 3 of the operand is
  **always 0** because pin 6 (D) of U1 is connected to GND, so **2 diodes are enough**, for Op2 and bit 2
- The `F1 F2 F3 F4 F5` of the original model only has 1–5 in the operand, which NEXT does not use. The behavior
  is the same, so F is used here. Putting in 1–5 raises the total to 10 diodes
  (16 with 8 columns that include bit 3 of the operand)
- **To change to a real ROM (an EEPROM, for example), just replace these 2 diodes and
  the 74HC154 with one 8-bit ROM**. Everything around U1 can stay the same

## Design decisions

1. **The counter is a 74HC163 (synchronous clear).** On a 74HC161 the load is synchronous (it takes effect at the rising clock edge), but the
   clear is **asynchronous**: the output goes to 0 the moment CLR goes low. If a ROM word drives CLR, the counter clears itself right after the address
   changes, and that address appears only for an instant (about 0.1 µs). On the 163, CLR takes effect at "the next rising edge" just like JUMP,
   so **all instructions have the same timing**. A 161 also works, but the address of the CLR does not show on the LEDs
2. **The memory is a diode ROM.** The 16 outputs of the 74HC154 (a 4 → 16 decoder; the selected row is the one whose output is low) are
   the rows of 16 words, and the diodes and 10 kΩ pull-ups make the columns. A real ROM needs a programmer.
   A diode ROM is changed by just "unplugging and replugging one pin", and **the program can be read by eye**.
   How to replace the memory with DIP switches or SRAM is in separate exercises, [1-6](06-dip-switch-memory.md) and [1-7](07-sram-memory.md)
3. **The clock is W1 of the Analog Discovery 3 (AD3)**, which outputs a 0–5 V, 1 Hz square wave. No parts are added, and
   the frequency is changed in the W1 settings alone. Without an AD3, the output (pin 3) of the 555 in [10-4 of the circuits book](../../01-circuits/10-logic/04-binary-counter.md) (T ≈ 0.72 s) can be
   connected to CLK (pin 2 of U1)
4. **No gates are used to decode the instruction** (the tables above). This works because the codes have the "only one line is 0" form. For other codes,
   decode with a 74HC00 or 74HC04
5. **The display is 4 LEDs on A0–A3.** A3 (address 8 and above) stays 0 in this program, so its LED stays dark
6. **The circuit is split over 2 breadboards** (see the wiring diagram section)

## Schematic

There are 3 schematics. Fig. 1 is the PC and the clock, Fig. 2 the ROM and the instruction lines, and Fig. 3 the display.
**Terminals with the same name (CLR, P0, P1, P2, ENT, LDn, A0–A3) are the same line across the figures.**
The `n` stands for active low, so LDn means /LD.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/01-cpu-like-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Program counter 74HC163 and clock
parts:
  U1: ic 14,7 74HC163
  P0: port 6,5.5
  P1: port 7,6
  P2: port 8,6.5
  GD: ground 12,7 r90
  VE: vcc 3,7.5 5V
  ENT: port 6,8
  W1: square 4,8.5 4,9.5 l=W1
  GW: ground 4,11.5
  A0: port 20,6
  A1: port 21,6.5
  A2: port 20,7
  A3: port 21,7.5
  VCC: vcc 13.5,3.5 5V
  CLR: port 14,2
  LDn: port 15,3
  G1: ground 14,11
wires:
  - U1.A -| 6,5.5
  - U1.B -| 7,6
  - U1.C -| 8,6.5
  - U1.D -| 12,7
  - U1.ENP -| 3,7.5
  - U1.ENT -| 6,8
  - U1.CLK -| 4,8.5
  - 4,9.5 -- 4,11.5
  - U1.QA -| 20,6
  - U1.QB -| 21,6.5
  - U1.QC -| 20,7
  - U1.QD -| 21,7.5
  - U1.VCC |- 13.5,3.5
  - U1.CLR |- 14,2
  - U1.LOAD |- 15,3
  - U1.GND |- 14,11
notes:
  - text 18,9 small: "RCO (pin 15) is left open"
  - text 5,10 small: "W1 is the AD3 signal generator"
style:
  grid: on
  pitch: 1.2
```

</details>

- U1 (74HC163) is drawn as **a symbol with the pins arranged by function**. The pin number is written beside the name
  (`03 A` means that pin 3 is A). The order differs from the pins of the real DIP-16, so look for the pin number when you build it.
  On the left are the inputs: pins 3–6 are A–D (P0–P3, the preset inputs), pin 7 is ENP, pin 10 is ENT and pin 2 is CLK.
  On the right are the outputs: pins 14–11 are QA–QD (A0–A3 from the lowest digit) and pin 15 is RCO (carry).
  At the top are the power and control pins: pin 16 is VCC, pin 1 is /CLR (synchronous clear) and pin 9 is /LOAD. At the bottom is pin 8 (GND)
- **Pin 7 (ENP) goes to +5 V and pin 6 (D = P3) to GND.** ENP high permits counting, and
  P3 at 0 limits the jump addresses to 0–7. Pin 15 (RCO, the carry output) is not used and is left open
- W1 is the output of the AD3 signal generator and is connected as the clock (CLK, pin 2)
- CLR, P0–P2, ENT and LDn are the instruction lines that come from the ROM and are made in Fig. 2. QA–QD (= A0–A3) go to Fig. 2 (the ROM inputs) and Fig. 3 (the LEDs).
  From here on, the address lines are written A0–A3 and the counter output pins QA–QD

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/01-cpu-like-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Memory (74HC154 + diodes) and instruction lines
parts:
  U2: ic 14,8 74HC154
  A0: port 6,7.5
  A1: port 7,8
  A2: port 6,8.5
  A3: port 7,9
  VCC: vcc 14.5,2.5 5V
  GU: ground 14,14
  D5: diode 24,7 24,5
  D6: diode 28,7 28,5
  VCC: vcc 22,4 5V
  R7: resistor 22,5 22,7 10k
  LDn: port 22,13
  VCC: vcc 26,4 5V
  R10: resistor 26,5 26,7 10k
  P2: port 26,13
  VCC: vcc 30,4 5V
  R5: resistor 30,5 30,7 10k
  ENT: port 30,13
  VCC: vcc 32,4 5V
  R6: resistor 32,5 32,7 10k
  CLR: port 32,13
  S1: button 33,9 33,11
  GR: ground 33,11
  VCC: vcc 34,4 5V
  R8: resistor 34,5 34,7 10k
  P0: port 34,13
  VCC: vcc 36,4 5V
  R9: resistor 36,5 36,7 10k
  P1: port 36,13
wires:
  - U2.A0 -| 6,7.5
  - U2.A1 -| 7,8
  - U2.A2 -| 6,8.5
  - U2.A3 -| 7,9
  - U2.VCC |- 14.5,2.5
  - U2.GND |- 14,14
  - U2.E1 |- 14,14
  - U2.E2 |- 14,14
  - U2.Y5 -| 18,7
  - 18,7 -- 18,2 -- 28,2
  - 24,2 -- 24,5
  - 28,2 -- 28,5
  - 24,7 -- 22,7
  - 28,7 -- 26,7
  - 22,4 -- 22,5
  - 22,7 -- 22,13
  - 26,4 -- 26,5
  - 26,7 -- 26,13
  - 30,4 -- 30,5
  - 30,7 -- 30,13
  - 32,4 -- 32,5
  - 32,7 -- 32,9 -- 32,13
  - 32,9 -- 33,9
  - 34,4 -- 34,5
  - 34,7 -- 34,13
  - 36,4 -- 36,5
  - 36,7 -- 36,13
notes:
  - text 20,1 small: "Only Y5 (pin 6) goes low, at address 5"
  - text 24,11 small blue center: "D5 makes JUMP"
  - text 28,11 small blue center: "D6 sets P2 to 0"
  - text 17,14 small: "E1, E2 (pins 18, 19) to GND, always active"
style:
  grid: on
  pitch: 1.2
```

</details>

- U2 (74HC154) is also drawn as a symbol with the pins arranged by function. On the left are the inputs A0–A3 (pins 23–20),
  on the right the outputs Y0–Y15 (pins 1–11 are Y0–Y10 and pins 13–17 are Y11–Y15), at the bottom GND (pin 12) and
  E1 and E2 (pins 18 and 19, the enables, **always active when connected to GND**), and at the top VCC (pin 24).
  Only the selected row goes low
- **Only Y5 (pin 6) goes low at address 5.** The 2 diodes D5 and D6 are attached to that row. The direction of the diodes is
  cathode (the striped side) to Y5 and anode to the column. When Y5 is low, D5 pulls the /LD column and D6 pulls the P2 column
  down to about 0.6 V (the forward voltage of the diode). The other rows are high, so a diode there is reverse biased and does nothing
- There are 6 columns. All 6 are pulled up to +5 V through 10 kΩ. A column is at 5 V when high and at about 0.65 V when low
  (0.1 V or less for Y5 low + about 0.55 V for the diode), which is far enough from the input thresholds of the 74HC163 (low is 1.35 V or less and
  high is 3.15 V or more at VCC = 4.5 V)
- **S1 (push button) pulls the CLR column down to GND.** CLR is a synchronous clear, so hold S1 down and
  **wait for the next rising clock edge (1 second at most)**, and the address becomes 0
- Y0–Y4 and Y6–Y15 are left open with nothing connected (they are output pins). Input pins such as E1 and E2 must always be tied to a level

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/01-cpu-like-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 Address display (4 LEDs)
parts:
  A0: port 2,2
  R1: resistor 3,2 6,2 820
  D1: led 6,2 9,2 red
  GD1: ground 9,2
  A1: port 2,4
  R2: resistor 3,4 6,4 820
  D2: led 6,4 9,4 red
  GD2: ground 9,4
  A2: port 2,6
  R3: resistor 3,6 6,6 820
  D3: led 6,6 9,6 red
  GD3: ground 9,6
  A3: port 2,8
  R4: resistor 3,8 6,8 820
  D4: led 6,8 9,8 red
  GD4: ground 9,8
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

- An 820 Ω resistor and a red LED are connected to each of A0–A3 (pins 14–11 of U1). **The output guarantee of 74HC goes up to 4 mA**
  (±4 mA in the datasheet). (5 − 1.9 V) ÷ 820 Ω ≈ **3.8 mA**, which is within this range
  (the LED forward voltage of 1.9 V is an assumption). If it is not bright enough, 680 Ω may be used (about 4.6 mA, outside the guarantee but
  far from the absolute maximum of 25 mA)
- 1 is lit and 0 is dark. A0 (LSB) is at the top and A3 (MSB) at the bottom

## Wiring diagram

The circuit is split over 2 breadboards. **Board 1 (half)** holds U1, the clock, the LEDs and the AD3, and **board 2 (full)** holds U2, the diodes,
the pull-ups and S1. 12 jumper wires (10 signals + 2 power) connect the two.
By the number of holes it would fit on one full board, but the 4 lines A0–A3, the 4 lines to the LEDs, the 4 AD3 probe lines and the 6 instruction lines
would overlap and could not be followed. The order of preference for breadboards is half → full → full + half. It does not fit on a half board, and on one full board the figure cannot be read, so
**half + full** is used.
Fig. 4 shows the 2 boards stacked in one figure (board 1 at the top, board 2 at the bottom).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/breadboard/01-cpu-like.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 Two breadboards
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
        pins: [A0, A1, A2, A3, P2, LDn, ENT, CLR, P1, P0, GND, +5V]
      U2: dip24 @ e3 74HC154
      D6: diode b19(A) b25(K)
      D5: diode d22(A) d25(K)
      R10: resistor e19 g19 10k
      R7: resistor e22 g22 10k
      R5: resistor e28 g28 10k
      R6: resistor e31 g31 10k
      S1: button @ e33
      R9: resistor e37 g37 10k
      R8: resistor e41 g41 10k
    wires:
      - UQ.+5V -- +t61 red
      - UQ.GND -- -t60 black
      - +t62 -- +b62 red
      - -t1 -- -b1 black
      - a3 -- +t3 red
      - a8 -- -t8 black
      - a9 -- -t9 black
      - j14 -- -b14 black
      - UQ.A0 -- a4 blue [v6, h-245, v100]
      - UQ.A1 -- a5 blue [v14, h-265, v92]
      - UQ.A2 -- a6 blue [v22, h-285, v84]
      - UQ.A3 -- a7 blue [v30, h-305, v76]
      - UQ.P2 -- a19 white [v38, h-85, v68]
      - UQ.LDn -- a22 purple [v46, h-65, v60]
      - UQ.ENT -- a28 purple
      - UQ.CLR -- a31 white
      - UQ.P1 -- a37 white
      - UQ.P0 -- a41 white
      - i8 -- i25 orange
      - e25 -- g25 orange
      - j19 -- +b19 red
      - j22 -- +b22 red
      - j28 -- +b28 red
      - j31 -- +b31 red
      - j37 -- +b37 red
      - j41 -- +b41 red
      - j33 -- -b33 black
      - c31 -- c33 gray
```

</details>

- Power (V+ of the AD3, 5 V) enters the top + rail of board 1 (column 1) from the AD3 at the upper left, and GND enters the top − rail (column 2).
  The + rail and − rail of board 1 are passed on to board 2 from the right end (columns 28–29). **Red is used only for +5 V wires and black only for GND wires.**
  On a breadboard whose rails are broken in the middle, bridge the middle with one jumper each for + and −
- U1 (74HC163) is in columns 10–17 of board 1 with the notch on the left. Pin 16 (above column 10) is at the upper left and pin 1 (below column 10) at the lower left.
  Pin 16 goes to the + rail, pins 8 and 6 to the − rail, and pin 7 to the + rail (`j15`, `j16`, `j17`)
- W1 of the AD3 (yellow) goes into a hole above column 9 and is passed to **pin 2 (CLK, below column 11)** by a wire across the gap (column 9) and a wire below it (row h).
  DIO0–DIO3 (orange) go to the columns of A0–A3 (above columns 12–15), and **DIO4 (orange) goes above the same column 9 as W1 (`b9`)** (the same line as CLK)
- The LEDs of A0–A3 are to the right of U1, in the order A3, A2, A1, A0 from the left (R4, R3, R2, R1 are in columns 18, 21, 24, 27; read from the left it is a binary number).
  The green wires go from the output columns of U1 (columns 12–15) to the LED columns, and the resistors (820 Ω) cross the gap to the LEDs below (row `h`). The LED pins are in neighboring columns:
  the long pin (anode) is on the resistor side, and a black wire drops from the column of the short pin (cathode) to the bottom − rail
- **Wires to board 2**: connect A0–A3, ENT, LDn, +5 V and GND of the top box of board 1, and CLR and P0–P2 of the bottom box, one by one to the
  same names in "From board 1" on board 2 (blue = address, purple = ENT and LDn, white = CLR and P0–P2)
- U2 on board 2 (74HC154, 24 pins) is in columns 3–14. **Choose the 0.3 inch wide type** (see the parts section below). Pin 24 (above column 3) and
  pin 12 (below column 14) are the power pins, and pins 19 and 18 (above columns 8 and 9) go to the − rail. A0–A3 go in above columns 4–7
- **Y5 is pin 6 (below column 8).** An orange wire (row i) takes it to below column 25, and a short orange wire across the gap raises it to above column 25.
  The holes above column 25 are "row Y5", and the cathodes of D5 and D6 go in there. For D5 (anode above column 22) and
  D6 (anode above column 19), **point the cathode (the striped side) toward column 25**
- The column resistors (10 kΩ) go from an upper hole across the gap to a lower hole, and a red wire goes from the lower hole to the + rail. Column 19 = P2,
  column 22 = LDn, column 28 = ENT, column 31 = CLR, column 37 = P1, column 41 = P0. S1 is in columns 33–35; a gray wire connects it to the upper side of CLR (column 31),
  and its lower pin drops to the − rail
- **Only one wire or pin goes into each hole.** Where a line branches, it leaves from another hole of the same column

### Correspondence with the schematics

| Line name | Schematic | Board 1 | Board 2 |
| --- | --- | --- | --- |
| A0 | U1 QA (pin 14) → U2 A0 (pin 23), R1 | above column 12 (U1 pin 14), DIO0, R1 is column 27 | above column 4 (U2 pin 23) |
| A1 | U1 QB (pin 13) → U2 A1 (pin 22), R2 | above column 13 (pin 13), DIO1, R2 is column 24 | above column 5 (pin 22) |
| A2 | U1 QC (pin 12) → U2 A2 (pin 21), R3 | above column 14 (pin 12), DIO2, R3 is column 21 | above column 6 (pin 21) |
| A3 | U1 QD (pin 11) → U2 A3 (pin 20), R4 | above column 15 (pin 11), DIO3, R4 is column 18 | above column 7 (pin 20) |
| CLK | W1 → U1 CLK (pin 2) | below column 11 (pin 2) | — |
| CLR | U1 CLR (pin 1), R6, S1 | below column 10 (pin 1) | column 31 (R6), column 33 (S1) |
| P0 / P1 / P2 | U1 A / B / C (pins 3 / 4 / 5), R8 / R9 / R10 | below columns 12 / 13 / 14 | columns 41 / 37 / 19 (P2 also has D6) |
| ENT | U1 ENT (pin 10), R5 | above column 16 (pin 10) | column 28 (R5) |
| LDn | U1 LOAD (pin 9), R7, D5 | above column 17 (pin 9) | column 22 (R7, anode of D5) |
| Y5 | U2 Y5 (pin 6), cathodes of D5 and D6 | — | below column 8 (pin 6) → column 25 |

The netlist from `breadboard-fence check` was as in this table (for example A0 of board 1 is
`AD.DIO0, UP.A0, U1.QA, R1.1` and Y5 of board 2 is `U2.Y5, D6.K, D5.K`; the parts are drawn with part numbers that have named pins, so the names appear). It also agrees with the netlists
of the schematics, Figs. 1–3. On the breadboard, one line of the schematic (A0, for example) becomes several holes — "the output column of U1, the column to the LED,
the AD3 probe, the wire to board 2" — gathered in different holes of the same column (group of 5 holes).

### Checking the limits of the breadboard

The voltage is 5 V (12 V or less). The current is 3.8 mA × 4 ≈ 15 mA even with all 4 LEDs lit,
0.43 mA × 6 ≈ 3 mA for at most 6 column pull-ups, and a few µA of IC quiescent current (at most 8 µA for the 74HC163, 25 °C), so
**the total is about 20 mA at most** (well below the limits of 200 mA per hole and 500 mA for the whole breadboard). The frequency is **1 Hz**,
well within the limit of 3 MHz or less. The upper limit of this circuit is set by the time for a ROM column to return high
(10 kΩ pull-up × 30 pF of breadboard stray capacitance ≈ 0.3 µs):
41 ns (CLK → Q of U1) + 35 ns (A → Y of U2) + 300 ns + 34 ns (input setup time of U1) ≈ 0.41 µs,
so **the estimated upper limit is about 2 MHz** (not measured; calculated from datasheet maximums).

## Instrument settings

**One Analog Discovery 3 (AD3) is the only instrument.** It does 3 jobs: the power (Supplies), the clock (Wavegen) and the watching of the address (Logic).
The AD3 DIO pins are 3.3 V LVCMOS and **accept up to 5 V** (an input high is 2.0 V or more), so
they can take the 5 V outputs of 74HC directly. The Scope of the AD3 has 2 channels (analog) and cannot show the 5 lines in total, 4 address lines and the clock,
so **Logic (the logic analyzer, 16 DIO lines)** is used.

| Instrument | Setting |
| --- | --- |
| Supplies | set V+ to 5 V and turn on Master Enable (the + rails of boards 1 and 2) |
| Wavegen | W1: **Square**, Frequency **1 Hz**, Amplitude **2.5 V**, Offset **2.5 V** (0–5 V), Symmetry 50 % |
| Logic | **DIO0–DIO3 = A0–A3, DIO4 = CLK** (wired as in Fig. 4). Group DIO0–DIO3 into the bus "Address" and show it in hexadecimal, and it can be read as numbers, 0 1 2 3 4 5 3 …. Time base **1 s/div** (10 s window), Mode Screen or Record (for slow signals), Sample rate 1 kHz or more. Trigger on **the rising edge of DIO4 (CLK)**. The WaveForms item names have not been checked (choose as the description of your model says) |
| Connection | AD3 GND to the − rail of board 1. DIO3 stays at 0 and does not move |

How to start: turn on Supplies → press S1 → **wait for one rising edge of the W1 clock**, and all LEDs go dark (address 0)
→ release S1. From the next rising edge the LEDs go 0001 → 0010 → 0011 ….

## Instrument screen

Fig. 5 is the screen that should appear, with **the clock (CLK), the 4 address lines (A0–A3) and the bus Address that groups them (hexadecimal)**.
t = 0 is the rising edge at which the address becomes 0 while S1 is held down, and the address changes at every rising edge of CLK (every 1 s).
The cursors avoid the transitions and are placed at **X1 = 5.25 s and X2 = 6.25 s** (CLK is high at both, and the address is not in the middle of a change).
A3 stays 0.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/logic/01-cpu-like.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 5 Address goes 0 1 2 3 4 5 3 4 5 3
device: ad3
time: 1s/div
sample: 1kHz
signals:
  CLK: dio4 clock 1Hz
  A:   dio0..dio3 counter on CLK rising sequence 0 1 2 3 4 5 3 4 5 3
buses:
  Address: A3..A0 hex
cursors: [5.25s, 6.25s]
trigger: CLK rising at 0s
```

</details>

To see the signals as analog voltages, use the Scope of the AD3. Connect 1+ to the CLK line (the same column as W1) and 2+ to pin 9 of U1 (/LD), and
plug 1− and 2− into the − rail (GND) of board 1. Put 1+ in place of the DIO4 wire, and add one wire for 2+. The Scope cannot be used at the same time as Logic.
Fig. 6 is a 10 s screen with t = 0 at the left edge (a rising edge of CLK). **/LD drops low (0 V) only during the 1 second of address 5 (5–6 s, and 8–9 s the second time round)**.
At the rising edge that follows, the PC loads 3.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/scope/01-cpu-like.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 6 /LD (CH2) low at address 5, CLK (CH1) 1 Hz
time: 1s/div
trigger: ch1 rising 2.5V at -5div
ch1: {wave: square 1Hz 2.5V offset 2.5V, range: 2V/div, position: 1div}
ch2: {wave: "= 5V - 5V * (step(t - 5s) - step(t - 6s) + step(t - 8s) - step(t - 9s))", range: 2V/div, position: -3div}
cursors: [5.25s, 6.25s]
measure: [vmax, vmin]
```

</details>

## Values to check

With the **1 Hz clock**, the address moves every second in the order below. t = 0 is the rising edge at which the address becomes 0. The LEDs are a binary number in the order A3 A2 A1 A0.

| Clock count | Time in Fig. 5 | Address | A2 A1 A0 (LED) | Word read | At the next clock |
| --- | --- | --- | --- | --- | --- |
| 0 | 0–1 s | 0 | 0 0 0 | `FF` | +1 |
| 1 | 1–2 s | 1 | 0 0 1 | `FF` | +1 |
| 2 | 2–3 s | 2 | 0 1 0 | `FF` | +1 |
| 3 | 3–4 s | 3 | 0 1 1 | `FF` | +1 |
| 4 | 4–5 s | 4 | 1 0 0 | `FF` | +1 |
| 5 | 5–6 s | 5 | 1 0 1 | `B3` (JUMP 3) | **loads 3** |
| 6 | 6–7 s | **3** | 0 1 1 | `FF` | +1 |
| 7 | 7–8 s | 4 | 1 0 0 | `FF` | +1 |
| 8 | 8–9 s | 5 | 1 0 1 | `B3` | loads 3 |
| 9 | 9–10 s | 3 | 0 1 1 | `FF` | +1 |

- The address goes **0 1 2 3 4 5 3 4 5 3 …**. The loop (3 → 4 → 5 → 3) takes **3 clocks = 3 seconds** per round
- **Cursors** of Fig. 5: X1 = 5.25 s shows Address = `0x5` (101: A2 = 1, A1 = 0, A0 = 1), and
  X2 = 6.25 s shows Address = `0x3` (011: A2 = 0, A1 = 1, A0 = 1). ΔX (Δ is delta) = 1.000 s (1/ΔX = 1 Hz = the clock frequency).
  **Because of the JUMP, 5 is followed by 3, not 6.** CLK is high (1) at both cursors, and neither is on a transition
- The sequence of Address in Fig. 5 is `0x0@0 s 0x1@1 s 0x2@2 s 0x3@3 s 0x4@4 s 0x5@5 s 0x3@6 s 0x4@7 s 0x5@8 s 0x3@9 s`.
  A0, A1 and A2 have 7, 5 and 4 transitions, and A3 has 0 (the readings of `logic-fence check`). On hardware a 74HC high is about 4.9 V and a low about 0 V, but
  Logic reads them as 0 / 1
- During address 5 (`B3`), /LD (pin 9 of U1) is low. With DIO5 on pin 9, a line appears that is low only during the 1 second of address 5
- While S1 is held down, the address becomes 0 at the next rising clock edge (wait 1 second at most)

| Voltage, current (calculated) | Value |
| --- | --- |
| Column high / low (10 kΩ pull-up) | 5 V / about 0.65 V |
| Current of one LED | (5 − 1.9) ÷ 820 ≈ 3.8 mA (7.6 mA for the 2 lit at address 5) |
| Current of the 2 columns at address 5 | (5 − 0.65) ÷ 10 kΩ ≈ 0.43 mA × 2 |
| Total | about 20 mA at most |

### Rewriting one instruction

Replugging one pin of one diode rewrites the word at address 5. **Leave the P2 diode (D6) as it is.**
After the change, return to 0 with S1 and watch.

| Change | Anode of D5 (row d of board 2) | Word | Address sequence |
| --- | --- | --- | --- |
| original (JUMP) | column 22 (LDn) | `B3` | 0 1 2 3 4 5 3 4 5 3 … |
| **HALT** | moved to column 28 (ENT) | `E3` (1110 0011) | 0 1 2 3 4 5 and **stops** (the LEDs stay at 0101; S1 restarts it) |
| **CLR** | moved to column 31 (CLR) | `D3` (1101 0011) | 0 1 2 3 4 5 0 1 2 3 4 5 … (6 seconds per round) |

- With HALT, ENT (Op0) of the word at address 5 goes low, so ENT of U1 is low and it stops counting. It stays at address 5 and
  keeps reading the same word, so nothing moves
- With CLR, /CLR (Op1) of the word at address 5 goes low, and U1 becomes 0 at the next rising edge (synchronous clear).
  Address 5 also shows on the LEDs for 1 second. **With a 74HC161 instead**, the clear is asynchronous, so address 5 appears only for about 0.1 µs and
  the LEDs seem to repeat a cycle of 5, 0 1 2 3 4 0 1 2 3 4
- To change the jump address of JUMP, set operand bits to 0 (add diodes to the P0 and P1 columns).
  For example, for `B2` (jump to 2 = 0010), add a diode to the P0 column to make bit 0 a 0

## Other ways to make the memory

Builds that keep the counter, the LEDs and the clock (board 1, Figs. 1, 3 and 4) and replace only the diode ROM are in separate exercises.
[1-6](06-dip-switch-memory.md) rewrites the word at address 5 with 4-position DIP switches, and [1-7](07-sram-memory.md) writes words by hand into all 16 addresses with an SRAM (AS6C62256) and a 74HC245.

## Parts

The power supply is V+ of the AD3 (5 V).

| Symbol | Part | Value, part number | Qty |
| --- | --- | --- | --- |
| U1 | 4-bit synchronous counter (synchronous clear, DIP-16) | 74HC163 | 1 |
| U2 | 4 → 16 decoder (DIP-24, **0.3 inch wide**) | 74HC154 (CD74HC154EN or similar. The `E` type is 0.6 inch wide and does not fit on the breadboard) | 1 |
| D5, D6 | small-signal diode | 1N4148 | 2 |
| D1–D4 | LED 5 mm | red | 4 |
| R1–R4 | resistor (1/4 W) | 820 Ω | 4 |
| R5–R10 | resistor (1/4 W) | 10 kΩ | 6 |
| S1 | tactile switch | 6 mm | 1 |
| — | breadboard | one half board, one full board | 2 |
| — | jumper wires | red, black, assorted colors | as needed |

- For the 74HC163 and 74HC154, check which part numbers you can get in DIP before choosing (the availability has not been checked).
  The 74HC154 has 24 pins; of TI's CD74HC154, `E` is 0.6 inch wide and `EN` is 0.3 inch wide
- To make the clock with a 555 instead of the AD3, add the 555 of [10-4 of the circuits book](../../01-circuits/10-logic/04-binary-counter.md) (10 kΩ, 47 kΩ, 10 µF)

## Verification with LTspice

The logic of the counter (74HC163) and the ROM (74HC154 + diodes) is outside the scope of SPICE and rests on the truth tables in the text and on datasheet values. Only the analog values were checked with `sim/01-cpu-like.cir` (the LED is a model with an assumed V<sub>F</sub> of 1.9 V, and the 74HC outputs were taken as 5 V; not measured).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Current of one LED (820 Ω) | about 3.8 mA | 3.78 mA (V<sub>F</sub> 1.90 V) | agrees |
| With 680 Ω instead | about 4.6 mA | 4.55 mA | agrees |
| Low level of a column (0.1 V of Y5 + diode) | about 0.65 V | 0.647 V | agrees |
| Column current (when low) | about 0.43 mA | 0.435 mA | agrees |
| Time for a column to return from 0.65 V to high (3.15 V) (10 kΩ × 30 pF) | about 0.3 µs (τ (tau)) | 0.26 µs | agrees (the text adds τ as it is, a conservative value, and the estimated upper limit of about 2 MHz does not change) |
| Total current | about 20 mA at most | 15.1 mA for 4 LEDs + 2.6 mA for 6 columns + quiescent current ≈ 18 mA | agrees |

</details>

## Sources

Original work. The pin arrangement of the 74HC163, the behavior of its synchronous clear and load, its input thresholds, quiescent current, output guarantee (±4 mA),
input setup time (34 ns; 32 ns for CLR) and propagation delay (CLK → Q at most 41 ns) are from TI's [SN74HC163 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc163.pdf) (SCLS298D).
The pin arrangement and truth table of the 74HC154, its propagation delay, output guarantee (VOH 3.98 V or more and VOL 0.26 V or less at 4 mA), absolute maximum (output ±25 mA) and
the 0.6 / 0.3 inch wide types are from TI's [CD74HC154 datasheet](https://www.ti.com/lit/ds/symlink/cd74hc154.pdf) (SCHS152D).
The AD3 DIO voltage (3.3 V, tolerating up to 5 V, high is 2.0 V or more) and the output range of its signal generator are from Digilent's
[Analog Discovery 3 specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
