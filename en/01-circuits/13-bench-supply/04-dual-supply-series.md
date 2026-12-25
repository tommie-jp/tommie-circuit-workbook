---
book: circuits
chapter: 13
id: 13-4
title: Making a ± supply — two channels in series and where to put GND
tier: 200
source: 自作
ja: ea7c2758416180c13a0df8ff9ce818477206e80f
---

# 13-4 Making a ± supply — two channels in series and where to put GND

A dual-supply op amp (such as the TL072) needs two supplies, +5 V and −5 V, and a GND in the middle. With a bench
power supply that has two outputs, you only need to **connect the − of output A to the + of output B and call that
junction GND**. The + of A becomes +5 V and the − of B becomes −5 V.

The outputs of a bench power supply normally float both from earth (the earth of the outlet) and from each other (in
13-1 to 13-3, too, the − of the channel was called GND). Because they float, the two can be stacked in series, and you
decide yourself which point to call GND. Keep the chosen GND to a single point in the circuit.

- **The correct way**: − of A = + of B = GND. Seen from the circuit there are three lines: +5 V, 0 V and −5 V
- **An easy mistake**: connecting the − of B as if it were GND. Then the supply seen from the circuit is 0 V, +5 V and
  +10 V, and the + input of the inverting amplifier (meant to go to GND) is at the same voltage as V− of the op amp.
  The input of the TL072 works only from 1.5–3 V above V− (datasheet values; they differ between versions), so the
  output does not come out correctly
- On some bench power supplies the − of the two outputs are tied together inside (models with a common −). Such a
  model cannot be put in series. Check the manual for an "independent outputs" or "series operation" entry

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/circuit/04-dual-supply-series.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Outputs A and B in series, +5 V and -5 V, GND between
parts:
  V1: vsource 2,2 2,5 5 l=$\mathrm{A}$
  V2: vsource 2,5 2,8 5 l=$\mathrm{B}$
  C1: capacitor 4,2 4,5 0.1u
  C2: capacitor 4,5 4,8 0.1u
  VP: port 5,2 out
  VN: port 5,8 out
  G1: ground 4,5
  W1: sine 7,4 7,7 l=$\mathrm{W1}$
  G2: ground 7,7
  RIN: resistor 9,4 11,4 10k
  U1A: opamp 13,4.35 +down TL072
  RF: resistor 11,2.5 15,2.5 20k
  G3: ground 11.5,5.5
  M1: voltmeter 8.5,4 8.5,7 l=$\mathrm{CH1}$
  M2: voltmeter 16,4.35 16,7 l=$\mathrm{CH2}$
  G4: ground 8.5,7
  G5: ground 16,7
wires:
  - 2,2 -- 4,2 -- 5,2
  - 2,8 -- 4,8 -- 5,8
  - 2,5 -- 4,5
  - 11,4 -| U1A.-
  - 11,2.5 -- 11,4
  - U1A.out -- 15,4.35 -- 16,4.35
  - 15,2.5 -- 15,4.35
  - 11.5,5.5 |- U1A.+
  - 7,4 -- 8.5,4 -- 9,4
style:
  grid: on
  pitch: 1.2
spice:
  U1A: vp=5 vn=-5
```

</details>

- A and B are the two outputs of the bench power supply (both 5.0 V, current limit 50 mA). VP (+5 V) goes to pin 8
  (VCC+) of the TL072 and VN (−5 V) to pin 4 (VCC−)
- C1 and C2 (0.1 µF) are decoupling capacitors right next to the TL072, one between +5 V and GND and one between GND
  and −5 V
- U1A is the first circuit of the TL072, an inverting amplifier with RIN (10 kΩ) and RF (20 kΩ) (gain −2). The input
  is W1 of the AD3 (1 kHz, 1 Vpp)
- CH1 is the input and CH2 the output

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/breadboard/04-dual-supply-series.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Top red +5 V, top blue GND, bottom blue -5 V
board: half
parts:
  PSU:
    type: device
    at: top
    label: Bench supply (A and B both 5.0 V, limit 50 mA)
    pins: [B-, A+, A-, B+]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (W1 and Scope)
    pins: [1+, W1, 2+, 1-, GND, 2-]
  U1: dip8 @ e10 TL072
  C1: capacitor +t7 -t7 0.1uF
  C2: capacitor i23 -b24 0.1uF
  RIN: resistor g2 g11 10k
  RF: resistor i3 i11 20k
wires:
  - PSU.A+ -- +t2 red
  - PSU.A- -- -t3 black
  - PSU.B+ -- -t5 black
  - PSU.B- -- -b1 blue
  - a10 -- +t10 red
  - j13 -- -b13 blue
  - -t20 -- a20 black
  - e20 -- f20 black
  - g12 -- g20 black
  - h10 -- h3 orange
  - a13 -- -t13 black
  - c11 -- c12 white
  - AD.W1 -- j2 yellow
  - AD.1+ -- i2 yellow
  - AD.2+ -- j10 green
  - AD.1- -- i20 black
  - h20 -- h23 black
  - AD.2- -- j23 black
  - AD.GND -- j20 black
```

</details>

- A+ (red) of the bench power supply goes to the top red rail, and A− and B+ (black) to the top blue rail. These two
  black wires are the "junction = GND". B− (blue) goes to the bottom blue rail (−5 V)
- The −5 V wire and the bottom rail are blue, GND is black and +5 V is red. The bottom blue rail is −5 V, not GND, so
  do not mix them up
- Pin 8 (`e10`) of the TL072 (columns 10–13) goes to +5 V and pin 4 (`f13`) to −5 V (`j13`). C1 is between the top
  rails, and C2 between column 23 (GND) and the −5 V rail
- GND comes down from the top blue rail on column 20 to the lower block (`a20`, `e20`–`f20`), goes to 1IN+ (pin 3)
  through `g20`–`g12`, and to column 23 through `h20`–`h23`
- The second circuit is not used: 2IN+ (pin 5) goes to GND, and 2IN− and 2OUT (pins 6 and 7) are joined by a short
  white wire
- RIN (`g2`–`g11`) goes from input column 2 to 1IN− (column 11), RF (`i3`–`i11`) from 1IN− to column 3, and the orange
  wire (`h3`–`h10`) brings it back to 1OUT (column 10)
- W1 and 1+ of the AD3 are on column 2, and 2+ on 1OUT (`j10`). 1−, 2− and the GND of the AD3 are on GND columns 20
  and 23

The current through the breadboard is a few mA, within the range of the breadboard.

## Instrument settings

The power comes from the two outputs of the bench power supply (the subject of this exercise). The Supplies of the
AD3 can also give ±5 V, but here you learn how to make a ± supply with the bench power supply. The AD3 is used only
for Wavegen and Scope.

1. With the bench power supply output off, set both A and B to 5.0 V with a current limit of 50 mA. Connect the series
   wire (A− to B+) first, then connect the circuit
2. Turn the output on and check +5 V and −5 V from GND with a multimeter (A+ at +5.0 V, B− at −5.0 V). If they come out
   the other way, A and B are swapped
3. Set W1 to a sine wave, 1 kHz, amplitude 0.5 V (1 Vpp). Set Scope to 500 mV/div for both CH1 and CH2, time base
   200 µs/div, and trigger on a rising edge of CH1 at 0 V

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/scope/04-dual-supply-series.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 TL072 on ±5 V, 1 Vpp in (CH1), 2 Vpp inverted (CH2)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1Vpp, range: 500mV/div}
ch2: {wave: ch1 | gain -2, range: 500mV/div}
measure: [vpp, avg, freq]
```

</details>

Fig. 3 is the ideal (calculated) screen. CH2 is 2 Vpp, twice CH1, with peaks and troughs swapped. The average is 0 V:
the output swings equally above and below GND.
This "output that swings around 0 V" is what a single supply cannot give, and it is the point of making a dual supply.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Dual op amp (DIP-8) | TL072 (the newer TL072H works from ±2.25 V; the tables for the older part are values at ±15 V) |
| RIN | Resistor (1/4 W) | 10 kΩ |
| RF | Resistor (1/4 W) | 20 kΩ |
| C1, C2 | Ceramic capacitor (104) | 0.1 µF |
| — | Power supply | The two outputs of the bench power supply (A and B both 5.0 V, current limit 50 mA) in series. This is an exercise of this chapter, so the bench power supply makes it |
| — | Instruments | Wavegen (W1) and Scope of the AD3 (CH1 = input, CH2 = output) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| between A+ and GND, and between B− and GND (multimeter) | +5.0 V and −5.0 V | the junction becomes GND |
| between A+ and B− | 10.0 V | the sum of the two outputs |
| output (CH2) | 2.00 Vpp, average 0 V, opposite in direction to the input | the TL072 works correctly on ±5 V |
| current display of the bench power supply (A and B) | both about 2.8 mA (two circuits of the TL072; 1.4 mA per circuit is the datasheet typical) | the same current flows in both outputs. If only one is large, suspect the wiring |
| B− connected to GND (by mistake) | the output is not a 2 Vpp sine wave | the + input is at V−, outside the working input range |

- The current limit (50 mA) is insurance against wiring mistakes. In a ± supply circuit, the +5 V and −5 V wires
  touching makes a 10 V short
- With a heavy load on the op amp output, the currents of A and B are no longer equal (current flows from A when the
  output is positive and from B when it is negative)

## Verification with LTspice

`sim/04-dual-supply-series.cir` runs Fig. 1 for 10 ms. A and B are ideal 5 V sources in series, and the TL072 is the
same general-purpose model as in the 04-opamps exercises (assumption: GBW 3 MHz, output reaches to 1.5 V inside the
supplies). The current of the TL072 itself is put in as a 2.8 mA current source (two circuits at 1.4 mA each, an
assumption from the datasheet typical).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| between A+ and B− | 10.0 V | 10.0 V | Agrees |
| output swing | 2.00 Vpp | 1.998 Vpp | Agrees |
| output average | 0 V | 0.02 mV | Agrees |
| direction of input and output | opposite | the input rising through 0 V and the output falling through 0 V are at the same time (5.000 ms) | Agrees |
| currents of A and B | about 2.8 mA | 2.80 mA and 2.80 mA (the value put into the model) | As assumed in the model |

</details>

The wrong GND (B− as GND) is not checked, because the model op amp has no input range. It is written as what follows
from the input range in the datasheet.

## Sources

Original work.

See also: [TI TL072 datasheet](https://www.ti.com/lit/ds/symlink/tl072.pdf), [Regulated power supply (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/安定化電源), [Operational amplifier (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/オペアンプ)
