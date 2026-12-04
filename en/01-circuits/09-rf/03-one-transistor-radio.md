---
book: circuits
chapter: 9
id: 9-3
title: One-Transistor Radio — RF Amplification and Diode Detection
tier: 50
source: 自作
board: BB
era: 古
ja: 0a23b443f4eabe5b35f5bb67beea5651b2280856
---

# 9-3 One-Transistor Radio — RF Amplification and Diode Detection

Keep the tuning tank of the germanium radio (9-2) as it is, and **amplify the high frequency with one transistor
before detection**. The diode D1 does the detection, and a DC bias current is passed through D1 in advance.
With these two changes, even weak waves give a louder sound. In exchange for needing a battery, you can hear stations even with a short antenna.

## Schematic

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 One-transistor radio
parts:
  ANT: antenna 1,5
  L1: inductor 2,5 2,7 250u
  GL: ground 2,7
  VC1: capacitor-var 4,5 4,7 l=$\mathrm{VC}_1$
  GVC: ground 4,7
  C1: capacitor 6,5 7,5 22p
  Q1: npn 10,5
  VCC: vcc 10,1 5V
  Rc: resistor 10,3 10,1 1.5k
  Rb: resistor 8,3 10,3 220k
  GE: ground 10,6
  D1: diode 11,3 13,3 1N60
  C3: capacitor 14,3 14,5 0.001u
  GC3: ground 14,5
  R3: resistor 16,3 16,5 100k
  GR3: ground 16,5
  EAR: earphone 19,3 19,5 l=$\mathrm{EAR}$
  GEAR: ground 19,5
wires:
  - 1,5 -- 6,5
  - 7,5 -- 8,5
  - 8,5 -- Q1.B
  - 8,3 -- 8,5
  - 10,3 -- Q1.C
  - Q1.E -- 10,6
  - 10,3 -- 11,3
  - 13,3 -- 17,3
  - 17,3 -- 19,3
```

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/03-one-transistor-radio.svg)

- **Tank → C1 → base**: The waves selected by the parallel tank of L1 and VC1 are passed to the base of Q1
  through the small coupling capacitor C1 (22 pF).
- **Collector feedback bias**: Rb (220 kΩ) returns from the collector to the base. The operating point stays stable
  even when h<sub>FE</sub> varies from 100 to 300 (the same idea as in 2-8).
- **Detection**: D1 is connected directly to the collector of Q1. Current always flows along the path Rc → collector → D1 → R3 → GND,
  so the diode sits at the turn-on knee of germanium
  and detection begins even with weak waves.
- C3 drops the remaining high frequency to GND, and R3 is the load of the detector and also provides the DC path for the bias current of D1.
  EAR (crystal earphone, capacitance about 15 nF, does not pass DC; see 9-2) is connected in parallel with R3.
- **Why C1 is small (Q of the tuned circuit)**: The input resistance at the base of Q1 is only about 1.6 kΩ
  (r<sub>π</sub> = h<sub>FE</sub> / g<sub>m</sub> ≈ 3 kΩ in parallel with 220 kΩ / 61 ≈ 3.6 kΩ, which is Rb made smaller by the gain).
  That is about the same as the reactance of L1 at 1 MHz (2π (pi) × 1 MHz × 250 µH ≈ 1.57 kΩ), so
  connecting it directly through a large C1 (such as 0.01 µF) pulls the Q of the tuned circuit down to about 1 and stations cannot be separated.
- The reactance of C1 = 22 pF is about 7.2 kΩ at 1 MHz. The base side is the input resistance in parallel with the input capacitance (about 200 pF in the substitute model),
  about 0.7 kΩ, so the base receives **about 1/11** of the voltage of the tuned circuit. In return, the base side seen from the tuned circuit
  is a light load, about 190 kΩ in parallel. Taking the loss of L1 as 158 kΩ in parallel (an assumed unloaded Q of 100, the same as Fig. 4 of 9-2), the total is about 86 kΩ, and
  **the loaded Q is 86 kΩ / 1.57 kΩ ≈ 55** (bandwidth about 18 kHz). With an L1 Q of 50 it is about 36. The load of the antenna wire lowers it further (as in 9-2).
- The voltage of the tuned circuit grows with Q, so for the same antenna current the amplitude at the collector is about 4 times that with C1 = 0.01 µF (LTspice).
- C1 adds about 20 pF of fixed capacitance to the tuned circuit. With VC1 = 20–260 pF the tuning range is about 1.59 MHz to 600 kHz.

**Calculated operating point** (assuming V<sub>CC</sub> = 5 V, h<sub>FE</sub> = 200, V<sub>BE</sub> = 0.6 V):

- I<sub>C</sub> = (V<sub>CC</sub> − V<sub>BE</sub>) / (R<sub>b</sub>/h<sub>FE</sub> + R<sub>c</sub>)
  = (5 V − 0.6 V) / (220 kΩ/200 + 1.5 kΩ) = 4.4 V / 2.6 kΩ ≈ 1.7 mA
- V<sub>C</sub> = V<sub>CC</sub> − I<sub>C</sub> × R<sub>c</sub> = 5 V − 1.7 mA × 1.5 kΩ ≈ 2.5 V.
  This is about half the supply, so the signal can swing both up and down.
- Voltage gain = g<sub>m</sub> × R<sub>c</sub>. g<sub>m</sub> = I<sub>C</sub> / 26 mV (seen in 2-3), so
  1.7 mA / 26 mV × 1.5 kΩ ≈ 98 times (20 log 98 ≈ 40 dB)

## Wiring diagram

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building it on the breadboard
board: half
parts:
  ANT:
    type: device
    at: top
    label: Antenna
    pins: ["1"]
  VC1:
    type: device
    at: top
    label: Polyvaricon 260pF
    pins: [A, E]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [W1, V+, 1-, 2-, GND, 2+, 1+]
  EAR:
    type: device
    at: bottom
    label: Crystal earphone
    pins: [A, B]
  L1: inductor/axial b12 b16 250u
  C1: capacitor/ceramic d12 d18 22p
  RS: resistor e12 i12 100k cap=left
  Rb: resistor b18 b22 220k
  Rc: resistor c22 c26 1.5k
  Q1: transistor h18(B) h19(C) h20(E) 2SC1815
  D1: diode e22(A) f22(K) 1N60 cap=left
  C3: capacitor/ceramic f24 f28 0.001u
  R3: resistor i24 i28 100k
wires:
  - ANT.1 -- c12 yellow
  - VC1.A -- a12 yellow
  - VC1.E -- -t14 black
  - AD.W1 -- j12 orange
  - AD.2+ -- j19 blue
  - AD.1+ -- j22 blue
  - AD.V+ -- +b14 red
  - AD.1- -- -b15 black
  - AD.2- -- -b16 black
  - AD.GND -- -b18 black
  - +t30 -- +b30 red
  - a16 -- -t16 black
  - e18 -- f18 orange
  - f19 -- e19 blue
  - a19 -- a22 blue
  - +t26 -- a26 red
  - j20 -- -b20 black
  - g22 -- g24 green
  - j28 -- -b28 black
  - EAR.A -- j24 green
  - EAR.B -- -b29 black
  - -t30 -- -b30 black
```

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/03-one-transistor-radio.svg)

- **Place the AD3 at the bottom** (columns 22 and 19, which you measure, are in the lower block).
  Put V+ (5 V of Supplies) in the bottom red rail (column 14) and GND in the bottom blue rail (column 18).
  At column 30 the top and bottom + rails are joined, and so are the − rails.
- In the front stage, column 12 collects the antenna, VC1, L1 and C1. The right pin of L1 (column 16) goes to the top − rail.
- Q1 goes in row h of the lower block, in three adjacent columns (column 18 B, column 19 C, column 20 E).
  Seen with its flat face toward you, the 2SC1815 has E, C, B from the left, so
  with the flat face toward the upper block it reads B, C, E from the left. The emitter (column 20) goes to the bottom − rail.
- The base (column 18) comes out to column 18 of the upper block with a short e–f wire, and the left pins of C1 and Rb go there.
  The collector (column 19) also comes out to column 19 of the upper block with an e–f wire, and goes to column 22 with a blue wire in row a.
  Column 22 collects the right pin of Rb, Rc and D1. Because B and C are adjacent, Rb is not run across directly; column 22 is used instead.
- The right pin of Rc (column 26) goes to the top + rail. D1 crosses the gap at column 22, with the anode on top (collector) and
  the cathode below (detector output). Column 22 of the lower block is carried to column 24 by a short green wire in row g, and column 24 takes the left pins of C3 (row f) and R3 (row i) and terminal A of EAR (`j24`).
  The right pins of C3 and R3 (column 28) go from `j28` to the bottom − rail, and terminal B of EAR also goes to the bottom − rail.
- W1 of the AD3 goes through RS (100 kΩ) to column 12 of the tuned circuit. This is for testing in place of broadcast waves,
  and you disconnect the ANT wire when you use it. RS is large so that the output resistance of W1 (nearly 0 Ω) does not pull down the Q of the tuned circuit.
  RS is inserted vertically across the gap (`e12` and `i12`), and W1 goes into column 12 of the lower half (`j12`). 1+ is the detector output (lower column 22, `j22`), 2+ is the collector of Q1 (lower column 19, `j19`), and 1−, 2− and GND go to the bottom − rail (columns 15, 16 and 18).
- Put only one pin or wire in each hole.

## Instrument settings

The instrument is the Analog Discovery 3,
and the 1 MHz carrier is within the range of Scope (10 MHz or less). The supply current is about I<sub>C</sub> ≈ 1.7 mA, within the about 50 mA of one supply channel,
and within the 200 mA per hole of the breadboard. Turn VC1 to where the band of CH2 (collector) is widest
(about 81 pF by calculation. With the about 20 pF from C1, f<sub>0</sub> ≈ 1.00 MHz. On the real board the wiring capacitance means a slightly smaller setting).

| Item | Value |
| --- | --- |
| Supplies | V+ = 5 V, output ON |
| Wavegen W1 | Carrier Sine 1 MHz, amplitude 200 mV<sub>p</sub>, Modulation: AM, modulating wave Sine 1 kHz, modulation depth 50 % |
| Scope CH1 (1+ = detector output) | Coupling DC, 200 mV/div, Offset −2.4 V (puts the 2.8 V level 2 divisions above the center of the screen) |
| Scope CH2 (2+ = collector) | Coupling DC, 500 mV/div, Offset −3.5 V (puts the 2.5 V level 2 divisions below the center of the screen) |
| Scope time base and trigger | 200 µs/div, rising edge of CH1 |

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 AM test, collector CH2 amplified, detector CH1
time: 200us/div
trigger: ch1 rising 2.80V
ch1: {wave: = 2.80V + 0.243V * sin(2 * pi * 1kHz * t), range: 200mV/div, position: -12div}
ch2: {wave: = 2.46V + 0.55V * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 1MHz * t), range: 500mV/div, position: -7div}
measure: [vpp, avg, freq]
cursors: [250us, 750us]
```

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/03-one-transistor-radio.svg)

- Fig. 3 is a screen based on an LTspice calculation (the assumptions are in "Verification with LTspice" below). It is not a measurement.
  CH1 is shifted up and CH2 down so that the 2 traces do not overlap, and their scales differ (see the table).
- CH2 (collector) shows a DC level of about 2.46 V with the 1 MHz carrier on top. The amplitude swells and shrinks at 1 kHz, with a maximum of about 0.83 V<sub>p</sub>.
  At that moment the tuned circuit has about 0.14 V<sub>p</sub> and the base about 1/11 of that, about 13 mV<sub>p</sub>, so the effective gain from base to collector is about 66 times.
  It is smaller than the 98 times above because the load of D1, C3, R3 and the earphone is added to Rc.
- CH1 averages about 2.8 V, and the 1 kHz swing is about 0.49 Vpp (2.55–3.04 V). D1 picks up the peaks at the collector, and C3, R3 and the earphone smooth the output.
- **Checking the tuning**: Turn off the Modulation of W1 and move the frequency up and down. The amplitude of CH2 falls to 0.71 times its peak at
  about 985 kHz and about 1019 kHz (width about 34 kHz, Q ≈ 29). In the test RS (100 kΩ) is also a load, so the peak is broader than in reception (Q ≈ 55).

### Looking at the tuned circuit alone with the VNA (supplement)

The tuned circuit of L1 and VC1 is the same as in 9-2.
Even without broadcast waves or the signal of W1, you can measure f<sub>0</sub> and the sharpness of the dip as a dip in S21 by removing only the parallel L1 and VC1 from the circuit
and inserting them in series between CH0 and CH1 of the LiteVNA64. How to connect, the screen you should see (figure) and how to read it are
the same as in "Looking at the tuned circuit alone with the VNA" in 01-circuits/09-rf/02-crystal-radio.md (9-2). The dip moves when you turn VC1.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| L1 | Inductor (axial) | 250 µH |
| VC1 | Polyvaricon | 20–260 pF |
| C1 | Ceramic capacitor | 22 pF |
| Rb | Resistor | 220 kΩ |
| Rc | Resistor | 1.5 kΩ |
| Q1 | NPN transistor | 2SC1815 |
| D1 | Germanium diode | 1N60 |
| C3 | Ceramic capacitor | 1 nF |
| R3 | Resistor | 100 kΩ |
| EAR | Crystal earphone | Capacitance about 15 nF |
| RS | Resistor (for testing; feeds W1 into the tuned circuit) | 100 kΩ |
| — | Power supply, test signal source and oscilloscope | Analog Discovery 3 (V+ = 5 V, W1, Scope 1 and 2) |

## Values to check

Calculated values.

| Where to measure | Expected value |
| --- | --- |
| Collector voltage of Q1 (multimeter DC voltage, referenced to GND) | About 2.5 V (half the supply) |
| Collector current of Q1 (measure the voltage across Rc with the multimeter and divide by 1.5 kΩ) | About 1.7 mA (about 2.5 V across Rc) |
| Voltage gain from base to collector (g<sub>m</sub>·R<sub>c</sub>) | About 98 times (40 dB). This is an upper limit that does not count the load. With D1 and C3 counted as the load, the effective gain in LTspice is 39–68 times (smaller for weaker signals) |
| Tuning width (modulation off, the 2 points where CH2 is 0.71 times the peak) | About 985 kHz and about 1019 kHz, width about 34 kHz (Q ≈ 29, assuming an unloaded Q of 100 for L1) |
| Loaded Q in reception (RS removed) | About 55 (bandwidth about 18 kHz). The load of the antenna wire is not counted |

- Weaker stations can be heard than with the tank-only germanium radio (9-2).
  Because the high frequency is amplified before detection, it is easier to build the amplitude that detection needs.
- If you move the collector-side pin of Rb to +5 V, it becomes a fixed bias. The base current is set to
  (5 V − 0.6 V) ÷ 220 kΩ ≈ 20 µA, and I<sub>C</sub> = h<sub>FE</sub> × 20 µA follows the spread of h<sub>FE</sub> directly.
  With h<sub>FE</sub> 100 it is 2 mA and V<sub>C</sub> ≈ 2 V. With h<sub>FE</sub> 200 it should be 4 mA, but Rc cannot drop 6 V,
  so Q1 saturates and V<sub>C</sub> sticks near 0 V. This lets you confirm the effect of collector feedback.

## Verification with LTspice

**Comparison with LTspice**: `sim/03-one-transistor-radio.cir` ran the whole circuit of Fig. 1 (the AM signal through RS 100 kΩ, VC1 81 pF, EAR 15 nF)
as a transient analysis, and the last 4 ms were read. The tuning width comes from the AC analysis in `sim/03-one-transistor-radio-ac.cir`.
The loss of L1 is 158 kΩ in parallel (unloaded Q = 100), Q1 is a substitute model for the 2SC1815 (the same as in `sim/agc.cir`, with only BF set to 200), and
the 1N60 has IS = 0.2 µA and RS = 25 Ω. All of these are assumptions made from typical values, not measured values.

| Item | Value in the text | LTspice (BF = 200) | Verdict |
| --- | --- | --- | --- |
| Collector DC and current | About 2.5 V, about 1.7 mA | 2.46 V, 1.69 mA | Agrees |
| Amplitude of the tuned circuit and the base (maximum) | About 0.14 V<sub>p</sub>, about 13 mV<sub>p</sub> | 0.141 V<sub>p</sub>, 12.6 mV<sub>p</sub> | Agrees |
| Carrier amplitude at the collector (maximum) | About 0.83 V<sub>p</sub> (gain about 66 times) | swings 1.57–3.22 V | Agrees |
| Effective gain (unmodulated, varying the base amplitude) | 39–68 times | 39 times at 0.5 mV, 49 times at 1.4 mV, 64 times at 4.1 mV, 68 times at 8 mV and above | Agrees |
| Detector output (CH1) | About 2.8 V, 0.49 Vpp | 2.80 V, 2.55–3.04 V | Agrees |
| Tuning width in the test (RS 100 kΩ) | 985–1019 kHz (Q ≈ 29) | peak 1.002 MHz, 984.9–1019.3 kHz | Agrees |
| In reception (RS removed, current drive) | width about 18 kHz (Q ≈ 55). Q ≈ 36 with an L1 Q of 50 | 992.8–1011 kHz. 987.8–1016 kHz with Q 50 | Agrees |
| With C1 changed to 0.01 µF (VC1 100 pF) | Q is about 1 | the peak drops to about 600 kHz and the lower −3 dB point is below 0.5 MHz | Agrees (cannot select a station) |

The amplitudes in Fig. 3 and the tuning width move with the assumed transistor capacitance and L1 loss, so read them as rough guides
(with an L1 Q of 50, the collector amplitude in Fig. 3 is about 0.63 V<sub>p</sub>). The VNA figure and reception of real broadcasts are outside the scope.

## Sources

Original work.
The capacitance and impedance of the crystal earphone come from the specifications of a commercial ceramic earphone
([Kyoritsu Electronics Industry CH905](https://eleshop.jp/shop/g/gE7P361/), capacitance 15000 pF, impedance 20 MΩ or more, frequency range 200–8000 Hz) and
an example of measurement ([Characteristics of ceramic earphones](https://www.crystal-set.com/report/s100.htm), 80–90 kΩ at 100 Hz).
