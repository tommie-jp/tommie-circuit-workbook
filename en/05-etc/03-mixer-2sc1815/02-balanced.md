---
book: etc
chapter: 3
id: 3-2
title: A differential-pair mixer — canceling RF with a 2SC1815 differential pair and a current mirror
tier: 300
source: 自作
board: BB
ja: 3f0694f7e28481d3536060632ac5cc18729a9e3e
---

# 3-2 A differential-pair mixer — canceling RF with a 2SC1815 differential pair and a current mirror

The one-transistor mixer of 3-1 put RF and LO out at the collector as they were, along with the IF.
This exercise uses three 2SC1815s: **the LO switches a differential pair and RF goes into the current source below it**.
Taking the **difference** of the currents of the two collectors **cancels the RF** (the LO remains).
A **PNP current mirror** (two 2SA1015s) combines the difference into one output, which goes through the same tuned circuit, ceramic filter and 50 Ω IF OUT as in 3-1. **No transformer is used.**
This makes the "balanced" idea of [9-12](../../01-circuits/09-rf/12-balanced-mixer.md), which makes only the sum and difference by multiplication, visible with transistors.
It is half of a Gilbert cell (the inside of the SA612 and similar ICs).

> [!WARNING]
> The characteristics are **from simulation only** and have **not been measured on hardware**. The 2SC1815 model is the same stand-in model as in 3-1, and the 2SA1015 is also a stand-in model made from rough figures.
> The left and right halves of the model are exactly identical, so the depth of cancellation **comes out deeper than on the real part** ("Cautions").

What we look at is the frequency components, so the screen is a spectrum analyzer screen, not an oscilloscope.

## Specifications

| Item | Value |
| --- | --- |
| RF | 0.53–1.6 MHz (medium wave). 50 Ω. Goes into **the base of the current source (Q3)** |
| LO | RF + 455 kHz (0.985–2.055 MHz). 50 Ω. **0 dBm (0.32 V<sub>p</sub>) is the standard.** Goes into **the base of Q1**. Sine wave |
| IF | 455 kHz. 50 Ω. A current mirror combines the difference into one line, which goes through the same tuned circuit, ceramic filter and L network as in 3-1 |
| Power supply | 5 V (single supply). Current about 1.45 mA (no signal) |
| Transistors | 2SC1815 × 3 (Q1, Q2 are the differential pair, Q3 the current source), 2SA1015 × 2 (Q4, Q5 are the current mirror) |

## Why taking the difference makes RF disappear

The emitters of Q1 and Q2 connect to the collector of Q3. Q3 acts as a current source that passes a current proportional to RF, I<sub>T</sub> = I<sub>0</sub> + i<sub>rf</sub>.
Q1 and Q2 divide I<sub>T</sub> left and right according to the LO voltage, and **the difference current** is I<sub>T</sub> · tanh(v<sub>lo</sub> / 2 V<sub>T</sub>).
With a large LO, tanh approaches a ±1 square wave (**the LO switches the current**).

- **The i<sub>rf</sub> term**: i<sub>rf</sub> × (±1 square wave). The sign of RF flips with the period of the LO, so only **the sum and difference frequencies** (f<sub>LO</sub> ± f<sub>RF</sub>) come out. **RF itself does not.** With the single transistor of 3-1, RF came out
- **The I<sub>0</sub> term**: I<sub>0</sub> × (±1 square wave). **The odd harmonics of the LO come out as they are.** Taking the difference does not remove the LO

So a single-balanced mixer removes **only one of RF and LO**. This circuit is the kind that removes RF. To remove both, use a **double-balanced** mixer with two differential pairs (a Gilbert cell, 6 transistors).

### Combining the difference into one line — the current mirror

The difference current comes out split between the two collectors. With a PNP current mirror (Q4, Q5) as the load of the two collectors,
Q4 takes the current of Q1, and Q5 pushes the same current into the collector side of Q2. The current that flows out of the collector of Q2 (the mirror output) is
**the current of Q1 − the current of Q2**, the difference itself. The IF is twice as large (+6 dB) as when one side alone is taken, and RF stays canceled.

## Comparing output methods and choosing one

Output methods without a transformer were compared on the stand-in model, each connected to the same output circuit (tuned circuit, R7, ceramic filter, 50 Ω).
RF −30 dBm, LO 0 dBm, source 0 Ω. The gain is the power at IF OUT (50 Ω) ÷ the available power of RF.
RF and LO are values compared with the IF before the filter (where the signal is taken out). To reproduce: `sim/diff_output.py` (results in `sim/diff_output.json`).

| Output method | Conversion gain | RF (relative to IF) | LO (relative to IF) | Supply current |
| --- | --- | --- | --- | --- |
| tuned circuit on one collector (the other 3.3 kΩ) | −20.7 dB | −4 dB (not canceled) | +26 dB | 1.33 mA |
| one collector with 1.5 kΩ, straight into the filter | −21.8 dB | +9 dB | +43 dB | 1.33 mA |
| two collectors (3.3 kΩ each) combined by one more differential pair | −41.9 dB | +8 dB | +67 dB | 2.99 mA |
| PNP current mirror (no tuned circuit) | −15.8 dB | −15 dB | +44 dB | 1.46 mA |
| **PNP current mirror + tuned circuit** | **−15.5 dB** | **−37 dB** | **+26 dB** | **1.45 mA** |
| the above plus **the 470 Ω at the emitter of Q3 split into 47 Ω + 430 Ω (bypassed by 1 µF)** (the circuit of this exercise) | **+0.3 dB** | **−36 dB** | **+10 dB** | **1.45 mA** |

- **One side only** does not use the difference, so RF does not disappear. Going straight into 1.5 kΩ leaves RF and LO even larger, since there is no tuned circuit
- **One more differential pair**: the LO that remains uncanceled (several volts between the two collectors) drives the second stage to its limits, and almost no IF comes out
- **The current mirror** combines the difference into one line, so RF disappears. But without a tuned circuit, the LO swings the mirror output over 2.0–4.6 V, Q2 and Q5 come close to saturation, and the cancellation becomes shallower, −15 dB. **Adding a tuned circuit (LT and CTK to GND, with CT blocking DC) attenuates the LO away from 455 kHz, and the cancellation returns to −37 dB**
- The gain is small, −15 dB, because the 470 Ω at the emitter of Q3, where RF goes in, acts as negative feedback, and the ratio that converts RF voltage to current (about 2 mS) is small.
  **Bypassing 430 Ω of the 470 Ω with 1 µF** and leaving only 47 Ω raises it by 16 dB (+0.3 dB). The DC current does not change (0.79 mA). In exchange, the input 1 dB compression point is about −13 dBm (with 470 Ω left as it is, even 0 dBm loses only 0.1 dB)

**The current mirror + tuned circuit + split RE was chosen.** It needs no transformer, and the parts are only 2SC1815s, 2SA1015s and leaded resistors, capacitors and inductors, all easy to get.
The gain hardly changes (±0.2 dB) with the LO level (−5 to +16 dBm) or the LO source impedance (0 Ω or 50 Ω).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/03-mixer-2sc1815/circuit/02-balanced.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 01 Differential-pair mixer, current mirror, IF 455 kHz
parts:
  VDD:  vcc 16,2 5V
  C6:   capacitor 4,3 4,5 100n
  C7:   ecap 6,3 6,5 10u
  RL1:  resistor 9,4 9,6 10k
  RL2:  resistor 9,13 9,15 10k
  LO:   port 2,12
  R3:   resistor 4,12 4,14 51
  C2:   capacitor 5,12 7,12 10n
  RM1:  resistor 13,4 13,6 220
  RM2:  resistor 19,4 19,6 220
  Q4:   pnp 13,8 mirror
  Q5:   pnp 19,8
  Q1:   npn 13,13
  Q2:   npn 19,13 mirror
  VDD:  vcc 26,18 5V
  RR1:  resistor 26,19 26,21 10k
  RR2:  resistor 26,23 26,25 10k
  C9:   capacitor 28,23 28,25 100n
  RBT:  resistor 22,4 22,6 15k
  RBB:  resistor 24,13 24,15 27k
  CT:   capacitor 31,11 31,13 100n
  LT:   inductor 31,15 31,17 220u
  CTK:  capacitor 34,15 34,17 560p
  C4:   capacitor 35,11 37,11 10n
  R7:   resistor 38,11 38,13 2k
  FL1:  ceramic-filter 41,11 455kHz
  C5:   capacitor 45,11 45,13 1.2n
  L2:   inductor 45,11 48,11 100u
  IF:   port 50,11
  Q3:   npn 16,19
  VDD:  vcc 11,16 5V
  RB1:  resistor 11,17 11,19 82k
  RB2:  resistor 11,21 11,23 22k
  RF:   port 2,20
  R1:   resistor 4,20 4,22 51
  C1:   capacitor 5,20 7,20 10n
  RE1:  resistor 16,21 16,22 47
  RE2:  resistor 16,23 16,25 430
  CE:   capacitor 18,23 18,25 1u
  G1:   ground 4,5
  G2:   ground 6,5
  G3:   ground 9,15
  G4:   ground 4,14
  G5:   ground 26,25
  G6:   ground 28,25
  G7:   ground 11,23
  G8:   ground 4,22
  G9:   ground 16,25
  G10:  ground 18,25
  G11:  ground 24,15
  G12:  ground 31,17
  G13:  ground 34,17
  G14:  ground 38,13
  G15:  ground 41,13
  G16:  ground 45,13
wires:
  - 4,3 -- 6,3 -- 9,3 -- 13,3 -- 16,3 -- 19,3 -- 22,3
  - 16,2 -- 16,3
  - 9,3 -- 9,4
  - 13,3 -- 13,4
  - 19,3 -- 19,4
  - 22,3 -- 22,4
  - 13,6 -- Q4.E
  - 19,6 -- Q5.E
  - Q4.B -- 16,8 -- Q5.B
  - Q4.C -- 13,10 -- Q1.C
  - 13,10 -- 16,10 -- 16,8
  - Q5.C -- 19,11 -- Q2.C
  - 9,6 -- 9,13
  - 2,12 -- 4,12 -- 5,12
  - 7,12 -- 9,13 -- Q1.B
  - 26,18 -- 26,19
  - 26,21 -- 26,22 -- 26,23
  - 26,22 -- 28,22 -- 28,23
  - Q2.B -- 21,13 -- 21,22 -- 26,22
  - 19,11 -- 22,11
  - 24,11 -- 31,11 -- 35,11
  - 22,6 -- 22,11
  - 22,11 -- 24,11 -- 24,13
  - 31,13 -- 31,15 -- 34,15
  - 37,11 -- 38,11 -- FL1.IN
  - FL1.GND -- 41,13
  - FL1.OUT -- 45,11
  - 48,11 -- 50,11
  - Q1.E -- 13,16
  - Q2.E -- 19,16
  - 13,16 -- 16,16 -- 19,16
  - 16,16 -- Q3.C
  - 11,16 -- 11,17
  - 11,19 -- 11,20 -- 11,21
  - 2,20 -- 4,20 -- 5,20
  - 7,20 -- 11,20
  - 11,20 -| Q3.B
  - Q3.E -- 16,21
  - 16,22 -- 16,23
  - 16,22 -- 18,22 -- 18,23
notes:
  - text 2,10 small left: "LO IN 50Ω"
  - text 2,11 small blue left: "0 dBm (0.32 Vp)"
  - text 2,18 small left: "RF IN 50Ω"
  - text 2,19 small blue left: "-30 dBm (10 mVp)"
  - text 50,9 small left: "IF OUT 50Ω"
  - text 50,10 small blue left: "-29.7 dBm (10.4 mVp) at RF -30 dBm"
  - text 25,9 small blue left: "DC 3.23 V (mirror output)"
  - text 16,5 small blue center: "IC 0.39 mA each"
  - text 17,17 small blue left: "tail 1.88 V"
  - text 3,24 small blue left: "Q3 B 1.00 V, E 0.37 V, IC 0.79 mA"
  - text 35,14 small left: "LT, CTK tuned to about 454 kHz"
style:
  pitch: 1.2
```

</details>

RF at the lower left goes through C1 into the base of Q3. The emitter of Q3 has RE1 (47 Ω) and RE2 (430 Ω) in series, and only RE2 is bypassed by CE (1 µF). For DC it is a current source of about 0.79 mA through 477 Ω,
and for AC (RF) the negative feedback is only 47 Ω. The emitters of Q1 and Q2 connect to the collector of Q3 (the tail). LO goes into the base of Q1 through C2, and the base of Q2 is taken **to GND for AC** by C9.
Both bases sit at 2.5 V on two 10 kΩ resistors each (the left and right dividers have the same values).
The load of the two collectors is a PNP current mirror (Q4, Q5, with 220 Ω at each emitter). Q4 is the side with base and collector joined, and it takes the current of Q1.
The mirror output (the collectors of Q2 and Q5) sits at 3.2 V DC on RBT and RBB (15 kΩ, 27 kΩ), and LT and CTK (220 µH, 560 pF, about 454 kHz) behind CT (100 nF) send everything except 455 kHz to GND.
Everything from C4 on (R7, FL1, C5, L2) is the same as in 3-1. The blue numbers are the operating point and signal levels found by analysis.

### Four design points

- **Match the values of the left and right parts.** The base dividers of Q1 and Q2 (10 kΩ each) and the 220 Ω at the emitters of the mirror (RM1, RM2) are **pairs of the same value**.
  Use 1 % parts for RM1 and RM2: if one is 4.5 % off (220 Ω and 230 Ω), the cancellation becomes shallower, from −36 dB to −32 dB (analysis)
- **Put 220 Ω at the emitters of the mirror.** This suppresses the difference in V<sub>BE</sub> between the two 2SA1015s. Changing the size of Q5 by 5 % did not change the gain or the cancellation (analysis)
- **Set the DC level of the mirror output with a resistor divider.** The mirror output is high impedance, so unless its level is fixed, Q2 or Q5 saturates.
  The 3.2 V of RBT and RBB leaves more than 1 V of margin for both Q2 (tail at 1.9 V) and Q5 (emitter at 4.9 V)
- **Split RE to raise the RF gain.** Left at 470 Ω, the conversion gain is only −15 dB (the comparison above). This reduces only the AC negative feedback without changing the DC current

## Parts

| Part | Value | Note |
| --- | --- | --- |
| Q1, Q2, Q3 | 2SC1815 (GR or Y) | NPN. Q1 and Q2 are **two with hFE as close as possible** (pick from the same bag) |
| Q4, Q5 | 2SA1015 (GR or Y) | PNP. Current mirror. Pick from the same bag. As with the 2SC1815, with the flat face toward you the pins are E, C, B from the left |
| R1 | 51 Ω | 50 Ω termination of RF IN (in parallel with the port) |
| R3 | 51 Ω | 50 Ω termination of LO IN (in parallel with the port) |
| RB1 | 82 kΩ | base divider of Q3 (upper) |
| RB2 | 22 kΩ | base divider of Q3 (lower) |
| RE1 | 47 Ω | emitter of Q3 (the unbypassed side). Sets the RF gain |
| RE2 | 430 Ω | emitter of Q3 (the side bypassed by CE). Sets the current together with RE1 |
| CE | 1 µF | bypass of RE2 (ceramic) |
| RL1, RL2 | 10 kΩ | base divider of Q1 (upper, lower). 2.5 V |
| RR1, RR2 | 10 kΩ | base divider of Q2 (upper, lower). 2.5 V |
| RM1, RM2 | 220 Ω | emitters of the current mirror. **Two 1 % parts of the same value** |
| RBT | 15 kΩ | DC divider of the mirror output (upper) |
| RBB | 27 kΩ | DC divider of the mirror output (lower). 3.2 V |
| CT | 100 nF | DC blocking of the tuned circuit (ceramic) |
| LT | 220 µH | 455 kHz tuning (in parallel with CTK; the same part as L1 of 3-1) |
| CTK | 560 pF | 455 kHz tuning (C0G / NP0) |
| R7 | 2 kΩ | termination of the ceramic filter input |
| R8 | 51 Ω | **for measurement**. 50 Ω load on IF OUT (outside the schematic; only in the breadboard figure) |
| C1, C2 | 10 nF | DC blocking for RF and LO (ceramic) |
| C4 | 10 nF | IF to the filter (DC blocking) |
| C5 | 1.2 nF | output matching (shunt; C0G / NP0) |
| C9 | 100 nF | takes the base of Q2 to GND for AC (ceramic) |
| C6 | 100 nF | power supply decoupling (ceramic) |
| C7 | 10 µF 16 V | power supply decoupling (electrolytic; + to the supply side) |
| L2 | 100 µH | output matching (series) |
| FL1 | SFU455B (455 kHz ceramic filter) | **input and output assumed to be 1.5 kΩ** (as in 4-1 and 3-1; to be checked by measurement) |
| Power supply | 5 V | the default supply |

## Wiring diagram

The highest frequency is 2.055 MHz, within the upper limit of the breadboard (3 MHz). The current is about 1.5 mA.
The board is `full` (63 columns). The AD3 sits at the bottom and connects the power supply, W1 (RF), W2 (LO), CH1 (IF OUT) and CH2 (the mirror output).
The 5 transistors are lined up in the upper half (row c): from the left Q4 (PNP), Q1, Q2, Q5 (PNP) and Q3.
**The emitters of the two mirror transistors (Q4, Q5) are fed from the top + rail through 220 Ω** (the top + rail is joined to the bottom + rail by a red wire at column 1).
Q2 and Q5 are inserted with E, C, B reversed left to right (flat face away from you), so the layout is symmetric.
The 455 kHz tuned circuit (CT, LT, CTK) is at the upper right, and everything from the filter on (C4, R7, FL1, C5, L2, R8) at the lower right.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/03-mixer-2sc1815/breadboard/02-balanced.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 02 Built on a breadboard (with AD3 W1, W2, CH1, CH2)
board: full
parts:
  Q4: transistor c4(E) c5(C) c6(B) 2SA1015
  Q1: transistor c9(B) c10(C) c11(E) 2SC1815
  Q2: transistor c15(E) c16(C) c17(B) 2SC1815
  Q5: transistor c20(B) c21(C) c22(E) 2SA1015
  Q3: transistor c29(B) c30(C) c31(E) 2SC1815
  RM1: resistor b2 b4 220
  RM2: resistor e22 f22 220 cap=right
  R3: resistor h2 h4 51
  C2: capacitor/ceramic i2 i9 10n
  RL1: resistor g9 g6 10k
  RL2: resistor h9 h11 10k
  RR1: resistor g17 g15 10k
  RR2: resistor h17 h19 10k
  C9: capacitor/ceramic i17 i19 100n
  RBT: resistor g21 g23 15k
  RBB: resistor i21 i24 27k
  RB1: resistor g29 g26 82k
  RB2: resistor h29 h27 22k
  C1: capacitor/ceramic i29 i38 10n
  R1: resistor h38 h40 51
  RE1: resistor g31 g33 47
  RE2: resistor h33 h36 430
  CE: capacitor/ceramic f33 f36 1u
  C6: capacitor/ceramic g43 g46 100n
  C7: capacitor/electrolytic i43 i46 10u v=16V
  CT: capacitor/ceramic c47 c50 100n
  LT: inductor b50 b53 220u
  CTK: capacitor/ceramic d50 d53 560p
  C4: capacitor/ceramic i47 i51 10n
  R7: resistor g51 g49 2k
  FL1: sip3 @ f51 SFU455B
  C5: capacitor/ceramic i53 i55 1.2n
  L2: inductor h53 h58 100u
  R8: resistor g58 g60 51
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [W2, V+, GND, W1, 2+, 1+, 1-, 2-]
wires:
  - AD.V+ -- +b8 red
  - AD.GND -- -b10 black
  - +b1 -- +t1 red
  - +t2 -- a2 red
  - +b22 -- j22 red
  - -b4 -- j4 black
  - +b6 -- j6 red
  - -b11 -- j11 black
  - +b15 -- j15 red
  - -b19 -- j19 black
  - +b23 -- j23 red
  - -b24 -- j24 black
  - +b26 -- j26 red
  - -b27 -- j27 black
  - -b36 -- j36 black
  - -b40 -- j40 black
  - +b43 -- j43 red
  - -b46 -- j46 black
  - d5 -- d6 green
  - b6 -- b10 brown [v-10, h80]
  - a6 -- a20 green
  - d16 -- d21 brown [h100]
  - d11 -- d15 purple
  - b15 -- b30 purple [v-10, h300]
  - e9 -- f9 blue
  - e17 -- f17 blue
  - e21 -- f21 orange
  - e29 -- f29 blue
  - e31 -- f31 gray
  - a21 -- a47 orange
  - e47 -- f47 orange
  - -b63 -- -t63 black
  - -t53 -- a53 black
  - -b49 -- j49 black
  - -b52 -- j52 black
  - -b55 -- j55 black
  - -b60 -- j60 black
  - AD.W2 -- j2 green
  - AD.2+ -- j47 orange
  - AD.1+ -- j58 orange
  - AD.1- -- -b61 black
  - AD.2- -- -b62 black
  - AD.W1 -- j38 yellow
style:
  text-size: 10
```

</details>

- Power: V+ of the AD3 (5 V from Supplies) goes in red to +b8 and GND in black to -b10. The bottom + rail is joined to the top + rail by a red wire at column 1, and the bottom − rail to the top − rail by a black wire at column 63
- A red wire goes from the top + rail down to column 2 (RM1). RM2 stands across the gap at column 22, the emitter of Q5 (e22–f22), and a red wire takes the lower half of column 22 to the bottom + rail (so as not to cross the orange wire running along row a). Wires go to the bottom + rail from columns 6, 15, 22, 23, 26 and 43, and to the − rail from columns 4, 11, 19, 24, 27, 36, 40, 46, 49, 52, 55 and 60
- Q4 (c4–c6): C and B are joined by a short green wire (d5–d6) (making it a diode). C goes by the brown wire (b6–b10) to C of Q1, and B by the green wire (a6–a20) to B of Q5
- Q1 (c9–c11), Q2 (c15–c17): the two emitters are joined by the purple wire (d11–d15) and go by the purple wire (b15–b30, running between rows a and b) to C of Q3. B of Q1 (column 9) and B of Q2 (column 17) go by blue wires to the lower half
- Q5 (c20–c22): C (column 21) and C of Q2 (column 16) are joined by the brown wire in row d (d16–d21) (**the mirror output**). Column 21 goes by orange wires to the lower half (RBT, RBB) and along row a at the top to column 47 (CT, C4)
- Q3 (c29–c31): B goes by a blue wire to the lower half of column 29 and E by a gray wire to the lower half of column 31. RE1 (columns 31–33), RE2 (columns 33–36), CE (f33–f36)
- RF (yellow): W1 to j38. R1 (51 Ω) goes from column 38 to GND at column 40. C1 goes in row i from column 38 to column 29 (the base of Q3)
- LO (green): W2 to j2. R3 (51 Ω) goes from column 2 to GND at column 4. C2 goes in row i from column 2 to column 9 (the base of Q1)
- Outputs (orange): 1+ of CH1 to j58 (IF OUT, top of R8) and 2+ of CH2 to j47 (the mirror output). 1− and 2− (black) to -b61 and -b62
- FL1 plugs into f51 (IN), f52 (GND) and f53 (OUT). R8 (51 Ω) is the 50 Ω load of IF OUT (the AD3 input is 1 MΩ). It is a part on the instrument side, outside the schematic
- Read the resistor values in the wiring diagram from the parts list and the table below (the text in the figure tends to overlap)

The holes of the parts are as follows.

| Part | Holes | Part | Holes |
| --- | --- | --- | --- |
| Q4 | c4 (E) c5 (C) c6 (B) | RB1 82k | g26 / g29 |
| Q1 | c9 (B) c10 (C) c11 (E) | RB2 22k | h27 / h29 |
| Q2 | c15 (E) c16 (C) c17 (B) | C1 10n | i29 / i38 |
| Q5 | c20 (B) c21 (C) c22 (E) | R1 51 | h38 / h40 |
| Q3 | c29 (B) c30 (C) c31 (E) | RE1 47 | g31 / g33 |
| RM1 220 | b2 / b4 | RE2 430 | h33 / h36 |
| RM2 220 | e22 / f22 (across the gap) | CE 1u | f33 / f36 |
| R3 51 | h2 / h4 | C6 100n | g43 / g46 |
| C2 10n | i2 / i9 | C7 10u | i43 (+) / i46 (−) |
| RL1 10k | g6 / g9 | CT 100n | c47 / c50 |
| RL2 10k | h9 / h11 | LT 220u | b50 / b53 |
| RR1 10k | g15 / g17 | CTK 560p | d50 / d53 |
| RR2 10k | h17 / h19 | C4 10n | i47 / i51 |
| C9 100n | i17 / i19 | R7 2k | g49 / g51 |
| RBT 15k | g21 / g23 | FL1 | f51 (IN) f52 (GND) f53 (OUT) |
| RBB 27k | i21 / i24 | C5 1.2n | i53 / i55 |
| | | L2 100u | h53 / h58 |
| | | R8 51 | g58 / g60 |

## Instrument settings (Analog Discovery 3)

| Item | Setting |
| --- | --- |
| Supplies | V+ = 5 V (V− is not used). Turn on the power before starting Wavegen |
| Wavegen W1 (RF) | Sine, 1.000 MHz, amplitude 32 mV (−20 dBm), offset 0 V. Once it agrees, set 10 mV (−30 dBm) |
| Wavegen W2 (LO) | Sine, 1.455 MHz, amplitude 0.32 V (0 dBm), offset 0 V |
| Scope CH1 | 1+ = IF OUT (top of R8), 1− = GND. Reads the IF |
| Scope CH2 | 2+ = the mirror output (collectors of Q2 and Q5), 2− = GND. Checks **before the filter** that RF has disappeared |
| Spectrum | start 0 Hz, stop 3 MHz, FFT 8192 points, Flat Top window, vertical axis dBm (50 Ω). Show CH2 (before the filter) and CH1 (IF OUT) side by side |

- **The point is to look at CH2.** At the mirror output, RF (1.000 MHz) is 36 dB below the IF. At the collector in 3-1, RF was 7 dB above the IF
- The sample rate is 3 MHz × 2.56 = 7.7 MHz and the resolution 7.7 MHz ÷ 8192 ≈ 0.94 kHz. The IF (455 kHz), RF, LO and the sum (2.455 MHz) are well separated
- The dBm on the Spectrum vertical axis is power in 50 Ω (counted by RMS value). The IF with a peak value of 197 mV is −4.1 dBm (139 mV RMS)
- W1 and W2 set their frequencies independently. **Set the LO yourself** to RF + 455 kHz
- The CH2 probe (AD3 input 1 MΩ, about 24 pF) loads the mirror output as a capacitance, but it is small compared with the 560 pF of the tuned circuit (not verified; compare with it removed)

## Expected voltages

### DC (operating point from the analysis)

| Place | Voltage | Note |
| --- | --- | --- |
| VDD | 5.00 V | |
| Base / emitter of Q3 | 1.00 V / 0.37 V | IC = 0.79 mA (0.33 V between RE1 and RE2) |
| Tail (emitters of Q1, Q2) | 1.88 V | |
| Bases of Q1, Q2 | 2.49 V | divider of 10 kΩ each |
| Collector of Q1 (C and B of Q4) | 4.30 V | set by V<sub>EB</sub> of Q4 and the drop across RM1 |
| Emitters of Q4, Q5 | 4.91 V | a drop of 0.39 mA × 220 Ω = 86 mV |
| Mirror output (collectors of Q2, Q5) | 3.23 V | divider RBT, RBB (3.18 V at LO 0 dBm) |
| Supply current | 1.45 mA | no signal. Includes 0.67 mA in the dividers |

### AC (at RF −20 dBm, LO 0 dBm)

| Component | Mirror output (before the filter, CH2) | IF OUT (50 Ω, CH1) |
| --- | --- | --- |
| IF 455 kHz | 197 mV<sub>p</sub> (−4.1 dBm) | 32 mV<sub>p</sub> (−19.8 dBm) |
| LO 1.455 MHz | 206 mV<sub>p</sub> (−3.7 dBm) | removed by the filter (note below) |
| Sum 2.455 MHz | 28 mV<sub>p</sub> (−21.1 dBm) | (same) |
| RF 1.000 MHz | 3.1 mV<sub>p</sub> (−40.2 dBm) | (same) |

With the model filter (an ideal LC ladder), LO, RF and the sum at IF OUT come out below −120 dBm. The stopband of a real ceramic filter should be some tens of dB (not verified);
assuming 30 dB as in 3-1, the LO at IF OUT is below about −67 dBm.

## Adjustment

1. Without RF or LO, check that **the mirror output is about 3.2 V**. Below 2.5 V the Q5 side is stronger; above 4.3 V the Q2 side is. Adjust by swapping the pairs RM1/RM2 and Q4/Q5. Adjust IC of Q3 with RB2 (rough guide 0.79 mA, emitter 0.37 V)
2. Apply W2 (LO) alone at 0 dBm and check that the 1.455 MHz LO appears on CH2 (the mirror output) at around −4 dBm
3. Add W1 (RF) at −20 dBm and check on CH2 that the IF (455 kHz) stands about as high as the LO and that **RF (1.000 MHz) is 36 dB below the IF**
4. Check on CH1 (IF OUT) that 455 kHz is −19.8 dBm (RF −20 dBm). Move the LO from −10 dBm to +7 dBm and confirm that the gain hardly changes

## Instrument screen

Calculated values, from the analysis of `sim/diff_output.py` (RF 1.000 MHz −20 dBm, LO 1.455 MHz 0 dBm).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/03-mixer-2sc1815/spectrum/02-balanced-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 03 Mirror output spectrum (CH2, before the filter)
device: ad3
sweep: 0-3MHz
samples: 8192
window: flattop
unit: dBm
ref: 13dBm
signal:
  - sine 455kHz 197mV
  - sine 1.455MHz 206mV
  - sine 2.455MHz 28mV
  - sine 1MHz 3.1mV
markers: [455k, 1M, 1.455M, 2.455M]
```

</details>

- The IF (455 kHz) and LO (1.455 MHz) stand side by side at around −4 dBm. **RF (1.000 MHz) is at −40.2 dBm**, 36 dB below the IF (canceled)
- The sum (2.455 MHz) is −21.1 dBm. The tuned circuit (about 454 kHz) sends everything except 455 kHz to GND, so it is 17 dB below the IF
- The LO does not disappear because the mixer is single-balanced (explained above). After the filter only the IF remains (Fig. 04)

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/03-mixer-2sc1815/spectrum/02-balanced-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 04 IF OUT spectrum (CH1 across R8, same setup)
device: ad3
sweep: 0-3MHz
samples: 8192
window: flattop
unit: dBm
ref: -7dBm
signal:
  - sine 455kHz 32mV
markers: [455k]
```

</details>

- Only the IF stands, at −19.8 dBm. Seen from RF −20 dBm, that is **a conversion gain of +0.2 dB**
- LO, RF and the sum are set by the stopband depth of the filter. In the model they are too low to see and are not drawn (on the real part they should appear some tens of dB below; not verified)

## Values to check

With RF −30 dBm and LO 0 dBm, IF OUT is 10.4 mV<sub>p</sub> (−29.7 dBm). **Conversion gain +0.3 dB** (power in the 50 Ω load ÷ available power of RF).
Measure with the AD3 as in Figs. 03 and 04.

| What to check | Expected value |
| --- | --- |
| IF frequency | 455 kHz (LO − RF) |
| IF level (IF OUT, RF −30 dBm) | 10.4 mV<sub>p</sub> (−29.7 dBm). Gain +0.3 dB |
| IF level (IF OUT, RF −20 dBm) | 32 mV<sub>p</sub> (−19.8 dBm). Gain +0.2 dB |
| RF leakage (mirror output) | **36 dB** below the IF (33–37 dB for RF −40 to 0 dBm) |
| LO leakage (mirror output) | **does not disappear**. 10 dB above the IF at RF −30 dBm |
| LO at −10 dBm | gain −0.8 dB (1.1 dB below 0 dBm). Cancellation 35 dB |
| LO at +7 dBm, +16 dBm | gain +0.4, +0.5 dB. Cancellation stays at 36 dB |
| LO source a 50 Ω signal generator | gain unchanged (+0.3 dB). The LO goes into a base on a 10 kΩ divider, so it does not depend on the source impedance |
| RF over 0.53–1.6 MHz (LO following) | gain +0.3 to +0.4 dB (flat) |
| RF at −15 dBm | gain −0.2 dB (compression begins). −1.4 dB at −10 dBm |
| Stop the LO | the IF and the sum disappear (nothing to mix with) |

## Cautions

- The depth of cancellation (36 dB) is a value from analyzing a model whose **left and right halves are exactly identical**, and it is deeper than on the real part. With the spread of hFE, V<sub>BE</sub> and resistors, 20–30 dB is usually the limit on a real build (expectation, not verified).
  In the analysis, making RM2 4.5 % larger made it shallower, 32 dB. Pick Q1/Q2 and Q4/Q5 from the same bag and use 1 % parts for RM1 and RM2
- **The LO does not disappear.** This is the single-balanced kind in which only RF disappears. The tuned circuit and the filter take the LO off
- The original version (3.3 kΩ on each of the two collectors, with the difference viewed on the differential input of Scope) looked large at +12.1 dB as a voltage ratio, but its output was not 50 Ω, and with the same output circuit it was in the −20 dB range (3-3).
  That analysis is kept in `sim/main.py` and `sim/diff_resistive.cir`
- Because RE is split, the RF input 1 dB compression point has dropped to about −13 dBm (about the same as the one-transistor 3-1). Near a strong broadcast station, put an attenuator or a tuned circuit in front of RF

## Verification with LTspice

The conversion gain of the differential-pair mixer was also solved in LTspice at two points, LO 0 dBm with and without R7, and compared with ngspice.
With R7, +0.34 / +0.33 dB (RF at the mirror output −35.9 / −36.1 dB relative to the IF); without R7, +5.05 / +5.03 dB (RF leakage −40.6 / −40.6 dB). The gains agree within 0.1 dB,
and agree with "gain +0.3 dB, RF leakage 36 dB below" in the table (RF −30 dBm, source 0 Ω; the netlists and tables are in sim/ltspice/, the decks are `diffnew_r7.cir` and `diffnew_nor7.cir`).
This is a cross-check of the same stand-in model in two simulators, not a confirmation that the model or the hardware is right.

## Sources

- [9-12 Balanced mixer](../../01-circuits/09-rf/12-balanced-mixer.md) — explanation of multiplication, switching and double balancing (this exercise is single-balanced)
- [2-7 Current mirror](../../01-circuits/02-transistors/07-current-mirror.md) — how a mirror works (NPN example)
- The electrical characteristics of the 2SC1815 and 2SA1015 are commonly known rough figures (the datasheet text itself was not read directly)
- The circuit was drawn by combining the one-transistor 2SC1815 mixer of 3-1 with the commonly known differential-pair mixer (half of a Gilbert cell) and a current-mirror active load
- See also: [Frequency mixer (Wikipedia)](https://en.wikipedia.org/wiki/Frequency_mixer), [Gilbert cell (Wikipedia)](https://en.wikipedia.org/wiki/Gilbert_cell), [Current mirror (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/カレントミラー)
