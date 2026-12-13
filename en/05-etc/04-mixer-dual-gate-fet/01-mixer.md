---
book: etc
chapter: 4
id: 4-1
title: A dual-gate FET mixer — turning medium wave into a 455 kHz IF with a 3SK291
tier: 300
source: 自作
board: [BB, PF]
ja: 209999f3351ee7c3baeffe98cc4bdab4328fa921
---

# 4-1 A dual-gate FET mixer — turning medium wave into a 455 kHz IF with a 3SK291

A circuit that mixes a local oscillator (LO) into a medium-wave signal (RF, 0.53–1.6 MHz) and turns it into a **455 kHz intermediate frequency (IF)**.
RF goes into G1 of the 3SK291 dual-gate FET and LO into G2, and a ceramic filter picks the difference frequency that appears at the drain.
The 3 ports RF, LO and IF are all **50 Ω**, and the power supply is a single **5 V** supply.
The characteristics as seen by simulation are in [4-2](02-simulation.md).

> [!NOTE]
> **This chapter is for reference.** The 3SK291 is hard to get (surface-mount, and few Japanese mail-order shops carry it), and it needs +7 dBm of LO and about 10 mA of current.
> To build one medium-wave mixer, read Chapter 3 first, which builds it from the easy-to-get 2SC1815 (the recommendation is the differential pair of [3-2](../03-mixer-2sc1815/02-balanced.md)).
> The advantages of the 3SK291 are a high input 1 dB compression point and that RF and LO can go into separate gates (the table in [3-3](../03-mixer-2sc1815/03-compare.md)).

Building and measuring are written in the same style as the 2 exercises of Chapter 3.

> [!WARNING]
> There was no SPICE model of the 3SK291, so the characteristics were analyzed with a **stand-in model**. **Not measured on hardware.**
> The datasheet text itself could not be read directly either (it was read through summaries in search results).
> Treat the values as starting points, and once it is built, measure and adjust (the "Adjustment" section).

## Specifications

| Item | Value |
| --- | --- |
| RF | 0.53–1.6 MHz (medium wave). 50 Ω |
| LO | RF + 455 kHz (0.985–2.055 MHz). 50 Ω. +7 dBm (0.71 V<sub>p</sub>) is the standard |
| LO waveform | **sine wave** (standard). Swings ±0.71 V (1.42 Vpp) on the 1.41 V DC of G2. For a square wave see "LO waveform" below |
| IF | 455 kHz. 50 Ω |
| Power supply | 5 V (single supply) |
| FET | 3SK291 (Toshiba, dual-gate N-channel MOSFET, **enhancement mode**, SMD 4 pins) |

## LO waveform

The standard is a **sine wave**. The analysis of [4-2](02-simulation.md) was also done with a sine-wave LO.
Set Wavegen W2 of the Analog Discovery 3 (AD3) to Sine, amplitude 0.71 V, offset 0 V.
C2 blocks DC, so the DC of G2 (1.41 V) stays at the divider R4, R5.
The Wavegen output is 0 Ω, and applying 0.71 V to the 51 Ω termination R3 passes about 14 mA (within the 30 mA limit of Wavegen).

With a square-wave LO, mixing still happens, with G2 acting as a switch that opens and closes. It is not the standard for the following reasons.

- **Odd harmonics mix in.** A square wave has a 3rd harmonic at 1/3 of the fundamental (−9.5 dB), a 5th at 1/5, and so on.
  **Spurious responses** from mixing with the 3rd harmonic appear at RF = 3 × LO ± 455 kHz. With the LO at 1.455 MHz,
  3 × LO is 4.365 MHz, and signals at 3.910 MHz and 4.820 MHz come out at 455 kHz (shortwave stations outside medium wave).
  There is no tuned circuit in front, so these cannot be removed. With a sine wave this path hardly exists
- **The fundamental gets larger.** For the same peak value, the fundamental of a square wave is 4/π times that of a sine wave (+2.1 dB).
  To match the fundamental to the +7 dBm of the sine wave, the square-wave amplitude is 0.71 V × π/4 ≈ 0.56 V (G2 jumps between 0.85 and 1.97 V)
- **There is no margin for the upward jump of G2.** In the stand-in model the conversion falls off when G2 exceeds about 2.2 V (Fig. 4 of 4-2).
  The high side of the square wave comes close to this, so the amplitude has to be set again

> [!WARNING]
> **The square wave has not been analyzed or measured.** The above is an estimate from the harmonic calculation and the figures of 4-2, and
> how many dB the conversion gain would be is not known. To try it, start at 0.56 V and adjust while watching the 455 kHz on IF OUT.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/04-mixer-dual-gate-fet/circuit/01-mixer.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 01 3SK291 dual-gate FET mixer (+5 V, 50 Ω, IF 455 kHz)
parts:
  VDD:  vcc 8,1 5V
  C6:   capacitor 3,2 3,4 100n
  C7:   ecap 6,2 6,4 10u
  R4:   resistor 8,3 8,5 33k
  R5:   resistor 8,6 8,8 13k
  LO:   port 2,6
  R3:   resistor 4,6 4,8 51
  C2:   capacitor 5,6 7,6 10n
  RF:   port 2,14
  R1:   resistor 4,14 4,16 51
  C1:   capacitor 5,14 7,14 10n
  VDD:  vcc 8,10 5V
  R2:   resistor 8,11 8,13 1M
  R6:   resistor 8,14 8,16 150k
  VR1:  resistor-var 8,16 8,18 200k
  U1:   nmos-dg 11,6 3SK291
  L1:   inductor 13,2 13,4 220u
  C3:   capacitor 15,2 15,4 560p
  C4:   capacitor 16,4 18,4 10n
  R7:   resistor 19,4 19,6 2k
  FL1: ceramic-filter 21,4 455kHz
  C5:   capacitor 23,4 23,6 1.2n
  L2:   inductor 23,4 25,4 100u
  IF:   port 27,4
  G1:   ground 3,4
  G2:   ground 6,4
  G3:   ground 4,8
  G4:   ground 8,8
  G5:   ground 4,16
  G6:   ground 8,18
  G7:   ground 11,8
  G8:   ground 21,5
  G9:   ground 23,6
  G10:  ground 19,6
wires:
  - 3,2 -- 15,2
  - 8,1 -- 8,2
  - 8,2 -- 8,3
  - 6,2 -- 8,2
  - 8,5 -- 8,6
  - 2,6 -- 5,6
  - 7,6 -- 8,6 |- U1.G2
  - 2,14 -- 5,14
  - 7,14 -- 8,14
  - 8,10 -- 8,11
  - 8,13 -- 8,14
  - 8,14 -- 10,14 |- U1.G1
  - U1.D |- 11,4
  - 11,4 -- 13,4
  - 13,4 -- 15,4 -- 16,4
  - 18,4 -- 19,4 -- FL1.IN
  - FL1.OUT -- 23,4
  - 25,4 -- 27,4
  - FL1.GND -- 21,5
  - U1.S |- 11,8
notes:
  - text 1,9 small left: "LO IN 50Ω (0.985-2.055 MHz)"
  - text 1,10 small blue left: "+7 dBm (0.71 Vp / 1.4 Vpp)"
  - text 1,12 small left: "RF IN 50Ω (0.53-1.6 MHz)"
  - text 1,13 small blue left: "-30 dBm (10 mVp / 20 mVpp)"
  - text 26,6 small left: "IF OUT 50Ω (455 kHz)"
  - text 26,7 small blue left: "-28.6 dBm (11.7 mVp) at RF -30 dBm"
  - text 8.5,5 small blue left: "G2 1.41 V"
  - text 10.5,12 small blue left: "G1 1.24 V (VR1 about 180 kΩ)"
  - text 14,1 small left: "L1, C3 tuned to about 454 kHz"
  - text 22,7 small left: "FL1 in/out assumed 1.5 kΩ"
style:
  pitch: 1.2
```

</details>

RF and LO come in from the left, the 3SK291 (U1) in the middle mixes them, and the ceramic filter (FL1) on the right picks 455 kHz and sends it to IF OUT.
The power symbol (+5 V) is placed in 2 places so that the G1 divider does not have to be routed to the distant supply line (same name, so the same supply).
The 3SK291 is drawn with the dual-gate symbol (`nmos-dg`). The 2 lines on the left are the gates: the upper is G2 (LO) and the lower G1 (RF). The top is the drain and the bottom the source.
The blue numbers are the operating point and signal levels found by analysis.

### Three design points

- **G1 needs a positive voltage of around 1 V.** The 3SK291 is an enhancement-mode device, and with G1 at 0 V almost no ID flows
  (IDSS is at most 0.1 mA). It is pulled up from VDD through 1 MΩ and divided by 150 kΩ and the variable resistor VR1 (200 kΩ), and
  VR1 sets ID to around 10 mA. The source goes straight to GND
- **G2 sits at a low voltage (about 1.4 V).** The datasheet test condition VG2S = 4.5 V is a condition for an amplifier, and
  in a mixer that swings G2 with the LO, no conversion happens there (Fig. 3 of 4-2). A divider of 33 kΩ and 13 kΩ sets it to 1.41 V
- **The drain is fed through 220 µH in parallel with 560 pF.** It is tuned to about 454 kHz and presents a low impedance to RF and LO.
  With 1 mH and 120 pF, the gain varied by about 5 dB with the RF frequency. 2 kΩ (R7) in parallel with the filter input
  sets the source impedance seen by the filter. Without R7, IF OUT is not 50 Ω

## Parts

| Part | Value | Note |
| --- | --- | --- |
| U1 | 3SK291 | dual-gate N-channel MOSFET. **SMD (SMQ 4 pins)**, so it needs a breakout board |
| R1 | 51 Ω | 50 Ω termination of RF IN (in parallel with the port) |
| R2 | 1 MΩ | bias from VDD to G1 |
| R3 | 51 Ω | 50 Ω termination of LO IN (in parallel with the port) |
| R4 | 33 kΩ | G2 divider (upper) |
| R5 | 13 kΩ | G2 divider (lower). G2 = 5 V × 13 / 46 ≈ 1.41 V |
| R6 | 150 kΩ | G1 divider (lower, fixed part) |
| VR1 | 200 kΩ (B taper) | G1 divider (lower, variable part). Sets ID |
| R7 | 2 kΩ | termination of the ceramic filter input |
| R8 | 51 Ω | **for measurement**. 50 Ω load on IF OUT (outside the schematic; only in the breadboard figure) |
| J1–J3 | SMA connector (female, **edge-mount**) | RF input, LO input, IF output. **Only in the perfboard figure** |
| J4 | USB-C power breakout board | the 5 V supply. A type with 5.1 kΩ on CC built in (only in the perfboard figure) |
| C1, C2 | 10 nF | DC blocking for RF and LO (ceramic) |
| C3 | 560 pF | tunes to about 454 kHz in parallel with L1 (C0G / NP0) |
| C4 | 10 nF | IF to the filter (DC blocking) |
| C5 | 1.2 nF | output matching (shunt; C0G / NP0) |
| C6 | 100 nF | power supply decoupling (ceramic) |
| C7 | 10 µF 16 V | power supply decoupling (electrolytic; + to the supply side) |
| L1 | 220 µH | DC feed of the drain and IF tuning (low DC resistance) |
| L2 | 100 µH | output matching (series) |
| FL1 | 455 kHz ceramic filter | **input and output assumed to be 1.5 kΩ**. Murata's documents do not give the value for the SFU455B. The impedance differs by part number, so check it by measurement |
| Power supply | 5 V | the default supply |

The output matching is an L network with C5 in parallel with the filter output (1.5 kΩ) and L2 in series toward the 50 Ω side.
Taking the resistive part with C5 at 455 kHz, 1.5 kΩ drops to about 54 Ω, and the 286 Ω reactance of L2 cancels the rest of C5.
1.5 kΩ is an assumption, so if it differs on the real part, recalculate C5 and L2.

## Wiring diagram

The 3SK291 is an SMD 4-pin part (SMQ) and cannot be inserted into a board directly. It is drawn **mounted on a breakout board**
(1 G1, 2 G2, 3 D, 4 S, keeping the SMQ numbering. **If the pin order of your breakout board differs, reinterpret the pin positions in the figure**).
U1 in the figure is a `dip4` part, and its part number (3SK291) gives the pin names (G1, G2, D, S).
It is a two-row board, so it straddles the gap. A single-row (`sip4`) board goes in one column in the order G1 G2 D S.

### Breadboard

The highest LO is 2.055 MHz, within the upper limit of the breadboard (3 MHz). The current is about 10 mA.
The board is `full` (63 columns). Three parts each gather on the G1, G2 and D columns, and it did not fit on a `half` board (30 columns).
The AD3 sits at the bottom and connects the power supply, W1 (RF), W2 (LO), 1+ (IF OUT) and 2+ (the LO entrance).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/04-mixer-dual-gate-fet/breadboard/01-mixer.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 02 Built on a breadboard (with AD3 W1, W2, CH1, CH2)
board: full
parts:
  U1: dip4 @ e30 3SK291
  R2: resistor g30 g27 1M
  R6: resistor i30 i25 150k
  VR1: potentiometer/trimmer f23 f24 f25 200k
  C1: capacitor/ceramic b19 b29 10n
  R1: resistor d19 d15 51
  C3: capacitor/ceramic d36 d32 560p
  L1: inductor b36 b40 220u
  C4: capacitor/ceramic e36 e46 10n
  R7: resistor b46 b43 2k
  FL1: sip3 @ d46 SFU455B
  C5: capacitor/ceramic e50 e54 1.2n
  L2: inductor b50 b56 100u
  R8: resistor d56 d60 51
  R4: resistor f37 f33 33k
  R5: resistor i33 i36 13k
  C2: capacitor/ceramic h47 h33 10n
  R3: resistor i47 i51 51
  C6: capacitor/ceramic f10 f6 100n
  C7: capacitor/electrolytic h10 h6 10u v=16V
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [V+, GND, W1, 1-, 2-, W2, 2+, 1+]
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -b4 black
  - +t62 -- +b62 red
  - -t61 -- -b61 black
  - f27 -- e27 red
  - +t27 -- a27 red
  - +b10 -- j10 red
  - +b37 -- j37 red
  - +t32 -- a32 red
  - +t40 -- a40 red
  - -b6 -- j6 black
  - -b24 -- j24 black
  - -b23 -- j23 black
  - -b36 -- j36 black
  - -b51 -- j51 black
  - -t30 -- a30 black
  - -t15 -- a15 black
  - -t43 -- a43 black
  - -t47 -- a47 black
  - -t54 -- a54 black
  - -t60 -- a60 black
  - AD.W1 -- e19 yellow
  - AD.W2 -- j47 green
  - AD.2+ -- j48 green
  - g47 -- g48 green
  - AD.1+ -- e56 orange
  - AD.1- -- -b33 black
  - AD.2- -- -b35 black
  - j30 -- j29 purple
  - f29 -- e29 purple
  - j31 -- j33 purple
  - c31 -- c36 brown
  - c48 -- c50 blue
```

</details>

- Power: V+ of the AD3 (5 V from Supplies) goes in red to +t2 and GND in black to -b4. The top and bottom rails are bridged at the right end (red +t62–+b62, black -t61–-b61)
- Upper block (rows a–e): from the left, C1 and R1 (the RF entrance); from D of U1 (column 31) to the right, the parallel tank of C3 and L1, C4, R7, FL1, C5, L2 and R8 (the IF exit)
- Lower block (rows f–j): at the left end, the supply bypass capacitors C6 and C7. To the left of U1 the G1 divider (R2, R6, VR1), to the right the G2 divider (R4, R5, C2)
- U1 starts at e30. Pin 1 G1 is f30, pin 2 G2 f31, pin 3 D e31 and pin 4 S e30. S goes in black from a30 to -t30
- VR1 is **used as a variable resistor**. Pin 1 (A) is on the R6 side, and W and B are in separate columns, each going to GND
- The branches of G1, G2 and D come out again from other holes in the same column (the short purple and brown wires), because two wires do not fit in one hole
- RF (yellow): W1 to e19. LO (green): W2 to j47 and 2+ to j48 (the green wire g47–g48 joins the two columns). IF (orange): 1+ to e56. 1− and 2− (black) to -b33 and -b35
- R8 (51 Ω) is the 50 Ω load of IF OUT (the AD3 input is 1 MΩ). It is a part on the instrument side, outside the schematic

The holes of the parts are as follows.

| Part | Holes | Part | Holes |
| --- | --- | --- | --- |
| U1 | e30 (1=f30 2=f31 3=e31 4=e30) | C5 1.2n | e50 / e54 |
| R1 51 | d15 / d19 | L2 100u | b50 / b56 |
| C1 10n | b19 / b29 | R8 51 | d56 / d60 |
| R2 1M | g27 / g30 | R4 33k | f33 / f37 |
| R6 150k | i25 / i30 | R5 13k | i33 / i36 |
| VR1 200k | f23 (B) f24 (W) f25 (A) | C2 10n | h33 / h47 |
| C3 560p | d32 / d36 | R3 51 | i47 / i51 |
| L1 220u | b36 / b40 | C6 100n | f6 / f10 |
| C4 10n | e36 / e46 | C7 10u | h10 (+) / h6 (−) |
| R7 2k | b43 / b46 | FL1 | d46 (IN) d47 (GND) d48 (OUT) |

### Perfboard

This is the form for keeping the circuit after adjustment. **It can also be built on a breadboard**, but the 1 MΩ node of G1 and the 455 kHz tuning (L1, C3) are easily affected by
the stray capacitance between columns, so after adjustment it is fixed by soldering. The highest frequency is 2.055 MHz and the current about 10 mA,
within the range of a perfboard (10 MHz or below).
The board is **5×7 cm, landscape** (24 columns × 18 rows, copper strips on the left and right edges, 1.6 mm FR-4). Addresses follow the board's silkscreen (`silk: board`): letters are columns (A–X from the left; the edge copper is 0 on the left and Y on the right), numbers are rows (1–18 from the bottom). The entrances are 3 edge-mount SMA connectors (J1 RF input, J2 LO input, J3 IF output),
and the power comes from USB-C (J4) at the lower left. The breakout board is 9.2 mm wide (about 3.6 holes), and the 4 square pads along its rear edge are soldered to holes c5–f5 in row 5. The breakout board extends down from row 5 and covers the board down to its bottom edge (the real part is 14.5 mm long, but the figure squeezes it into 5 holes). No wires run under the breakout board. The pads are, from the left, GND (c5), D+ (d5), D- (e5) and VBUS (f5) (the silkscreen on the board says `V`), and **the wires connect to these pads**. With the socket facing down, GND is at the left end and VBUS at the right end. D+ and D- are not used (they are listed in `unused:` to exclude them from the ERC "not connected" check). The 5.1 kΩ CC pull-downs of USB-C are not drawn, **on the assumption of a power breakout board that has them built in**
(for a board without them, add 5.1 kΩ from CC1 and CC2 to GND).
The figure is seen from the component side. The solder side (mirrored left to right) is shown below it.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/04-mixer-dual-gate-fet/perfboard/01-mixer.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
unused: [J4.D+, J4.D-]
title: Fig. 03 On a perfboard (component side, solder side below)
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
parts:
  U1: dip4 n13 3SK291 blue
  R1: resistor b16 b13 51
  R2: resistor k12 k15 1M
  R3: resistor b7 b10 51
  R4: resistor p10 p13 33k
  R5: resistor p5 p2 13k
  R6: resistor i12 i9 150k
  R7: resistor u17 x17 2k
  VR1: potentiometer/trimmer i8 j8 k8 200k
  C1: capacitor/ceramic g16 j16 10n
  C2: capacitor/ceramic g5 j5 10n
  C3: capacitor/ceramic o17 o14 560p
  C4: capacitor/ceramic q17 t17 10n
  C5: capacitor/ceramic t11 w11 1.2n
  C6: capacitor/ceramic f12 c12 100n
  C7: capacitor/electrolytic d9 d6 10u v=16V
  L1: inductor m17 m14 220u
  L2: inductor t10 w10 100u
  FL1: sip3 t15 r90 SFU455B
  J1: sma/female-edge a16 017 015
  J2: sma/female-edge a10 011 09
  J3: sma/female-edge x10 y11 y9
  J4: usb-c/female c5 d5 e5 f5
wires:
  - f5 -- f9 red
  - d9 -- f9 red
  - f9 -- f12 red
  - f12 -- f17 red
  - f17 -- k17 red
  - k17 -- m17 red
  - m17 -- o17 red
  - o17 -- p17 red
  - k17 -- k15 red
  - p17 -- p13 red
  - 015 -- a15 black
  - a15 -- a13 black
  - a13 -- a11 black
  - 011 -- a11 black
  - b13 -- a13 black
  - 09 -- a9 black
  - a9 -- a7 black
  - a7 -- a6 black
  - b7 -- a7 black
  - a6 -- c6 black
  - c5 -- c6 black
  - c6 -- d6 black
  - c12 -- b12 black
  - b12 -- b13 black
  - 017 -- a17 black
  - a17 -- a18 black
  - a18 -- x18 black
  - x18 -- x17 black
  - l2 -- p2 black
  - p2 -- x2 black
  - y9 -- x9 black
  - x9 -- x2 black
  - n13 -- l13 black
  - l13 -- l8 black
  - l8 -- l2 black
  - l8 -- k8 black
  - k8 -- j8 black
  - t14 -- x14 black
  - x17 -- x14 black
  - x14 -- x11 black
  - w11 -- x11 black
  - x11 -- y11 black
  - a16 -- b16 white
  - b16 -- g16 white
  - j16 -- j12 blue
  - i12 -- j12 white
  - j12 -- k12 white
  - k12 -- k10 white
  - i9 -- i8 white
  - n10 -- k10 yellow
  - o10 -- p10 white
  - p5 -- j5 yellow
  - p10 -- p5 white
  - a10 -- b10 white
  - b10 -- g10 white
  - g10 -- g5 white
  - o13 -- o14 white
  - m14 -- o14 white
  - o14 -- q14 white
  - q14 -- q17 white
  - t17 -- u17 white
  - t17 -- t15 white
  - t13 -- t11 white
  - t10 -- t11 white
  - w10 -- x10 white
notes:
  - parts
style:
  back: on
```

</details>

To fit it on 5×7 cm, the following was done.

- Supply line: from the VBUS pad (f5) up column F to f17 (red), then right along row 17 to p17. On the way, a branch goes from f9 to + of C7 (d9) and from f12 to C6 (f12). From row 17 it drops to R2 (k17–k15), L1 (m17), C3 (o17) and R4 (p17–p13)
- GND line: the top row 18 (a18–x18) runs from end to end. On the left it is column A: from the upper tip of J1 (017) to a17 and a18. From the lower tip of J1 (015) down a15–a11 to the upper tip of J2 (011). From the lower tip of J2 (09) down a9–a6, then across row 6 to c6, to the GND pad of J4 (c5) and − of C7 (d6). The 2 tips of an SMA are one piece of metal, so the upper and lower parts connect through J1 and J2
- GND on the right is column X: from x18 down through x17 (R7), x14 (FL1) and x11 (C5) to the upper tip of J3 (y11). From the lower tip of J3 (y9) down x9 and x2, then left along row 2 to l2 (p2 of R5). S of U1 (n13) goes from l13 down column L to l2, and from l8 on the way to B (k8) and W (j8) of VR1
- The 51 Ω entrance resistors (R1, R3) stand vertically in column B just right of the SMA centers, with their GND side joined to column A (R1 is b13–a13, R3 is b7–a7). The GND side of C6 (c12) goes through b12 to the GND pin of R1 (b13)
- RF goes from the center of J1 (a16) right along row 16 to C1 (g16). From the G1 side of C1 (j16) down column J to j12, it splits to R6 (i12) and R2 (k12), and goes through k12–k10 and right along row 10 to G1 of U1 (n10)
- LO goes from the center of J2 (a10) right along row 10 to g10, down column G to g5, to C2 (g5). From the G2 side of C2 (j5) right along row 5 to R5 (p5), up column P to p10, to R4 (p10) and G2 of U1 (o10)
- D comes out of U1 at o13 to o14, to L1 (m14), and through q14 and q17 to C4 (q17). FL1 stands vertically in column T (`sip3 t15 r90`); from the FIN side of C4 (t17) to IN (t15), and from OUT (t13) down to C5 at t11 and L2 at t10. The IF goes from the IF side of L2 (w10) to the center of the adjacent J3 (x10). The 50 Ω load is on the instrument side
- The only remaining crossings are where signal wires cross supply branches. RF (row 16) and LO (row 10) cross the VBUS wire in column F, G1 (row 10) and G2 (row 5) cross the GND wire in column L, and the D wire (row 14) crosses the supply branch to R4 (column P)
- The USB-C (J4) breakout board is assumed to be a 14.5 x 9.2 x 3.2 mm part. In the figure its body is 9.2 mm wide (about 3.6 holes) over columns C–F, and its length is squeezed into 5 holes, drawn down from row 5. **The pins are the 4 square pads along the rear edge of the board (c5–f5), and the wires connect to the pads. In the figure, the wires coming out of the middle of the pads can be seen from the component side too. Nothing, part or wire, is placed over the body.** The pin order is the pad order of the breakout board, GND D+ D- VBUS, and all 4 are written, as `J4: usb-c/female c5 d5 e5 f5`. The left end is GND (c5), the right end VBUS (f5), and D+ (d5) and D- (e5) in between are not used. The 5.1 kΩ on CC1 and CC2 are not drawn, on the assumption that the ones built into the breakout board (a power breakout board) are used
- U1 stays as dip4 (its orientation is not changed). The anchor n13 is pin 4 S, pin 3 D is o13, pin 1 G1 n10 and pin 2 G2 o10
- Resistors, capacitors and inductors have their pins 3 holes apart (a difference of 3)
- Soldering order: supply and GND lines → resistors, inductors, capacitors → VR1 → FL1 → C6, C7 → the U1 breakout board → J1–J4
- The highest frequency is 2.055 MHz and the current about 10 mA, within the range of a perfboard

| Part | Value | Holes |
| --- | --- | --- |
| U1 | 3SK291 (dip4) | anchor n13: S n13, D o13, G1 n10, G2 o10 |
| R1 | 51 | b16 (RF) / b13 (GND) |
| R2 | 1M | k12 (G1) / k15 (VDD) |
| R3 | 51 | b10 (LO) / b7 (GND) |
| R4 | 33k | p10 (G2) / p13 (VDD) |
| R5 | 13k | p5 (G2) / p2 (GND) |
| R6 | 150k | i12 (G1) / i9 (midpoint) |
| R7 | 2k | u17 (FIN) / x17 (GND) |
| VR1 | 200k trimmer | i8 (A) j8 (W) k8 (B) |
| C1 | 10n | g16 (RF) / j16 (G1) |
| C2 | 10n | g5 (LO) / j5 (G2) |
| C3 | 560p | o17 (VDD) / o14 (D) |
| C4 | 10n | q17 (D) / t17 (FIN) |
| C5 | 1.2n | t11 (FO) / w11 (GND) |
| C6 | 100n | f12 (VDD) / c12 (GND) |
| C7 | 10u 16 V | d9 (+, VDD) / d6 (-, GND) |
| L1 | 220u | m17 (VDD) / m14 (D) |
| L2 | 100u | t10 (FO) / w10 (IF) |
| FL1 | 455 kHz | t15 (IN) t14 (GND) t13 (OUT). Vertical |
| J1 | edge-mount SMA (RF input) | center a16 / tips 017, 015 (edge copper) |
| J2 | edge-mount SMA (LO input) | center a10 / tips 011, 09 (edge copper) |
| J3 | edge-mount SMA (IF output) | center x10 / tips y11, y9 (edge copper) |
| J4 | USB-C (power) | c5 (GND, left end) / f5 (VBUS, right end). d5 (D+) and e5 (D-) are not used |

## Instrument settings (Analog Discovery 3)

The instrument is the **Analog Discovery 3 (AD3)**. The IF is 455 kHz and the LO at most 2.055 MHz, all below 10 MHz, so
one unit covers the power supply, the signal generators, the oscilloscope and the spectrum analyzer (no tinySA is needed).
Wire it as in the wiring diagram. The AD3 input is 1 MΩ, so **put the 50 Ω load R8 (51 Ω) on the instrument side of IF OUT**.
Without R8, IF OUT, whose output is 50 Ω, is lightly loaded, the voltage comes out about twice as large (+6 dB), and it does not agree with the table.

| Item | Setting |
| --- | --- |
| Supplies | V+ = 5 V (V− is not used). Turn on the power before starting Wavegen |
| Wavegen W1 (RF) | Sine, 1.000 MHz, amplitude 0.1 V (−10 dBm), offset 0 V. **Start at this level.** Once it agrees, set the amplitude to 10 mV (−30 dBm) |
| Wavegen W2 (LO) | Sine, 1.455 MHz, amplitude 0.71 V (+7 dBm), offset 0 V |
| Scope CH1 | 1+ = IF OUT (top of R8), 1− = GND. 50 mV/div, time 1 µs/div |
| Scope CH2 | 2+ = the LO entrance (before C2), 2− = GND. Check that the LO amplitude is 0.71 V. 500 mV/div |
| Spectrum | channel CH1. Start 0 Hz, stop 2.5 MHz, FFT 8192 points, Flat Top window, vertical axis dBm (50 Ω) |

- RF starts at 0.1 V because at 10 mV (−30 dBm) the level is close to the resolution of Wavegen and the noise of the source shows.
  As Fig. 6 of 4-2 shows, the gain is constant up to −10 dBm, so the conversion gain reads the same at 0.1 V
- The sample rate is 2.5 MHz × 2.56 = 6.4 MHz and the resolution 6.4 MHz ÷ 8192 ≈ 0.78 kHz. The IF (455 kHz) is well separated from RF and LO
- The dBm on the Spectrum vertical axis is power in 50 Ω. The −28.6 dBm of the IF stands as a peak of exactly **−28.6 dBm**
- W1 and W2 set their frequencies independently. **Set the LO yourself** to RF + 455 kHz (when you change RF, change LO too)

## Expected voltages

### DC (operating point from the analysis)

| Place | Voltage | Note |
| --- | --- | --- |
| VDD | 5.00 V | |
| Drain | 4.95 V | drop across the DC resistance of L1 (5 Ω in the model) |
| G1 | 1.24 V | with VR1 at about 180 kΩ. **Set ID with VR1** |
| G2 | 1.41 V | divider of 33 kΩ and 13 kΩ |
| Source | 0 V | straight to GND |
| ID | 9.8 mA | power about 49 mW (absolute maximum 150 mW) |

RF IN, LO IN and IF OUT are **all at 0 V DC** (blocked by C1, C2, C4 and the filter). Do not apply DC from outside.

### AC (across the 50 Ω of the ports)

| Port | Condition | Power | RMS value | Peak value | Peak-to-peak |
| --- | --- | --- | --- | --- | --- |
| RF IN | standard (analysis condition) | −30 dBm | 7.1 mV | 10 mV | 20 mV |
| RF IN | rough upper limit of constant gain | −10 dBm | 70.7 mV | 100 mV | 0.2 V |
| RF IN | gain down by about 1.5 dB (model) | 0 dBm | 224 mV | 0.32 V | 0.63 V |
| LO IN | standard | +7 dBm | 0.50 V | 0.71 V | 1.42 V |
| LO IN | lower limit (conversion gain −4 dB) | 0 dBm | 0.22 V | 0.32 V | 0.63 V |
| LO IN | rough upper limit (+2 dB or more) | +10 dBm | 0.71 V | 1.0 V | 2.0 V |
| IF OUT | at RF −30 dBm | −28.6 dBm | 8.2 mV | 11.7 mV | 23 mV |
| IF OUT | at RF −10 dBm | −8.7 dBm | 82 mV | 0.12 V | 0.23 V |

The LO swings ±0.7 V (at +7 dBm) around the DC of G2 (1.41 V). The absolute maximum of G1 and G2 is ±8 V, so there is margin.

## Adjustment

1. Without RF or LO, turn VR1 to where **ID is about 10 mA**. Check ID with an ammeter in the VDD line or by the voltage across L1
2. Apply LO at +7 dBm and RF at −30 dBm (LO = RF + 455 kHz), and while watching the 455 kHz on IF OUT, change R5
   to search for G2 between 1.2 and 1.6 V. If G2 is too high, the conversion drops suddenly
3. Move the LO over 0 to +10 dBm and check the slope of the gain

## Instrument screen

Calculated values. IF OUT is from the analysis of 4-2 (**−28.6 dBm** = 11.7 mV<sub>p</sub> with RF −30 dBm and LO +7 dBm).
The LO and RF leakage is a **rough guide** with an assumed stopband depth of the filter, and it will differ on the real part (table below).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/04-mixer-dual-gate-fet/spectrum/01-mixer.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 04 IF OUT (RF 1.000 MHz −30 dBm, LO 1.455 MHz +7 dBm)
device: ad3
sweep: 0-2.5MHz
samples: 8192
window: flattop
unit: dBm
ref: -17dBm
signal:
  - sine 455kHz 11.7mV
  - sine 1.455MHz 2.0mV
  - sine 1MHz 0.13mV
markers: [455k, 1.455M, 1M]
```

</details>

- The 455 kHz peak is the highest, at −28.6 dBm. Seen from RF −30 dBm, that is **a conversion gain of +1.4 dB**
- Besides the peak, the LO (1.455 MHz) and RF (1.000 MHz) leakage shows. **Both are well below the IF**, but
  their height is set by the stopband of the ceramic filter (table below). The values in the figure are an assumed rough guide
- The image-side (1.910 MHz) and sum (2.455 MHz) components are attenuated by the filter and L2 and do not show

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/04-mixer-dual-gate-fet/scope/01-mixer.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 05 IF OUT waveform (RF −10 dBm, 455 kHz sine)
time: 1us/div
trigger: ch1 rising 0V
ch1: sine 455kHz 120mV
cursors: [0, 2.2us]
measure: [freq, vpp]
```

</details>

- The waveform with RF at 0.1 V (−10 dBm). IF OUT is a 455 kHz sine wave of 0.12 V<sub>p</sub> (0.23 Vpp)
- One period is 2.2 µs. At 1 µs/div, 10 divisions show 4.5 periods. It is set by the difference between the RF and LO frequencies, so
  moving the LO by 1 kHz moves the 455 kHz by 1 kHz too
- At RF −30 dBm the amplitude is only 11.7 mV<sub>p</sub>, and the noise of Wavegen and of the input makes the waveform ragged. To see its shape, use −10 dBm

### How the leakage guide was estimated

| Component | Estimate | Value at IF OUT |
| --- | --- | --- |
| LO 1.455 MHz | LO at the drain 1.17 V<sub>p</sub> (4-2) = 11.3 dBm → filter stopband 30 dB (**assumed**) → L2 (914 Ω) with 50 Ω takes off 25 dB | about −44 dBm |
| RF 1.000 MHz | RF at the drain 52 mV<sub>p</sub> = −15.7 dBm → stopband 30 dB (**assumed**) → L2 (628 Ω) with 50 Ω takes off 22 dB | about −68 dBm |

In the FFT of 4-2 the model filter is ideal and its stopband is far too deep (below −120 dBm). The stopband of the real ceramic filter
has not been checked, so **30 dB is an assumption**. If the measured leakage is larger, the stopband is shallower.

## Values to check

The 455 kHz at IF OUT is **about −28.6 dBm (11.7 mV<sub>p</sub>)** with RF −30 dBm and LO +7 dBm.
The conversion gain is around +1 dB, and **on a real build it can be far off** ("What has not been checked" in 4-2).
Measure with the Analog Discovery 3 as in Figs. 04 and 05 above.

| What to check | Expected value |
| --- | --- |
| IF frequency | 455 kHz (with RF 1.000 MHz and LO 1.455 MHz; LO − RF) |
| IF level (RF −30 dBm) | −28.6 dBm (11.7 mV<sub>p</sub>). Conversion gain +1.4 dB |
| IF level (RF −10 dBm) | −8.7 dBm (0.12 V<sub>p</sub>, 82 mV RMS). Same gain |
| Halve the RF amplitude | the IF also drops by 6 dB (slope 1; the gain is constant up to −10 dBm) |
| LO at 0 dBm (0.32 V<sub>p</sub>) | gain −4.1 dB (about −34 dBm with RF −30 dBm) |
| LO at +10 dBm (1.0 V<sub>p</sub>) | gain +2.2 dB (about −28 dBm with RF −30 dBm) |
| Stop the LO | the IF disappears (nothing to mix with) |
| Set RF to the image, 1.910 MHz (LO 1.455 MHz) | an IF of the same height comes out (image rejection 0 dB) |
| Move only RF, LO fixed | the IF moves away from 455 kHz and falls sharply outside the filter bandwidth (about 12 kHz) |
| LO and RF leakage | well below the IF. The height depends on the filter (the values in Fig. 04 are a rough guide) |

## Cautions

- The medium-wave RF input has **no tuned circuit in front**. The image (LO + 455 kHz) comes out with the same gain, so
  in real use, put a tuned circuit such as a variable capacitor in front of RF
- The mixer output has one ceramic filter. How deeply RF, LO and the sum frequency are removed is set by the filter type
- The gates of the 3SK291 are sensitive to static electricity. Handle it with care

## Verification with LTspice

The characteristics come from analysis with an ngspice stand-in model ([4-2](02-simulation.md)), and only 2 points of conversion gain (LO +7 dBm, with and without R7) were also solved in LTspice and compared.
With a 0 Ω source, ngspice and LTspice agreed within 0.1 dB: +1.24 / +1.20 dB with R7 and +6.27 / +6.20 dB without R7
(the +1.4 dB in the text is for an RF source of 50 Ω; the netlists and tables are in `../03-mixer-2sc1815/sim/ltspice/`, the decks are `fet_r7.cir` and `fet_nor7.cir`).
This is a cross-check of the same stand-in model in two simulators, not a confirmation that the model or the hardware is right.

## Sources

- [3SK291 (RS)](https://au.rs-online.com/web/p/mosfets/7560385) — VDS at most 12.5 V, ID at most 30 mA
- [3SK291 datasheet (electronicsdatasheets)](https://www.electronicsdatasheets.com/download/101912.pdf?format=pdf) —
  test conditions VDS = 6 V, VG2S = 4.5 V, ID = 10 mA (read through summaries in search results)
- [3SK291 datasheet (Akizuki Denshi)](https://akizukidenshi.com/goodsaffix/3SK291_datasheet_ja_20140301.pdf) —
  |Yfs| 26 mS, Ciss 2.0 pF, Crss 0.016 pF, IDSS at most 0.1 mA (read through summaries in search results)
- [CFX455G (Murata)](https://pdf.jiepei.com/cfx455g-28251406.html) — states an input and output of 1500 Ω
- The original circuit was a drawing made by an AI; the parts that did not work were fixed and it was redrawn (the drawing and text were not copied)
