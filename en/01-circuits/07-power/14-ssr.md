---
book: circuits
chapter: 7
id: 7-14
title: Solid-state relay (phototriac)
tier: 200
source: 自作
era: 今
ja: 908bf4e8e8fafff43e0fa58dd7f7fbf35096fc1f
---

# 7-14 Solid-state relay (phototriac)

The relay of 7-1 moves its contacts with the magnetic force of a coil to switch an AC load. The contacts wear, and each
switch makes a spark and a sound.
A **solid-state relay (SSR)** switches AC with a triac (7-13) instead of contacts, and couples its input to its output
with light.

- The input is an LED. When the LED lights, a **phototriac** (a triac fired by light) in the same package turns ON.
  The input and output are electrically isolated (5,000 V<sub>rms</sub> in the MOC3021 documentation), so the AC
  voltage does not reach the microcontroller side
- The current of the phototriac is small (the 1 A peak in the documentation is a value for repeated 1 ms pulses), so it
  is used to fire the gate of an external triac with a sensitive gate (the Z0103MA of 7-13).
  The external triac carries the load current
- Once fired, a triac does not turn off until its current is 0. **Even after the input is turned off, the output stays
  ON until the next zero crossing of the AC (where the voltage and current are 0)**.
  When the input is turned on, it fires at once (the MOC3021 is a type that does not wait for a zero crossing; types
  that wait include the MOC3041)

In this exercise the same 12 V AC adapter and load RL as in 7-13 are used, a 4 Hz square wave from W1 of the AD3 switches
the SSR, and the delay between the input and the load voltage is observed.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/circuit/14-ssr.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Solid-state relay, MOC3021 and Z0103MA (input W1)
parts:
  VCC: vcc 4.4,1.4 5V
  R1: resistor 4.4,1.4 4.4,2.8 180
  U1A: led 4.4,2.8 4.4,4
  Q1: nmos-e 4.4,4.81 2N7000
  W1: square 1.2,5 1.2,6.6 l=$\mathrm{W1}$
  G1: ground 1.2,6.6
  G3: ground 4.4,6.6
  TR1: triac 9.6,2.8 9.6,5.2 Z0103MA
  R2: resistor 12.8,2 12.8,3.2 330
  U1B: triac 12.8,3.2 12.8,4.4
  RGK: resistor 12.8,4.8 12.8,6 1k
  RL: resistor 14,2 15.6,2 220
  M2: voltmeter 14,3.4 15.6,3.4 l=$\mathrm{CH2}$
  V1: sine 17,2 17,6 l=$\mathrm{AC}$
  G4: ground 9.6,6.6
wires:
  - 4.4,4 -- Q1.D
  - Q1.S -- 4.4,6.6
  - 1.2,5 -| Q1.G
  - 9.6,2 -- 9.6,2.8
  - 9.6,2 -- 12.8,2 -- 14,2
  - 15.6,2 -- 17,2
  - 14,2 -- 14,3.4
  - 15.6,2 -- 15.6,3.4
  - 12.8,4.4 -- 12.8,4.8
  - TR1.g |- 12.8,4.8
  - 9.6,5.2 -- 9.6,6
  - 9.6,6 -- 9.6,6.6
  - 9.6,6 -- 12.8,6 -- 17,6
notes:
  - arrow 5.2,3.4 11.4,3.7 red
  - text 7.1,2.9 center: U1 MOC3021 (light link)
  - text 8.8,2.4: MT2
  - text 8.8,5.6: MT1
style:
  grid: on
  pitch: 1.2
```

</details>

- Input: current flows from V+ of the AD3 (5 V) through R1 (180 Ω) into the LED of U1 (U1A), switched by Q1 (2N7000).
  The LED current is (5 − 1.15) V ÷ 180 Ω ≈ 21 mA
  (1.15 V is the typical forward voltage of the LED). The current that reliably fires the LED of the MOC3021,
  I<sub>FT</sub>, is at most 15 mA, and the documentation recommends operating between the maximum I<sub>FT</sub> and
  the absolute maximum of 50 mA
- W1 of the AD3 can supply only about 10 mA, so W1 does not light the LED directly; the current comes from V+ through Q1
  (the same low-side switch as in 7-2 and 7-7)
- Output: the phototriac of U1 (U1B, PIN 6 and PIN 4) passes current from MT2 through R2 (330 Ω) into the gate of TR1.
  RGK (1 kΩ) is the resistor between the gate and MT1; it drains current induced into the gate while U1 is OFF and keeps
  TR1 from firing by mistake. The gate of U1B in the figure is light, and there is no pin to connect
- R2 limits the peak gate current at the moment U1 fires. It fires at the start of each half cycle, once MT2 has risen
  to a few volts, so the peak is a few mA (2.6 mA in LTspice)
- **The figures of this exercise make the common of the AC side (MT1) common with the GND of the AD3**. This lets Scope
  of the AD3 see both sides; a real SSR is used with its input and output isolated.
  Building your own SSR that switches AC 100 V is outside the scope of this textbook

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/breadboard/14-ssr.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 MOC3021 fires Z0103MA (top AC side, bottom input)
board: half
parts:
  U1: dip6 @ e10 MOC3021
  R1: resistor j10 +b10 180
  Q1: transistor h13(D) h14(G) h15(S) 2N7000
  TR1: triac b16(T2) b17(G) b18(T1) Z0103MA cap=above:4,0
  R2: resistor c10 c16 330
  RGK: resistor e17 e21 1k
  RL: resistor d16 d24 220 cap=above
  ADS:
    type: device
    at: top
    label: AD3 (Scope 2)
    pins: [2-, 2+]
  ACA:
    type: device
    at: top
    label: AC adapter 12V (AC output)
    pins: [AC1, AC2]
  ADW:
    type: device
    at: bottom
    label: AD3 (V+, W1, Scope 1)
    pins: [V+, GND, 1-, 1+, W1]
wires:
  - ACA.AC2 -- -t28 black
  - ACA.AC1 -- a24 orange
  - a12 -- a17 orange
  - a18 -- -t18 black
  - a21 -- -t21 black
  - i11 -- i13 white
  - j15 -- -b15 black
  - -t30 -- -b30 black
  - ADS.2+ -- e24 yellow
  - ADS.2- -- e16 green
  - ADW.V+ -- +b6 red
  - ADW.GND -- -b8 black
  - ADW.W1 -- j14 yellow
  - ADW.1+ -- i14 blue
  - ADW.1- -- -b12 black
```

</details>

- U1 (MOC3021, DIP-6) is in columns 10–12, across the gap. The lower row is the input (f10 is PIN 1 A, f11 is PIN 2 K,
  f12 is PIN 3 NC), and the upper row is the output (e10 is PIN 6, e11 is PIN 5 (the pin tied to the substrate inside
  the package; leave it unconnected), e12 is PIN 4).
  Check against the pin order in the documentation (1 anode, 2 cathode, 3 NC, 4 main terminal, 5 substrate, 6 main
  terminal)
- Input side (lower block): the lower + rail is V+ of the AD3 (5 V), and the lower − rail is the GND of the AD3. R1 runs
  from the + rail to PIN 1 (column 10). A white wire runs from PIN 2 (column 11) to the drain of Q1 (column 13).
  Q1 (2N7000) is inserted with its printed face toward the back so that the drain is on the left (D, G, S from the left
  in columns 13, 14 and 15; the same orientation as in 7-2). G (column 14) has W1 (yellow) and 1+ of Scope (blue), and
  S (column 15) goes to the − rail.
  **Check on the real part. The 2007 onsemi figure shows S G D, while the 2022 table shows D G S, and they disagree; the
  pin names in the figures of this book follow the 2007 version (S G D). Check the real part with a multimeter**
- The gate pull-down of Q1 is omitted (because W1 stays connected. When removing W1, turn off V+ first. If V+ is turned
  on with W1 removed, the gate floats and the LED may light)
- Output side (upper block): the upper − rail is one side of the AC (AC2), the MT1 side. TR1 is in columns 16, 17 and 18
  (column 16 T2 = MT2, column 17 G, column 18 T1 = MT1).
  **The pin order of TO-92 triacs differs between manufacturers** (the same caution as in 7-13). Column 18 goes to the
  − rail
- R2 runs from PIN 6 of U1 (column 10) to MT2 (column 16). An orange wire runs from PIN 4 of U1 (column 12) to the gate
  of TR1 (column 17). RGK runs from the gate (column 17) to column 21 (the − rail)
- RL runs from MT2 (column 16) to column 24, and column 24 has one side of the AC (AC1, orange). Put 2+ (yellow) of Scope
  on column 24 (`e24`) and 2− (green) on column 16 (`e16`) to read the voltage across RL differentially
- The upper and lower − rails are tied at column 30 (this makes the AC common and the GND of the AD3 common; see the
  caution under the schematic). This is within the range of the breadboard (steady 12 V, at most 20 V<sub>p</sub>,
  200 mA per hole)

## Instrument settings

The instruments are V+ (the supply of the input LED), W1 (the signal that switches the SSR) and Scope (W1 and the load
voltage) of the Analog Discovery 3.
The delay from turning off the input to the output turning off is seen in the time waveform. V+ of Supplies is 5 V
(21 mA into the LED; within the rough guide for USB power, 1 W across the two rails, 200 mA at 5 V).
W1: Simple, Square, Frequency 4 Hz, Amplitude 2.5 V, Offset 2.5 V (0–5 V), Symmetry 50 % (125 ms ON, 125 ms OFF).
In Scope, put 1+ on the gate of Q1 (W1) and 2+ and 2− across RL, with CH1 at 2 V/div, CH2 at 10 V/div, and 20 ms/div.
Trigger on a rising edge of CH1.
The AC period and the W1 period are not synchronized, so the phase of the load wave in Fig. 3 changes from one capture
to the next.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/scope/14-ssr.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Load (CH2) runs to next zero crossing after W1 off
time: 20ms/div
trigger: ch1 rising 2.5V at -3div
ch1: {wave: pulse 4Hz 2.5V offset 2.5V duty 50%, range: 2V/div, position: 1div}
ch2: {wave: "= 16.97V * sin(2 * pi * 50Hz * t - 0.9425) * step(t) * step(133ms - t) * step(0.9823 - cos(2 * pi * 100Hz * (t - 3ms) - 0.1885))", range: 10V/div, position: -2div}
cursors: [125.5ms, 133.5ms]
measure: [vmax, vmin, freq]
```

</details>

Fig. 3 shows the ideal shape, with the voltage across TR1 while it is on (about 0.8 V) drawn as 0 V. The AC is placed so
that 3 ms, 13 ms, … are zero crossings (for the figure's convenience).

- When W1 goes H at t = 0, TR1 fires at that instant and the AC is applied to the load (the MOC3021 does not wait for a
  zero crossing)
- While ON, it does not fire at the start of each half cycle until MT2 reaches a few volts, so there is a 0.5–0.7 ms gap
  just after each zero crossing (9–12° in phase)
- **Even when W1 goes L at 125 ms (X1 is just after), the load current keeps flowing until the zero crossing at 133 ms (X2
  is just after, at 0 V)**. The delay is anywhere in 0–10 ms (a half cycle at 50 Hz),
  set by the AC phase at the moment the input is turned off. At 60 Hz it is 0–8.3 ms

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Phototriac coupler (DIP-6, does not wait for a zero crossing) | MOC3021 (I<sub>FT</sub> at most 15 mA, V<sub>DRM</sub> 400 V, isolation 5,000 V<sub>rms</sub>) |
| TR1 | Triac (sensitive gate, TO-92) | Z0103MA (same as 7-13) |
| Q1 | N-channel MOSFET | 2N7000 |
| R1 | Resistor (LED current) | 180 Ω (21 mA) |
| R2 | Resistor (limits the gate current) | 330 Ω |
| RGK | Resistor (between the gate and MT1) | 1 kΩ |
| RL | Resistor (load, 2 W) | 220 Ω (0.65 W fully ON) |
| — | Power supply | The input from V+ of the Analog Discovery 3 (5 V, 21 mA). The output from a 12 V AC adapter (a transformer type with AC output; same as 7-13) |
| — | Signal source and instruments | W1 (0–5 V, 4 Hz) and Scope (1+ = gate of Q1, 2+ and 2− = across RL) of the Analog Discovery 3 |

## Values to check

The values in the table are calculated values and LTspice values, not measured (the triac and the phototriac are assumed
models of the same form as in 7-13).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| LED current (voltage across R1 ÷ 180 Ω) | about 21 mA (LTspice 18.5 mA) | More than the 15 mA maximum I<sub>FT</sub> and less than the 50 mA absolute maximum |
| Load voltage while W1 is H (RMS) | about 11.3 V | A little less than 12 V, by the gap after each zero crossing and the drop in TR1 |
| Peak load current while ON | about 73 mA | (17 − 0.8) V ÷ 220 Ω |
| From the zero crossing to firing | 0.5–0.7 ms (9–12°) | It fires when MT2 reaches a few volts and the gate current through R2 and RGK is enough |
| From W1 going L until the load turns off | 0–10 ms (7.7 ms in Fig. 3) | A triac does not turn off until its current is 0 |
| From W1 going H until the load turns on | almost 0 | A type that does not wait for a zero crossing (MOC3021) |
| Resistance between the input (V+ and GND of the AD3) and the AC side (with U1 out of the circuit) | Too large for a multimeter to measure | Coupled by light, electrically isolated |

## Verification with LTspice

Fig. 1 was run in `sim/14-ssr.cir`. TR1 is the same two-thyristor model as in 7-13, and the output of U1 has the same
form, sending 1/10 of the LED current to both pairs (the assumption that light fires it).
The LED and 2N7000 models are also assumptions, not measured. The AC is 12 V RMS at 50 Hz, and W1 is 4 Hz.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| LED current | about 21 mA | 18.5 mA | Close (the forward voltage of the model LED is about 1.3 V, and there is the drop in the 2N7000) |
| Load voltage (RMS while W1 is H) | about 11.3 V | 11.28 V | Agrees |
| Peak load current | about 73 mA | 73.5 mA | Agrees |
| From the zero crossing to firing (positive / negative half cycle) | 0.5–0.7 ms | 0.69 ms (3.65 V) / 0.51 ms (−2.72 V) | The values in the text are the LTspice readings |
| From W1 going L until the load turns off | 7.7 ms in Fig. 3 | 7.65 ms (the current falls below 5 mA at 132.65 ms) | Agrees |
| The instant W1 goes H | fires at once | fires at 250.0 ms (the rising edge of W1), at 13.7 V | Agrees |
| Peak gate current through U1 | a few mA | 2.6 mA | Agrees (within the 1 A of the phototriac) |

</details>

## Sources

Original work.

See also: [Lite-On MOC3020–MOC3023 datasheet](https://datasheets.pl/elementy_czynne/optocouplers/MOC3020.pdf), [Solid-state relay (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ソリッドステートリレー), [Solid-state relay (Wikipedia)](https://en.wikipedia.org/wiki/Solid-state_relay)
