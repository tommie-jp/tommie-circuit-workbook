---
book: circuits
chapter: 7
id: 7-11
title: Electronic load
tier: 200
source: 自作
ja: ee5a6cd34b886cfe029b27c66e44895544fd161b
---

# 7-11 Electronic load

Testing a power supply or a battery needs a load that draws a set current. With a resistor as the load, the current
falls when the supply voltage falls, and the resistor has to be changed each time the current is changed. An
**electronic load** works a MOSFET as "a resistor that passes only the current set by a voltage" and draws the set
current whatever the supply voltage. It is made from the negative feedback of the op amps in Chapter 4 and the MOSFET of
Chapter 2.

It works as follows. Op amp U1 drives the gate of MOSFET Q1 so that the + input (the set voltage V<sub>set</sub>) and the
− input (the voltage across the current-sensing resistor Rs) are equal. The current through Rs comes from the drain of
Q1, so

- current I = V<sub>set</sub> ÷ Rs (with Rs = 10 Ω, 100 mA at 1 V and 20 mA at 0.2 V)
- when the voltage of the device under test (DUT; the supply being tested) changes, only the V<sub>DS</sub> of Q1 changes
  to absorb it, and the current stays the same
- reading the voltage and current of the DUT at the same time gives the output resistance of the DUT (the Thévenin
  equivalent measurement of 0-7)

In this exercise W1 of the AD3 switches V<sub>set</sub> between 0.2 V and 1.0 V, drawing two currents, 20 mA and 100 mA,
in turn, and the current waveform and the drop in the DUT voltage are observed.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/circuit/11-electronic-load.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Op amp and MOSFET electronic load (I is Vset / Rs)
parts:
  U1: opamp 5,4 +up
  W1: square 1.2,3.6 1.2,5.4 l=$\mathrm{W1}$
  G1: ground 1.2,5.4
  M1: voltmeter 3,3.6 3,5.4 l=$\mathrm{CH1}$
  G5: ground 3,5.4
  C1: capacitor 3.6,6.4 6.6,6.4 10n
  R2: resistor 3.6,7.6 6,7.6 1k
  Rg: resistor 6.6,4 8.2,4 100
  Q1: nmos-e 9,3.81 IRLZ44N
  Rs: resistor 9,5.4 9,7 10
  G2: ground 9,7
  M2: voltmeter 11.2,5.4 11.2,7 l=$\mathrm{CH2}$
  G3: ground 11.2,7
  B1: battery 12.4,1 12.4,3 5 l=$\mathrm{DUT}$
  G4: ground 12.4,3
wires:
  - 1.2,3.6 -- 3,3.6
  - 3,3.6 -| U1.+
  - U1.- -| 3.6,6.4
  - 3.6,6.4 -- 3.6,7.6
  - U1.out -- 6.6,4
  - 6.6,4 -- 6.6,6.4
  - 6,7.6 -- 7.8,7.6 -- 7.8,5.4 -- 9,5.4
  - 8.2,4 -| Q1.G
  - Q1.S -- 9,5.4
  - 9,5.4 -- 11.2,5.4
  - Q1.D |- 12.4,1
style:
  grid: on
  pitch: 1.2
spice:
  U1: vp=5 vn=0
```

</details>

- U1 is one of the two channels of an LM358 (channel B in the figure; the supply pins, PIN 8 V+ and PIN 4 GND, are not
  drawn). Its supply is V+ of the AD3 (5 V, about 1 mA).
  The inputs of the LM358 work down to GND, so on a single 5 V supply it accepts V<sub>set</sub> of 0–1 V. The output
  rises to 5 V − 1.5 V = 3.5 V
- Q1 (IRLZ44N) is a logic-level MOSFET (V<sub>GS(th)</sub> 1.0–2.0 V). The 3.5 V output of the LM358 is enough to pass
  100 mA (2.6 V at the gate in LTspice).
  With an IRF520 (V<sub>GS(th)</sub> 2.0–4.0 V), some parts are not fully on at 3.5 V
- R2 (1 kΩ) and C1 (10 nF) compensate the feedback. The gate capacitance of Q1 (about 1.7 nF) and Rg add a delay inside
  the feedback loop of the op amp, so R2 separates the − input from Rs, and C1 returns fast feedback from the output to
  the − input to prevent oscillation. At DC, C1 is open, so I = V<sub>set</sub> ÷ Rs does not change
- Rs (10 Ω, 1 W) is the resistor that turns the current into a voltage. 1 V and 0.1 W at 100 mA
- B1 is the DUT (the supply being tested). Here a 5 V USB adapter or three AA batteries (4.5 V) are the examples. The
  − of the DUT is GND (common with the GND of the AD3)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/breadboard/11-electronic-load.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 LM358 and IRLZ44N load (top + rail is AD3 V+)
board: half
parts:
  U1: dip8 @ e5 LM358
  C1: capacitor/ceramic c6 c7 10n cap=left
  Rg: resistor d6 d18 100
  R2: resistor b7 b16 1k
  Q1: transistor/to220 j16(S) j17(D) j18(G) IRLZ44N
  Rs: resistor c16 c21 10 cap=above
  AD:
    type: device
    at: top
    label: AD3 (V+, W1, Scope)
    pins: [V+, GND, W1, 1+, 1-, 2-, 2+]
  DUT:
    type: device
    at: top
    label: DUT (5V supply)
    pins: ["+", "-"]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - a5 -- +t5 red
  - AD.W1 -- a8 yellow
  - AD.1+ -- c8 blue
  - g5 -- g6 white
  - j7 -- -b7 black
  - j8 -- -b8 black
  - e18 -- f18 orange
  - e16 -- f16 green
  - a21 -- -t21 black
  - AD.2+ -- a16 green
  - AD.1- -- -t10 black
  - AD.2- -- -t12 black
  - DUT.+ -- a17 purple
  - DUT.- -- -t26 black
  - e17 -- f17 purple
  - -t30 -- -b30 black
```

</details>

- U1 (LM358) is in columns 5–8. Channel B in the upper row is used (e6 is output OUT2, e7 is − input IN2−, e8 is the +
  input IN2+, e5 is V+).
  The unused channel A has its output (f5) and − input (f6) joined by a white wire (a voltage follower) and its +
  input (f7) to GND. Left floating, channel A swings and wastes current. PIN 4 (f8) is GND
- C1 is between the output (column 6) and the − input (column 7). R2 runs from the − input (column 7) to the source of
  Q1 (column 16). Rg runs from the output (column 6) to column 18, and an orange wire takes column 18 down to the gate of
  Q1 in the lower block
- Q1 (IRLZ44N, TO-220) goes in columns 16, 17 and 18 of the lower row (row `j`) **with its printed face toward the
  back** (S, D, G from the left; facing front it would be G, D, S).
  Its body covers rows g to i, so the wires go in row f. The source (column 16) and drain (column 17) connect to the
  upper row with green and purple wires (`e16`→`f16`, `e17`→`f17`)
- Rs runs from the upper row of column 16 to column 21 (column 21 goes to the − rail). The upper row of column 16 is the
  source node, where R2, Rs and 2+ of Scope (green, `a16`) meet
- The + of the DUT (purple) goes in the upper row of column 17 (`a17`). The − of the DUT goes to the − rail.
  **The upper + rail is V+ of the AD3 (the supply of U1), separate from the DUT**. Do not connect the + of the DUT to
  the + rail
- W1 (yellow, `a8`) and 1+ of Scope (blue, `c8`) are on column 8, the + input
- The holes that carry 100 mA are columns 16, 17 and 21 and the − rail. This is within 200 mA per hole. The heat in Q1
  is measured in 7-12

## Instrument settings

The instruments are V+ (the 5 V supply of U1), W1 (the set voltage) and Scope of the Analog Discovery 3. How the current
follows the setting is seen in the time waveform.
W1: Simple, Square, Frequency 500 Hz, Amplitude 0.4 V, Offset 0.6 V (between 0.2 V and 1.0 V), Symmetry 50 %.
In Scope, put 1+ on V<sub>set</sub> and 2+ on the top of Rs, both channels at 200 mV/div, 500 µs/div. The voltage on 2+
divided by 10 Ω is the current.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/scope/11-electronic-load.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Set (CH1) and Rs (CH2) — 20 mA and 100 mA in turn
time: 500us/div
trigger: ch1 rising 600mV
ch1: {wave: square 500Hz 400mV offset 600mV, range: 200mV/div, position: -3div}
ch2: {wave: "ch1 | rc 1us", range: 200mV/div, position: -3div}
cursors: [500us, 1.5ms]
measure: [vmax, vmin, freq]
```

</details>

Fig. 3 shows the ideal shape. CH2 lies on top of CH1 and goes between 0.2 V (20 mA) and 1.0 V (100 mA). Switching takes
2–3 µs (LTspice), set by the output speed of the LM358 (slew rate 0.3 V/µs). At 500 µs/div it looks like a vertical
line. At a time base of 2 µs/div, the edges of CH2 look slanted.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp (2 channels, DIP-8) | LM358 (channel B used) |
| Q1 | N-channel power MOSFET (logic level, TO-220) | IRLZ44N (55 V, 47 A, V<sub>GS(th)</sub> 1.0–2.0 V) |
| Rs | Resistor (reads the current, 1 W) | 10 Ω (0.1 W at 100 mA) |
| Rg | Resistor (gate series) | 100 Ω |
| R2 | Resistor (feedback) | 1 kΩ |
| C1 | Ceramic capacitor (compensation) | 10 nF (103) |
| — | Supply of U1 | V+ of the Analog Discovery 3 (5 V) |
| — | Device under test (DUT) | A 5 V USB adapter or three AA batteries (4.5 V). The current is at most 100 mA |
| — | Signal source and instruments | W1 (V<sub>set</sub> 0.2 V / 1.0 V, 500 Hz) and Scope (1+ = V<sub>set</sub>, 2+ = top of Rs, 1− and 2− = GND) of the Analog Discovery 3 |

## Values to check

The values in the table are calculated values and LTspice values, not measured. To read the DUT voltage, stop W1, make
V<sub>set</sub> DC (Offset only), and measure between the + of the DUT and GND with a multimeter.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Voltage across Rs at V<sub>set</sub> 0.2 V / 1.0 V | 0.2 V / 1.0 V | Feedback makes the − input equal to the + input |
| Current at those settings | 20 mA / 100 mA | I = V<sub>set</sub> ÷ Rs |
| Current when the DUT is changed from 5 V to 4.5 V (batteries) | Does not change | The V<sub>DS</sub> of Q1 changes to absorb it |
| Gate voltage of Q1 at 100 mA | around 2.5 V | Within the 3.5 V upper limit of the LM358 output |
| Heat in Q1 at 100 mA | (5 V − 1 V) × 0.1 A ≈ 0.4 W | All the voltage except the 1 V across Rs becomes heat in Q1 |
| Difference ΔV (Δ is delta) in the DUT voltage read at 20 mA and 100 mA | 40 mV for a supply with 0.5 Ω internal resistance | Output resistance = ΔV ÷ ΔI (ΔI = 80 mA) |
| Lowering the DUT voltage | Below 1 V, 100 mA cannot flow | The DUT must supply the 1 V across Rs and the drop in Q1 |

For the 0.4 W in Q1, a TO-220 used without a heat sink has a junction-to-ambient thermal resistance of 62 °C/W (the
R<sub>θJA</sub> in the datasheet; θ is theta), so it rises by about 25 °C.
Run for a long time, Q1 becomes warm to the touch. To raise the current, fit a heat sink (7-12).

## Verification with LTspice

Fig. 1 was run in `sim/11-electronic-load.cir`. The LM358 is the same generic model as in 4-11 (GBW 1 MHz, slew rate
0.3 V/µs, output up to V+ − 1.5 V), and the IRLZ44N is a VDMOS model (V<sub>GS(th)</sub> 1.5 V, C<sub>iss</sub> about
1.7 nF); both are assumptions. The DUT is 5 V with 0.5 Ω internal resistance (assumption). C1 was compared at 1 nF,
10 nF and 100 nF.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Current (V<sub>set</sub> 0.2 V / 1.0 V) | 20 mA / 100 mA | 20.0 mA / 100.0 mA | Agrees |
| Gate voltage at 100 mA | around 2.5 V | 2.60 V | Agrees (depends on the V<sub>GS(th)</sub> of the model) |
| DUT voltage (20 mA / 100 mA) | 40 mV difference with 0.5 Ω internal resistance | 4.990 V / 4.950 V | Agrees |
| Heat in Q1 (100 mA) | about 0.4 W | 0.395 W | Agrees |
| Switching time (10–90 %) | 2–3 µs | 2.3–2.4 µs | Agrees |
| Overshoot (C1 1 nF / 10 nF / 100 nF) | none at 10 nF | 0.6 % / 0 % / 0 % | Agrees (none oscillates; 10 nF was chosen) |

</details>

## Sources

Original work.

See also: [Infineon IRLZ44N datasheet](https://www.infineon.com/dgdl/irlz44npbf.pdf?fileId=5546d462533600a40153567217c32725), [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf), [Thévenin's theorem (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/テブナンの定理)
