---
book: circuits
chapter: 10
id: 10-15
title: Gates Made from Transistors (RTL / DTL)
tier: 200
source: 自作
era: 古
ja: 6f33344cd10d752d0db461c9ce9712d38309dfdd
---

# 10-15 Gates Made from Transistors (RTL / DTL)

Inside the 74HC gates used in 10-1 is CMOS (pairs of P and N MOSFETs), but logic ICs started with
**RTL** (Resistor-Transistor Logic), made only of transistors and resistors. Next came **DTL** (Diode-Transistor Logic), which takes its inputs through diodes,
and that led to TTL (the origin of the 74 series). Both are classics from the nineteen-sixties and nobody builds them from parts today, but
they let you check by hand what the words in a logic IC datasheet mean: "threshold", "noise margin", "an input sources current".

In this exercise, a 2-input RTL NOR made from 2SC1815s and resistors and a 2-input DTL NAND made from 1N4148s and a 2SC1815 are built on the same breadboard.
The same inputs A and B go to both, and the truth tables are compared, along with the voltage at which the output switches when an input is raised slowly (the threshold).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/circuit/15-rtl-dtl.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RTL NOR (top), DTL NAND (bottom), A and B go to both
parts:
  A: port 1,4 in
  Rb1: resistor 2,4 4,4 10k
  Q1: npn 5,4
  GQ1: ground 5,5
  B: port 1,6.5 in
  Rb2: resistor 2,6.5 4,6.5 10k
  Q2: npn 9,4
  GQ2: ground 9,5
  VCC: vcc 7,1 5V
  Rc1: resistor 7,1 7,2.5 1k
  NOR: port 12,2.5 out
  A: port 1,9 in
  D1: diode 4,9 2,9
  B: port 1,11 in
  D2: diode 4,11 2,11
  VCC: vcc 4,7.5 5V
  R1: resistor 4,7.5 4,9 4.7k
  D3: diode 4,10 6,10
  D4: diode 6,10 8,10
  Rbd: resistor 8,10 8,12 10k
  GRbd: ground 8,12
  Q3: npn 10,10
  GQ3: ground 10,11
  VCC: vcc 10,7.5 5V
  Rc2: resistor 10,7.5 10,9 1k
  NAND: port 12,9 out
wires:
  - 1,4 -- 2,4
  - 1,6.5 -- 2,6.5
  - 4,4 |- Q1.B
  - Q1.E -- 5,5
  - 4,6.5 -- 8,6.5
  - 8,6.5 |- Q2.B
  - Q2.E -- 9,5
  - Q1.C -- 5,2.5 -- 7,2.5
  - 7,2.5 -- 9,2.5
  - Q2.C -- 9,2.5
  - 9,2.5 -- 12,2.5
  - 1,9 -- 2,9
  - 1,11 -- 2,11
  - 4,9 -- 4,10
  - 4,10 -- 4,11
  - 8,10 |- Q3.B
  - Q3.E -- 10,11
  - 10,9 -- Q3.C
  - 10,9 -- 12,9
notes:
  - text 4.3,9.5 blue left: P
style:
  grid: on
  pitch: 1.2
```

</details>

- **RTL NOR**: A and B go to the bases of Q1 and Q2 through Rb1 and Rb2 (10 kΩ) respectively. The collectors are shared and go to 5 V through Rc1 (1 kΩ).
  If either input is H (5 V), that transistor turns on and pulls the output down to about 0.1 V. Only when both are L is the output H.
  The base current when on is (5 V − 0.7 V) ÷ 10 kΩ = 0.43 mA, and the collector current is 5 V ÷ 1 kΩ = 5 mA.
  An hFE of 12 is enough to saturate it, so the 2SC1815 (hFE 70 or more) has plenty
- **DTL NAND**: the inputs are the cathodes of diodes D1 and D2. The node P, where the anodes are joined, is pulled up to 5 V by R1 (4.7 kΩ).
  If either input is L, the current of R1 flows out through that diode into the input, and P is about 0.55 V.
  Between P and the base of Q3 there are three forward voltages in series, D3, D4 and the base-emitter junction of Q3, so Q3 is off and the output is H
- If both inputs are H, D1 and D2 are reverse biased and cut off, and the current of R1 flows through D3 and D4 into the base of Q3. P is about 1.8 V, the base current is about 0.6 mA, Q3 saturates and the output is L.
  Rbd (10 kΩ) is the resistor that drains the base charge when Q3 turns off
- A DTL input **sources** current when it is L (0.47 mA per input when A and B are both L). The IC that drives the L must be able to sink this current.
  This is the same idea as the "input L current I<sub>IL</sub>" of TTL
- In Fig. 1, terminals with the same name, A and B, are connected (one pair of inputs goes to both gates)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/breadboard/15-rtl-dtl.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (top RTL NOR, bottom DTL NAND)
board: half
parts:
  AD:
    type: device
    at: bottom
    label: AD3 Wavegen, Scope, Supplies
    pins: [1+, W1, W2, 2+, 1-, 2-, GND, V+]
  Q1: transistor c4 c5 c6 2SC1815
  Q2: transistor c18 c17 c16 2SC1815
  Rb1: resistor d10 d6 10k cap=above
  Rb2: resistor d12 d16 10k cap=above
  Rc1: resistor e17 e21 1k cap=above
  D1: diode i14 i10
  D2: diode g14 g12
  R1: resistor j14 +b14 4.7k
  D3: diode h14 h17
  D4: diode g17 g20
  Rbd: resistor j20 -b20 10k
  Q3: transistor i22 i21 i20 2SC1815 cap=right
  Rc2: resistor g21 g25 1k cap=above
wires:
  - AD.V+ -- +b29 red
  - AD.GND -- -b28 black
  - +b30 -- +t30 red
  - -b30 -- -t30 black
  - a4 -- -t4 black
  - a18 -- -t18 black
  - a5 -- a17 orange
  - a21 -- +t21 red
  - e10 -- f10 yellow
  - e12 -- f12 green
  - e5 -- f5 white
  - j22 -- -b22 black
  - j25 -- +b25 red
  - AD.W1 -- j10 yellow
  - AD.W2 -- j12 green
  - AD.2+ -- j21 blue
  - AD.1+ -- j5 white
  - AD.1- -- -b26 black
  - AD.2- -- -b27 black
```

</details>

- The power supply is V+ (5 V) of Supplies on the AD3, fed into the bottom rails and joined to the top rails at column 30 on the right end
- Input A is column 10 and B is column 12. The lower block receives W1 and W2 of the AD3, and yellow and green wires across the center gap carry them to the upper block as well
- Top (RTL): Q1 is at columns 4 to 6 (E, C, B, flat face toward you), and Q2 at columns 16 to 18, plugged with the flat face away from you (so the order is B, C, E).
  Rb1 runs from column 10 to column 6 (B of Q1), and Rb2 from column 12 to column 16 (B of Q2). The two emitters (columns 4 and 18) go to the top blue rail.
  An orange wire joins the two collectors (columns 5 and 17), which go to +5 V through Rc1 (columns 17 to 21) and a red wire. The NOR output is column 5, brought down across the center gap by a white wire
- Bottom (DTL): P is column 14. D1 runs from column 14 to column 10 (A) and D2 from column 14 to column 12 (B), with the stripe (cathode) on the input side. R1 (4.7 kΩ) runs from column 14 to the bottom red rail.
  Through D3 (column 14→17) and D4 (column 17→20), column 20 is the base of Q3. Rbd runs from column 20 to the bottom blue rail.
  Q3 is at columns 20 to 22 (flat face away from you, B, C, E). E (column 22) goes to the blue rail; C (column 21) is the NAND output and goes to +5 V through Rc2 (columns 21 to 25) and a red wire
- Plug 1+ of the AD3 into NOR (column 5) and 2+ into NAND (column 21). To watch with Logic (Fig. 4), plug DIO0 to DIO3 into A (column 10), B (column 12), NOR (column 5) and NAND (column 21) (left out of Fig. 2)
- The current is at most 5 mA each in Rc1 and Rc2, just under 1 mA in R1 and just under 1 mA in the bases, about 12 mA in total. This is within the breadboard limits and within Supplies on the AD3.
  W1 and W2 each supply less than 1 mA (0.43 mA into Rb and 0.47 mA from the DTL input), within what Wavegen can supply (about 10 mA)

## Instrument settings

The instruments are Supplies, Wavegen (inputs A and B), Scope and Logic on the AD3. Make W1 and W2 square waves whose frequencies differ by a factor of 2,
and the 4 combinations of (A, B) each appear once every 2 ms, laying out the truth table on one screen.

| Item | Value |
| --- | --- |
| Supplies | V+ at 5 V |
| W1 (A) | Square, 1 kHz, Amplitude 2.5 V, Offset 2.5 V (0 to 5 V) |
| W2 (B) | Square, 500 Hz, 0 to 5 V. Synchronized with W1 (Synchronized in Wavegen) |
| CH1 (1+) | NOR. 2 V/div, 0 V half a division above the center |
| CH2 (2+) | NAND. 2 V/div, 0 V 3.5 divisions below the center (to separate the two traces up and down) |
| Time | 500 µs/div. Trigger on the falling edge of CH2 (NAND) at 2.5 V (where A and B rise together), trigger point one division from the left |
| Cursors | X1 = 0.25 ms (A = B = 1), X2 = 1.75 ms (A = B = 0) |
| Logic | DIO0 to 3 on A, B, NOR, NAND. Sample rate 1 MHz, 250 µs/div |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/scope/15-rtl-dtl.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 NOR (CH1, top) and NAND (CH2, bottom) (calc.)
time: 500us/div
trigger: ch2 falling 2.5V at -4div
ch1: {wave: pulse 500Hz 2.45V offset 2.55V duty 25% | delay 1.5ms, range: 2V/div, position: 0.5div}
ch2: {wave: pulse 500Hz 2.455V offset 2.545V duty 75% | delay 500us, range: 2V/div, position: -3.5div}
cursors: [250us, 1.75ms]
measure: [vmax, vmin, duty]
```

</details>

- Fig. 3 is the ideal waveform made by calculation (the L of 0.1 V is the LTspice value). At the trigger point (0 ms) A and B rise together.
  From 0 to 0.5 ms A = B = 1, from 0.5 to 1 ms A = 0 and B = 1, from 1 to 1.5 ms A = 1 and B = 0, and from 1.5 to 2 ms A = B = 0
- CH1 (NOR, top) is 5 V only from 1.5 to 2 ms, a duty cycle of 25 %. CH2 (NAND, bottom) is 0.1 V only from 0 to 0.5 ms, a duty cycle of 75 %
- It cannot be seen on the time axis of Fig. 3 (0.5 ms per division), but the rising edge of the RTL and DTL outputs is set by Rc (1 kΩ) and the capacitance of the wiring and probe,
  and is slower than the falling edge (where the transistor pulls). They are slower than the 74HC because the output is pulled up by this resistor

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/logic/15-rtl-dtl.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 The 4 combinations of A, B with NOR, NAND (calc.)
device: ad3
time: 250us/div
sample: 1MHz
signals:
  A:    dio0 clock 1kHz
  B:    dio1 clock 500Hz
  NOR:  dio2 edges 0s=0 1.5ms=1 2ms=0
  NAND: dio3 edges 0s=0 500us=1 2ms=0
cursors: [250us, 1.75ms]
trigger: B rising at 0s
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1, Q2, Q3 | NPN transistor | 2SC1815 (TO-92) × 3 |
| D1 to D4 | Small-signal diode | 1N4148 × 4 |
| Rb1, Rb2, Rbd | Resistor (1/4 W) | 10 kΩ × 3 |
| Rc1, Rc2 | Resistor (1/4 W), collector load | 1 kΩ × 2 |
| R1 | Resistor (1/4 W), DTL pull-up | 4.7 kΩ |
| — | Power supply, signal source and instruments | Analog Discovery 3 |

The power in Rc1 and Rc2 is 5 V × 5 mA = 25 mW when the output is L, less than half of 1/4 W.

## Values to check

| A | B | NOR (RTL) | NAND (DTL) |
| --- | --- | --- | --- |
| 0 | 0 | H (5.0 V) | H (5.0 V) |
| 0 | 1 | L (0.10 V) | H (5.0 V) |
| 1 | 0 | L (0.10 V) | H (5.0 V) |
| 1 | 1 | L (0.07 V) | L (0.09 V) |

| Item | RTL NOR (B = 0) | DTL NAND (B = 1) |
| --- | --- | --- |
| Input at which the output falls below 2.5 V (threshold) | 0.76 V | 1.03 V |
| Input L noise margin (threshold − output L of 0.1 V) | about 0.66 V | about 0.94 V |
| Current the input sources when it is L | 0 (the input goes to the base through a resistor) | about 0.9 mA (when only one input is L) |

- The thresholds are LTspice values (section below). Make W1 a triangle wave (100 Hz, 0 to 2 V), and make W2 a DC of 0 V for the NOR or 5 V for the NAND;
  then XY mode in Scope (W1 horizontal, CH1 or CH2 vertical) measures the transfer characteristic (the numbers in the table above)
- The RTL threshold is set by the forward voltage of one base-emitter junction (0.6 to 0.7 V), so it is close to the L output (0.1 V).
  Being easily upset by noise is the weakness of RTL. In DTL the threshold rises by the diode stages between P and the base.
  D3 and D4 are there to add those stages
- The threshold of the 74HC (10-9) is around 1.7 to 2.8 V at 5 V. Modern CMOS puts the threshold near the middle of the supply to keep wide margins on both sides

## Verification with LTspice

`sim/15-rtl-dtl.cir` solves the 4 input combinations with .op, and `sim/15-rtl-dtl-sweep.cir` solves the transfer characteristic with A swept from 0 to 5 V.
The 2SC1815 and the 1N4148 use the same approximate models as the other exercises (assumption).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| NOR output for (A, B) = (0,0) / (0,1) / (1,0) / (1,1) | H / L / L / L | 5.00 / 0.099 / 0.099 / 0.069 V | Agrees |
| NAND output (same order) | H / H / H / L | 5.00 / 5.00 / 5.00 / 0.092 V | Agrees |
| RTL base current (input H) | 0.43 mA | 0.430 mA | Agrees |
| DTL P (both H) and base current | about 1.8 V, about 0.6 mA | 1.84 V, 0.601 mA | Agrees |
| DTL P (input L) | about 0.55 V | 0.551 V | Agrees |
| Current sourced by one DTL input (both L) | 0.47 mA | 0.473 mA | Agrees |
| NOR threshold (output 2.5 V) | 0.76 V | 0.763 V | Agrees |
| NAND threshold (output 2.5 V) | 1.03 V | 1.034 V | Agrees |

</details>

The hand estimate (0.65 V for each diode and the base-emitter junction, giving a DTL threshold of 1.3 V) is higher than LTspice, because at small currents
the forward voltage drops into the 0.5 V range. Near the threshold the current is small, so counting 0.65 V per stage misses.

## Sources

Original work.

See also: [Resistor–transistor logic (Wikipedia)](https://en.wikipedia.org/wiki/Resistor%E2%80%93transistor_logic), [Diode–transistor logic (Wikipedia)](https://en.wikipedia.org/wiki/Diode%E2%80%93transistor_logic), [1N4148 datasheet](https://www.vishay.com/docs/81857/1n4148.pdf)
