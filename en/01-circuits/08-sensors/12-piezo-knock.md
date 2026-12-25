---
book: circuits
chapter: 8
id: 8-12
title: Piezo (Knock)
tier: 200
source: 自作
board: BB
ja: 313e028d4b5739d05a170d12ce202cf8a7d5f1eb
---

# 8-12 Piezo (Knock)

The inside of a piezo buzzer, a **piezo element** made of a piezoelectric ceramic bonded to a brass disc, is used here as a **sensor**, not to make sound.
When a piezoelectric ceramic is strained by a force, charge appears on its two faces (the piezoelectric effect). Tap the desk with a finger and the disc of the element vibrates,
giving a voltage that swings at a few kHz while it dies away. A knock sensor (an input that responds to a tap), the pad of an electronic drum
and the detection of knocking in a car engine work on the same principle.

Two things matter when handling a piezo element.

1. **The voltage is large**: a flick of a finger gives over 10 V, and dropping it gives tens of volts. Fed straight into an IC input it breaks the IC,
   so a resistor and diodes hold it within 0–5 V (clamp).
2. **The output lasts only an instant**: the vibration is gone within a few ms. To light an LED long enough to see, the peak voltage is stored in a capacitor
   and let out slowly (peak hold), stretching it to about 0.2 s.

In this exercise the knock vibration is clamped, stretched by a peak hold, and the comparator LM393 lights an LED.
The oscilloscope of the Analog Discovery 3 (AD3) shows the clamped vibration and the hold voltage at the same time.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/12-piezo-knock.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Clamp and stretch a piezo knock, LM393 lights an LED
parts:
  PZ1: buzzer 2,4 2,6 l=$\mathrm{PZ1}$
  G1: ground 2,6
  R1: resistor 3.5,4 3.5,6 1M
  G2: ground 3.5,6
  R2: resistor 5,4 7,4 10k
  D2: diode 7,6 7,4
  G3: ground 7,6
  D1: diode 8,4 8,2
  VCC: vcc 8,2 5V
  M2: voltmeter 9,4 9,6 l=$\mathrm{CH2}$
  G6: ground 9,6
  D3: diode 10,4 12,4
  C1: capacitor 12,4 12,6 100n
  G4: ground 12,6
  R3: resistor 14,4 14,6 1M
  G5: ground 14,6
  M1: voltmeter 16,4 16,6 l=$\mathrm{CH1}$
  G7: ground 16,6
  U1A: opamp 19,5 +down LM393
  VCC: vcc 17,7 5V
  R4: resistor 17,7 17,9 100k
  R5: resistor 17,9 17,11 10k
  G8: ground 17,11
  VCC: vcc 22,1 5V
  R6: resistor 22,1 22,3 1k
  D4: led 22,3 22,5 red
  VCC: vcc 24,1 5V
  C2: capacitor 24,1 24,3 100n
  G9: ground 24,3
wires:
  - 2,4 -- 3.5,4 -- 5,4
  - 7,4 -- 8,4 -- 9,4 -- 10,4
  - 12,4 -- 14,4 -- 16,4 -- 17,4
  - 17,4 |- U1A.-
  - 17,9 -- 17.5,9
  - 17.5,9 |- U1A.+
  - U1A.out -| 22,5
notes:
  - text 20,8 blue left: "U1 is an LM393 (PIN 8 +5V, PIN 4 GND)"
  - text 20,9 blue left: "C2 is between PIN 8 and PIN 4"
style:
  grid: on
  pitch: 1.2
spice:
  U1A: vp=5 vn=0
```

</details>

- **PZ1 and R1**: a piezo element is a part that produces charge, and electrically it can be treated as "an EMF in series with a capacitance (about 20 nF for a 27 mm diameter element)"
  (equivalent circuit). R1 (1 MΩ (megohm)) lets the accumulated charge leak away and returns the resting voltage to 0 V.
- **R2 with D1 and D2 (clamp)**: when the vibration voltage goes above 5 V + 0.6 V, D1 conducts, and below −0.6 V, D2 conducts,
  holding the CH2 point (Q below) within −0.6 to 5.6 V. R2 (10 kΩ) sets the current that flows then. Even when the voltage peaks at 20 V, it is (20 − 5.6) V ÷ 10 kΩ ≈ 1.4 mA,
  small for the 1N4148 (200 mA) and for the 5 V supply.
- **D3, C1 and R3 (peak hold)**: D3 conducts and charges C1 only while Q is 0.6 V higher than the voltage of C1 (the CH1 point, H below).
  When the vibration is gone, D3 stops, and C1 discharges slowly through R3. The time constant is R3 × C1 = 1 MΩ × 100 nF = **0.1 s**.
- **U1A (comparator)**: the − input of the LM393 gets H, and the + input gets 5 V divided by R4 and R5, 5 V × 10 ÷ 110 ≈ **0.45 V**. When H goes above 0.45 V,
  the output goes L, current flows from R6 through D4, and D4 lights. The output of the LM393 is open collector (like the A3144 of 8-8) and sinks current only when L.
- If the peak of H is about 3.5 V, it takes 0.1 s × ln(3.5 ÷ 0.45) ≈ **0.2 s** to fall to 0.45 V. This is how long the LED stays lit.
- The common-mode input range of the LM393 is 0 to (5 V − 1.5 V), but the datasheet says "if one input is within the range, the other may go up to the supply voltage". In this circuit
  the 0.45 V of the + input is within the range, so the output is correct even when H rises to 3.5 V.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/12-piezo-knock.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Piezo element, clamp, peak hold and LM393
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies)
    pins: [V+, GND]
  PZ1: buzzer b3 b6
  R1: resistor a3 -t3 1M
  R2: resistor d3 d9 10k
  D2: diode -t9 a9
  D1: diode b9 b12
  D3: diode g9 g14
  C1: capacitor/ceramic j14 -b14 100n
  R3: resistor h14 h17 1M cap=above
  U1: dip8 @ e20 LM393
  R4: resistor g25 g29 100k
  R5: resistor j25 -b25 10k
  R6: resistor d15 d19 1k
  D4: led h19(A) h20(K) red cap=above i=3mA vf=2.0V
  C2: capacitor/ceramic b18 b20 100n
  SC:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope)
    pins: [2+, 2-, 1+, 1-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t1 -- -b1 black
  - a6 -- -t6 black
  - a12 -- +t12 red
  - e9 -- f9 orange
  - j17 -- -b17 black
  - i14 -- i21 yellow
  - a20 -- +t20 red
  - a18 -- -t18 black
  - a22 -- -t22 black
  - a23 -- -t23 black
  - j23 -- -b23 black
  - +t29 -- a29 red
  - e29 -- f29 red
  - h22 -- h25 green
  - a15 -- +t15 red
  - e19 -- f19 orange
  - SC.2+ -- j9 blue
  - SC.2- -- -b11 black
  - SC.1+ -- j21 yellow
  - SC.1- -- -b27 black
```

</details>

- 5 V goes from V+ of the AD3 Supplies to the top + rail, and GND to the top − rail. Join the top and bottom − rails at the left end.
- **Input (column 3)**: insert the two wires of the piezo element in `b3` (signal) and `b6` (GND, to the − rail with a black wire). Stick the element to the desk with double-sided tape.
  The side with the red wire is often the signal, but either polarity works (the vibration swings both positive and negative). R1 is between column 3 and the − rail.
- **Clamp (column 9 = Q)**: R2 (columns 3→9, row d). D2 has its anode on the − rail and its cathode in `a9`. D1 has its anode in `b9` and its cathode (striped side) in column 12,
  and column 12 goes to the + rail with a red wire. Column 9 crosses to the lower block with an orange wire.
- **Peak hold (column 14 lower = H)**: D3 (anode `g9`, cathode `g14`), C1 (`j14` and the bottom − rail), R3 (columns 14→17, from column 17 to the − rail).
- Insert the **LM393** across the gap with the notch to the left. PIN 1 (1OUT) is `f20` at the lower left and PIN 8 (VCC) is `e20` at the upper left.
  H goes to PIN 2 (1IN−) with the yellow wire `i14 -- i21`. The + input, PIN 3 (column 22), crosses to column 25 with a green wire, where R4 (columns 25→29, column 29 from the + rail with a red wire) and
  R5 (between column 25 and the − rail) connect. PIN 4 (GND, column 23 lower) goes to the − rail. The inputs of the unused second circuit (PIN 5 and 6 = columns 23 and 22 upper) are tied to the − rail, and PIN 7 (2OUT) is left open.
- **LED**: the right end of R6 (columns 15→19 upper, column 15 from the + rail) crosses to column 19 lower with an orange wire. Insert the anode of D4 in `h19` and the cathode in `h20` (the same column as PIN 1).
- C2 goes in columns 18–20 upper, right next to PIN 8 (column 18 to the − rail).
- On the oscilloscope, insert 2+ (blue) in Q (`j9`) and 1+ (yellow) in H (`j21`, column 21 of PIN 2 of the LM393).
- The current is about 3 mA for the LED, 45 µA (microamperes) in R4 and R5, and 1 mA or less for the LM393, about 4 mA in total. This fits within the AD3 Supplies and the range of the breadboard.

## Instrument settings

The instrument is the AD3. Set V+ of the Supplies to 5 V. On Scope, CH1 goes on H (column 21) and CH2 on Q (column 9), horizontal 1 ms/div, vertical 1 V/div for both.
The tap strength differs every time, so use **Single**, trigger on a rising edge of CH2 at 1 V, and put the trigger position 1 division from the left.
Tap the desk with the element on it lightly with a fingertip.

The screen you should see (a rough guide that **assumes** the tap vibration is "20 V, 4 kHz, decaying in 1 ms", copying the shape solved in LTspice into equations, not measured).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/scope/12-piezo-knock.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Clamped vibration (CH2) and hold voltage (CH1)
time: 1ms/div
trigger: ch2 rising 1V at -4div
ch1: {wave: = 3.55V * step(t) * (1 - exp(-t/0.5ms)), range: 1V/div, position: -3div}
ch2: {wave: "= max(min(16V * step(t) * exp(-t/1ms) * sin(2 * pi * 4kHz * t), ch1 + 0.5V), -0.6V)", range: 1V/div, position: -3div}
cursors: [0, 2ms]
measure: [vmax, vmin]
notes:
  - text 3ms 3.8V: H falls over 0.1 s
```

</details>

- CH2 (Q) swings up and down at 4 kHz and is cut off at −0.6 V at the bottom. The upper peaks are low while C1 is still low, eaten up by the charging of C1,
  and rise to nearly 4 V as C1 fills (the peaks of Q are held down by the current flowing through D3 into C1).
- CH1 (H) steps up at each peak and reaches 3.5 V in about 2 ms. After that it falls with a 0.1 s time constant, which looks almost flat on a 1 ms/div screen.
- **See how long the LED stays lit**: at 50 ms/div horizontal, H falls from 3.5 V, crosses 0.45 V after about 0.2 s, and the LED goes out.
  Move CH2 to PIN 1 of the LM393 (column 20), and you see a square pulse that is L for those 0.2 s.
- **Compare without R1**: without R1, the only escape path for the charge of the piezo element is R2 and the clamp, and a DC offset may remain after a tap
  (the element also produces charge from a change of temperature: the pyroelectric effect, the principle of the PIR sensor of 8-6).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| PZ1 | Piezo element (the element of a piezo buzzer, with wires) | About 27 mm diameter. Capacitance around 20 nF (rough guide, differs from part to part) |
| R1, R3 | Resistor (1/4 W) | 1 MΩ |
| R2 | Resistor (1/4 W) | 10 kΩ |
| R4 | Resistor (1/4 W) | 100 kΩ |
| R5 | Resistor (1/4 W) | 10 kΩ |
| R6 | Resistor (1/4 W) | 1 kΩ |
| D1, D2, D3 | Small-signal diode | 1N4148 |
| C1, C2 | Multilayer ceramic capacitor | 0.1 µF (104) |
| U1 | Comparator | LM393 (one of its 2 circuits is used) |
| D4 | LED (red) | V<sub>F</sub> ≈ 2.0 V |
| — | Power supply | 5 V (V+ of the AD3 Supplies, about 4 mA in total) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Bottom end of Q (CH2) | About −0.6 V | Clamp by D2. Cuts the negative peaks before the IC input |
| Upper peaks of Q (CH2) | Up to around 4 V (after C1 has filled) | Held down by the charging from D3 into C1 rather than by the D1 clamp (5.6 V) |
| Peak of H (CH1) | About 3.5 V (depends on the tap strength) | The peak hold stores the peak of the vibration |
| Time for H to fall from 3.5 V to 0.45 V | About 0.2 s | Discharge with R3 × C1 = 0.1 s |
| + input of the LM393 (PIN 3) | About 0.45 V | 5 V × 10 kΩ ÷ 110 kΩ. The threshold for deciding there was a tap |
| Current of D4 (while lit) | About 3 mA | (5 − 2.0) V ÷ 1 kΩ |

## Verification with LTspice

`sim/12-piezo-knock.cir` solves Fig. 1. The piezo element is the equivalent circuit "EMF + series 20 nF",
and the EMF is **assumed** to be a vibration of 20 V, 4 kHz, with a decay time constant of 1 ms (a rough guide for a finger tap, not measured). The open-collector output of the LM393
is replaced with a voltage-controlled switch, and the 1N4148 uses the standard LTspice model.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Bottom end of Q | About −0.6 V | −0.61 V | Agrees |
| Upper peaks of Q | Around 4 V | 4.02 V | Agrees |
| Peak of H | About 3.5 V | 3.56 V | Agrees |
| Threshold (+ input) | About 0.45 V | 0.455 V | Agrees |
| From the tap until the LED goes out | About 0.2 s | 0.207 s | Agrees |
| Current of D4 | About 3 mA | 3.6 mA | Close (the V<sub>F</sub> of the LED model is lower than 2.0 V) |
| Peak at the element terminal (left of R2) | Over 10 V | 15.9 V | Agrees (the reason no IC is connected to this point) |
| Peak current in D1 | About 1 mA or less | 1 µA | Agrees (at this strength the upper clamp hardly works. It works with a harder tap) |

</details>

The size of the EMF and the vibration frequency are assumptions and change a lot with the size of the element, how it is stuck down and how you tap. The peak of H changes with the tap strength,
but the LED lights whenever H goes above 0.45 V, and the time grows only with the logarithm of the peak of H (twice the peak gives +0.07 s).

## Sources

Original work. The handling of the common-mode range of the LM393 is from the Texas Instruments [LM393 datasheet](https://www.ti.com/lit/ds/symlink/lm393.pdf)
(note to Electrical Characteristics: if one input is within the common-mode range, the other may go up to the supply voltage).

See also: [Piezoelectricity (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/圧電効果)
