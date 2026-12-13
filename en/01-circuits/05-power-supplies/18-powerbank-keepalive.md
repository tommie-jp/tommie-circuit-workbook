---
book: circuits
chapter: 5
id: 5-18
title: Keeping a power bank from switching off — dummy load and intermittent pulses
tier: 100
source: 自作
board: BB
era: 今
ja: a9f4fbb77535cf9a7b0c918f8117bd2e697df257
---

# 5-18 Keeping a power bank from switching off — dummy load and intermittent pulses

When a power bank supplies a circuit that draws little current (a single LED, a microcontroller in standby and so on), its output may stop within a few tens of seconds.
The mechanism that switches it off by itself when a smartphone has finished charging mistakes the light load for "charging finished".
The threshold and the time differ between models. The IP5306, one of the ICs for power banks, stops when the load stays below 45 mA for 32 seconds.

In this exercise you first add a resistor to raise the current (dummy load) and measure the threshold of your own battery.
Next you calculate that most of that current is wasted, and replace it with **intermittent pulses** from a 555 that pass current for only about 0.9 seconds every about 11 seconds.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/circuit/18-powerbank-keepalive.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 555 drives RL (50 Ω) for about 0.9 s every 11 s
parts:
  J1: usb-c 2,2.63
  vcc: vcc 4,2 5V
  Rled: resistor 4,2 4,3 1k
  Dled: led 4,3 4,4 red
  G1: ground gnd
  U1: ic 10,7 NE555
  vcc: vcc 6,3 5V
  Ra: resistor 6,3 6,5 10k
  Rb: resistor 6,6.5 6,8.5 150k
  D1: diode 4,6 4,8.5 1N4148
  C1: ecap 8,8.5 8,10.5 100u
  GC1: ground 8,10.5
  vcc: vcc 10,3 5V
  GU1: ground 10,10.5
  Cc: capacitor 11,9 11,10.5 10n
  GCc: ground 11,10.5
  R1: resistor 12,7 14,7 270
  Q1: npn 15,7
  GQ1: ground 15,8.5
  vcc: vcc 15,3 5V
  RL1: resistor 15,3 15,5.5 100
  RL2: resistor 17,3 17,5.5 100
  M1: voltmeter 19,3 19,5.5 l=$\mathrm{CH2}$
points:
  gnd: 3,4
wires:
  - J1.VBUS -| 4,2
  - J1.GND -| gnd
  - gnd -- 4,4
  - U1.VCC |- 10,3
  - 10,3 -- 10.5,3
  - U1.RESET |- 10.5,3
  - 6,5 -- 6,6.5
  - U1.DISCH -| 6,6.5
  - 4,6 -- 6,6
  - 4,8.5 -- 6,8.5
  - U1.THRES -| 8,7
  - U1.TRIG -| 8,7.5
  - 8,7 -- 8,8.5
  - 6,8.5 -- 8,8.5
  - U1.GND |- 10,10.5
  - U1.CONT |- 10.5,9
  - 10.5,9 -- 11,9
  - U1.OUT -| 12,7
  - 14,7 -- Q1.B
  - Q1.C |- 15,5.5
  - Q1.E |- 15,8.5
  - 15,3 -- 17,3 -- 19,3
  - 15,5.5 -- 17,5.5 -- 19,5.5
style:
  grid: on
```

</details>

- J1 is the USB Type-C connector for the power bank. Rled (1 kΩ (kilohms)) and Dled stand in for "a circuit that draws little current" and pass only about 3 mA.
  When the output of the battery stops, Dled goes out, so you can see by eye that it has stopped
- RL1 and RL2 (100 Ω, 1/2 W) in parallel, 50 Ω, are the dummy load. Only while Q1 (2SC1815) is ON does 5 V ÷ 50 Ω ≈ 100 mA flow.
  Each one takes 0.25 W, half its rating, so they do not burn out even if the 555 stops and Q1 stays ON.
  A single 47 Ω, 1/4 W resistor would take 0.53 W and burn out
- The 555 is the same astable connection as in 3-2 with D1 added. C1 (100 µF (microfarads)) charges quickly, because D1 bypasses Rb and the current passes only through Ra (10 kΩ),
  and discharges slowly through Rb (150 kΩ). OUT is High only while charging, so short pulses come out at long intervals
- R1 (270 Ω) sets the base current of Q1 to about 9 mA. It is matched to the condition under which the 2SC1815 datasheet gives the saturation voltage (I<sub>C</sub> 100 mA, I<sub>B</sub> 10 mA)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/breadboard/18-powerbank-keepalive.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (power is the 5 V of a power bank)
board: half
parts:
  J1: usb-c/female e3 e4 e5 e6
  U1: dip8 @ e10 NE555
  Ra: resistor a11 +t11 10k cap=right
  Cc: capacitor a13 -t13 10n cap=right
  Rb: resistor b11 b18 150k cap=above:2,0
  D1: diode c11(A) c18(K) 1N4148 cap=right
  C1: capacitor/electrolytic a18(+) -t18(-) 100u v=16V cap=right
  R1: resistor i12 i19 270
  Q1: transistor f21(E) f20(C) f19(B) 2SC1815 cap=above
  RL1: resistor/half g20 g26 100 cap=above
  RL2: resistor/half i20 i26 100
  Rled: resistor a24 +t24 1k cap=right
  Dled: led c24(A) c26(K) red i=3mA vf=2.0V
  SC:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope only)
    pins: [GND, 1+, 1-, 2-, 2+]
wires:
  - a3 -- -t3 black
  - a6 -- +t6 red
  - +t28 -- +b28 red
  - -t29 -- -b29 black
  - +t10 -- a10 red
  - j10 -- -b10 black
  - j13 -- +b13 red
  - d12 -- d18 orange
  - e18 -- f18 orange
  - h11 -- h18 orange
  - j21 -- -b21 black
  - j26 -- +b26 red
  - a26 -- -t26 black
  - SC.GND -- -b8 black
  - SC.1+ -- j12 orange
  - SC.1- -- -b14 black
  - SC.2- -- j20 green
  - SC.2+ -- h26 blue
```

</details>

- J1 is a USB-C power breakout module. If you connect with a C-to-C cable, choose one with 5.1 kΩ pull-downs on CC (5-4).
  The power bank itself is the subject, so Supplies of the AD3 is not used
- At most about 110 mA flows, at 5 V and 0.1 Hz or less, which is within the range of the breadboard (200 mA or less)
- Column 18 is the + side of C1. In the upper block Rb, D1 and PIN 6 (orange wire `d12 → d18`) meet there, and `e18 → f18` crosses the gap and connects to PIN 2 (`h11 → h18`).
  Point the stripe (cathode) of D1 toward column 18
- Q1 has B, C, E from the left (columns 19, 20, 21). With its flat face (printed face) toward you, the 2SC1815 has E, C, B from the left, so **plug it in with the flat face toward the gap (away from you)**
  (the D shape in the figure does not show the direction. Match it by pin names)
- The 2+ (blue) of Scope goes to +5 V (`h26`), and 2− (green) to the collector of Q1 (`j20`). GND (black) also goes to the lower blue rail. The inputs of the AD3 are differential, so the voltage across RL can be measured directly

## Instrument settings

| Setting | Value |
| --- | --- |
| Scope CH1 (PIN 3, column 12) | 1 V/div |
| Scope CH2 (across RL) | 2 V/div |
| Time | 2 s/div |
| Trigger | CH1, rising edge, 1.5 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/scope/18-powerbank-keepalive.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 PIN 3 pulse (CH1) and voltage across RL (CH2)
time: 2s/div
trigger: ch1 rising 1.5V at -4div
ch1: {wave: pulse 0.0884Hz 1.75V offset 1.75V duty 7.86%, range: 1V/div, position: 0.3div}
ch2: {wave: pulse 0.0884Hz 2.4V offset 2.4V duty 7.86%, range: 2V/div, position: -3div}
cursors: [0, 889ms]
measure: [vmax, period, duty]
```

</details>

Fig. 3 is drawn from calculated values. The height of CH2, 4.8 V, divided by 50 Ω gives 96 mA, the pulse current.
The first pulse after power-on is long, because C1 charges from 0 V. Read from the second pulse on.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Timer IC | NE555 |
| Ra / Rb | Resistor | 10 kΩ / 150 kΩ |
| D1 | Diode | 1N4148 |
| C1 | Electrolytic capacitor | 100 µF, 16 V |
| Cc | Ceramic capacitor | 10 nF |
| R1 | Resistor | 270 Ω |
| Q1 | NPN transistor | 2SC1815 |
| RL1, RL2 | Resistor (1/2 W) | 100 Ω |
| Rled / Dled | Resistor / red LED | 1 kΩ |
| J1 | USB-C power breakout module | — |
| — | Power supply | Power bank (5 V). **Do not use it with a setting that puts out more than 5 V by USB PD or QC** |
| — | Instrument | Scope of the AD3, a clock |

## Values to check

### Step 1: measure the threshold with a dummy load

Before plugging in U1, connect the collector of Q1 (`f20`) to the lower blue rail (GND) with a wire. Current keeps flowing in RL.
Time how long it takes for Dled to go out in the following 3 cases (if it has not gone out after 2 minutes, write "does not stop").

| Load | Current | What it tells you |
| --- | --- | --- |
| RL1 and RL2 removed | about 3 mA | The time until it stops, T<sub>off</sub> |
| RL1 only | about 53 mA | Whether 50 mA is enough |
| RL1 and RL2 | about 103 mA | Whether 100 mA is enough |

If it no longer stops at 100 mA, this alone does the job. But it keeps throwing away 5 V × 0.1 A = 0.5 W.
A 10000 mAh (3.7 V) battery can deliver about 5900 mAh at 5 V (an estimate with a conversion efficiency of 80 %), so
at 103 mA it is empty in about 57 hours. The circuit uses 3 mA, and the remaining 97 % becomes heat in the resistors.

### Step 2: switch to intermittent pulses

Remove the wire of step 1 and plug in U1. If Dled stays on past T<sub>off</sub>, it works.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Pulse width (High of CH1) | about 0.89 s | Ra × C1 × ln((V<sub>CC</sub> − V<sub>F</sub> − V<sub>CC</sub>/3) ÷ (V<sub>CC</sub> − V<sub>F</sub> − 2V<sub>CC</sub>/3)), with V<sub>F</sub> of D1 taken as 0.5 V |
| Period | about 11.3 s | Width + 0.693 × Rb × C1 (10.4 s). Make it half of T<sub>off</sub> or less |
| Across RL (High of CH2) | about 4.8 V | 5 V − the saturation voltage of Q1. ÷ 50 Ω gives about 96 mA |
| Average current in RL | about 7.6 mA | 96 mA × 0.89 s ÷ 11.3 s |
| Average current of the whole | about 15 mA (estimate) | RL 7.6 + base of Q1 0.7 + NE555 itself about 3 + Ra 0.5 + Dled 3 |

The average current falls from 103 mA to about 15 mA, and the same battery lasts about 7 times as long.
The tolerance of the capacitance of C1 (±20 %) and its leakage current shift the period by 20 to 30 %. It is fine as long as it is well short of T<sub>off</sub>.

If it stops, try in this order: shorten the period (Rb to 100 kΩ), lengthen the width (Ra to 20 kΩ), raise the current (three RL in parallel).
The 5 V wobbles by a few tens of mV at every pulse, so watch for noise when it shares a supply with a receiver or a small-signal amplifier.

## Commercial products

Boards that do the same job are sold. Use one when you would rather not build it, or when you want it small.
None of them is sure to work with every battery, so choose one that fits the threshold and T<sub>off</sub> you measured in step 1.

| Product | Load | Period |
| --- | --- | --- |
| [USBload2](https://github.com/akita11/USBload) (EdelWorks; [Switch Science](https://www.switch-science.com/products/6463)) | 100 to 400 mA (in 100 mA steps; select by bridging pads with solder) | choose from about 8, 12, 16, 24 seconds |
| [Battery eco-cancel board (V2)](https://www.switch-science.com/products/10211) (TKJ Seisakusho) | about 75 mA or about 150 mA | about 0.7 seconds every about 40 seconds (cannot be changed on the finished product) |
| [Power Bank KeepAlive (Adjustable)](https://thepihut.com/products/power-bank-keepalive-adjustable) (The Pi Hut, UK) | 3 steps, about 100, 145, 170 mA | 555 pulses (the same method as this exercise) |

The description of USBload2 says to choose a period a little shorter than the time until the battery stops, and to raise the current step by step if it stops at 100 mA. This is the same way of thinking as steps 1 and 2.

## Verification with LTspice

In LTspice (the 555 is a behavioral model that switches at 2/3 and 1/3 V<sub>CC</sub>, the High of OUT is 1.5 V below the supply, and Q1 is an assumed model; not measured),
the pulse width is 0.889 s, the period 11.31 s, the saturation voltage of Q1 0.20 V, the current in RL 96 mA, the base current 8.7 mA and the average current in RL 7.6 mA, which agree with the table
(the deck is `sim/18-powerbank-keepalive.cir`). LTspice cannot check that the battery does not stop. **Not measured on hardware.**

## Sources

Original work.

See also: [Power bank (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/モバイルバッテリー), [INJOINIC IP5306 datasheet](https://electrokit.com/upload/quick/12/91/662c_IP5306.pdf), [TI NE555 datasheet](https://www.ti.com/lit/ds/symlink/ne555.pdf), [Vishay 1N4148 datasheet](https://www.vishay.com/docs/81857/1n4148.pdf)
