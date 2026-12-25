---
book: etc
chapter: 2
id: 2-2
title: Medium-wave radio reception and AM detection — two RF amplifier stages with the 2SC1815
tier: 300
source: 自作
board: [BB, PF]
ja: c6fb79c6e82c29779cd78ab412e88f36e14bcecf
---

# 2-2 Medium-wave radio reception and AM detection — two RF amplifier stages with the 2SC1815

In the whole project, this is ① reception of [01-block.md](01-block.md). It covers receiving NHK Radio 1 (594 kHz in Tokyo)
with a transistor circuit and AM-detecting it into an audio signal.

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/plantuml/02-radio.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
top to bottom direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "Ferrite bar\nantenna + tuned circuit\n(selects 594 kHz)" as ANT
rectangle "RF amplifier, stage 1\n2SC1815" as RF1
rectangle "RF amplifier, stage 2\n2SC1815" as RF2
rectangle "AM detection\n(diode + smoothing)" as DET
rectangle "Audio signal\n(to ② next)" as OUT #FDECEA

ANT --> RF1 : weak RF
RF1 --> RF2 : amplified AM wave
RF2 --> DET : AM wave
DET --> OUT
@enduml
```

</details>

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/02-radio.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 MW AM receiver (tuning, 2 RF stages, AM detection)
parts:
  VC1: capacitor-var 3,5 3,7 l=$\mathrm{VC}_1$
  La: inductor 5,5 5,7 l=$L_{1a}$
  Lb: inductor 5,7 5,9 l=$L_{1b}$
  GL: ground 5,9
  C1: capacitor 7,5 9,5 0.01u
  R1: resistor 11,1 11,3 82k
  VCC1: vcc 11,1 5V
  R2: resistor 11,7 11,9 22k
  GR2: ground 11,9
  Q1: npn 14,6
  Rc1: resistor 14,1 14,3 2.2k l=$R_{C1}$ i=$I_C$
  VCC2: vcc 14,1 5V
  RE1: resistor 14,8 14,10 470 l=$R_{E1}$ i=$I_E$
  CE1: ecap 16,8 16,10 100u l=$C_{E1}$
  GE1: ground 15,10
  C2: capacitor 16,4 18,4 0.01u
  R3: resistor 21,1 21,3 82k
  VCC3: vcc 21,1 5V
  R4: resistor 21,7 21,9 22k
  GR4: ground 21,9
  Q2: npn 24,6
  Rc2: resistor 24,1 24,3 2.2k l=$R_{C2}$ i=$I_C$
  VCC4: vcc 24,1 5V
  RE2: resistor 24,8 24,10 470 l=$R_{E2}$ i=$I_E$
  CE2: ecap 26,8 26,10 100u l=$C_{E2}$
  GE2: ground 25,10
  D1: diode 26,4 28,4 1N60
  C4: capacitor 30,4 30,6 0.01u
  GC4: ground 30,6
  R5: resistor 32,4 32,6 100k i=$I$
  GR5: ground 32,6
  OUT: port 34,4
wires:
  - 3,5 -- 5,5
  - 3,7 -- 3,9 -- 5,9
  - 5,7 -| 7,5
  - 9,5 -- 11,5
  - 11,3 -- 11,7
  - 11,6 -- Q1.B
  - 14,3 -- 14,4
  - 14,4 -- Q1.C
  - Q1.E -- 14,8
  - 14,10 -- 15,10 -- 16,10
  - 14,8 -- 16,8
  - 14,4 -- 16,4
  - 18,4 -- 21,4
  - 21,3 -- 21,7
  - 21,6 -- Q2.B
  - 24,3 -- 24,4
  - 24,4 -- Q2.C
  - Q2.E -- 24,8
  - 24,10 -- 25,10 -- 26,10
  - 24,8 -- 26,8
  - 24,4 -- 26,4
  - 28,4 -- 34,4
notes:
  - text 5,3 small center: ferrite bar
  - text 11.8,5 small blue left: about 1.0 V
  - arrow 11.7,5 11.1,5 blue
  - text 14.8,5 small blue left: about 3.4 V
  - arrow 14.7,5 14.1,5 blue
  - text 13.2,7 small blue right: about 0.34 V
  - arrow 13.3,7 14,7 blue
  - text 14.6,8.3 small blue left: 0.73 mA
  - text 14.6,1.5 small blue left: 0.73 mA
  - text 21.8,5 small blue left: about 1.0 V
  - arrow 21.7,5 21.1,5 blue
  - text 24.8,5 small blue left: about 3.4 V
  - arrow 24.7,5 24.1,5 blue
  - text 23.2,7 small blue right: about 0.34 V
  - arrow 23.3,7 24,7 blue
  - text 24.6,8.3 small blue left: 0.73 mA
  - text 24.6,1.5 small blue left: 0.73 mA
  - text 30,3 small blue center: about 3 V (DC)
  - arrow 30,3.5 30,4 blue
  - text 32.6,4.3 small blue left: 30 µA
  - text 26,10.5 small blue left: Blue values calculated (hFE 200, no signal), from GND
style:
  grid: off
  pitch: 1.2
```

</details>

From the left: the tuned circuit, RF amplifier stage 1 (Q1), stage 2 (Q2) and AM detection (D1).
The supply is a single 5 V supply, and the supply symbol is placed in four places.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/02-radio.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 MW AM receiver on a breadboard
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [2+, V+, GND, 2-, 1-, 1+]
  BAR:
    type: device
    at: top
    label: Ferrite bar
    pins: [TOP, TAP, GND]
  VC1:
    type: device
    at: top
    label: Var cap
    pins: [B, A]
  OUT:
    type: device
    at: top
    label: Detect OUT
    pins: [OUT, GND]
  C1: capacitor/ceramic d5 d7 0.01u
  R2: resistor a6 -t6 22k
  R1: resistor a7 +t7 82k
  Q1: transistor e7(B) e10(C) e13(E) 2SC1815
  Rc1: resistor a10 +t10 2.2k
  RE1: resistor a13 -t13 470
  CE1: capacitor/electrolytic a14 -t14 100u v=16V
  C2: capacitor/ceramic d10 d19 0.01u
  R4: resistor a17 -t17 22k
  R3: resistor a19 +t19 82k
  Q2: transistor e19(B) e21(C) e23(E) 2SC1815
  Rc2: resistor a21 +t21 2.2k
  RE2: resistor a23 -t23 470
  CE2: capacitor/electrolytic a24 -t24 100u v=16V
  D1: diode d21(A) d27(K) 1N60
  C4: capacitor/ceramic a27 -t27 0.01u
  R5: resistor a29 -t29 100k
wires:
  - AD.V+ -- +t12 red
  - AD.GND -- -t16 black
  - AD.2+ -- b10 green
  - AD.2- -- -t18 black
  - AD.1- -- -t26 black
  - AD.1+ -- a28 orange
  - VC1.B -- -t2 black [v10, h18]
  - VC1.A -- a3 yellow [v12, h-22]
  - c3 -- c4 yellow
  - BAR.TOP -- a4 yellow [v20, h-66]
  - BAR.TAP -- a5 purple [v30, h-86]
  - BAR.GND -- -t8 black [v40, h-64]
  - c6 -- c7 blue
  - b13 -- b14 green
  - c17 -- c19 blue
  - c23 -- c24 green
  - c27 -- c28 white
  - d28 -- d29 white
  - OUT.OUT -- b28 white
  - OUT.GND -- -t30 black
notes:
  - arrow f7 e7 blue
  - text f7 tiny blue bold right: ~1.0 V
  - arrow f10 e10 blue
  - text f10 tiny blue bold right: ~3.4 V
  - arrow f13 e13 blue
  - text f13 tiny blue bold right: ~0.34 V
  - arrow f19 e19 blue
  - text f19 tiny blue bold right: ~1.0 V
  - arrow f21 e21 blue
  - text f21 tiny blue bold right: ~3.4 V
  - arrow f23 e23 blue
  - text f23 tiny blue bold left: ~0.34 V
  - arrow f27 e27 blue
  - text f27 tiny blue bold right: ~3 V
  - text tiny blue: "Blue numbers are calculated (hFE 200, no signal). Voltages from GND"
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/02-radio.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 2b MW AM receiver on a perfboard
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
parts:
  BAR:
    type: device
    at: a0
    label: Ferrite bar
    pins: TAP GND TOP
  VC1:
    type: device
    at: f0
    label: Var cap 365pF
    pins: A B
  PS:
    type: device
    at: w0
    label: Power 5V
    pins: GND +5V
  OUT:
    type: device
    at: s0
    label: Detect OUT
    pins: GND OUT
  C1: capacitor/ceramic a11 d11 0.01u
  R1: resistor e17 e12 82k
  R2: resistor e11 e2 22k
  Q1: transistor g10 g11 g12 2SC1815
  Rc1: resistor h17 h13 2.2k
  RE1: resistor g9 g2 470
  CE1: capacitor/electrolytic i9 i2 100u v=16V
  C2: capacitor/ceramic i12 l12 0.01u
  R3: resistor m17 m13 82k
  R4: resistor m12 m2 22k
  Q2: transistor o11 o12 o13 2SC1815
  Rc2: resistor p17 p13 2.2k
  RE2: resistor o10 o2 470
  CE2: capacitor/electrolytic q10 q2 100u v=16V
  D1: diode s13 s9 1N60
  C4: capacitor/ceramic u9 u2 0.01u
  R5: resistor w9 w2 100k
wires:
  - BAR.TAP -- a11
  - BAR.GND -- b2
  - VC1.B -- g2
  - PS.+5V -- x17 red
  - x17 -- p17 red
  - PS.GND -- w2 black
  - OUT.GND -- s2 black
  - OUT.OUT -- t9
  - BAR.TOP -- VC1.A
  - d11 -- e11
  - e12 -- e11
  - e12 -- g12
  - g11 -- h11
  - h11 -- h12
  - h13 -- h12
  - g10 -- g9
  - g9 -- i9
  - h12 -- i12
  - e17 -- h17 red
  - h17 -- m17 red
  - m17 -- p17 red
  - b2 -- e2 black
  - e2 -- g2 black
  - g2 -- i2 black
  - i2 -- k2 black
  - k2 -- m2 black
  - m2 -- o2 black
  - o2 -- q2 black
  - q2 -- s2 black
  - s2 -- u2 black
  - u2 -- w2 black
  - l12 -- m12
  - m13 -- m12
  - m13 -- o13
  - o12 -- p12
  - p12 -- p13
  - o11 -- o10
  - o10 -- q10
  - p13 -- s13
  - s9 -- t9
  - t9 -- u9
  - u9 -- w9
notes:
  - mark t9 orange
  - text v8 orange: CH1
  - mark h12 green
  - text j13 green: CH2
  - mark k2 black
```

</details>

Fig. 2 is the breadboard, and Fig. 2b builds the same circuit on a perfboard. The description below is for Fig. 2; Fig. 2b is described under "Building on a perfboard".

It fits on one half-size (30-column) breadboard. The 5 V supply comes from V+ of the AD3 Supplies (current about 1.6 mA) into column 12 of the top red rail (+) and column 14 of the blue rail (−).
The supply-side and GND-side pins of the parts each reach their rail with one vertical run.

| Place | What to insert |
| --- | --- |
| columns 12 and 14 (top rails) | V+ (red) and GND (black) of the AD3 |
| column 2 (top rail) | terminal B of VC1 (black). − rail |
| columns 3 and 4 | top end of the tuned circuit. Insert A of the variable capacitor (yellow) at `a3` and TOP of the ferrite bar (yellow) at `a4`, and connect columns 3 and 4 with a yellow wire (`c3` to `c4`) |
| column 5 | the tap of the ferrite bar (purple) at `a5`, the left pin of C1 at `d5` |
| columns 6 and 7 | R2 (from `a6` to the − rail), R1 (from `a7` to the + rail), the right pin of C1 (`d7`), the base of Q1 (`e7`). Connect columns 6 and 7 with a blue wire (`c6` to `c7`) |
| column 8 (top rail) | GND of the ferrite bar (black). − rail |
| column 10 | the collector of Q1 (`e10`), Rc1 (from `a10` to the + rail), the left pin of C2 (`d10`) |
| columns 13 and 14 | the emitter of Q1 (`e13`), RE1 (from `a13` to the − rail), CE1 (from `a14` to the − rail). Connect them with a green wire (`b13` to `b14`) |
| columns 17 to 19 | R4 (from `a17` to the − rail), R3 (from `a19` to the + rail), the right pin of C2 (`d19`), the base of Q2 (`e19`). Columns 17 and 19 with a blue wire (`c17` to `c19`) |
| column 21 | the collector of Q2 (`e21`), Rc2 (from `a21` to the + rail), the anode of D1 (`d21`) |
| columns 23 and 24 | the emitter of Q2 (`e23`), RE2 (from `a23` to the − rail), CE2 (from `a24` to the − rail). A green wire (`c23` to `c24`) |
| columns 27 to 30 | the cathode of D1 (`d27`), C4 (from `a27` to the − rail). Cross from column 27 to 28 with a white wire (`c27` to `c28`) and from column 28 to 29 with a white wire (`d28` to `d29`), and connect R5 (from `a29` to the − rail). **The detector output goes from `b28` in column 28 to OUT outside the breadboard with a white wire. GND of OUT goes to `-t30` with a black wire** |

- Wire colors: red is only + supply, black is only GND. Yellow is the top end of the tuned circuit (A of the variable capacitor and TOP of the ferrite bar), purple is the tap of the ferrite bar, blue is base, green is emitter, white is the detector output
- The blue arrows and numbers are the calculated voltages at each node (the same values as the schematic). They point to the transistor pins (B, C, E) and to the detector output (column 27). After building, measure between each point and GND with a multimeter and compare
- The electrolytic capacitors (CE1, CE2) go with + on the emitter side (row `a` side) and − on the rail side
- The pins of the 2SC1815 are E, C, B from the left with the flat face toward you. The B, C, E order in the figure is the order with the flat face away from you
- Take the tap of the ferrite bar from about one sixth of the turns from the ground end. Connect the two ends of the coil (TOP and GND) in parallel with A and B of the variable capacitor. Insert A of the variable capacitor and TOP of the ferrite bar in different holes of the same column so that the wires do not overlap
- The frequency of the circuit on the perfboard is 540 kHz to 1.6 MHz, within the rough guide for a perfboard of 3 MHz or less. The current from the supply is, by calculation, about 1.6 mA for the currents of the two transistors and the bias currents together (estimate)
- Keep the wires in the RF part (columns 4 to 29) as short as possible. Long wires let the output couple back to the input, and the circuit tends to oscillate

### Building on a perfboard

Fig. 2b is the same circuit as Fig. 2, with the same netlist (compared with check: every node matched). A breadboard has contacts that tend to wobble,
and the two RF stages tend to oscillate through coupling, so if you want to keep the build, fix it by soldering.

- The perfboard is 5×7 cm (24 columns × 18 rows, laid horizontally). It is the smallest perfboard in stock that holds the parts and wires, leaving one hole around the edge and the rows for the supply strips.
  The thickness and material are not stated, so it is 1.6 mm FR-4 (double-sided, plated through holes)
- The figure is seen from the component side. The parts go in from the front and the wires are soldered on the back. Bend the part pins to reach like wires, and cross with insulated wire where a pin does not reach
- The + supply runs in the top row (row `17`, red) as one strip from column E to column X, and GND runs in the bottom row (row `2`, black) from column B to column W. Each part stands vertically with its supply-side pin up and its GND-side pin down
- The supply off the perfboard is at the bottom right. +5 V goes straight up column X at the right end to the strip, and GND connects to the bottom strip at column W
- TAP of the ferrite bar goes up column A to the left pin of C1 (`a11`), and GND to the left end of the bottom strip (`b2`). B of the variable capacitor is `g2`. A of the variable capacitor and TOP of the ferrite bar are not put on the perfboard; connect them directly off the perfboard (as in Fig. 2)
- The detector output goes up column T to `t9`. This wire crosses the bottom GND strip (row 2) (a signal wire crossing a supply branch), so make it insulated wire. GND of OUT connects to `s2`
- There are no other wire crossings. The four pins on the base of Q1 (C1, R1, R2 and B of Q1) gather at `e11` and `e12`, which a short wire joins. For Q2 the holes are `m12` and `m13`
- Insert the 2SC1815 with its pins in their own order (E, C, B from the left with the flat face toward you): E, C, B from the bottom, in three holes (rows 10, 11, 12 for Q1; rows 11, 12, 13 for Q2). The flat face points right. **The middle pin is the collector, not the base.** A short wire takes it to the next column on the right (H or P), where it meets Rc
- The + of the electrolytic capacitors (CE1, CE2) is the upper side (emitter side), − is the side of the bottom GND strip
- The orange dot (`t9`) is CH1 of the oscilloscope, the green dot (`h12`) is CH2, the black dot (`k2`) is the GND clip

| Place | What to insert |
| --- | --- |
| row 17 | the + strip. The upper pins of R1 (`e17`), Rc1 (`h17`), R3 (`m17`), Rc2 (`p17`). The supply is `x17` |
| row 2 | the GND strip. The lower pins of R2 (`e2`), RE1 (`g2`), CE1 (`i2`), R4 (`m2`), RE2 (`o2`), CE2 (`q2`), C4 (`u2`), R5 (`w2`) |
| columns A to D | C1 (`a11` to `d11`). The TAP wire comes to `a11` on the left |
| column E | R1 (`e17` to `e12`), R2 (`e11` to `e2`). Connect `e12` and `e11` with a short wire |
| column G | Q1 (`g12` is B, `g11` is C, `g10` is E), RE1 (`g9` to `g2`). Connect `g12` to `e12` |
| column H | Rc1 (`h17` to `h13`). Join `h13`, `h12` and `h11`; connect `h11` to C of Q1 (`g11`) and `h12` to C2 (`i12`) |
| columns I to L | CE1 (`i9` to `i2`), C2 (`i12` to `l12`) |
| column M | R3 (`m17` to `m13`), R4 (`m12` to `m2`) |
| column O | Q2 (`o13` is B, `o12` is C, `o11` is E), RE2 (`o10` to `o2`). Connect `o13` to `m13` |
| column P | Rc2 (`p17` to `p13`). Join `p13` and `p12`; connect `p12` to C of Q2 (`o12`) and `p13` to D1 (`s13`) |
| column Q | CE2 (`q10` to `q2`) |
| columns S to W | D1 (`s13` is A, `s9` is K), C4 (`u9` to `u2`), R5 (`w9` to `w2`). Connect `s9` to `w9` with wire, and take the detector output from `t9` |

This figure has not been built and checked. The voltage is 5 V, the current about 1.6 mA, and the frequency 540 kHz to 1.6 MHz, so it is within the range of a perfboard (12 V or less, 500 mA or less, 10 MHz or less).

### Where to probe with the oscilloscope

**The instrument is the Analog Discovery 3 (AD3).** What we want to see is the 440 Hz audio and the 594 kHz carrier, both within the range of the AD3 (up to 30 MHz). Its input is 1 MΩ, so it adds almost no load even on the collector of Q1 (2.2 kΩ), and the FFT resolution (23 Hz at the finest) separates sidebands 440 Hz apart. The tinySA Ultra is not used. Its input is 50 Ω and cannot be connected directly to a high-impedance node. Its normal mode starts at 100 kHz, so the 440 Hz audio cannot be seen. Its finest resolution (RBW) is 200 Hz too, which makes the sidebands hard to separate.

Use the oscilloscope of the Analog Discovery 3 with the BNC adapter. In Fig. 2, the 1+ and 2+ wires of the AD3 box are the probe tips, and the black 1− and 2− wires are the GND clips.

| Channel | Place (wire in Fig. 2) | What you see |
| --- | --- | --- |
| CH1 (orange) | `a28` in column 28 (detector output, connected to column 27 by a white wire) | the broadcast audio (envelope) riding on about 3 V DC |
| CH2 (green) | `b10` in column 10 (collector of Q1) | the 594 kHz AM wave riding on about 3.4 V DC. The amplitude grows when the tuning is right |
| 1−, 2− (black) | − rail at columns 26 and 15 | reference (0 V) |

- The values are the calculated operating point (blue numbers in the figure), and **the size of the waves changes with the strength of the received signal** (not measured)
- The CH2 probe adds capacitance (a few pF to a dozen or so pF) to the RF part, so the tuning shifts a little. Apply it only while measuring, and retune after removing it
- The audio frequency (a few hundred Hz to a few kHz) and the carrier (594 kHz) are very different, so change the time base to see them. CH1 at 1 ms/div, CH2 at 2 µs/div

The expected screen (a guess) is drawn with the scope fence. **The size of the waves is an assumed value, not measured**. To make the waves easy to see, set CH1 and CH2 to AC coupling with the jumpers of the BNC adapter (cuts components below about 1.6 Hz). The figure shows that screen, with the DC part removed. The inputs on the pins of the AD3 itself are DC coupled only, and the Offset that cancels DC moves only ±2.5 V on the fine scales of 0.5 V/div or less, so the DC of about 3 V cannot be canceled. Read the DC part (about 3 V on CH1, about 3.4 V on CH2) with a multimeter, or set the jumper back to DC and read Avg.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/scope/02-radio-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH1 detector output (AC, 440 Hz tone, guess)
time: 1ms/div
trigger: ch1 rising 0V
ch1: sine 440Hz 50mV
measure: [vpp, freq]
```

</details>

- While the 440 Hz of the time signal is on, a 440 Hz sine wave (period about 2.3 ms) rides on the detector output. The amplitude is assumed to be 50 mV (100 mVpp)
- Broadcast audio does not have a constant level, so ordinary programs do not take this shape

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/scope/02-radio-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 CH2 Q1 collector (AC, 594 kHz carrier, guess)
time: 2us/div
trigger: ch2 rising 0V
ch2: sine 594kHz 100mV
measure: [vpp, freq]
```

</details>

- The period of the carrier is about 1.68 µs, so about 12 periods fit on the screen (20 µs). The amplitude is assumed to be 100 mV (200 mVpp)
- The amplitude grows and shrinks slowly (with periods of a few ms) following the strength of the audio (AM modulation). On the 2 µs/div screen this change cannot be seen. At a time base of 1 ms/div the carrier becomes a densely packed band, and the width of the band changes with the audio

### Viewing with the FFT (spectrum) of the Analog Discovery 3

The same two places can also be seen with the Spectrum (FFT) of WaveForms. It shows **the heights of the carrier and sidebands**, which the waveforms do not. The expected screen (a guess) is drawn with the spectrum fence. **The amplitudes are assumed values (50 mV on CH1, 100 mV on CH2, modulation index 0.3), not measured.** After measuring, put the WaveForms CSV next to the exercise file and overlay it with `data:`.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/spectrum/02-radio-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 5 CH1 detector output spectrum (440 Hz audio, guess)
device: ad3
sweep: 0-1kHz
samples: 8192
window: hann
unit: dBm
ref: 3dBm
signal: sine 440Hz 50mV
markers: [440Hz]
```

</details>

- One peak stands at 440 Hz. A 50 mV<sub>p</sub> sine wave is −16.02 dBm (reading). A 1 V<sub>p</sub> sine wave corresponds to 10.00 dBm
- The DC part of the detector output (about 3 V) appears as a large line at 0 Hz. To make it easier to see, measure with CH1 AC coupled (the jumper of the BNC adapter)

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/spectrum/02-radio-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 6 CH2 Q1 collector spectrum (carrier, sidebands, guess)
device: ad3
center: 594kHz
span: 4kHz
samples: 65536
window: hann
unit: dBm
ref: 3dBm
signal:
  - sine 594kHz 100mV
  - sine 593.56kHz 15mV
  - sine 594.44kHz 15mV
markers: [594kHz, 593.56kHz, 594.44kHz]
```

</details>

| Marker | Frequency | Level (reading) | Meaning |
| --- | --- | --- | --- |
| 1 | about 594 kHz | −10.05 dBm | carrier (100 mV) |
| 2 | about 593.56 kHz | −26.69 dBm | lower sideband (594 kHz − 440 Hz) |
| 3 | about 594.44 kHz | −26.48 dBm | upper sideband (594 kHz + 440 Hz) |

- The sidebands appear on both sides, **separated from the carrier by the audio frequency (440 Hz)**. Their height is m ÷ 2 = 0.15 times the carrier at modulation index m = 0.3, **about 16.5 dB below the carrier**
- The stronger the audio (the larger the modulation index), the higher the sidebands. When the tuning is right, the sidebands are amplified in the same way
- The FFT resolution is set by the sweep width and the number of samples (0.3125 Hz in Fig. 5, 23.28 Hz in Fig. 6). To separate sidebands 440 Hz apart, the resolution must be well finer than the sideband spacing

## How it works

1. **Tuning**: The coil L1 (La + Lb) wound on the ferrite bar and the variable capacitor VC1 resonate in parallel.
   Turn VC1 to the frequency of NHK Radio 1 (594 kHz in Tokyo). The signal is taken from the tap of the coil (between La and Lb).
   With a tap, the load that the input resistance of the next stage puts on the resonant circuit is lighter, and the tuning stays sharp.
2. **RF amplification**: Q1 and Q2 are common-emitter amplifiers, with the base biased by the voltage divider of R1 and R2 (R3 and R4).
   RE and CE (100 µF) ground the emitter at RF to gain more. The stages are joined by C2 (0.01 µF).
3. **AM detection**: The signal at the collector of Q2 is half-wave rectified by D1 (1N60) and smoothed by C4 and R5 to take out the envelope (audio).
   The output carries about 3 V DC, so the next exercise ([03-detect.md](03-detect.md)) takes it with AC coupling.

## Parts

| Part | Value | Note |
| --- | --- | --- |
| Q1, Q2 | 2SC1815 (GR) | NPN. Pins E, C, B from the left with the flat face toward you |
| D1 | 1N60 | germanium detector diode. Small forward voltage drop, suited to small signals |
| R1, R3 | 82 kΩ | upper base resistor |
| R2, R4 | 22 kΩ | lower base resistor |
| RC1, RC2 | 2.2 kΩ | collector load |
| RE1, RE2 | 470 Ω | emitter resistor |
| R5 | 100 kΩ | detector load |
| C1, C2 | 0.01 µF | coupling (ceramic) |
| C4 | 0.01 µF | detector smoothing (ceramic) |
| CE1, CE2 | 100 µF 16 V | electrolytic. + on the emitter side |
| VC1 | 365 pF variable capacitor (for AM) | tuning |
| L1 (La + Lb) | hand-wound coil | wound on the ferrite bar. Aim for about 260 µH in total and adjust by the number of turns. The tap is at about one sixth of the turns from the ground end |

The schematic used as a reference (R1 22 kΩ, RC 4.7 kΩ, RE 1 kΩ) saturates the transistors when run at 5 V,
so the bias was recalculated to the values above.

## Estimate of the operating point (calculated values)

Calculated values assuming hFE 200 and 0.65 V between base and emitter; not measured on hardware.

| Item | Value |
| --- | --- |
| base divider (no load) | 5 V × 22 / (82 + 22) = about 1.06 V |
| collector current | about 0.73 mA |
| emitter voltage | about 0.34 V |
| collector voltage | 5 V − 0.73 mA × 2.2 kΩ = about 3.4 V |
| collector to emitter | about 3.1 V (not saturated) |
| detector output DC | about 3 V (the collector voltage minus the drop of the 1N60) |

Calculated tuning (with L1 at 260 µH): VC1 about 330 pF at 540 kHz, about 270 pF at 594 kHz,
about 38 pF at 1600 kHz. In practice the capacitance of the wiring and the transistors adds to it, so adjust by the number of turns.

## Adjustment and cautions

- Two stages have a large gain, so if it oscillates and whistles, add 100 µF and 0.1 µF
  in parallel at the supply, and build the two stages apart.
- If a strong station nearby pulls it, move the tap toward the ground end.
- Match the number of turns and the value of the variable capacitor to the ferrite bar you have (the estimates are a rough guide).

## Values to check

Values to read with a multimeter and the Analog Discovery 3. The DC values are the calculated values of "Estimate of the operating point" (assuming hFE 200), the waves are readings of Figs. 3 to 6; neither is measured.
The size of the waves changes with the strength of the received signal (the amplitudes in the figures are assumed values).

| Item | Value to check | Basis |
| --- | --- | --- |
| base of Q1, Q2 | about 1.06 V (no-load calculation. 0.99 V in LTspice) | estimate of the operating point |
| emitter of Q1, Q2 | about 0.34 V | estimate of the operating point |
| collector of Q1, Q2 | about 3.4 V | estimate of the operating point |
| detector output DC | about 3 V | estimate of the operating point |
| supply current | about 1.6 mA (estimate) | currents of the two transistors and the bias currents |
| CH1 (detector output, during the 440 Hz time signal) | 440 Hz (period about 2.3 ms). Amplitude assumed 100 mVpp | Fig. 3 |
| CH2 (collector of Q1) | 594 kHz (period about 1.68 µs). Amplitude assumed 200 mVpp | Fig. 4 |
| CH1 spectrum | a peak at 440 Hz (−16.02 dBm for 50 mV<sub>p</sub>) | Fig. 5 |
| CH2 spectrum | sidebands at ±440 Hz on both sides of the 594 kHz carrier. About 16.5 dB below the carrier at modulation index 0.3 | Fig. 6 |

## Verification with LTspice

`sim/02-radio.cir` solves the DC operating point of the two stages of Fig. 1 (a substitute model of the 2SC1815, hFE 200. Not measured).

<details><summary>Results table</summary>

| Item | Value in the text (calculated with hFE 200, V<sub>BE</sub> 0.65 V) | LTspice | Verdict |
| --- | --- | --- | --- |
| base (loaded) | about 1.06 V (no load) | 0.99 V | Agrees (the text value is no-load. The base current lowers it by 6 %) |
| collector current | about 0.73 mA | 0.77 mA | Agrees (V<sub>BE</sub> is 0.63 V in the model) |
| emitter voltage | about 0.34 V | 0.36 V | Agrees |
| collector voltage | about 3.4 V | 3.3 V | Agrees |
| supply current (two stages) | about 1.6 mA | 1.63 mA | Agrees |
| tuning C (L1 = 260 µH at 540 kHz, 594 kHz, 1600 kHz) | about 330 pF, about 270 pF, about 38 pF | 334 pF, 276 pF, 38 pF | Agrees (594 kHz gives 276 pF, 2 % more than "about 270 pF" in the text) |
| period of 594 kHz, period of 440 Hz | about 1.68 µs, about 2.3 ms | 1.68 µs, 2.27 ms | Agrees |
| 50 mV<sub>p</sub> sine wave (50 Ω) | −16.02 dBm | −16.02 dBm | Agrees |
| carrier 100 mV<sub>p</sub>, sidebands (m = 0.3) | −10 dBm, about 16.5 dB below the carrier | −10.00 dBm, −16.5 dB | Agrees |

</details>

## Sources

Original work. See also: [Amplitude modulation (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/振幅変調), [Detection (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/検波),
[Bar antenna (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バーアンテナ), [NHK Radio 1 (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/NHKラジオ第1放送).
