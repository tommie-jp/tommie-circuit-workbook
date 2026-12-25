---
book: etc
chapter: 1
id: 1-5
title: A DRAM cell — storing 1 bit in one 2N7000 and one capacitor, and watching it leak away
tier: 300
source: 自作
board: BB
ja: e2eb4da45d02fde6db7c07cc0c62860de711cc00
---

# 1-5 A DRAM cell — storing 1 bit in one 2N7000 and one capacitor, and watching it leak away

The register of [1-3](03-register.md) held its value in D flip-flops **for as long as there was power**.
The main memory of a PC (DRAM) remembers in a different way. **Whether a capacitor holds charge or not** is the bit, and
billions of **cells** (1T1C cells), each just one MOSFET switch in front of a capacitor, are laid out side by side.
With so few parts, the charge on the capacitor leaks and **disappears if left alone**. The memory keeps its contents by reading each value before it disappears and writing it back (**refresh**).
"Dynamic" refers to this "disappears if left alone".

This exercise builds a cell from one 2N7000 and one 100 nF capacitor and shows the 4 actions of a DRAM one by one.

1. **Write**: put a value on the bit line (BL), take the word line (WL) high to turn the switch on, and copy the value onto the capacitor
2. **Leak**: after WL goes back low, the capacitor voltage slowly falls through leakage (followed on the oscilloscope)
3. **Read**: with BL floating, take WL high and BL takes the capacitor voltage. A comparator decides 1 or 0 and shows it on an LED
4. **Restore (refresh)**: feed the read value from the comparator output back to BL and refill the capacitor while WL is high

A real DRAM lays these cells out in rows and columns and reads and writes them with a decoder that selects a row and a sense amplifier for each bit line.
A real one goes through this "read and write back" for every row in turn, every 64 ms.

## Overall structure

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/plantuml/05-dram-cell.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "SW1 switch 1\nvalue to write (0 / 1)" as SW #FFF8E1
rectangle "S1\nwrite (put value on BL)" as S1 #FFF8E1
rectangle "S2\nword line (WL)" as S2 #FFF8E1
rectangle "S3\nrestore (refresh)" as S3 #FFF8E1
rectangle "Q1 2N7000 + C1 100 nF\ncell" as CELL #E6F4EA
rectangle "bit line (BL)" as BL #E8F0FE
rectangle "U3B MCP6002\ncomparator\n(threshold 1.24 V)" as CMP #FDECEA
rectangle "D1 LED\nvalue read" as LED #FDECEA
rectangle "U3A MCP6002\nvoltage follower" as BUF #E8F0FE
rectangle "AD3 CH1\ncell voltage" as CH1 #E8F0FE
rectangle "AD3 CH2\nWL" as CH2 #E8F0FE

SW --> S1
S1 --> BL
BL --> CELL : drain of Q1
S2 --> CELL : gate of Q1
S2 --> CH2
BL --> CMP : +IN
CMP --> LED
CMP --> S3
S3 --> BL
CELL --> BUF : voltage of C1
BUF --> CH1
@enduml
```

</details>

| Action | What to press | What happens |
| --- | --- | --- |
| Write | S2 while holding S1 | BL = the value of SW1 (5 V or 0 V). While WL is high, C1 takes that voltage |
| Leak | nothing | the charge of C1 slowly drains through the leakage of Q1. CH1 shows it falling |
| Read | S2 only | BL is floating, so BL = the voltage of C1. U3B compares it with 1.24 V and shows the result on the LED |
| Restore | S3 while holding S2 | the output of U3B (5 V or 0 V) goes back to BL, and with WL high C1 is refilled |

## Schematic

The schematic has 2 figures. Fig. 1 is the cell, the word line and the follower that watches the cell voltage; Fig. 2 is the side that puts a value on the bit line and the side that reads it.
**BL (the bit line) is the same wire across the figures.**

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/05-dram-cell-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Cell (Q1, C1), word line (S2), cell follower (U3A)
parts:
  BL: port 10,2
  Q1: nmos-e 10,6 mirror
  C1: capacitor 10,8 10,10 100n
  G1: ground 10,10
  VCC: vcc 15,2 5V
  S2: button 15,2 15,4
  R2: resistor 15,4 15,6 100k
  G2: ground 15,6
  M2: voltmeter 18,4 18,6 l=$\mathrm{CH2}$
  G3: ground 18,6
  U3A: opamp 14,9 +up MCP6002
  M1: voltmeter 18,9 18,11 l=$\mathrm{CH1}$
  G4: ground 18,11
wires:
  - 10,2 -- Q1.D
  - Q1.S -- 10,8
  - 15,4 -- 13,4
  - 13,4 -- 13,6
  - 13,6 -| Q1.G
  - 15,4 -- 18,4
  - 10,8 -- 12,8
  - 12,8 |- U3A.+
  - U3A.out -- 16,9
  - 16,9 -- 16,10.5
  - 16,10.5 -- 12,10.5
  - 12,10.5 |- U3A.-
  - 16,9 -- 18,9
notes:
  - text 8.9,8 small: "cell"
  - text 12.2,4.5 small: "WL"
style:
  grid: on
  pitch: 1.2
spice:
  U3A: vp=5 vn=0
```

</details>

- **Q1 is the switch and C1 the memory.** The gate of Q1 is the word line (WL), the drain the bit line (BL), and the source together with the top end of C1 is the cell node.
  As in a real DRAM, an N-channel MOSFET is used directly as a pass gate
- **Pressing S2 takes WL to 5 V** and Q1 conducts. When it is released, R2 (100 kΩ) pulls WL to 0 V, Q1 turns off and C1 is cut off from BL. CH2 watches WL
- **The voltage of C1 cannot be measured directly.** The AD3 input is 1 MΩ, and with 100 nF the time constant is 0.1 s. C1 would be empty the moment you tried to measure it.
  So a voltage follower made from U3A (MCP6002) is put in between. The input bias current of the MCP6002 is 1 pA (typical, 25 °C), and it would take 100,000 seconds to lower 100 nF by 1 V.
  "Measuring destroys the memory" is exactly what DRAM reading is, and the follower is the part that avoids it.
  The MCP6002, rail-to-rail on a single 5 V supply, was chosen over the LM358 (bias 20–45 nA) or the TL072 (needs ±5 V)
- With the gate of Q1 at 5 V, the cell **rises only to 5 V − V<sub>GS</sub>** (source-follower behavior).
  For a 2N7000 with V<sub>GS(th)</sub> of 2.1 V (typical) this is about 3.5 V, and the part-to-part spread of V<sub>GS(th)</sub> (0.8–3 V) scatters it over 2–4 V.
  **A real DRAM boosts the word line above the supply to remove this drop**

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/circuit/05-dram-cell-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Drive BL (SW1, S1), read (U3B), restore (S3)
parts:
  BL: port 4,2
  VCC: vcc 2,1 5V
  SD: switch 2,1 2,3 l=$\mathrm{SW1}_1$
  R1: resistor 2,3 2,5 10k
  G1: ground 2,5
  S1: button 2,3 4,3
  VCC: vcc 6,1 5V
  R3: resistor 6,1 6,3 10k
  R4: resistor 6,3 6,5 3.3k
  G2: ground 6,5
  U3B: opamp 9,7 +up MCP6002
  R5: resistor 12,7 12,9 820
  D1: led 12,9 12,11 red
  G3: ground 12,11
  S3: button 14,7 14,9
wires:
  - 4,2 -- 4,3
  - 4,3 -- 4,7
  - 4,7 |- U3B.+
  - 4,7 -- 4,12.5
  - 6,3 -- 7,3
  - 7,3 |- U3B.-
  - U3B.out -- 12,7
  - 12,7 -- 14,7
  - 14,9 -- 14,12.5
  - 14,12.5 -- 4,12.5
notes:
  - text 8.2,3 small: "1.24 V"
  - text 15,8 small: "restore"
style:
  grid: on
  pitch: 1.2
spice:
  U3B: vp=5 vn=0
```

</details>

- **Write side**: switch 1 of SW1 gives 5 V when ON and 0 V through R1 (10 kΩ) when OFF. Only while S1 is pressed does that value appear on BL.
  When S1 is released, BL connects to nothing and **floats**. In a real DRAM too, a bit line being read starts from a floating (precharged) state
- **Read side**: U3B (one half of the MCP6002) is used as a comparator. +IN is BL and −IN is 1.24 V made by R3 and R4.
  When BL is above 1.24 V the output goes to 5 V and D1 lights through R5 (820 Ω) (= 1).
  The threshold is lowered to 1.24 V rather than half the supply (2.5 V) because the cell voltage is only about 3.5 V to begin with and leakage lowers it further
- **Restore side**: pressing S3 feeds the output of U3B straight back to BL. If S2 (WL) is also pressed, C1 is refilled to 5 V (or 0 V) through Q1.
  **Feeding the output of the sense amplifier back to the bit line** is what DRAM refresh is, and reading and refreshing are the same action.
  While it is fed back, "BL → U3B → BL" is positive feedback, so a 1 is pushed all the way to 1 and a 0 all the way to 0
- An LM393 was not used as the comparator because its input common-mode range goes only up to supply − 1.5 V (3.5 V),
  and the cell voltage can exceed that. The MCP6002 is rail-to-rail on both input and output, and its output is push-pull, 5 V / 0 V, so
  no pull-up resistor is needed for restoring either

### Differences from a real DRAM

| | This exercise | Real DRAM |
| --- | --- | --- |
| Cell capacitor | 100 nF | tens of fF (less than 10<sup>−6</sup> of it) |
| Bit line capacitance | tens of pF (breadboard wiring) | several times the cell |
| On reading | BL takes the cell voltage; the cell hardly drops | the cell charge is shared with BL, BL moves only tens of mV, and **the cell value is destroyed** (it is always written back) |
| Sense amplifier | one comparator | a latch-type differential amplifier for each BL pair |
| Word line voltage | 5 V (the cell reaches 5 − V<sub>GS</sub>) | boosted above the supply |
| Retention time | seconds to tens of seconds (estimate; see "Values to check" below) | tens of ms (refreshed every 64 ms) |

In this exercise C1 is orders of magnitude larger than the capacitance of BL, so reading does not destroy the value. In a real DRAM it is the other way round: reading destroys it.
Notice how the same 1T1C circuit behaves in opposite ways depending on the ratio of capacitances.

## Wiring diagram

**One full breadboard.** From the left: SW1 (DIP switch), S1, Q1 and C1, S2, U3 (MCP6002), S3, R5 and D1, and R3 and R4.
Q1 and S2 are inserted so that they are in the lower group, the follower (A) of U3 in the lower group and the comparator (B) in the upper group. The AD3 is placed at the bottom.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/breadboard/05-dram-cell.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 The DRAM cell on a breadboard
board: full
parts:
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [2+, 2-, 1+, 1-, V+, GND]
  SW1: dip-switch4 @ e2
  R1: resistor a2 -t2 10k
  S1: button @ f7
  Q1: transistor f12(D) f13(G) f14(S) 2N7000
  C1: capacitor j14 -b14 100n
  S2: button @ f16
  R2: resistor j16 -b16 100k
  U3: dip8 @ e21 MCP6002
  S3: button @ f27
  R5: resistor b32 b35 820
  D1: led a35(A) -t35(K) red i=3.8mA vf=1.9V
  R3: resistor a38 +t38 10k
  R4: resistor c38 c41 3.3k
wires:
  - AD.V+ -- +b45 red
  - AD.GND -- -b46 black
  - +t60 -- +b60 red
  - -t60 -- -b60 black
  - j2 -- +b2 red
  - d2 -- d7 blue
  - g9 -- g12 orange
  - h10 -- h12 orange
  - e10 -- f10 orange
  - c10 -- c24 orange
  - i12 -- i27 orange
  - g13 -- g16 white
  - a16 -- +t16 red
  - h14 -- h23 green
  - a21 -- +t21 red
  - j24 -- -b24 black
  - g21 -- g22 green
  - AD.1+ -- j21 green
  - AD.1- -- -b22 black
  - AD.2+ -- j18 white
  - AD.2- -- -b19 black
  - d23 -- d38 purple
  - a41 -- -t41 black
  - b22 -- b27 yellow
  - c27 -- c32 yellow
```

</details>

- **Power**: V+ of the AD3 (5 V, red) goes to column 45 of the bottom + rail and GND (black) to column 46 of the bottom − rail. The top and bottom rails are joined at the right end (column 60).
  **Red is used only for +5 V wires and black only for GND wires**
- **SW1** (columns 2–5): only switch 1 is used. The lower group (`j2`) is +5 V; the upper group (upper column 2) is the value to write, pulled to the top − rail by R1 (10 kΩ)
- **S1** (columns 7 and 9): the upper group has the value of SW1 (the blue `d2`–`d7`), and the lower group is the bit line (BL). The orange `g9`–`g12` goes to the drain of Q1 (column 12)
- **Q1** goes in the lower group, flat face toward you, oriented so that the pins are **D, G, S from the left** (columns 12, 13, 14).
  Viewed from the flat face, the 2N7000 is S, G, D from the left, so turning it 180 degrees gives this order.
  Note: **check on the real part. onsemi's 2007 drawing says S G D and its 2022 table says D G S; they disagree. The pin names in the figures of this textbook follow the 2007 version (S G D). Check the real part with a multimeter**
- **C1** stands from column 14 (source = cell node) to the bottom − rail. The cell voltage goes on the green `h14`–`h23` to VINA+ of U3 (column 23)
- **S2** (columns 16 and 18): the lower group is the word line (WL). The white `g13`–`g16` goes to the gate of Q1, and R2 (100 kΩ) pulls it to the bottom − rail. The upper group goes from `a16` to the top + rail (pressing takes WL to 5 V). CH2 (2+) is at `j18`
- **U3 (MCP6002)** is in columns 21–24. VDD (upper column 21) goes to the top + rail and VSS (lower column 24) to the bottom − rail.
  Side A is the follower: VOUTA (lower column 21) and VINA− (lower column 22) are joined by the green `g21`–`g22`, and CH1 (1+) plugs into `j21`.
  Side B is the comparator: VINB+ (upper column 24) gets BL (the orange `c10`–`c24`) and VINB− (upper column 23) gets 1.24 V (the purple `d23`–`d38`)
- **Carrying BL to the upper group**: at column 10, the orange `h10`–`h12` and the wire `e10`–`f10` across the gap lift it to the upper group. The upper half of column 10 becomes BL, and `c10`–`c24` takes it to U3
- **S3** (columns 27 and 29): the upper group has the output of U3B (the yellow `b22`–`b27`) and the lower group is BL (the orange `i12`–`i27`). Pressing it feeds the output back to BL
- **R5 and D1** (columns 32–35): the yellow `c27`–`c32` takes the output of U3B to column 32, R5 (820 Ω) lies at `b32`–`b35`, and D1 stands from `a35` to the top − rail (the long pin, the anode, in column 35)
- **R3 and R4** (columns 38–41): R3 (10 kΩ) goes from column 38 to the top + rail, R4 (3.3 kΩ) lies at `c38`–`c41`, and `a41` goes to the top − rail. The upper half of column 38 is 1.24 V, taken by the purple `d23`–`d38` to VINB− of U3
- **Wire colors**: orange = BL, green = cell voltage, white = WL, blue = value to write, purple = 1.24 V, yellow = output of U3B, red = +5 V, black = GND

### Checking the limits of the breadboard

The voltage is 5 V. The current is 3.8 mA for the LED, the pull-downs R1 and R2 (at most 0.5 mA each), 0.38 mA through R3 and R4, and the quiescent current of U3 (0.2 mA or less), so **the total is about 5 mA at most**.
The only frequencies are how fast a person presses the buttons and the second-scale change from leakage, well within the 3 MHz limit of the breadboard.
The gate–drain capacitance of Q1 (C<sub>rss</sub>, a few pF) couples a little of the rising edge of WL onto the cell, but against 100 nF it is below a mV and invisible.

## Instrument settings

**One Analog Discovery 3 (AD3) is the only instrument**, used both as the power supply (Supplies) and for watching (Scope).

| Instrument | Setting |
| --- | --- |
| Supplies | set V+ to 5 V and turn on Master Enable |
| Scope | CH1 = cell voltage (output of U3A), CH2 = WL. **Time 2 s/div**, Mode Record (records 20 seconds). CH1 1 V/div, CH2 2 V/div. Trigger on **the rising edge of CH2 at 2.5 V**, with the position to the left (−4 div). The WaveForms item names have not been checked |
| Connection | AD3 GND to the bottom − rail. 1− and 2− to the − rail too |

Procedure (to run it as in Fig. 4):

| Time | What to do | What you see |
| --- | --- | --- |
| setup | switch 1 of SW1 ON (value to write = 1) | — |
| 0 s | **hold S1 and press S2 for 0.5 seconds** (write) | while CH2 is at 5 V, CH1 rises to about 3.5 V. The LED is lit only while S2 is pressed |
| 0.5–10 s | do nothing (leak) | CH1 falls slowly. As a rough guide, 2.6 V after 10 seconds (estimate for 10 nA leakage; match it to the real part) |
| 10 s | **press S2 alone for 0.5 seconds** (read) | the LED lights (still 1). CH1 hardly changes |
| 14 s | **hold S2 and press S3 for 0.5 seconds** (restore) | CH1 returns to about 3.5 V |
| after that | leave it alone | CH1 keeps falling, and once it drops below 1.24 V the LED no longer lights when S2 is pressed (the value is gone) |

## Instrument screen

Fig. 4 is the screen the procedure above should show (calculated with a leakage of 10 nA, equivalent to 300 MΩ; not measured).
The cursors are at **X1 = 9.9 s** (just before reading; lower, but still 1) and **X2 = 14.2 s** (just after restoring).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/01-cpu/scope/05-dram-cell.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Cell (CH1), WL (CH2) — write, leak, read, restore
time: 2s/div
trigger: ch2 rising 2.5V at -4div
ch1: {wave: = step(t) * step(14s - t) * 3.55V * exp(-t / 30s) + step(t - 14s) * 3.55V * exp(-(t - 14s) / 30s), range: 1V/div, position: -3div}
ch2: {wave: = 5V * (step(t) * step(0.5s - t) + step(t - 10s) * step(10.5s - t) + step(t - 14s) * step(14.5s - t)), range: 2V/div, position: -3div}
cursors: [9.9s, 14.2s]
measure: [vmax]
notes:
  - text 0.3s 4V: write
  - text 10.3s 3.2V: read
  - text 14.3s 4V: restore
```

</details>

## Values to check (rough guide)

| Item | Value | Basis |
| --- | --- | --- |
| Cell voltage just after writing | **about 3.5 V** (scattered over 2–4 V) | 5 V − V<sub>GS</sub>. LTspice (a model with V<sub>GS(th)</sub> 2.14 V) gives 3.55 V |
| Fall from leakage | **0.1 V/s** (estimate for 10 nA). Worst case 10 V/s (1 µA) | I ÷ C. I<sub>DSS</sub> of the 2N7000 is at most 1 µA (V<sub>DS</sub> = 48 V, 25 °C). At room temperature and 3 V it should be orders of magnitude smaller, but check by measurement |
| Readable time (time it can be judged as 1) | about 30 seconds for 10 nA | from 3.5 V to 1.24 V. 3 seconds if the leakage is 10 times larger |
| Comparator threshold | 1.24 V | 5 V × 3.3 ÷ (10 + 3.3) |
| LED current | 3.8 mA | (5 − 1.9) ÷ 820. A forward voltage of 1.9 V is an assumption |
| Time constant with the AD3 connected directly, without the follower | 0.1 s | 1 MΩ × 100 nF |
| Time to refill C1 when restoring | tens of µs | the time for the output current of the MCP6002 (a few mA to about 20 mA) to move 100 nF by 3.5 V |
| Cursors of Fig. 4 | X1 (9.9 s) 2.55 V, X2 (14.2 s) 3.53 V | the readings of `scope-fence check` |

- **Measuring the leakage on the real part** is the heart of this exercise. Get it from the slope of CH1 as I = C × dV/dt. Swapping several 2N7000s can show differences of an order of magnitude between parts.
  Warming Q1 with a finger increases the leakage and the value disappears faster (junction leakage roughly doubles every 10 °C). This is why "the refresh period of a DRAM changes with temperature"
- **Reading does not destroy the value** because C1 is large (table above). To see it destroyed, add 10 nF to BL. Each read then shares the charge between 100 nF and 10 nF, and the cell voltage drops by a tenth each time
- When **the value to write = 0**, pressing S2 while holding S1 takes C1 to 0 V. A 0 stays 0 under leakage and does not disappear.
  In a real DRAM too, only one of the two values disappears through leakage, and which one depends on how the cell is built (which side stores charge)
- While WL (S2) is held, BL is connected to the cell through +IN of U3B and Q1. The MCP6002 input draws 1 pA, so the value does not disappear even if it is held down.
  With an LM393 (25 nA), it would drop at 0.25 V/s while held

## Parts

The power supply is V+ of the AD3 (5 V).

| Symbol | Part | Value, part number | Qty |
| --- | --- | --- | --- |
| Q1 | N-channel MOSFET (TO-92) | 2N7000 (a BS170 works the same; its pin order differs) | 1 |
| C1 | capacitor (film) | 100 nF (0.1 µF). A low-leakage film or ceramic | 1 |
| U3 | rail-to-rail op amp (DIP-8, dual) | MCP6002 | 1 |
| SW1 | 4-position DIP switch (DIP-8) | only switch 1 is used | 1 |
| S1–S3 | tactile switch | 6 mm | 3 |
| R1, R3 | resistor (1/4 W) | 10 kΩ | 2 |
| R2 | resistor (1/4 W) | 100 kΩ | 1 |
| R4 | resistor (1/4 W) | 3.3 kΩ | 1 |
| R5 | resistor (1/4 W) | 820 Ω | 1 |
| D1 | LED 5 mm | red | 1 |
| — | breadboard | one full board | 1 |
| — | jumper wires | red, black, assorted colors | as needed |

- With C1 at 10 nF the value disappears 10 times faster (about 3 seconds); with 1 µF, 10 times slower. The leakage current does not change, so the slopes can be compared
- The availability of the part numbers has not been checked

## Verification with LTspice

`sim/05-dram-cell.cir` applies 5 V to WL for 0.5 seconds to write the 5 V on BL, and takes .meas of the cell voltage.
The 2N7000 model is not in the LTspice standard library (standard.mos), so the model of the BS170, an N-channel MOSFET in the same TO-92 package (V<sub>GS(th)</sub> 2.14 V), stands in for it.
The leakage of the MOSFET model is far smaller than that of the real part, so the leakage is a 300 MΩ resistor (10 nA at 3 V). This is an estimate, to be matched by measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Cell voltage just after writing | about 3.5 V | 3.55 V (0.5 s) | agrees |
| After 10 seconds, after 20 seconds (10 nA leakage) | 2.6 V, 1.9 V | 2.59 V, 1.86 V | agrees (same equation as the trace in Fig. 4) |
| Slope from leakage (10 nA ÷ 100 nF, 1 µA ÷ 100 nF) | 0.1 V/s, 10 V/s | 0.1 V/s, 10 V/s | agrees |
| Threshold | 1.24 V | 1.241 V | agrees |
| LED current | 3.8 mA | 3.78 mA | agrees |
| Time constant with the AD3 connected directly | 0.1 s | 0.1 s | agrees |

</details>

## Sources

Original work. The structure of the 1T1C cell, the destruction of the value on reading, refresh, word line boosting and the cell capacitance (tens of fF) are from
[Dynamic Random Access Memory (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Dynamic_Random_Access_Memory).
V<sub>GS(th)</sub> of the 2N7000 (0.8–3 V, typical 2.1 V) and I<sub>DSS</sub> (at most 1 µA, V<sub>DS</sub> = 48 V) are from
[Vishay's 2N7000 / 2N7002 / NDS7002A datasheet (70226)](https://www.vishay.com/docs/70226/70226.pdf),
the input bias current of the MCP6002 (±1 pA typical) and its rail-to-rail input and output from
[Microchip's MCP6001/1R/1U/2/4 datasheet (DS20001733L)](https://ww1.microchip.com/downloads/en/DeviceDoc/MCP6001-1R-1U-2-4-1-MHz-Low-Power-Op-Amp-DS20001733L.pdf), and
the input common-mode range of the LM393 (up to V+ − 1.5 V) and its input bias current (25 nA typical, 250 nA maximum) from
[TI's LM393 datasheet (SLCS005)](https://www.ti.com/lit/ds/symlink/lm393.pdf).

- The pin order of the 2N7000 differs between the Vishay document above and the onsemi documents (`datasheets.md`). Check the real part with a multimeter
- The leakage current (10 nA) is an estimate, not measured
- The availability of the part numbers and the item names of WaveForms Record have not been checked
