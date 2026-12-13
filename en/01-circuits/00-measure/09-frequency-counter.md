---
book: circuits
chapter: 0
id: 0-9
title: Frequency Counter (CMOS)
tier: 200
source: 自作
board: BB
ja: d3d6fa605e67efc61d214dc6f4b34a727606648f
---

# 0-9 Frequency Counter (CMOS)

Frequency is "how many times something repeats in one second". So if you **open a gate for exactly one second and count the pulses that arrive during it**, the count itself is the frequency (Hz).
This is the principle of a frequency counter. The frequency range of a multimeter and Freq in Measurements of the AD3 Scope also measure on the same idea, though the details differ.

A frequency counter needs three things.

1. **An accurate second** — made by oscillating a 32.768 kHz crystal (2 to the 15th power Hz), the same as in a clock, and dividing by 2 again and again
2. **A gate** — an AND gate that passes the pulses being measured only during that one second
3. **A counting part** — a counter that counts in decimal (BCD). It is reset to 0 at the moment the gate opens

In this exercise you build a frequency counter that counts two digits (0 to 99 Hz) with four 74HC ICs. The count is read with the Logic (logic analyzer) of the AD3 as two digits of BCD (binary-coded decimal).
The pulses to be measured come from W1 of the AD3 Wavegen, so you can check whether the reading matches the W1 setting.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/circuit/09-frequency-counter.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 CMOS frequency counter, 1 s gate from crystal 2 Hz
parts:
  U1: ic 8,12 74HC4060
  VCC: vcc 8,8.6 5V
  G1: ground 8,16.6
  RF: resistor 4,3 11,3 10M
  X1: crystal 4,5 6,5 32.768k
  RS: resistor 6,5 11,5 220k
  C1: capacitor 2,9 2,11 22p
  C2: capacitor 6,6 6,7.5 22p
  G2: ground 2,11
  G3: ground 6,7.5
  U2: ic 15,15 74HC393
  VCC: vcc 15,11.6 5V
  G4: ground 15,19.6
  U3A: and 20,13.8 74HC08
  IN: port 18,10 in
  U4: dip16 26,15 74HC390
  VCC: vcc 28,13 5V
  G5: ground 24.4,17.2
  C3: capacitor 18.5,15 18.5,17 1n
  R3: resistor 18.5,17 18.5,19 10k
  G6: ground 18.5,19
  D1: diode 20.5,19 20.5,17
  G7: ground 20.5,19
wires:
  - U1.VCC |- 8,8.6
  - U1.GND |- 8,16.6
  - U1.CLR |- 8,16.6
  - 4,3 -- 4,5
  - 4,5 -- 4,9
  - 4,9 -- 2,9
  - 4,9 |- U1.CLKI
  - 6,5 -- 6,6
  - 11,3 -- 11,5
  - 11,5 |- U1./CLKO
  - U1.QN -- U2.1CLK
  - U2.VCC |- 15,11.6
  - U2.GND |- 15,19.6
  - U2.1CLR |- 15,19.6
  - U2.2CLR |- 15,19.6
  - U2.2CLK -| 13,19.6
  - 13,19.6 -- 15,19.6
  - U2.1QB -| 18.5,15
  - U3A.b -| 18.5,15
  - 18,10 |- U3A.a
  - U3A.out -- U4.1CLKA
  - 18.5,17 -- 20.5,17
  - 20.5,17 -- 23,17
  - 23,17 |- U4.1CLR
  - 23,17 -- 23,18.6
  - 23,18.6 -- 28.4,18.6
  - 28.4,18.6 |- U4.2CLR
  - U4.1QA -| 24.2,15
  - 24.2,15 -- U4.1CLKB
  - U4.2QA -| 27.8,15.4
  - 27.8,15.4 -- U4.2CLKB
  - U4.1QD -| 23.8,18
  - 23.8,18 -- 29,18
  - 29,18 |- U4.2CLKA
  - U4.GND -| 24.4,17.2
  - U4.VCC -| 28,13
notes:
  - text 29.5,16 left: 1QA-1QD, 2QA-2QD to AD3 DIO
  - text 16.9,13.6: G
  - text 22.5,17.4: RST
style:
  grid: on
  pitch: 1.2
```

</details>

- **Crystal oscillation (the inverter inside `U1` 74HC4060, `X1`, `RF`, `RS`, `C1`, `C2`)**: `RF` (10 MΩ) biases the inverter into amplification, and the crystal `X1` with `C1` and `C2` (22 pF) feeds back only 32.768 kHz, so it oscillates (Pierce type).
  `RS` (220 kΩ) limits the power applied to the crystal. The part values are a rough guide often used for oscillating a 32.768 kHz crystal
- **Division**: the 14 divide-by-2 stages of the 74HC4060 give **2 Hz** at QN (the 14th stage), 32768 / 2<sup>14</sup>. 1QA of `U2` (74HC393) gives 1 Hz and 1QB gives **0.5 Hz**.
  The 0.5 Hz square wave is **H for 1 s and L for 1 s**, and it becomes the gate G
- **Gate** (`U3A`, one section of the 74HC08): only during the 1 s that G is H does it pass IN (the pulses being measured) to `U4`. During the 1 s of L it stops, and the count is held so it can be read
- **Counting part** (`U4`, 74HC390): two decimal counters connected in cascade for two digits. 1CLKA counts on the falling edge, and connecting 1QA to 1CLKB makes the first digit a 0–9 BCD (1QA to 1QD).
  1QD falls when the digit goes from 9 to 0, so it is sent to the second digit (2CLKA)
- **Reset to 0** (`C3`, `R3`, `D1`): at the moment G rises, `C3` (1 nF) and `R3` (10 kΩ) differentiate it into a pulse (RST) about 3 µs long, which goes to CLR of the 74HC390 (H resets to 0).
  On the falling edge of G, RST swings negative, so `D1` (Schottky, 1N5819) clamps it at −0.3 V
- **Power**: every IC runs on 5 V (V+ of the AD3). Pin 14 (VCC) and pin 7 (GND) of the 74HC08 (`U3A`) and the inputs of its three unused sections (to GND) are not drawn. CLR of the 74HC4060, and 1CLR, 2CLR and 2CLK of the 74HC393 go to GND

**How to read it**: the count finished during the 1 s that G is H is the frequency of IN (Hz). Set W1 to 37 Hz and 37 can be read during the 1 s of L.
With two digits it goes up to 99 Hz (at 100 Hz it wraps back to 00). For more digits, connect another 74HC390.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/breadboard/09-frequency-counter.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 74HC4060, 393, 08, 390 from left on a full breadboard
board: full
parts-list: symbols
parts:
  U1: dip16 @ e5 74HC4060
  U2: dip14 @ e18 74HC393
  U3: dip14 @ e30 74HC08
  U4: dip16 @ e46 74HC390
  C1: capacitor/ceramic a10 -t10 22p
  RF: resistor b10 b13 10M
  RS: resistor c13 c15 220k
  X1: crystal/cylinder d15 d10 32.768k cap=below:2,0
  C2: capacitor/ceramic a15 -t15 22p
  C3: capacitor/ceramic i38 i41 1n
  R3: resistor j41 -b41 10k
  D1: schottky -b43 j43 1N5819
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (supply, DIO4-7)
    pins: [V+, GND, DIO4, DIO5, DIO6, DIO7]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (DIO8, W1, Scope, DIO0-3)
    pins: [DIO8, W1, 1+, 1-, 2+, 2-, DIO0, DIO1, DIO2, DIO3]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t4 -- -b4 black
  - a5 -- +t5 red
  - j12 -- -b12 black
  - a9 -- -t9 black
  - a11 -- a13 orange
  - h7 -- h18 green
  - a18 -- +t18 red
  - j24 -- -b24 black
  - j19 -- -b19 black
  - a19 -- -t19 black
  - a20 -- -t20 black
  - i21 -- i31 white
  - AD1.DIO8 -- j21 white
  - a30 -- +t30 red
  - j36 -- -b36 black
  - j33 -- -b33 black
  - j34 -- -b34 black
  - a31 -- -t31 black
  - a32 -- -t32 black
  - a34 -- -t34 black
  - a35 -- -t35 black
  - AD1.W1 -- j27 yellow
  - g27 -- g28 yellow
  - h28 -- h30 yellow
  - AD1.1+ -- j28 yellow
  - AD1.1- -- -b30 black
  - h32 -- h46 orange
  - g31 -- g38 white
  - AD1.2+ -- j38 white
  - AD1.2- -- -b39 black
  - g41 -- g43 purple
  - i43 -- i47 purple
  - e43 -- f43 purple
  - c43 -- c48 purple
  - a46 -- +t46 red
  - j53 -- -b53 black
  - g48 -- g49 blue
  - AD1.DIO0 -- j48 blue
  - AD1.DIO1 -- j50 blue
  - AD1.DIO2 -- j51 blue
  - g52 -- g55 green
  - e55 -- f55 green
  - b47 -- b55 green
  - AD1.DIO3 -- j52 blue
  - c49 -- c50 blue
  - AD.DIO4 -- a49 blue
  - AD.DIO5 -- a51 blue
  - AD.DIO6 -- a52 blue
  - AD.DIO7 -- a53 blue
```

</details>

From the left: `U1` 74HC4060 (columns 5 to 12), `U2` 74HC393 (columns 18 to 24), `U3` 74HC08 (columns 30 to 36) and `U4` 74HC390 (columns 46 to 53). All have the notch to the left, with pin 1 at the lower left.

- **Power**: V+ (5 V) to the top + rail and GND to the top − rail. The top and bottom − rails are joined at column 4 (the bottom + rail is not used). VCC of each IC goes to the + rail and GND to the − rail.
  If your full breadboard has rails that are split in the middle (around columns 31 to 32), bridge the split with a wire
- **Crystal (above columns 10 to 15)**: column 10 is CLKI (pin 11), columns 11 and 13 are /CLKO (pin 10; joined by the orange wire), and column 15 is between the crystal and `RS` (the C2 point in Fig. 1). `C1` and `C2` are plugged vertically into the − rail
- **Division**: QN (pin 3, below column 7) goes with the green wire to 1CLK of the 74HC393 (below column 18). 1QB (below column 21) is G; the white wire takes it to 1B of the 74HC08 (below column 31) and on to column 38
- **Gate**: W1 (yellow) goes from column 27 to column 28 and column 30, to 1A of the 74HC08 (below column 30). 1Y (below column 32) goes with the orange wire to 1CLKA of the 74HC390 (below column 46)
- **Reset (below columns 38 to 43)**: `C3` goes from G (column 38) to column 41 (RST), and `R3` and `D1` go from columns 41 and 43 to the bottom − rail. The purple wire takes RST to 1CLR (below column 47) and across to the upper block, to 2CLR (above column 48)
- **Counting part**: short wires join 1QA (below column 48) to 1CLKB (below column 49), and 2QA (above column 49) to 2CLKB (above column 50). 1QD (below column 52) goes with the green wire around column 55 to 2CLKA (above column 47)
- **Readout wires**: DIO0 to 3 (the lower AD3) are 1QA, 1QB, 1QC, 1QD, DIO4 to 7 (the upper AD3) are 2QA, 2QB, 2QC, 2QD, and DIO8 is G. CH1 is IN (W1), CH2 is G

The current for all four ICs together is a few mA, within the range of V+ of the AD3. The frequencies at which the circuit works are 32.768 kHz and IN (up to 100 Hz), inside the limits of the breadboard.

**If it does not work**, check one point at a time from upstream: put CH2 on QN (column 7) and see whether 2 Hz comes out (if not, it is the crystal part), then whether G (column 21) is 0.5 Hz,
and finally whether IN reaches 1CLKA (column 46) only while G is H.

## Instrument settings

The instruments are the AD3 Supplies (V+ = 5 V), Wavegen (the pulses being measured), Scope (the gate length) and Logic (reading the count).

| Item | Value |
| --- | --- |
| Supplies | V+ at 5.0 V |
| Wavegen W1 | Square wave, amplitude 2.5 V, offset 2.5 V (0 to 5 V), frequency 6 Hz (Fig. 4). Once it reads, change to 37 Hz, 99 Hz and 100 Hz |
| Scope | CH1 is IN, CH2 is G. DC, 2 V/div. Time 200 ms/div, trigger CH2 rising |
| Logic | DIO0 to 3 as the bus "first digit" (decimal), DIO4 to 7 as "second digit", DIO8 as G. Sample rate 5 kHz, time 400 ms/div |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/scope/09-frequency-counter.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 IN (CH1, 6 Hz) counted while gate G (CH2) is H
time: 200ms/div
trigger: ch2 rising 2.5V at -2div
ch1: {wave: square 6Hz 2.5V offset 2.5V, range: 2V/div, position: -3div}
ch2: {wave: square 0.5Hz 2.5V offset 2.5V, range: 2V/div, position: 1div}
cursors: [0, 1s]
measure: [freq, duty]
```

</details>

The 1 s (ΔX) from X1 to X2 in Fig. 3 is the gate time. During it CH1 falls 6 times, and 6 is counted. The gate length is set by the crystal, so
the error of the 32.768 kHz (about ±20 ppm for an ordinary crystal, a rough guide) becomes the error of the reading as it is.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/logic/09-frequency-counter.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 IN 6 Hz, count 0 to 6 while G is H, held while L
device: ad3
time: 400ms/div
sample: 5kHz
signals:
  G: dio8 edges 0s=0 600ms=1 1600ms=0 2600ms=1 3600ms=0
  QA: dio0 edges 0s=0 750ms=1 916.7ms=0 1083.3ms=1 1250ms=0 1416.7ms=1 1583.3ms=0 2750ms=1 2916.7ms=0 3083.3ms=1 3250ms=0 3416.7ms=1 3583.3ms=0
  QB: dio1 edges 0s=1 600ms=0 916.7ms=1 1250ms=0 1583.3ms=1 2600ms=0 2916.7ms=1 3250ms=0 3583.3ms=1
  QC: dio2 edges 0s=1 600ms=0 1250ms=1 2600ms=0 3250ms=1
  QD: dio3 low
buses:
  Count: QD QC QB QA dec
cursors: [1200ms, 2200ms]
trigger: G rising at 600ms
```

</details>

Fig. 4 is with IN at 6 Hz (QA to QD are 1QA to 1QD of the 74HC390). The count returns to 0 at 0.6 s when G rises, advances 1, 2, … on each falling edge of IN, and reaches 6 at 1.58 s.
While G is L, from 1.6 to 2.6 s, it stays at 6 (X2). The second digit (DIO4 to 7) stays at 0, so it is left out of the figure. Do not read the count while it is counting (3 at X1).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | 14-stage binary counter and oscillator circuit | 74HC4060 |
| U2 | Dual 4-bit binary counter | 74HC393 |
| U3 | Quad AND gate | 74HC08 |
| U4 | Dual decade counter | 74HC390 |
| X1 | Crystal (cylindrical) | 32.768 kHz (for clocks) |
| RF | Resistor (1/4 W) | 10 MΩ |
| RS | Resistor (1/4 W) | 220 kΩ |
| C1, C2 | Ceramic capacitor (C0G) | 22 pF (220) |
| C3 | Ceramic capacitor | 1 nF (102) |
| R3 | Resistor (1/4 W) | 10 kΩ |
| D1 | Schottky diode | 1N5819 |
| — | Power, signal, display | V+ (5 V), W1, Scope and Logic (DIO0 to 8) of the AD3 |

## Values to check

| W1 frequency | Expected reading (while G is L, second digit and first digit) | What it tells you |
| --- | --- | --- |
| 6 Hz | 0, 6 | Fig. 4. The count in 1 s is the frequency in Hz |
| 37 Hz | 3, 7 (sometimes 36 or 38) | It is off by ±1 depending on the phase of the pulses relative to the moments the gate opens and closes (±1 count error) |
| 99 Hz | 9, 9 | The upper limit of two digits |
| 100 Hz | 0, 0 (or a number near it) | Overflow. Add a digit, or shorten the gate and change the unit |
| Frequency and duty of G on CH2 | 0.500 Hz, 50 % | The crystal sets the gate length of 1.000 s |
| Frequency of QN (column 7) | 2.000 Hz | 32768 / 16384 |

**±1 count**: the moments the gate opens and closes fall at a different place relative to the falling edges of IN each time, so even at 37.4 times per second both 37 and 38 appear.
A counter cannot read finer than this "one count". To read to 0.1 Hz, make the gate 10 s (1QD of the 74HC393 gives 1/16 Hz … powers of 2 do not give 10 s.
The proper way is to use a crystal at a frequency that is not a power of 2, or to divide with decimal counters).

## Verification with LTspice

The counting part is a logic circuit, so it was checked with truth values and arithmetic on the counts.

<details><summary>Results table</summary>

| Item | Value in the text | Check | Result |
| --- | --- | --- | --- |
| Frequency of QN | 2 Hz | 32768 Hz / 2<sup>14</sup> = 2.000 Hz | Match |
| G | 0.5 Hz, H for 1 s | ÷2 at 1QA of the 74HC393 (1 Hz), ÷4 at 1QB (0.5 Hz, duty 50 %) | Match |
| Reading at 6 Hz | 6 | Falling edges during the 1 s (times calculated for Fig. 4): 6 at 0.75, 0.92, 1.08, 1.25, 1.42 and 1.58 s | Match |
| BCD cascade | 0 to 9 → 0 carries to the next digit | With 1QA connected to 1CLKB the 74HC390 is BCD, and 1QD falls at 9 → 0 (as described in the datasheet) | Match |

Only the reset pulse was checked with `sim/09-frequency-counter-reset.cir`: a .tran run in which the rising edge of G is differentiated by `C3` and `R3` and clamped by `D1` (1N5819, values from the LTspice standard library)
(G is assumed to be a 0 to 5 V square wave from a 50 Ω output).

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Time RST stays above 3.5 V (the minimum H of 74HC) | about 3 µs | 2.9 µs | Match. More than 100 times the width CLR of the 74HC390 needs (15 ns or less at 4.5 V, datasheet) |
| Negative swing of RST at the falling edge of G | −0.3 V | −0.29 V | Match (shallower than the −0.5 V at which the input protection diode conducts) |
| Height of the RST pulse | around 5 V | 5.4 V (second rising edge) | Close (the input protection diode takes the part above VCC for only a few µs) |

</details>

## Sources

Original work.

See also: [Frequency counter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/周波数カウンタ), [SN74HC4060 datasheet (TI)](https://www.ti.com/lit/ds/symlink/sn74hc4060.pdf), [CD74HC390 datasheet (TI)](https://www.ti.com/lit/ds/symlink/cd74hc390.pdf)
