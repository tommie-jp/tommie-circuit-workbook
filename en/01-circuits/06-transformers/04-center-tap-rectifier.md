---
book: circuits
chapter: 6
id: 6-4
title: Center tap and full-wave rectification
tier: 100
board: BB
source: 自作
ja: ea01e5a13a95f8bc2a96f9b3dde6de08be45f040
---

# 6-4 Center tap and full-wave rectification

The bridge rectifier of 5-1 did full-wave rectification with four diodes. With a transformer whose secondary has a
**center tap** (a wire brought out from the midpoint of the winding), the same full-wave rectification needs only two
diodes. Taking the midpoint as the reference (0 V), the two ends of the winding swing in opposite directions (in opposite
phase), so a different diode conducts in each half period. The current passes through one diode fewer, so the loss is
smaller.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/circuit/04-center-tap-rectifier.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Full-wave rectification, center tap and two diodes
parts:
  V1: sine 2,1.25 2,4 8.5
  V2: sine 2,4 2,7.75 8.5
  D1: diode 3,1.25 5,1.25 1N4001
  D2: diode 3,7.75 5,7.75 1N4001
  C1: ecap 7,3 4,3 1000u
  RL: resistor 4,5 7,5 220
wires:
  - 2,1.25 -- 3,1.25
  - 2,7.75 -- 3,7.75
  - 2,4 -- 4,4
  - 4,3 -- 4,4 -- 4,5
  - 5,1.25 -- 7,1.25 -- 7,3 -- 7,5 -- 7,7.75 -- 5,7.75
style:
  grid: on
  pitch: 1.2
```

</details>

- V1 and V2 are the upper and lower halves of the center-tapped winding. Each is an AC voltage of 6 V RMS (amplitude
  6 × √2 ≈ 8.5 V), and the point between them (column 2, row d in Fig. 1) is the center tap. This is the − side of the
  output
- The two are connected in series, in the same direction (the same phase). Seen from the center tap, the top of V1 and the
  bottom of V2 then swing in opposite directions (in opposite phase). This is exactly how a center-tapped winding behaves
- When the top of V1 is positive, D1 conducts and sends current to the + side of C1. In the next half period the bottom of
  V2 becomes positive and D2 conducts. Only one diode conducts at any time, so the voltage drop is only that of one diode
  (about 0.8 V). The bridge (5-1) always had two in series (1.6 V), so the center-tap type has less loss.
  In exchange, it needs a center-tapped winding
- C1 (1000 µF) smooths, and RL (220 Ω) is the load. They have the same values as in 5-1 so that you can compare.
  The output voltage is lower than in 5-1, however, so the power dissipation differs from 5-1. About 35 mA flows through RL
  all the time, so it dissipates about 0.27 W (= 0.0349² × 220 Ω), too much for a 1/4 W resistor.
  As with RL of 5-1, choose a rating of at least twice the real dissipation, and use a 1 W class resistor

### How to get a center-tapped winding

Small center-tapped transformers (power transformers with a 6 V-0-6 V or 12 V-0-12 V secondary) are on sale, but all of
them have an AC 100 V primary and connect straight to the mains. There is no standard part with a 12 V primary and a
center-tapped secondary that works at low voltages only. Nor do we feed 12 V into the low-voltage winding of a 100 V
transformer: by the turns ratio, nearly 100 V appears on the unused 100 V winding, which is dangerous.

So in this exercise you **connect two AC-output AC adapters in series to make a center tap**.
An AC adapter contains a small transformer with a 100 V primary, and the outlet side is insulated from the output side.
When you plug both adapters into the same outlet (power strip), their primaries are in parallel, and with the secondaries
(outputs) in series you get the same thing as a center-tapped winding. The only side your hands touch is the 6 V output.

| What to prepare | Type and rating |
| --- | --- |
| V1 and V2 | Two AC adapters (AC-AC, with the output marked "AC 6 V"). Same model number, output current rating 200 mA or more. Do not mix them up with DC-output adapters |
| Output connection | Bring out the outputs of both adapters with 2-wire connectors (such as DC jack adapters), and connect one wire of the first adapter to one wire of the second. That point is the center tap |

- Output current rating: in a capacitor-input rectifier, a peaked current larger than the DC load current (35 mA) flows in
  the winding. Allow several times the load current per adapter, and choose one rated 200 mA or more (rough guide)
- **Check the direction (phase)**: even in series, if the two output wires of one adapter are reversed, the two voltages
  cancel each other, and both ends seen from the center tap swing in the same direction. That is not full-wave
  rectification. Before building, put 1− and 2− of the oscilloscope of the Analog Discovery on the center tap, 1+ on the
  end of V1 and 2+ on the end of V2, and see whether the two waves are **opposite** (180° apart). If they are in the same
  direction, swap the two output wires of one adapter
  (turning a plug around in the outlet also swaps them, so check again if you replug after building)
- If you cannot get 6 V AC adapters, two 9 V or 12 V AC adapters can be built the same way.
  In that case, recalculate the values in the table below from amplitude = RMS value × √2. The voltage rating of C1 should
  also be at least twice the peak voltage

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/breadboard/04-center-tap-rectifier.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Full-wave rectifier with two AC adapters
# Top blue rail = center tap (− side of the output). The red rail is not used
board: half
parts:
  V1:
    type: device
    at: top
    label: AC adapter 1 (AC 6V)
    pins: [OUT2, OUT1]
  V2:
    type: device
    at: top
    label: AC adapter 2 (AC 6V)
    pins: [OUT1, OUT2]
  SC:
    type: device
    at: bottom
    label: AD3 Scope + BNC adapter (CH2 AC-coupled)
    pins: [1+, 2+, 1-, 2-]
  D1: diode b8(A) b12(K) 1N4001
  D2: diode d14(A) d12(K) 1N4001
  C1: capacitor/electrolytic a20(+) -t20(-) 1000u v=25V
  RL: resistor/half d20 d24 220
wires:
  - V1.OUT1 -- a8 yellow
  - V2.OUT2 -- a14 yellow
  - V1.OUT2 -- -t1 black
  - V2.OUT1 -- -t12 black
  - c12 -- c20 orange
  - a24 -- -t24 black
  - SC.1+ -- c8 blue
  - SC.2+ -- e20 green
  - SC.1- -- -t26 black
  - SC.2- -- -t27 black
notes:
  - text below: Blue rail is the center tap. Stripes (cathodes) toward column 12
```

</details>

- This exercise uses AC adapters that plug into the mains (AC 100 V), but only **the 6 V output side of the adapters**
  enters the breadboard, within the voltage range of the breadboard (12 V<sub>rms</sub> or less, 20 V<sub>p</sub> or less).
  Wavegen of the AD3 goes up to 5 V amplitude and cannot produce an AC voltage of 8.5 V<sub>p</sub>, so **the power comes from the
  AC adapters, and the AD3 is used only for Scope**
- OUT2 of V1 (adapter 1) and OUT1 of V2 (adapter 2) both go to the top blue rail (two black wires). This is the center tap,
  the − side of the output
- OUT1 of V1 (yellow) goes to the anode of D1 in column 8, and OUT2 of V2 (yellow) to the anode of D2 in column 14. D1 sits
  in columns 8 to 12 and D2 in columns 14 to 12, **both with the cathode (stripe) toward column 12**. Column 12 is
  the + side of the output
- The orange wire `c12 → c20` extends the output to column 20. C1 (1000 µF) stands with + in column 20 and − in the blue
  rail (center tap) (the direction of an electrolytic capacitor). RL (220 Ω, 1 W class) sits in columns 20 to 24, and the
  black wire `a24 → -t24` goes to the center tap
- The DC current through the breadboard is about 35 mA, and even with the peaked current it stays within the 200 mA range
  of one hole
- 1+ (blue) of Scope goes to column 8 of OUT1 of V1 (`c8`), and 2+ (green) to column 20 of the output (`e20`). 1− and 2−
  (black) go to the top blue rail (center tap).
  In this exercise you measure with a BNC adapter on the AD3 (the reason is under "Instrument settings"). The core of a
  BNC cable (one with clips at the end) is 1+ and 2+, and the shield (GND) is 1− and 2−

## Instrument settings

The oscilloscope is Scope of the Analog Discovery 3 (AD3), because this exercise looks at 50/60 Hz waveforms and the
ripple, far below 10 MHz.
CH1 is the end of V1 (AC referred to the center tap), and CH2 the rectified output (to see only the ripple). The trigger
is the rising edge of CH1 at 0 V (drawn with the values of a 50 Hz region).
On CH2 you want to cut off the DC of about 7.5 V. The inputs on the pins of the AD3 itself (the 2×15 header) are DC-coupled
only, and the Offset that cancels DC moves only ±2.5 V at fine scales of 0.5 V/div or less. So put a **BNC adapter** on the
AD3, set the jumper of CH1 to DC and the jumper of CH2 to AC (AC coupling: it cuts components below about 1.6 Hz and passes
the 100 Hz ripple).

| Setting | Value |
| --- | --- |
| Scope CH1 (end of V1, column 8) | DC coupling with the jumper of the BNC adapter, 5 V/div |
| Scope CH2 (output, column 20) | **AC coupling** with the jumper of the BNC adapter, 100 mV/div (the DC of about 7.5 V is removed, and only the ripple shows around the 0 V line) |
| Time | 5 ms/div (2.5 periods of 50 Hz) |
| Trigger | CH1, rising, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/scope/04-center-tap-rectifier.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 End of V1 (CH1), ripple (CH2, AC) — 50 Hz region
time: 5ms/div
trigger: ch1 rising 0V
ch1: {wave: sine 50Hz 8.5V, range: 5V/div}
ch2: {wave: "ch1 | abs | offset -0.8V | clip 0V | peak 220ms | offset -7.55V", range: 100mV/div}
measure: [vpp, freq]
```

</details>

In Fig. 3, CH1 is ±8.5 V (17 Vpp, 3.4 divisions), and CH2 is the 100 Hz ripple with the DC of about 7.5 V removed by AC
coupling. The Vpp of CH2 is the size of the ripple, about 0.31 V as read from the figure.
It is a little smaller than the estimate of 0.35 Vpp (I<sub>dc</sub> / (f × C)) under "Values to check" below, because
the figure takes the discharge time to be shorter than half a period. Read the DC of about 7.5 V with a multimeter, or with
the jumper of CH2 set back to DC.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| V1, V2 | AC adapters (AC output, AC 6 V, 200 mA or more), two in series to make a center tap | 6 V (RMS) × 2 |
| D1, D2 | Rectifier diode | 1N4001 |
| C1 | Electrolytic capacitor (smoothing) | 1000 µF (voltage rating 25 V or more) |
| RL | Resistor (load, 1 W class) | 220 Ω |
| — | Instrument | Scope of the AD3, 1+/2+ (end of V1 and output) |
| — | BNC adapter of the AD3 and two BNC cables (with clips at the end) | Used for the AC coupling of CH2 |

## Values to check

The values in the table are calculated values. The forward voltage of one diode is taken as 0.8 V (the same assumption as
in 5-1).
The mains is 50 Hz in eastern Japan and 60 Hz in western Japan, and the frequency of the ripple (seen in 5-1) changes with
it, so both are calculated.
Ripple frequency f<sub>ripple</sub> = 2 × mains frequency (twice, because it is full-wave).

How to measure: measure the DC voltage across C1 on the DC voltage range of a multimeter. Read the amplitude of one side
and the ripple with the oscilloscope of the Analog Discovery, with 1− on the center tap and 1+ on the end of the winding or
on the + of C1.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Amplitude of one side (V1 or V2) | about 8.5 V (6 V × √2) | The peak of the 6 V (RMS) output of the AC adapter |
| Peak voltage just after rectification (between the output + and the center tap) | about 7.7 V (8.5 V − 0.8 V) | The drop of only one diode (the bridge has two) |
| Load current (rough) | about 35 mA (= 7.7 V / 220 Ω) | The ripple for both frequencies is estimated from this |
| Ripple voltage (50 Hz region, f<sub>ripple</sub> = 100 Hz) | about 0.35 Vpp | I<sub>dc</sub> / (100 Hz × 1000 µF) |
| Ripple voltage (60 Hz region, f<sub>ripple</sub> = 120 Hz) | about 0.29 Vpp | The frequency is higher, so the ripple is slightly smaller |
| DC voltage (average, 50 Hz region) | about 7.53 V (peak − half the ripple) | Higher than the bridge (5-1), because the diode loss is smaller |
| DC voltage (average, 60 Hz region) | about 7.55 V | Same as above |

## Verification with LTspice

In LTspice (1N4001 is the same common model as in 5-1, and V1 and V2 are each 8.5 V<sub>p</sub>), the peak just after
rectification is 7.68 V, the average is 7.53 V at 50 Hz and 7.55 V at 60 Hz, and the load current is 34.2 mA. These agree
with 7.7 V, 7.53 V, 7.55 V and about 35 mA in the table.
The ripple is 0.29 Vpp at 50 Hz and 0.24 Vpp at 60 Hz, smaller than 0.35 V and 0.29 V in the table.
The formula in the table assumes that the discharge lasts a whole period, but in reality charging starts before the peak
and the discharge time is shorter, so the formula is an estimate on the upper side
(as in the LTspice section of 5-1. The deck is `sim/04-center-tap-rectifier.cir`).

## Sources

Original work.

See also: [Rectifier (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/整流回路), [Lessons In Electric Circuits Vol. III, Chapter 3 (Diodes and rectifiers)](https://www.ibiblio.org/kuphaldt/electricCircuits/Semi/SEMI_3.html), [Vishay 1N4001 datasheet](https://www.vishay.com/docs/88503/1n4001.pdf)
