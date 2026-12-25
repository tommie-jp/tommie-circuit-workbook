---
book: circuits
chapter: 9
id: 9-31
title: 27 MHz Receiver (Toy RC) — Light an LED with Tuning, Detection and a Comparator
tier: 200
source: 自作
era: 古
board: [CB, PF]
ja: c816900682d5b6af3b00cdc121922b0a7b8d1490
---

# 9-31 27 MHz Receiver (Toy RC) — Light an LED with Tuning, Detection and a Comparator

Build a receiver for the signal of the transmitter of 9-14 (27.145 MHz, OOK keyed by W1). It receives with a tuned circuit set to the same frequency,
decides on the detected envelope with an LM358 comparator, and lights an LED. Key the transmitter with a square wave from W1,
and watch the LED of the receiver blink in the same rhythm.
With W1 at 50 Hz the LED blinks 50 times a second, but to the eye it looks like a continuous light (a little dim) and the flicker is hardly noticeable.
To see the blinking with your eyes, lower W1 to 2 Hz. The keying at 50 Hz is checked on the oscilloscope waveform (Fig. 4).
The RF part of the receiver (Fig. 2) is built on a copper-clad board and the low-frequency part (Fig. 3) on a perfboard.

> [!WARNING]
> Handle the transmitter as in the warning of 9-14 (within the range of a **very-low-power radio station**. Do not add an amplifier stage or extend the antenna).
> Do the experiment on a desk (about 10 cm between the transmitting and receiving antennas), and do not leave it transmitting.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/31-27mhz-rc-toy-receiver.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Receiver (tuning, detector, LM358 comparator, LED)
parts:
  ANT: antenna 2,3
  Cc: capacitor 4,3 6,3 10p
  L2: inductor 8,3 8,6 1u
  GL2: ground 8,6
  CT2: capacitor-var 10,3 10,6 l=$\mathrm{C_{T2}}$
  GCT2: ground 10,6
  C3: capacitor 12,3 12,6 22p
  GC3: ground 12,6
  D1: diode 14,3 16,3 1SS108
  Cd: capacitor 17,3 17,6 1n
  GCd: ground 17,6
  Rd: resistor 19,3 19,6 100k
  GRd: ground 19,6
  M1: voltmeter 21,3 21,6 l=$\mathrm{CH1}$
  GM1: ground 21,6
  U1: opamp 25,4 +up
  VCC: vcc 20,7 5V
  Rt1: resistor 20,7 20,9 100k
  Rt2: resistor 22,9 22,11 1k
  GRt2: ground 22,11
  Rled: resistor 28,4 30,4 470
  LED: led 32,4 32,7 l=$\mathrm{LED}$
  GLED: ground 32,7
wires:
  - 2,3 -- 4,3
  - 6,3 -- 12,3
  - 12,3 -- 14,3
  - 16,3 -- 21,3
  - 21,3 -| U1.+
  - 20,9 -- 22,9
  - 22,9 -- 24,9
  - 24,9 -| U1.-
  - U1.out -- 28,4
  - 30,4 -- 32,4
notes:
  - text 26,2 blue: "LM358 PIN 5:+ PIN 6:- PIN 7:out"
  - text 26,11 blue: "PIN 8:+5V PIN 4:GND"
spice:
  U1: vp=5 vn=0
```

</details>

- **Tuning**: L2 (1 µH) in parallel with C3 (22 pF) and CT2 (5–30 pF) gives 27–52 pF and can cover
  **22.1–30.6 MHz** (calculated value). For 27.145 MHz, CT2 ≈ 34.4 pF − 22 pF **≈ 12.4 pF**.
  At resonance the reactance of L2 is 2π (π is pi)×27.145 MHz×1 µH **≈ 171 Ω**; with a Q of 50
  the tank looks like a resistance of about 8.5 kΩ. The antenna is weakly coupled through Cc (10 pF)
- **Detection**: D1 (1SS108, Schottky) extracts the envelope. The time constant of Cd (1 nF) and Rd (100 kΩ)
  is **100 µs**, much longer than the period of 27 MHz (37 ns) and much shorter than the keying period (20 ms),
  so **a DC level stands only while the signal is present, and falls in about 0.1 ms when it stops**
- **Decision**: the second unit of the LM358 is used as a comparator. PIN 6 (−) gets **49.5 mV** (calculated value), 5 V divided by Rt1 and Rt2
  (100 kΩ and 1 kΩ). When the detected voltage exceeds this,
  PIN 7 goes H (about 3.5 V for an LM358 on a 5 V supply) and the LED lights. The LED current is
  (3.5−2.0)/470 **≈ 3.2 mA** (rough guide)
- The input common-mode range of the LM358 includes GND, so it can compare a few tens of mV (the reason for choosing a single-supply op amp)
- The `opamp` symbol in the figure is the second unit (PIN 5–7) of the LM358 (DIP8). Its supply is PIN 8 = +5 V, PIN 4 = GND.
  The unused first unit has its inputs PIN 2 and PIN 3 connected to GND (Fig. 3)

## Wiring diagram

**The reason for a copper-clad board** is the same as in 9-14 (27.145 MHz exceeds the rough limits of both the breadboard and the perfboard, and the tuning capacitance is small, 5–50 pF).
The way of building (Manhattan, all the copper on the back is GND, islands and vias, the board size and the continuity check) is also as in 9-14.
The largest island of the receiver, the tuning island TANK (22×4 mm, 88 mm²), is **about 2.1 pF** by the parallel-plate formula (9-14). That is about 6 % of the total 34.4 pF,
and resonance drops by about 3 % (0.8 MHz). The trimmer C<sub>T2</sub> can follow it within its 5–30 pF range (a rough guide, not measured).

**Range check**: voltage 5 V, current 0 for the RF part of the receiver (it needs no power supply), and frequency 27.145 MHz are within the range of the copper-clad board (above 10 MHz to 1 GHz).

**Why the low-frequency part is split onto a perfboard**: of the receiver, the LM358 comparator and the LED
(Fig. 3) are a low-frequency circuit with an amplifier stage (LM358) and paths for supply current, and the signals they handle are only the 50 Hz
keying after detection and DC. That is within the range of 10 MHz or less, so a perfboard is enough. Putting this on the same copper-clad board as the RF islands
would make cutting and area expensive, and the paths for the LM358 supply and the LED current would pass near the tuning island
and disturb the tuning. So the receiver is **split into 2 boards: Fig. 2 (RF part, copper-clad board) and Fig. 3 (low-frequency part, perfboard)**.
The boards are joined by 2 wires: the detector output (DET) and GND. GND goes from the copper on the back of Fig. 2 with
a short wire to one point of the GND strip (row w) of Fig. 3. The transmitter (Fig. 2 of 9-14) is a single board with only the oscillator, so it is not split.
Both Fig. 2 and Fig. 3 draw the instruments outside the board (the AD, the antenna wire and the link between the boards) as boxes, with wires from their pins to the islands or holes.
Fig. 3 is powered from V+ and GND of the AD (5 V from Supplies), and the RF part of the receiver (Fig. 2) needs no power supply.
No supply decoupling capacitor (0.1 µF) is placed at the entrance of Fig. 3. The current is only the LED's about 3 mA and the signal is 50 Hz keying, so supply wobble is not a problem (decoupling goes in stages with large currents or fast signals).

### RF part of the receiver (copper-clad board)

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/copper/31-27mhz-rc-toy-receiver.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 70x50mm
  ground: back
title: Fig. 2 RF part of the receiver (copper-clad, Manhattan)
f: 27.145M
copper:
  ANT: pad 8,20 4x4mm
  TANK: pad 27,20 22x4mm
  DET: pad 50,20 12x4mm
  GL2: pad 19,32 4x4mm
  VL2: via 19,32
  GCT: pad 27,32 4x4mm
  VCT: via 27,32
  GC3: pad 35,32 4x4mm
  VC3: via 35,32
  GCd: pad 46,32 4x4mm
  VCd: via 46,32
  GRd: pad 52,32 4x4mm
  VRd: via 52,32
  GAD: pad 60,10 4x4mm
  VAD: via 60,10
parts:
  Cc: capacitor 8,20 17,20 10p
  L2: inductor 19,20 19,32 1u
  CT2: capacitor 27,20 27,32 5-30p
  C3: capacitor 35,20 35,32 22p
  D1: schottky 37,20 45,20 1SS108
  Cd: capacitor 46,20 46,32 1n
  Rd: resistor 52,20 52,32 100k
  AD:
    type: device
    at: 52,-14
    label: Analog Discovery
    pins: 1+ 1- GND
    face: bottom
  WIRE:
    type: device
    at: -22,20
    label: Antenna wire 20cm
    pins: ANT
    face: right
  NEXT:
    type: device
    at: 92,26
    label: To board of Fig. 3
    pins: DET GND
    face: left
wires:
  - AD.1+ -- 50,18 green
  - AD.1- -- 59,9 black
  - AD.GND -- 61,9 black
  - WIRE.ANT -- ANT green
  - 55,20 -- NEXT.DET green
  - NEXT.GND -- GRd black
```

</details>

- The copper-clad board is the same 5×7 cm laid sideways (70×50 mm) as the transmitter. The boxes outside the copper-clad board are the AD (top), the antenna wire (left) and the board of Fig. 3 (right).
  **Correspondence between the islands in the figure and the nodes of the schematic (Fig. 1)**

  | Island in the figure | Node of the schematic (connected pins) |
  | --- | --- |
  | ANT | Left of Cc. **The antenna wire (20 cm, green)** goes here |
  | TANK | Right of Cc, top of L2, top of C<sub>T2</sub>, top of C3, anode of D1 |
  | DET | Cathode of D1, top of Cd, top of Rd. **The detector output**. The 1+ of AD CH1 (green) and the wire to the board of Fig. 3 (green, to PIN 5 of Fig. 3) go here |
  | GND (5 via islands) | Bottoms of L2, C<sub>T2</sub>, C3, Cd and Rd. All go through vias to the GND plane on the back. The GND wire (black) to the board of Fig. 3 comes from the island under Rd at the right end |
  | GAD (via island, top right) | The GND plane on the back. The 1− and GND (black) wires of AD CH1 go here |

- Stand the top ends of L2 (19 mm), C<sub>T2</sub> (27 mm) and C3 (35 mm) on the tuning island TANK, and drop their bottom ends to the via islands.
  D1 (1SS108) bridges from the right end of TANK to DET. The cathode is the striped side
- The DET and GND pins of the right box "To board of Fig. 3" are 2 wires that connect straight to **the DET and GND pins of the lower frame "From Fig. 2"** of Fig. 3
  (DET from the island DET, GND from the GND plane on the back)
- The RF part of the receiver needs no power supply, so V+ of the AD is not connected. Touch 1+ of CH1 to DET and 1− to GND
- C<sub>T2</sub> is a 30 pF ceramic trimmer (the value in the figure is the range 5–30 pF)

### Low-frequency part of the receiver (perfboard)

**Range for building on a perfboard**: voltage 5 V, current only the LED's about 3.2 mA and the few hundred µA of the threshold divider
(500 mA or less per wire), and signals of 50 Hz keying and DC (10 MHz or less). The perfboard is the first one, 5×7 cm (18×24 holes,
1.6 mm FR-4, double-sided plated-through holes), and everything fits with a margin of 1 hole around the parts and wires.
The figure is seen from the component side, and the part pins go through the holes and are soldered on the solder side at the back.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/perfboard/31-27mhz-rc-toy-receiver.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 5x7cm
  h: 1.6mm
  material: FR-4
  slots: on
title: Fig. 3 Low-frequency part (component side)
points:
  NC_PIN1: i6
parts:
  PREV:
    type: device
    at: z2
    label: From Fig. 2
    pins: DET GND
  AD:
    type: device
    at: -c4
    label: Analog Discovery
    pins: V+ GND
  SC:
    type: device
    at: z9
    label: AD CH1
    pins: 1+ 1-
  U1: dip8 i9 r90 LM358
  Rt1: resistor e12 i12 100k
  Rt2: resistor k12 q12 1k
  Rled: resistor d15 h15 470
  LED: led i15 m15 red i=3.2mA vf=2.0V
wires:
  - AD.V+ -- c4 red
  - c4 -- c9 red
  - c9 -- c12 red
  - c12 -- e12 red
  - c9 -- i9 red
  - AD.GND -- a5 black
  - a5 -- a18 black
  - a18 -- w18 black
  - w18 -- w15 black
  - w15 -- w12 black
  - w12 -- w10 black
  - w10 -- w6 black
  - w6 -- w5 black
  - w5 -- w3 black
  - PREV.GND -- w3 black
  - l6 -- w6 black
  - j6 -- k6 black
  - k6 -- l6 black
  - q12 -- w12 black
  - m15 -- w15 black
  - PREV.DET -- n2 green
  - n2 -- n4 green
  - n4 -- n9 green
  - SC.1+ -- n9 blue
  - SC.1- -- w10 black
  - n9 -- l9 green
  - i12 -- k12 orange
  - k9 -- k12 orange
  - j9 -- j10 white
  - j10 -- d10 white
  - d10 -- d15 white
  - h15 -- i15 white
```

</details>

- The red strip in row c at the top is +5 V (V+ of the AD), and the black strip in row w at the bottom is GND. The GND of the AD goes right along row a at the top, down column 18, and to w18.
  There are 2 AD boxes: the top left is the power supply (V+, GND), and the one in the middle at the bottom is 1+ and 1− of CH1 (AD CH1. 1+ goes to n9 in column 9, 1− to w10 in column 10.
  The 1+ wire crosses the GND strip in row w at only one point).
  The GND from the board of Fig. 2 comes from below the perfboard to w3 (the GND of the 2 boards is joined at one point)
- Stand U1 (LM358, DIP8) across columns 6 and 9. The left column is PIN 1, 2, 3, 4 from the top,
  and the right column is PIN 8, 7, 6, 5 from the top (the pin names are printed on the body). PIN 8 (i9) goes to the +5 V brought down from c9.
  PIN 4 (l6) goes down column 6 to w6 and to the GND strip. The inputs PIN 2 and PIN 3 (j6, k6) of the unused first unit are also
  wired to PIN 4 and to GND. PIN 1 (OUT1) is left unconnected
- **Detector output (green)**: receive DET from the board of Fig. 2 at n2, run it right along row n to n9, and from there up to l9
  (**PIN 5** of the LM358). On the way it crosses the GND wire of column 6 (the half circle in the figure).
  The 1+ of CH1 (blue) comes up column 9 to n9 (the same potential as the DET island of Fig. 2). The 1− (black) comes up column 10 to the GND strip at w10
- At **PIN 6 (k9)** are Rt1 (column 12, top end at the +5 V brought down from c12) and Rt2 (column 12, bottom end to the GND strip at w12).
  An orange wire goes from PIN 6 to k12, and another orange wire from the bottom end of Rt1, i12, to k12.
  This is the 49.5 mV threshold
- From PIN 7 (j9) a white wire goes out to j10, up column 10 to d10, and right along row d to d15 (crossing the +5 V branch to Rt1 in column 12).
  It goes down column 15 through Rled (d15 to h15) → LED (i15 to m15). The cathode of the LED (m15) goes down column 15 to w15 and to the GND strip.
  Running the white wire straight right along row j would cross the orange wire joining Rt1 and Rt2 (column 12), so it is routed over the top

Together, the netlists of `copper-fence check` and `perfboard-fence check` give the same connections as the schematic (Fig. 1).
The node of D1, Cd and Rd in Fig. 1 (DET in Fig. 2) and GND connect through DET and GND of the box
"To board of Fig. 3" in Fig. 2 and "From Fig. 2" in Fig. 3. In Fig. 2 the AD has 1+ on DET and
1− and GND on GND; in Fig. 3 the AD has V+ on +5 V, GND and 1− of CH1 on GND, and 1+ on DET (the same as 1+ and 1− of the voltmeter CH1 in Fig. 1).

## Instrument settings

The 50 Hz keying and the detector output are viewed as waveforms on the Analog Discovery oscilloscope. The transmitter is the board of Fig. 2 of 9-14, powered from the AD and keyed by W1.

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V (+5 V of both the transmitter and the receiver) |
| Wavegen W1 | Square, 50 Hz, Amplitude 2.5 V, Offset 2.5 V (0–5 V) |
| Scope CH2 | W1 (the key of the transmitter). 2 V/div |
| Scope CH1 | Detector output of the receiver (PIN 5 of Fig. 3, the same potential as the top of Rd). 100 mV/div |
| Scope time base | 5 ms/div, trigger on the rising edge of CH2 at 2.5 V |

Place the transmitting and receiving antennas (both 20 cm wires) parallel and 10 cm apart.

## Instrument screen

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/31-27mhz-rc-toy-receiver.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Key (CH2) and detector output (CH1)
time: 5ms/div
trigger: ch2 rising 2.5V
ch1: {wave: square 50Hz 0.15V offset 0.15V | rc 0.1ms, range: 100mV/div, position: -3div}
ch2: {wave: square 50Hz 2.5V offset 2.5V, range: 2V/div, position: -2div}
measure: [vmax, vmin, freq, duty]
```

</details>

CH1 rises and falls at the same 50 Hz and 50 % duty as CH2. The height of 0.3 V is
a rough guide at 10 cm between the antennas, and **it shrinks quickly as the distance grows** (the near field weakens with the square or cube of
the distance). 0.3 V is about 6 times the decision level of 49.5 mV, so the LED lights reliably (with W1 at 50 Hz check it by brightness; to see the blinking, set W1 to 2 Hz).

## Values to check

Calculated values (those marked "rough guide" change with distance and part spread).

| Measure | Expected value |
| --- | --- |
| Detector output CH1 | 50 Hz, 50 % duty, maximum about 0.3 V (rough guide, 10 cm), minimum 0 V |
| Voltage at LM358 PIN 6 | 49.5 mV |
| LED | With W1 at 50 Hz it looks like a steady light (the average brightness is dimmer than with W1 at DC 5 V). Lowering W1 to 2 Hz makes the 2 blinks a second visible, and stopping W1 at 0 V turns it off |
| Turn CT2 of the receiver | CH1 is at its maximum at the calculated 12.4 pF (around 9 pF with the capacitance of the antenna and diode included) |
| Move the antennas 1 m apart | CH1 becomes almost 0 and the LED does not light (a rough guide that it is within the very-low-power range) |

## Verification with LTspice

The deck is `sim/14-27mhz-rc-toy-rx.cir` (tuning of the receiver). The 1SS108 was given I<sub>S</sub> = 20nA, n = 1.05, R<sub>S</sub> = 5 Ω, C<sub>J0</sub> = 1 pF,
the antenna capacitance 3 pF, and L2 the same Q = 50 as L1 of 9-14. All are assumptions made from rough guides, not measured values.

<details><summary>Results table</summary>

| Item | Calculated value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Tuning of the receiver, CT2 = 12.4 pF | 27.145 MHz | 26.1 MHz with the antenna capacitance and the diode. About 9 pF for 27.145 MHz | Fixed (a note was added. Within the trimmer range) |
| Values checked by calculation only | Next row | By formula | Agrees |

</details>

Values from calculation only (the formulas solved in Python): receiver tuning 30.6–22.1 MHz, CT2 12.38 pF, ωL (ω is omega) 170.6 Ω, 8.5 kΩ at Q = 50,
Cd × Rd = 100 µs, comparator threshold 49.5 mV, LED current 3.19 mA (a rough guide assuming an output of 3.5 V).

The detector output of 0.3 V (10 cm between the antennas), the LM358 output of 3.5 V and the LED current are rough guides set by distance and parts, and are out of scope for simulation.
The reach of the signal and the measurement of the stray capacitance of the islands are also out of scope (the estimates are as in the text).

## Parts

The parts of the transmitter are in 9-14.

| Part | Value / part number | Notes |
| --- | --- | --- |
| L2 | 1 µH (axial micro inductor) | |
| C<sub>T2</sub> | Ceramic trimmer 5–30 pF | |
| C3 / Cc | 22 pF / 10 pF | Ceramic (C0G) |
| Cd | 1 nF | |
| D1 | 1SS108 (Schottky) | A 1N60 (germanium) also works |
| Rd / Rt1 / Rt2 / Rled | 100 kΩ / 100 kΩ / 1 kΩ / 470 Ω | |
| U1 | LM358 | Only the second unit is used. The inputs of the first unit go to GND |
| LED | Red LED (V<sub>F</sub> about 2 V) | |
| Antenna | 20 cm wire | Do not extend it |

## Sources

Original work. The rules for very-low-power radio stations are as in the sources of 9-14
([総務省 電波利用ホームページ「微弱無線局の規定」](https://www.tele.soumu.go.jp/j/ref/material/rule/), Ministry of Internal Affairs and Communications).
The pin order of the LM358 is from the TI datasheet (LM358, DIP8: PIN 1 = OUT1, PIN 2 = IN1−,
PIN 3 = IN1+, PIN 4 = GND, PIN 5 = IN2+, PIN 6 = IN2−, PIN 7 = OUT2, PIN 8 = V+).
