---
book: circuits
chapter: 9
id: 9-6
title: Superregenerative FM Radio
tier: 100
source: 自作
board: CB
era: 古
ja: ee4853174793978ced150d1a7fb208ae68ab36f4
---

# 9-6 Superregenerative FM Radio

**Superregenerative detection** is an old method that uses the same Colpitts oscillator circuit as 9-4 for reception **while deliberately making it start and stop oscillating intermittently**, and gets high sensitivity from one transistor.
Listen to FM broadcasts on an earphone. The procedure for viewing the oscillation the receiver gives off with the tinySA is split out into 9-30.
A superregenerative receiver for the FM broadcast band does not work as an exercise at 3 MHz or below, so it is placed in the Introductory tier and built on a copper-clad board.
The Analog Discovery 3 and oscilloscope figures are not included (75–110 MHz is above 10 MHz and cannot be seen on the oscilloscope. 9-30 makes it a spectrum figure).

> [!WARNING]
> This circuit is **receive only**, but a superregenerative detector is always oscillating itself, and **a very small amount of radio wave leaks out** of the antenna.
> To stay within the range of a **very-low-power radio station** as in 9-4 (322 MHz or below, 500 µV/m or less at a distance of 3 m, Article 6 of the Enforcement Regulations for the Radio Act),
> keep **the antenna short and the coupling weak (Cant stays small)**. Do not add a long antenna or RF amplification.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/06-superregen-fm.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 FM superregen receiver, Colpitts with quench
parts:
  VCC: vcc 2,1 5V
  L1: inductor 10,1 10,4 100n
  Cb: capacitor 3,1 3,3 0.1u
  GCb: ground 3,3
  Cant: capacitor 14,4 15,4 2.2p
  ANT: antenna 16,4
  VC1: capacitor-var 13,7 13,9 l=$\mathrm{VC}_1$
  GVC: ground 13,10
  Q1: npn 10,6 2SC3355L
  C1: capacitor 12,5 12,7 33p
  C2: capacitor 12,8 12,10 33p
  GC2: ground 12,10
  Re: resistor 10,8 10,10 470
  GRe: ground 10,10
  Rb1: resistor 5,1 5,4 10k
  Rb2: resistor 5,6 5,8 4.7k
  GRb2: ground 5,8
  Rq: resistor 6,6 8,6 330k
  Cq: capacitor 8,6 8,8 100p
  GCq: ground 8,8
  Raf: resistor 12,2 15,2 4.7k
  Caf: capacitor 17,2 17,5 0.01u
  GCaf: ground 17,5
  Cout: capacitor 18,2 20,2 1u
  EAR: earphone 23,3 23,5 l=$\mathrm{EAR}$
  GEAR: ground 23,5
wires:
  - 2,1 -- 10,1
  - 10,4 -- Q1.C
  - 10,4 -- 11,4
  - 11,4 -- 12,4
  - 12,4 -- 13,4
  - 13,4 -- 14,4
  - 12,4 -- 12,5
  - 15,4 -- 16,4
  - 13,4 -- 13,7
  - 13,9 -- 13,10
  - 12,7 -- 12,8
  - Q1.E -- 10,8
  - 10,8 -- 12,8
  - 5,4 -- 5,6
  - 5,6 -- 6,6
  - 8,6 -- Q1.B
  - 11,4 -- 11,2
  - 11,2 -- 12,2
  - 15,2 -- 18,2
  - 20,2 -- 21,2
  - 21,2 |- 23,3
```

</details>

- **The tank and oscillator circuit are almost the same as 9-4**: a Colpitts of L1 (100 nH) and C1 and C2 (33 pF and 33 pF). The combined capacitance is C<sub>s</sub> = 33p×33p/(33p+33p) **= 16.5 pF**
- **Tuning**: tune with the knob of **VC1 (the FM side of a polyvaricon, 4.5–24.5 pF)** in parallel with L1. The tank capacitance is C<sub>s</sub> + VC1 = 21–41 pF, and
  f<sub>0</sub> = 1/(2π√(100 nH×C)) (π is pi) **≈ 79–110 MHz** (calculated value). With the stray capacitance, the feedback capacitance C<sub>re</sub> of Q1
  (at most 1.0 pF, VCB=10 V, 1 MHz) and the inductance of the pins, it drops to roughly 74–102 MHz (the estimate is in 9-30; not measured).
  It can cover the FM broadcast band (76.1–95.0 MHz, including wide FM)
- **Why Q1 is the 2SC3355L (UTC, TO-92, 20 yen each at Akizuki Denshi)**: to get oscillation and sensitivity around 100 MHz,
  a transistor whose current gain is well above 1 is needed. With the 2SC1815 (fT minimum 80 MHz), |h<sub>fe</sub>| ≈ f<sub>T</sub>/f is only
  **about 0.7–1.1** at 75–110 MHz. The 2SC3355 has an fT of **typically 7 GHz**, about 70 at 100 MHz. Even if fT drops at the under 1 mA of this circuit, there is a margin of an order of magnitude. The ratings (VCEO 12 V and so on) and h<sub>FE</sub> 50–300 are the same as 9-27
- **The bias current**: the midpoint of Rb1 and Rb2 is 5 V×4.7k/14.7k ≈ 1.6 V (internal resistance 10k∥4.7k ≈ 3.2 kΩ).
  It enters the base through Rq (330 kΩ), and with V<sub>BE</sub> = 0.7 V, I<sub>C</sub> ≈ (1.6 V−0.7 V) / (Re×(1+1/h<sub>FE</sub>) + (Rq+3.2 kΩ)/h<sub>FE</sub>).
  With h<sub>FE</sub> = 50, 100 and 300, **I<sub>C</sub> ≈ 0.13 mA, 0.24 mA and 0.57 mA** (calculated values).
  V<sub>CE</sub> is 4.7 V or more, so it neither saturates nor breaks. Do not change Rq; if the sensitivity is not enough,
  choose a unit with a larger h<sub>FE</sub>
  VC1 uses only the FM side of an AM/FM two-gang capacitor, with the rotor (E) at GND (it shifts less when a hand comes near)
- **The quench circuit is the difference from 9-4**: current is sent from the midpoint of the bias **through Rq (330 kΩ)** to the base,
  and from the base only **Cq (100 pF)** goes to GND. As the oscillation grows, the DC potential of the base moves and it stops (quench), and when Cq has fully discharged through Rq it starts again
- **Quench frequency** f<sub>q</sub> ≈ 1/(Rq×Cq) = 1/(330 kΩ×100 pF) **≈ 30.3 kHz** (a rough estimate from the time constant alone. It changes with hFE and the strength of oscillation. See the LTspice section).
  It is just above the audible range, and with no signal the quench noise may be faintly heard
- **How it receives**: each time the oscillation stops, it grows again from the small voltage left in the tank (normally noise) as a seed.
  When a radio wave enters through Cant, the seed is larger and the oscillation rises sooner. Its average moves with the strength of the signal and becomes the loudness of the sound. **FM has a constant amplitude**, so shift the tuning slightly from the center of the broadcast wave,
  and on the slope of the resonance peak turn the wobble of frequency into a wobble of amplitude (slope detection. 9-13)
- **Taking out the audio**: the CR low-pass of Raf (4.7 kΩ) and Caf (0.01 µF)
  (f<sub>c</sub> = 1/(2πRC) ≈ 3.4 kHz) drops the RF and the quench, and passes only the audio to EAR through Cout (1 µF)
- **Earphone**: EAR is a ceramic (piezoelectric) type (capacitance about 15 nF, 20 MΩ or more at DC).
  Its impedance is **about 10 kΩ at 1 kHz** (1/(2π×1 kHz×15 nF) ≈ 10.6 kΩ), and about 100 kΩ at 100 Hz.
  A dynamic type of 8 Ω or 32 Ω does not sound with the small current through Raf.
  The capacitance of the earphone enters in parallel with Caf through Cout (about 25 nF), and the cutoff
  drops to 1/(2π×4.7 kΩ×25 nF) **≈ 1.4 kHz**. Voices can be made out, but they sound muffled

### Verification with LTspice

In `sim/06-superregen-fm.cir`, the circuit of Fig. 1 (with Cant into a 50 Ω load) was run as a transient analysis of 60 µs from the supply turning on.
Q1 is a substitute model of the 2SC3355 (the same as `sim/04-fm-transmitter.cir`; an assumption made from rough guides). The stray capacitance of the islands and the inductance of the pins are not included.
The operating point was read with `.op`, and the frequency and quench from the waveform of the transient analysis.

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| DC across Re (hFE 50, 100, 300) | 0.06–0.27 V (I<sub>C</sub> 0.13, 0.24, 0.57 mA) | 0.07, 0.13, 0.30 V (I<sub>C</sub> 0.15, 0.27, 0.63 mA) | Agrees (about 10% from the difference between the assumed V<sub>BE</sub> of 0.7 V and about 0.6 V) |
| Oscillation frequency (VC1 = 4.5 pF / 24.5 pF) | Calculated 110 / 79 MHz, 102 / 74 MHz with stray capacitance and pins | 102.2 / 75.8 MHz (value with only Cant and the capacitance of Q1 included) | Agrees |
| Middle of oscillation (VC1 = 14.5 pF) | Calculated about 90 MHz (middle of 21–41 pF) | 86.5 MHz | Agrees |
| Quench frequency | f<sub>q</sub> ≈ 30.3 kHz (= 1/(Rq×Cq)) | About 68 kHz at hFE = 300 (period 14.6 µs, oscillating for 3.3 µs). At hFE = 50 and 100 it **does not quench** and oscillates continuously at a small amplitude (0.3–0.7 Vpp) | Fixed (a caution was added) |

Why it does not quench when hFE is small, and the procedure for reading the real f<sub>q</sub> from the spacing of the sidebands on the tinySA, are in 9-30.
This result depends strongly on the assumptions of the model and is not a measurement. The receiving sensitivity and the sound depend on the antenna and the strength of the broadcast, so they are out of scope.

## Wiring diagram

**Why a copper-clad board**: 75–110 MHz exceeds both the breadboard (3 MHz or less) and the perfboard (10 MHz or less).
The capacitance of the tank is small, 21–41 pF, and the capacitance of holes, contacts and long pins shift the tuning and the conditions of oscillation.
So the circuit is built by the Manhattan method, bridging parts from island to island with short pins on a copper-clad board whose back is all GND.
There is one island per node of the schematic, and the GND nodes go straight down to the GND plane on the back through a via.
The estimate that the stray capacitance of the islands and the inductance of the pins lower the tuning range to about 74–102 MHz is in 9-30. Cut the pins short.

**Checking the range**: 5 V, 1 mA or less (about 0.34 mA in the divider and 0.13–0.57 mA in Q1) and 75–110 MHz are within the range of the copper-clad board (above 10 MHz to 1 GHz). The islands are at least 4 mm wide (3 mm or more), and the gaps at least 1.5 mm (0.3 mm or more). Mains power is not used.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/copper/06-superregen-fm.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 70x50mm
  ground: back
title: Fig. 2 Building it on a copper-clad board (Manhattan)
f: 90M
copper:
  VCC: pad 21,8 26x4mm
  BIAS: pad 22,20 4x4mm
  BASE: pad 32,20 4x6mm
  COL: pad 40.5,12.75 5x13.5mm
  EMI: pad 44,24 12x5mm
  ANT: pad 55,7 4x4mm
  AF: pad 57,18 14x4mm
  OUT: pad 55,33 4x4mm
  GCb: pad 10,18 4x4mm
  VCb: via 10,18
  GB2: pad 22,32 4x4mm
  VB2: via 22,32
  GCq: pad 32,32 4x4mm
  VCq: via 32,32
  GC2: pad 42,31 4x4mm
  VC2: via 42,31
  GRe: pad 47,35 4x4mm
  VRe: via 47,35
  GVC: pad 66,12.5 4x4mm
  VVC: via 66,12.5
  GCaf: pad 63,30 4x4mm
  VCaf: via 63,30
  GEAR: pad 63,43 4x4mm
  VEAR: via 63,43
parts:
  Q1: transistor/to92 31.5,18 38.5,14 38.5,24.5 2SC3355L
  Cb: capacitor 10,8 10,18 0.1u
  Rb1: resistor 22,8 22,19 10k
  Rb2: resistor 22,21 22,32 4.7k
  Rq: resistor 23,20 31,20 330k
  Cq: capacitor 32,22 32,32 100p
  L1: inductor 33,8 39,8 100n
  C1: capacitor 40,19 40,23 33p
  C2: capacitor 42,25 42,31 33p
  Re: resistor 47,25 47,35 470
  Cant: capacitor 42,7 54,7 2.2p
  Raf: resistor 42.5,18 51,18 4.7k
  Caf: capacitor 63,19 63,30 0.01u
  Cout: capacitor 55,19 55,33 1u
  PWR:
    type: device
    at: -14,12
    label: Power 5V
    pins: + -
  VC1:
    type: device
    at: 86,11
    label: VC1
    pins: A E
    face: left
  ANTW:
    type: device
    at: 55,-10
    label: Antenna wire 20cm
    pins: W
    face: bottom
  EAR:
    type: device
    at: 56,60
    label: Earphone
    pins: A B
    face: top
wires:
  - PWR.+ -- 8.5,8 red
  - PWR.- -- GCb black
  - VC1.A -- COL
  - VC1.E -- GVC black
  - ANTW.W -- ANT
  - EAR.A -- OUT
  - EAR.B -- GEAR black
```

</details>

- The board is 70×50 mm, a 5×7 cm board laid sideways, FR-4, 1.6 mm, double-sided 1 oz. Strip the front leaving only the islands (or glue on copper sheet), and
  **make the copper on the back all GND**. The lower row is the view from the back, and the round marks are vias. The islands are at least 5 mm from the edge (a 1 cm margin could not be kept)
- **Correspondence between the islands in the figure and the nodes of the schematic** (the netlist of `copper-fence check` agrees with the connections of the schematic)

  | Island in the figure | Node of the schematic (connected pins) |
  | --- | --- |
  | VCC | +5 V (top of Cb, top of Rb1, top of L1, + of the power supply). The upper strip |
  | COL | Collector of Q1, bottom of L1, top of C1, left of Cant, A of VC1, top of Raf |
  | EMI | Emitter of Q1, top of Re, bottom of C1, top of C2 |
  | BIAS | Bottom of Rb1, top of Rb2, top of Rq |
  | BASE | Base of Q1, bottom of Rq, top of Cq |
  | ANT | Right of Cant, the antenna wire (solder it here) |
  | AF | Bottom of Raf, top of Caf, left of Cout |
  | OUT | Right of Cout, A of the earphone |
  | GND (via islands) | Bottoms of Cb, Rb2, Cq, C2, Re and Caf, − of the power supply, E of VC1, B of the earphone. **All go through vias to the GND plane on the back** (a wire may go to any GND island) |

- Seen with the flat face toward you, Q1 (2SC3355L-T92) has B, E, C from the left (UTC datasheet; different from the E, C, B of the 2SC1815). It can differ between manufacturers, so
  check it with the hFE terminal of a multimeter before building
- The straight lines drawn from the black boxes (things outside the board) are wires soldered to the islands
- Keep the high-frequency wiring (L1, C1, C2, Q1, VC1) short, with the pins of C1 and C2 around 5 mm
- L1 is a commercial 100 nH axial coil (not hand-wound)
- Decide the layout of the islands on paper before cutting them out, and check the continuity between islands and the GND plane with a multimeter

## Values to check

Calculated values.

| What to check | Expected value |
| --- | --- |
| Listen to the earphone with no signal | A hissing quench noise (30.3 kHz is a rough estimate from the time constant. 68 kHz in LTspice. Some units may not quench) |
| DC voltage across Re (470 Ω) | About 0.06–0.27 V (calculated value for I<sub>C</sub> 0.13–0.57 mA with hFE 50–300. Moves a little with oscillation) |
| Turn VC1 to tune to a nearby FM station | The noise disappears and the broadcast is heard |
| Turn VC1 from end to end | The receivable frequency moves between about 74 and 102 MHz (an estimate lowered by the stray capacitance and pins from the calculated 79–110 MHz) |
| Make Cant larger (stronger coupling) | The sensitivity rises, but the oscillation leaks out more easily (it easily exceeds the very-low-power range. Keep it at 2.2 pF) |

## Sources

Original work. The technical standard for very-low-power radio stations is Article 6 of the Enforcement Regulations for the Radio Act.
The capacitance and impedance of the crystal earphone come from the specifications of a commercial product
([Kyoritsu Electronics Industry CH905](https://eleshop.jp/shop/g/gE7P361/), 15000 pF, 20 MΩ or more) and
an example of measurement ([Characteristics of ceramic earphones](https://www.crystal-set.com/report/s100.htm), 80–90 kΩ at 100 Hz).
The ratings, fT, Cre and pin order of Q1 (2SC3355L) come from the UTC datasheet
([2SC3355 document at Akizuki Denshi](https://akizukidenshi.com/goodsaffix/2sc3355_utc.pdf)).
The capacitance of the FM side of the polyvaricon (4.5–24.5 pF) comes from the specifications of an AM/FM two-gang polyvaricon
([RPE Parts](https://www.rpe-parts.co.jp/view/item/000000002194)).
