---
book: circuits
chapter: 7
id: 7-10
title: Solenoid
tier: 200
source: 自作
ja: ac416eaeb3734e6267f82b2632bb875877f20624
---

# 7-10 Solenoid

A solenoid is a part that pulls in an iron rod (the plunger) when current flows in its winding. It is used for "push or
pull for a moment" motions: electric locks, the dispensers of vending machines, the print hammers of printers and more.
It is driven the same way as the relay of 7-1 and the motor of 7-2: a MOSFET switches the GND side of the winding, and a
flyback diode takes the back EMF when it is turned off.

What is new in this exercise is that **the way the diode is fitted changes the time the plunger takes to return after
turn-off**.
When a single diode shorts the winding as in 7-1, the winding current keeps circulating through the diode and decays
slowly with the time constant L/R.
While current remains, the magnetic force remains, so the plunger does not return at once. With a **zener diode in
series** with the diode, about 12 V appears across the winding in the reverse direction, and the current reaches 0
several times faster. In exchange, the drain of the MOSFET rises about 13 V above 5 V.

The rise of the current is also seen. From the moment the MOSFET turns ON, the winding current grows with the time
constant L/R (the RL transient seen in 6-2).
When the plunger starts to move, the inductance of the winding changes, so a small dip appears in the current curve. The
time of the dip is a rough guide to the time the plunger was pulled in.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/circuit/10-solenoid.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 MOSFET drives a solenoid (opening S1 adds DZ)
parts:
  VCC: vcc 6,1 5V
  Rs: resistor 6,1 6,2.5 1
  M2: voltmeter 4.6,1 4.6,2.5 l=$\mathrm{CH2}$
  L1: inductor 6,2.5 6,4 l=$\mathrm{L1}$
  D1: diode 8,4 8,2.6 1N4007
  DZ: zener 8,1 8,2.6 12V
  S1: switch 9.6,1 9.6,2.6
  Q1: nmos-e 6,5.31 2N7000
  M1: voltmeter 11,4 11,5.8 l=$\mathrm{CH1}$
  G1: ground 11,5.8
  W1: square 1.6,5.5 1.6,7 l=$\mathrm{W1}$
  G2: ground 1.6,7
  Rg: resistor 3,5.5 4.4,5.5 100
  Rpd: resistor 4.4,5.5 4.4,7 10k
  G3: ground 4.4,7
  G4: ground 6,7
wires:
  - 6,1 -- 8,1 -- 9.6,1
  - 8,2.6 -- 9.6,2.6
  - 4.6,1 -- 6,1
  - 4.6,2.5 -- 6,2.5
  - 6,4 -- 8,4 -- 11,4
  - 6,4 -- Q1.D
  - Q1.S -- 6,7
  - 1.6,5.5 -- 3,5.5
  - 4.4,5.5 -| Q1.G
style:
  grid: on
  pitch: 1.2
```

</details>

- L1 is the solenoid winding. It includes the resistance of the winding itself (this exercise takes a 33 Ω part as an
  example).
  The current at 5 V is 5 V ÷ (33 + 1 + 4.5) Ω ≈ 130 mA (1 Ω is Rs, and 4.5 Ω is the typical on-resistance of the
  2N7000). This is within the 0.2 A of the 2N7000 and the 200 mA per hole of the breadboard
- Rs (1 Ω) is the resistor that reads the current. It is in the same branch as the winding (between 5 V and the
  winding), so it reads both the current while ON and the current that circulates through the diode after turn-off.
  Put 2+ of Scope on the AD3 on the 5 V side and 2− on the winding side and read it differentially (1 mV is 1 mA)
- D1 (1N4007) is the flyback diode. With S1 closed there is D1 alone; with S1 open, DZ (a 12 V zener diode) is in series
  with D1.
  DZ faces the direction in which the back EMF of the winding pushes it in reverse (cathode toward the cathode of D1).
  While ON, D1 is reversed, so neither carries current
- Rg (100 Ω) and Rpd (10 kΩ) are the same gate series resistor and pull-down as in 7-2
- The maximum V<sub>DS</sub> of the 2N7000 is 60 V. The drain peak with DZ in (about 18 V) is within it

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/breadboard/10-solenoid.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Solenoid drive (S1 shorts DZ)
board: half
parts:
  Rs: resistor c5 c9 1
  D1: diode b12 b16 1N4007
  S1: switch c16 c20
  DZ: zener e20 e16 12V
  Q1: transistor h12(D) h13(G) h14(S) 2N7000
  Rg: resistor g13 g18 100
  Rpd: resistor i13 i8 10k cap=below:-1,0
  PSU:
    type: device
    at: top
    label: 5V supply (separate)
    pins: ["+", "-"]
  SOL:
    type: device
    at: top
    label: Solenoid L1
    pins: [S+, S-]
  ADS:
    type: device
    at: top
    label: AD3 (Scope 2)
    pins: [2+, 2-]
  ADW:
    type: device
    at: bottom
    label: AD3 (Scope 1, W1)
    pins: [1-, 1+, W1, GND]
wires:
  - PSU.+ -- +t1 red
  - PSU.- -- -t2 black
  - +t5 -- a5 red
  - +t20 -- a20 red
  - SOL.S+ -- a9 orange
  - SOL.S- -- a12 brown
  - e12 -- f12 brown
  - j14 -- -b14 black
  - j8 -- -b8 black
  - -t28 -- -b28 black
  - ADS.2+ -- +t3 blue
  - ADS.2- -- b9 white
  - ADW.1+ -- j12 green
  - ADW.1- -- -b10 black
  - ADW.W1 -- j18 yellow
  - ADW.GND -- -b24 black
```

</details>

- The 5 V supply goes to the upper + rail. The upper rows of columns 5 and 20 are at 5 V (wires from `a5` and `a20`
  to the + rail). The upper and lower − rails are tied at column 28
- From column 9 of Rs (columns 5→9) to the S+ wire (orange) of the solenoid. The S− wire (brown) goes in column 12, and a
  brown wire carries column 12 to the lower block. Column 12 is the drain node
- D1 has its anode in column 12 and its cathode (stripe) in column 16. S1 and DZ go side by side between column 16 and
  column 20 (5 V). The cathode (stripe) of DZ is in column 16.
  Closing S1 shorts DZ and leaves D1 alone
- Q1 (2N7000) is inserted with its printed face toward the back so that the drain lines up with column 12 (D, G, S from
  the left; the same orientation as in 7-2). S (column 14) goes to the lower − rail.
  **Check on the real part. The 2007 onsemi figure shows S G D, while the 2022 table shows D G S, and they disagree; the
  pin names in the figures of this book follow the 2007 version (S G D). Check the real part with a multimeter**
- Rg goes from G (column 13) to column 18. Column 18 has W1 (yellow). Rpd is on the gate side, from G (column 13) to column 8 (column 8 is on the bottom − rail)
- 2+ (blue) of Scope is on the 5 V side of Rs (the + rail, `+t3`) and 2− (white) on the winding side (`b9`), reading the
  current differentially. 1+ (green) is on the drain (`j12`)
- The 5 V supply is a separate supply (a USB adapter or similar). The winding takes 130 mA (about 0.65 W at 5 V), and the
  separate supply protects the AD3 from the back EMF at turn-off. This is within 200 mA per hole of the breadboard

## Instrument settings

The instruments are W1 (the gate signal) and Scope of the Analog Discovery 3. The rise of the current and its decay after
turn-off are seen in the time waveform.
W1: Simple, Square, Frequency 10 Hz, Amplitude 2.5 V, Offset 2.5 V (0–5 V), Symmetry 50 % (50 ms ON, 50 ms OFF).
In Scope, put 1+ on the drain (5 V/div) and 2+ and 2− across Rs (50 mV/div, 1 mV = 1 mA), and trigger on a rising edge
of CH1 (the moment of turn-off).
Fig. 3 and Fig. 4 have the same scale and compare S1 closed (D1 alone) with S1 open (D1 + DZ).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/scope/10-solenoid-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 D1 alone — CH2 current takes 1.7 ms to reach 0
time: 200us/div
trigger: ch1 rising 3V at -4div
ch1: {wave: "= 0.55V * (1 - step(t)) + step(t) * (5V + 0.8V * step(1.67ms - t))", range: 5V/div, position: -3div}
ch2: {wave: "= 131mV * (1 - step(t)) + step(t) * max(154.3mV * exp(-t / 0.882ms) - 23.3mV, 0V)", range: 50mV/div, position: -3div}
cursors: [10us, 1.7ms]
measure: [vmax, vmin]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/scope/10-solenoid-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 D1 + DZ — current 0 in 0.26 ms, drain 18 V
time: 200us/div
trigger: ch1 rising 3V at -4div
ch1: {wave: "= 0.55V * (1 - step(t)) + step(t) * (5V + 13.2V * step(258us - t))", range: 5V/div, position: -3div}
ch2: {wave: "= 131mV * (1 - step(t)) + step(t) * max(516.6mV * exp(-t / 0.882ms) - 385.6mV, 0V)", range: 50mV/div, position: -3div}
cursors: [10us, 260us]
measure: [vmax, vmin]
```

</details>

Fig. 3 and Fig. 4 are ideal shapes made from the LTspice waveforms ("Verification with LTspice" below). t = 0 is the
moment Q1 is turned off.
Before turn-off, CH2 reads 131 mV (130 mA) and the drain (CH1) is at 0.55 V.

- **Fig. 3 (D1 alone)**: after turn-off, the winding current keeps flowing around D1 and Rs. The drain stays at about
  5.8 V, above 5 V by the forward voltage of D1, and the current decays through the winding resistance with the time
  constant L/R ≈ 0.88 ms, reaching 0 at about 1.7 ms (X2)
- **Fig. 4 (D1 + DZ)**: 5 V + 12 V + 0.8 V − 5 V ≈ 13 V appears across the winding in the reverse direction. The current
  falls almost in a straight line and reaches 0 at about 0.26 ms (X2).
  Meanwhile the drain rises to about 18 V

The faster the current reaches 0, the faster the magnetic force disappears and the faster the plunger returns. A higher
zener voltage is faster, but it also raises the drain voltage, so choose it within the maximum V<sub>DS</sub> of the
MOSFET (60 V for the 2N7000).

**Looking at the ON side**: change the trigger to a falling edge of CH1 and the time base to 1 ms/div, and the curve of the
current rising to 130 mA with a time constant of about 0.77 ms appears.
If the plunger moves, a small dip appears partway along the curve.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| L1 | Small 5 V solenoid (push or pull type) | Example part with a 33 Ω winding and L of 30 mH (L is an assumption; 10–100 mH depending on the part). Do not use a part with a winding below 30 Ω: it draws more than 150 mA at 5 V |
| Q1 | N-channel MOSFET | 2N7000 (0.2 A, 60 V) |
| D1 | Rectifier diode | 1N4007 |
| DZ | Zener diode (0.5 W) | 12 V |
| S1 | Slide switch, or a jumper wire across DZ | — |
| Rs | Resistor (reads the current) | 1 Ω |
| Rg | Resistor (gate series) | 100 Ω |
| Rpd | Resistor (gate pull-down) | 10 kΩ |
| — | Power supply | A 5 V USB adapter or similar (130 mA; a separate supply to protect the AD3 from the back EMF of the winding) |
| — | Instruments and signal source | W1 (0–5 V, 10 Hz) and Scope (1+ = drain, 2+ and 2− = across Rs) of the Analog Discovery 3 |

## Values to check

The values in the table are LTspice and calculated values, not measured (L1 is assumed to be 33 Ω and 30 mH; the
movement of the plunger is not included).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Current while ON (CH2) | about 130 mA (131 mV) | 5 V ÷ (33 + 1 + 4.5) Ω |
| Drain voltage while ON | about 0.55 V | 130 mA × the on-resistance of the 2N7000 |
| From turn-on to 63 % (82 mA) | about 0.77 ms | Time constant L/R = 30 mH ÷ 38.5 Ω |
| From turn-off until the current is 0 (D1 alone) | about 1.7 ms | Slow, because only the winding resistance reduces the current |
| From turn-off until the current is 0 (D1 + DZ) | about 0.26 ms | About 6 times faster, because the reverse 13 V reduces the current |
| Drain peak at turn-off (D1 alone / D1 + DZ) | about 5.8 V / about 18 V | The faster the turn-off, the higher the voltage the MOSFET sees |
| Dip in the current curve while ON | Appears where the plunger moved | The inductance changes and a back EMF appears in the winding (shape and time depend on the part and the load) |

The energy stored in the winding, ½ L I² = ½ × 30 mH × (0.13 A)² ≈ 0.25 mJ, becomes heat in the winding resistance with
D1 alone, and mainly in DZ when DZ is in.
At 10 Hz the average power in DZ is about 2.5 mW, and a 0.5 W part is enough.

## Verification with LTspice

Fig. 1 was run in `sim/10-solenoid.cir`. L1 is the assumed 33 Ω and 30 mH, the 2N7000 and 1N4007 use the same models as
in 7-2, and DZ is an assumed 12 V zener model.
The movement of the plunger (the change in inductance) is not included. Not measured. The equations of Fig. 3 and Fig. 4
were made to fit these results.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Current while ON | about 130 mA | 131 mA | Agrees |
| Drain voltage while ON | about 0.55 V | 0.55 V | The value in the text is the LTspice reading |
| Time to 63 % | about 0.77 ms | 0.77 ms | Agrees (L/R = 0.78 ms) |
| Until the current is 0 (D1 alone) | about 1.7 ms | 1.70 ms (1.29 ms to 10 %) | Agrees |
| Until the current is 0 (D1 + DZ) | about 0.26 ms | 0.26 ms (0.23 ms to 10 %) | Agrees |
| Drain peak (D1 alone / D1 + DZ) | about 5.8 V / about 18 V | 5.83 V / 18.15 V | Agrees |
| Current 0.5 ms and 1 ms after turn-off (D1 alone) | 64 mA and 26 mA from the equation of Fig. 3 | 64.2 mA and 26.7 mA | Agrees |

</details>

## Sources

Original work.

See also: [Solenoid (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ソレノイド), [Flyback diode (Wikipedia)](https://en.wikipedia.org/wiki/Flyback_diode), [Vishay 2N7000 datasheet](https://www.vishay.com/docs/70226/70226.pdf)
