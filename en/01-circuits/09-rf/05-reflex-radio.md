---
book: circuits
chapter: 9
id: 9-5
title: One-Transistor Reflex Radio
tier: 100
source: 自作
board: BB
era: 古
ja: 09acaea274f432b4a0e4de641bde72f66e4800cc
---

# 9-5 One-Transistor Reflex Radio

The one-transistor radio of 9-3 only **amplified the high frequency before** detecting it.
**Reflex** is a method that **returns the detected audio to the base of the same transistor
once more**, so the same single transistor amplifies a second time (this time at low frequency). It is a trick of old radios
for gaining gain without adding transistors.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/05-reflex-radio.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 One-transistor reflex, detected audio back to base
parts:
  ANT: antenna 1,7
  L1: inductor 2,7 2,9 250u
  GL: ground 2,9
  VC1: capacitor-var 4,7 4,9 l=$\mathrm{VC}_1$
  GVC: ground 4,9
  C1: capacitor 6,7 7,7 22p
  Q1: npn 10,7
  VCC: vcc 10,1 5V
  Rc: resistor 10,1 10,3 1.5k
  Rb: resistor 10,6 8,6 180k
  GE: ground 10,8
  D1: diode 11,5 13,5 1N60
  C3: capacitor 14,5 14,7 0.001u
  GC3: ground 14,7
  R3: resistor 16,5 16,7 100k
  GR3: ground 16,7
  Cf: capacitor 18,9 16,9 0.1u
  Rf: resistor 15,9 11,9 470k
  L2: inductor 11,3 13,3 1m
  C5: capacitor 13,3 15,3 0.1u
  EAR: earphone 23,3 23,5 l=$\mathrm{EAR}$
  C6: capacitor 20,3 20,5 0.001u
  GC6: ground 20,5
wires:
  - 1,7 -- 6,7
  - 7,7 -- 8,7
  - 8,7 -- Q1.B
  - 8,6 -- 8,7
  - Q1.C -- 10,6
  - 10,6 -- 10,5
  - 10,5 -- 10,3
  - 10,3 -- 11,3
  - 10,5 -- 11,5
  - Q1.E -- 10,8
  - 13,5 -- 18,5
  - 18,5 -- 18,9
  - 16,9 -- 15,9
  - 11,9 -- 7.5,9
  - 7.5,9 -- 7.5,7
  - 15,3 -- 21,3
  - 21,3 -- 23,3
  - 23,5 -- 22,5
  - 22,5 -- 20,5
```

</details>

- **The front end is the same as 9-3**: the L1 and VC1 tank selects the station, and the small coupling capacitor C1 (22 pF) passes it to the base of Q1.
  The input resistance of the base is low, about 1.2 kΩ (r<sub>π</sub> (π is pi) ≈ 2.9 kΩ in parallel with Rb, which looks smaller by the gain, 180 kΩ / 86 ≈ 2.1 kΩ),
  so with C1 at 0.01 µF the Q of the tuned circuit drops to about 1 and the stations do not separate.
  With 22 pF the voltage that reaches the base becomes about 1/11, but in exchange a loaded Q of about 55 remains (bandwidth about 18 kHz, assuming an unloaded Q of 100 for L1).
  The calculation is in 01-circuits/09-rf/03-one-transistor-radio.md (9-3)
- **The bias** is the same collector feedback as 9-3, with only Rb lowered to 180 kΩ
  (assuming hFE = 200, Ic = (5 V − 0.6 V) / (180 kΩ/200 + 1.5 kΩ) = 4.4 V / 2.4 kΩ ≈ 1.8 mA,
  Vc = 5 V − 1.8 mA × 1.5 kΩ ≈ 2.3 V)
- **The detection is also the same as 9-3**: D1 detects from the collector, C3 drops the high frequency to GND, and R3 is the load of the detector
- **The reflex starts here**: the detected audio (the cathode side of D1) is
  **returned once more to the base of Q1 through Cf (0.1 µF) and Rf (470 kΩ)**. Cf blocks DC.
  C3 has already dropped the high frequency, so almost only audio returns. On the base, "the high frequency from the tank" and "the returned audio"
  ride **on top of each other**
- The collector carries **both the amplified high frequency (no longer needed) and the amplified audio**. L2
  stops the high frequency, C5 blocks DC, and C6 lets the remaining high frequency escape to GND, so
  only the **audio amplified twice** reaches EAR
- **EAR** is the same crystal earphone as 9-2 (capacitance about 15 nF, about 10.6 kΩ at 1 kHz). A dynamic earphone does not sound
- For audio, C5 and the earphone + C6 (about 16 nF together) form a series divider, and
  the earphone receives about 0.86 times the audio at the collector (about −1.3 dB). The high-frequency cutoff
  seen from Rc is about 7.7 kHz, so the voice band (up to 3 kHz) is not lost
- **L2 is a dam for the high frequency (RFC)**: the about 16 nF of EAR and C6 is only about 10 Ω at 1 MHz, and if they were connected straight to the collector,
  the high frequency would leak to GND and the gain would fall below 1.
  L2 is about 6.3 kΩ at 1 MHz (about 3.3 kΩ even at 531 kHz), so the high-frequency load
  returns to about 1.2 kΩ in parallel with Rc, and the gain becomes about 85 (g<sub>m</sub> ≈ 70 mS. This is the upper-limit calculated value without the load of D1 and Rb;
  the effective gain is 45–81 in "Verification with LTspice" below). For 1 kHz audio it is about 6 Ω and passes almost unchanged
- Rf (470 kΩ) limits the amount of feedback. Too small, and the high frequency also loops around and oscillation becomes likely; too large, and the audio does not return and the effect weakens

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/05-reflex-radio.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building it on the breadboard
board: half
parts:
  VC1:
    type: device
    at: top
    label: Polyvaricon 260pF
    pins: [E, A]
  ANT:
    type: device
    at: top
    label: Antenna
    pins: ["1"]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [W1, V+, GND, 2-, 2+, 1-, 1+]
  EAR:
    type: device
    at: bottom
    label: Crystal earphone
    pins: [A, B]
  L1a: inductor/axial b8 b4 220u
  L1b: inductor/axial e4 i4 33u cap=left
  C1: capacitor/ceramic d8 d14 22p
  RS: resistor e8 i8 100k cap=left
  Q1: transistor j14(B) j15(C) j16(E) 2SC1815 cap=left
  Rf: resistor b14 b19 470k
  Rc: resistor d18 d15 1.5k
  D1: diode a18(A) a24(K) 1N60
  Cf: capacitor/ceramic c19 c24 0.1u
  C3: capacitor/ceramic b24 b28 0.001u
  R3: resistor d24 d28 100k
  Rb: resistor h14 h18 180k cap=left
  L2: inductor/axial i18 i21 1m
  C5: capacitor/ceramic f21 f24 0.1u
  C6: capacitor/ceramic h24 h28 0.001u
wires:
  - ANT.1 -- a10 yellow
  - AD.W1 -- j8 orange
  - AD.2+ -- j18 blue
  - i24 -- AD.1+ blue [h-10]
  - AD.V+ -- +b10 red
  - AD.GND -- -b12 black
  - AD.1- -- -b20 black
  - AD.2- -- -b13 black
  - +t29 -- +b29 red
  - c8 -- c10 yellow
  - VC1.A -- a8 yellow
  - VC1.E -- -t6 black
  - j4 -- -b4 black
  - e14 -- f14 orange
  - e18 -- f18 blue
  - +t15 -- a15 red
  - a28 -- -t28 black
  - g15 -- g18 blue
  - f16 -- f17 black
  - j17 -- -b17 black
  - EAR.A -- j24 green
  - EAR.B -- -b29 black
  - j28 -- -b28 black
  - -t30 -- -b30 black
```

</details>

- The AD3 is placed at the bottom. V+ (the 5 V of Supplies) goes to the lower red rail (column 10),
  and GND to the lower blue rail (column 12). Column 29 bridges the upper and lower + rails, and column 30 the upper and lower − rails
- As in 9-3, the front end gathers VC1, L1a and C1 in column 8. The antenna goes in column 10 (`a10`) and reaches column 8 through the short yellow wire in row c
- L1a runs from column 8 in row b to column 4 on the left.
  L1b is inserted vertically across the gap in column 4 (`e4` and `i4`), and goes from `j4` to the lower − rail. Nothing else is inserted in the upper column 4
- Q1 faces the same way as in 9-3 (flat face toward the upper block, B, C, E from the left) and is inserted in columns 14–16 of row j
- The base (column 14) is also brought out to the upper block by a short e–f wire. The collector (column 15) crosses to column 18 by the blue wire in row g,
  and from column 18 an e–f wire brings it out to the upper block. The emitter (column 16) crosses to column 17 by a short wire in row f, and from column 17 goes to the lower − rail
- The reflex feedback runs from the cathode of D1 (column 24) → Cf → column 19 → Rf → the base (column 14).
  From the collector (i18), L2 goes to column 21, and C5 goes to the A terminal of EAR (lower column 24)
- For the test, as in 9-3, W1 of the AD3 enters column 8 of the tuned circuit through RS (100 kΩ), and the ANT wire is removed. Pull out RS when listening to broadcasts.
  RS is inserted vertically across the gap (`e8` and `i8`), and W1 goes in the lower column 8 (`j8`). 1+ goes to the A terminal of the earphone (`i24`),
  2+ to column 18 of the collector (`j18`), and 1− and 2− to the lower − rail (columns 20 and 13)

## Instrument settings

The instrument is the Analog Discovery 3. The 1 MHz carrier is within the range of Scope (10 MHz or less), and the current consumption of about 1.8 mA is
within the power supply guide (200 mA). Turn VC1 to where the band of CH2 (collector) is thickest
(about 81 pF by calculation; together with the about 20 pF from C1, f<sub>0</sub> ≈ 1.00 MHz. In practice, close it a little more for the capacitance of the wiring).

| Item | Value |
| --- | --- |
| Supplies | V+ = 5 V, output ON |
| Wavegen W1 | Carrier Sine 1 MHz, amplitude 200 mV<sub>p</sub>, Modulation: AM, modulating wave Sine 1 kHz, modulation depth 50 % |
| Scope CH1 (1+ = A terminal of the earphone) | Coupling DC, 50 mV/div (the swing is 1.8 divisions; finer, and it overlaps CH2), Offset +100 mV (0 V two divisions above the center of the screen) |
| Scope CH2 (2+ = collector) | Coupling DC, 500 mV/div, Offset −3.2 V (the DC 2.2 V two divisions below the center of the screen) |
| Scope time base and trigger | 200 µs/div, rising edge of CH1 |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/05-reflex-radio.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 AM test, earphone CH1 and collector CH2
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: = 0.0447V * sin(2 * pi * 1kHz * t), range: 50mV/div, position: 2div}
ch2: {wave: = 2.20V + 0.052V * sin(2 * pi * 1kHz * t) + 0.58V * (1 - 0.52 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 1MHz * t), range: 500mV/div, position: -6.4div}
measure: [vpp, avg, freq]
cursors: [250us, 750us]
```

</details>

- Fig. 3 is the expected screen based on the results of "Verification with LTspice" below, not a measurement
- CH1 (earphone) is 1 kHz, about 0.09 Vpp (89 mVpp in LTspice). It is after C5 has blocked DC, so it swings around 0 V.
  Removing Cf makes the 1 kHz drop to about 2.5 mVpp (about 31 dB), and at 50 mV/div it looks almost flat. You can compare the effect of the feedback by eye
- CH2 (collector) is a DC of about 2.2 V (close to the calculated 2.3 V) with the 1 MHz carrier on it, and its amplitude swells and shrinks between about 0.28 and 0.88 V<sub>p</sub> at 1 kHz.
  By the returned audio (about 0.1 Vpp), the center of the band also wobbles at 1 kHz. In LTspice the peaks and troughs of the collector are 1.25–2.94 V.
  At this time the tuned circuit is at most about 0.15 V<sub>p</sub>, and the base at most about 11 mV<sub>p</sub>
- **Where the band of CH2 is thickest, CH1 is at a trough.** The detected audio is higher the thicker the band, but when returned to the base, Q1 inverts it as it amplifies
- **Checking the tuning**: turn off the Modulation of W1 and move the frequency up and down. The two points where the amplitude of CH2 is 0.71 times the peak are
  about 984 kHz and about 1018 kHz (width about 34 kHz, Q ≈ 29; a small-signal calculation). In the test RS (100 kΩ) is also a load, so the peak is gentler than when receiving (Q ≈ 55)

## Looking at the tuned circuit alone with the VNA

The procedure and the screen for removing only L1 and VC1 from the circuit and looking at them with the LiteVNA64 are in
[side note: 9-2 the tuned circuit on the VNA (in Japanese)](../../../01-circuits/09-rf/02-crystal-radio-vna/README.md).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| L1 (L1a and L1b in Fig. 2) | 2 inductors (axial) | 250 µH (L1a 220 µH and L1b 33 µH in series. 9-2) |
| VC1 | Polyvaricon | 20–260 pF |
| C1 | Ceramic capacitor | 22 pF |
| Rb | Resistor | 180 kΩ |
| Rc | Resistor | 1.5 kΩ |
| Q1 | NPN transistor | 2SC1815 |
| D1 | Germanium diode | 1N60 |
| C3, C6 | 2 ceramic capacitors | 1 nF |
| R3 | Resistor | 100 kΩ |
| Cf, C5 | 2 ceramic capacitors | 0.1 µF |
| Rf | Resistor | 470 kΩ |
| L2 | Inductor (axial) | 1 mH |
| EAR | Crystal earphone | Capacitance about 15 nF |
| RS | Resistor (for the test) | 100 kΩ |
| — | Power supply, test signal source, oscilloscope | Analog Discovery 3 (V+ = 5 V, W1, Scope 1 and 2) |

## Values to check

A rough guide for listening and comparing. First check with a multimeter that the collector voltage of Q1 is near the calculated value of about 2.3 V.

| What to check | Expected value |
| --- | --- |
| Receive a station and remove Cf (cut the feedback) | **The sound gets quieter** (the reflex effect disappears. About 31 dB with the LTspice test signal) |
| Turn VC1 to select a station | Each station is heard separately (calculated loaded Q ≈ 55, bandwidth about 18 kHz. The load of the antenna wire is not counted) |
| Lower Rf to 100 kΩ | The sound gets louder, but on some stations a "boo" oscillation tone may mix in (a sign that the feedback is too strong) |

## Verification with LTspice

In `sim/05-reflex-radio.cir`, the AM test signal (as in the table of instrument settings, through RS 100 kΩ, VC1 81 pF) was fed into the whole circuit of Fig. 1,
and the 1 kHz component at the earphone (EAR + C6) was read by transient analysis (reading the last 6 ms). The tuning width is an AC analysis in `sim/05-reflex-radio-ac.cir`.
The loss of L1 is a parallel 158 kΩ (unloaded Q = 100), Q1 is a substitute model of the 2SC1815 (the same as `sim/agc.cir`, with only BF at 200),
and the 1N60 is IS = 0.2 µA, RS = 25 Ω. All are assumptions made from rough guides, not measured values.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| DC at the collector | About 2.3 V | 2.20–2.26 V (moves with and without the signal) | Agrees (within 10%) |
| Collector current | About 1.8 mA | 1.8–1.9 mA | Agrees |
| Tuning width in the test (RS 100 kΩ) | 984–1018 kHz (Q ≈ 29) | Peak 1.001 MHz, 984.1–1018.1 kHz | Agrees |
| When receiving (RS removed, driven by current) | Width about 18 kHz (Q ≈ 55) | 991.9–1010 kHz. If the Q of L1 is 50, Q ≈ 35 | Agrees |
| With C1 at 0.01 µF (VC1 100 pF, RS 1 kΩ) | Q about 1 | No peak with a readable −3 dB width appears in 0.6–1.4 MHz | Agrees (cannot select stations) |
| 1 kHz at the earphone with Cf removed | The sound gets quieter (about 31 dB) | 89 mVpp with feedback, 2.5 mVpp with Cf removed | Agrees |
| Lower Rf to 100 kΩ | The sound gets louder. Oscillation tone on some stations | 0.25 Vpp (about 2.8 times). With this signal no sustained oscillation appeared | The direction of getting louder agrees. Oscillation depends on the signal and wiring and cannot be confirmed here |
| High-frequency gain (unmodulated, varying the base amplitude) | About 85 (calculated value without the load of D1 and Rb) | 45 at 0.5 mV on the base, 57 at 1.3 mV, 75 at 3.9 mV, 81 at 7.1 mV | 85 is the upper limit. The effective value with D1 and C3 in parallel with the load is smaller for weaker signals |

</details>

The amplitudes of Fig. 3 move with the assumed loss of L1 (if the Q of L1 is 50, the 1 kHz at the earphone is about 67 mVpp).
The 0.86 times of the divider, the 6.3 kΩ of L2 and the cutoff of about 7.7 kHz are calculations from the equations. How broadcasts sound is out of scope.

## Sources

Original work.
The capacitance of the crystal earphone, as in 9-2, comes from the specifications of a commercial product ([Kyoritsu Electronics Industry CH905](https://eleshop.jp/shop/g/gE7P361/)) and
an example of measurement ([Characteristics of ceramic earphones](https://www.crystal-set.com/report/s100.htm)).
