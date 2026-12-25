---
book: etc
chapter: 2
id: 2-3
title: Detecting the time-signal tones — band-pass filters for 440 Hz and 880 Hz and threshold comparison
tier: 300
source: 自作
board: [BB, PF]
ja: a37b3dfcc1de4742a3071c8aa829426948aaa782
---

# 2-3 Detecting the time-signal tones — band-pass filters for 440 Hz and 880 Hz and threshold comparison

> [!WARNING]
> **This project (chapter 2, radio-clock) has not yet been verified with a real circuit.** The schematics, wiring diagrams (breadboard and perfboard) and numbers (operating points, filter values, waveforms, spectra and so on) were made by calculation and estimate, and it is not certain that they work correctly. When you build it, check each step yourself as you go.

In the whole project, this is ② time-signal tone detection of [01-block.md](01-block.md). It takes the 440 Hz and 880 Hz
tones out of the audio signal separately and turns them into T440 and T880, which are "H while that tone is present". For the shape of the time signal, see 01-block.md.

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/plantuml/03-detect.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
top to bottom direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "Audio amplifier\nAC coupled" as AF
rectangle "Band-pass filter\ncenter 440 Hz" as BPF4
rectangle "Band-pass filter\ncenter 880 Hz" as BPF8
rectangle "Rectify + smooth\n(fast attack,\nslow release)" as ENV4
rectangle "Rectify + smooth\n(fast attack,\nslow release)" as ENV8
rectangle "Threshold comparator\nLM393\n(with hysteresis)" as CMP4
rectangle "Threshold comparator\nLM393\n(with hysteresis)" as CMP8
rectangle "T440\n(H = 440 Hz present)" as T4 #FFF8E1
rectangle "T880\n(H = 880 Hz present)" as T8 #FFF8E1

AF --> BPF4
AF --> BPF8
BPF4 --> ENV4
BPF8 --> ENV8
ENV4 --> CMP4
ENV8 --> CMP8
CMP4 --> T4
CMP8 --> T8
@enduml
```

</details>

The 440 Hz warning tone is short, about 0.1 seconds, so the smoothing has a fast attack. The threshold is adjusted with a trimmer. The comparator has positive-feedback hysteresis (about 0.1 V) to keep the output from chattering near the threshold.

## Schematic

The signal is drawn in three figures. The figures are joined by terminals with matching names (AFO and AFI, VB and VBI, TH and THI).

### Input amplifier, reference voltage, threshold

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/03-detect-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Input amplifier, reference voltage, threshold
parts:
  IN: port 1,2
  Cin: capacitor 2,2 4,2 1u
  Rin: resistor 5,2 7,2 10k
  Rf: resistor 9,1 13,1 100k
  U1: opamp 11,4 +down
  AFO: port 17,4
  VCCa: vcc 2,6 5V
  Ra: resistor 2,6 2,8 10k
  Rb: resistor 2,8 2,10 10k
  GRb: ground 2,10
  Cb: ecap 4,8 4,10 10u
  GCb: ground 4,10
  U2: opamp 7,8 +up
  VB: port 13,10
  VCCt: vcc 20,6 5V
  R6: resistor 20,6 20,8 6.2k
  VR1: potentiometer 20,8 20,10
  R7: resistor 20,10 20,12 5.6k
  GR7: ground 20,12
  TH: port 24,9
wires:
  - 1,2 -- 2,2
  - 4,2 -- 5,2
  - 7,2 -- 8,2
  - 8,2 -- 8,1 -- 9,1
  - 8,2 |- U1.-
  - 13,1 -- 14,1
  - 14,1 -- 14,4
  - U1.out -- 14,4 -- 17,4
  - 2,8 -- 4,8
  - 4,8 -| U2.+
  - U2.out -- 9,8
  - 9,8 |- U1.+
  - 9,8 -- 9,10
  - 9,10 -- 6,10
  - 6,10 |- U2.-
  - 9,10 -- 13,10
  - VR1.w -- 24,9
notes:
  - text 9.5,3.4 tiny right: PIN 2
  - text 9.1,5 tiny left: PIN 3
  - text 12.6,4.4 tiny left: PIN 1
  - text 5.9,7.5 tiny right: PIN 5
  - text 5.9,8.5 tiny right: PIN 6
  - text 9.2,8 tiny left: PIN 7
  - text 3,12 small left: U1 and U2 are one LM358 (PIN 8 is +5V, PIN 4 is GND)
  - text 19.2,9 small right: 2 kΩ
style:
  pitch: 1.2
spice:
  U1: vp=5 vn=0
  U2: vp=5 vn=0
```

</details>

- **Input amplifier (U1)**: The detector output of [02-radio.md](02-radio.md) (carrying about 3 V DC) is turned into AC by C<sub>in</sub> and amplified by an inverting amplifier (R<sub>f</sub> ÷ R<sub>in</sub> = 10 times). The output AFO is the audio signal
- **Reference voltage (U2)**: 2.5 V, 5 V divided by R<sub>a</sub> and R<sub>b</sub>, is taken by a voltage follower and becomes VB. It is the center voltage around which the single-supply op amps handle AC, used by the + input of U1 and by the two filters
- **Threshold (R6, VR1, R7)**: 5 V is divided, and VR1 moves TH within about 2.0 V to 2.8 V. The two comparators share it

### 440 Hz detection

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/03-detect-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 440 Hz detection (BPF, rectifier, comparator)
parts:
  AFI: port 1,4
  R1: resistor 3,4 6,4 75k
  C1: capacitor 8,4 11,4 22n
  C2: capacitor 8,1 13,1 22n
  R2: resistor-var 7,5 7,9 2k
  R3: resistor 12,2 17,2 300k
  U3A: opamp 14,4 +down
  VBI: port 3,10
  D1: diode 20,4 23,4 1N4148
  Cp: capacitor 25,4 25,6 1u
  GCp: ground 25,6
  Rp: resistor 27,4 27,6 100k
  GRp: ground 27,6
  Rs: resistor 28,4 30,4 47k
  Rh: resistor 30,2 33,2 2.2M
  U4A: opamp 31,5 +up LM393
  THI: port 29,8
  VCC4: vcc 35,2 5V
  Rpu: resistor 35,2 35,5 10k
  T440: port 38,5
wires:
  - 1,4 -- 3,4
  - 6,4 -- 7,4
  - 7,4 -- 8,4
  - 7,4 -- 7,1 -- 8,1
  - 7,4 -- 7,5
  - 7,9 -- 7,10
  - 3,10 -- 7,10
  - 7,10 -- 12,10
  - 12,10 |- U3A.+
  - 11,4 -- 11,2
  - 11,2 -- 12,2
  - 11,4 |- U3A.-
  - U3A.out -- 17,4
  - 17,4 -- 17,2
  - 13,1 -- 17,1
  - 17,1 -- 17,2
  - 17,4 -- 20,4
  - 23,4 -- 25,4
  - 25,4 -- 27,4
  - 27,4 -- 28,4
  - 30,4 -| U4A.+
  - 30,2 -- 30,4
  - 33,2 -- 33,5
  - 29,8 |- U4A.-
  - U4A.out -- 33,5 -- 35,5 -- 38,5
notes:
  - text 12.5,3.4 tiny right: PIN 2
  - text 13.4,4.6 tiny right: PIN 3
  - text 16,3.6 tiny right: PIN 1
  - text 30,4.5 tiny right: PIN 3
  - text 30,5.6 tiny right: PIN 2
  - text 34,4.6 tiny right: PIN 1
  - text 14,7 small left: U3 is an LM358 (PIN 8 +5V, PIN 4 GND)
  - text 31,7 small left: U4 is an LM393 (PIN 8 +5V, PIN 4 GND)
style:
  pitch: 1.2
spice:
  U3A: vp=5 vn=0
  U4A: vp=5 vn=0
```

</details>

1. **Band-pass filter (U3A)**: A multiple-feedback (MFB) band-pass filter. Center 440 Hz, Q about 9, gain about 2 times
2. **Rectifying and smoothing (D1, C<sub>p</sub>, R<sub>p</sub>)**: The diode picks up the peaks and stores them in C<sub>p</sub>. **It charges fast (attack) and discharges slowly (R<sub>p</sub> × C<sub>p</sub> = 100 ms, release)**. Even a short tone of about 0.1 seconds is stretched long enough for the comparator to decide
3. **Comparator and hysteresis (U4A, R<sub>s</sub>, R<sub>h</sub>)**: When the smoothed voltage exceeds TH, the output T440 goes H (the LM393 has an open-collector output, so 10 kΩ pulls it up to 5 V). Positive feedback through R<sub>h</sub> (2.2 MΩ) from the output to the + input raises the input a little while H and lowers it a little while L. **R<sub>s</sub> (47 kΩ) is required**: it sits between the voltage of C<sub>p</sub> (1 µF) and the + input, and puts the voltage step made by the feedback current onto the + input. Without R<sub>s</sub>, the step is absorbed by C<sub>p</sub> and does not appear

The size of the hysteresis is 5 V divided by R<sub>s</sub> and R<sub>h</sub>.

- Width ΔV (Δ is delta) ≒ 5 V × R<sub>s</sub> ÷ (R<sub>h</sub> + R<sub>s</sub>) = 5 V × 47 kΩ ÷ 2247 kΩ ≒ 0.105 V
- The smoothed voltage (the voltage of C<sub>p</sub>) changes from L to H at TH × (1 + R<sub>s</sub> ÷ R<sub>h</sub>) ≒ TH + 0.05 V, and back from H to L at TH − (5 V − TH) × R<sub>s</sub> ÷ R<sub>h</sub> ≒ TH − 0.055 V. With TH = 2.4 V, it is 2.45 V going up and 2.34 V going down
- Wherever TH is set within 2.0 to 2.8 V, the width is about 0.105 V ± 0.003 V
- The width is made larger than the ripple of the smoothing. Between the 440 Hz peaks C<sub>p</sub> discharges through R<sub>p</sub>, and the ripple is 2.4 V × 2.27 ms ÷ 100 ms ≒ 55 mV (about 27 mV on the 880 Hz side). The width of 105 mV exceeds this
- The input bias current of the LM393 is 250 nA at most; flowing through R<sub>s</sub> (47 kΩ), it gives an offset of about 12 mV, within about a tenth of the width

### 880 Hz detection

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/03-detect-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 880 Hz detection (same as Fig. 2, other values)
parts:
  AFI: port 1,4
  R1: resistor 3,4 6,4 91k
  C1: capacitor 8,4 11,4 10n
  C2: capacitor 8,1 13,1 10n
  R2: resistor-var 7,5 7,9 2k
  R3: resistor 12,2 17,2 330k
  U3B: opamp 14,4 +down
  VBI: port 3,10
  D1: diode 20,4 23,4 1N4148
  Cp: capacitor 25,4 25,6 1u
  GCp: ground 25,6
  Rp: resistor 27,4 27,6 100k
  GRp: ground 27,6
  Rs: resistor 28,4 30,4 47k
  Rh: resistor 30,2 33,2 2.2M
  U4B: opamp 31,5 +up LM393
  THI: port 29,8
  VCC4: vcc 35,2 5V
  Rpu: resistor 35,2 35,5 10k
  T880: port 38,5
wires:
  - 1,4 -- 3,4
  - 6,4 -- 7,4
  - 7,4 -- 8,4
  - 7,4 -- 7,1 -- 8,1
  - 7,4 -- 7,5
  - 7,9 -- 7,10
  - 3,10 -- 7,10
  - 7,10 -- 12,10
  - 12,10 |- U3B.+
  - 11,4 -- 11,2
  - 11,2 -- 12,2
  - 11,4 |- U3B.-
  - U3B.out -- 17,4
  - 17,4 -- 17,2
  - 13,1 -- 17,1
  - 17,1 -- 17,2
  - 17,4 -- 20,4
  - 23,4 -- 25,4
  - 25,4 -- 27,4
  - 27,4 -- 28,4
  - 30,4 -| U4B.+
  - 30,2 -- 30,4
  - 33,2 -- 33,5
  - 29,8 |- U4B.-
  - U4B.out -- 33,5 -- 35,5 -- 38,5
notes:
  - text 12.5,3.4 tiny right: PIN 6
  - text 13.4,4.6 tiny right: PIN 5
  - text 16,3.6 tiny right: PIN 7
  - text 30,4.5 tiny right: PIN 5
  - text 30,5.6 tiny right: PIN 6
  - text 34,4.6 tiny right: PIN 7
  - text 14,7 small left: U3 is an LM358 (PIN 8 +5V, PIN 4 GND)
  - text 31,7 small left: U4 is an LM393 (PIN 8 +5V, PIN 4 GND)
style:
  pitch: 1.2
spice:
  U3B: vp=5 vn=0
  U4B: vp=5 vn=0
```

</details>

The same shape as Fig. 2; only the filter values differ. The center is 880 Hz, Q about 9, gain about 1.8 times. TH and VB are shared with Fig. 2. The hysteresis R<sub>s</sub> (47 kΩ) and R<sub>h</sub> (2.2 MΩ) have the same values as Fig. 2 too, fed back from the output T880 of U4B to the + input.

## Wiring diagram

It is split over three (half-size) breadboards. Between boards, terminals with the same name are joined by wires. There are seven terminals: AF, VB, TH, P440, P880, T440, T880. **5 V and GND are common to the three boards**. Wires to the other boards are shown by device boxes in the figures.

The same three boards can also be built on perfboards. In each figure, a is the breadboard and b is a perfboard with the same circuit, with the same part names and terminals (a and b were compared through the check netlist). The intent is to finish adjusting on the breadboard and then keep it by soldering. The voltage is 5 V, the current about 3 mA, and the frequency at most 880 Hz, so it is within the range of a perfboard (12 V or less, 500 mA or less, 10 MHz or less).

The perfboard is the first in the stock order, 5×7 cm, laid horizontally (24 columns × 18 rows, 1.6 mm FR-4). All three fit on this board. The figures are seen from the component side, with a figure of the solder side (left and right reversed) below. The LM358 and LM393 are inserted rotated 90 degrees (the left column is pins 1 to 4, the right column pins 8 to 5). Putting the three on one board has not been tried. The terminals to the other boards are shown as device boxes off the board in Fig. 4b, and as holes on the edge of the board with their names written beside them in Figs. 5b and 6b.

### Fig. 4: input amplifier, reference voltage and threshold board

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/03-detect-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4a Input amp, VB, threshold (one LM358)
board: half
parts:
  PS:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  IN:
    type: device
    at: bottom
    label: 2-2 detect OUT
    pins: [GND, IN]
  LINK:
    type: device
    at: bottom
    label: To Fig. 5
    pins: [AF, VB, TH, GND]
  U1: dip8 @ e12 LM358
  Cin: capacitor/ceramic i2 i4 1u
  Rin: resistor j4 j8 10k
  Rf: resistor i8 i12 100k
  Ra: resistor a15 +t15 10k
  Rb: resistor b15 b18 10k
  Cb: capacitor/electrolytic d15 d20 10u v=16V
  R6: resistor j20 +b20 6.2k
  VR1: potentiometer g20(A) g22(W) g24(B) 2k
  R7: resistor j24 -b24 5.6k
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t1 black
  - a12 -- +t12 red
  - j15 -- -b15 black
  - a18 -- -t18 black
  - a20 -- -t20 black
  - d13 -- d14 green
  - c13 -- c11 green
  - d11 -- f11 green
  - g11 -- g14 green
  - h8 -- h13 orange
  - IN.IN -- j2 white
  - IN.GND -- -b1 black
  - LINK.AF -- j12 white
  - LINK.VB -- i14 green
  - LINK.TH -- i22 purple
  - LINK.GND -- -b27 black
  - +t30 -- +b30 red
  - -t30 -- -b30 black
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/03-detect-1.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 4b Input amp, VB, threshold (perfboard)
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
parts:
  PS:
    type: device
    at: v22
    label: Power 5V
    pins: +5V GND
  IN:
    type: device
    at: c22
    label: Det out
    pins: IN GND
  LINK:
    type: device
    at: g22
    label: To Fig. 5
    pins: GND AF VB TH
  U1: dip8 k14 LM358
  Cin: capacitor/ceramic j6 m6 1u
  Rin: resistor n9 n6 10k
  Rf: resistor h8 l8 100k
  Ra: resistor p17 p15 10k
  Rb: resistor p13 p4 10k
  Cb: capacitor/electrolytic r13 r4 10u v=16V
  R6: resistor s17 s14 6.2k
  VR1: potentiometer/trimmer s12 t12 u12 2k
  R7: resistor u10 u4 5.6k
wires:
  - PS.+5V -- v17 red
  - v17 -- s17 red
  - s17 -- p17 red
  - p17 -- k17 red
  - k14 -- k17 red
  - PS.GND -- w4 black
  - w4 -- u4 black
  - u4 -- r4 black
  - r4 -- p4 black
  - p4 -- o4 black
  - o4 -- d4 black
  - IN.GND -- d18 black
  - d18 -- d4 black
  - LINK.GND -- g18 black
  - g18 -- d18 black
  - LINK.VB -- i18 green
  - i18 -- i15 green
  - i15 -- l15 green
  - l15 -- l14 green
  - l14 -- m14 green
  - m14 -- m11 green
  - LINK.AF -- h18 white
  - h18 -- h10 white
  - h10 -- k10 white
  - k10 -- k11 white
  - h10 -- h8 white
  - l11 -- l9 orange
  - l9 -- l8 orange
  - l9 -- n9 orange
  - n11 -- o11 black
  - o11 -- o4 black
  - IN.IN -- c6 yellow
  - c6 -- j6 yellow
  - m6 -- n6 orange
  - n14 -- p14 orange
  - p15 -- p14 orange
  - p14 -- p13 orange
  - p13 -- r13 orange
  - s14 -- s12 orange
  - u12 -- u10 orange
  - LINK.TH -- j18 purple
  - j18 -- t18 purple
  - t18 -- t12 purple
style:
  back: on
```

</details>

To build on the breadboard:

- Insert the LM358 (U1) across the gap at `e12`. PIN 8 goes from `a12` to the + rail (red), PIN 4 from `j15` to the bottom − rail (black). The top and bottom rails are joined by the wires at the right end (red and black)
- Input: feed the detector output (OUT) of 2-2 through C<sub>in</sub> (`i2`) and then R<sub>in</sub> (`j4` to `j8`). R<sub>f</sub> goes from `i8` to the column of PIN 1 (`i12`). To the column of PIN 2, an orange wire from `h8` to `h13`
- Reference voltage: R<sub>a</sub> (from `a15` to the + rail), R<sub>b</sub> (`b15` to `b18`) and C<sub>b</sub> (`d15` to `d20`, + on the `d15` side) gather at the column of PIN 5. Connect PIN 6 and PIN 7 with a short green wire (`d13` to `d14`), and run the VB column from `c13` to the left (`c11`), across the gap (`d11` to `f11`), and from `g11` to the column of PIN 3 (`g14`)
- Threshold: R6 (from `j20` to the bottom + rail), trimmer VR1 (`g20` to `g24`), R7 (from `j24` to the − rail). The middle pin of VR1 (`i22`) is TH
- To the board of Fig. 5: AF (`j12`), VB (`i14`), TH (`i22`) and GND

To build on the perfboard:

- The perfboard is 7×5 cm, laid horizontally (24 columns × 18 rows). U1 (LM358) has pin 8 at `k14` and pin 1 at `k11`. The top row 17 is the + strip (red), the bottom row 4 the GND strip (black). The holes for the parts and wires are as in Fig. 4b
- VB: connect pins 7 and 6 (`l14`, `m14`) with a short wire, and to pin 3 (`m11`) run it from `m14` under the DIP (on the solder side)
- Wires cross only where a signal wire crosses a supply branch. VB (green, row 15) crosses the + wire (column K), TH (purple, column T) crosses the + strip (row 17), and IN (yellow, row 6) crosses the GND wire (column D)
- Holes for soldering the wires from outside: IN at `c6`, AF at `h18`, VB at `i18`, TH at `j18`, +5 V at `v17`, GND at `d18` (detector side), `g18` (LINK side) and `w4` (supply side)

### Fig. 5: band-pass filter board

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/03-detect-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 5a BPFs, LM358 (top 880 Hz, bottom 440 Hz)
board: half
parts:
  PS:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  FROM:
    type: device
    at: top
    label: From Fig. 4 (AF split in two)
    pins: [AF440, VB, AF880, GND]
  TO8:
    type: device
    at: top
    label: P 880 Hz (to Fig. 6)
    pins: [P880, GND]
  TO4:
    type: device
    at: bottom
    label: P 440 Hz (to Fig. 6)
    pins: [P440, GND]
  AD:
    type: device
    at: bottom
    label: AD3 (Wavegen, Scope CH1)
    pins: [W1, 1-, 1+]
  U3: dip8 @ e16 LM358
  R1H: resistor a3 a7 91k
  C2H: capacitor/ceramic b7 b17 10n
  C1H: capacitor/ceramic d7 d18 10n
  R2H: resistor c7 c10 2k
  R3H: resistor c17 c22 330k
  R1L: resistor j1 j6 75k
  C2L: capacitor/ceramic i6 i16 22n
  C1L: capacitor/ceramic g6 g17 22n
  R2L: resistor h6 h9 2k
  R3L: resistor h16 h21 300k
wires:
  - PS.+5V -- a16 red
  - PS.GND -- -t17 black
  - FROM.AF880 -- c3 white
  - FROM.VB -- +t2 green
  - FROM.GND -- -t4 black
  - b18 -- b22 green
  - a10 -- +t10 green
  - a19 -- +t19 green
  - TO8.P880 -- a17 orange
  - TO8.GND -- -t25 black
  - i17 -- i21 green
  - j9 -- +b9 green
  - j18 -- +b18 green
  - j19 -- -b19 black
  - TO4.P440 -- j16 orange
  - TO4.GND -- -b25 black
  - FROM.AF440 -- h1 white
  - AD.W1 -- i1 yellow
  - AD.1- -- -b12 black
  - AD.1+ -- g16 orange
  - +t30 -- +b30 green
  - -t30 -- -b30 black
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/03-detect-2.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 5b Band-pass filters (perfboard)
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
points:
  P_440: i18
  V_5V: m18
  P_880: p18
  AF_440: c1
  VB: h1
  GND: j1
  AF_880: t1
parts:
  U3: dip8 m14 r90 LM358
  R1L: resistor c9 c6 75k
  C2L: capacitor/ceramic f16 c16 22n
  C1L: capacitor/ceramic f13 c13 22n
  R2L: resistor h10 c10 2k
  R3L: resistor g16 g13 300k
  R1H: resistor t9 t6 91k
  C2H: capacitor/ceramic q16 t16 10n
  C1H: capacitor/ceramic q12 t12 10n
  R2H: resistor q10 t10 2k
  R3H: resistor p16 p12 330k
wires:
  - V_5V -- m14 red
  - GND -- j11 black
  - VB -- h10 green
  - i10 -- h10 green
  - i12 -- i10 green
  - j12 -- i12 green
  - j12 -- l12 green
  - l12 -- l11 green
  - l11 -- m11 green
  - m11 -- n11 green
  - n11 -- n10 green
  - n10 -- q10 green
  - j14 -- i14 orange
  - i14 -- i16 orange
  - i16 -- g16 orange
  - g16 -- f16 orange
  - P_440 -- i16 orange
  - j13 -- g13 orange
  - g13 -- f13 orange
  - c16 -- c13 white
  - c13 -- c10 white
  - c10 -- c9 white
  - AF_440 -- c6 white
  - m13 -- n13 orange
  - n13 -- n16 orange
  - n16 -- p16 orange
  - p16 -- q16 orange
  - P_880 -- p16 orange
  - m12 -- p12 orange
  - p12 -- q12 orange
  - t16 -- t12 white
  - t12 -- t10 white
  - t10 -- t9 white
  - AF_880 -- t6 white
notes:
  - text j17: P440
  - text n17: 5V
  - text q17: P880
  - text d0: AF440
  - text i0: VB
  - text k0: GND
  - text u0: AF880
style:
  back: on
```

</details>

To build on the breadboard:

- Insert the LM358 (U3) at `e16`. **PIN 5 to 7 above the gap make the 880 Hz filter, PIN 1 to 3 below the gap the 440 Hz filter**. Build the same shape of wiring above and below, shifted left/right by one column
- **The top and bottom + rails of this breadboard are connected to VB (about 2.5 V), not to 5 V.** The supply side of R2 and PIN 3 and PIN 5 (+ inputs) are VB: feed VB from the board of Fig. 4 into `+t2`, and join the top and bottom rails with the wire at the right end. 5 V goes only to PIN 8, directly through one wire (`a16`)
- Feed AF from the board of Fig. 4 **split into two wires**. The 880 Hz side goes to `c3` (the entrance of R1H), the 440 Hz side to `h1` (the entrance of R1L), and the two wires do not overlap on the breadboard. GND of the board of Fig. 4 goes to `-t4`, the GND of the supply to `-t17` right below the supply
- R2 is a 2 kΩ trimmer. The figure draws it as a resistor, but the real part uses the middle pin and one end pin of a trimmer
- P of the 440 Hz side goes from `j16`, P of the 880 Hz side from `a17`, to the board of Fig. 6

To build on the perfboard:

- The perfboard is 7×5 cm, laid horizontally. Insert U3 (LM358) from `m14` rotated 90 degrees. The left column (`j14` to `j11`) is pins 1 to 4, the right column (`m14` to `m11`) pins 8 to 5. **Pins 1 to 3 on the left are the 440 Hz filter, pins 7 to 5 on the right the 880 Hz filter**, and the 880 Hz side is built mirrored left to right. The hole addresses are as in Fig. 5b
- The common node of C<sub>1</sub>, C<sub>2</sub> and R<sub>2</sub> is a vertical wire in column C (`c16` to `c9`) on the 440 Hz side and in column T (`t16` to `t9`) on the 880 Hz side, continuing to R<sub>1</sub>
- VB: pin 3 (`j12`) and pin 5 (`m11`) are joined under the DIP (solder side) via `j12` → `l12` → `l11` → `m11`
- R<sub>2</sub> is a trimmer drawn as a resistor, as in Fig. 5a
- Holes for soldering the wires from outside: AF440 at `c1`, VB at `h1`, GND at `j1`, AF880 at `t1`, P440 at `i18`, +5 V at `m18`, P880 at `p18`. +5 V goes only to pin 8 and GND only to pin 4. No wires cross

### Fig. 6: rectifying, smoothing and comparator board

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/03-detect-3.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 6a Detect, compare (top 880 Hz, bottom 440 Hz)
board: half
parts:
  T8:
    type: device
    at: top
    label: T880 (to 2-4 FSM)
    pins: [T880]
  FROM8:
    type: device
    at: top
    label: From Fig. 5 (P 880 Hz, TH)
    pins: [TH, GND, P880]
  T4:
    type: device
    at: bottom
    label: To 2-4 FSM
    pins: [T440]
  FROM4:
    type: device
    at: bottom
    label: From Figs. 4, 5
    pins: [TH, GND, P440]
  AD:
    type: device
    at: bottom
    label: AD3 (Supplies, Logic)
    pins: [V+, GND, DIO0]
  AD2:
    type: device
    at: bottom
    label: AD3 (Scope CH2)
    pins: [2-, 2+]
  U4: dip8 @ e16 LM393
  D1H: diode d27(A) d23(K)
  CpH: capacitor/ceramic a23 -t23 1u
  RpH: resistor a25 -t25 100k
  RpuH: resistor a15 +t15 10k
  RsH: resistor c19 c23 47k
  RhH: resistor d17 d19 2.2M
  D1L: diode g26(A) g22(K)
  CpL: capacitor/ceramic j22 -b22 1u
  RpL: resistor j24 -b24 100k
  RpuL: resistor j14 +b14 10k
  RsL: resistor h18 h22 47k
  RhL: resistor g16 g18 2.2M
wires:
  - a16 -- +t16 red
  - AD.V+ -- +b12 red
  - AD.GND -- -b13 black
  - AD.DIO0 -- i14 white
  - f24 -- f28 green
  - AD2.2- -- -b27 black
  - AD2.2+ -- j28 green
  - FROM8.P880 -- e27 orange
  - FROM8.TH -- b18 purple
  - FROM8.GND -- -t21 black
  - FROM4.P440 -- h26 orange
  - FROM4.TH -- i17 purple
  - FROM4.GND -- -b21 black
  - T8.T880 -- b17 white
  - T4.T440 -- i16 white
  - b23 -- b25 green
  - c17 -- c15 white
  - h16 -- h14 white
  - i22 -- i24 green
  - j19 -- -b19 black
  - -t30 -- -b30 black
  - +t30 -- +b30 red
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/03-detect-3.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 6b Rectify, smooth, compare (perfboard)
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
points:
  P_440: b18
  T_440: h18
  V_5V: j18
  TH: l18
  T_880: o18
  P_880: v18
  GND: k1
parts:
  U4: dip8 m14 r90 LM393
  D1L: diode b12 e12
  RsL: resistor f12 i12 47k
  RhL: resistor d13 g13 2.2M
  CpL: capacitor/ceramic e11 e7 1u
  RpL: resistor g11 g7 100k
  RpuL: resistor i17 i14 10k
  D1H: diode v11 r11
  RsH: resistor n11 q11 47k
  RhH: resistor s12 p12 2.2M
  CpH: capacitor/ceramic r10 r6 1u
  RpH: resistor p10 p6 100k
  RpuH: resistor n17 n13 10k
wires:
  - V_5V -- j17 red
  - i17 -- j17 red
  - j17 -- m17 red
  - m17 -- n17 red
  - m14 -- m17 red
  - GND -- k6 black
  - e7 -- g7 black
  - g7 -- k7 black
  - k7 -- k6 black
  - k6 -- p6 black
  - p6 -- r6 black
  - j11 -- k11 black
  - k11 -- k7 black
  - j14 -- i14 orange
  - i14 -- h14 orange
  - T_440 -- h14 orange
  - h14 -- d14 orange
  - d14 -- d13 orange
  - P_440 -- b12 white
  - j12 -- i12 white
  - i12 -- i13 white
  - i13 -- g13 white
  - e12 -- f12 white
  - e12 -- e11 white
  - e11 -- g11 white
  - j13 -- l13 purple
  - l13 -- l12 purple
  - l12 -- m12 purple
  - TH -- l13 purple
  - m13 -- n13 orange
  - n13 -- o13 orange
  - T_880 -- o13 orange
  - o13 -- s13 orange
  - s13 -- s12 orange
  - m11 -- n11 white
  - n11 -- n12 white
  - n12 -- p12 white
  - r11 -- q11 white
  - r11 -- r10 white
  - r10 -- p10 white
  - P_880 -- v11 white
notes:
  - text c17: P440
  - text i17: T440
  - text k17: 5V
  - text m17: TH
  - text p17: T880
  - text w17: P880
  - text l0: GND
style:
  back: on
```

</details>

To build on the breadboard:

- Insert the LM393 (U4) at `e16`. **PIN 5 to 7 at the top make the 880 Hz comparator, PIN 1 to 3 at the bottom the 440 Hz comparator**. The pin names of the LM393 appear as numbers in the figure
- 440 Hz side: feed P into D1 (from the anode at `g26` to the cathode at `g22`). To column 22 at the cathode of D1, connect C<sub>p</sub> (from `j22` to the − rail), R<sub>p</sub> (crossing from `i22` to `i24` with a green wire, then from `j24` to the − rail) and R<sub>s</sub> (`h22` to `h18`). The left end of R<sub>s</sub> (`h18`) is the column of PIN 3 (+ input). The hysteresis R<sub>h</sub> (2.2 MΩ) is `g16` to `g18`, joining the column of PIN 1 (output) and the column of PIN 3. TH is PIN 2 (`i17`). T440 comes out of `i16` in the column of PIN 1. The 10 kΩ pull-up sits in another column (cross from `h16` to `h14` with a white wire, then from `j14` to the + rail). The T440 wire and the 10 kΩ share neither holes nor paths
- The 880 Hz side is built in the same shape, upside down. D1 runs from `d27` (anode) to `d23` (cathode), the left end of R<sub>s</sub>, `c19`, is PIN 5 (+ input), R<sub>h</sub> is `d17` to `d19`, TH is PIN 6 (`b18`), T880 is `b17` in the column of PIN 7, and the 10 kΩ pull-up is in column 15 (`a15`), crossed to from `c17` to `c15`. PIN 8 goes from `a16` to the + rail
- P comes in from the side opposite R<sub>s</sub> and R<sub>h</sub> (the right), so the boxes from the board of Fig. 5 are placed on the right (no wires cross). The T440 and T880 boxes are on the left
- The top and bottom + rails are 5 V and the − rails GND (unlike the board of Fig. 5). 5 V comes from V+ of the AD3 below into `+b12`, and crosses to the top rail through the wire at the right end
- DIO0 of the AD3 goes to the column of T440 (`i14`). The Scope 2+ goes to `j28`, where the node of C<sub>p</sub> is brought out to column 28 by the green wire `f24` to `f28` (the holes near C<sub>p</sub> are filled with parts)

To build on the perfboard:

- The perfboard is 7×5 cm, laid horizontally. Insert U4 (LM393) from `m14` rotated 90 degrees. The left column (`j14` to `j11`) is pins 1 to 4, the right column (`m14` to `m11`) pins 8 to 5. **Pins 1 to 3 on the left are the 440 Hz comparator, pins 7 to 5 on the right the 880 Hz comparator**. The hole addresses are as in Fig. 6b
- Strips: the top row 17 (`i17` to `n17`) is + (red); row 7 (`e7` to `k7`) and row 6 (`k6` to `r6`) are GND (black). Pin 8 goes from `m14` to `m17`; pin 4 crosses from `j11` under the DIP to `k11` and drops to `k7`. GND comes in at `k1` and runs up column K to `k6`
- The 440 Hz side (left) and the 880 Hz side (right) have the same shape. From the hole at the cathode of D1 (`e12`, `r11`), white wires branch to R<sub>s</sub> and to C<sub>p</sub> and R<sub>p</sub>, and the other end of R<sub>s</sub> connects to the + input (pin 3 `j12`, pin 5 `m11`). R<sub>h</sub> sits between the column of the + input and the column of the output (`h14`, `o13`), and T440 goes up to `h18`, T880 to `o18`
- The holes of the R<sub>h</sub> pins have another wire in the next hole (TH's `j13` next to `g13`, `r11` next to `s12`, and so on). Solder so that the solder does not bridge to the next hole
- TH goes to both pin 2 (`j13`) and pin 6 (`m12`), under the DIP via `j13` → `l13` → `l12` → `m12`, and goes up from `l13` to `l18`. On the way to row 18 the purple wire crosses the + strip (row 17). That is where a signal wire crosses a supply branch, and there are no other crossings
- The striped side of the diode is the cathode; point it toward the + input of the comparator
- Holes for soldering the wires from outside: P440 at `b18`, T440 at `h18`, +5 V at `j18`, TH at `l18`, T880 at `o18`, P880 at `v18`, GND at `k1`

### Summary of the wiring diagrams

- The three boards use two LM358 ICs (U1 and U2, U3) and one LM393. **Fig. 4 is the first LM358 (U1, U2), Fig. 5 is the second LM358 (U3A, U3B)**
- 5 V and GND are common to the three boards. The total current is about 3 mA (estimate), so V+ of the AD3 Supplies can provide it. The `Power 5V` boxes in Figs. 4a and 5a are the same V+
- **Connecting the AD3**: Wavegen W1 goes to the entrance of the 440 Hz side of Fig. 5a (`i1`), Scope 1+ to the BPF output (`g16` in Fig. 5a, the column of PIN 1 of U3A), 2+ to the voltage of C<sub>p</sub> (`j28` in Fig. 6a), DIO0 to T440 (`i14` in Fig. 6a). 1−, 2− and GND go to the − rail. CH3 of Fig. 8 is seen by adding DIO0 to the Scope of WaveForms. While W1 is in, pull out the AF440 wire from the board of Fig. 4. For the 880 Hz side, move W1 to `c3` and 1+ to the column of the output of U3B
- When using a breadboard with split rails, bridge the middle with jumpers as well as the wires at the right end of the figure (this figure draws each rail as one continuous strip)

## Values of the band-pass filters (calculated values)

Decided with the formulas for an MFB band-pass filter (C1 = C2 = C), with the resistors rounded to E24. Recalculating with the gain-bandwidth of the LM358 (about 1 MHz) included shifts the center frequency by less than 1 %. Not measured on hardware.

| Item | 440 Hz side | 880 Hz side |
| --- | --- | --- |
| C (C1, C2) | 22 nF | 10 nF |
| R1 | 75 kΩ | 91 kΩ |
| R2 | 2 kΩ trimmer (set to about 910 Ω) | 2 kΩ trimmer (set to about 1 kΩ) |
| R3 | 300 kΩ | 330 kΩ |
| center frequency | about 440 Hz | about 880 Hz |
| Q (bandwidth about f<sub>0</sub> ÷ Q) | about 9.1 (about 48 Hz) | about 9.1 (about 97 Hz) |
| gain at the center | 2.0 times | 1.8 times |
| gain at the other tone (relative) | 0.15 times at 880 Hz (about −17 dB) | 0.13 times at 440 Hz (about −18 dB) |
| rise time constant | about 7 ms | about 3 ms |

- The 440 Hz and 880 Hz of the time signal are one octave apart, so with Q about 9 the other tone drops to about one seventh. Put the threshold above this leakage (0.13 to 0.15 times)
- **R2 is a trimmer.** The tolerance of the resistors (5 %) and of the capacitors (10 %) alone move the center frequency by about 390 to 510 Hz (440 Hz side) by calculation. The bandwidth is about ±24 Hz, so as built it would miss. Turn R2 to set the center. By calculation, turning R2 from 500 Ω to 2 kΩ moves the center of the 440 Hz side from about 593 Hz to 299 Hz and of the 880 Hz side from about 1242 Hz to 626 Hz, and the intended center falls near the middle of the trimmer

## Frequency response and waveforms (calculated)

The values of the table above as figures. **These are not figures measured on hardware but ideal figures calculated from the formulas**. To check with instruments,
see the frequency response with the waveform generator and oscilloscope of the AD3 (Network), and the waveforms with the oscilloscope of the AD3.

### Frequency response of the band-pass filters

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/graph/03-detect.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 7 440 Hz and 880 Hz band-pass gain (calculated)
x: Frequency Hz log 200..2k
y: Gain dB -40..10
lines:
  440 Hz side dB: 20*log10(2.0/sqrt(1+(9.1*(x/440-440/x))^2))
  880 Hz side dB: 20*log10(1.8/sqrt(1+(9.1*(x/880-880/x))^2))
notes:
  - mark 440
  - mark 880
  - level 0dB
```

</details>

The values to check in Fig. 7 are as follows. They are the same numbers as in the table above.

| Frequency | 440 Hz side | 880 Hz side | Table in the text |
| --- | --- | --- | --- |
| 440 Hz | 6.02 dB (2.0 times) | −17.6 dB (0.13 times) | center gain 2.0 times, other tone 0.13 times |
| 880 Hz | −16.7 dB (0.15 times) | 5.11 dB (1.8 times) | other tone 0.15 times, center gain 1.8 times |

The two curves cross near 630 Hz, about 16 dB below the center there (−11 dB against the peak gain of 6 dB).
Each of the two tones of the time signal rides only on the skirt of the other's peak.

### Waveforms when a 440 Hz tone of about 0.1 seconds passes

The amplitude of the BPF output is assumed to be 0.8 V<sub>p</sub>. This is the value for an AF input of about 0.4 V, and it changes with the actual reception strength.
The BPF response is taken as a rise with a time constant of 7 ms, and the threshold TH is set at 2.4 V. The hysteresis of the comparator (R<sub>s</sub> = 47 kΩ, R<sub>h</sub> = 2.2 MΩ) is calculated as going H when the voltage of C<sub>p</sub> (CH2) exceeds 2.45 V, and going back to L when it falls below 2.34 V. The lift of C<sub>p</sub> by the feedback current while H (a shift of the target of about 0.2 V) is left out of the figure (including it delays the fall by about 0.5 ms by calculation).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/scope/03-detect.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 8 BPF out, smoothed, T440 for a 0.1 s tone (calc.)
time: 20ms/div
trigger: ch3 rising 2.5V at -3div
ch1: {wave: "= 2.5V + 0.8V * sin(2 * pi * 440Hz * t) * (step(t) * (1 - exp(-t / 7ms)) - step(t - 100ms) * (1 - exp(-(t - 100ms) / 7ms)))", range: 500mV/div, position: -5div}
ch2: {wave: ch1 | offset -0.5V | peak 100ms, range: 500mV/div, position: -5div}
ch3: {wave: "= 5V * step(t - 7.23ms) * step(ch2 - 2.34V)", range: 1V/div, position: -3div}
cursors: [50ms, 120ms]
measure: [vmax, vmin]
```

</details>

The values to check in Fig. 8 are as follows.

| Where to look | Reading | Meaning |
| --- | --- | --- |
| CH1 (BPF output) | 1.70 to 3.30 V (1.6 Vpp) | center VB = 2.5 V, amplitude 0.8 V |
| CH2 with no tone | about 2.0 V | VB (2.5 V) minus the drop of D1, about 0.5 V |
| maximum of CH2 | 2.80 V | the peak of 3.3 V minus the 0.5 V of D1 |
| cursor X1 (50 ms) | CH2 2.74 V, CH3 5.00 V | during the tone. Above 2.45 V, T440 is H |
| cursor X2 (120 ms) | CH2 2.10 V, CH3 0 V | the tone has ended and the smoothed voltage has fallen; below 2.34 V, T440 has gone back to L |
| rise of CH3 (T440) | 0 ms on the screen (trigger). The time CH2 reaches 2.45 V | about 2.2 ms later than 2.4 V without hysteresis |
| fall of CH3 (T440) | about 109.1 ms | the time CH2 falls below 2.34 V. About 2.5 ms later than 2.4 V without hysteresis |
| H length of CH3 (T440) | about 0.109 seconds | the 0.1 seconds of the tone plus the rise delay and the time for the smoothing to discharge |

In the calculation without hysteresis (threshold 2.4 V only), the ripple of CH2 (about 55 mV) crossed TH at the rise: T440 went H at 5.05 ms, fell to L in less than 0.7 ms, and went back to H at 7.15 ms (the first thin peak in Fig. 8). With hysteresis, the ripple (about 55 mV) fits inside the width (about 0.105 V), so T440 goes H only once. The H length hardly changed, from about 0.1087 seconds without (5.05 ms to 113.8 ms) to about 0.1091 seconds (7.23 ms to 116.3 ms), only 0.4 ms longer. This is because both the rise and the fall are delayed by a little over 2 ms.

**Caution:** The H length of T440 (about 0.109 seconds) is shorter than the sampling period of 2-4 (8 Hz = 0.125 seconds).
If the sampling instant falls outside this H, one warning tone is missed. Hysteresis lengthens H by only 0.4 ms, so this concern remains. R<sub>p</sub> must be made larger or TH lowered
to make H well longer than 0.125 seconds. The calculations of the next exercise, [04-state-machine.md](04-state-machine.md), take H as about 0.2 seconds.

## Parts

| Part | Value | Note |
| --- | --- | --- |
| U1, U2, U3 | LM358 (dual) × 2 | U1 and U2 are the first, U3A and U3B the second. Single 5 V supply |
| U4 | LM393 (dual) × 1 | U4A is 440 Hz, U4B is 880 Hz. Open-collector output. R<sub>s</sub> and R<sub>h</sub> add hysteresis (about 0.105 V) |
| D1 (two) | 1N4148 | one each on the 440 Hz side and the 880 Hz side |
| R<sub>in</sub>, R<sub>a</sub>, R<sub>b</sub>, R<sub>pu</sub> (two) | 10 kΩ | input, reference voltage divider, comparator pull-up |
| R<sub>f</sub>, R<sub>p</sub> (two) | 100 kΩ | feedback, smoothing discharge |
| R<sub>s</sub> (two) | 47 kΩ | series resistor at the + input of the comparator (for hysteresis) |
| R<sub>h</sub> (two) | 2.2 MΩ | positive feedback from the comparator output to the + input (for hysteresis) |
| R6, R7 | 6.2 kΩ, 5.6 kΩ | threshold divider |
| VR1 | 2 kΩ trimmer | threshold |
| R2 (two) | 2 kΩ trimmer | center frequency adjustment |
| R1, R3 | values of Figs. 2 and 3 | 1 % metal film preferred |
| C<sub>in</sub>, C<sub>p</sub> (two) | 1 µF | ceramic or film |
| C<sub>b</sub> | 10 µF 16 V | electrolytic. + on the VB side |
| C1, C2 | values of Figs. 2 and 3 | film or ceramic (low tolerance) |

## Adjustment and cautions

1. **Turn on the power and check that VB is around 2.5 V** (output of U2, PIN 7) with a multimeter
2. **Set the center frequency**: feed a 440 Hz sine wave (about 50 mV) from the waveform generator of the AD3 into AFI, watch the BPF output (PIN 1 of U3A) on the oscilloscope, and turn R2 to the point of maximum amplitude. The same for the 880 Hz side
3. **Set the threshold**: tune the radio to NHK Radio 1 and turn VR1 so that T440 and T880 stay L when there is no time-signal tone and go H during the time-signal tones. Put the threshold a little above the "value with no tone" of the smoothed voltage
4. The "value with no tone" of the smoothed voltage is about 0.4 to 0.5 V below VB (2.5 V), by the drop of the diode (estimate). The adjustable range of the threshold (about 2.0 to 2.8 V) was chosen to sit above this value
5. When setting the threshold (3), make the value where it changes from L to H (TH + about 0.05 V) come above the "value with no tone". The hysteresis width (about 0.105 V) hardly changes when TH is turned
6. T440 stays H for about 0.109 seconds for a tone of about 0.1 seconds (calculated. Fig. 8. Almost the same as without hysteresis), and T880 for longer than the tone (about 1 second) (estimate). The next exercise, [04-state-machine.md](04-state-machine.md), takes these two H / L signals as input

## Values to check

Values to check after building. All are calculated values or estimates, not measured. The detailed readings of Figs. 7 and 8 are in the tables under each figure.

| Item | Value to check | Basis |
| --- | --- | --- |
| VB (PIN 7 of U2) | about 2.5 V | 5 V split in half by R<sub>a</sub> and R<sub>b</sub> |
| adjustable range of TH | about 2.0 to 2.8 V | divider of R6, VR1, R7 |
| BPF center and gain | 2.0 times (6.02 dB) at 440 Hz, 1.8 times (5.11 dB) at 880 Hz | Fig. 7 |
| leakage of the other tone | −16.7 dB at 880 Hz on the 440 Hz side, −17.6 dB at 440 Hz on the 880 Hz side | Fig. 7 |
| smoothed voltage (no tone) | about 2.0 V | CH2 of Fig. 8 |
| hysteresis width | about 0.105 V (with TH = 2.4 V, 2.45 V going up, 2.34 V going down) | divider of R<sub>s</sub> and R<sub>h</sub> |
| H length of T440 | about 0.109 seconds (for a tone of about 0.1 seconds) | Fig. 8 |
| supply current | about 3 mA (estimate) | two LM358 ICs, one LM393 and the dividers |

## Verification with LTspice

`sim/03-detect.cir` runs an AC analysis of the MFB band-pass filters (Figs. 2 and 3) (the LM358 as a first-order approximation with a gain-bandwidth of 1 MHz, ideal output. Not measured).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| center gain of the 440 Hz side | 6.02 dB (2.0 times) | 5.97 dB (peak 6.0 dB) | Agrees |
| gain of the 440 Hz side at 880 Hz | −16.7 dB (0.15 times) | −16.8 dB | Agrees |
| center gain of the 880 Hz side | 5.11 dB (1.8 times) | 5.07 dB (peak 5.14 dB) | Agrees |
| gain of the 880 Hz side at 440 Hz | −17.6 dB (0.13 times) | −17.6 dB | Agrees |
| crossing of the two curves | about 600 Hz (corrected → about 630 Hz) | −10.3 dB and −11.1 dB at 620 Hz, crossing near 630 Hz | Corrected |
| hysteresis width | about 0.105 V | 0.1046 V (5 V × 47 kΩ / 2.247 MΩ) | Agrees |
| smoothing ripple (440 Hz) | about 55 mV | 54.5 mV (2.4 V × 2.27 ms / 100 ms) | Agrees |
| range of the threshold TH | about 2.0 V to 2.8 V | 2.03 V to 2.75 V | Agrees |

</details>

The values of R2 (910 Ω, 1 kΩ) and the center frequency formula f<sub>0</sub> = √((R1 + R2) / (R1 R2 R3)) / (2π C) (π is pi) give 440.5 Hz, Q 9.1 and gain R3 / (2 R1) = 2.0 on the 440 Hz side, in agreement with the text.

## Sources

Original work. See also: [TI LM358 datasheet (SLOS068AB)](https://www.ti.com/lit/ds/symlink/lm358.pdf),
[TI LM393 datasheet (SLCS005AH)](https://www.ti.com/lit/ds/symlink/lm393.pdf),
[Vishay 1N4148 datasheet (81857)](https://www.vishay.com/docs/81857/1n4148.pdf),
[Band-pass filter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/帯域通過フィルタ), [Comparator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/コンパレータ).
