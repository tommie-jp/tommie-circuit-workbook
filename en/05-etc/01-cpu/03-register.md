---
book: etc
chapter: 1
id: 1-3
title: A register — storing 4 bits in D flip-flops
tier: 300
source: 自作
board: BB
ja: eb416026bd320d167ff252b48b0494cd9d1a2357
---

# 1-3 A register — storing 4 bits in D flip-flops

The ALU of [1-2](02-alu-like.md) changes its answer as soon as a switch is flipped. There is no place to keep the answer.
A CPU keeps values in the middle of a calculation in **registers**. A register is as many D flip-flops
([10-5 of the circuits book](../../01-circuits/10-logic/05-d-flip-flop.md)) as there are bits, side by side.
At the instant of a rising clock edge it takes in the value of D and keeps outputting it on Q until the next rising edge.

This exercise builds a 4-bit register from a 74HC273. But the 74HC273 takes in D **on every rising edge, always**.
To "keep what it holds", you have to make the **write enable (LOAD)** yourself.
Here a 74HC157 (2 → 1 selector) chooses between "the new value" and "the present value" and feeds it back to D.
This register becomes the ACC (accumulator) of the CPU-like circuit in [1-4](04-cpu-mimic.md).

What we look at is 0 or 1 and the order of the values, so the screen is a logic analyzer screen, not an oscilloscope.

## Overall structure

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/plantuml/03-register.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "SW1\nIN0-IN3" as IN #FFF8E1
rectangle "SW2 switch 1\nLOAD" as LD #FFF8E1
rectangle "AD3 W1\n1 Hz" as CK #FFF8E1
rectangle "S1\npress to clear to 0" as CLR #FFF8E1
rectangle "U2 74HC157\n2 -> 1 selector\nselect = LOAD" as U2 #E8F0FE
rectangle "U1 74HC273\n4-bit register" as U1 #E6F4EA
rectangle "4 LEDs (Fig. 3)\nQ0-Q3" as LED #FDECEA

IN --> U2 : B (IN0-IN3)
LD --> U2 : select
U2 --> U1 : Y → D
U1 --> U2 : A (Q0-Q3, present value)
CK --> U1 : CLK
CLR --> U1 : CLR
U1 --> LED : Q0-Q3
@enduml
```

</details>

1. When LOAD = 1, U2 selects B (the IN from the switches). At the next rising clock edge U1 takes in IN
2. When LOAD = 0, U2 selects A (the Q of U1, the present value). At the rising edge U1 **takes in its present value again**, so the value does not change
3. Pressing S1 pulls CLR of U1 low, and Q goes to 0 without waiting for the clock (asynchronous clear)

| LOAD | U2 selects | Q after the rising edge |
| --- | --- | --- |
| 0 | A = Q | unchanged |
| 1 | B = IN | IN (the switch value) |

## Choosing the D flip-flop IC

The 74HC ICs with 4 or more D flip-flops in one package are chosen from the 3 in the table of pin names.

| Part number | Bits | Clear | Outputs | Package | Write enable |
| --- | --- | --- | --- | --- | --- |
| 74HC175 | 4 | yes (CLR, asynchronous) | Q and /Q (inverted) | DIP-16 | none |
| 74HC273 | 8 | yes (CLR, asynchronous) | Q | DIP-20 | none |
| 74HC574 | 8 | none | Q (3-state; OE high disconnects) | DIP-20 | none |

**The 74HC273 was chosen**, for 3 reasons.

1. **It has a clear.** The ACC of 1-4 should be set to 0 before running. The 74HC574 has no clear, and writing 0 takes the extra work of
   setting 0 on the switches and doing a LOAD
2. **Its only outputs are Q.** The 74HC175 brings out both Q and /Q for every bit, which are easy to mix up. The 74HC273 has just two pins per bit, D and Q
3. **It has 8 bits.** Only 4 bits are used, but the other 4 can widen the ACC of 1-4 to 8 bits or store a carry.
   The unused 5D–8D are connected to GND (do not leave a CMOS input open)

The 74HC175 gives the same circuit. It fits 4 bits exactly and has fewer pins (DIP-16). The pin correspondence for swapping is below; /Q (pins 3, 6, 11, 14) is not used.

| Function | 74HC273 | 74HC175 |
| --- | --- | --- |
| CLR | pin 1 | pin 1 |
| CLK | pin 11 | pin 9 |
| D0–D3 | pins 3, 4, 7, 8 | pins 4, 5, 12, 13 |
| Q0–Q3 | pins 2, 5, 6, 9 | pins 2, 7, 10, 15 |
| VCC / GND | pin 20 / 10 | pin 16 / 8 |

## Making the write enable

None of the 3 ICs has a write enable. They take in D on every rising edge. There are two ways to make one.

| Method | Circuit | Good points | Problems |
| --- | --- | --- | --- |
| **Feed back to D (this exercise)** | a 74HC157 chooses "IN" or "Q" to put into D | the clock is untouched. Every flip-flop acts at the same instant (synchronous) | one more IC |
| Stop the clock | pass CLK through a gate with LOAD (a 74HC08 or similar) | one gate of a 74HC08 is enough | the gate delay shifts the clock. If LOAD changes while the clock is high, an extra rising edge appears |

**Leaving the clock alone and feeding back to D** is the standard practice of synchronous circuits. In 1-4 the PC (74HC163) and the ACC run on the same clock,
so with the stop-the-clock method only the ACC would act slightly late. This exercise uses the feed-back-to-D method.
There are ICs with a write enable built in (74HC377, 74HC173 and others), but they are not used here, so that the inside of the enable can be seen.

## Schematic

The schematic is split into 3 figures. Fig. 1 is the inputs, Fig. 2 the selector and the register, Fig. 3 the display.
**Terminals with the same name (IN0–IN3, LOAD, Q0–Q3, CLK) are the same wire across the figures.**

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/03-register-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Input switches (values IN0 to IN3 and LOAD)
parts:
  VCC: vcc 2,2 5V
  SI0: switch 2,2 5,2 l=$\mathrm{SW1}_1$
  R1: resistor 5,2 5,3 10k
  G1: ground 5,3
  IN0: port 9,2
  VCC: vcc 2,4 5V
  SI1: switch 2,4 5,4 l=$\mathrm{SW1}_2$
  R2: resistor 5,4 5,5 10k
  G2: ground 5,5
  IN1: port 9,4
  VCC: vcc 2,6 5V
  SI2: switch 2,6 5,6 l=$\mathrm{SW1}_3$
  R3: resistor 5,6 5,7 10k
  G3: ground 5,7
  IN2: port 9,6
  VCC: vcc 2,8 5V
  SI3: switch 2,8 5,8 l=$\mathrm{SW1}_4$
  R4: resistor 5,8 5,9 10k
  G4: ground 5,9
  IN3: port 9,8
  VCC: vcc 2,10 5V
  SL: switch 2,10 5,10 l=$\mathrm{SW2}_1$
  R5: resistor 5,10 5,11 10k
  G5: ground 5,11
  LOAD: port 9,10
wires:
  - 5,2 -- 9,2
  - 5,4 -- 9,4
  - 5,6 -- 9,6
  - 5,8 -- 9,8
  - 5,10 -- 9,10
style:
  grid: on
  pitch: 1.2
```

</details>

- Each switch of a DIP switch is drawn separately. Switches 1–4 of SW1 are IN0–IN3, and switch 1 of SW2 is LOAD.
  ON gives 1 (+5 V), OFF gives 0 (10 kΩ to GND). Switches 2–4 of SW2 are not used

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/03-register-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 74HC157 picks new or present value, 74HC273 stores it
parts:
  U2: ic 12,8 74HC157
  VCC: vcc 12,4 5V
  GU2: ground 12,13
  LOAD: port 8,6
  Q0: port 7,6.5
  IN0: port 8,7
  Q1: port 7,7.5
  IN1: port 8,8
  Q2: port 7,8.5
  IN2: port 8,9
  Q3: port 7,9.5
  IN3: port 8,10
  U1: ic 22,9.5 74HC273
  VCC: vcc 22,5 5V
  GU1: ground 22,13
  GD5: ground 18,9.5 r90
  GD6: ground 18,10 r90
  GD7: ground 18,10.5 r90
  GD8: ground 18,11 r90
  CLK: port 18,11.5
  VCC: vcc 26,4 5V
  R6: resistor 26,4 26,6 10k
  S1: button 26,6 29,6
  GS: ground 29,6
  Q0: port 26,8
  Q1: port 28,8.5
  Q2: port 26,9
  Q3: port 28,9.5
wires:
  - U2.VCC |- 12,4
  - U2.GND |- 12,13
  - U2.G |- 12,13
  - U2.A/B -| 8,6
  - U2.1A -| 7,6.5
  - U2.1B -| 8,7
  - U2.2A -| 7,7.5
  - U2.2B -| 8,8
  - U2.3A -| 7,8.5
  - U2.3B -| 8,9
  - U2.4A -| 7,9.5
  - U2.4B -| 8,10
  - U2.1Y -- U1.1D
  - U2.2Y -- U1.2D
  - U2.3Y -- U1.3D
  - U2.4Y -- U1.4D
  - U1.5D -| 18,9.5
  - U1.6D -| 18,10
  - U1.7D -| 18,10.5
  - U1.8D -| 18,11
  - U1.CLK -| 18,11.5
  - U1.VCC |- 22,5
  - U1.GND |- 22,13
  - U1.CLR |- 26,6
  - U1.1Q -| 26,8
  - U1.2Q -| 28,8.5
  - U1.3Q -| 26,9
  - U1.4Q -| 28,9.5
notes:
  - text 2,14 small: "LOAD 0 picks A (present Q), 1 picks B (new value IN)"
style:
  grid: on
  pitch: 1.2
```

</details>

- U2 (74HC157) and U1 (74HC273) are drawn as **symbols with the pins arranged by function**. `02 1A` inside the box means pin 2 is 1A.
  This is not the pin order of the real DIP package, so find the pins by number when you build it
- On the left of U2 are the select input A/B (pin 1) and 4 pairs of A and B. A is the present value (Q0–Q3) and B the new value (IN0–IN3).
  **A/B low puts A on Y, high puts B.** LOAD is connected to A/B. G (pin 15) is active low, so it is connected to GND
- Y of U2 (1Y–4Y) goes straight into D of U1 (1D–4D). 5D–8D of U1 are connected to GND
- W1 of the AD3 (0–5 V, 1 Hz) goes to CLK of U1 (pin 11). CLR (pin 1) is pulled up to +5 V by R6 (10 kΩ), and pressing S1 pulls it to GND
- Q of U1 (1Q–4Q) becomes the Q0–Q3 lines, which go to the LEDs of Fig. 3 and back to A of U2. **This returning line is what makes "keep what it holds".** 5Q–8Q are not used

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/03-register-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 Showing the stored value (4 LEDs)
parts:
  Q0: port 2,2
  R7: resistor 3,2 6,2 820
  D1: led 6,2 9,2 red
  GD1: ground 9,2
  Q1: port 2,4
  R8: resistor 3,4 6,4 820
  D2: led 6,4 9,4 red
  GD2: ground 9,4
  Q2: port 2,6
  R9: resistor 3,6 6,6 820
  D3: led 6,6 9,6 red
  GD3: ground 9,6
  Q3: port 2,8
  R10: resistor 3,8 6,8 820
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

- Connect an 820 Ω resistor and a red LED to each of Q0–Q3. 1 lights the LED. The current is (5 − 1.9) ÷ 820 ≈ 3.8 mA (a forward voltage of 1.9 V is an assumption),
  within the 74HC output guarantee (±4 mA)

## Wiring diagram

**One full breadboard.** From the left: 2 DIP switches and the resistor network, U2 (74HC157), U1 (74HC273), S1, and 4 LEDs.
No wires cross (wires along the rows and wires between the rows are nested).
2 ICs (18 columns), 2 DIP switches (8 columns) and 4 LEDs (12 columns) do not fit on a half board (30 columns).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/breadboard/03-register.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 The 4-bit register on a breadboard
board: full
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [DIO6, DIO7, DIO8, DIO9, DIO5, DIO3, DIO2, DIO1, DIO0, DIO4, W1, GND, V+]
  RN1: sip9 @ b3 l=10k-8 cap=right
  SW1: dip-switch4 @ e4
  SW2: dip-switch4 @ e8
  U2: dip16 @ e14 74HC157
  U1: dip20 @ e24 r180 74HC273
  S1: button @ f35
  R6: resistor a37 +t37 10k cap=left
  R10: resistor b46 b43 820 cap=below:-1.5,0
  D4: led a43(A) -t43(K) red i=3.8mA vf=1.9V
  R9: resistor b51 b48 820
  D3: led a48(A) -t48(K) red i=3.8mA vf=1.9V
  R8: resistor e54 g54 820
  D2: led c54(A) c55(K) red i=3.8mA vf=1.9V
  R7: resistor e57 g57 820
  D1: led c57(A) c58(K) red i=3.8mA vf=1.9V
wires:
  - AD.V+ -- +t62 red
  - AD.GND -- -t61 black
  - +t63 -- +b63 red
  - -t63 -- -b63 black
  - a3 -- -t3 black
  - j4 -- +b4 red
  - j5 -- +b5 red
  - j6 -- +b6 red
  - j7 -- +b7 red
  - j8 -- +b8 red
  - a14 -- +t14 red
  - a15 -- -t15 black
  - j21 -- -b21 black
  - a24 -- -t24 black
  - j26 -- -b26 black
  - j27 -- -b27 black
  - j30 -- -b30 black
  - j31 -- -b31 black
  - j33 -- +b33 red
  - j35 -- -b35 black
  - a55 -- -t55 black
  - a58 -- -t58 black
  - AD.DIO6 -- a4 orange
  - AD.DIO7 -- a5 orange
  - AD.DIO8 -- a6 orange
  - AD.DIO9 -- a7 orange
  - AD.DIO5 -- a8 orange
  - c4 -- c2 blue
  - e2 -- f2 blue
  - h2 -- h16 blue
  - d5 -- d1 blue
  - e1 -- f1 blue
  - i1 -- i19 blue
  - d6 -- d20 blue [v-10]
  - c7 -- c17 blue
  - d8 -- d12 white
  - e12 -- f12 white
  - g12 -- g14 white
  - b16 -- b25 yellow
  - a18 -- b26 green [v10]
  - c19 -- b28 yellow [v-10]
  - d21 -- d27 green
  - c25 -- c46 yellow [v10]
  - d28 -- d51 yellow
  - b29 -- b39 yellow
  - a30 -- a38 green [v10]
  - c31 -- b40 green [v-10]
  - c32 -- c41 yellow
  - a33 -- a35 white
  - e38 -- f38 green
  - e39 -- f39 yellow
  - e40 -- f40 green
  - e41 -- f41 yellow
  - g15 -- h41 yellow [v10]
  - h17 -- h40 green [v10]
  - h18 -- h39 yellow
  - j20 -- j38 green [v-10]
  - i24 -- i52 purple
  - e52 -- f52 purple
  - AD.W1 -- a52 purple
  - AD.DIO4 -- b52 orange
  - g39 -- g54 yellow
  - j41 -- j57 yellow
  - AD.DIO3 -- a25 orange
  - AD.DIO2 -- a28 orange
  - AD.DIO1 -- a29 orange
  - AD.DIO0 -- a32 orange
```

</details>

- **Power**: V+ of the AD3 (5 V, red) goes to column 62 of the top + rail and GND (black) to column 61 of the top − rail
  (the AD3 wires are spread left and right so that the wires coming down from the box do not overlap). The top and bottom rails are
  joined + to + and − to − at the right end (column 63). **Red is used only for +5 V wires and black only for GND wires**
- **DIP switches**: SW1 (IN0–IN3) is in columns 4–7 and SW2 in columns 8–11 (only switch 1, the LOAD in column 8, is used). The lower group is +5 V (a red wire to the bottom + rail)
  and the upper group is the input line. The resistor network RN1 (10 kΩ × 8, 9 pins) is in row b, columns 3–11, and its common pin (column 3) goes to the top − rail.
  Pins 7–9 of RN1 just sit in the columns of the unused switches 2–4 of SW2 and do nothing
- **IC orientation**: U2 (74HC157) has its notch on the left, in columns 14–21. U1 (74HC273) is inserted **with its notch on the right** in columns 24–33
  (`r180`). This puts all Q and D pins of U1 in the upper group, facing 3A, 3Y, 4A and 4Y in the upper group of U2 on the same side.
  U2 takes VCC (upper column 14) to the top + rail, G (upper column 15) to the top − rail and GND (lower column 21) to the bottom − rail.
  U1 takes GND (upper column 24) to the top − rail, VCC (lower column 33) to the bottom + rail and 5D–8D (lower columns 26, 27, 30, 31) to the bottom − rail
- **Short wires across the gap**: the upper and lower groups are joined only by 2-hole wires between the two sides of the gap (rows e and f).
  Columns 1 and 2 relay IN1 and IN0, column 12 LOAD, columns 38–41 2Y, 2Q (Q1), 1Y and 1Q (Q0), and column 52 CLK
- **Wire colors**: blue = IN0–IN3, white = LOAD and CLR, green = Y → D, yellow = Q0–Q3, purple = CLK (AD3 W1), orange = AD3 DIO
- **S1 (CLR)**: columns 35–37. It is inserted at `f35`, with the pushed group (2a, 2b) at the top (upper columns 35 and 37). The upper group connects to CLR of U1 (upper column 33) and
  R6 (10 kΩ, from column 37 to the top + rail), and the lower group to the bottom − rail. Pressing it joins the upper and lower groups and pulls CLR to GND
- **CLK**: W1 of the AD3 goes into `a52` and DIO4 into `b52`; a wire across the gap in column 52 carries it to the lower group, and row i takes it to CLK of U1 (lower column 24)
- **LEDs**: from column 43, Q3, Q2, Q1, Q0 (the left is the higher digit). Q3 and Q2 are built in the upper group only. The resistor lies in row b and the LED stands from row a to the top − rail
  (for Q3, R10 is `b46`–`b43` and D4 is `a43`; for Q2, R9 is `b51`–`b48` and D3 is `a48`). For Q1 and Q0 the line arrives in the lower group, so
  the resistor bridges from the lower group to the upper (R8 in column 54, R7 in column 57), and the LED is at the top (row c) with its cathode taken to the top − rail.
  In every case the long pin of the LED (anode) is on the resistor side
- **Only one wire goes into each hole.** The Q1 line arrives at `g54`, so R8 is drawn shifted to `e54`–`f54` (the same column, so the same connection)

### Correspondence with the schematic

| Line name | Schematic | Breadboard (start → end) |
| --- | --- | --- |
| IN0 / IN1 | SW1₁, SW1₂ → U2 1B, 2B (pins 3, 6) | `c4` → `c2`, `e2` → `f2`, `h2` → `h16` / `d5` → `d1`, `e1` → `f1`, `i1` → `i19` |
| IN2 / IN3 | SW1₃, SW1₄ → U2 3B, 4B (pins 10, 13) | `d6` → `d20`, `c7` → `c17` |
| LOAD | SW2₁ → U2 A/B (pin 1) | `d8` → `d12`, `e12` → `f12`, `g12` → `g14` |
| 1Y → 1D | U2 pin 4 → U1 pin 3 | `h17` → `h40`, `e40` → `f40`, `c31` → `b40` |
| 2Y → 2D | U2 pin 7 → U1 pin 4 | `j20` → `j38`, `e38` → `f38`, `a30` → `a38` |
| 3Y → 3D | U2 pin 9 → U1 pin 7 | `d21` → `d27` |
| 4Y → 4D | U2 pin 12 → U1 pin 8 | `a18` → `b26` |
| Q0 | U1 1Q (pin 2) → U2 1A (pin 2), R7 | `c32` → `c41`, `e41` → `f41`, `g15` → `h41`, `j41` → `j57` |
| Q1 | U1 2Q (pin 5) → U2 2A (pin 5), R8 | `b29` → `b39`, `e39` → `f39`, `h18` → `h39`, `g39` → `g54` |
| Q2 | U1 3Q (pin 6) → U2 3A (pin 11), R9 | `c19` → `b28`, `d28` → `d51` |
| Q3 | U1 4Q (pin 9) → U2 4A (pin 14), R10 | `b16` → `b25`, `c25` → `c46` |
| CLR | U1 pin 1, R6, S1 | `a33` → `a35`; R6 is `a37` → top + rail |
| CLK | W1 → U1 pin 11 | AD3 W1 → `a52`, `e52` → `f52`, `i52` → `i24` |

The netlist from `breadboard-fence check` matched this table (for example the Q2 line is `AD.DIO2, U2.3A, U1.3Q, R9.1` and
the CLR line is `U1.CLR, S1.2a, S1.2b, R6.1`). This netlist and the netlist of the schematic (Fig. 2) were read in Python with
the behavior of the 74HC157 and 74HC273 applied, the clock was advanced one edge at a time, and the sequence of Q agreed with the "Values to check" table below (not measured on hardware).

### Checking the limits of the breadboard

The voltage is 5 V (12 V or less). The current is 3.8 mA × 4 ≈ 15 mA with all 4 LEDs lit, 0.5 mA × 5 = 2.5 mA for at most 5 pull-downs of
closed switches, 0.5 mA through R6 only while S1 is pressed, and a few µA of IC quiescent current, so **the total is about 18 mA at most**.
That is well below the limits of 200 mA per hole and 500 mA for the whole breadboard. The frequency is the **1 Hz** clock, well within the 3 MHz limit of the breadboard.
The upper limit of this circuit is set by CLK → Q of U1 (at most 32 ns) + A → Y of U2 (at most 25 ns) + the setup time of U1 (20 ns) ≈ 77 ns,
an estimate of about 13 MHz (calculated from datasheet maximums at 25 °C and 4.5 V, not measured; on a breadboard stay at 3 MHz or below).

## Instrument settings

**One Analog Discovery 3 (AD3) is the only instrument**, used as the power supply (Supplies), the clock (Wavegen) and the observer (Logic).
The AD3 DIO is 3.3 V LVCMOS and accepts up to 5 V. Logic watches 10 lines: CLK, LOAD, the 4 IN lines and the 4 Q lines.

| Instrument | Setting |
| --- | --- |
| Supplies | set V+ to 5 V and turn on Master Enable |
| Wavegen | W1: **Square**, Frequency **1 Hz**, Amplitude **2.5 V**, Offset **2.5 V** (0–5 V), Symmetry 50 % |
| Logic | **DIO0–DIO3 = Q0–Q3, DIO4 = CLK, DIO5 = LOAD, DIO6–DIO9 = IN0–IN3** (the wiring of Fig. 4). Group IN and Q each into a hexadecimal bus. Time base **1 s/div** (10 s window), Mode Record, Sample rate 1 kHz. Trigger on **the rising edge of DIO4 (CLK)**. The WaveForms item names have not been checked |
| Connection | AD3 GND to the top − rail |

Procedure: set SW1 to 0101 (IN = 5) and switch 1 of SW2 (LOAD) OFF. Press S1 to set Q to 0 (all LEDs go dark).
Start Logic and flip the switches as in the table below. **Flip the switches away from the times when the clock changes (whole seconds).**
If LOAD or IN changes within the 20 ns before a rising edge (the setup time of U1), it is undecided whether the old or the new value is taken in.

| Time | Switch to flip | LOAD and IN afterwards |
| --- | --- | --- |
| 0.5 s | switch 1 of SW2 ON | LOAD = 1, IN = 5 |
| 1.5 s | switch 1 of SW2 OFF | LOAD = 0 |
| 3.5 s | SW1 to 1010 | IN = A (10) |
| 4.5 s | switch 1 of SW2 ON | LOAD = 1 |
| 5.5 s | switch 1 of SW2 OFF | LOAD = 0 |
| 6.5 s | SW1 to 0011 | IN = 3 |

## Instrument screen

Fig. 5 is the Logic screen the procedure above should show (an ideal shape made by calculation, not measured).
The cursors are at **X1 = 3.75 s** (IN has changed to A, but Q is still 5) and **X2 = 5.25 s** (A was stored at the rising edge at 5 s).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/logic/03-register.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 5 Q stores IN only while LOAD is 1 (calc.)
device: ad3
time: 1s/div
sample: 1kHz
signals:
  CLK: dio4 clock 1Hz
  LOAD: dio5 edges 0s=0 500ms=1 1500ms=0 4500ms=1 5500ms=0
  IN0: dio6 edges 0s=1 3500ms=0 6500ms=1
  IN1: dio7 edges 0s=0 3500ms=1
  IN2: dio8 edges 0s=1 3500ms=0
  IN3: dio9 edges 0s=0 3500ms=1 6500ms=0
  Q: dio0..dio3 counter on CLK rising sequence 0 5 5 5 5 10 10 10 10 10
buses:
  IN: IN3..IN0 hex
  Qbus: Q3..Q0 hex
cursors: [3.75s, 5.25s]
trigger: CLK rising at 0s
```

</details>

## Values to check (rough guide)

The table below was calculated in Python one clock at a time from the connections of Fig. 2. Not measured on hardware.
LOAD and IN "just before the rising edge" decide Q after the rising edge.

| Rising edge | LOAD just before | IN just before | U2 selects | Q after the rising edge | LEDs (Q3–Q0) |
| --- | --- | --- | --- | --- | --- |
| 0 s | 0 | 5 | Q (= 0) | 0 | ○○○○ |
| 1 s | **1** | 5 | IN | **5** | ○●○● |
| 2 s | 0 | 5 | Q | 5 | ○●○● |
| 3 s | 0 | 5 | Q | 5 | ○●○● |
| 4 s | 0 | **A** | Q | **still 5** | ○●○● |
| 5 s | **1** | A | IN | **A** | ●○●○ |
| 6 s | 0 | A | Q | A | ●○●○ |
| 7 s | 0 | **3** | Q | **still A** | ●○●○ |
| 8 s, 9 s | 0 | 3 | Q | A | ●○●○ |

(● is lit, ○ is dark)

- **Only at the rising edges while LOAD is 1 (1 s and 5 s)** does Q change to IN. With LOAD ON for 1 second, exactly one rising edge falls inside
- At 4 s and 7 s there is a rising edge after IN has changed, but LOAD = 0, so Q does not change. **This is the "remembering" state**
- **Cursors** of Fig. 5: X1 (3.75 s) shows IN = 0xA, Qbus = 0x5, LOAD = 0. X2 (5.25 s) shows IN = 0xA, Qbus = 0xA, LOAD = 1
- The sequence of Q in Fig. 5 is `0x0@0 s 0x5@1 s 0xA@5 s`, and that of IN is `0x5@0 s 0xA@3.5 s 0x3@6.5 s` (the readings of `logic-fence check`)
- Pressing S1 sets Q to 0 without waiting for the clock (all LEDs go dark). While CLR is low, Q stays 0 even when rising edges come

| Voltage, current, time (calculated) | Value |
| --- | --- |
| Current of one LED | (5 − 1.9) ÷ 820 ≈ 3.8 mA (the forward voltage is an assumption) |
| Total current | about 18 mA at most |
| From the rising edge until Q changes | at most 32 ns (CLK → Q of the 74HC273, 25 °C, 4.5 V) |
| Time when LOAD and IN must not change | 20 ns before the rising edge (setup time). 0 ns after it (hold time) |

## Parts

The power supply is V+ of the AD3 (5 V).

| Symbol | Part | Value, part number | Qty |
| --- | --- | --- | --- |
| U1 | octal D flip-flop with clear (DIP-20) | 74HC273 (SN74HC273N or similar) | 1 |
| U2 | quad 2 → 1 selector (DIP-16) | 74HC157 (SN74HC157N or similar) | 1 |
| SW1, SW2 | 4-position DIP switch (DIP-8, 0.3 inch wide) | 2.54 mm pitch. A type where switch n connects pin n and pin 9−n | 2 |
| RN1 | resistor network (SIL 9 pins, with common) | 10 kΩ × 8 (also serves as R1–R5 of Fig. 1; 3 are spare) | 1 |
| R6 | resistor (1/4 W) | 10 kΩ | 1 |
| R7–R10 | resistor (1/4 W) | 820 Ω | 4 |
| D1–D4 | LED 5 mm | red | 4 |
| S1 | tactile switch | 6 mm | 1 |
| — | breadboard | one full board | 1 |
| — | jumper wires | red, black, assorted colors | as needed |

- To use a 74HC175 in place of the 74HC273, connect it by the pin correspondence in "Choosing the D flip-flop IC" above
- The availability of the part numbers has not been checked

## Verification with LTspice

The logic of the register (74HC273) is outside the scope of SPICE and rests on the behavior table in the text and on datasheet values. The arithmetic of the currents and the frequency was checked with .meas in `sim/03-register.cir` (V<sub>F</sub> of 1.9 V is an assumption, not measured).

<details><summary>Results table</summary>

| Item | Value in the text | Arithmetic | Verdict |
| --- | --- | --- | --- |
| Current of one LED (820 Ω) | about 3.8 mA | 3.78 mA | agrees |
| Total current (4 LEDs + 5 pull-downs + R6) | about 18 mA at most | 18.1 mA | agrees |
| Estimated clock limit (reciprocal of 32 ns + 20 ns + 25 ns) | about 13 MHz | 13.0 MHz | agrees (on a breadboard stay at 3 MHz or below) |

</details>

## Sources

Original work. The pin arrangement of the 74HC273, its clear (asynchronous, low clears to 0), setup times (data 20 ns, CLR release 20 ns), hold time (0 ns),
CLK → Q propagation delay (at most 32 ns) and maximum clock (27 MHz) are values at 25 °C and VCC = 4.5 V from TI's SN74HC273 datasheet (SCLS136F).
The truth table of the 74HC157 (A/B low selects A) and its propagation delay (A, B → Y at most 25 ns) are from TI's SN74HC157 datasheet (SCLS113F), and
the function of the 74HC175 (4 bits, Q and /Q, with clear) and its setup time (20 ns) are from TI's SN74HC175 datasheet (SCLS299F).
That the 74HC574 has no clear is from TI's SN74HC574 datasheet (SCLS148H).

- [https://www.ti.com/lit/ds/symlink/sn74hc273.pdf](https://www.ti.com/lit/ds/symlink/sn74hc273.pdf)
- [https://www.ti.com/lit/ds/symlink/sn74hc157.pdf](https://www.ti.com/lit/ds/symlink/sn74hc157.pdf)
- [https://www.ti.com/lit/ds/symlink/sn74hc175.pdf](https://www.ti.com/lit/ds/symlink/sn74hc175.pdf)
- [https://www.ti.com/lit/ds/symlink/sn74hc574.pdf](https://www.ti.com/lit/ds/symlink/sn74hc574.pdf)
- The pin numbers of the 74HC175, 74HC273 and 74HC157 were checked against the pin diagrams of the datasheets above
- The 74HC377 and 74HC173 (with write enable) are only named; their datasheets were not checked
- The availability of the part numbers and the item names of WaveForms Logic have not been checked
