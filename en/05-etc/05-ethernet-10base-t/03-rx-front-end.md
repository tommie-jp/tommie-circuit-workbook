---
book: etc
chapter: 5
id: 5-3
title: Receiver circuit — turning the differential signal back into 3.3 V logic with a 100 Ω termination and a 74HC14, and reading it with a logic analyzer
tier: 300
source: 自作
board: PF
ja: 91d0e143673d2bacfafe79c0088af6be1fdc8b48
---

# 5-3 Receiver circuit — turning the differential signal back into 3.3 V logic with a 100 Ω termination and a 74HC14, and reading it with a logic analyzer

> [!WARNING]
> **This project (chapter 5, ethernet-10base-t) has not been measured on hardware yet.** The thresholds of the 74HC14 and the bias margins are
> calculated from typical datasheet values; whether it reads the router's signal without missing any is for you to build and check.

It is built on a perfboard rather than a breadboard for the same reason as 5-2 (the signal on the line is 10 MHz).
The receiver circuit is added to the board of 5-2 (a 7×9 cm board laid landscape as 9×7 cm). The parts and wires of the transmitter circuit stay in the same places as in 5-2.
The Pico 2 runs the program of 5-2 as it is.
The RJ45 is the same Akizuki LAN connector DIP kit (105404) as in 5-1 and 5-2.

## Aim

Turn the 10BASE-T signal from the router (differential ±2.5 V, floating) back into **0–3.3 V logic** that the Pico 2 can read.
There are 3 things to do.

1. **Termination**: put 100 Ω across the pair to match the impedance of the line (no reflections). 51 Ω × 2 = 102 Ω stands in for it
2. **Bias**: the pair floats through the partner's transformer, so fix the **midpoint** of the termination at 1.65 V
   (2 resistors of 51 Ω in series bring out the midpoint). Then RX+ swings +1.25 V and RX− −1.25 V around 1.65 V
3. **Slice at a threshold**: feed RX+ into a 74HC14 (Schmitt-trigger NOT). Thanks to its hysteresis it
   ignores noise and small swings, and outputs H when the differential voltage is positive and L when negative. Passing through 2 stages restores the polarity

The output RXD of the 74HC14 is 3.3 V logic, so it goes straight into the logic analyzer of the Analog Discovery 3 (the `logic` figure),
and it is also connected to GP22 of the Pico 2 (reading it is 5-4). With the transmitter of 5-2 running on the same Pico 2, the router
links, and link pulses (NLP) and broadcast frames flow in. Even with the transmitter stopped,
the router keeps sending FLP bursts (5-1), so the receiver circuit can be checked with those alone.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/circuit/03-rx-front-end.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Termination, bias and 74HC14 (R1, R2 same as 5-2)
parts:
  MCU: pico2 2,7
  R2: resistor 5,9.25 7,9.25 47
  R1: resistor 5,10.5 7,10.5 47
  J1:
    type: device
    at: 13,10
    label: RJ45 (105404)
    pins: [P3, P6, P1, P2]
  R3a: resistor 11,3.5 11,4.5 51
  R3b: resistor 11,4.5 11,5.5 51
  U1A: not 7,3.5 mirror 74HC14
  U1B: not 5,3.5 mirror 74HC14
  R5: resistor 10,4.5 10,6.5 1k
  R4: resistor 8,4.5 8,6.5 1k
  G1: ground 10,6.5
  V1: vcc 8,6.5 3.3V
  LA:
    type: device
    at: 2.5,1
    label: AD3 Logic
    pins: [DIO0, GND]
    turn: mirror
  G3: ground 3.6,2.25
wires:
  - MCU.GP17 -- 4,9.25 -- 5,9.25
  - MCU.GP16 -| 4.5,10.5 -- 5,10.5
  - 7,9.25 -- 11,9.25 |- J1.P1
  - 7,10.5 -- 10.5,10.5 |- J1.P2
  - J1.P3 -| 11.8,3.5 -- 9,3.5 -- U1A.in
  - J1.P6 -| 11.5,5.5 -- 11,5.5
  - 11,4.5 -- 10,4.5 -- 8,4.5
  - U1A.out -- U1B.in
  - U1B.out -- 4.5,3.5 -- 4.5,7.5 -- MCU.GP22
  - LA.DIO0 -| 4.5,3.5
  - LA.GND -| 3.6,2.25
notes:
  - text 11.5,2.75 small: RX+ (pin 3)
  - text 12.5,6 small: RX- (pin 6)
  - text 12.5,4.5 small left: Midpoint 1.65 V
  - text 1,12 small left: U1 pin 14 (VCC) to 3.3 V, pin 7 to GND, C3 100 nF across
  - text 1,12.5 small left: Unused inputs 3A to 6A, 3A to GND, the rest to VCC
  - text 8,12 small left: R1, R2 and J1 pins 1, 2 are the 5-2 transmitter
  - text 8,12.5 small left: AD3 Scope 1+ to RX+, 1- to RX-, 2+ to RXD, 2- to GND
```

</details>

| Part | Value | Note |
| --- | --- | --- |
| R3a, R3b | 51 Ω × 2 | termination (102 Ω in series). Matches the characteristic impedance of the line (100 Ω), and the midpoint is used for bias |
| R4, R5 | 1 kΩ | divide 3.3 V in 2 and give 1.65 V to the midpoint of the termination. 1.65 mA flows |
| U1 | 74HC14 (3.3 V) | 6 Schmitt-trigger NOT gates. 2 stages, 1A→1Y→2A→2Y. C3 100 nF between pins 14 and 7. Unused inputs: only 3A to GND, 4A–6A to VCC |
| C3 | 100 nF (ceramic) | bypass beside the supply pins of U1. Not drawn in Fig. 1; placed in the board figure |
| J1 | Akizuki LAN connector DIP kit ([105404 (in Japanese)](https://akizukidenshi.com/catalog/g/g105404/)) | RJ45 jack. Pins 3 (RX+) and 6 (RX−) are used for receiving, 1 and 2 for sending. Specifications and how to check continuity are in 5-1 |
| R1, R2 | 47 Ω | series resistors of the transmitter (same as 5-2) |
| Power supply | 3.3 V of the Pico 2 | only the 74HC14 and the 1.65 mA of the bias |

- **Bias margin**: the thresholds of the 74HC14 at 3.3 V, interpolated from the datasheet values at 2.0 V and 4.5 V,
  are V<sub>T+</sub> ≈ 1.9 V and V<sub>T−</sub> ≈ 1.2 V (typical values; they differ by type). RX+ swings over 1.65 ± 1.25 V =
  0.4–2.9 V, so there is 1.0 V of margin above and 0.8 V below. Even if a long cable drops the amplitude to 2 V
  (±1.0 V → 0.65–2.65 V), it still slices
- **No protection resistor**: the swing of RX+ is 0.4–2.9 V, within the supply range of the 74HC14, so no input protection resistor (a few hundred Ω) is needed.
  If you worry about static electricity where the cable is plugged and unplugged, add 470 Ω before pin 1 of U1 (the time constant with the 5 pF input capacitance is 2.4 ns)
- **No capacitor**: the midpoint is made only with R4 and R5. The pair's signal is symmetric about the midpoint, and almost no current flows into the midpoint.
  Only if common-mode noise is a concern, add 100 nF between the midpoint and GND
- **Squelch**: a real receiver ignores signals below 300–585 mV. The hysteresis of the 74HC14 (about 0.7 V)
  plays the same role. A link pulse (positive, 100 ns) gives an H with a single pulse
- **Speed of the 74HC14**: the propagation delay is about 20 ns at 3.3 V (typical 13 ns at 4.5 V). Against 50 ns symbols, 2 stages delay it by 40 ns,
  but the delay is constant, so the shape of the waveform is kept. A faster type (74AHC14, 74LVC14) brings it to a few ns
- **Why 2 stages**: with 1 stage the output is L when RX+ is positive, and the logic analyzer waveform is the reverse of the sending side. 2 stages restore the original polarity
  (HIGH = H), so the figures in the text and the figures of 5-2 can be compared the same way up
- The midpoint of the termination is fixed at 1.65 V, so **the receiving pair carries the potential of this board (1.65 V)**. The partner (router)
  floats through its transformer, so this is no problem. Fixing RX− instead of the midpoint would make RX+ swing over 1.65 ± 2.5 V, outside
  the supply of the 74HC14 (current flows into the input protection diodes). Isolating with a pulse transformer is 5-6

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/perfboard/03-rx-front-end.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 2 Tx and Rx perfboard (9×7 cm landscape, part side)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
style:
  check: off
parts:
  MCU: pico2 c9
  J1: sip8 h24 r90 105404 blue
  R2: resistor l24 p24 47
  R1: resistor l23 p23 47
  R3a: resistor k21 o21 51
  R3b: resistor k19 o19 51
  R4: resistor p20 p16 1k
  R5: resistor r20 r16 1k
  U1: dip14 k14 74HC14
  C3: capacitor/ceramic e12 g12 100n
wires:
  # transmit (same as 5-2): pin 1 → R2 → GP17, pin 2 → R1 → GP16
  - h24 -- l24 white
  - p24 -- u24 white
  - u24 -- u9 white
  - h23 -- l23 green
  - p23 -- v23 green
  - v23 -- v9 green
  # receive pair: pin 3 (RX+) → R3a → midpoint → R3b → pin 6 (RX-)
  - h22 -- j22 yellow
  - j22 -- j21 yellow
  - j21 -- k21 yellow
  - h19 -- k19 blue
  - o21 -- o20 orange
  - o20 -- o19 orange
  # midpoint 1.65 V: R4 (from 3.3 V) and R5 (to GND)
  - o20 -- p20 orange
  - p20 -- r20 orange
  # RX+ down column J to 1A of U1 (k11), round row 10 and in from below (column I carries the pin names, so no vertical wire there)
  - j21 -- j10 yellow
  - j10 -- k10 yellow
  - k10 -- k11 yellow
  # 3.3 V: from pin 36 (g9) up column G to row 15, then along row 15 to pin 14 of U1, 4A, 5A, 6A and R4
  - g9 -- g12 red
  - g12 -- g15 red
  - g15 -- k15 red
  - k15 -- k14 red
  - k15 -- l15 red
  - l15 -- l14 red
  - l15 -- n15 red
  - n15 -- n14 red
  - n15 -- p15 red
  - p15 -- p14 red
  - p16 -- p15 red
  # GND: bottom of C3 to pin 38 (e9). Pin 7 (q11) and 3A (o11) of U1 and R5 along row 10 to pin 23 (t9)
  - e12 -- e9 black
  - o11 -- o10 black
  - o10 -- q10 black
  - q10 -- q11 black
  - q10 -- r10 black
  - r10 -- t10 black
  - t10 -- t9 black
  - r16 -- r10 black
  # 1Y → 2A, 2Y (RXD) → GP22 (n9)
  - l11 -- m11 white
  - n11 -- n9 orange
notes:
  - mark u24 orange
  - mark v23 blue
  - mark j22 yellow
  - mark k19 blue
  - mark n10 orange
  - mark t10 black
  - text l-1 black: Tx orange dot (U24) is scope 1+, blue (V23) is 1-
  - text l-2 black: Rx yellow dot (J22) is scope 1+ (RX+), blue (K19) is 1- (RX-)
  - text l-3 black: Orange dot (N10) is logic DIO0 (RXD), black (T10) is GND
unused: [J1.P4, J1.P5, J1.P7, J1.P8, U1.6, U1.8, U1.10, U1.12]
```

</details>

- The board is the same **9×7 cm** as 5-2 (31 columns × 26 rows; letters are columns, numbers count from the bottom). The Pico 2 (rows 2–9 of columns C–V), the RJ45, R1, R2 and the transmitter wires are the same as 5-2
- **The RJ45 kit (Akizuki 105404) fits inside the perfboard (columns A–H, rows 16–25).** The header is at rows 24–17 of column H
  (pins 1–8 from the top, P1–P8 in the figure). Stand the header 7 columns in from the edge and insert it with the kit's board facing the edge (left), and the mouth of the jack faces the edge.
  No part or wire goes in that area (on the real part the jack sits there). The receiver circuit is placed to the right of the kit (columns I–R) and below it (rows 10–15)
- **Receive pair** (yellow and blue): the yellow wire from pin 3 (`h22`) goes through `j22` and `j21` to the left end of R3a (`k21`), and the blue wire from pin 6 (`h19`) to the left end of R3b (`k19`).
  R3a is on row 21 and R3b on row 19, columns K–O. Their right ends (`o21`, `o19`) are joined by the orange wire in column O, and `o20` on the way is the **midpoint**
- **Bias** (orange, red, black): from the midpoint (`o20`) carry row 20 right to `p20` and `r20`. The bottom of R4 (column P, rows 20–16) (`p16`) goes to the 3.3 V row 15,
  and the bottom of R5 (column R, rows 20–16) (`r16`) goes down column R to row 10 and to GND
- **RX+ → 74HC14**: from `j21` down column J to row 10, right along row 10 round to `k10`, and in from below to pin 1 of U1 (1A, `k11`).
  The yellow wire in column J crosses the blue wire in row 19 and the red wire in row 15 (insulated wire). Column I carries the pin names of J1, so no vertical wire runs there
- **U1 (74HC14)**: columns K–Q, row 11 (pins 1–7) and row 14 (pins 14–8). Pin 2 (1Y, `l11`) → pin 3 (2A, `m11`) with a short white wire, and
  pin 4 (2Y, `n11`) is RXD. From `n11` straight down to `n9` (GP22, pin 29). The orange dot (`n10`) is DIO0 of the logic analyzer
- **3.3 V** (red): from pin 36 (`g9`) up column G to row 15, and right along row 15. Pin 14 of U1 (VCC, `k14`), the unused inputs 6A, 5A, 4A (`l14`, `n14`, `p14`)
  and the bottom of R4 (`p16`) gather on row 15. C3 (100 nF) is at `e12`–`g12`, between the 3.3 V column G and the GND column E (taken down to pin 38)
- **GND** (black): bring pin 7 of U1 (`q11`) and 3A (pin 5, `o11`) down to row 10, run row 10 right to `t10`, and on to pin 23 (`t9`). The bottom of R5 also joins here at `r10`.
  The black dot (`t10`) is the GND of the logic analyzer. The outputs at pins 6, 8, 10 and 12 of U1 (3Y, 4Y, 5Y, 6Y) are not connected anywhere
- The yellow dot (`j22`) is 1+ of the oscilloscope (RX+), and the blue dot (`k19`) is 1− (RX−). The orange and blue dots of the transmitter (`u24`, `v23`) are the same as 5-2
- Wire colors: red is only 3.3 V and black only GND. Yellow is RX+, blue RX−, orange the midpoint and RXD, white and green the transmitter
- The ERC is turned off for the unused pins of the Pico 2 with `style: check: off`, and the unused outputs of U1 (pins 6, 8, 10, 12) and the unused jack pins (4, 5, 7, 8) are
  listed in `unused:`. The connections were checked in the check's netlist (they match the schematic in parity)
- It is 7×9 cm rather than 5×7 cm because, leaving out the area of the kit, there is not enough room for the 74HC14, resistors and supply wiring of the receiver circuit (same as the board of 5-2)

## Instrument settings

The instrument is the Analog Discovery 3. The differential signal of the pair goes to the Scope (BNC adapter board, differential input), and the output of the 74HC14 to the Logic (3.3 V, 125 MS/s).
The output of the 74HC14 is also seen on ch2 of the Scope, to read its delay against the differential waveform.

| Item | Setting |
| --- | --- |
| Scope ch1 | 1+ to `j22` (RX+), 1− to `k19` (RX−). GND not connected. 1 V/div |
| Scope ch2 | 2+ to `n10` (RXD), 2− to `t10` (GND). 1 V/div, 0 V 1 division from the bottom |
| Scope trigger | Normal, ch1 rising 0 V (where the differential voltage crosses zero) |
| Scope time axis | 50 ns/div (Fig. 4, 2.5 periods). Link pulses at 100 ns/div, as in Fig. 4 of 5-1 |
| Logic | DIO0 = RXD (`n10`), GND = `t10`. 125 MS/s. Trigger on DIO0 rising |

### RXD on the logic analyzer

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/logic/03-rx-front-end.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 RXD — link pulse 100 ns H, preamble 5 MHz
device: ad3
time: 100ns/div
sample: 125MHz
signals:
  RXD: dio0 edges 0s=0 100ns=1 200ns=0 500ns=0 550ns=1 650ns=0 750ns=1 850ns=0 950ns=1
cursors: [150ns, 250ns]
trigger: RXD rising at 100ns
```

</details>

The left of Fig. 3 is a link pulse (H from 100 to 200 ns), and the right is the start of a preamble (period 100 ns from 550 ns). On the real line
the two are 16 ms apart, so they do not fit on one screen. They are placed side by side for explanation (re-arm the trigger and capture twice).
X1 and X2 are inside and after the pulse, and ΔX (delta) = 100 ns is the width.

### Differential signal and 74HC14 output on the oscilloscope

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/scope/03-rx-front-end.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Preamble, ch1 ±2.5 V to ch2 0/3.3 V, 40 ns late
time: 50ns/div
trigger: ch1 rising 0V
ch1: {wave: square 5MHz 2.5V, range: 1V/div, position: 0div}
ch2: {wave: square 5MHz 1.65V offset 1.65V phase -72deg, range: 1V/div, position: -3div}
cursors: [0, 40ns]
measure: [vpp, freq, phase]
```

</details>

Fig. 4 is the preamble: the differential ±2.5 V on ch1 is turned back into 0/3.3 V on ch2.
The rising edge of ch2 is delayed from the zero crossing of ch1 by 2 stages of the 74HC14 (40 ns = 72° of the 200 ns period).
X1 (0 ns) is the zero crossing of ch1, and X2 (40 ns) the rising edge of ch2. ch1 and ch2 are at the same 1 V/div, and ch2 has 0 V 1 division from the bottom.

## Values to check

| What | Value | Basis |
| --- | --- | --- |
| Midpoint voltage (multimeter, blue dot) | 1.65 V | the R4, R5 divider |
| Swing of RX+ (74HC14 input) | 1.65 ± 1.25 V = 0.4–2.9 V. The differential voltage of the pair is 5 Vpp (ch1 of Fig. 4) | the 2.5 V<sub>p</sub> amplitude of 5-1 split in 2 at the midpoint |
| H and L of RXD (ch2 of Fig. 4) | 3.3 V / 0 V, 3.3 Vpp | output of the 74HC14 |
| Delay (ΔX and Phase of Fig. 4) | 40 ns (−72°) | 74HC14, 2 stages × 20 ns (typical at 3.3 V) |
| RXD for a link pulse (Fig. 3) | H 100 ns wide, every 16 ms | 5-1 |
| With no link | FLP bursts: 17–33 H pulses of 100 ns at 125 µs/62.5 µs spacing, every 16 ms | Fig. 3 of 5-1 |
| Preamble frequency | 5 MHz | 5-1 |

If RXD does not move at all, the pairs may be swapped (Auto-MDIX of the router). As in 5-1, check with the oscilloscope whether the signal is arriving on the
pin 1, 2 side of the RJ45. If it is swapped, use a crossover cable, or rebuild with pins 1, 2 and 3, 6 of J1 swapped.

## Verification with LTspice

`sim/03-rx-front-end.cir` solves the termination (51 Ω × 2) and bias of Fig. 1 in LTspice. The partner's signal is a floating differential voltage source (a ±2.5 V 5 MHz
square wave; the standard gives the value into a 100 Ω load, so its internal resistance is 0), and the 74HC14 is only its 5 pF input capacitance (the threshold decision uses the numbers in the text).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| DC of the midpoint | 1.65 V | 1.650 V | agrees |
| Maximum and minimum of RX+ | 2.9 V / 0.4 V | 2.900 V / 0.400 V | agrees (1.0 V above V<sub>T+</sub> 1.9 V, 0.8 V below V<sub>T−</sub> 1.2 V) |

</details>

## Sources

- Original work. The numbers of the 74HC14 (thresholds, propagation delay) are interpolated to 3.3 V from the typical values at 2.0 V and 4.5 V in the Nexperia datasheet and the [TI 74HC14 datasheet (SN74HC14, SCLS085)](https://www.ti.com/lit/ds/symlink/sn74hc14.pdf)
  (the datasheets have no values at 3.3 V; **check on the real part**)
- IEEE 802.3-2022 Clause 14 — 14.3.1.3.1 (receive amplitude and squelch), 14.4 (MDI pin assignment)
- The text of 5-1 and 5-2
- See also: [10BASE-T (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/10BASE-T), [Link pulse (Wikipedia)](https://en.wikipedia.org/wiki/Link_pulse), [Schmitt trigger (Wikipedia)](https://en.wikipedia.org/wiki/Schmitt_trigger)
