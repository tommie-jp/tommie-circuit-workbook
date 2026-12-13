---
book: etc
chapter: 2
id: 2-5
title: Oscillator and divider — turning a 32.768 kHz crystal into an 8 Hz clock and a one-second TICK
tier: 300
source: 自作
board: [BB, PF]
ja: c65cde0e58ae4ba65dd925164cc3ab61abc0f301
---

# 2-5 Oscillator and divider — turning a 32.768 kHz crystal into an 8 Hz clock and a one-second TICK

> [!WARNING]
> **This exercise has not yet been verified with a real circuit.** The schematic, wiring diagrams, waveforms and numbers were made from the design by calculation and estimate, not built and measured. The load capacitance of the crystal is an estimate from typical values.

In the whole project, this is the first unit of ④ clock of [01-block.md](01-block.md). The 32.768 kHz of the crystal is divided by a CD4040B
into **an 8 Hz clock (CLK)**, and a 74HC163 divides that by 8 to make **a TICK once a second**.
CLK is also the clock of the state machine of [04-state-machine.md](04-state-machine.md).
The seconds counter of [06-seconds.md](06-seconds.md) (2-6) counts TICK, and the whole becomes a clock in [07-clock.md](07-clock.md) (2-7).
The board of this exercise alone puts out an accurate one second made by a crystal.

## Synchronous clock and TICK

In the clock part, **every counter and flip-flop is moved by the rising edge of the 8 Hz CLK**.
CLK is Q12 of the CD4040B in Fig. 1, the same as CLK in [04-state-machine.md](04-state-machine.md).
1 Hz is expressed by another signal, TICK. TICK is H for one clock once every 8 clocks.
Each digit counts only when "the digit below is at its maximum value and TICK has come" (an enable chain).
The gate delays (tens of ns) are negligible compared with 125 ms, so the gate outputs always settle before the next clock.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/05-oscillator.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Oscillator and divider (unit 1)
parts:
  X1: crystal 6,3 16,3 32.768k
  Rf: resistor 6,5 11,5 10M
  U18A: not 9,7 CD4069UB
  Rd: resistor 12,7 16,7 270k
  C1: capacitor 6,9 6,11 18p
  C2: capacitor 16,9 16,11 18p
  GND1: ground 6,11
  GND2: ground 16,11
  U18B: not 17,14.8 CD4069UB
  U19: dip16 26,16 CD4040B r180
  GND3: ground 23.8,18.6
  CLK: port 32,17.68 out
  U20: ic 13,27 74HC163
  VCC: vcc 10,27 5V
  GND4: ground 9.4,25.5 r90
  VCC: vcc 9.4,27.75 5V
  CLK: port 9.4,28.5 in
  VCC: vcc 12.5,23.6 5V
  LDD: port 16.6,24.7 in
  GND5: ground 13,29.6
  TICK: port 16.6,28 out
  U46A: nor 31,25
  TICK: port 27.5,24.25 in
  RS: port 27.5,25.75 in
  LDD: port 34,25 out
wires:
  - 6,7 -- U18A.in
  - 6,7 -- 6,5
  - 6,5 -- 6,3
  - 6,7 -- 6,9
  - U18A.out -- 11,7
  - 11,7 -- 11,5
  - 11,7 -- 12,7
  - 16,7 -- 16,3
  - 16,7 -- 16,9
  - 11,7 -- 11,14.8
  - 11,14.8 -- U18B.in
  - U18B.out -| U19.CLOCK
  - U19.R -| 23.8,15.28
  - 23.8,15.28 -- 23.8,18.6
  - U19.Q12 -| 32,17.68
  - U20.D -| 10,27
  - U20.A -| 10.5,25.5
  - U20.B -| 10.5,26
  - U20.C -| 10.5,26.5
  - 10.5,25.5 -- 10.5,26
  - 10.5,26 -- 10.5,26.5
  - 10.5,25.5 -- 9.4,25.5
  - U20.ENP -| 10.5,27.5
  - U20.ENT -| 10.5,28
  - 10.5,27.5 -- 10.5,27.75
  - 10.5,27.75 -- 10.5,28
  - 10.5,27.75 -- 9.4,27.75
  - U20.CLK -| 9.4,28.5
  - 12.5,24.2 -| U20.VCC
  - 13,24.2 -| U20.CLR
  - 12.5,24.2 -- 13,24.2
  - 12.5,24.2 -- 12.5,23.6
  - U20.LOAD |- 16.6,24.7
  - 13,29.6 -| U20.GND
  - U20.RCO -| 16.6,28
  - 27.5,24.25 |- U46A.a
  - 27.5,25.75 |- U46A.b
  - U46A.out -- 34,25
notes:
  - text 24,12 small left: U19 CD4040B (divide by 4096)  PIN 16 +5V, PIN 8 GND
  - text 10,16.8 small left: U18 CD4069UB  PIN 14 +5V, PIN 7 GND
  - text 14.5,23.1 small left: U20 74HC163 (divide by 8)
  - text 29.9,24.4 tiny center: "2"
  - text 29.9,25.6 tiny center: "3"
  - text 31.7,24.6 tiny center: "1"
  - text 4,32.5 small left: PIN 14 of the 74HC02 is +5V, PIN 7 is GND
style:
  pitch: 1
```

</details>

- The crystal X1 (32.768 kHz) and the first inverter of the CD4069UB, U18A, make a Pierce oscillator circuit. R<sub>f</sub> (10 MΩ) joins the input and output of the inverter and sets the operating point; R<sub>d</sub> (270 kΩ) limits the power applied to the crystal. C1 and C2 (18 pF) and the stray capacitance of the board form the load capacitance of the crystal.
- The second inverter, U18B, shapes it into a square wave (CK32) and feeds the CD4040B (U19). The CD4040B counts on falling edges, and Q12 gives 32768 ÷ 4096 = **8 Hz**. This is CLK. R of U19 is connected to GND, so it is never reset.
- U20 (74HC163) divides 8 Hz by 8 to make TICK. The data input is 8 (only D at +5 V). It counts 8 to 15, and RCO is H only during 15. That is TICK, and the next clock returns it to 8. LOAD is LDD, which also loads 8 when RS is H.
- **RS comes from the window check of 2-7** (the on-the-hour pulse returns U20 to 8). When building this exercise alone, connect RS to GND (on the breadboard, the RS wire of the lower box of Fig. 2 to the − rail).

## Wiring diagram

The highest frequency of the circuit on the breadboard is the 32.768 kHz of the oscillator, within the rough guide for a breadboard of 3 MHz or less.
The supply is 5 V and the current a few mA (estimate). The ICs and parts do not fit in 30 columns, so it uses a full breadboard.
Insert 0.1 µF beside the supply of each IC (not drawn in the figure). Run the supply and GND to both the top and bottom rails.
After the breadboard figure, a perfboard figure of the same circuit (Fig. 2b) is added. It shows the layout and wiring seen from the component side, with the wires run on the solder side.
The check notices that unused output pins are not connected are turned off, because the build is correct that way (`style: check: off`).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/05-oscillator.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Oscillator and divider on a breadboard (unit 1)
board: full
parts:
  PS:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  XT:
    type: device
    at: top
    label: Links (top)
    pins: [TICK]
  XB:
    type: device
    at: bottom
    label: Links (bottom)
    pins: [CLK, RS]
  U18: dip14 @ e28 CD4069UB
  U19: dip16 @ e37 CD4040B
  U20: dip16 @ e47 74HC163
  U46: dip14 @ e56 74HC02
  X1: crystal/cylinder c6 c10 32.768k
  Rf: resistor b10 b13 10M
  Rd: resistor e6 e13 270k
  C2: capacitor/ceramic a6 -t6 18p
  C1: capacitor/ceramic a10 -t10 18p
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t1 black
  - +t2 -- +b2 red
  - -t2 -- -b2 black
  - XT.TICK -- a48 green
  - XB.CLK -- j37 pink
  - XB.RS -- j58 brown
  - j47 -- +b47 red
  - j52 -- +b52 red
  - j53 -- +b53 red
  - a28 -- +t28 red
  - a37 -- +t37 red
  - a47 -- +t47 red
  - a53 -- +t53 red
  - a56 -- +t56 red
  - j32 -- -b32 black
  - j34 -- -b34 black
  - j44 -- -b44 black
  - j49 -- -b49 black
  - j50 -- -b50 black
  - j51 -- -b51 black
  - j54 -- -b54 black
  - j60 -- -b60 black
  - j61 -- -b61 black
  - j62 -- -b62 black
  - a29 -- -t29 black
  - a31 -- -t31 black
  - a33 -- -t33 black
  - a42 -- -t42 black
  - a58 -- -t58 black
  - a59 -- -t59 black
  - a61 -- -t61 black
  - a62 -- -t62 black
  - e35 -- f35 orange
  - e55 -- f55 yellow
  - e46 -- f46 green
  - e5 -- f5 blue
  - e14 -- f14 purple
  - e15 -- f15 white
  - g14 -- g28 purple
  - h15 -- h29 white
  - g37 -- g48 pink
  - h46 -- h57 green
  - d35 -- d43 orange
  - g31 -- g35 orange
  - d10 -- d14 purple
  - d46 -- d48 green
  - c13 -- c15 white
  - i13 -- i15 white
  - d54 -- d55 yellow
  - g55 -- g56 yellow
  - d5 -- d6 blue
  - g5 -- g6 blue
  - g29 -- g30 white
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/05-oscillator.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
title: Fig. 2b Oscillator and divider on a perfboard (unit 1)
board:
  size: 15x9cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
points:
  TICK: ak21
  CLK: z18
  RS: av18
  VCC: a24
  GND: a12
parts:
  U18: dip14 q21 CD4069UB
  U19: dip16 z21 CD4040B
  U20: dip16 aj21 74HC163
  U46: dip14 at21 74HC02
  X1: crystal/cylinder d17 g17
  C2: capacitor/ceramic b17 b14 18p
  C1: capacitor/ceramic i16 i14 18p
  Rf: resistor k16 o16 10M
  Rd: resistor k14 o14 270k
wires:
  - r22 -- r21 black
  - r22 -- t22 black
  - t22 -- v22 black
  - t22 -- t21 black
  - v22 -- v21 black
  - v22 -- x22 black
  - x22 -- x18 black
  - ae22 -- ae21 black
  - ae22 -- ah22 black
  - ah22 -- ah18 black
  - aw22 -- aw21 black
  - aw22 -- ay22 black
  - ay22 -- ay21 black
  - av21 -- aw21 black
  - ay21 -- az21 black
  - az21 -- ba21 black
  - ba21 -- ba18 black
  - u18 -- u17 black
  - w18 -- w17 black
  - w18 -- x18 black
  - ag18 -- ag12 black
  - ag18 -- ah18 black
  - al18 -- am18 black
  - al18 -- al12 black
  - am18 -- an18 black
  - aq18 -- aq12 black
  - ax18 -- ay18 black
  - ax18 -- ax12 black
  - ay18 -- az18 black
  - az18 -- ba18 black
  - u17 -- w17 black
  - w17 -- w12 black
  - b14 -- b12 black
  - i14 -- i12 black
  - GND -- b12 black
  - b12 -- i12 black
  - i12 -- w12 black
  - w12 -- ag12 black
  - ag12 -- al12 black
  - al12 -- aq12 black
  - aq12 -- ax12 black
  - ax12 -- bb12 black
  - VCC -- q24 red
  - q24 -- q21 red
  - q24 -- z24 red
  - z24 -- z21 red
  - z24 -- aj24 red
  - aj24 -- at24 red
  - aj24 -- aj21 red
  - at24 -- bb24 red
  - at24 -- at22 red
  - ap22 -- ap21 red
  - ap22 -- at22 red
  - at22 -- at21 red
  - aj21 -- aj18 red
  - ap21 -- ap18 red
  - ao18 -- ap18 red
  - k18 -- q18 blue
  - k18 -- k16 blue
  - g17 -- g16 blue
  - g16 -- i16 blue
  - i16 -- k16 blue
  - b17 -- d17 orange
  - d17 -- d13 orange
  - k14 -- k13 orange
  - d13 -- k13 orange
  - r18 -- s18 green
  - r18 -- r16 green
  - o16 -- r16 green
  - o16 -- o14 green
  - y23 -- y16 purple
  - y23 -- af23 purple
  - af23 -- af21 purple
  - t18 -- t16 purple
  - t16 -- y16 purple
  - CLK -- z17 yellow
  - ak18 -- ak17 yellow
  - z17 -- ak17 yellow
  - aq21 -- ar21 pink
  - ar21 -- ar18 pink
  - ar18 -- at18 pink
  - ak23 -- bb23 brown
  - ak23 -- TICK brown
  - bb23 -- bb17 brown
  - au18 -- au17 brown
  - au17 -- bb17 brown
style:
  check: off
notes:
  - mark ak21 yellow
  - mark z18 yellow
  - mark av18 yellow
  - parts
```

</details>

Fig. 2b builds the same circuit as Fig. 2 above on a perfboard. The four ICs of the oscillator and divider (U18, U19, U20, U46) and the five parts around the crystal are placed in one row on a 15×9 cm (54 columns × 33 rows) perfboard. The 5×7 cm and 7×9 cm boards do not fit, because four ICs in one row need about 50 holes.

- The supply (red) runs in the strip along the top edge (row 24), GND (black) in the strip along the bottom edge (row 12). From the VCC of each IC (top-left pin) a branch goes up, and from GND (bottom-right pin) a branch goes down, in the one column right beside the IC.
- On U20 (74HC163), D and ENP (pins 6 and 7), which connect to +5 V, sit between C (pin 5) and GND (pin 8), which connect to GND. Joining them outside would cross the + and GND wires, so CLR (pin 1) and VCC (pin 16), and ENP (pin 7) and ENT (pin 10), are joined by short wires running under the body on the solder side (pins of the same IC). D and ENP are neighboring pins joined by a short wire.
- There are no crossings between signals and none between + and GND. The only remaining crossings are where a signal crosses a supply branch, and the side drawn with a half circle is made with insulated wire.
- The yellow dots are signal pins that leave the perfboard. Solder a wire directly to that pin. The names of the signals are in the next table (the names are not written in the figure). They are the same signals as the upper and lower boxes (links to other boards) of the breadboard figure.
- Unused output pins (most of the Q outputs of the CD4040B and so on) are not connected anywhere.

| Signal | Marked pin |
| --- | --- |
| TICK | pin 15 RCO of U20 |
| CLK | pin 1 Q12 of U19 |
| RS | 3 of U46 |

- Around the crystal X1, the parts are gathered at the left end and wired to pins 1, 2 and 3 of U18. C1 and C2 connect to the bottom GND strip. The wire from C1 down to the strip crosses the wire going to R<sub>d</sub>.
- The shorter the wires of the oscillator part, the better. Long wires change the oscillation frequency through stray capacitance, and the clock drifts.

## Instrument settings

The instrument is the Analog Discovery 3 (AD3). The 32.768 kHz of the oscillator and the 8 Hz clock are both within the range of the AD3 oscilloscope.

| Instrument | Setting |
| --- | --- |
| Supplies | V+ at 5 V |
| Scope (Fig. 3) | CH1 = XOUT (PIN 2 of U18), CH2 = CK32 (PIN 4 of U18). 10 µs/div, trigger on the rising edge of CH1 |
| Scope (Fig. 4) | CH1 = CLK (Q12 of U19), CH2 = TICK (RCO of U20). 125 ms/div, trigger on the rising edge of CH2 |

The next figures are **the expected screens calculated from the design**, not measured.

### Waveform of the crystal oscillator

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/scope/05-oscillator-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Crystal oscillator waveform (XOUT, CK32, guess)
time: 10us/div
trigger: ch1 rising 2.5V
ch1: sine 32.768kHz 2.2V offset 2.5V
ch2: square 32.768kHz 2.5V offset 2.5V phase 180deg
cursors: [0, 30.52us]
measure: [freq, vpp, avg]
```

</details>

| Where to look | Value to check | Reading by check |
| --- | --- | --- |
| frequency of CH1 (XOUT, PIN 2 of U18) | 32.768 kHz | 32.77 kHz |
| amplitude of CH1 | assumed value 4.4 Vpp. Centered near 2.5 V | Vpp 4.40 V, Avg 2.50 V |
| CH2 (CK32, PIN 4 of U18) | a square wave between 0 V and 5 V, frequency 32.768 kHz | Vpp 5.00 V, 32.77 kHz |
| cursors | one period = 1 ÷ 32.768 kHz = 30.52 µs | ΔX (Δ is delta) 30.52 µs (32.77 kHz) |

- **Measure the frequency on CK32 (PIN 4)**. A probe on XOUT adds its capacitance (about 10 pF) to the load capacitance, and the frequency shifts by a few ppm or more. On XOUT, look only at the shape.
- The CH1 amplitude of 4.4 Vpp is an assumed value, not measured. If the oscillation is weak, make Rd smaller; if it is too strong, make it larger.

### The 8 Hz clock and TICK

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/scope/05-oscillator-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 8 Hz CLK and 1 Hz TICK (guess)
time: 125ms/div
trigger: ch2 rising 2.5V
ch1: square 8Hz 2.5V offset 2.5V
ch2: pulse 1Hz 2.5V offset 2.5V duty 12.5%
cursors: [31.25ms, 156.25ms]
measure: [freq, duty]
```

</details>

| Where to look | Value to check | Reading by check |
| --- | --- | --- |
| CH1 (CLK) | 8 Hz, duty cycle 50 % | 8.000 Hz, 50.0 % |
| CH2 (TICK) | 1 Hz, duty cycle 12.5 % (125 ms) | 1.000 Hz, 12.5 % |
| cursor X1 (31.25 ms) | both CLK and TICK H | CH1 5.00 V, CH2 5.00 V |
| cursor X2 (156.3 ms) | CLK H, TICK L | CH1 5.00 V, CH2 0 V |
| ΔX | 125 ms = 1 ÷ 8 Hz | 125.0 ms (8.000 Hz) |

### Drift of the crystal

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/graph/05-oscillator.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 Crystal frequency drift with temperature (typical)
x: Temperature °C -10..50
y:
  - Deviation ppm
  - Daily drift s
lines:
  Deviation ppm: -0.034 * (x - 25)^2
  Daily drift s: -0.034 * (x - 25)^2 * 0.0864
notes:
  - mark 0
  - mark 25
  - mark 45
```

</details>

| Where to look | Value to check | Reading by check |
| --- | --- | --- |
| 25 °C | drift 0 | 0 ppm, 0 s |
| 0 °C | − 0.034 ppm/°C² × (25 °C)² | − 21.3 ppm, − 1.84 s/day |
| 45 °C | − 0.034 ppm/°C² × (20 °C)² | − 13.6 ppm, − 1.18 s/day |

- A 32.768 kHz tuning-fork crystal is fastest near 25 °C and slows as the temperature moves away (a parabola). The coefficient − 0.034 ppm/°C² is a typical value; check the specification of the real part.
- 1 ppm is 0.0864 seconds a day. 20 ppm drifts about 1.7 seconds a day, 0.07 seconds an hour. That is small enough against the ±30 second window on the hour, and the clock is reset every hour, so the drift does not accumulate.

## Values to check (rough guide)

| Item | Value | Basis |
| --- | --- | --- |
| load capacitance of the crystal | about 12 pF | 9 pF of C1 and C2 = 18 pF in series + 3 pF stray capacitance (assumed). The crystal is assumed to be 12.5 pF |
| series resistor R<sub>d</sub> | 270 kΩ | matched to the reactance of C2, 1 ÷ (2π (π is pi) × 32768 Hz × 18 pF) = 270 kΩ |
| CLK | 8 Hz | 32768 ÷ 4096 |
| TICK | 1 Hz, H for 125 ms (one clock) | 8 Hz divided by 8 |

- If it does not oscillate, try C1 and C2 from 12 pF to 22 pF and R<sub>d</sub> from 100 kΩ to 470 kΩ. Using a buffered 74HC04 in place of the CD4069UB can make the oscillation unstable.
- Always connect the inputs of the unused gates of the 74HC02 (U46) to GND. Left floating, they raise the supply current and make the operation unstable.

## Parts

| Part | Quantity | Note |
| --- | --- | --- |
| 32.768 kHz crystal (X1) | 1 | assumed load capacitance 12.5 pF |
| CD4069UB | 1 | U18. Choose UB (unbuffered). Used for the crystal oscillator |
| CD4040B | 1 | U19. A 74HC4040 also works |
| 74HC163 | 1 | U20 (divide by 8) |
| 74HC02 | 1 | U46 (2-input NOR). Only one gate is used. The same type as the 74HC02 of the window check in 2-7 |
| resistor 10 MΩ | 1 | R<sub>f</sub> |
| resistor 270 kΩ | 1 | R<sub>d</sub> |
| ceramic capacitor 18 pF | 2 | C1, C2 (E12) |
| 0.1 µF ceramic capacitor | 4 | beside the supply of each IC |

## Verification with LTspice

The divider logic is out of scope for SPICE. The analog values and the division ratios were checked with `sim/05-oscillator.cir` (not measured).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| load capacitance of the crystal (two 18 pF in series) | assumed 12.5 pF | 9 pF + stray capacitance about 3.5 pF | Agrees |
| 8 Hz | 32768 / 4096 | 8 Hz | Agrees |
| frequency and H length of TICK | 1 Hz, 125 ms | 1 Hz, 0.125 s | Agrees |

</details>

## Sources

Original work. See also: [TI CD4069UB datasheet (SCHS054E)](https://www.ti.com/lit/ds/symlink/cd4069ub.pdf),
[TI CD4040B datasheet (SCHS030D)](https://www.ti.com/lit/ds/symlink/cd4040b.pdf),
[TI SN74HC163 datasheet (SCLS298D)](https://www.ti.com/lit/ds/symlink/sn74hc163.pdf).

- The temperature coefficient of the crystal (− 0.034 ppm/°C²) and the load capacitance are typical values; check the specification of the crystal you use
