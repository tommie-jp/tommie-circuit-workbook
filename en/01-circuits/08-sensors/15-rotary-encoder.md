---
book: circuits
chapter: 8
id: 8-15
title: Rotary Encoder
tier: 200
source: 自作
board: BB
ja: da2d8ae8ef78686019c768bb1d50ed38cfd264a3
---

# 8-15 Rotary Encoder

A rotary encoder is a part that outputs the **direction** and **amount** of rotation of its shaft as two square waves. Unlike a potentiometer (volume control) it has no end,
and it turns any number of times. It is used for volume knobs, mouse wheels and the dials of instruments.

Inside are two sets of contacts (phase A and phase B), which close to GND and open as the shaft turns. The two sets are placed **a quarter period (90°) apart**,
so which one changes first tells the direction. This relation between the two signals is called **quadrature**.

- Clockwise: A goes L first, and B goes L a quarter period later.
- Counterclockwise: B goes L first, and A follows.

In this exercise the KY-040 module (CLK = phase A, DT = phase B) is used, and the oscilloscope of the Analog Discovery 3 (AD3) shows the 90° offset between the two signals.
The direction is decided by **the value of B at the moment A changes to L**. A D flip-flop (74HC74) remembers it
and lights the green LED for clockwise and the red LED for counterclockwise. The contacts are mechanical, so they bounce like the reed switch of 8-11. So that the bounce
does not make the flip-flop act by mistake, the signals are cleaned up with RC and a 74HC14 (Schmitt) before going in. Counting the direction and number of steps with a microcontroller is covered in 11-8.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/15-rotary-encoder.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 KY-040 phases cleaned up, 74HC74 holds the direction
parts:
  M1:
    type: device
    model: KY-040
    at: 2,4
    pins: [VCC, DT, CLK, GND]
    turn: mirror
  VCC: vcc 4,2 5V
  G0: ground 3.3,6
  M2: voltmeter 5,4 5,6 l=$\mathrm{CH2}$
  G1: ground 5,6
  R2: resistor 6.5,4 8,4 10k
  C2: capacitor 8,4 8,6 10n
  G2: ground 8,6
  U1B: not 10,4 74HC14
  M3: voltmeter 5,8 5,10 l=$\mathrm{CH1}$
  G3: ground 5,10
  R1: resistor 6.5,8 8,8 10k
  C1: capacitor 8,8 8,10 10n
  G4: ground 8,10
  U1A: not 10,8 74HC14
  U2: ic 15,6 74HC74
  VCC: vcc 15,3 5V
  G5: ground 15,8.5
  R3: resistor 19,5.5 21,5.5 1k
  D1: led 21,5.5 21,7.5 red
  G6: ground 21,7.5
  R4: resistor 18,9.5 20,9.5 1k
  D2: led 20,9.5 20,11.5 green
  G7: ground 20,11.5
  VCC: vcc 23,2 5V
  C3: capacitor 23,2 23,4 100n
  G8: ground 23,4
  VCC: vcc 26,2 5V
  C4: capacitor 26,2 26,4 100n
  G9: ground 26,4
wires:
  - M1.VCC -| 4,2
  - M1.GND -| 3.3,6
  - M1.DT -- 5,4 -- 6.5,4
  - 8,4 -- U1B.in
  - U1B.out -| U2.1D
  - M1.CLK -| 3.8,8
  - 3.8,8 -- 5,8 -- 6.5,8
  - 8,8 -- U1A.in
  - U1A.out -- 12,8
  - 12,8 |- U2.1CLK
  - U2.VCC |- 14,3.5
  - U2.1PRE |- 14.5,3.5
  - U2.1CLR |- 15,3.5
  - 14,3.5 -- 14.5,3.5 -- 15,3.5 -- 15,3
  - U2.GND |- 15,8.5
  - U2.1Q -| 19,5.5
  - U2./1Q -| 18,9.5
notes:
  - text 17,12.5 blue left: "C3 and C4 are between PIN 14 and PIN 7 of U1 and U2"
  - text 17,13.5 blue left: "Inputs of the 2nd circuit of U2 (PIN 10 to 13) go to 5V"
style:
  grid: on
  pitch: 1.2
```

</details>

- The **KY-040** is a board carrying the encoder contacts and 10 kΩ (kilohm) pull-up resistors from CLK and DT to 5 V (the pull-ups are inside the box in Fig. 1 and not drawn.
  Check the resistors on the surface of the board you bought to see whether they are fitted). A closed contact gives L (0 V), an open one H (5 V). The push button SW is not used.
- **R1 with C1 and R2 with C2** are the same debouncing as 8-11. When the contact closes, C discharges through R (10 kΩ) (τ (tau) = 10 kΩ × 10 nF = 0.1 ms),
  and when it opens, C charges through the pull-up and R, 20 kΩ in all (τ = 0.2 ms). During the short openings of the bounce (mostly 1 ms or less), the voltage of C does not get back to the threshold.
  When turned by hand, clicks are about 10 ms apart at the fastest, so a delay of 0.2 ms is no problem.
- **U1A and U1B (74HC14)** turn the dulled voltage of C back into a sharp square wave. They are inverters, so the sense is reversed, and the moment phase A changes to L becomes the rising edge of the U1A output.
- **U2 (74HC74)** takes in the value of its D input at the rising edge of its CLK input and keeps it on Q until the next rising edge. CLK gets U1A (phase A inverted)
  and D gets U1B (phase B inverted), so **the inverse of phase B at the moment phase A goes L** remains on Q.
  - Clockwise: phase A goes L first. At that moment phase B is still H, so D is L. Q = L and /Q = H, and **D2 (green) lights**.
  - Counterclockwise: phase B has already gone L. At the moment phase A goes L, D is H. Q = H, and **D1 (red) lights**.
- PRE and CLR (PIN 1 and PIN 4) are active-low inputs, so tie them to 5 V when not used. The inputs of the second circuit also go to 5 V (do not leave them floating).
- The LED current is (5 − 2.0) V ÷ 1 kΩ ≈ 3 mA (the output of the 74HC74 is guaranteed to stay at 3.84 V or more at 4 mA even with a 4.5 V supply, so nearly 5 V comes out).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/15-rotary-encoder.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 KY-040, RC, 74HC14, 74HC74 (KY-040 below, AD3 above)
board: full
parts:
  R1: resistor h2 h6 10k
  C1: capacitor/ceramic j6 -b6 10n
  R2: resistor h8 h12 10k
  C2: capacitor/ceramic j12 -b12 10n
  U1: dip14 @ e14 74HC14
  C3: capacitor/ceramic c11 c14 100n
  U2: dip14 @ e26 74HC74
  C4: capacitor/ceramic c23 c26 100n
  R3: resistor h30 h35 1k
  D1: led i35(A) i37(K) red i=3mA vf=2.0V
  R4: resistor g31 g40 1k
  D2: led h40(A) h42(K) green i=3mA vf=2.0V
  M1:
    type: device
    at: bottom
    model: KY-040
    pins: [CLK, VCC, GND, DT]
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies, Scope)
    pins: [V+, 1+, GND, 2+, 1-, 2-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t7 black
  - +b63 -- +t63 red
  - -b62 -- -t62 black
  - M1.VCC -- +b4 red
  - M1.GND -- -b5 black
  - M1.CLK -- j2 yellow
  - M1.DT -- j8 blue
  - g6 -- g14 yellow
  - i12 -- i16 blue
  - +t14 -- a14 red
  - a11 -- -t11 black
  - a15 -- -t15 black
  - a17 -- -t17 black
  - a19 -- -t19 black
  - j18 -- -b18 black
  - j20 -- -b20 black
  - g15 -- g28 orange
  - h17 -- h27 green
  - +t26 -- a26 red
  - a23 -- -t23 black
  - a27 -- +t27 red
  - a28 -- +t28 red
  - a29 -- +t29 red
  - a30 -- +t30 red
  - j26 -- +b26 red
  - j29 -- +b29 red
  - j32 -- -b32 black
  - j37 -- -b37 black
  - j42 -- -b42 black
  - e2 -- f2 yellow
  - e8 -- f8 blue
  - AD.1+ -- a2 yellow
  - AD.1- -- -t13 black
  - AD.2+ -- a8 blue
  - AD.2- -- -t16 black
```

</details>

- For power, V+ (5 V) of the AD3 Supplies goes to the top + rail and GND to the top − rail. Carry them to the bottom rails at the right end (columns 63 and 62).
- The **KY-040** is not inserted in the breadboard. Connect it from below with female-to-male jumper wires: `+` (VCC) to the + rail, GND to the − rail, CLK (yellow) to `j2` and DT (blue) to `j8`. SW is not used.
- **Debouncing**: CLK has R1 (columns 2–6) and C1 (column 6 and the − rail), and DT has R2 (columns 8–12) and C2 (column 12 and the − rail).
- The **74HC14 (U1)** is in columns 14–20. Column 6 goes to PIN 1 (1A, `f14`) with a yellow wire, and column 12 to PIN 3 (2A, `f16`) with a blue wire. PIN 2 (1Y, column 15) is phase A inverted and PIN 4 (2Y, column 17) is phase B inverted.
- The **74HC74 (U2)** is in columns 26–32. The lower row is PIN 1 to 7: PIN 1 1CLR (column 26), PIN 2 1D (column 27), PIN 3 1CLK (column 28), PIN 4 1PRE (column 29), PIN 5 1Q (column 30), PIN 6 /1Q (column 31), PIN 7 GND (column 32).
  1Y (column 15) goes to 1CLK (column 28) with an orange wire, and 2Y (column 17) to 1D (column 27) with a green wire. 1CLR and 1PRE go to the bottom + rail.
- **Unused inputs**: PIN 5, 9, 11 and 13 of the 74HC14 go to the − rail. PIN 10 to 13 of the second circuit of the 74HC74 (columns 27–30 upper) go to the + rail.
- **LEDs**: 1Q (column 30) → R3 → D1 (red, counterclockwise), /1Q (column 31) → R4 → D2 (green, clockwise). The cathodes go to the − rail.
- The oscilloscope probes from above. Carry columns 2 and 8 to the upper block with short yellow and blue wires, and insert 1+ (yellow) on the raw CLK voltage (`a2`) and 2+ (blue) on the raw DT voltage (`a8`).
- The current is 3 mA for one LED, 0.5 mA × 2 for the pull-ups and 1 mA or less for the two ICs, about 5 mA in total. This fits within the AD3 Supplies and the range of the breadboard.

## Instrument settings

The instrument is the AD3. Set V+ of the Supplies to 5 V. On Scope, CH1 goes on CLK (phase A) and CH2 on DT (phase B), horizontal 10 ms/div, vertical 2 V/div for both
(CH1 placed at the top, CH2 at the bottom). Turning by hand is not steady, so use **Single** and trigger on a falling edge of CH1 at 2.5 V.
Turn the shaft clockwise at about a quarter turn per second.

The screen you should see (the ideal shape that **assumes** a steady clockwise turn at 40 ms per click (25 Hz). The bounce is not drawn. Not measured).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/scope/15-rotary-encoder.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Clockwise — A (CH1) goes L 1/4 period before B (CH2)
time: 10ms/div
trigger: ch1 falling 2.5V at -4div
ch1: {wave: square 25Hz 2.5V offset 2.5V phase 180deg, range: 2V/div, position: 1div}
ch2: {wave: square 25Hz 2.5V offset 2.5V phase 90deg, range: 2V/div, position: -3.5div}
cursors: [0, 10ms]
measure: [freq, phase]
```

</details>

- After CH1 falls to L, CH2 falls to L a quarter period (10 ms in Fig. 3) later. The difference between cursors X1 and X2 is that offset.
- Phase in Measurements is the lag of CH2 relative to CH1, −90°. Turn counterclockwise and CH2 falls first, and it changes to +90° (lead).
- The bounce shows as thin spikes at the falling and rising edges. Widen the horizontal scale to 200 µs/div (microseconds) and you may see several spikes at a single falling edge.
  Move CH2 to PIN 2 of U1 (column 15), and the bounce is gone, leaving a single rising edge about 0.1 ms later.
- When you change the direction of rotation, the LED color switches on the first click.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| M1 | Rotary encoder module | KY-040 (5 pins CLK, DT, SW, +, GND. 10 kΩ pull-ups on CLK and DT) |
| R1, R2 | Resistor (1/4 W) | 10 kΩ |
| R3, R4 | Resistor (1/4 W) | 1 kΩ |
| C1, C2 | Multilayer ceramic capacitor | 0.01 µF (103) |
| C3, C4 | Multilayer ceramic capacitor | 0.1 µF (104) |
| U1 | Schmitt-trigger inverter | 74HC14 (2 circuits used) |
| U2 | D flip-flop | 74HC74 (1 circuit used) |
| D1 | LED (red, counterclockwise) | V<sub>F</sub> ≈ 2.0 V |
| D2 | LED (green, clockwise) | V<sub>F</sub> ≈ 2.0 V |
| — | Power supply | 5 V (V+ of the AD3 Supplies, about 5 mA in total) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CLK and DT (at rest) | 5 V or 0 V (depends on the click position) | An open contact is H through the pull-up, a closed one L |
| Offset between CH1 and CH2 (clockwise) | CH2 lags by a quarter period (90°) | Two phases in quadrature. The direction is decided by which comes first |
| Offset between CH1 and CH2 (counterclockwise) | CH2 leads by a quarter period (90°) | Same as above |
| From the contact closing until the U1 output goes H | About 0.1 ms | Time for the discharge with τ = R1 × C1 = 0.1 ms to fall to V<sub>T−</sub> |
| LEDs after turning clockwise | D2 (green) lit, D1 dark | The inverse (L) of phase B (H) at the moment phase A falls remains on Q |
| LEDs after turning counterclockwise | D1 (red) lit | Phase B at the same moment is L, so Q = H |
| LED current | About 3 mA | (5 − 2.0) V ÷ 1 kΩ |

If red lights instead of green when turning clockwise, the module has phase A and phase B assigned the other way round. Swap the CLK and DT wires.

## Verification with LTspice

`sim/15-rotary-encoder.cir` solves Fig. 1. The contacts are switches to GND with 10 kΩ pull-ups,
and the two cases clockwise (phase A 10 ms ahead) and counterclockwise (phase B 10 ms ahead) are run with `.step` (no bounce included).
The 74HC14 is replaced with SCHMITT (the same thresholds as 8-11) and the 74HC74 with the DFLOP of LTspice.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| From the contact closing until the U1A output goes H | About 0.1 ms | 0.108 ms | Agrees |
| Q and /Q after clockwise | L and H (green lights) | 0 V and 5.0 V | Agrees |
| Q and /Q after counterclockwise | H and L (red lights) | 5.0 V and 0 V | Agrees |
| LED current | About 3 mA | 3.05 mA | Agrees |

</details>

The behavior including the bounce (the RC absorbs the bounce) is the same as what was checked with LTspice in 8-11 and is not solved here.
The length of the contact bounce inside a KY-040 depends on the part and how it is turned.

## Sources

Original work. The operation of the 74HC74 and 74HC14 is from the Texas Instruments [SN74HC74 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc74.pdf)
(Function Table) and [SN74HC14 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc14.pdf).

See also: [Rotary encoder (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ロータリエンコーダ), [Rotary encoder (Wikipedia)](https://en.wikipedia.org/wiki/Rotary_encoder)
