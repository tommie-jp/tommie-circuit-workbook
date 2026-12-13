---
book: analog-discovery
chapter: 7
id: 7-19
title: Finding a truth table — Pattern sends every input, Logic checks the 74HC00 outputs
tier: 200
source: 自作 (計器の操作は Digilent の Using the Logic Analyzer)
board: BB
ja: 68ea9fddffff20c8452c9900b13868e8937712b0
---

# 7-19 Finding a truth table — Pattern sends every input, Logic checks the 74HC00 outputs

What a gate does is settled by feeding in **every** combination of inputs and listing the outputs. With 2 inputs there are 4 combinations: 00, 01, 10 and 11.
Here an XOR is built from a 74HC00 (four 2-input NANDs), and **Pattern** (the pattern generator) sends the 4 combinations of A and B
in turn, 0.5 ms each. **Logic** (the logic analyzer) captures the inputs, the internal nodes (N1–N3) and the output Y at the same time,
and 4 cursors read the truth table. On the table, check that every NAND gives "0 only when both are 1" and that Y is an XOR.
Pattern and Logic were used in 7-2, and the Pattern Clock in 7-10.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/19-nand-truth-table.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 XOR from four NANDs, every node watched by Logic
parts:
  PG:
    type: device
    at: 2,6
    label: AD3 Pattern
    turn: mirror
    pins: [DIO0, DIO1, DIO6, GND]
  G1: ground 3.5,8
  U1A: nand 7,6 74HC00
  U1B: nand 11,4 74HC00
  U1C: nand 11,8 74HC00
  U1D: nand 15,6 74HC00
  LA:
    type: device
    at: 19,5.6
    label: AD3 Logic
    pins: [DIO2, DIO3, DIO5, DIO4]
wires:
  - PG.DIO0 -| 5,2
  - 5,2 -- 6,2 -- 10,2
  - PG.DIO1 -| 5,10
  - 5,10 -- 6,10
  - PG.DIO6 -| 4.5,11
  - 4.5,11 -- 10,11
  - PG.GND -| 3.5,8
  - 6,2 |- U1A.a
  - 6,10 |- U1A.b
  - U1A.out -- 9,6
  - 10,2 |- U1B.a
  - 9,6 |- U1B.b
  - 9,6 |- U1C.a
  - 10,11 |- U1C.b
  - 9,6 -- 9,1
  - 9,1 -- 17.5,1
  - 17.5,1 |- LA.DIO2
  - U1B.out -- 13,4
  - 13,4 |- U1D.a
  - 13,4 -- 16.5,4
  - 16.5,4 |- LA.DIO3
  - U1C.out -- 13,8
  - 13,8 |- U1D.b
  - 13,8 -- 16.5,8
  - 16.5,8 |- LA.DIO4
  - U1D.out -| LA.DIO5
notes:
  - text 5.3,1.6 blue: A
  - text 5.3,10.4 blue: B
  - text 9.2,5.6 blue: N1
  - text 13.2,3.6 blue: N2
  - text 13.2,8.4 blue: N3
  - text 15.9,5.7 blue: Y
  - text 7,11.4 blue: "B (same wave on DIO6)"
  - text 1,12.5 small left: "U1 is a 74HC00. VCC on PIN 14 (3.3 V), GND on PIN 7"
style:
  grid: on
  pitch: 1.2
```

</details>

- XOR = the standard arrangement of four NANDs. N1 = (A·B)′, N2 = (A·N1)′, N3 = (B·N1)′, Y = (N2·N3)′ (′ is NOT)
- **B is sent as the same wave from two Pattern lines, DIO1 and DIO6.** The input of U1C (pin 10) is in the upper block of the breadboard,
  and a wire from DIO1 would have to cross the body of the IC. The skew between DIOs is 2 ns (typical in the AD3 specification), which does not matter for 0.5 ms combinations
- Set **Supplies V+ of the AD3 to 3.3 V**. A DIO H is 3.3 V (LVCMOS), so the 74HC00 also runs at 3.3 V.
  The H threshold V<sub>IH</sub> of the Logic inputs is 2.0 V, and an unloaded HC output (almost 3.3 V) easily reads as H

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/19-nand-truth-table.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery 3
board: half
parts:
  U1: dip14 @ e10 74HC00
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [V+, GND, DIO4, 2+, DIO5, 1+, DIO0, DIO1, DIO3, DIO2, DIO6, 1-, 2-]
wires:
  - AD.V+ -- +b3 red
  - +b2 -- +t2 red
  - a10 -- +t10 red
  - AD.GND -- -b4 black
  - j16 -- -b16 black
  - AD.DIO0 -- j10 yellow
  - i10 -- i13 yellow
  - AD.DIO1 -- j11 green
  - AD.DIO6 -- e24 green
  - a14 -- a24 green
  - j12 -- j14 blue
  - g14 -- g20 blue
  - f20 -- e20 blue
  - d20 -- d15 blue
  - AD.DIO2 -- i20 blue
  - AD.DIO3 -- j15 orange
  - h15 -- h22 orange
  - f22 -- e22 orange
  - c22 -- c12 orange
  - b11 -- b16 purple
  - c11 -- c5 purple
  - AD.DIO4 -- e5 purple
  - d13 -- d7 white
  - AD.DIO5 -- e7 white
  - a7 -- a6 white
  - AD.2+ -- e6 white
  - h13 -- h8 yellow
  - AD.1+ -- j8 yellow
  - AD.1- -- -b27 black
  - AD.2- -- -b28 black
```

</details>

U1 sits at e10 (pin 1 at f10). The lower row is pins 1–7 (1A 1B 1Y 2A 2B 2Y GND), and the upper row is pins 8–14 from the right (3Y 3A 3B 4Y 4A 4B VCC).

| Node | Pins | Columns | Wires |
| --- | --- | --- | --- |
| A | 1, 4 | lower 10, 13 | DIO0 → j10, i10–i13 (yellow) |
| B | 2, 10 | lower 11, upper 14 | DIO1 → j11, DIO6 → e24, then a24–a14 (green) |
| N1 | 3, 5, 9 | lower 12, 14, upper 15 | j12–j14, g14–g20, across the gap by f20–e20, then d20–d15 (blue). DIO2 at i20 |
| N2 | 6, 12 | lower 15, upper 12 | DIO3 → j15, h15–h22, f22–e22, c22–c12 (orange) |
| N3 | 8, 13 | upper 16, 11 | b11–b16, c11–c5, DIO4 → e5 (purple) |
| Y | 11 | upper 13 | d13–d7, DIO5 → e7. a7–a6 and 2+ → e6 (white) |
| A (Scope) | — | lower 13 | h13–h8, 1+ → j8 (yellow) |

The wires that cross the gap all cross at columns 20 and 22, to the right of the IC, so no wire passes over the body of the IC.
V+ crosses from the lower +b to the upper +t at column 2 and goes to pin 14 (a10). Pin 7 (j16), GND, 1− and 2− go to −b.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 3.3 V, turn on Master Enable |
| Pattern | DIO0 = Clock 1 kHz (A). DIO1 and DIO6 = Clock 500 Hz (B). All with Duty 50 % and Phase 0, started together |
| Logic | Add DIO0–DIO5, Rate 1 MS/s, Samples 5k (5 ms). Trigger on the rising edge of DIO1. Place 4 cursors at 0.25, 0.75, 1.25 and 1.75 ms |

A changes every 0.5 ms and B every 1 ms, so the 4 combinations (B A) = 11, 10, 01, 00 come round in 2 ms.
Logic can read DIO0 and DIO1 directly while Pattern drives them (the same DIO is used as both output and input).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/logic/19-nand-truth-table.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Four 0.5 ms inputs, 4 cursors read the table
device: ad3
time: 500us/div
sample: 1MHz
signals:
  A: dio0 clock 1kHz
  B: dio1 clock 500Hz
  N1: dio2 pattern 0111 bit 500us repeat
  N2: dio3 pattern 1101 bit 500us repeat
  N3: dio4 pattern 1011 bit 500us repeat
  Y: dio5 pattern 0110 bit 500us repeat
buses:
  BA: B A bin
cursors: [250us, 750us, 1250us, 1750us]
trigger: B rising at 0s
```

</details>

Each vertical column of values at a cursor in Fig. 3 is one row of the truth table. Check the voltage swing on Scope too
(CH1 = A, CH2 = Y; 1+ and 2+ in Fig. 2).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/19-nand-truth-table.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 A (CH1) and Y (CH2), Y is 0-3.3 V at 500 Hz
time: 500us/div
trigger: ch2 rising 1.65V at -3div
ch1: {wave: square 1kHz 1.65V offset 1.65V, range: 1V/div, position: 0.5div}
ch2: {wave: square 500Hz 1.65V offset 1.65V | delay 500us, range: 1V/div, position: -3.5div}
cursors: [250us, 750us]
measure: [vmax, vmin, freq]
```

</details>

Y is "1 only when A and B differ", so it is H only for the 1 ms of combinations 10 and 01 and looks like a square wave with a period of 2 ms (500 Hz).
**Trigger on Y (CH2).** A (1 kHz) has 2 rising edges in 2 ms, one before the falling edge of Y and the other in the middle of Y's H, so triggering on A makes the Y trace swap between two pictures and never settle.

## Parts

| Part | Value, part number | Note |
| --- | --- | --- |
| U1 | 74HC00 (SN74HC00N) | 2-input NAND × 4. DIP14 |
| Power supply | 3.3 V (Supplies V+ of the AD3) | matches the DIO H (3.3 V). The consumption is in µA (microamperes), far within the rough guide for USB-powered Supplies (1 W for both rails) |
| Wires | Jumper wires | colors as in Fig. 2 (one color per node) |

## Values to check

Calculated values (truth table). They are the same as the readings at cursors X1–X4 in Fig. 3.

| B | A | N1 = (A·B)′ | N2 = (A·N1)′ | N3 = (B·N1)′ | Y = (N2·N3)′ | What it shows |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 1 | 0 | 1 | 1 | 0 | U1A is 0 only when both are 1 |
| 1 | 0 | 1 | 1 | 0 | 1 | U1C is 0 with B and N1 both 1 |
| 0 | 1 | 1 | 0 | 1 | 1 | U1B is 0 with A and N1 both 1 |
| 0 | 0 | 1 | 1 | 1 | 0 | Y is 1 only when A and B differ = XOR |

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Period of A and B | 1.000 ms, 2.000 ms | as set in Pattern. The 4 combinations last 0.5 ms each |
| Period and H width of Y | 2 ms, 1 ms (combinations 10 and 01) | the XOR output |
| H and L voltage of Y (Scope) | close to 3.3 V and 0 V (unloaded HC) | well clear of the Logic V<sub>IH</sub> of 2.0 V and V<sub>IL</sub> of 0.8 V |
| Output of each gate | matches the 4 rows of the table above | any difference means a wiring mistake or mixed-up pins at that gate |

**Practice in finding it**: deliberately move one input of one of the four NANDs to another node and take the table again;
the column that changed tells you "which gate's input is connected where". Use the same procedure when the circuit does not work:
compare with the table from the front, N1 → N2, N3 → Y, and examine the gate of the first node that no longer agrees.

**Glitches where both inputs change at once**: at 1 ms (10 → 01) and 2 ms (00 → 11), A and B change at the same time.
Because of the skew between DIOs (2 ns) and the gate delay (t<sub>pd</sub> of the 74HC00 is typ 9 ns at 4.5 V and longer at 3.3 V),
raising the Rate to 100 MS/s may show a glitch (hazard) of a few ns to a few tens of ns on Y (rough guide; it may not appear).
At 1 MS/s (one sample per 1 µs) it is not visible. This is why the cursors read the middle of each combination, not the moment it changes.

## Verification with LTspice (not applicable)

This is a truth-table exercise for a logic IC. It was checked by arithmetic. Calculating N1 = (A·B)′, N2 = (A·N1)′, N3 = (B·N1)′ and Y = (N2·N3)′ for the 4 combinations
gives Y = 0, 1, 1, 0 as in the table above, the XOR of A and B (checked by trying all 4 rows in Python).
The readings of Fig. 3 (the cursor table of `check`) agreed with the table in all 4 rows. With A at 1 kHz and B at 500 Hz, each combination lasts 0.5 ms and Y has a period of 2 ms.

## Sources

Original work. Instrument names and operation from Digilent's
[Using the Logic Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-logic-analyzer)
(Pattern Generator section). The 74HC00 pinout and t<sub>pd</sub> from the
[TI SN74HC00 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc00.pdf). V<sub>IH</sub>, V<sub>IL</sub> and
the channel-to-channel skew (2 ns) of the DIOs from the
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
See also: [NAND logic (Wikipedia)](https://en.wikipedia.org/wiki/NAND_logic), [Hazard (logic) (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%83%8F%E3%82%B6%E3%83%BC%E3%83%89_(%E8%AB%96%E7%90%86%E5%9B%9E%E8%B7%AF))
