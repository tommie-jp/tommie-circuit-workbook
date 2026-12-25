---
book: circuits
chapter: 5
id: 5-7
title: Charge pump — negative voltage with a 555
tier: 100
board: BB
source: 自作
ja: 882136e629f4dd2f9756f690b15939ac422250cb
---

# 5-7 Charge pump — negative voltage with a 555

From a single +9 V supply, make a **negative voltage** (about −7 V) that is lower than GND.
A circuit that reshapes a voltage with only capacitors and diodes, using no coil, is called a **charge pump**.
The square wave of a 555 pumps charge from capacitor to capacitor and makes a voltage on the minus side that the power
supply does not have. It is a circuit for light loads, used for the negative supply of an op-amp (the ± supply of
Chapter 4) or when you want to shift a reference voltage a little to the minus side.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/circuit/07-charge-pump-negative.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 555 charge pump (negative voltage)
parts:
  V1: vsource 3,2 gnd 9
  vcc: vcc 3,2 9V
  G1: ground gnd
  U1: ic 10,7 NE555
  vcc: vcc 6,3 9V
  Ra: resistor 6,3 6,5 1k
  Rb: resistor 6,6.5 6,8.5 4k7
  C1: capacitor 8,8.5 8,10.5 10n
  GC1: ground 8,10.5
  vcc: vcc 10,3 9V
  GU1: ground 10,10.5
  Cc: capacitor 11,9 11,10.5 10n
  GCc: ground 11,10.5
  Cp: capacitor 12,7 14,7 1u
  D1: diode 14,7 14,10.5 1N4148
  GD1: ground 14,10.5
  D2: diode 16,7 14,7 1N4148
  Co: ecap 16,10.5 16,7 10u
  GCo: ground 16,10.5
  RL: resistor 18,7 18,10.5 1k
  GRL: ground 18,10.5
points:
  gnd: 3,5
wires:
  - U1.VCC |- 10,3
  - 10,3 -- 10.5,3
  - U1.RESET |- 10.5,3
  - 6,5 -- 6,6.5
  - U1.DISCH -| 6,6.5
  - U1.THRES -| 8,7
  - U1.TRIG -| 8,7.5
  - 8,7 -- 8,8.5
  - 6,8.5 -- 8,8.5
  - U1.GND |- 10,10.5
  - U1.CONT |- 10.5,9
  - 10.5,9 -- 11,9
  - U1.OUT -| 12,7
  - 16,7 -- 18,7
style:
  grid: on
```

</details>

- The 555 is in the same astable connection as in 3-2. The square wave (0 to 9 V) on PIN 3 (OUT) pushes and pulls the
  pump capacitor Cp (1 µF (microfarad))
- While OUT is High, D1 holds the right side of Cp (the midpoint of D1 and D2) at around +0.6 V and charges Cp to about
  (9 − 0.6) V. When OUT falls Low, the voltage across Cp stays as it is, so the midpoint is pulled down to about −8.4 V.
  At this moment D2 conducts and draws charge out of Co (the capacitor that stores the output charge).
  Each time this repeats, the voltage of Co goes a little deeper negative
- The no-load output voltage is, in theory, −(V<sub>CC</sub> − 2 × the forward voltage of a diode) ≈ −(9 − 2 × 0.6) = −7.8 V.
  Ending up shallower than V<sub>CC</sub> by two diodes (about 1.2 V) cannot be avoided
- When RL (the load) is connected, the output gets shallower still, because the charge Cp can carry in one period is
  limited. It is a method for light loads that cannot deliver a large current

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/breadboard/07-charge-pump-negative.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Build on a breadboard
# Upper red rail = +9V, blue rail = GND. Lower blue rail = GND (joined by the wire at the left end), lower red rail = +9V (for RESET)
board: half
parts:
  BAT:
    type: device
    at: top
    label: 9 V supply (006P battery or adapter)
    pins: [+9V, GND]
  SC:
    type: device
    at: bottom
    label: AD3 Scope + BNC adapter (CH2 AC coupled)
    pins: [1+, 1-, 2-, 2+]
  U1: dip8 @ e10 NE555
  Ra: resistor a11 +t11 1k cap=below:0.5,0
  Rb: resistor b11 b17 4.7k
  C1: capacitor d17 d20 10n
  Cc: capacitor a13 -t13 10n cap=below:1,0
  Cp: capacitor h18 h22 1u
  D1: diode i22(A) -b22(K) 1N4148
  D2: diode g26(A) g22(K) 1N4148
  Co: capacitor/electrolytic -b26(+) i26(-) 10u v=16V
  RL: resistor i30 -b30 1k
wires:
  - BAT.+9V -- +t1 red
  - BAT.GND -- -t2 black
  - +t1 -- +b1 red
  - -t2 -- -b2 black
  - +t10 -- a10 red
  - j10 -- -b10 black
  - j13 -- +b13 red
  - c12 -- c17 orange
  - g11 -- d12 orange
  - g12 -- g18 yellow
  - h26 -- h30 blue
  - a20 -- -t20 black
  - SC.1+ -- h12 orange
  - SC.2+ -- j26 green
  - SC.1- -- -b15 black
  - SC.2- -- -b16 black
notes:
  - text below: Upper red rail +9V, blue rail GND. Lower red rail +9V (for PIN 4), blue rail GND
```

</details>

- The supply is a 9 V battery (006P) or an adapter. **Supplies on the AD3 goes only up to ±5 V and cannot deliver 9 V**, so 9 V comes from a separate supply and the AD3 is used only for Scope. 9 V is within the range of the breadboard (12 V or less continuous). The current through the breadboard is about 10 mA for the 555 and about 7 mA for the load, within the 200 mA range
- PIN 8 (column 10) of the 555 (U1) goes to +9 V by `+t10 → a10`, PIN 1 (column 10) to GND by `j10 → -b10`, and PIN 4 (RESET, column 13) by `j13 → +b13` to the lower red rail (+9 V, carried from the upper red rail by the wire at the left end)
- Astable connection: Ra (1 kΩ (kilohm)) is plugged in standing from +9 V to PIN 7 (column 11). Rb (4.7 kΩ) spans from column 11 of PIN 7 to column 17, and the orange wire `c12 → c17` connects it to PIN 6 (column 12). PIN 2 (column 11) and PIN 6 (column 12) are joined by the orange wire `g11 → d12`. C1 (10 nF) sits in columns 17 to 20 and goes to GND by the black wire `a20 → -t20`. Cc (10 nF) is plugged in standing from PIN 5 (column 13) to GND
- Pump section: the yellow wire `g12 → g18` extends PIN 3 (OUT, column 12) to column 18, where Cp (1 µF, columns 18 to 22) is plugged in. Column 22 is the midpoint of D1 and D2 in Fig. 1. D1 runs from column 22 (anode) to the lower blue rail (GND, cathode), and D2 from column 26 of the output (anode) to column 22 (cathode). **Mind the direction of the stripe (cathode) on D1 and D2**
- Co (10 µF) has its + in GND (the lower blue rail) and its − in column 26 of the output (`i26`) (the direction of the electrolytic capacitor). RL (1 kΩ) is plugged in standing from column 30 to GND and connects to the output by the blue wire `h26 → h30`
- 1+ (orange) of Scope goes to PIN 3 (`h12`), 2+ (green) to the output (`j26`), and 1− and 2− (black) to the lower blue rail (GND).
  This exercise measures with a BNC adapter fitted to the AD3 (the reason is in "Instrument settings"). The center of the BNC cable (one with clips on the end) is 1+ or 2+,
  and the shield (GND) is 1− or 2−

## Instrument settings

Use Scope on the Analog Discovery 3 (AD3) as the oscilloscope. The exercise looks at a 13.8 kHz square wave and ripple, far below 10 MHz.
CH1 watches the output of the 555 (0 to 9 V) with DC coupling. CH2 watches the small ripple riding on the −7.3 V output, so it uses **AC coupling**, which cuts DC.
The inputs on the pins of the AD3 itself (the 2×15 header) are DC coupled only, and the Offset that cancels DC can move only up to ±2.5 V on the fine scales of 0.5 V/div and below.
So fit a **BNC adapter** to the AD3 and set the CH1 jumper to DC and the CH2 jumper to AC (AC coupling cuts components below about 1.6 Hz).

| Setting | Value |
| --- | --- |
| Scope CH1 (PIN 3, column 12) | DC coupling with the jumper on the BNC adapter, 2 V/div |
| Scope CH2 (output, column 26) | AC coupling with the jumper on the BNC adapter, 20 mV/div |
| Time | 20 µs/div (about 3 periods of 13.8 kHz) |
| Trigger | CH1, rising edge, 4.5 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/scope/07-charge-pump-negative.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 PIN 3 (CH1) and output ripple (CH2, AC), guide
time: 20us/div
trigger: ch1 rising 4.5V
ch1: {wave: square 13.8kHz 4.5V offset 4.5V, range: 2V/div}
ch2: {wave: triangle 13.8kHz 53mVpp, range: 20mV/div}
measure: [vpp, freq]
```

</details>

CH1 in Fig. 3 is 0 to 9 V (9 Vpp, 4.5 divisions at 2 V/div), with a frequency of about 13.8 kHz. The Measurements at the bottom of the screen, Vpp 9.00 V and 13.80 kHz (CH1) and 53.0 mV (CH2), also agree with the table. CH2 is a 53 mVpp wobble: the calculated value in the table of values to check (about 53 mV) is drawn as a triangle wave **as a rough guide**
(the real shape is a sawtooth that includes jumps at the moments Cp carries charge, and its size changes with the diodes used and the High voltage of the 555 output).
With DC coupling, CH2 looks like a straight line at about −7.3 V and the wobble cannot be read. With AC coupling it becomes a wobble around 0 V, as in Fig. 3.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Timer IC | NE555 |
| Ra | Resistor | 1 kΩ |
| Rb | Resistor | 4.7 kΩ |
| C1 | Ceramic capacitor (timing) | 10 nF |
| Cc | Ceramic capacitor (noise suppression on CONT) | 10 nF |
| Cp | Ceramic capacitor (pump) | 1 µF |
| D1, D2 | Diode | 1N4148 |
| Co | Electrolytic capacitor (output smoothing) | 10 µF |
| RL | Resistor (load) | 1 kΩ |
| — | Instruments | Scope 1+ / 2+ of the AD3 (PIN 3 and the output). A multimeter for the DC voltage |
| — | BNC adapter for the AD3 and two BNC cables (with clips on the end) | Used for the AC coupling of CH2 |
| — | Power supply | 9 V (006P battery or adapter). A charge pump's output is shallower by two diodes (about 1.2 V). With the default 5 V the negative voltage is too shallow to use well as the negative supply of an op-amp, so 9 V is used to get a negative voltage of practical depth |

## Values to check

The values in the table are calculated values, taking the High of OUT as 9 V. The two equations are:

- Frequency f = 1.44 / ((Ra + 2Rb) × C1) (the same equation as the 555 astable of 3-2)
- Rough guide to the output impedance (an equivalent series resistance that shows how much the output voltage drops under load) R<sub>out</sub> ≈ 1 / (f × Cp)

On a real NE555 the High of OUT is often about 1.5 V below the supply. The output voltage then becomes even shallower than in the table.
Measure the voltage with the multimeter's DC voltage range, with the + lead on the output (the − of Co) and the − lead on GND (it shows a negative value).
Watch the frequency and the ripple on the Analog Discovery oscilloscope (1+ on PIN 3 or the output, 1− on GND).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Frequency at PIN 3 (OUT) | about 13.8 kHz | 1.44 / ((1 k + 9.4 k) × 10 nF) |
| Output voltage (no load) | about −7.8 V (calculated value) | −(9 V − 2 × 0.6 V). The measured value may be a little shallower because of the diode characteristics |
| Output voltage (RL = 1 kΩ) | about −7.3 V (calculated value) | −7.8 V × 1 k / (1 k + 72). Shallower by the voltage divider of the output impedance (about 72 Ω = 1 / (13.8 kHz × 1 µF)) and RL |
| Current in RL | about 7.3 mA | 7.3 V ÷ 1 kΩ |
| Output ripple | about 53 mV (calculated value) | Current in RL × period ÷ Co = 7.3 mA × 72 µs ÷ 10 µF |

The larger Cp or the frequency, the more current you can draw, but the output current of the 555 itself
(up to about 200 mA) and its heating set the upper limit. If you need a negative voltage at more than tens of mA,
a dedicated IC (ICL7660, covered in 5-16) is more stable.

## Verification with LTspice

In LTspice (the 555 is a behavioral model that switches at 2/3 and 1/3 VCC, the OUT output stage is 10 Ω, and the 1N4148 is a common model; not measured),
the frequency is 13.75 kHz, which agrees with the 13.8 kHz of the table. The output with RL = 1 kΩ is −7.10 V (7.1 mA), a little shallower than the −7.3 V (7.3 mA) of the table.
This is because the 10 Ω of the OUT output stage and the drop of the 1N4148 while current flows count for more than the estimate in the table (R<sub>out</sub> = 72 Ω).
The ripple is 30 mVpp, smaller than the 53 mV of the table. The equation in the table assumes that Co discharges over a whole period,
but in reality Co does not discharge while Cp is carrying charge, so the discharge time is shorter (the table is an estimate on the high side).
The no-load output is −8.1 V, deeper than the −7.8 V estimated with 0.6 V, because at small currents the drop of the 1N4148 falls to about 0.4 V.
With an NE555 whose OUT High is 1.5 V below the supply, the output with RL = 1 kΩ becomes as shallow as −5.7 V
(the deck is `sim/07-charge-pump-negative.cir`).

## Sources

Original work.

See also: [Charge pump (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/チャージポンプ), [TI NE555 datasheet](https://www.ti.com/lit/ds/symlink/ne555.pdf), [Vishay 1N4148 datasheet](https://www.vishay.com/docs/81857/1n4148.pdf)
