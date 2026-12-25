---
book: circuits
chapter: 6
id: 6-6
title: Flyback converter (small)
tier: 200
source: 自作
era: 今
ja: 893b0a25323f9342631022b2bf6dfb86147dc62e
---

# 6-6 Flyback converter (small)

In 6-2 you saw a high voltage (back EMF) appear the instant the current of a coil is cut. A flyback converter is a circuit
that **takes that back EMF out of a secondary winding to make a voltage different from the power supply**. Most smartphone
chargers (AC adapters) contain this form, and the primary and the secondary are insulated from each other.

- **While on (MOSFET conducting)**: 5 V is applied across the primary winding, the current rises in a straight line, and
  magnetic energy is stored in the core. A voltage also appears on the secondary, but in the opposite direction, so D2 is
  off and no current flows in the secondary
- **While off (MOSFET cut off)**: when the primary current stops, the only way out for the energy in the core is the
  secondary. The secondary voltage reverses, D2 conducts, and current flows into CO and the load RL
- The winding direction of the secondary matters. **Connect the start of the secondary (B1) to GND**. Reversed, it becomes
  a different circuit (a forward converter) in which current flows while on, and the numbers of this exercise do not apply

The energy stored in one on period is ½ × L1 × I<sub>pk</sub>², with I<sub>pk</sub> = 5 V × t<sub>on</sub> / L1. When it
is used up every time (the current returns to 0), the output power is ½ × L1 × I<sub>pk</sub>² × f, and the voltage across
the load RL is set at roughly √(power × RL).
Changing the duty (the fraction of on time) of signal generator W1 changes the output voltage.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/circuit/06-flyback.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Flyback converter (T1 secondary start B1 to GND)
parts:
  VCC: vcc 5,1 5V
  T1: transformer 7,3 20t-40t
  M1: nmos 5,6 2N7000
  G1: ground 5,7.5
  RG: resistor 2.5,6 3.5,6 100
  RGS: resistor 4,6.5 4,8 10k
  G2: ground 4,8
  W1: square 1.5,6 1.5,8 l=$\mathrm{W1}$
  G3: ground 1.5,8
  DC: diode 5,4.5 3.5,4.5 1N4148
  CC: capacitor 3.5,4.5 3.5,2.5 10n
  RC: resistor 2.5,4.5 2.5,2.5 10k
  D2: schottky 9.5,2 11,2 1N5819
  G4: ground 8.5,4.5
  CO: ecap 11,2 11,4 10u
  G5: ground 11,4
  RL: resistor 13,2 13,4 1.2k
  G6: ground 13,4
  M1V: voltmeter 6.5,6 6.5,8 l=$\mathrm{CH1}$
  G7: ground 6.5,8
  M2V: voltmeter 14.5,2 14.5,4 l=$\mathrm{CH2}$
  G8: ground 14.5,4
wires:
  - 5,1 -- 5,2
  - 5,2 -| T1.A1
  - T1.A2 -| 5,4.5
  - 5,4.5 -- M1.D
  - M1.S -- 5,7.5
  - 3.5,6 -- 4,6
  - 4,6 -- M1.G
  - 4,6 -- 4,6.5
  - 1.5,6 -- 2.5,6
  - 3.5,2.5 -- 3.5,1
  - 3.5,1 -- 5,1
  - 2.5,2.5 -- 3.5,2.5
  - 2.5,4.5 -- 3.5,4.5
  - T1.B1 -| 8.5,4.5
  - T1.B2 -| 9.5,2
  - 11,2 -- 13,2
  - 13,2 -- 14.5,2
  - 5,4.5 -- 6,4.5
  - 6,4.5 -- 6,6
  - 6,6 -- 6.5,6
style:
  grid: on
```

</details>

- T1 in Fig. 1 is a hand-wound transformer with 20 turns primary and 40 turns secondary on an FT37-43 (a ferrite toroidal
  core). The starts of the windings are A1 and B1, wound in the same direction (the polarity dots of 6-8)
- M1 (2N7000) switches the lower end of the primary winding. The gate is driven from W1 (0/5 V, 50 kHz) through RG
  (100 Ω), and RGS (10 kΩ) keeps it off when W1 is removed
- DC, CC and RC form a clamp that holds down the drain, which jumps up with the energy of the imperfect coupling between
  primary and secondary (the leakage). RC returns the energy of CC to the power supply
- The secondary is rectified by D2 (Schottky 1N5819), smoothed by CO (10 µF) and goes to RL (1.2 kΩ). CH1 is the drain
  and CH2 the output
- The wire from the start B1 of the secondary of T1 crosses the wire from B2, but there is no dot at the crossing and they
  are not connected

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/breadboard/06-flyback.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (T1 is a hand-wound toroid)
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 (Supplies 5V and Scope)
    pins: [V+, GND, 1+, 1-, 2+, 2-]
  AD1:
    type: device
    at: bottom
    label: AD3 (W1)
    pins: [W1]
  T1: transformer/toroid b6(A1) b9(A2) b18(B1) b21(B2) FT37-43 20t:40t
  M1: transistor h7 h8 h9 2N7000
  RG: resistor g4 g8 100
  RGS: resistor j8 -b8 10k cap=right:0,0.5
  DC: diode i9 i13 1N4148 cap=above
  CC: capacitor g13 g16 10n cap=above
  RC: resistor h13 h16 10k
  D2: schottky c21 c25 1N5819
  CO: capacitor/electrolytic d25(+) d28(-) 10uF v=25V
  RL: resistor b25 b29 1.2k
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t3 -- -b3 black
  - +t6 -- a6 red
  - e9 -- f9 white
  - j7 -- -b7 black
  - +t30 -- +b30 red
  - j16 -- +b16 red
  - -t18 -- a18 black
  - a28 -- -t28 black
  - a29 -- -t29 black
  - AD.1+ -- a9 orange
  - AD.1- -- -t10 black
  - AD.2+ -- a25 green
  - AD.2- -- -t26 black
  - AD1.W1 -- j4 yellow
```

</details>

Fig. 2 puts T1 and the secondary circuit in the upper block, and M1 with the gate and the clamp in the lower block.

- The power is Supplies of the AD3 (V+ at 5 V). It goes into the top + rail and − rail, and wires in columns 3 and 30
  pass it to the bottom rails too.
  The supply current is about 13 mA (66 mW, the LTspice value), within the range of Supplies
- Insert the four pins of T1 (the ends of the hand-wound wire) into `b6` (A1), `b9` (A2), `b18` (B1) and `b21` (B2). A1
  goes to the + rail and B1 to the − rail
- **With the flat face of the 2N7000 toward you, the pins are S, G, D from the left** (`h7`, `h8`, `h9`. Sources disagree
  about the pin order of the 2N7000, so check the real part with a multimeter).
  D (column 9) goes by the white wire to column 9 above (A2). S goes to the bottom − rail. RGS runs vertically from G to the
  − rail
- W1 (yellow) is inserted into `j4`, and goes to the gate through RG (`g4`–`g8`)
- Clamp: DC (`i9`–`i13`, cathode in column 13), CC (`g13`–`g16`) and RC (`h13`–`h16`). From column 16 to the bottom + rail
- Secondary: D2 (`c21`–`c25`, cathode in column 25), CO (+ in column 25, − in column 28 to the − rail) and RL
  (`b25`–`b29`, column 29 to the − rail)
- 1+ (orange) of Scope goes to the drain (`a9`), and 2+ (green) to the output (`a25`). 1− and 2− go to the top − rail
- **Range of the breadboard**: the drain peak is about 16 V (with the clamp, duty 20 %), at most 20 V<sub>p</sub>. The peak of the
  primary current is about 0.15 A, at most 0.3 A per hole.
  **Do not raise the duty above 30 %** (the drain exceeds 19 V and comes to the edge of the 20 V range). Do not remove the
  clamp

## Instrument settings

The oscilloscope is Scope of the AD3, because this exercise looks at the 50 kHz switching waveform and the DC of the
output, slower than 10 MHz.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Pulse (Square), 50 kHz, 0–5 V (amplitude 2.5 V, offset 2.5 V), duty 20 % |
| Scope CH1 (drain, column 9) | DC, 2 V/div, 0 V one division from the bottom |
| Scope CH2 (output, column 25) | DC, 2 V/div, 0 V one division from the bottom |
| Time | 5 µs/div (2.5 periods in 50 µs) |
| Trigger | CH1, falling, 2.5 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/scope/06-flyback.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Drain (CH1) 9 V after 4 µs on, output (CH2) 7.8 V
time: 5us/div
trigger: ch1 falling 2.5V
ch1: {wave: "= 5V - 5V * step(sin(2 * pi * 50kHz * (t + 3us)) - 0.809) + 4.1V * step(sin(2 * pi * 50kHz * (t - 1.5us)) - 0.7071)", range: 2V/div, position: -3div}
ch2: {wave: dc 7.76V, range: 2V/div, position: -3div}
cursors: [0.5us, 4.5us]
measure: [vmax, vmin, avg]
```

</details>

Fig. 3 is an expected waveform drawn from the LTspice values, not a measurement. The drain is near 0 V during the 4 µs on
time (0–4 µs; the cursor spacing of 4 µs is its length). When it turns off, half the secondary voltage
(output 7.8 V + 0.35 V of D2, divided by 2, = 4.1 V) is added to the 5 V supply, giving about 9.1 V. When the secondary
current reaches 0 (the energy is used up), it returns to 5 V.
In reality a thin spike of about 16 V rises at the moment of turn-off from the leakage energy, and the voltage rings
(ringing) where it returns to 5 V, but these are not drawn here.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| T1 | Homemade transformer (hand-wound on an FT37-43) | 20 turns primary (about 140 µH), 40 turns secondary (about 560 µH). Enameled wire of about 0.4 mm. Match the winding starts |
| M1 | N-channel MOSFET | 2N7000 |
| RG | Resistor | 100 Ω |
| RGS | Resistor | 10 kΩ |
| DC | Small-signal diode | 1N4148 |
| CC | Ceramic capacitor | 10 nF (103) |
| RC | Resistor | 10 kΩ |
| D2 | Schottky diode | 1N5819 |
| CO | Electrolytic capacitor | 10 µF, 25 V |
| RL | Resistor (load) | 1.2 kΩ (1/4 W, dissipates 50 mW) |
| — | Power supply | 5 V (V+ of Supplies on the AD3) |
| — | Signal source and instruments | Wavegen W1 of the AD3 (gate), Scope 1+/2+ |

The values of L are rough guides from the A<sub>L</sub> of the FT37-43 (350 nH/turn², tolerance ±25 %).

## Values to check

Peak primary current I<sub>pk</sub> = 5 V × 4 µs / 140 µH ≈ 0.143 A, energy stored each time
½ × 140 µH × 0.143² ≈ 1.43 µJ, 71 mW at 50 kHz.
Without losses the output would be √(71 mW × 1.2 kΩ) ≈ 9.3 V. In reality the losses of the windings, the MOSFET, D2 and
the clamp bring it to 7–8 V.

| Measure | Expected value (LTspice) | What it shows |
| --- | --- | --- |
| Output voltage (CH2, duty 20 %) | about 7.8 V | Lower than the lossless 9.3 V. Efficiency about 76 % |
| At duty 10 % / 30 % | about 4.0 V / about 11.5 V | Changes almost in proportion to the duty (the current peak is proportional to the on time) |
| Flat part of the drain while off (CH1) | about 9.1 V | 5 V + (output + D2) ÷ turns ratio 2 |
| Drain spike (CH1, thin spike) | about 16 V (19 V at 30 %) | The leakage energy. The clamp holds it down |
| Peak primary current | about 0.15 A | 5 V × t<sub>on</sub> / L1 |
| Supply current (V+ of Supplies) | about 13 mA | Input 66 mW, output 50 mW |
| Output ripple (CH2 on AC) | about 18 mVpp | CO and RL |

If you remove RL (no load), the stored energy has nowhere to go and the output keeps rising. **Never run a flyback with no
load** (it exceeds the voltage ratings of CO and D2).
A real power supply measures the output voltage and lowers the duty automatically (feedback). In this exercise the manual
duty of W1 takes its place.

## Verification with LTspice

`sim/06-flyback.cir` runs Fig. 1 in a 20 ms transient analysis, and the output, drain and currents were read in the last
2 ms. The duty was swept over 10, 20 and 30 %.
L of T1 comes from A<sub>L</sub>, the coupling coefficient of 0.95 and the winding resistances are assumed, and the
2N7000 is the same substitute model as in 2-17. Not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Output (duty 20 %) | about 7.8 V (lossless calculation 9.3 V) | 7.76 V | Agrees (the difference from the calculation is the loss) |
| Output (10 % / 30 %) | about 4.0 / 11.5 V | 4.00 / 11.50 V | Agrees |
| Peak primary current (20 %) | about 0.143 A (calculated) | 0.145 A | Agrees |
| Drain spike (20 % / 30 %) | about 16 V / 19 V | 15.6 V / 19.2 V | Agrees |
| Supply current (20 %) | about 13 mA | 13.3 mA | Agrees |
| Efficiency (20 %) | about 76 % | 75.7 % | The value in the text is the LTspice reading |
| Output ripple (20 %) | about 18 mVpp | 17.6 mVpp | Agrees |

</details>

In a model with the secondary wound the other way (B2 to GND), the output was still 7.6 V, but the efficiency fell to 37 %
and the drain rose to 22 V (the same deck with only the direction of L2 changed).
If you mix up the winding starts, there is still an output, but it is a different circuit.

## Sources

Original work.

See also: [Flyback converter (Wikipedia)](https://en.wikipedia.org/wiki/Flyback_converter), [2N7000 datasheet (Vishay 70226)](https://www.vishay.com/docs/70226/70226.pdf), [1N5817–1N5819 datasheet (Vishay 88525)](https://www.vishay.com/docs/88525/1n5817.pdf)
