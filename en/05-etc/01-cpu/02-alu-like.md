---
book: etc
chapter: 1
id: 1-2
title: A 4-bit ALU-like circuit — addition and subtraction (two's complement)
tier: 300
source: 自作
board: BB
ja: f7d1722cdbd37d9b921528a592767c01db625206
---

# 1-2 A 4-bit ALU-like circuit — addition and subtraction (two's complement)

The CPU-like circuit of [1-1 (in Japanese)](../../../05-etc/01-cpu/01-cpu-like.md) had no part that calculates (an ALU, arithmetic logic unit).
This exercise builds that part from a 4-bit adder (74HC283) and XOR gates (74HC86).
One switch **changes between addition and subtraction**. Subtraction becomes addition when you "invert B and add 1" (two's complement),
so one adder is enough.

The inputs are DIP switches that set A (4 bits), B (4 bits) and SUB (0 adds, 1 subtracts).
The answer S (4 bits), the carry C4 and the overflow V go to LEDs.
The adder built here becomes the "add" part of the CPU-like circuit in [1-4](04-cpu-mimic.md).

What we look at is 0 or 1 and the order of the values, so the screen is a logic analyzer screen, not an oscilloscope.

## Overall structure

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/plantuml/02-alu-like.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "SW1\nA0-A3" as SA #FFF8E1
rectangle "SW2\nB0-B3" as SB #FFF8E1
rectangle "SW3\nSUB" as SS #FFF8E1
rectangle "U2 74HC86\nB xor SUB" as U2 #E8F0FE
rectangle "U1 74HC283\n4-bit adder" as U1 #E6F4EA
rectangle "U3 74HC86 x 3\nmakes the overflow" as U3 #E8F0FE
rectangle "4 LEDs (Fig. 3)\nanswer S0-S3" as LS #FDECEA
rectangle "LED (green)\nC4" as LC #FDECEA
rectangle "LED (yellow)\nV" as LV #FDECEA

SA --> U1 : A0-A3
SB --> U2 : B0-B3
SS --> U2 : SUB
SS --> U1 : CIN
U2 --> U1 : BX0-BX3
U1 --> LS : S0-S3
U1 --> LC : C4
SA --> U3 : A3
U2 --> U3 : BX3
U1 --> U3 : S3, C4
U3 --> LV : V
@enduml
```

</details>

1. When SUB = 0, U2 passes B unchanged (BX = B) and CIN of U1 is 0. U1 outputs **A + B**
2. When SUB = 1, U2 inverts all 4 bits of B (BX = B inverted) and CIN of U1 is 1. U1 outputs **A + (B inverted) + 1 = A − B**
3. The 3 XOR gates of U3 compare the carry C3 into the top digit with C4 of U1 and make the overflow V

## Turning subtraction into addition (two's complement)

A 4-bit number has 16 values, 0–15. Reading these 16 values as the numbers −8 to +7 is **two's complement**:
when the top bit (bit 3) is 1, the number is negative.

| 4 bits | Read as unsigned | Read as two's complement |
| --- | --- | --- |
| 0000–0111 | 0–7 | 0 to +7 |
| 1000 | 8 | −8 |
| 1110 | 14 | −2 |
| 1111 | 15 | −1 |

Inverting all 4 bits of B gives 15 − B. Adding 1 gives 16 − B, and
within 4 bits **16 is the same as 0**, so this is the same as −B.
So A − B can be calculated as A + (B inverted) + 1.

- **The inverted B comes from XOR.** With SUB on one input of an XOR, SUB = 0 passes B unchanged and
  SUB = 1 gives B inverted (the XOR truth table of [10-3 of the circuits book](../../01-circuits/10-logic/03-adders.md))
- **The final + 1 is added by connecting SUB to CIN.** CIN of the 74HC283 (the carry input from the digit below) is
  the input that [10-8 of the circuits book](../../01-circuits/10-logic/08-four-bit-adder.md) tied to GND

Example: 5 − 3 is 0101 + 1100 (0011 inverted) + 1 = 1 0010. The lower 4 bits are 0010 = 2, and
the 1 that sticks out appears on C4.

## The carry C4 and the overflow V

An answer that does not fit in 4 bits "sticks out" in two ways.

- **C4 (carry)** is what sticks out when the result is read as an **unsigned number**. In addition it is 1 when the answer exceeds 15.
  In subtraction it is **1 when A ≥ B and 0 when A < B** (1 when there is no borrow). When C4 is 0 in a subtraction,
  the unsigned answer has gone negative
- **V (overflow)** is what sticks out when the result is read as a **two's complement number**. It is 1 when the answer is not within −8 to +7.
  For example, 5 + 3 = 8 is correct as unsigned (C4 = 0), but read as two's complement 1000 is −8.
  In that case V = 1

V is **1 when the carry C3 coming into the top digit and the carry C4 going out of it differ**.
The 74HC283 does not bring C3 out, so the XOR gates of U3 make it again. The sum of the top digit is
S3 = A3 ⊕ BX3 ⊕ C3 (⊕ is XOR), so C3 can be worked back as C3 = A3 ⊕ BX3 ⊕ S3.

| U3 gate | Inputs | Output |
| --- | --- | --- |
| U3A | A3, BX3 | P3 = A3 ⊕ BX3 |
| U3B | P3, S3 | C3 = P3 ⊕ S3 |
| U3C | C3, C4 | **V = C3 ⊕ C4** |

## Design decisions

1. **One 74HC283 as the adder.** No separate subtractor is built. Inverting B with XOR and putting 1 into CIN is all it takes for
   the same adder to subtract. This is the same idea as a CPU's ALU doing addition and subtraction with one adder
2. **B is inverted by a 74HC86 (XOR × 4).** Inverting with a 74HC04 (NOT) needs a separate non-inverting path for addition and
   a selector to switch between them (a 74HC157 or similar). With XOR, one IC lets SUB choose "invert or not"
3. **The overflow V also comes from a 74HC86.** V can also be made as the AND of (A3 ⊕ S3) and (BX3 ⊕ S3), but that needs one more AND IC (74HC08).
   The form C3 ⊕ C4 takes 3 XOR gates, so one 74HC86 (U3) is enough (its fourth gate has its inputs tied to GND)
4. **The inputs are three 4-position DIP switches.** SW1 is A, SW2 is B, and switch 1 of SW3 is SUB. Switches 2–4 of SW3 are not used.
   A switch that is ON (closed) connects to +5 V and gives 1. When it is OFF (open), a 10 kΩ pull-down gives 0
5. **The display is 6 LEDs.** S0–S3 are red, C4 is green and V is yellow. They are driven directly from the 74HC outputs through 820 Ω
6. **One AD3 is the only instrument.** It is both the power supply (V+ 5 V) and the observer of the answer (Logic). There is no clock.
   This is a combinational circuit (it holds no memory), and the answer changes within about 0.2 µs after a switch is flipped

## Schematic

The schematic is split into 3 figures. Fig. 1 is the inputs and the inversion of B, Fig. 2 the adder and the overflow, Fig. 3 the display.
**Terminals with the same name (A0–A3, BX0–BX3, SUB, S0–S3, C4, V) are the same wire across the figures.**

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/02-alu-like-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Input switches and the 74HC86 that inverts B
parts:
  VCC: vcc 2,2 5V
  SA0: switch 2,2 5,2 l=$\mathrm{SW1}_1$
  R1: resistor 5,2 5,3 10k
  G1: ground 5,3
  A0: port 9,2
  VCC: vcc 2,4 5V
  SA1: switch 2,4 5,4 l=$\mathrm{SW1}_2$
  R2: resistor 5,4 5,5 10k
  G2: ground 5,5
  A1: port 9,4
  VCC: vcc 2,6 5V
  SA2: switch 2,6 5,6 l=$\mathrm{SW1}_3$
  R3: resistor 5,6 5,7 10k
  G3: ground 5,7
  A2: port 9,6
  VCC: vcc 2,8 5V
  SA3: switch 2,8 5,8 l=$\mathrm{SW1}_4$
  R4: resistor 5,8 5,9 10k
  G4: ground 5,9
  A3: port 9,8
  VCC: vcc 2,10 5V
  SB0: switch 2,10 5,10 l=$\mathrm{SW2}_1$
  R5: resistor 5,10 5,11 10k
  G5: ground 5,11
  U2A: xor 9,10.2 74HC86
  SUB: port 8,11
  BX0: port 12,10.2
  VCC: vcc 2,12 5V
  SB1: switch 2,12 5,12 l=$\mathrm{SW2}_2$
  R6: resistor 5,12 5,13 10k
  G6: ground 5,13
  U2B: xor 9,12.2 74HC86
  SUB: port 8,13
  BX1: port 12,12.2
  VCC: vcc 2,14 5V
  SB2: switch 2,14 5,14 l=$\mathrm{SW2}_3$
  R7: resistor 5,14 5,15 10k
  G7: ground 5,15
  U2C: xor 9,14.2 74HC86
  SUB: port 8,15
  BX2: port 12,14.2
  VCC: vcc 2,16 5V
  SB3: switch 2,16 5,16 l=$\mathrm{SW2}_4$
  R8: resistor 5,16 5,17 10k
  G8: ground 5,17
  U2D: xor 9,16.2 74HC86
  SUB: port 8,17
  BX3: port 12,16.2
  VCC: vcc 2,18 5V
  SS: switch 2,18 5,18 l=$\mathrm{SW3}_1$
  R9: resistor 5,18 5,19 10k
  G9: ground 5,19
  SUB: port 9,18
wires:
  - 5,2 -- 9,2
  - 5,4 -- 9,4
  - 5,6 -- 9,6
  - 5,8 -- 9,8
  - 5,10 -| U2A.a
  - 8,11 |- U2A.b
  - U2A.out -- 12,10.2
  - 5,12 -| U2B.a
  - 8,13 |- U2B.b
  - U2B.out -- 12,12.2
  - 5,14 -| U2C.a
  - 8,15 |- U2C.b
  - U2C.out -- 12,14.2
  - 5,16 -| U2D.a
  - 8,17 |- U2D.b
  - U2D.out -- 12,16.2
  - 5,18 -- 9,18
style:
  grid: on
  pitch: 1.2
```

</details>

- Each switch of a DIP switch is drawn separately. `SW1₁` is switch 1 of SW1.
  One side of each switch is +5 V, and the wire on the other side is the input, pulled to GND through 10 kΩ (R1–R9). ON gives 1, OFF gives 0
- The 4 lines of B go into one input of the XOR gates of U2 (74HC86). The other input of every gate is SUB.
  The XOR outputs BX0–BX3 equal B when SUB = 0 and B inverted when SUB = 1
- The small numbers beside the gates are the pin numbers of the 74HC86 (U2A is pins 1, 2 → 3; U2D is pins 12, 13 → 11)
- VCC (pin 14) and GND (pin 7) of U2 are not drawn. Connect pin 14 to +5 V and pin 7 to GND (Fig. 4)

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/02-alu-like-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 The 74HC283 adder and the 74HC86 that makes V
parts:
  U1: ic 10,8 CD74HC283
  VCC: vcc 10,4 5V
  GU: ground 10,12
  A0: port 6,6
  BX0: port 4,6.5
  A1: port 6,7
  BX1: port 4,7.5
  A2: port 6,8
  BX2: port 4,8.5
  A3: port 6,9
  BX3: port 4,9.5
  SUB: port 6,10
  S0: port 14,7
  S1: port 16,7.5
  S2: port 14,8
  S3: port 16,8.5
  C4: port 14,9
  A3: port 3,14
  BX3: port 5,16
  U3A: xor 6,14.2 74HC86
  S3: port 8,16
  U3B: xor 9,14.4 74HC86
  C4: port 11,16
  U3C: xor 12,14.6 74HC86
  V: port 15,14.6
wires:
  - U1.VCC |- 10,4
  - U1.GND |- 10,12
  - U1.A0 -| 6,6
  - U1.B0 -| 4,6.5
  - U1.A1 -| 6,7
  - U1.B1 -| 4,7.5
  - U1.A2 -| 6,8
  - U1.B2 -| 4,8.5
  - U1.A3 -| 6,9
  - U1.B3 -| 4,9.5
  - U1.CIN -| 6,10
  - U1.S0 -| 14,7
  - U1.S1 -| 16,7.5
  - U1.S2 -| 14,8
  - U1.S3 -| 16,8.5
  - U1.COUT -| 14,9
  - 3,14 -| U3A.a
  - 5,16 |- U3A.b
  - U3A.out -| U3B.a
  - 8,16 |- U3B.b
  - U3B.out -| U3C.a
  - 11,16 |- U3C.b
  - U3C.out -- 15,14.6
notes:
  - text 7,13.5 small blue: "P3"
  - text 10,13.5 small blue: "C3"
style:
  grid: on
  pitch: 1.2
```

</details>

- U1 (74HC283) is drawn as a **symbol with the pins arranged by function**. `05 A0` inside the box means pin 5 is A0.
  This is not the pin order of the real DIP-16 package, so find the pins by number when you build it
- **Pin names count from 0** (A0–A3, B0–B3, S0–S3, CIN, COUT), the same names as in TI's CD74HC283 datasheet.
  The text of [10-8 of the circuits book](../../01-circuits/10-logic/08-four-bit-adder.md) counts from 1 (A1–A4, Σ1–Σ4, C0, C4; Σ is sigma), so
  the numbers are off by one. This exercise uses the names in the figure and calls the COUT line C4
- On the left, A and BX inputs alternate. SUB goes into CIN. On the right, the outputs are S0–S3 and COUT (= C4)
- The 3 XOR gates of U3 make P3 → C3 → V from left to right. The fourth gate of U3 (pins 12, 13 → 11) is not used;
  connect its input pins 12 and 13 to GND (do not leave a CMOS input open). VCC and GND of U3 are as for U2 (Fig. 4)

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/02-alu-like-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 Showing the answer (6 LEDs)
parts:
  S0: port 2,2
  R10: resistor 3,2 6,2 820
  D1: led 6,2 9,2 red
  GD1: ground 9,2
  S1: port 2,4
  R11: resistor 3,4 6,4 820
  D2: led 6,4 9,4 red
  GD2: ground 9,4
  S2: port 2,6
  R12: resistor 3,6 6,6 820
  D3: led 6,6 9,6 red
  GD3: ground 9,6
  S3: port 2,8
  R13: resistor 3,8 6,8 820
  D4: led 6,8 9,8 red
  GD4: ground 9,8
  C4: port 2,10
  R14: resistor 3,10 6,10 820
  D5: led 6,10 9,10 green
  GD5: ground 9,10
  V: port 2,12
  R15: resistor 3,12 6,12 820
  D6: led 6,12 9,12 yellow
  GD6: ground 9,12
wires:
  - 2,2 -- 3,2
  - 2,4 -- 3,4
  - 2,6 -- 3,6
  - 2,8 -- 3,8
  - 2,10 -- 3,10
  - 2,12 -- 3,12
style:
  grid: on
  pitch: 1.2
```

</details>

- Connect an 820 Ω resistor and an LED to each of S0–S3, C4 and V. 1 lights the LED, 0 leaves it dark. S0 (LSB) is at the top, S3 (MSB) at the bottom
- The LED current for red is (5 − 1.9) ÷ 820 ≈ 3.8 mA (a forward voltage of 1.9 V is an assumption). Green and yellow have a slightly higher forward voltage, giving about 3.5 mA.
  This is within the 74HC output guarantee (H is at least 3.98 V at ±4 mA with VCC = 4.5 V)
- S3 and C4 also drive inputs of U3 besides their LEDs. A 74HC input draws 1 µA or less, so only the LED current matters

## Wiring diagram

**One full breadboard.** From the left: the A and B DIP switches and the resistor network, U2 (inverting B), the SUB DIP switch, U1 (the adder), U3 (the overflow), and the 6 LEDs.
The order of breadboards is half → full, but 3 ICs (22 columns), 3 DIP switches (12 columns) and 6 LEDs (18 columns) do not fit on a half board (30 columns).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/breadboard/02-alu-like.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 The 4-bit ALU-like circuit on a breadboard
board: full
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, DIO6, DIO3, DIO2, DIO1, DIO0, DIO4, DIO5]
  RN1: sip9 @ a5 l=10k-8 cap=left
  SW1: dip-switch4 @ e6
  SW2: dip-switch4 @ e10
  U2: dip14 @ e14 74HC86
  SW3: dip-switch4 @ e21
  R9: resistor a25 -t25 10k cap=right
  U1: dip16 @ e27 74HC283
  U3: dip14 @ e39 74HC86
  R13: resistor e48 g48 820
  D4: led h48(A) h49(K) red i=3.8mA vf=1.9V
  R12: resistor e51 g51 820
  D3: led i51(A) i52(K) red i=3.8mA vf=1.9V
  R11: resistor e54 g54 820
  D2: led h54(A) h55(K) red i=3.8mA vf=1.9V
  R10: resistor e57 g57 820 cap=right
  D1: led h57(A) h58(K) red i=3.8mA vf=1.9V
  R14: resistor e59 g59 820 cap=right
  D5: led i59(A) i60(K) green cap=below:0.5,0 i=3.5mA vf=2.1V
  R15: resistor e61 g61 820 cap=right
  D6: led h61(A) h62(K) yellow cap=below:0.2,0 i=3.5mA vf=2.1V
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - e5 -- f5 black
  - j5 -- -b5 black
  - j6 -- +b6 red
  - j7 -- +b7 red
  - j8 -- +b8 red
  - j9 -- +b9 red
  - j10 -- +b10 red
  - j11 -- +b11 red
  - j12 -- +b12 red
  - j13 -- +b13 red
  - a14 -- +t14 red
  - j20 -- -b20 black
  - j21 -- +b21 red
  - a27 -- +t27 red
  - j34 -- -b34 black
  - b11 -- b1 green
  - c10 -- c2 green
  - d7 -- d3 blue [v-10]
  - d6 -- d4 blue
  - e1 -- f1 green
  - e2 -- f2 green
  - e3 -- f3 blue
  - e4 -- f4 blue
  - j1 -- i17 green [v-10]
  - i2 -- i14 green
  - h3 -- h29 blue
  - g4 -- g31 blue
  - d8 -- c29 blue [v-10]
  - d9 -- d31 blue
  - b12 -- b19 green
  - c13 -- c16 green
  - a15 -- a18 white
  - c18 -- c25 white
  - b21 -- b25 white
  - AD.DIO6 -- a21 orange
  - e25 -- f25 white
  - i25 -- i18 white
  - j18 -- j15 white
  - j25 -- j33 white
  - c17 -- c32 purple [v-10]
  - b20 -- a28 purple [v-10]
  - i16 -- i32 purple [v-10]
  - j19 -- i28 purple [v-10]
  - i27 -- i26 yellow
  - e26 -- f26 yellow
  - +t63 -- +b63 red
  - -t1 -- -b1 black [h-10]
  - a39 -- +t39 red
  - a40 -- -t40 black
  - a41 -- -t41 black
  - j45 -- -b45 black
  - j49 -- -b49 black
  - j52 -- -b52 black
  - j55 -- -b55 black
  - j58 -- -b58 black
  - j60 -- -b60 black
  - j62 -- -b62 black
  - b26 -- b54 yellow
  - c30 -- d51 yellow [v10]
  - a31 -- a38 blue [v10]
  - e38 -- f38 blue
  - i38 -- i39 blue
  - d32 -- d35 purple
  - e35 -- f35 purple
  - g35 -- g40 purple
  - c33 -- c36 yellow
  - e36 -- f36 yellow
  - j36 -- j43 yellow
  - d36 -- d48 yellow
  - a34 -- a37 brown
  - c37 -- c43 brown
  - a43 -- b59 brown [v10]
  - g41 -- g42 gray
  - a44 -- a46 gray
  - e46 -- f46 gray
  - g44 -- g46 gray
  - c45 -- c61 brown [v-10]
  - h30 -- h47 yellow
  - e47 -- f47 yellow
  - c47 -- c57 yellow
  - AD.DIO3 -- a48 orange [v38, h223]
  - AD.DIO2 -- a51 orange [v31, h243]
  - AD.DIO1 -- a54 orange [v24, h263]
  - AD.DIO0 -- a57 orange [v17, h283]
  - AD.DIO4 -- a59 orange [v10, h283]
  - AD.DIO5 -- a61 orange [v3, h283]
```

</details>

- **Power**: V+ of the AD3 (5 V, red) goes to column 1 of the top + rail and GND (black) to column 2 of the top − rail.
  The top and bottom rails are joined + to + (red) at the right end (column 63) and − to − (black) at the left end (column 1).
  **Red is used only for +5 V wires and black only for GND wires.** On a breadboard whose rails are split in the middle, bridge the middle too, with one + wire and one − wire
- **DIP switches**: SW1 (A) goes in columns 6–9, SW2 (B) in columns 10–13 and SW3 (SUB) in columns 21–24, across the gap.
  Switch n connects the upper and lower groups of the n-th column across the gap. **The lower group is +5 V** (a red wire to the bottom + rail) and **the upper group is the input line**
- **Pull-downs**: the resistor network RN1 (10 kΩ × 8 with a common pin, 9 pins) goes in row a, columns 5–13. The common pin (pin 1, column 5)
  is carried to the lower group by a short black wire across the gap and down to the bottom − rail. The other 8 pull columns 6–13 (A0–A3, B0–B3) to GND.
  Only SUB uses a single 10 kΩ resistor R9, from row a of column 25 to the top − rail
- **IC orientation**: all 3 have the notch on the left. U2 (74HC86) is in columns 14–20, U1 (74HC283) in columns 27–34, U3 (74HC86) in columns 39–45.
  VCC (top-left pin) goes up to the top + rail and GND (bottom-right pin) down to the bottom − rail, each with one vertical wire. Pins 12 and 13 of U3 (above columns 40 and 41) also go to the top − rail
- **Hops across the gap**: a wire whose destination pin is on the other side of the gap crosses it with a short wire (`e4 -- f4` and so on) in a column with no IC.
  A0, A1, B0 and B1 cross to the lower group in columns 4–1 to the left of the switches and run right along the rows below the gap. SUB crosses to the lower group in column 25, and S1 to the upper group in column 26.
  Between U1 and U3, BX3 crosses to the lower group in column 35, S3 in column 36 and A3 in column 38 (column 37 is where C4 changes from row a to row c).
  C3 of U3 (pin 6 → pin 9) crosses in column 46 and S0 in column 47
- **Wire routes**: so that wires do not cross, wires running side by side use different rows, and where rows run out they go between rows (a path shifted by half a hole)
- **Wire colors**: blue = A, green = B, white = SUB, purple = BX, yellow = S0–S3, brown = C4 and V, gray = inside U3 (P3, C3), orange = AD3 DIO
- **LEDs**: S3, S2, S1, S0, C4 and V are in columns 48, 51, 54, 57, 59 and 61 (C4 and V are 2 columns apart because columns run short).
  The resistor (820 Ω) crosses the gap and joins the upper group (signal) and the lower group (LED anode).
  The long pin of the LED (anode) is on the resistor side, and a black wire takes the column of the short pin (cathode) down to the bottom − rail. The AD3 DIO lines go into row a of the LED columns.
  The LEDs are in the order S3 S2 S1 S0 from the left, so **the left 4 read as the binary answer**
- **Only one wire goes into each hole.** Where a line branches, the branch comes out of another hole in the same column

### Correspondence with the schematic

| Line name | Schematic | Breadboard |
| --- | --- | --- |
| A0 / A1 / A2 / A3 | SW1₁–SW1₄, R1–R4, U1 A0–A3 (pins 5, 3, 14, 12) | upper half of columns 6–9; on U1, lower column 31 (via column 4), lower column 29 (via column 3), upper column 29, upper column 31 |
| A3 (cont.) | U3A (pin 1) | upper column 31 → column 38 → lower column 39 |
| B0–B3 | SW2₁–SW2₄, R5–R8, U2 pins 1, 4, 9, 12 | upper columns 10–13 → lower column 14 (via column 2), lower column 17 (via column 1), upper column 19, upper column 16 |
| SUB | SW3₁, R9, U2 pins 2, 5, 10, 13, U1 CIN (pin 7) | upper column 21 → column 25 → upper and lower columns 15 and 18, lower column 33 |
| BX0 / BX1 / BX2 / BX3 | U2 pins 3, 6, 8, 11 → U1 B0–B3 (pins 6, 2, 15, 11) | lower 16 → lower 32, lower 19 → lower 28, upper 20 → upper 28, upper 17 → upper 32 |
| BX3 (cont.) | U3A (pin 2) | upper column 32 → column 35 → lower column 40 |
| S0–S3 | U1 pins 4, 1, 13, 10, R10–R13 | lower 30 (up at column 47), lower 27 (up at column 26), upper 30, upper 33 → the LED columns. S3 also goes through column 36 to lower column 43 |
| C4 | U1 COUT (pin 9), U3C (pin 10), R14 | upper column 34 → column 37 → upper column 43, column 59 |
| P3 / C3 | U3 pin 3 → 4, pin 6 → 9 | lower 41 → lower 42, lower 44 → column 46 → upper 44 |
| V | U3 pin 8, R15 | upper column 45 → column 61 |

The netlist from `breadboard-fence check` matched this table (for example the SUB line is
`AD.DIO6, SW3.B1, R9.1, U2.1B, U2.2B, U2.3B, U2.4B, U1.CIN` and the BX3 line is `U2.4Y, U1.B3, U3.1B`).
This netlist and the `circuit-fence check` netlist of the schematic (Figs. 1–3) were read in Python with the behavior of the 74HC86 and 74HC283 applied, and
for all 512 combinations of A, B and SUB, S, C4 and V agreed with the calculation in "Values to check" below (not measured on hardware).

### Checking the limits of the breadboard

The voltage is 5 V (12 V or less). The current is 3.8 mA × 6 ≈ 23 mA with all 6 LEDs lit, 0.5 mA × 9 ≈ 4.5 mA for at most 9 pull-downs
of closed switches, and a few µA of IC quiescent current, so **the total is about 28 mA at most**.
That is well below the limits of 200 mA per hole and 500 mA for the whole breadboard, and within the rough guide for Supplies of the AD3 on USB power
(1 W for both rails, 200 mA at 5 V; how the [README (in Japanese)](../../../README.md) writes it).
The only frequency is how fast you flip a switch by hand. There is no clock.

## Instrument settings

**One Analog Discovery 3 (AD3) is the only instrument**, used both as the power supply (Supplies) and to watch the answer (Logic).
The AD3 DIO is 3.3 V LVCMOS and accepts up to 5 V (input H is 2.0 V or more). It can take the 5 V output of the 74HC as it is.
Seven lines are watched (the 4 answer lines, C4, V and SUB), so they are viewed with Logic, not the 2-channel Scope.
**A and B are not connected to the DIO** (the switch positions show them, and connecting them would add 8 more wires).

| Instrument | Setting |
| --- | --- |
| Supplies | set V+ to 5 V and turn on Master Enable |
| Logic | **DIO0–DIO3 = S0–S3, DIO4 = C4, DIO5 = V, DIO6 = SUB** (the wiring of Fig. 4). Show the bus "S" made of DIO0–DIO3 in two ways, decimal and two's complement (Signed). Time base **1 s/div** (10 s window), Mode Record (for slow signals), Sample rate 1 kHz. The WaveForms item names have not been checked |
| Connection | AD3 GND to the top − rail (the same as the black power wire) |

Procedure: set switch 1 of SW3 (SUB) OFF, SW1 to 0101 (A = 5) and SW2 to 0011 (B = 3), then start Logic.
Every 2 seconds, flip the switches as in the table below.

| Time | A (SW1) | B (SW2) | SUB (switch 1 of SW3) | Calculation |
| --- | --- | --- | --- | --- |
| 0–2 s | 0101 (5) | 0011 (3) | 0 | 5 + 3 |
| 2–4 s | 0101 (5) | 0011 (3) | 1 | 5 − 3 |
| 4–6 s | 0011 (3) | 0101 (5) | 1 | 3 − 5 |
| 6–8 s | 1100 (12 = −4) | 0100 (4) | 0 | −4 + 4 |
| 8–10 s | 1000 (8 = −8) | 0001 (1) | 1 | −8 − 1 |

In the switch order, **switch 4 is the top bit** (switch 4 of SW1 is A3). A hand cannot flip switches exactly every 2 seconds, so
the change points in Fig. 5 are a rough guide. While several switches are being flipped, the answer briefly takes other values (not drawn in Fig. 5).

## Instrument screen

Fig. 5 is the Logic screen the procedure above should show (an ideal shape made by calculation, not measured).
The bus S is shown in two ways, decimal (S) and two's complement (Ssigned). The cursors are at **X1 = 1 s (5 + 3)** and **X2 = 3 s (5 − 3)**.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/logic/02-alu-like.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 5 SUB turns 5+3 into 5-3 (calculated)
device: ad3
time: 1s/div
sample: 1kHz
signals:
  SUB: dio6 edges 0s=0 2s=1 6s=0 8s=1
  S0: dio0 edges 0s=0 8s=1
  S1: dio1 edges 0s=0 2s=1 6s=0 8s=1
  S2: dio2 edges 0s=0 4s=1 6s=0 8s=1
  S3: dio3 edges 0s=1 2s=0 4s=1 6s=0
  C4: dio4 edges 0s=0 2s=1 4s=0 6s=1
  V: dio5 edges 0s=1 2s=0 8s=1
buses:
  S: S3..S0 dec
  Ssigned: S3..S0 sint
cursors: [1s, 3s]
```

</details>

## Values to check (rough guide)

The table below was calculated in Python from the connections of Fig. 2 (for all 512 combinations of A, B and SUB it was checked that
the results agree with the answers of addition and subtraction and with the definitions of C4 and V). Not measured on hardware.

| Time | Calculation | S (binary) | S (unsigned) | S (two's complement) | C4 | V | How to read it |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 0–2 s | 5 + 3 | 1000 | 8 | −8 | 0 | **1** | correct as unsigned. In two's complement +8 does not fit and overflows |
| 2–4 s | 5 − 3 | 0010 | 2 | +2 | **1** | 0 | correct. A ≥ B, so C4 = 1 (no borrow) |
| 4–6 s | 3 − 5 | 1110 | 14 | −2 | 0 | 0 | correct when read as two's complement. A < B, so C4 = 0 |
| 6–8 s | −4 + 4 | 0000 | 0 | 0 | **1** | 0 | as unsigned, 12 + 4 = 16 appears on C4. Correct in two's complement |
| 8–10 s | −8 − 1 | 0111 | 7 | +7 | **1** | **1** | −9 does not fit in −8 to +7 and overflows |

- **Cursors** of Fig. 5: X1 (1 s) shows S = 8 (Ssigned = −8), C4 = 0, V = 1, SUB = 0. X2 (3 s) shows S = 2, C4 = 1, V = 0, SUB = 1.
  **With the same A = 5 and B = 3, flipping SUB alone changes addition into subtraction**
- The sequence of S in Fig. 5 is `8@0 s 2@2 s 14@4 s 0@6 s 7@8 s`, and Ssigned is `-8@0 s 2@2 s -2@4 s 0@6 s 7@8 s` (the readings of `logic-fence check`)
- The LEDs (S3 S2 S1 S0 from the left, green = C4, yellow = V) should show "only the first red lit, green dark, yellow lit" (1000) for 0–2 s
  and "only the third red lit, green lit, yellow dark" (0010) for 2–4 s

Other examples (all calculated):

| A | B | SUB | S | C4 | V | Meaning |
| --- | --- | --- | --- | --- | --- | --- |
| 0111 (7) | 0001 (1) | 0 | 1000 | 0 | 1 | 7 + 1 = 8 overflows in two's complement |
| 1001 (9 = −7) | 1001 (9 = −7) | 0 | 0010 | 1 | 1 | unsigned 18 gives C4; two's complement −14 overflows |
| 0000 (0) | 0000 (0) | 1 | 0000 | 1 | 0 | 0 − 0 = 0. No borrow, so C4 = 1 |

| Voltage, current, time (calculated) | Value |
| --- | --- |
| Current of one LED | red (5 − 1.9) ÷ 820 ≈ 3.8 mA (the forward voltage is an assumption) |
| Total current | about 28 mA at most |
| From flipping SUB until V settles | 74HC86 (20 ns) + 74HC283 CIN → COUT (49 ns) + 74HC86 (20 ns) ≈ 0.09 µs (datasheet maximums, 25 °C, 4.5 V). The path A3 → V through the 3 stages of U3 is also about 0.15 µs, far shorter than the speed of a hand flipping a switch |

## Parts

The power supply is V+ of the AD3 (5 V).

| Symbol | Part | Value, part number | Qty |
| --- | --- | --- | --- |
| U1 | 4-bit full adder (DIP-16) | 74HC283 (CD74HC283E or similar) | 1 |
| U2, U3 | quad 2-input XOR (DIP-14) | 74HC86 (SN74HC86N or similar) | 2 |
| SW1, SW2, SW3 | 4-position DIP switch (DIP-8, 0.3 inch wide) | 2.54 mm pitch. A type where switch n connects pin n and pin 9−n | 3 |
| RN1 | resistor network (SIL 9 pins, with common) | 10 kΩ × 8 (also serves as R1–R8 of Fig. 1) | 1 |
| R9 | resistor (1/4 W) | 10 kΩ | 1 |
| R10–R15 | resistor (1/4 W) | 820 Ω | 6 |
| D1–D4 | LED 5 mm | red | 4 |
| D5 | LED 5 mm | green | 1 |
| D6 | LED 5 mm | yellow | 1 |
| — | breadboard | one full board | 1 |
| — | jumper wires | red, black, assorted colors | as needed |

- The availability of the part numbers has not been checked. The DIP switch and resistor network are the same as in the DIP switch memory of [1-6 (in Japanese)](../../../05-etc/01-cpu/06-dip-switch-memory.md)

## Verification with LTspice

The logic of addition and subtraction (74HC283, 74HC86) is outside the scope of SPICE and rests on the truth tables in the text and on datasheet values. The arithmetic of the currents and delays was checked with .meas in `sim/02-alu-like.cir` (V<sub>F</sub> of 1.9 V is an assumption, not measured).

<details><summary>Results table</summary>

| Item | Value in the text | Arithmetic | Verdict |
| --- | --- | --- | --- |
| Current of one LED (820 Ω) | about 3.8 mA | 3.78 mA | agrees |
| Total current (6 LEDs + 9 pull-downs) | about 28 mA at most | 27.2 mA | agrees |
| SUB → V delay (20 + 49 + 20 ns) | ≈ 0.09 µs | 0.089 µs | agrees |

</details>

## Sources

Original work. The pin arrangement of the 74HC283 (A0–A3, B0–B3, S0–S3, CIN, COUT) and its propagation delays (An, Bn → C4 at most 49 ns, CIN → S3 at most 58 ns,
25 °C, 4.5 V, 50 pF) are from TI's CD74HC283 datasheet (SCHS176E).
The propagation delay of the 74HC86 (at most 20 ns, 25 °C, 4.5 V) and its output guarantee (VOL 0.26 V or less at 4 mA) are from TI's SN74HC86 datasheet (SCLS100F).
The 74HC input threshold (H is 3.15 V or more at VCC = 4.5 V) is the value from the same TI datasheet as in [1-1 (in Japanese)](../../../05-etc/01-cpu/01-cpu-like.md).
The AD3 DIO voltage (3.3 V, tolerating up to 5 V) is from Digilent's Analog Discovery 3 specification.

- [https://www.ti.com/lit/ds/symlink/cd74hc283.pdf](https://www.ti.com/lit/ds/symlink/cd74hc283.pdf)
- [https://www.ti.com/lit/ds/symlink/sn74hc86.pdf](https://www.ti.com/lit/ds/symlink/sn74hc86.pdf)
- Two's complement and overflow (V = C3 ⊕ C4) are ideas generally explained in computer textbooks and are not borrowed from a particular book
- The part numbers and ratings of the DIP switch and resistor network, the availability of the part numbers, and the item names of WaveForms Logic have not been checked
