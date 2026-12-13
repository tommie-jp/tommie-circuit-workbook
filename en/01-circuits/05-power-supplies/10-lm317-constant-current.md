---
book: circuits
chapter: 5
id: 5-10
title: Constant current (LM317)
tier: 200
source: 自作
ja: 864f86267b0254316f3b779788c2a461b5fcba38
---

# 5-10 Constant current (LM317)

The 7805 of 5-3 held the output **voltage** constant. The adjustable three-terminal regulator LM317 is an IC that always holds 1.25 V between its OUT and ADJ pins,
so if you put one resistor R1 between them, the **current** through R1 is fixed at 1.25 V ÷ R1. This current flows on from the ADJ pin into the load as it is,
so the current does not change even when the resistance of the load changes. This is the LM317 constant-current circuit. It has the same form as the power LED (350 mA) of 7-6;
in this exercise it is cut down to 12.5 mA, built on a breadboard, and its workings are checked with the Analog Discovery 3 (AD3).

This exercise looks at two things.

1. **The current is set by R1 alone.** With R1 = 100 Ω (ohms), I = 1.25 V ÷ 100 Ω = 12.5 mA. Even when the load is changed from 0 Ω to several hundred Ω, the voltage across R1 stays at 1.25 V
2. **Constant current has an upper voltage limit** (compliance voltage). The LM317 guarantees 1.25 V in the range where there is a difference of 3 V or more between IN and OUT
   (the condition for the reference voltage in the datasheet). With a 10 V input, the voltage that can be put across the load is up to 10 − 3 − 1.25 = 5.75 V, and the resistance of the load up to 5.75 V ÷ 12.5 mA ≈ 460 Ω.
   With a heavier load (larger resistance), the current falls below 12.5 mA

In 13-2 the current was set by the CC (constant current) function of the bench power supply. This exercise makes that with one IC and one resistor. It can also be compared with the JFET constant current of 2-9.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/circuit/10-lm317-constant-current.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 LM317 constant current (12.5 mA)
parts:
  V1: vsource 2,3 2,8 10
  CIN: capacitor 4,3 4,8 0.1u
  U1:
    type: ic3
    at: 6,3
    label: LM317
    pins: [IN, OUT, ADJ]
  M1: voltmeter 6,4.5 10,4.5 l=$\mathrm{CH1}$
  R1: resistor 6,6 10,6 100 i=I
  RL: resistor-var 10,6 10,8 1k
  M2: voltmeter 12,6 12,8 l=$\mathrm{CH2}$
  G1: ground 2,8
wires:
  - 2,3 -- 4,3 -- U1.IN
  - U1.OUT -- 6,4.5 -- 6,6
  - U1.ADJ -| 10,4.5 -- 10,6
  - 2,8 -- 4,8 -- 10,8 -- 12,8
  - 10,6 -- 12,6
style:
  grid: on
  pitch: 1.2
```

</details>

- V1 (10 V) is between V+ (+5 V) and V− (−5 V) of Supplies on the AD3. As in 5-3, the reference of the circuit (GND in the figure) is taken at V−.
  With 5 V alone, only 5 − 3 − 1.25 = 0.75 V would be left to put across the load, so 10 V is used
- R1 (100 Ω) sets the current. I = 1.25 V ÷ 100 Ω = **12.5 mA**. The ADJ pin also sends 50 µA (microamperes, typical value) into the load, so the load current is 12.55 mA, but
  that is 0.4 %, so below it is written as 12.5 mA
- RL (a 1 kΩ trimmer wired as a rheostat) is the load. CH1 is across R1 (the difference between OUT and ADJ = current × 100 Ω), and CH2 is across the load
- CIN (0.1 µF) is the input decoupling. The wires from the AD3 are long, so it goes right next to the LM317 (the input capacitor the datasheet recommends)
- The LM317 cannot hold its output when the current flowing out of OUT falls below 10 mA (the datasheet maximum) (minimum load current). 12.5 mA is more than that, so the current in R1 alone is enough

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/breadboard/10-lm317-constant-current.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard (lower red rail V+, blue rail V-)
board: half
parts:
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Supplies and Scope)
    pins: [V+, V-, 1-, 1+, 2+, 2-]
  U1: regulator/to220 e10 e11 e12 LM317
  CIN: capacitor +b14 -b14 0.1uF
  R1: resistor g11 g16 100 cap=above
  RL: potentiometer j20(1) j21(W) j22(2) 1k
wires:
  - AD.V+ -- +b3 red
  - AD.V- -- -b4 black
  - e10 -- f10 orange
  - e11 -- f11 yellow
  - e12 -- f12 red
  - j12 -- +b12 red
  - h10 -- h16 orange
  - f16 -- f20 orange
  - g20 -- g21 white
  - f22 -- -b24 black
  - AD.1+ -- j11 yellow
  - AD.1- -- j10 blue
  - AD.2+ -- j16 green
  - AD.2- -- -b27 black
```

</details>

- The LM317 (TO-220), with the printed face toward you and the pins down, runs ADJ, OUT, IN from the left (columns 10, 11 and 12 in the figure). Plug it into row e of the upper block,
  and carry all three pins to row f of the lower block with short wires (the body of the TO-220 covers rows a to d of the upper block)
- IN (column 12) goes to the lower red rail (V+) (`j12`). CIN is plugged in between the red and blue rails (column 14)
- R1 runs from column 11 of OUT to column 16 (`g11`–`g16`). An orange wire (`h10`–`h16`) runs from column 10 of ADJ to column 16, making column 16 the ADJ node
- The load RL is in columns 20 to 22. An orange wire runs from column 16 to pin 1 (column 20), a short white wire joins pin 1 and W (column 21), and pin 2 (column 22) goes to the blue rail (V−)
- Scope on the AD3 reads differentially. With 1+ on OUT (`j11`) and 1− on ADJ (`j10`), CH1 is across R1. With 2+ on column 16 (`j16`) and 2− on the blue rail, CH2 is across the load
- The lower blue rail is V− (−5 V), and the black wires are the wires that go to V−. The GND (0 V) of the AD3 connects nowhere in this circuit

The current through the breadboard is 12.5 mA, within the range of the breadboard (200 mA per hole). The power taken from Supplies on the AD3 is 10 V × 12.6 mA ≈ 126 mW,
inside the rough guide for Supplies on USB power (1 W for the two rails).

## Instrument settings

The instruments are Supplies and Scope on the AD3. Read the current on CH1 of Scope (the voltage across R1 ÷ 100 Ω). While turning the knob of the load, watch on the time waveform that the current does not move.

1. Set V+ of Supplies to 5 V and V− to −5 V, and turn Master On
2. Set the trimmer RL to 0 Ω (turned fully counterclockwise, the direction in which pin 1 to W is 0 Ω)
3. Scope is DC coupled with a time base of 1 s/div. CH1 is 250 mV/div and CH2 is 1 V/div, both with 0 V placed 2 divisions from the bottom (−3 div)
4. The trigger is single (Single), CH2 rising, 10 mV. Arm it, then turn RL to 1 kΩ at a steady speed over about 8 seconds

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/scope/10-lm317-constant-current.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Load 0 Ω to 1 kΩ in 8 s, 12.5 mA up to 460 Ω
time: 1s/div
trigger: ch2 rising 10mV at -5div
ch1: {wave: "= min(1.25V, 700V / (100 + 125 * min(max(t / 1s, 0), 8)))", range: 250mV/div, position: -3div}
ch2: {wave: "= min(0.0125V, 7V / (100 + 125 * min(max(t / 1s, 0), 8))) * 125 * min(max(t / 1s, 0), 8)", range: 1V/div, position: -3div}
cursors: [2s, 6s]
measure: [vmax, vmin]
notes:
  - text ch2 3.68s 5.75V: In-out difference below 3 V (460 Ω)
```

</details>

Fig. 3 is the ideal (calculated) screen, drawn with a conservative model of the LM317 that "levels off at an input-output difference of 3 V" (the same as in LTspice below). Read it as follows.

- The left section (0 to 3.7 s, RL from 0 to 460 Ω) is constant current. CH1 is flat at 1.25 V (= 12.5 mA), and CH2 (the load voltage) rises in proportion to RL. At X1 (2 s, RL 250 Ω) CH2 is 3.13 V
- At 3.7 s (RL ≈ 460 Ω, CH2 ≈ 5.75 V) the input-output difference falls below 3 V and the constant current is lost. From there to the right the current falls as (10 V − 3 V) ÷ (100 Ω + RL)
- At X2 (6 s, RL 750 Ω) CH1 is 0.82 V (8.2 mA) and CH2 is 6.18 V
- A real LM317 often works with an input-output difference smaller than 3 V at this current (around 2 V in the datasheet graph). Then the flat section extends to the right.
  3 V is the condition under which the datasheet **guarantees** 1.25 V, and a design is estimated with it

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Adjustable three-terminal regulator (TO-220) | LM317 (reference voltage 1.25 V, between OUT and ADJ) |
| R1 | Resistor (1/4 W) | 100 Ω (sets the current. Loss 1.25 V × 12.5 mA ≈ 16 mW) |
| RL | Trimmer (wired as a rheostat, around 0.5 W) | 1 kΩ (load. The maximum loss is at 460 Ω, (12.5 mA)² × 460 Ω ≈ 72 mW) |
| CIN | Ceramic capacitor (104) | 0.1 µF |
| — | Power supply | V+ (+5 V) and V− (−5 V) of Supplies on the AD3, 10 V between them. With 5 V alone, only 0.75 V of load voltage would be left for the constant current to work |
| — | Instruments | Scope on the AD3 (1+ = OUT, 1− = ADJ, 2+ = top of the load, 2− = V−) |

The loss in the LM317 is largest at RL = 0 Ω: (10 V − 1.25 V) × 12.5 mA ≈ 109 mW. A TO-220 needs no heat sink.

## Values to check

The values in the table are calculated values (the same as the conservative model in LTspice). The current is the CH1 reading ÷ 100 Ω.

| RL | State | CH1 (across R1) | Current | CH2 (load voltage) |
| --- | --- | --- | --- | --- |
| 0 Ω | Constant current | 1.25 V | 12.5 mA | 0 V |
| 100 Ω | Constant current | 1.25 V | 12.5 mA | 1.25 V |
| 250 Ω | Constant current | 1.25 V | 12.5 mA | 3.14 V |
| 460 Ω | Edge of constant current | 1.25 V | 12.5 mA | 5.75 V |
| 750 Ω | Lost | 0.82 V | 8.2 mA | 6.18 V |
| 1 kΩ | Lost | 0.64 V | 6.4 mA | 6.37 V |

- That CH1 does not move in the constant-current section (within 1.2 to 1.3 V, the minimum and maximum of the reference voltage in the datasheet) is the very working of this circuit
- Changing R1 to 62 Ω gives 20 mA (1.25 ÷ 62 = 20.2 mA), and 240 Ω gives 5.2 mA. But 5.2 mA is below the minimum load current (10 mA maximum), and some ICs cannot hold it
- To pass a constant current through LEDs, put LEDs in place of RL. With red LEDs (V<sub>F</sub> about 2 V), even two in series (about 4 V) fit within 5.75 V, and 12.5 mA flows through both

## Verification with LTspice

In `sim/10-lm317-constant-current.cir`, six copies of Fig. 1 differing only in RL were placed side by side, and the current and voltage were read with `.op`. The LM317 is a behavioral model (an assumption):
OUT = ADJ + 1.25 V, and OUT does not exceed IN − 3 V (it levels off at the lower limit of the input-output difference for which the datasheet guarantees 1.25 V). 50 µA comes out of ADJ.

<details><summary>Results table</summary>

| Item | Number in the text | LTspice | Match |
| --- | --- | --- | --- |
| Current (RL 0, 100, 250 Ω) | 12.5 mA | 12.55 mA (including the 50 µA from ADJ) | Agrees |
| Across R1 (RL 250 Ω) | 1.25 V | 1.250 V | Agrees |
| Load voltage (RL 250 Ω) | 3.14 V | 3.14 V | Agrees |
| Edge of constant current (RL 460 Ω) | 12.5 mA, 5.75 V | 12.51 mA, 5.75 V | Agrees (460 Ω is exactly the boundary) |
| RL 750 Ω | 8.2 mA, 6.18 V | 8.24 mA, 6.18 V | Agrees |
| RL 1 kΩ | 6.4 mA, 6.37 V | 6.37 mA, 6.37 V | Agrees |
| Loss in the LM317 (RL 0 Ω) | about 109 mW | 109 mW | Agrees |

</details>

The model only follows its equations, so this table checks the arithmetic of the text. The shape of the real leveling off (the rounded corner for an input-output difference between 2 and 3 V) has not been checked.

## Sources

Original work.

See also: [TI LM317 datasheet](https://www.ti.com/lit/ds/symlink/lm317.pdf) (reference voltage, minimum load current, current of the ADJ pin), [Current source (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/定電流源), [Three-terminal regulator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/三端子レギュレータ)
