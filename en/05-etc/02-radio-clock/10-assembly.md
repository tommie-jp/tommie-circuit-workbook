---
book: etc
chapter: 2
id: 2-10
title: Assembly — joining the perfboards of reception, detection and the state machine
tier: 300
source: 自作
board: PF
ja: b215df196db20bd7557e1c0f0279cc58cec22c97
---

# 2-10 Assembly — joining the perfboards of reception, detection and the state machine

> [!WARNING]
> **This project (chapter 2, radio-clock) has not yet been verified with a real circuit.** The schematics, wiring diagrams and numbers (operating points, filter values, waveforms, spectra and so on) were made by calculation and estimate, and it is not certain that they work correctly. When you build it, check each step yourself as you go.

This exercise has no schematic, Analog Discovery 3 or oscilloscope figure — the circuits are exactly those of 2-2 to 2-4 and 2-9, and this exercise covers only the wiring between the boards (the schematic of each board, how to measure it and the waveforms you should see are in the original exercises).

## Why build it on separate boards

① reception, ② time-signal tone detection and ③ the state machine of [01-block.md](01-block.md) were each built on perfboards in their own exercises.
Reception is the one board of Fig. 2b in [02-radio.md](02-radio.md), detection is the three boards of Figs. 4b to 6b in [03-detect.md](03-detect.md),
and the state machine is the four boards of Figs. 1b to 4b in [09-state-machine-build.md](09-state-machine-build.md), **8 boards** in total.
This exercise draws the places where one exercise connects to the next (reception → detection, detection → state machine), and collects the wires between the 8 boards in one table.

The boards are built separately for these reasons.

- **Each board can be run and checked on its own.** You can check in sections: whether audio comes out of the detector output with the receiver board alone, or whether T440 goes H when 440 Hz is fed to the detection boards alone. With everything on one board, you cannot narrow down what is wrong when it does not work
- **Analog and logic can be kept apart.** The receiver board amplifies a 594 kHz radio frequency. Noise from the fast edges of the 74HC logic gets onto the receiver board less easily
- **Only one board has to be rebuilt.** For example, when changing to the microcontroller version ([08-mcu.md](08-mcu.md)), keep the receiver board as it is and replace only the boards after it

The clock ([07-clock.md](07-clock.md)) has many boards, so it is not in the figures of this exercise (the clock boards are Fig. 2b of 2-5 and Figs. 1 to 3 of [2-11](11-clock-perfboard.md)).
The wires exchanged with the clock (CLK, PON, OUT) are listed only in the table.

## Figures of the wiring between exercises

There are two figures, because the rule is to place at most three boards in one figure, and there are two places that cross between exercises (reception → detection, detection → state machine).
In both figures, the upper board is the side that sends the wires and the lower board the side that receives them. The off-board wires run through the passage on the right of the figure, and the label where a wire leaves the board (such as `→ input-amp.AF`) shows where it goes.
The wire colors are red for + (5 V), black for GND, yellow for the detector output (AF), blue for T440 and green for T880.

### Fig. 1: receiver → input amplifier

The detector output of the receiver board (Fig. 2b of 2-2) connects to the input of the first detection board (Fig. 4b of 2-3: input amplifier, reference voltage and threshold).
The 5 V supply enters at the `Power 5V` box of the receiver board, and the receiver board passes 5 V and GND on to the input amplifier board.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/10-assembly-1.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 1 Receiver to input amp
sheets:
  - name: receiver
    board:
      size: 7x5cm
      silk: board
      h: 1.6mm
      material: FR-4
      slots: on
    points:
      AF: w9
      GND: w2
      VCC: x17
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
  - name: input-amp
    board:
      size: 7x5cm
      silk: board
      h: 1.6mm
      material: FR-4
      slots: on
    points:
      AF: x2
      GND: w4
      VCC: v17
    parts:
      LINK:
        type: device
        at: g22
        label: To 2-3 Fig. 5b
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
      - v17 -- s17 red
      - s17 -- p17 red
      - p17 -- k17 red
      - k14 -- k17 red
      - w4 -- u4 black
      - u4 -- r4 black
      - r4 -- p4 black
      - p4 -- o4 black
      - o4 -- d4 black
      - d18 -- d4 black
      - c6 -- c2 yellow
      - c2 -- x2 yellow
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
links:
  - receiver.AF input-amp.AF yellow
  - receiver.VCC input-amp.VCC
  - receiver.GND input-amp.GND
```

</details>

### Fig. 2: comparator → unit 1

T440 and T880 of the third detection board (Fig. 6b of 2-3: rectifying, smoothing and comparator) connect to unit 1 of the state machine (Fig. 1b of 2-9: synchronization and edge detection).
Both boards take 5 V and GND from the common supply, as in the original exercises (`j18` and `k1` at the edge of the comparator board, the `Power 5V` box of the unit 1 board). These wires are not drawn in this figure.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/10-assembly-2.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 2 Comparator to unit 1
sheets:
  - name: comparator
    board:
      size: 7x5cm
      silk: board
      h: 1.6mm
      material: FR-4
      slots: on
    points:
      P_440: b18
      T_440: x2
      V_5V: j18
      TH: l18
      T_880: s13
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
      - h14 -- d14 orange
      - d14 -- a14 orange
      - a14 -- a2 orange
      - a2 -- x2 orange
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
      - text k17: 5V
      - text m17: TH
      - text w17: P880
      - text l0: GND
    style:
      back: on
  - name: unit1
    board:
      size: 15x9cm
      silk: board
      h: 1.6mm
      material: FR-4
      slots: on
    points:
      T_440: aj33
      T_880: ar1
      NC_U6_6: ad13
      NC_U6_8: ac10
      NC_U7_8: r10
      NC_U7_10: t10
      NC_U7_12: v10
      NC_U8_8: z27
      NC_U8_11: w27
      NC_U5_8: ae24
      NC_U5_6: af27
    parts:
      PS:
        type: device
        at: v-1
        label: Power 5V
        pins: [GND, +5V]
      LINKT:
        type: device
        at: x36
        label: Units
        pins: [NE440, E440, E880, CLK]
      LINKB:
        type: device
        at: ae-1
        label: Units
        pins: [CLK]
      U8: dip14 t27 74HC08
      U5: dip14 ak24 r180 74HC74
      U7: dip14 x10 r180 74HC04
      U6: dip14 ai10 r180 74HC74
      C1: capacitor/ceramic an8 an10 100n
      C2: capacitor/ceramic ad4 ad6 100n
      C3: capacitor/ceramic s27 s25 100n
      C4: capacitor/ceramic ai21 ai19 100n
    wires:
      - PS.GND -- v1 black
      - PS.+5V -- w1 red
      - LINKT.NE440 -- x33 purple
      - LINKT.E440 -- y33 blue
      - LINKT.E880 -- z33 brown
      - LINKT.CLK -- aa33 yellow
      - LINKB.CLK -- ae1 yellow
      - al23 -- al29 green
      - al23 -- ai23 green
      - ag27 -- ag29 green
      - ag29 -- al29 green
      - ag29 -- r29 green
      - ai24 -- ai23 green
      - r24 -- t24 green
      - r24 -- r29 green
      - u16 -- u24 purple
      - u16 -- w16 purple
      - w13 -- w16 purple
      - q17 -- q31 blue
      - q17 -- t17 blue
      - y31 -- y33 blue
      - y31 -- q31 blue
      - v17 -- v24 blue
      - v17 -- t17 blue
      - t13 -- t17 blue
      - ae15 -- ae13 orange
      - ae15 -- ae17 orange
      - ae15 -- aj15 orange
      - w24 -- w17 orange
      - aj15 -- aj9 orange
      - w17 -- ae17 orange
      - aj9 -- ag9 orange
      - ag10 -- ag9 orange
      - u13 -- u15 white
      - x24 -- x15 white
      - u15 -- x15 white
      - ab23 -- ab31 brown
      - ab23 -- y23 brown
      - y23 -- y24 brown
      - z33 -- z31 brown
      - ab31 -- z31 brown
      - ab6 -- ab7 black
      - ab6 -- ad6 black
      - am7 -- ab7 black
      - am7 -- am10 black
      - ac27 -- ae27 black
      - ac27 -- ac19 black
      - ac27 -- aa27 black
      - w7 -- w9 black
      - w7 -- v7 black
      - w7 -- ab7 black
      - aa28 -- y28 black
      - aa28 -- aa27 black
      - s10 -- s9 black
      - s9 -- u9 black
      - s9 -- q9 black
      - r13 -- q13 black
      - r13 -- r23 black
      - r23 -- s23 black
      - s23 -- s25 black
      - y28 -- y27 black
      - y28 -- v28 black
      - v1 -- v7 black
      - q13 -- q9 black
      - ac19 -- ai19 black
      - ac19 -- ac13 black
      - x27 -- y27 black
      - am10 -- an10 black
      - ac13 -- ab13 black
      - ab7 -- ab13 black
      - aa24 -- aa27 black
      - aa24 -- z24 black
      - u9 -- w9 black
      - u9 -- u10 black
      - v28 -- v27 black
      - v27 -- u27 black
      - w9 -- w10 black
      - w3 -- w1 red
      - w3 -- x3 red
      - am30 -- am22 red
      - am30 -- ak30 red
      - aj22 -- al22 red
      - aj22 -- aj24 red
      - aj22 -- ai22 red
      - aj24 -- ak24 red
      - ai22 -- ai21 red
      - ai22 -- ag22 red
      - al22 -- am22 red
      - al22 -- al16 red
      - t27 -- s27 red
      - t27 -- t30 red
      - ak30 -- ah30 red
      - ak30 -- ak27 red
      - ad3 -- an3 red
      - ad3 -- ad4 red
      - ad3 -- x3 red
      - ah30 -- ah27 red
      - ah30 -- t30 red
      - ag24 -- ag22 red
      - ae8 -- ae10 red
      - ae8 -- ak8 red
      - al13 -- al16 red
      - al13 -- ak13 red
      - an8 -- an3 red
      - an8 -- ak8 red
      - ak8 -- ak10 red
      - al16 -- af16 red
      - ak10 -- ak13 red
      - ak10 -- ai10 red
      - af16 -- af13 red
      - ah10 -- ai10 red
      - ai13 -- ak13 red
      - x3 -- x10 red
      - ab33 -- aj33 blue
      - aj33 -- aj27 blue
      - ai27 -- ai31 yellow
      - ai32 -- ai31 yellow
      - ai32 -- aa32 yellow
      - ai31 -- aq31 yellow
      - aq6 -- aq31 yellow
      - aq6 -- af6 yellow
      - af10 -- af6 yellow
      - aa33 -- aa32 yellow
      - af20 -- y20 pink
      - af20 -- af24 pink
      - y20 -- y13 pink
      - x13 -- y13 pink
      - as17 -- ah17 yellow
      - as17 -- as2 yellow
      - ag13 -- ag17 yellow
      - ah24 -- ah17 yellow
      - ag17 -- ah17 yellow
      - as2 -- ae2 yellow
      - ae2 -- ae1 yellow
      - aa8 -- aa14 orange
      - aa8 -- ad8 orange
      - ad8 -- ad10 orange
      - aa14 -- v14 orange
      - v14 -- v13 orange
      - p16 -- s16 purple
      - p16 -- p33 purple
      - s16 -- s13 purple
      - p33 -- x33 purple
      - ar1 -- af1 green
      - ar1 -- ar14 green
      - ar14 -- ah14 green
      - ah14 -- ah13 green
links:
  - comparator.T_440 unit1.T_440 blue
  - comparator.T_880 unit1.T_880 green
```

</details>

### Differences between the boards in the figures and the original exercises

The parts and addresses are copied from the figures of the original exercises as they are. The part names did not clash among the four boards, so none were renamed.
Only the way wires leave the board was changed.

| Board | Figure in the original exercise | What was changed | Reason |
| --- | --- | --- | --- |
| Receiver | 2-2 Fig. 2b | The "Detect OUT" box and the two wires to it (`t9`, `s2`) were removed. AF leaves from `w9` (the same net, the hole at the top of R5) and GND from `w2` | To take the off-board wires to the right edge without passing over parts |
| Input amplifier | 2-3 Fig. 4b | The `Power 5V` and "Det out" boxes were removed. A yellow wire `c6`–`c2`–`x2` was added from the input (`c6`), and AF is received at `x2` at the lower right. 5 V is received at `v17` and GND at `w4`. The box "To Fig. 5" was renamed "To 2-3 Fig. 5b" | The original input hole `c6` is at the left edge, on the side opposite the AF of the receiver board (right edge). As it was, the wire would cross over the board, so it was taken to the right edge through the empty row 2 at the bottom |
| Comparator | 2-3 Fig. 6b | The hole that sends T440 was moved from `h18` to `x2`, and an orange wire `d14`–`a14`–`a2`–`x2` was added (it crosses with insulated wire at `b14` and `k2`). The hole that sends T880 was moved from `o18` to `s13`, and the wire `o18`–`o13` was removed. The edge labels T440 and T880 were removed too | The T440 and T880 holes of unit 1 leave from the right edge. Unless the comparator side also leaves from the right edge, the wires cross the board |
| Unit 1 | 2-9 Fig. 1b | The T440 pin was removed from the upper "Units" box and the T880 pin from the lower box (with their wires). T440 leaves from `aj33` and T880 from `ar1` (both are ends of the original wires) | Going sideways out of the original holes `ab33` and `af1` would pass over other wires |

Result of checking the netlist (`npm run check -- --verbose`):

| Figure | Joined net | Connected terminals |
| --- | --- | --- |
| Fig. 1 | AF | D1 (cathode), C4 and R5 of the receiver, and Cin of the input amplifier |
| Fig. 1 | VCC | R1, Rc1, R3, Rc2 and the 5 V supply of the receiver, and U1 (V+), Ra and R6 of the input amplifier |
| Fig. 1 | GND | R2, RE1, CE1, R4, RE2, CE2, C4, R5, the ferrite bar, the variable capacitor and the 5 V supply of the receiver, and U1 (V−), Rb, Cb, R7 and the GND of "To 2-3 Fig. 5b" of the input amplifier |
| Fig. 2 | T_440 | U4 (1OUT), RpuL and RhL of the comparator, and 1D of U5 of unit 1 |
| Fig. 2 | T_880 | U4 (2OUT), RpuH and RhH of the comparator, and 1D of U6 of unit 1 |

## Wiring between the 8 boards

All the wires are in one table, including those between boards within an exercise (among the three boards of 2-3 and among the four boards of 2-9).
The "hole" is the address in the figure of each exercise. For a board drawn as a box, it is the pin name of the box.
5 V and GND are common to the 8 boards and the clock; run one red and one black wire from the supply to each board (omitted from the table below).

| Signal | Sending board (hole) | Receiving board (hole) | Wire color | Figure |
| --- | --- | --- | --- | --- |
| AF (detector output) | receiver (`w9`) | input amplifier (`x2`) | yellow | Fig. 1 of this exercise |
| AF (amplified audio) | input amplifier (AF of the box) | band-pass filter (two places, AF440 at `c1` and AF880 at `t1`) | white | Figs. 4b and 5b of 2-3 |
| VB (reference voltage) | input amplifier (VB of the box) | band-pass filter (`h1`) | green | Figs. 4b and 5b of 2-3 |
| TH (threshold) | input amplifier (TH of the box) | comparator (`l18`) | purple | Figs. 4b and 6b of 2-3 |
| P440 | band-pass filter (`i18`) | comparator (`b18`) | orange | Figs. 5b and 6b of 2-3 |
| P880 | band-pass filter (`p18`) | comparator (`v18`) | orange | Figs. 5b and 6b of 2-3 |
| T440 | comparator (`x2`) | unit 1 (`aj33`) | blue | Fig. 2 of this exercise |
| T880 | comparator (`s13`) | unit 1 (`ar1`) | green | Fig. 2 of this exercise |
| E440, NE440, E880 | unit 1 | units 2 (NE440), 3 (all three) and 4 (E880) | any color | Figs. 1b to 4b of 2-9 |
| W, TO | unit 2 | units 3 (W, TO) and 4 (W) | any color | Figs. 2b to 4b of 2-9 |
| LOADN, EN, CLRN | unit 3 | unit 4 | any color | Figs. 3b and 4b of 2-9 |
| QA, QB, S3 | unit 4 | unit 3 | any color | Figs. 3b and 4b of 2-9 |
| CLK (8 Hz) | clock (Q12 of the CD4040B) | units 1, 2 and 4 | yellow | Figs. 1b, 2b and 4b of 2-9, [05-oscillator.md](05-oscillator.md) |
| PON (power-on) | clock | unit 3 | any color | Fig. 3b of 2-9, [07-clock.md](07-clock.md) |
| OUT (on-the-hour pulse) | unit 4 | clock | any color | Fig. 4b of 2-9, [07-clock.md](07-clock.md) |

The wire colors follow the convention of 2-9 — red is only +, black is only GND, yellow is CLK and the detector output AF. The other signals only change color to be easy to follow; the colors have no meaning.
Use insulated wire between the boards, and put a label with the signal name (masking tape will do) on both ends. There are more than 20 wires between the 8 boards, so without labels you will mix them up.

## Order of assembly and how to check

Get each board working before you connect it. If you connect even one board that does not work, you can no longer narrow down what is wrong.

1. **Run the receiver board alone.** Following the procedure of [02-radio.md](02-radio.md), check with the oscilloscope of the AD3 that audio comes out at the detector output (`w9`)
2. **Run the three detection boards alone.** Leave the receiver board unconnected. Following the procedure of [03-detect.md](03-detect.md), feed 440 Hz and 880 Hz from Wavegen of the AD3 into the input of the input amplifier (`c6`), and check that T440 and T880 go H. Set the threshold (VR1) here
3. **Run the four state machine boards alone.** Following the procedure of "Testing with the Analog Discovery 3" in [09-state-machine-build.md](09-state-machine-build.md), feed T440, T880 and CLK from the AD3 and check that the on-the-hour pulse OUT appears
4. **Connect the wires of Fig. 1.** Turn off the power, then connect in the order GND → 5 V → AF. Before turning on the power, check with a multimeter that 5 V and GND are not shorted. After turning it on, watch on the oscilloscope that T440 and T880 go H now and then with the audio of NHK Radio 1 (components near 440 Hz in the audio also trigger them. Only at the time signal does the sequence line up)
5. **Connect the wires of Fig. 2.** Turn off the power, then connect T440 and T880. Connect CLK and PON from the clock board, or, until the clock is ready, feed them from Wavegen and the logic outputs of the AD3 instead (CLK is an 8 Hz square wave)
6. **Connect the clock.** Connect CLK, PON and OUT to the clock ([07-clock.md](07-clock.md)), and check that the seconds of the clock are set to 0 by the time signal on the hour

## Verification with LTspice

This exercise is a table of the wiring between boards and an assembly procedure, and has no circuit to calculate. It is out of scope for SPICE (the electrical values were checked in 2-2 to 2-8).

## Sources

- Original work. The circuits and the figure of each board are copied from [02-radio.md](02-radio.md), [03-detect.md](03-detect.md) and [09-state-machine-build.md](09-state-machine-build.md)
- See also: [Radio clock (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/電波時計), [NICT Japan Standard Time Group, standard radio waves (in Japanese)](https://www.nict.go.jp/sts/)
