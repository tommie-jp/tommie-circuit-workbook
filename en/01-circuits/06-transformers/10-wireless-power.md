---
book: circuits
chapter: 6
id: 6-10
title: Wireless power — an LED through resonant coils
tier: 200
source: 自作
era: 今
ja: ca01e655d706c468faeaacd2e4ccebb7a3e6c64b
---

# 6-10 Wireless power — an LED through resonant coils

Drop-on charging of smartphones (Qi) and electric toothbrushes send power without connecting wires. Inside is a
**transformer without a core**: there is only air between the sending coil (primary) and the receiving coil
(secondary). Unlike the transformer of 6-3, the coupling coefficient k is only about 0.1–0.3, so as it is almost no
voltage appears on the secondary. So **a C is connected to both coils and both resonate at the same frequency**, so
that power passes even with a small coupling.

- **Sender**: series resonance of L1 (air core, 47 µH, µ is micro) and C1 (3.3 nF) (about 404 kHz). At resonance the
  reactances of L1 and C1 cancel, and a large current flows for a small voltage. The voltage across L1 becomes several
  times the supply
- **Receiver**: series resonance of the same L2 and C2. The voltage that appears on L2 (mutual induction, 6-8) is taken
  out through C2, which cancels it at resonance, rectified by D1 and D3, smoothed by CF, and lights the LED
- **Drive**: the square wave of W1 (0/5 V) is given more current by a push-pull of a 2SC1815 and a 2SA1015 (an emitter
  follower of the same form as the class B of 2-10) and fed into the sending resonant circuit. W1 alone can deliver only
  about 10 mA

The closer you bring the coils, the larger k becomes and the brighter the LED. If you move the frequency, the circuit
leaves resonance and the LED goes out. The frequency is 404 kHz, within the range of the breadboard (3 MHz or less).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/circuit/10-wireless-power.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Resonant wireless power (sender left, receiver right)
parts:
  VCC: vcc 4,1 5V
  W1: square 1.5,4 1.5,6 l=$\mathrm{W1}$
  G1: ground 1.5,6
  RB1: resistor 1.5,4 3,4 1k
  Q1: npn 4,3 2SC1815
  Q2: pnp 4,5 2SA1015
  G2: ground 4,6.5
  RS: resistor 4.5,4 6.5,4 22
  C1: capacitor 6.5,4 8,4 3.3n
  L1: inductor 8.5,4.5 8.5,6 47u
  G3: ground 8.5,6.5
  M1: voltmeter 10.3,4.5 10.3,6 l=$\mathrm{CH1}$
  L2: inductor 11.5,4.5 11.5,6 47u
  C2: capacitor 11.5,4 13,4 3.3n
  D1: schottky 13,4 15,4 1N5819
  D3: schottky 13,6 13,4 1N5819
  CF: capacitor 15,4 15,6 1u
  R2: resistor 16.5,4 16.5,5 47
  DL: led 16.5,5 16.5,6 red
  M2: voltmeter 18,4 18,6 l=$\mathrm{CH2}$
  G4: ground 15,6.5
wires:
  - 4,1 -- Q1.C
  - 3,4 -- 3.5,4
  - 3.5,4 |- Q1.B
  - 3.5,4 |- Q2.B
  - Q1.E -- 4,4
  - Q2.E -- 4,4
  - 4,4 -- 4.5,4
  - Q2.C -- 4,6.5
  - 8,4 -- 8.5,4
  - 8.5,4 -- 8.5,4.5
  - 8.5,4 -- 10.3,4
  - 10.3,4 -- 10.3,4.5
  - 8.5,6 -- 8.5,6.5
  - 10.3,6 -- 10.3,6.5
  - 10.3,6.5 -- 8.5,6.5
  - 11.5,4.5 -- 11.5,4
  - 11.5,6 -- 13,6
  - 13,6 -- 15,6
  - 15,6 -- 16.5,6
  - 16.5,6 -- 18,6
  - 15,4 -- 16.5,4
  - 16.5,4 -- 18,4
  - 15,6 -- 15,6.5
style:
  grid: on
```

</details>

- The left of Fig. 1 is the sender and the right the receiver. There is no wire between the two; they are joined only
  by the flux between L1 and L2 (in the figure the GND symbol is shared, but the GND of the receiver is connected only
  so that Scope can measure it)
- Sender: W1 → RB1 (1 kΩ, Ω is ohm) → bases of Q1 and Q2. From the emitters, RS (22 Ω, upper limit of the current) →
  C1 → L1 → GND. CH1 is at the top of L1 (between C1 and L1)
- Receiver: L2 → C2 → D1 → CF, R2 (47 Ω) and the LED. D3 is the path that returns the charge of C2 in the opposite half
  cycle (voltage-doubler rectification). CH2 is at the top of CF (the DC across the LED and R2)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/breadboard/10-wireless-power.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (L1, L2 are off-board air coils)
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
  AD1:
    type: device
    at: bottom
    label: AD3 (W1 and Scope)
    pins: [W1, 1+, 1-, 2+, 2-]
  Q1: transistor h5 h6 h7 2SC1815
  Q2: transistor h9 h10 h11 2SA1015
  RB1: resistor i3 i7 1k cap=below:-3,2
  RS: resistor i9 i13 22 cap=below:4,2
  C1: capacitor h13 h16 3.3n
  L1: inductor g16 g20 47u
  L2: inductor b18 b22 47u
  C2: capacitor c22 c25 3.3n
  D3: schottky -t25 a25 1N5819
  D1: schottky d25 d28 1N5819
  CF: capacitor a28 -t28 1u
  R2: resistor b28 b30 47
  DL: led d30(A) d29(K) red i=6.2mA vf=1.8V
wires:
  - AD.V+ -- +t3 red
  - AD.GND -- -t4 black
  - +t1 -- +b1 red
  - -t2 -- -b2 black
  - j6 -- +b6 red
  - j10 -- -b10 black
  - f7 -- f11 orange
  - g5 -- g9 blue
  - j20 -- -b20 black
  - a18 -- -t18 black
  - a29 -- -t29 black
  - e28 -- f28 white
  - AD1.W1 -- j3 yellow
  - AD1.1+ -- j16 orange
  - AD1.1- -- -b17 black
  - AD1.2+ -- j28 green
  - AD1.2- -- -b27 black
```

</details>

Fig. 2 places the sender in the lower block and the receiver at the upper right. **L1 and L2 are air-core coils off the
breadboard**, and L1 and L2 in the figure show where the ends of their wire are inserted.

- Coils: wind 30 turns of 0.4 mm enameled wire without gaps on a 40 mm diameter tube (a D-size battery, a plastic bottle
  cap and so on), slide it off and hold it with tape. L is about 47 µH as a rough guide (Wheeler's formula). Make two of
  the same and place them face to face
- The power comes from Supplies of the AD3 (V+ set to 5 V). It goes to the upper rails, and the wires in columns 1 and 2
  carry it on to the lower rails as well. The supply current is about 23 mA (within the range of V+)
- **With the flat face toward you, both the 2SC1815 and the 2SA1015 have the pins E, C, B from the left**. C of Q1
  (columns 5–7) goes to the lower + rail, and C of Q2 (columns 9–11) to the lower − rail. The bases (columns 7 and 11)
  are joined by the orange wire and the emitters (columns 5 and 9) by the blue wire
- W1 (yellow) goes to `j3`, and RB1 (`i3`–`i7`) takes it to the bases. Then RS (`i9`–`i13`), C1 (`h13`–`h16`) and L1
  (`g16`–`g20`, from column 20 to the − rail) in that order
- Receiver: L2 (`b18`–`b22`, column 18 is GND), C2 (`c22`–`c25`), D3 (from the − rail to column 25, cathode in column
  25), D1 (`d25`–`d28`), CF (from column 28 to the − rail), R2 (`b28`–`b30`), and the LED (anode in column 30, cathode in
  column 29 to the − rail)
- 1+ of Scope (orange) goes to the top of L1 (`j16`), 2+ (green) to the top of CF (`j28`, where the white wire brings
  column 28 down). 1− and 2− go to the lower − rail
- **Breadboard limits**: the voltage at the top of L1 is about 11 V<sub>p</sub> (resonance raises it above 5 V), below
  the peak limit of 20 V. The peak current is about 70 mA, below the 150 mA of the 2SC1815

## Instrument settings

The oscilloscope is Scope of the AD3. This exercise looks at the size of the 404 kHz resonant sine wave and the DC of
the receiver, which is lower than 10 MHz.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Square, 404 kHz (tune to where the voltage of L1 is largest), 0–5 V (amplitude 2.5 V, offset 2.5 V) |
| Scope CH1 (top of L1, column 16) | DC, 5 V/div |
| Scope CH2 (top of CF, column 28) | DC, 1 V/div, 0 V at 1 division from the bottom |
| Time | 1 µs/div (about 4 periods in 10 µs) |
| Trigger | CH1, rising, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/scope/10-wireless-power.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 L1 top (CH1) 22 Vpp, receiver DC (CH2) 2.0 V
time: 1us/div
trigger: ch1 rising 0V
ch1: {wave: sine 404kHz 21.8Vpp, range: 5V/div}
ch2: {wave: dc 2.02V, range: 1V/div, position: -3div}
cursors: [619ns, 3.094us]
measure: [vpp, freq, avg]
```

</details>

Fig. 3 is an expected waveform drawn from the LTspice values (coupling coefficient k = 0.2). It is not a measurement.
CH1 is a sine wave even though it is driven by a square wave (the resonance passes only the fundamental). The cursor
spacing of 2.475 µs is one period. The 2.0 V on CH2 is the voltage across the LED (about 1.8 V) and R2, and about 2 mA
flows in the LED.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| L1, L2 | Air-core coil (hand-wound) | 30 turns of 0.4 mm enameled wire at 40 mm diameter. About 47 µH (rough guide; ±20 % depending on the winding) |
| C1, C2 | Ceramic capacitor (C0G / CH) or film | 3.3 nF (332) |
| Q1 | NPN transistor | 2SC1815 |
| Q2 | PNP transistor | 2SA1015 |
| RB1 | Resistor | 1 kΩ |
| RS | Resistor (upper limit of the sending current) | 22 Ω |
| D1, D3 | Schottky diode | 1N5819 |
| CF | Ceramic capacitor | 1 µF |
| R2 | Resistor | 47 Ω |
| DL | LED (red, 5 mm) | — |
| — | Power supply | 5 V (V+ of Supplies on the AD3) |
| — | Signal source and instruments | Wavegen W1 and Scope 1+/2+ of the AD3 |

## Values to check

The resonant frequency is f = 1 / (2π√(47 µH × 3.3 nF)) ≈ 404 kHz (π is pi). The L of a hand-wound coil varies, so
move the frequency of W1 over 350–450 kHz and tune to where CH1 is largest. C2 of the receiver has the same value, so if
the two coils are the same, the receiver resonates at the same frequency.

| Coupling coefficient k (larger the closer the coils) | LED current (LTspice) | Receiver DC (CH2) | Top of L1 (CH1) |
| --- | --- | --- | --- |
| 0.05 | 0 (not lit) | 0.5 V | 22.9 Vpp |
| 0.1 | 0 (not lit) | 1.3 V | 22.9 Vpp |
| 0.2 | 2.2 mA (lit) | 2.0 V | 21.8 Vpp |
| 0.3 | 6.2 mA (bright) | 2.3 V | 18.0 Vpp |

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Voltage at the top of L1 (CH1, receiver moved away) | about 23 Vpp | Resonance raises it to more than 4 times the supply (5 V) |
| CH1 with the receiver brought close | smaller (18 Vpp at k = 0.3) | The receiver takes power, so the sending resonance weakens (the receiver looks like a load to the sender) |
| How close before the LED starts to light | k ≈ 0.15–0.2 (rough guide) | Where the receiver DC exceeds the LED voltage (about 1.8 V) |
| W1 moved to 300 kHz | CH1 smaller, LED goes out | Power passes only at resonance |
| Supply current | about 23 mA (115 mW) | 4 mW to the LED at k = 0.2. The efficiency is a few % |

k can be measured by the method of 6-8: take C2 of the receiver off and look at the voltage V2 across L2; its ratio to
the voltage V1 across L1, V2 / V1, is nearly k (for identical coils). The relation between k and distance is set by the
size of the coils. With 40 mm diameter coils, k falls below 0.1 once the faces are about half the diameter (2 cm)
apart (rough guide).

## Verification with LTspice

`sim/10-wireless-power.cir` runs a 2 ms transient analysis with the coupling coefficient k set to 0.05, 0.1, 0.2 and 0.3
(in place of distance), and reads the last 0.5 ms. The L and AC resistance (1 Ω) of the coils, the transistor models
(the 2SC1815 of 3-1 and its PNP version) and the LED model are all assumed, not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Match |
| --- | --- | --- | --- |
| LED current (k = 0.2 / 0.3) | about 2.2 / 6.2 mA | 2.21 / 6.25 mA | The values in the text are the LTspice readings |
| Receiver DC (k = 0.05 / 0.1 / 0.2 / 0.3) | 0.5 / 1.3 / 2.0 / 2.3 V | 0.50 / 1.33 / 2.02 / 2.28 V | Agrees |
| Top of L1 (k = 0.05 / 0.3) | about 23 / 18 Vpp | 22.9 / 18.0 Vpp | Agrees |
| Peak sending current (k = 0.05) | about 70 mA | 71 mA | Agrees |
| Supply current (k = 0.2) | about 23 mA | 21.5 mA | Close (23.0 mA at k = 0.05) |
| LED power (k = 0.2) | about 4 mW | 4.2 mW | Agrees |

</details>

The relation between distance and k is not in the model (k was swept directly). The rough guide of k against distance
at 40 mm diameter has not been checked.

## Sources

Original work.

See also: [Wireless power transfer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ワイヤレス給電), [Inductive charging (Wikipedia)](https://en.wikipedia.org/wiki/Inductive_charging)
