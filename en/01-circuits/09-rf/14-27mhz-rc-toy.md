---
book: circuits
chapter: 9
id: 9-14
title: 27 MHz Transmitter (Toy Radio Control)
tier: 200
source: 自作
era: 古
board: [CB, PF]
ja: 42ea1458631a5a9832baf0a2354cdeaed3dfb978
---

# 9-14 27 MHz Transmitter (Toy Radio Control)

Old toy radio-controlled cars (toy radio control) sent "go" only by **sending and stopping** a radio wave in the 27 MHz band.
This is called OOK (On-Off Keying, on-off modulation). The transmitter is a
one-transistor oscillator circuit whose frequency is set by a crystal, and the receiver is only a tuned circuit set to the same frequency and
a detector. Here you build a transmitter at 27.145 MHz (a channel often used for toy radio control),
key it on and off with the square wave of W1, and look at the carrier (Fig. 3) on the tinySA. The receiver, and the procedure for checking that an LED blinks in the same rhythm, are split out into 9-31.
There is no oscilloscope figure (the 27.145 MHz carrier is above 10 MHz and cannot be seen on the oscilloscope, so a spectrum figure is used. The key and receiver waveforms are in 9-31).

> [!WARNING]
> Under the Japanese Radio Act, the field strength of a license-free **very-low-power radio station** has an upper limit
> (Article 6 of the Enforcement Regulations for the Radio Act). The general limit at 322 MHz or below is **500 µV/m or less at a distance of 3 m**.
> For radio control there is a separate allowance at 26.9–27.2 MHz and other bands: **200 µV/m or less at a distance of 500 m**,
> with the use limited to radio control. The transmitter of this exercise is a single oscillator stage, the antenna is
> **a 20 cm wire**, and the coupling is kept to 2.2 pF. **Do not add an amplifier stage or
> extend the antenna**. Do the experiment on the desk and
> do not leave it transmitting. Remove the antenna when connecting the tinySA.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/14-27mhz-rc-toy.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Transmitter (27.145MHz crystal osc., keyed by W1)
parts:
  W1: square 3,3 3,5 l=$\mathrm{W1}$
  GW1: ground 3,5
  M2: voltmeter 5,3 5,5 l=$\mathrm{CH2}$
  GM2: ground 5,5
  Rb1: resistor 9,3 9,6 22k
  X1: crystal 7,6 7,9 27.145M
  GX1: ground 7,9
  Rb2: resistor 9,6 9,9 10k
  GRb2: ground 9,9
  Q1: npn 12,6
  VCC: vcc 12,1 5V
  L1: inductor 12,1 12,4 1u
  CT: capacitor-var 14,1 14,4 l=$\mathrm{C_T}$
  C1: capacitor 16,4 16,7 22p
  C2: capacitor 18,7 18,10 100p
  GC2: ground 18,10
  Re: resistor 12,8 12,10 1k
  GRe: ground 12,10
  Cant: capacitor 17,4 19,4 2.2p
  ANT: antenna 20,4
  Cb: capacitor 22,1 22,3 0.1u
  GCb: ground 22,3
wires:
  - 3,3 -- 9,3
  - 7,6 -- 9,6
  - 9,6 -- Q1.B
  - 12,4 -- Q1.C
  - Q1.E -- 12,7
  - 12,7 -- 12,8
  - 12,7 -- 16,7
  - 12,1 -- 22,1
  - 12,4 -- 17,4
  - 16,7 -- 18,7
  - 19,4 -- 20,4
notes:
  - text 15,11 blue: "Tank of L1 and CT (about 27MHz)"
  - text 7,11 blue: "Crystal (series resonance grounds B)"
```

</details>

`+5V` is V+ of the Analog Discovery (5 V in Supplies). W1 is a 50 Hz, 0–5 V square wave that
**switches the top of Rb1 (the bias supply) on and off**. While W1 is at 0 V, no base current flows into Q1
and it does not oscillate. Instead of W1, you can connect +5 V to Rb1 with a push button
(this is the "go" button of a real toy radio control).

- **Operating point** (with W1 = 5 V): the open-circuit voltage of the divider is 5 V×10k/32k **≈ 1.56 V** and
  the Thévenin resistance is 6.9 kΩ. With hFE = 200 and V<sub>BE</sub> = 0.65 V,
  I<sub>E</sub> ≈ (1.56−0.65)/(1k+6.9k/201) **≈ 0.88 mA** (calculated value).
  The current that W1 supplies is the divider's 5 V/32 kΩ **≈ 0.16 mA**, well below the current W1 can deliver without distortion (30 mA on the AD3)
- **Feedback**: the same Colpitts as 9-4. The divider of C1 (22 pF, collector to emitter) and C2 (100 pF, emitter to GND)
  feeds back to the emitter. The series combination is 22p×100p/122p **≈ 18.0 pF**
- **Crystal**: X1 is between the base (B) and GND. It is almost a short **only at its series resonance of 27.145 MHz**,
  where it grounds the base at high frequency (it becomes a common-base amplifier and the feedback takes effect). At other
  frequencies the base floats and there is no gain, so **the crystal sets the frequency**
- **Tank**: L1 (1 µH) and C<sub>T</sub> (ceramic trimmer, 5–30 pF), with the 18.0 pF of C1 and C2 in parallel.
  The total is 23–48 pF, and the resonance of the tank is **23.0–33.2 MHz** (calculated value). The
  C<sub>T</sub> that matches 27.145 MHz is 1/((2π (π is pi)×27.145 MHz)²×1 µH) − 18.0 pF **≈ 16.3 pF** (a value that ignores the capacitance of the transistor and the stray capacitance of the islands.
  In LTspice it is smaller by the capacitance in parallel, and the amplitude was largest around 10 pF). Many crystals in the 27 MHz band are
  third-overtone parts (fundamental about 9 MHz), but if the tank is tuned to 27 MHz,
  there is not enough gain at 9 MHz and it oscillates only at 27.145 MHz
- **Output**: from the collector to the antenna through Cant (2.2 pF). The reactance of Cant at 27.145 MHz
  is 1/(2π×27.145 MHz×2.2 pF) **≈ 2.67 kΩ**, which is large, so it loads the oscillator circuit only
  lightly (exactly the condition for very-low-power radio)
- Cb (0.1 µF) is the bypass capacitor for +5 V. It drops the top of L1 to GND at high frequency

## Wiring diagram

**Why a copper-clad board**: the circuit of this exercise runs at **27.145 MHz**, which exceeds both the upper limit of the breadboard
(3 MHz or less for circuits built on the board) and the rough guide for a perfboard (10 MHz or less).
The tank of the transmitter (and the tuned circuit of the receiver in 9-31) has a small capacitance of about 5–50 pF, and the capacitance between holes,
the contact that changes each time a part is reinserted, and pins made longer to match the hole pitch would move the tuning point.
So it is built on a copper-clad board whose back is an unbroken GND plane, by the Manhattan method, which bridges parts from island to island with short pins.
There is one island per node of the schematic, and the GND nodes are not islands: they go straight down to the GND plane on the back through a via.
The estimates are as follows (both are rough guides and were not measured).

- **Stray capacitance of the islands**: the largest island of the transmitter is the collector node COL (14×4mm). Its capacitance to the GND plane on the back,
  by the parallel-plate formula C = ε<sub>0</sub>ε<sub>r</sub>A/h (ε is epsilon, ε<sub>r</sub> = 4.4, h = 1.6mm, A = 56mm²), is
  **about 1.4 pF**. That is about 4 % of the tank total of 34.4 pF (the value that matches 27.145 MHz), and the resonance drops by about 2 % (0.5 MHz).
  The trimmer C<sub>T</sub> can follow this within its 5–30 pF range (the TANK island of the receiver is in 9-31). In the transmitter the crystal sets the frequency, so C<sub>T</sub> only has to adjust the height
- **Inductance of the pins**: a pin of 0.5mm diameter has **around 0.7 nH** per 1mm. The pins of C1 and C2 together,
  10mm, make about 7 nH, which at 27.145 MHz is 2π×27.145 MHz×7 nH **≈ 1.2 Ω**. That is about 2 % of the reactance of C2 (100 pF),
  **≈ 58.6 Ω**, so trimming the pins short keeps the effect small. It is an order of magnitude smaller than the holes of a breadboard and
  long pins and routing (several tens of nH each, 30 nH being about 5.1 Ω)
- **Why not a perfboard**: parts are bridged to match the hole pitch (2.54mm), so the pins tend to be longer than in
  the present figure, which bridges island to island, and there is no continuous GND plane on the back. That is enough for circuits of 10 MHz or less,
  but not suited to a circuit at 27 MHz whose tuning capacitance is 30–50 pF

**Range check**: a voltage of 5 V, a current of a little under 1 mA for the transmitter,
a power of a few mW (100 mW or less) and a frequency of 27.145 MHz fit the range of the copper-clad board (above 10 MHz to 1 GHz).
The islands are at least 4mm wide (3mm or more). The grooves between islands are at least 2mm (0.3mm or more). Mains power is not used.
The board is 70×50mm, a 5×7cm board laid sideways (the first of the standard boards, and the layout fits). It is FR-4, 1.6mm, double-sided 1oz;
strip the copper on the front so that only the islands in the figure remain (or glue small pieces of another copper sheet on as islands), and **make the copper on the back all GND**.
The islands are kept at least 8mm from the edge of the board. The lower row of the figure is the view from the back, and the round marks are vias
(holes that drop to the GND on the back, and their islands). The values in the figure are design values; after cutting, check the continuity between islands and the GND plane
with a multimeter (for a short by leftover copper).

The transmitter (Fig. 2) is a single board with only the oscillator; the instruments outside the board (the AD and the antenna wire) are drawn as boxes, with wires from their pins to the islands.
The transmitter is powered from V+ and GND of the AD (5 V of Supplies). The receiver board is in 9-31.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/copper/14-27mhz-rc-toy.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 70x50mm
  ground: back
title: Fig. 2 Transmitter (copper-clad board, Manhattan)
f: 27.145M
copper:
  KEY: pad 10,14 4x4mm
  VCC: pad 30,14 28x4mm
  BASE: pad 20,28 20x4mm
  COL: pad 38,20 14x4mm
  EMI: pad 45,30 14x4mm
  ANT: pad 56,20 4x4mm
  GCb: pad 19,22 4x4mm
  VCb: via 19,22
  GX: pad 12,40 4x4mm
  VX: via 12,40
  GB2: pad 27,40 4x4mm
  VB2: via 27,40
  GC2: pad 42,40 4x4mm
  VC2: via 42,40
  GRe: pad 50,40 4x4mm
  VRe: via 50,40
  GAD: pad 60,10 4x4mm
  VAD: via 60,10
parts:
  Rb1: resistor 10,14 10,28 22k
  X1: crystal 12,28 12,40 27.145M
  Rb2: resistor 27,28 27,40 10k
  Cb: capacitor 19,14 19,22 0.1u
  Q1: transistor/to92 29,28 36,20 41,30 2SC1815
  L1: inductor 32,14 32,20 1u
  CT: capacitor 38,14 38,20 5-30p
  C1: capacitor 42,20 42,30 22p
  C2: capacitor 42,30 42,40 100p
  Re: resistor 50,30 50,40 1k
  Cant: capacitor 45,20 56,20 2.2p
  AD:
    type: device
    at: 32,-14
    label: Analog Discovery
    pins: W1 2+ V+ 2- GND
    face: bottom
  WIRE:
    type: device
    at: 92,20
    label: Antenna wire 20cm
    pins: ANT
    face: left
wires:
  - AD.W1 -- 9,13 blue
  - AD.2+ -- 11,13 orange
  - AD.V+ -- 30,14 red
  - AD.2- -- 59,9 black
  - AD.GND -- 61,9 black
  - WIRE.ANT -- ANT green
```

</details>

- The copper-clad board is 70×50mm, a 5×7cm board laid sideways. The boxes outside the copper-clad board are the Analog Discovery (AD, top) and the antenna wire (right).
  The wires drawn from the pins of the boxes to the islands are wiring that makes no copper (wires to be soldered), and which island each wire points to and which pin it comes from is given in the table of
  **correspondence between the islands in the figure and the nodes of the schematic (Fig. 1)** (the netlist of `copper-fence check` agrees with the connections of Fig. 1)

  | Island in the figure | Node of the schematic (connected pins) |
  | --- | --- |
  | KEY | top of Rb1. **The wires of W1 (blue) and 2+ (orange, CH2) of the AD** go here. Upper left |
  | BASE | bottom of Rb1, top of X1, top of Rb2, base of Q1 |
  | VCC | +5 V (top of Cb, top of L1, top of C<sub>T</sub>). The upper strip. **V+ of the AD (red)** |
  | COL | collector of Q1, bottom of L1, bottom of C<sub>T</sub>, top of C1, left of Cant |
  | EMI | emitter of Q1, top of Re, bottom of C1, top of C2 |
  | ANT | right of Cant. Solder **the antenna wire (20cm, green)** here |
  | GND (5 via islands) | bottoms of X1, Rb2, Cb, C2 and Re. **All go through vias to the GND plane on the back** |
  | GAD (via island, upper right) | the GND plane on the back. **The wires of GND and 2− (black) of the AD** go here (a spare island on the copper-clad board, with no circuit part connected) |

- Spread the 3 pins of Q1 (2SC1815) to the 3 islands (BASE, COL, EMI) and solder them. The black circle in the figure is
  where the body of Q1 sits, and the pins go B to the left BASE, C to the upper COL and E to the lower right EMI.
  Seen with the flat face toward you, the 2SC1815 is E, C, B from the left, so check the pin order of the real part before bending them
- The + of the power supply (5 V) goes from V+ of the AD to the upper VCC strip, and the − from GND of the AD to the upper right GAD island (the GND plane on the back).
  The W1 wire goes to the left KEY island, and 2+ of CH2 to the same island (2− to GND).
  When connecting the tinySA, remove the antenna wire and run a short coax from the ANT island
- Keep the high-frequency wiring (L1, C<sub>T</sub>, C1, C2, Q1) as short as possible, and in particular keep the pins of C1 and C2 to 5–10mm.
  C<sub>T</sub> is a 30 pF ceramic trimmer (the value in the figure is its range, 5–30 pF)

The netlist of `copper-fence check` has the same connections as the schematic (Fig. 1) (V+ of the AD is VCC, W1 and 2+ are KEY, 2− and GND are GND,
and the antenna wire is ANT).

## Instrument settings

The 27.145 MHz carrier is beyond the range of the oscilloscope (10 MHz or less), so check it on the tinySA spectrum.
The transmitter's power and on-off key come from the Analog Discovery (V+ of Supplies = 5 V, Wavegen W1 at Square, 50 Hz, Amplitude 2.5 V, Offset 2.5 V for 0–5 V).

### tinySA Ultra (transmitter carrier)

Set W1 to DC 5 V (Offset 5 V, Amplitude 0 V) so that the transmitter keeps oscillating,
**remove the antenna**, and connect the far side of Cant to the RF input of the tinySA (50 Ω) with a short coax.

| Setting | Value |
| --- | --- |
| Center / span | 27.145 MHz / 1 MHz |
| RBW | 10 kHz |
| REF | −10 dBm |
| Marker | peak |

## Instrument screen

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/spectrum/14-27mhz-rc-toy.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Transmitter carrier (Cant output into 50Ω)
device: tinysa-ultra
unit: dBm
center: 27.145MHz
span: 1MHz
rbw: 10kHz
points: 450
ref: 0dBm
signal: sine 27.145MHz -9.7dBm
markers: [peak]
```

</details>

The collector amplitude is about 10 Vpp in the LTspice oscillation simulation (5 V<sub>p</sub>. It is fed through L1, so it can swing to twice the supply).
Besides the divider of Cant (2.67 kΩ) and 50 Ω, the collector waveform is distorted, and the voltage across the 50 Ω is 0.104 V<sub>p</sub> in LTspice.
The power is (0.104 V)²/(2×50 Ω) **≈ 108 µW = −9.7 dBm**.
The first rough guide (collector 2 V<sub>p</sub>, 37.5 mV<sub>p</sub>, −18.5 dBm) was an estimate 8 dB smaller than reality. It is a crystal oscillation, so the line is thin, and turning C<sub>T</sub> **does not move the frequency, only the height**
(highest where the tank matches 27.145 MHz).

## Values to check

Calculated values (those marked "rough guide" change with the spread of the parts).

| Measure | Expected value |
| --- | --- |
| emitter current of Q1 (W1 = 5 V) | about 0.88 mA (measure across Re on the DC voltage range of a multimeter: about 0.88 V) |
| tinySA peak | 27.145 MHz, about −10 dBm (−9.7 dBm in LTspice. It moves a few dB with the spread of the parts) |
| turn C<sub>T</sub> | the frequency does not move, and there is a point where the height is largest (calculation 16.3 pF, LTspice around 10 pF. Within the trimmer range of 5–30 pF) |

## Verification with LTspice

The deck is `sim/14-27mhz-rc-toy-tx.cir` (the transmitter oscillation). The 2SC1815 is the same substitute model as in 9-25. The crystal is an equivalent circuit with series resonance at 27.145 MHz (C<sub>s</sub> = 0.02 pF, R<sub>s</sub> = 40 Ω, C<sub>p</sub> = 4 pF),
and L1 has Q = 50 (series 3.4 Ω).
All are assumptions made from rough guides, not measured values. For the transmitter, a small 27.145 MHz current was injected into the base for 30 µs only to ring the crystal,
and it was checked whether oscillation continued (without priming, there is no noise in the simulation and it does not start).
The results of the receiver tuning deck (`sim/14-27mhz-rc-toy-rx.cir`) are in 9-31.

<details><summary>Results table</summary>

| Item | Calculated value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| emitter current of Q1 (W1 = 5 V, before oscillation) | 0.88 mA | 0.90 mA (V<sub>E</sub> 0.90 V) | Agrees |
| oscillation frequency | 27.145 MHz (set by the crystal) | 27.1417 MHz at C<sub>T</sub> = 8 pF, 27.134 MHz at 10 pF, 27.077 MHz at 13 pF | Agrees (pulled by the crystal. The further off, the more it shifts) |
| oscillation and C<sub>T</sub> | tune to about 16.3 pF | oscillates at 8–13 pF, did not start at 14 pF or more | Corrected (16.3 pF is the value ignoring capacitance. In practice around 10 pF is good) |
| collector amplitude | 2 V<sub>p</sub> (rough guide) | about 10 Vpp (5 V<sub>p</sub>) | Corrected (8 dB larger) |
| amplitude and power into 50 Ω (tinySA) | 37.5 mV<sub>p</sub>, −18.5 dBm | 0.104 V<sub>p</sub>, −9.7 dBm (C<sub>T</sub> = 10 pF) | Corrected (to around −10 dBm) |
| values checked by calculation only | next line | from the formulas | Agrees |

</details>

Values by calculation only (the formulas solved in Python): divider open-circuit voltage 1.5625 V, Thévenin resistance 6.875 kΩ, I<sub>E</sub> 0.882 mA, C1 and C2 in series 18.03 pF,
tank resonance 33.19 to 22.97 MHz, C<sub>T</sub> 16.35 pF, reactance of Cant 2.665 kΩ, reactance of C2 58.6 Ω, 1.19 Ω for 7 nH of pins.

The reach of the radio wave and the field strength for very-low-power radio, and measuring the stray capacitance of the islands, are out of scope (the estimates are as in the text).

## Parts

| Part | Value / part number | Notes |
| --- | --- | --- |
| Q1 | 2SC1815 | f<sub>T</sub> is 80 MHz minimum. Enough for 27 MHz |
| X1 | crystal 27.145 MHz (HC-49/U) | for toy radio control and CB. A third-overtone part is fine |
| L1 | 1 µH (axial micro inductor) | |
| C<sub>T</sub> | ceramic trimmer 5–30 pF | |
| C1 / C2 / Cant | 22 pF / 100 pF / 2.2 pF | ceramic (C0G) |
| Cb | 0.1 µF | |
| Rb1 / Rb2 / Re | 22 kΩ / 10 kΩ / 1 kΩ | |
| Antenna | 20cm wire | do not extend it |

## Sources

Original work. The upper limits of field strength for very-low-power radio stations (general: 322 MHz or below, 500 µV/m at a distance of 3m;
radio control: 26.9–27.2 MHz and other bands, 200 µV/m at a distance of 500m) are from Article 6 of the Enforcement Regulations for the Radio Act and
[総務省 電波利用ホームページ「微弱無線局の規定」](https://www.tele.soumu.go.jp/j/ref/material/rule/) (Ministry of Internal Affairs and Communications, radio use website, "Rules for very-low-power radio stations").
