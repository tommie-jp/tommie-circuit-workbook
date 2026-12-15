---
book: circuits
chapter: 7
id: 7-8
title: Gate driver IC
tier: 200
source: 自作
board: BB
era: 今
ja: 9494eb1933cdc5d8b81549870d2a9ba10f7cc475
---

# 7-8 Gate driver IC

In 7-2 and 7-7 the gate of the MOSFET was driven straight from the signal source (5 V) through a single resistor. That is
enough only when the gate voltage can be the same as the signal voltage and the switching speed does not matter. To
switch a power MOSFET fast, two things are needed.

1. **Raise the gate to a high enough voltage.** A standard MOSFET such as the IRF520 specifies its on-resistance
   R<sub>DS(on)</sub> at V<sub>GS</sub> = 10 V.
   The threshold V<sub>GS(th)</sub> is 2.0–4.0 V, so some units do not turn fully on at the 3.3 V of a microcontroller
2. **Charge and discharge the gate capacitance in a short time.** The gate behaves as a capacitor of a few hundred pF.
   During switching, the voltage and current inside the MOSFET are both large at the same time, and heat is produced
   (switching loss). This time is set by the current that can be pushed into the gate

An IC that does both in one package is a **gate driver**. In this exercise the TC4427 (Microchip, DIP-8, non-inverting)
with two channels runs on 12 V, turns the 3.3 V pulses of the Analog Discovery 3 (AD3) into a 12 V gate swing, and
switches an IRF520.
The input of the TC4427 reads 2.4 V or more as H (V<sub>IH</sub> in the datasheet), so 3.3 V logic can go in as it is.
The output swings from the supply to GND, its output resistance is 7 Ω (typical), and it can deliver 1.5 A peak.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/circuit/08-gate-driver.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 TC4427 B drives the gate to 12 V (CH1 in, CH2 gate)
parts:
  U1: dip8 6,5 r270 TC4427
  VCC: vcc 6.4,3 12V
  C2: capacitor 4.4,3 4.4,4.6 100n
  C1: ecap 2.2,3 2.2,4.6 10u
  G1: ground 4.4,4.6
  G2: ground 2.2,4.6
  G3: ground 6.4,6.6
  W1: square 2,7.4 2,9 l=$\mathrm{W1}$
  M1: voltmeter 3.4,7.4 3.4,9 l=$\mathrm{CH1}$
  RPD: resistor 4.8,7.4 4.8,9 10k
  G4: ground 2,9
  G5: ground 3.4,9
  G6: ground 4.8,9
  Rg: resistor 7.4,3.6 8.8,3.6 100
  M2: voltmeter 8.8,3.6 8.8,5.4 l=$\mathrm{CH2}$
  G7: ground 8.8,5.4
  RGS: resistor 10,3.6 10,5.4 10k
  G8: ground 10,5.4
  Q1: nmos-e 11.4,3.41 IRF520
  RL: resistor 11.4,1 11.4,2.4 220
  VCC: vcc 11.4,1 12V
  G9: ground 11.4,5.4
wires:
  - 6.4,3 -- U1.6
  - 6.4,3 -- 4.4,3 -- 2.2,3
  - U1.3 -- 6.4,6.2 -- 6.4,6.6
  - U1.2 |- 6.4,6.2
  - 2,7.4 -- 3.4,7.4 -- 4.8,7.4 -- 6.8,7.4
  - 6.8,7.4 -- U1.4
  - U1.5 |- 7.4,3.6
  - 8.8,3.6 -- 10,3.6
  - 10,3.6 -| Q1.G
  - 11.4,2.4 -- Q1.D
  - Q1.S -- 11.4,5.4
style:
  grid: on
  pitch: 1.2
```

</details>

- Only channel B of U1 (TC4427) is used. The input IN B is pin 4, the output OUT B is pin 5, the supply V<sub>DD</sub> is
  pin 6 and GND is pin 3.
  The input of the unused channel A, IN A (pin 2), is connected to GND, and the output OUT A (pin 7) is left open. Pins
  1 and 8 are NC (not connected to anything).
  If a CMOS input is left open, it floats near the threshold, channel A switches by itself, and it wastes current
- C1 (10 µF) and C2 (0.1 µF) are decoupling capacitors right next to V<sub>DD</sub>. The large momentary current that
  charges the gate (0.1–1.5 A peak) comes from them.
  Without them the inductance of the 12 V wire makes V<sub>DD</sub> wobble and the output edges are disturbed
- Rg (100 Ω) is the gate series resistor. It limits the peak current pushed into the gate to
  12 V ÷ (100 + 7) Ω ≈ 0.11 A, and it damps the resonance formed by the wiring and the gate capacitance (ringing on the
  edges). **A larger Rg makes switching slower** (the table below compares 100 Ω and 1 kΩ)
- RGS (10 kΩ) is a pull-down between gate and source. It keeps Q1 off even when the 12 V supply is turned on first and
  W1 is not yet outputting
- RPD (10 kΩ) is the input pull-down. It keeps IN B at L when W1 is disconnected
- The load is RL (220 Ω, 2 W part). When Q1 is on, 12 V ÷ 220 Ω ≈ 54.5 mA flows

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/breadboard/08-gate-driver.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 TC4427 and IRF520 (the + rail is 12 V)
board: half
parts:
  U1: dip8 @ e10 TC4427
  C1: capacitor/electrolytic b12(+) b6(-) 10uF cap=above v=25V
  C2: capacitor/ceramic d12 d6 100n cap=below:-2,0
  Rg: resistor c13 c16 100
  Q1: transistor/to220 h17 h18 h19 IRF520
  RGS: resistor b16 b21 10k
  RL: resistor j18 +b18 220
  RPD: resistor h13 h15 10k cap=above
  PSU:
    type: device
    at: top
    label: 12 V supply (AC adapter)
    pins: ["+", "-"]
  ADS:
    type: device
    at: top
    label: AD3 (Scope 2+)
    pins: [2+, 2-]
  ADW:
    type: device
    at: bottom
    label: AD3 (W1, Scope 1+)
    pins: [1+, W1, 1-, GND]
wires:
  - PSU.+ -- +t1 red
  - PSU.- -- -t2 black
  - a12 -- +t12 red
  - a6 -- -t6 black
  - e16 -- f16 orange
  - j16 -- j17 orange
  - j12 -- -b12 black
  - i11 -- i12 black
  - j15 -- -b15 black
  - j19 -- -b19 black
  - a21 -- -t21 black
  - -t29 -- -b29 black
  - +t30 -- +b30 red
  - ADS.2+ -- a16 green
  - ADS.2- -- -t24 black
  - ADW.W1 -- j13 yellow
  - ADW.1+ -- i13 blue
  - ADW.1- -- -b23 black
  - ADW.GND -- -b25 black
```

</details>

- Insert U1 in columns 10–13. The lower half has pins 1–4 (f10 is pin 1, NC; f11 is IN A; f12 is GND; f13 is IN B), and
  the upper half has pins 5–8 from the right (e13 is OUT B, e12 is V<sub>DD</sub>, e11 is OUT A, e10 is NC)
- The 12 V supply (AC adapter) goes to the upper + rail. The upper − rail and the lower − rail are joined at column 29.
  The upper half of column 12 is V<sub>DD</sub>, and C1 and C2 go between column 12 and column 6 (GND). The + side of
  C1 is on column 12
- Column 12 in the lower half is GND (from `j12` to the − rail). IN A (column 11) is connected to column 12 by a short
  black wire. IN B (column 13) takes W1 (yellow), 1+ (blue) of Scope and RPD
- Rg goes from OUT B (upper half of column 13) to column 16. Column 16 is the gate node, and RGS (column 16 → column 21;
  column 21 goes to the − rail) and 2+ (green, `a16`) of Scope are plugged in there.
  Column 16 is brought down to the lower block by an orange wire, and the short wire `j16` → `j17` enters the gate of
  Q1 (the body of Q1 covers rows f and g, so the wire runs outside the body)
- Q1 (IRF520, TO-220), with the printed face toward you, has G, D and S from the left and goes in columns 17, 18 and 19
  of the lower block.
  RL goes between D (column 18) and the lower + rail, and S (column 19) goes to the − rail. The lower + rail is joined
  to the upper + rail at column 30 to make it 12 V
- **Supplies of the AD3 is not used.** The 12 V for V<sub>DD</sub> and the load is outside Supplies of the AD3 (±5 V),
  so it comes from a 12 V AC adapter.
  The GND of the AD3 (1−, 2− and GND) is shared with the − of the 12 V supply on the − rail
- The 54.5 mA through RL passes through the + rail, column 18, column 19 and the − rail. That is within the 200 mA per
  hole of the breadboard

## Instrument settings

The instruments are W1 of the Analog Discovery 3 (the input pulses) and Scope. The 3.3 V pulses turning into a 12 V gate
swing are seen as waveforms over time.
Set W1 to Simple, Square, Frequency 10 kHz, Amplitude 1.65 V, Offset 1.65 V (0–3.3 V), Symmetry 50 %.
In Scope, put 1+ on IN B (W1) and 2+ on the gate of Q1, both channels at 2 V/div and 20 µs/div. The Scope inputs of the
AD3 can read up to ±25 V, so 12 V can go in as it is.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/scope/08-gate-driver.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Input 3.3 V (CH1) becomes 11.9 V at the gate (CH2)
time: 20us/div
trigger: ch1 rising 1.65V
ch1: {wave: pulse 10kHz 1.65V offset 1.65V duty 50%, range: 2V/div, position: -3div}
ch2: {wave: "ch1 | gain 3.6", range: 2V/div, position: -3div}
cursors: [25us, 75us]
measure: [vmax, vmin, freq, duty]
```

</details>

Fig. 3 shows the ideal shape. The cursor at 25 µs is in the middle of the input being H, and the one at 75 µs is in the
middle of L. While H, CH1 is 3.3 V and CH2 (the gate) is about 11.9 V.
The gate does not reach 12 V because of the voltage divider formed by Rg (100 Ω) and RGS (10 kΩ)
(12 V × 10 kΩ ÷ 10.107 kΩ ≈ 11.87 V).

**Look at the edges**: move 2+ to the drain of Q1 (column 18), set the time base to 200 ns/div, and zoom in on the
falling and rising edges of the drain.
Changing Rg from 100 Ω to 1 kΩ stretches the edges by roughly 3 to 10 times (the table below). The 13 ns fall with
100 Ω looks like a vertical line within the bandwidth of the AD3 Scope.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Gate driver IC (two channels, non-inverting, DIP-8) | TC4427 (V<sub>DD</sub> 4.5–18 V, 1.5 A peak, V<sub>IH</sub> 2.4 V) |
| Q1 | N-channel power MOSFET (TO-220) | IRF520 (100 V, 9.2 A, R<sub>DS(on)</sub> 0.27 Ω or less at V<sub>GS</sub> 10 V) |
| Rg | Resistor (gate series) | 100 Ω (1 kΩ for comparison) |
| RGS | Resistor (gate pull-down) | 10 kΩ |
| RPD | Resistor (input pull-down) | 10 kΩ |
| RL | Resistor (load, 2 W) | 220 Ω (0.65 W when on; less than 1 W, half of 2 W) |
| C1 | Electrolytic capacitor (25 V) | 10 µF |
| C2 | Ceramic capacitor | 0.1 µF (104) |
| — | Power supply | 12 V AC adapter (the IRF520 specifies R<sub>DS(on)</sub> at V<sub>GS</sub> 10 V, so the gate is swung to 10 V or more) |
| — | Instruments and signal source | W1 of the Analog Discovery 3 (0–3.3 V square wave, 10 kHz) and Scope (1+ = IN B, 2+ = gate, 1− and 2− = GND) |

## Values to check

The values in the table are calculated values and LTspice values, not measured. For the DC voltages, stop W1, connect
IN B to 3.3 V (set V+ of the AD3 to 3.3 V) or to GND instead of W1, and measure with a multimeter.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| gate voltage with IN B = 3.3 V | about 11.9 V | 3.3 V logic becomes a 12 V swing (level shifting) |
| drain voltage at that time | 15 mV or less | 54.5 mA × 0.27 Ω. Q1 is fully on |
| drain voltage with IN B = 0 V | 12 V | Q1 is off and no current flows through RL |
| fall of the drain (Rg 100 Ω → 1 kΩ) | about 13 ns → about 120 ns (10–90 %) | the edge time is set almost entirely by the current that can flow into the gate |
| rise of the drain (Rg 100 Ω → 1 kΩ) | about 90 ns → about 310 ns | turning off also discharges through RGS, but the gate voltage is lower, so the current is smaller and it is slower |
| W1 (3.3 V) fed straight to the gate through Rg, without the TC4427 | a unit with V<sub>GS(th)</sub> near 4 V does not turn on | units at the top of the V<sub>GS(th)</sub> spread (2.0–4.0 V) do not switch without a driver |

The switching loss is about ½ × V × I × t per edge. In this circuit it is small,
½ × 12 V × 54.5 mA × 0.1 µs × 2 edges × 10 kHz ≈ 0.7 mW, but with loads above 1 A or in step-down circuits running at
100 kHz (Chapter 5), the edge time turns directly into heat. The power the TC4427 uses to drive the gate is at most
Q<sub>g</sub> × V<sub>DD</sub> × f = 16 nC × 12 V × 10 kHz ≈ 1.9 mW (Q<sub>g</sub> is the maximum in the datasheet).

## Verification with LTspice

Fig. 1 was run in `sim/08-gate-driver.cir`. The TC4427 is a behavioral model (threshold 1.6 V, output resistance 7 Ω),
and the IRF520 is a VDMOS model (V<sub>GS(th)</sub> 3.0 V, capacitances fitted to the datasheet C<sub>iss</sub> 360 pF
and C<sub>rss</sub> 34 pF). Both are assumptions, not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| gate voltage when on (Rg 100 Ω) | about 11.9 V | 11.87 V | Agrees |
| gate voltage when on (Rg 1 kΩ) | about 10.9 V (voltage divider) | 10.90 V | Agrees |
| drain voltage when on | 15 mV or less | 11 mV | Agrees |
| load current when on | 54.5 mA | 54.5 mA | Agrees |
| fall of the drain (Rg 100 Ω / 1 kΩ) | about 13 ns / about 120 ns | 13 ns / 123 ns | The value in the text is the LTspice reading |
| rise of the drain (Rg 100 Ω / 1 kΩ) | about 90 ns / about 310 ns | 94 ns / 313 ns | The value in the text is the LTspice reading |
| direct drive (3.3 V) with V<sub>GS(th)</sub> 2 / 3 / 4 V | the 4 V unit does not turn on | drain 0.02 V / 0.09 V / 12.0 V | Agrees |

</details>

The edge times move by about a factor of 2 depending on how the capacitances are placed in the model (a rough guide).
The ratio between 100 Ω and 1 kΩ (3 to 10 times) comes from the gate current being set by Rg, so it does not depend on
the model.

## Sources

Original work.

See also: [Microchip TC4426/TC4427/TC4428 datasheet](https://ww1.microchip.com/downloads/en/DeviceDoc/20001422G.pdf), [Vishay IRF520 datasheet](https://www.vishay.com/docs/91017/irf520.pdf), [Power MOSFET (Wikipedia)](https://en.wikipedia.org/wiki/Power_MOSFET)
