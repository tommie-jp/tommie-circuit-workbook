---
book: circuits
chapter: 2
id: 2-12
title: Cascode
tier: 200
source: 自作
ja: ef9eb91ba505ccec42e0862bc6e67517883479ba
---

# 2-12 Cascode

The common-emitter amplifier of 2-3 has a large gain, but its gain falls early at high frequencies. The cause is the small capacitance
C<sub>µ</sub> (mu, a few pF) between the base and the collector. Because the collector swings A times as large as the input and in the opposite direction, seen from the input it looks like **(1 + A) times the capacitance**.
This is called the **Miller effect**. With a gain of 83, 4 pF becomes about 340 pF and forms a low-pass with the resistance of the signal source.

A **cascode** stacks a common-base Q2 on top of the collector of the amplifying Q1. The base of Q2 is held at AC ground by a capacitor,
so the emitter of Q2 (= the collector of Q1) hardly swings. The load seen from the collector of Q1 is only re of Q2 (about 26 Ω),
so the voltage gain of Q1 is about 1 and the Miller effect disappears. The current passes through Q2 unchanged into `RC`, so the overall gain is the same as the common emitter.

In this exercise, shorting C-E of Q2 with a wire on the same board turns the circuit back into a common emitter. Using that, compare the rise time of a square wave to see that **the gain stays the same while the bandwidth widens about 3 times**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/12-cascode.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Cascode (common-base Q2 on the collector of Q1)
parts:
  VCC: vcc 8,2 5V
  R1: resistor 8,2 8,5 22k
  R2: resistor 8,5 8,9 6.8k
  R3: resistor 8,9 8,12 12k
  G3: ground 8,12
  CB: ecap 6,5 6,7 10u
  G6: ground 6,7
  W1: square 1,9 1,12 l=$\mathrm{W1}$
  G1: ground 1,12
  M1: voltmeter 3,9 3,12 l=$\mathrm{CH1}$
  RS: resistor 3,9 5,9 10k
  CIN: capacitor 5,9 7,9 1u
  RC: resistor 11,2 11,4 2.2k
  Q2: npn 11,5
  Q1: npn 11,9
  RE: resistor 11,11 11,13 820
  G4: ground 11,13
  CE: ecap 13,11 13,13 100u
  OUT: port 14,4
  M2: voltmeter 15,4 15,6 l=$\mathrm{CH2}$
  G5: ground 15,6
wires:
  - 8,2 -- 11,2
  - 1,9 -- 3,9
  - 1,12 -- 3,12
  - 6,5 -- 8,5
  - 7,9 -- 8,9
  - 8,5 -- Q2.B
  - 11,4 -- Q2.C
  - Q2.E -- Q1.C
  - 8,9 -- Q1.B
  - Q1.E -- 11,11
  - 11,11 -- 13,11
  - 11,13 -- 13,13
  - 11,4 -- 14,4
  - 14,4 -- 15,4
style:
  grid: on
  pitch: 1.2
```

</details>

The power supply in Fig. 1 is V+ (5 V) of the Analog Discovery 3 (AD3). The input comes from W1 through `RS` (10 kΩ). `RS` stands in for the resistance of the signal source
and is there to make the low-pass formed with the Miller capacitance easy to see. CH1 reads W1 and CH2 reads the collector (OUT).

- DC: by the divider `R1`/`R2`/`R3`, the base of Q1 is at 5 × 12 / 40.8 ≈ **1.47 V** and the base of Q2 at 5 × 18.8 / 40.8 ≈ **2.30 V**.
  The emitter of Q1 is at about 0.8 V, so I<sub>E</sub> ≈ 0.8 V / 820 Ω ≈ **0.98 mA**. The collector is at 5 − 0.98 mA × 2.2 kΩ ≈ **2.8 V**
- The emitter of Q2 (the collector of Q1) is at 2.30 − 0.65 ≈ **1.65 V**. C-E of Q1 is about 0.85 V and of Q2 about 1.2 V, so neither saturates
- AC: re = 26 mV / 0.98 mA ≈ 27 Ω, and the gain from base to collector is 2200 / 27 ≈ **83 times**. The input resistance seen at the base is
  `R2` ∥ `R3` ∥ (β (beta) × re) ≈ 2.6 kΩ (`CB` makes the base of Q2 an AC ground, so `R2` also looks tied to GND), and the divider with `RS` is 0.21.
  The gain from W1 is about **17 times** (20 mVpp → about 340 mVpp, inverted)
- Bandwidth: the resistance at the base node is `RS` ∥ 2.6 kΩ ≈ 2.1 kΩ. The capacitance is the base-emitter C<sub>π</sub> (pi, about 120 pF),
  plus, in the common emitter, the Miller capacitance 4 pF × 84 ≈ 340 pF, so the −3 dB frequency is 1 / (2π × 2.1 kΩ × 460 pF) ≈ **160 kHz**.
  In the cascode C<sub>µ</sub> only doubles (8 pF), giving ≈ **580 kHz** (C<sub>µ</sub> and C<sub>π</sub> are the values of the LTspice model, a rough guide)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/12-cascode.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Cascode (Q1, Q2 lower block, bias upper)
board: half
parts:
  RS: resistor c5 c10 10k
  CIN: capacitor d10 d13 1uF
  R3: resistor a13 -t13 12k
  R2: resistor b13 b17 6.8k
  R1: resistor a17 +t17 22k
  CB: capacitor/electrolytic c17(+) c20(-) 10uF v=16V
  Q1: transistor g11 g12 g13 2SC1815 cap=left
  Q2: transistor g15 g16 g17 2SC1815
  RE: resistor j11 -b11 820 cap=right
  CE: capacitor/electrolytic i11(+) i7(-) 100uF v=16V
  RC: resistor j16 +b16 2.2k
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies, W1, CH1)
    pins: [V+, GND, 1+, W1, 1-]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (CH2)
    pins: [2+, 2-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.1+ -- a4 blue
  - e4 -- e5 blue
  - AD.W1 -- a5 yellow
  - AD.1- -- -t7 black
  - a20 -- -t20 black
  - e13 -- f13 white
  - e17 -- f17 green
  - h12 -- h15 orange
  - j7 -- -b7 black
  - AD1.2+ -- i16 orange
  - AD1.2- -- -b19 black
  - +t30 -- +b30 red
  - -t29 -- -b29 black
```

</details>

Fig. 2 puts the input and bias resistors in the upper block and the two transistors in the lower block. 5 V goes from V+ (red) of the AD3 to the top + rail.
**The bottom rails are connected to the top rails by the wires at columns 29 and 30** (the top and bottom rails are separate).

- **Base of Q1 (column 13)**: `CIN`, `R3` standing up to the − rail, and `R2` going toward the base of Q2 meet at column 13 of the upper block. A white wire carries it to column 13 below (B of Q1)
- **Base of Q2 (column 17)**: the right end of `R2`, `R1` from the + rail, and the + side of `CB`. A green wire carries it to column 17 below (B of Q2)
- **Q1 and Q2**: both have E, C, B with the flat face toward you (2SC1815). The orange wire `h12`–`h15` connects C of Q1 (column 12) to E of Q2 (column 15)
- `RE` goes from E of Q1 (column 11) to the bottom − rail. `CE` lies from column 11 to column 7, and column 7 goes to the − rail. `RC` goes from C of Q2 (column 16) to the bottom + rail
- 2+ of CH2 goes into `i16` (the collector) and 2− to the bottom − rail

**Switching to common emitter (J1)**: connect `f15` and `f16` with a short wire. C-E of Q2 is shorted, and `RC` is attached directly to the collector of Q1.
Q2 is cut off because its B-E is reverse biased, and the operating point hardly changes (collector 2.7 V). Remove the wire to go back to the cascode.

## Instrument settings

The instrument is the AD3 oscilloscope (to see the rise time in the waveform). Set W1 to a 20 kHz, 20 mVpp square wave. Set CH1 (input) to 10 mV/div
and CH2 (output) to 50 mV/div, and set the Offset of CH2 to −2.8 V to bring the DC back to the center of the screen. Set the time base to 1 µs/div and trigger on the falling edge of CH1.
Use Measure to show the Rise Time (10–90 %) of CH2.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/12-cascode-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Cascode, CH1 falls, CH2 rises in about 0.64 µs
time: 1us/div
trigger: ch1 falling 0V at -3div
ch1: {wave: square 20kHz 20mVpp phase 180deg, range: 10mV/div}
ch2: {wave: ch1 | invert | gain 17 | rc 0.29us, range: 50mV/div}
measure: [vpp, rise]
```

</details>

Fig. 3 is the cascode (no J1) and Fig. 4 is the common emitter with J1 inserted.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/12-cascode-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Q2 shorted by J1, rise stretches to about 1.8 µs
time: 1us/div
trigger: ch1 falling 0V at -3div
ch1: {wave: square 20kHz 20mVpp phase 180deg, range: 10mV/div}
ch2: {wave: ch1 | invert | gain 17 | rc 0.83us, range: 50mV/div}
measure: [vpp, rise]
```

</details>

The outputs of Fig. 3 and Fig. 4 have the same swing (340 mVpp) and differ only in the rise. Treated as a first-order low-pass, the rise time is 0.35 / f<sub>−3dB</sub>:
about 0.6 µs for the cascode and about 2 µs for the common emitter (the figures are first-order approximations fitted to the LTspice values 0.64 µs and 1.83 µs).
Sweeping 1 kHz–10 MHz with the Network Analyzer of the AD3 reads the −3 dB frequency itself.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (1/4 W) | 22 kΩ |
| R2 | Resistor (1/4 W) | 6.8 kΩ |
| R3 | Resistor (1/4 W) | 12 kΩ |
| RS | Resistor (1/4 W) | 10 kΩ (stands in for the resistance of the signal source) |
| RC | Resistor (1/4 W) | 2.2 kΩ |
| RE | Resistor (1/4 W) | 820 Ω |
| CIN | Film capacitor | 1 µF |
| CB | Electrolytic capacitor | 10 µF (ties the base of Q2 to AC ground) |
| CE | Electrolytic capacitor | 100 µF |
| Q1, Q2 | NPN transistor | 2SC1815 |
| J1 | Jumper wire | `f15`–`f16` (only when comparing with the common emitter) |
| — | Power supply | V+ of the AD3 (5 V, about 1.1 mA) |

## Values to check

Measure DC with a multimeter from GND (stop W1).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Base of Q1 / base of Q2 | about 1.45 V / about 2.25 V | the divider of the three resistors |
| Emitter of Q2 (collector of Q1) | about 1.6 V | it stays V<sub>BE</sub> below the base of Q2 |
| Collector (OUT) | about 2.8 V (2.7 V with J1) | J1 hardly changes the operating point |
| Output (CH2) for a 20 mVpp input | about 340 mVpp, inverted (same with or without J1) | the gain is about 17 and does not change with the cascode |
| Rise of the output (cascode) | about 0.6 µs | no Miller effect |
| Rise of the output (with J1) | about 1.8 µs | C<sub>µ</sub> looks (1 + 83) times larger, and the bandwidth is about one third |

## Verification with LTspice

`sim/12-cascode.cir` reads the gain at 1 kHz and the −3 dB frequency (.ac), and `sim/12-cascode-tran.cir` reads the response to a 20 kHz, 20 mVpp square wave and the DC voltages (.tran).
J1 is the C-E resistor `rj`, swept between 1 mΩ (with J1) and 1 GΩ (without). Q1 and Q2 are the same 2SC1815 substitute model as in 2-3 (assuming C<sub>µ</sub> 4 pF and τ<sub>F</sub> (tau) 2.8 ns; not a measurement).
20 pF is placed on the output in place of the input capacitance of the AD3 (an assumption).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Base voltage of Q1 / Q2 | 1.47 V / 2.30 V | 1.42 V / 2.24 V | Close (lower by the base current) |
| Emitter voltage of Q2 | about 1.65 V | 1.60 V | Match |
| Collector current | about 0.98 mA | 1.01 mA | Match |
| Collector voltage (cascode / with J1) | about 2.8 V / 2.7 V | 2.78 V / 2.70 V | Match |
| Gain at 1 kHz (from W1) | about 17 times | 16.1 times / 16.3 times | Close (the same gain) |
| −3 dB frequency (cascode / with J1) | about 580 kHz / 160 kHz | 560 kHz / 202 kHz | Close (the ratio is 3.6 in the text, 2.8 in LTspice) |
| Rise 10–90 % (cascode / with J1) | about 0.6 µs / about 1.8 µs | 0.64 µs / 1.83 µs | Match (the values in the text are read from LTspice) |

</details>

The −3 dB estimate in the text treats only the base node as a first-order low-pass. The 160 kHz of the common emitter is lower than LTspice because
the Miller factor (1 + A) was counted with the low-frequency A (at high frequencies A drops and so does the capacitance).

## Sources

Original work. A common-base stage stacked on top of the circuit of 2-3.

See also: [Cascode (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/カスコード), [Miller effect (Wikipedia)](https://en.wikipedia.org/wiki/Miller_effect)
