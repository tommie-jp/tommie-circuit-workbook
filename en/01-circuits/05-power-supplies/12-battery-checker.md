---
book: circuits
chapter: 5
id: 5-12
title: Battery level checker
tier: 200
source: 自作
ja: 360a2102a8ab705b4e189046e1d59bbc9d6adfe2
---

# 5-12 Battery level checker

Read the voltage of one AA alkaline dry battery from how three LEDs light. A new battery reads 1.5–1.6 V, and as it nears the end it drops to 1.2 V, then 1.0 V.
The circuit **compares that voltage with three thresholds, 1.4 V, 1.2 V and 1.0 V**, and lights as many LEDs as thresholds it exceeds (a bar graph).

| Battery voltage | Green (1.4 V) | Yellow (1.2 V) | Red (1.0 V) | Reading |
| --- | --- | --- | --- | --- |
| Above 1.4 V | On | On | On | Still plenty |
| 1.2–1.4 V | Off | On | On | About half |
| 1.0–1.2 V | Off | Off | On | Time to replace |
| Below 1.0 V | Off | Off | Off | Used up |

The comparison is done by the comparator used in 4-4 (the output swings to one side depending on which of the op-amp's + and − is larger); here three of the four sections of an LM324 are used.
The thresholds are made by dividing 5 V with four resistors. In this exercise W1 of Wavegen on the Analog Discovery 3 (AD3) first stands in for the battery,
sweeping slowly up and down over 0.9–1.6 V, so you can check that the LEDs light and go out in turn.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/circuit/12-battery-checker.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Battery checker (LM324 compares with 1.4, 1.2, 1.0 V)
parts:
  VCC: vcc 4,1 5V
  RA: resistor 4,1 4,2.85 36k
  RB: resistor 4,2.85 4,6.85 2k
  RC: resistor 4,6.85 4,10.85 2k
  RD: resistor 4,10.85 4,14 10k
  G1: ground 4,14
  U1A: opamp 10,3.2 +down LM324
  U1B: opamp 10,7.2 +down LM324
  U1C: opamp 10,11.2 +down LM324
  R1: resistor 12,3.2 14,3.2 330
  D1: led 14,3.2 14,5 green
  R2: resistor 12,7.2 14,7.2 330
  D2: led 14,7.2 14,9 yellow
  R3: resistor 12,11.2 14,11.2 330
  D3: led 14,11.2 14,13 red
  G3: ground 14,5
  G4: ground 14,9
  G5: ground 14,13
  W1: triangle 7,12.4 7,14 l=$\mathrm{W1}$
  G2: ground 7,14
  M1: voltmeter 9,12.4 9,14 l=$\mathrm{CH1}$
  G6: ground 9,14
wires:
  - 4,2.85 -| U1A.-
  - 4,6.85 -| U1B.-
  - 4,10.85 -| U1C.-
  - 7,3.55 -| U1A.+
  - 7,7.55 -| U1B.+
  - 7,11.55 -| U1C.+
  - 7,3.55 -- 7,7.55 -- 7,11.55 -- 7,12.4
  - 7,12.4 -- 9,12.4
  - U1A.out -- 12,3.2
  - U1B.out -- 12,7.2
  - U1C.out -- 12,11.2
style:
  grid: on
  pitch: 1.2
spice:
  U1A: vp=5 vn=0
  U1B: vp=5 vn=0
  U1C: vp=5 vn=0
```

</details>

- Put 5 V across the divider (RA 36 kΩ (ohms), RB 2 kΩ, RC 2 kΩ, RD 10 kΩ, 50 kΩ in total) and 0.1 mA flows: the top of RD is at 1.0 V, the top of RC at 1.2 V and the top of RB at 1.4 V.
  All four are E24 values, and they give exactly the calculated 1.0, 1.2 and 1.4 V
- U1A, U1B and U1C are sections 1, 2 and 3 of the LM324. The + input gets the battery voltage (W1) and the − input a threshold. When the battery voltage is above the threshold the output goes High
  (about 3.5 V; on a 5 V supply the output of the LM324 rises only to about 1.5 V below the supply), and about 4.5 mA flows through 330 Ω into the LED
- The power pins of the LM324 (PIN 4 is +5 V, PIN 11 is GND) and the unused fourth section are not drawn (they are in the wiring diagram)
- The accuracy of the thresholds is set by the accuracy of the 5 V. If the 5 V is off by 5 %, the thresholds are off by 5 % too (70 mV for 1.4 V). Supplies on the AD3 is stable enough
- CH1 is the voltage of the battery (W1)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/breadboard/12-battery-checker.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (W1 stands in for the battery)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies, W1, CH1)
    pins: [V+, GND, 1-, W1, 1+]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (CH2)
    pins: [2-, 2+]
  U1: dip14 @ e14 LM324
  RA: resistor b1 b5 36k
  RB: resistor c5 c9 2k
  RC: resistor d9 d13 2k
  RD: resistor a13 -t13 10k
  R1: resistor i14 i10 330
  D1: led j10(A) j6(K) green i=4.5mA vf=2.0V
  R2: resistor j20 j24 330
  D2: led h24(A) h27(K) yellow i=4.5mA vf=2.0V
  R3: resistor b20 b24 330
  D3: led c24(A) c27(K) red i=4.5mA vf=2.0V
wires:
  - AD.V+ -- +t3 red
  - AD.GND -- -t4 black
  - +t1 -- a1 red
  - e5 -- f5 orange
  - g5 -- g15 orange
  - e9 -- f9 blue
  - h9 -- h19 blue
  - c13 -- c19 white
  - AD.W1 -- b18 yellow
  - a18 -- a22 yellow
  - e22 -- f22 yellow
  - g22 -- g18 yellow
  - i18 -- i16 yellow
  - j17 -- +b17 red
  - a17 -- -t17 black
  - b16 -- -t16 black
  - d14 -- d15 green
  - i6 -- -b6 black
  - j27 -- -b27 black
  - a27 -- -t27 black
  - +t29 -- +b29 red
  - -t30 -- -b30 black
  - AD.1+ -- d22 yellow
  - AD.1- -- -t8 black
  - AD1.2+ -- j14 green
  - AD1.2- -- -b11 black
```

</details>

- The LM324 (DIP-14) goes in columns 14 to 20 with its notch to the left. Row f below is PIN 1 to 7, and row e above is PIN 14 to 8 (right to left)
- The divider is at the left of the upper block. From column 1 (+5 V), RA (`b1`–`b5`), RB (`c5`–`c9`) and RC (`d9`–`d13`) are chained, and RD (`a13`) goes to the blue rail.
  Column 5 (1.4 V) goes by the orange wire to 1IN− (below column 15), column 9 (1.2 V) by the blue wire to 2IN− (below column 19), and column 13 (1.0 V) by the white wire to 3IN− (above column 19)
- W1 (yellow) enters 3IN+ (above column 18) and is distributed by yellow wires, going around through column 22, to 2IN+ (below column 18) and 1IN+ (below column 16). Every yellow wire carries the battery voltage
- The outputs are 1OUT (below column 14) → R1 → green (D1), 2OUT (below column 20) → R2 → yellow (D2), and 3OUT (above column 20) → R3 → red (D3). The LED cathodes go to the blue rails
- VCC+ (below column 17) goes to the lower red rail and VCC− (above column 17) to the upper blue rail. The upper and lower rails are joined at columns 29 and 30
- In the unused fourth section, 4IN+ (above column 16) goes to GND, and 4IN− and 4OUT (above columns 15 and 14) are joined by a short green wire (a follower that holds the output at 0 V)
- CH1 (1+) goes to column 22 (battery voltage), and CH2 (2+) to 1OUT (below column 14). 2− and 1− go to GND

The current through the breadboard is about 15 mA for the three LEDs and the LM324, within the range of the breadboard (200 mA per hole).

## Instrument settings

The instruments are Supplies, Wavegen and Scope on the AD3. Set V+ of Supplies to 5 V. Set W1 of Wavegen to a triangle wave, 0.1 Hz, amplitude 0.35 V (0.7 Vpp), offset 1.25 V, and it
travels between 0.9 V and 1.6 V and back in 10 seconds. Set Scope to CH1 (W1) at 200 mV/div, CH2 (green output) at 1 V/div, time base 1 s/div,
and trigger on CH1 rising at 1.25 V.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/scope/12-battery-checker.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Green output (CH2) is High while W1 is above 1.4 V
time: 1s/div
trigger: ch1 rising 1.25V at -5div
ch1: {wave: triangle 0.1Hz 0.7Vpp offset 1.25V, range: 200mV/div, position: -6div}
ch2: {wave: "= 3.5V * step(ch1 - 1.4V)", range: 1V/div, position: -4div}
cursors: [1.07s, 3.93s]
measure: [vmax, vmin]
notes:
  - text 2.5s 1.6V: 1.6 V
  - text ch1 7.5s 0.9V: 0.9 V
  - text ch2 2.5s 3.5V: green on (above 1.4 V)
```

</details>

Fig. 3 is the ideal (calculated) screen. CH2 goes High (about 3.5 V) at X1 (1.07 s), where CH1 rises above 1.4 V, and returns to 0 V at X2 (3.93 s), where it falls below 1.4 V.
During the same round trip, yellow goes out at 5.36 s, where 1.2 V is crossed downward, red goes out at 6.79 s, where 1.0 V is crossed downward, and red lights again at 8.22 s, where 1.0 V is crossed upward.
Move CH2 to the output of U1B or U1C (below or above column 20) and you see each switch at its own time.

Very close to a threshold, a little noise on W1 can make an LED flicker. This is because the comparator has no hysteresis (a width in the threshold), and
adding positive feedback as in 4-8 (Schmitt trigger) stops it. A battery voltage moves only slowly, so this exercise leaves it as it is.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Quad op-amp (DIP-14) | LM324 (used as comparators. The inputs work down to 0 V) |
| RA | Resistor (1/4 W) | 36 kΩ |
| RB, RC | Resistor (1/4 W) | 2 kΩ |
| RD | Resistor (1/4 W) | 10 kΩ |
| R1, R2, R3 | Resistor (1/4 W) | 330 Ω (LED current about 4.5 mA) |
| D1, D2, D3 | LED (5 mm) | Green, yellow, red |
| — | Power supply | V+ of Supplies on the AD3 (5 V) |
| — | Instrument | Wavegen on the AD3 (W1 = in place of the battery) and Scope (CH1 = battery, CH2 = green output) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Top of RB, RC, RD (with a multimeter) | 1.40 V, 1.20 V, 1.00 V | The divider makes the thresholds |
| W1 voltage where green lights and goes out (X1 and X2 of Fig. 3) | 1.40 V | When + exceeds −, the output goes High |
| W1 voltage where yellow and red go out | 1.20 V, 1.00 V | Three thresholds make a bar graph |
| Current in a lit LED | about 4.5 mA ((3.5 V − 2.0 V) ÷ 330 Ω) | The High of the LM324 is about 1.5 V below the supply |
| High of CH2 | about 3.5 V | Same as above (rough guide. It moves by about ±0.2 V with the load and the individual part) |

**When you measure a real battery**, remove W1, connect the battery + to column 22 and − to the blue rail, plug 33 Ω in parallel with the battery to load it with about 45 mA, and then read
(the loss in 33 Ω is 78 mW at 1.6 V, less than half of 1/4 W). Without a load, even a worn-out battery can show about 1.4 V.
Its internal resistance has grown, so the voltage drops when current is drawn. The 33 Ω drains the battery, so plug it in only while reading. To build it on a perfboard and keep it, see 12-7.

## Verification with LTspice

`sim/12-battery-checker.cir` runs Fig. 1 for 10 seconds with the triangle wave of W1 (the same times as Fig. 3). The LM324 is the same general-purpose op-amp model as in the 04-opamps exercises
(assumption: GBW 1 MHz, output High = supply − 1.5 V), and the LED is the same assumed model as in the other exercises.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Thresholds (top of RB, RC, RD) | 1.40, 1.20, 1.00 V | 1.400, 1.200, 1.000 V | Agrees |
| Divider current | 0.1 mA | 0.100 mA | Agrees |
| Times green lights and goes out | 1.07 s, 3.93 s | 1.073 s, 3.930 s (W1 is 1.400 V) | Agrees |
| Times yellow goes out, red goes out, red lights | 5.36 s, 6.79 s, 8.22 s | 5.359 s, 6.787 s, 8.216 s | Agrees |
| Output High | about 3.5 V | 3.50 V (set in the model) | As assumed in the model |
| LED current (green, red) | about 4.5 mA | 4.41 mA, 4.64 mA | Agrees |

</details>

The 3.5 V of the output High is an assumption put into the model, so LTspice does not verify it. Read CH2 on the real circuit and compare.

## Sources

Original work.

See also: [LM324 datasheet (TI)](https://www.ti.com/lit/ds/symlink/lm324.pdf), [Comparator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/コンパレータ), [Alkaline battery (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/アルカリマンガン乾電池)
