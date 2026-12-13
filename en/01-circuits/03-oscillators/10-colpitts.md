---
book: circuits
chapter: 3
id: 3-10
title: Colpitts
tier: 200
source: 自作
era: 古
ja: ec458a79aab5b7baae08d86b176b04a0b17adb8a
---

# 3-10 Colpitts

An oscillator circuit whose frequency is set by an LC resonant circuit of one coil and two capacitors. It is named
after its inventor (E. H. Colpitts).
The Wien bridge of 3-7 set its frequency with RC, but the local oscillators of radios and the oscillators of
transmitters (Chapter 9) are almost all LC oscillator circuits.
An LC circuit swings strongly only at its resonant frequency (the Q of the resonance is high), so the frequency is
steadier than with RC and the waveform is closer to a sine wave.

- **Frequency**: the resonance of L1 with C1 and C2 in series (C<sub>s</sub> = C1·C2 / (C1 + C2)),
  f = 1 / (2π√(L1 C<sub>s</sub>)) (π is pi, the ratio of a circle's circumference to its diameter).
  With L1 47 µH (microhenry), C1 820 pF and C2 2.2 nF, C<sub>s</sub> ≈ 597 pF and f ≈ 949 kHz
- **Feedback**: C1 and C2 divide the swing of the collector and return part of it to the emitter. The larger C2, the
  smaller the fraction returned (C1 / (C1 + C2) ≈ 0.27)
- **Amplification**: this exercise uses the **common base** form, with the base tied to GND for AC by CB. A voltage
  put into the emitter comes out larger and in the same direction at the collector, so it lines up in direction with
  the voltage returned through C1 and C2, and the loop keeps going round

When the power is turned on, only the component of the noise at the resonant frequency grows each time it goes round
the loop, and the amplitude stops where the transistor swings to its limit (where the collector falls close to 0 V).
Because of L1, the collector swings up and down around the 5 V of the supply, so it **rises to about 10.5 V, higher
than the supply**.
The frequency is a little under 1 MHz, kept within the range of the breadboard (3 MHz or below).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/circuit/10-colpitts.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Colpitts (common base, L1, C1, C2, about 0.93 MHz)
parts:
  VCC: vcc 3,1 5V
  R1: resistor 3,1 3,3 22k
  R2: resistor 3,5 3,7 10k
  G1: ground 3,7
  CB: capacitor 4.5,5 4.5,7 100n
  G2: ground 4.5,7
  L1: inductor 6,1 6,3 47u
  Q1: npn 6,5 2SC1815
  C1: capacitor 8,3 8,5 820p
  RE: resistor 6,6 6,8 1k
  G3: ground 6,8
  C2: capacitor 10,6 10,8 2.2n
  G4: ground 10,8
  M1: voltmeter 12,6 12,8 l=$\mathrm{CH1}$
  G5: ground 12,8
  M2: voltmeter 14,3 14,5 l=$\mathrm{CH2}$
  G6: ground 14,5
wires:
  - 3,1 -- 6,1
  - 3,3 -- 3,5
  - 3,5 -- 4.5,5
  - 4.5,5 -- Q1.B
  - 6,3 |- Q1.C
  - 6,3 -- 8,3
  - 8,3 -- 14,3
  - Q1.E -- 6,6
  - 6,6 -- 8,6
  - 8,5 -- 8,6
  - 8,6 -- 10,6
  - 10,6 -- 12,6
style:
  grid: on
```

</details>

- On the left of Fig. 1 are the DC divider of the base (R1 and R2) and CB, which ties the base to GND for AC. Q1 is in
  the middle and the LC resonant circuit (L1, C1, C2) on the right
- **L1 passes DC from the supply to the collector**. The DC level of the collector is 5 V, and the AC swings above and
  below it
- **C1 is between the collector and the emitter, and C2 between the emitter and GND**. The two in series resonate
  with L1, and their ratio sets the amount of feedback
- RE (1 kΩ; Ω is ohm) is the DC path of the emitter. CH1 is the emitter and CH2 the collector

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/breadboard/10-colpitts.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (emitter, L1 top, base bottom)
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
  AD1:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1-, 2-, 1+, 2+]
  Q1: transistor h14 h15 h16 2SC1815
  RE: resistor a14 -t14 1k
  C2: capacitor c11 c14 2.2n
  C1: capacitor b14 b15 820p cap=right
  L1: inductor c15 c20 47u
  R2: resistor j16 -b16 10k cap=right
  CB: capacitor g16 g19 100n
  R1: resistor f16 f22 22k cap=above
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t3 black
  - +t2 -- +b2 red
  - -t4 -- -b4 black
  - a11 -- -t11 black
  - +t20 -- a20 red
  - e14 -- f14 blue
  - e15 -- f15 orange
  - j19 -- -b19 black
  - j22 -- +b22 red
  - AD1.1+ -- j14 blue
  - AD1.2+ -- j15 green
  - AD1.1- -- -b9 black
  - AD1.2- -- -b10 black
```

</details>

In Fig. 2, Q1 sits in row h of the lower block, and its emitter (column 14) and collector (column 15) are carried up to
the upper block by wires across the gap.
The upper block holds the emitter and the LC parts, and the lower block the base parts.

- The power supply is the AD3 Supplies (V+ at 5 V). It goes to the top + rail and − rail, and the wires in columns 2
  and 4 carry it to the bottom rails too. The circuit draws about 1 mA
- **Put the 2SC1815 in row h with its flat face toward you (row j side), E, C, B from the left (columns 14, 15, 16)**
- Emitter (upper column 14): RE stands vertically to the − rail, and C2 (`c11`–`c14`) goes from column 11 to the −
  rail. C1 (`b14`–`b15`) is plugged one hole wide into the next column 15 (collector)
- Collector (upper column 15): through L1 (`c15`–`c20`), and from column 20 to the top + rail
- Base (lower column 16): R2 stands vertically to the bottom − rail, CB (`g16`–`g19`) goes from column 19 to the bottom
  − rail, and R1 (`f16`–`f22`) from column 22 to the bottom + rail (the red wire crosses over the − rail)
- Scope 1+ (blue) goes to the emitter (`j14`) and 2+ (green) to the collector (`j15`). 1− and 2− go to the bottom −
  rail
- This is a 1 MHz circuit, so keep the leads of L1, C1 and C2 short and the loop on the breadboard small. The
  capacitance of the probe and the breadboard (a rough guide of a few tens of pF) adds in parallel with C2, but it is
  small compared with C2 (2.2 nF), so the frequency moves by only 1–2 % (see the LTspice table below)

## Instrument settings

The oscilloscope is the AD3 Scope. This exercise looks at the amplitude and period of a sine wave a little under 1 MHz,
below 10 MHz.

| Setting | Value |
| --- | --- |
| Scope CH1 (emitter, column 10) | DC, 1 V/div |
| Scope CH2 (collector, column 11) | DC, 2 V/div |
| Time | 500 ns/div (about 4.7 periods in 5 µs) |
| Trigger | CH2, rising edge, 5 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/scope/10-colpitts.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH1 emitter, CH2 collector, in phase, about 0.93 MHz
time: 500ns/div
trigger: ch2 rising 5V
ch1: {wave: sine 934kHz 2.9Vpp offset 0.89V, range: 1V/div, position: -1div}
ch2: {wave: sine 934kHz 11Vpp offset 4.95V, range: 2V/div, position: -2.5div}
cursors: [268ns, 1.339us]
measure: [vpp, vmax, vmin, freq]
```

</details>

Fig. 3 is the expected waveform drawn with the LTspice values (table below), not a measurement. The real waveform is
flattened just a little where the transistor swings to its limit
(in LTspice the harmonic distortion is 2.4 % at the collector and 1.0 % at the emitter). The cursor spacing of
1.07 µs is one period (from one peak to the next).
The emitter and collector move in the same direction, and the emitter swing is about 0.26 times the collector swing
(the division by C1 and C2).

Viewing CH2 with the AD3 Spectrum (FFT), small second and third harmonics stand next to the 934 kHz fundamental. They
are the harmonics of the large swing, and they are the reason a filter is put in when the output of an oscillator
circuit is passed on to the next circuit (Chapter 9).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | NPN transistor | 2SC1815 (oscillates up to 27 MHz; 1 MHz is well inside) |
| L1 | Axial coil (color code) | 47 µH |
| C1 | Ceramic capacitor (C0G / CH) | 820 pF (821) |
| C2 | Ceramic capacitor (C0G / CH) | 2.2 nF (222) |
| CB | Multilayer ceramic capacitor | 0.1 µF (104) |
| R1 | Resistor | 22 kΩ |
| R2 | Resistor | 10 kΩ |
| RE | Resistor | 1 kΩ |
| — | Power supply | 5 V (V+ of the AD3 Supplies) |
| — | Instrument | AD3 Scope 1+/2+ |

Use C0G (CH) for C1 and C2, whose capacitance hardly moves with temperature. High-permittivity ceramics such as X7R
change their capacitance by 10 % or more with temperature and voltage, and the frequency wanders.

## Values to check

Frequency calculation (ideal): C<sub>s</sub> = 820 × 2200 / (820 + 2200) ≈ 597 pF,
f = 1 / (2π √(47 µH × 597 pF)) ≈ **949 kHz**.
In practice the capacitance of the transistor and of the probe adds to C1 and C2, and the frequency comes out a little
lower.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Oscillation frequency (CH2) | about 0.93 MHz (calculated 949 kHz) | Set by L1 with C1 and C2 in series. The capacitance of the probe and the transistor lowers it by about 2 % |
| Collector swing (CH2) | about 11 Vpp (−0.55 to 10.45 V) | Because of L1, it swings around 5 V and rises above the supply |
| Emitter swing (CH1) | about 2.9 Vpp | About 0.26 times the collector. The division C1 / (C1 + C2) |
| DC level of the base (multimeter) | about 0.2 V (1.56 V when oscillation is stopped) | While the swing is large, the base-emitter junction rectifies and charges CB downward, so the operating point lowers itself |
| Supply current | about 1 mA | |

Changing C2 to 3.3 nF or 4.7 nF lowers the frequency to 0.89 MHz or 0.86 MHz, and the emitter swing shrinks to
2.1 Vpp or 1.6 Vpp (less is returned; LTspice values).
Removing C1 removes the feedback, and the oscillation stops.

## Verification with LTspice

Fig. 1 was run as a 2 ms transient analysis with `sim/10-colpitts.cir`, and the frequency, amplitude and current were
read over the last 0.1 ms.
Q1 uses the same 2SC1815 model as 3-1 (BF varied over 120, 250 and 400). The winding resistance of L1 of 6 Ω (Q about
50 at 1 MHz) and the Scope input (1 MΩ and 20 pF) placed on CH1 and CH2 are assumptions, not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Match |
| --- | --- | --- | --- |
| Oscillation frequency (hFE 250) | about 0.93 MHz (calculated 949 kHz) | 934 kHz | Agrees (1.6 % below the calculation, from the capacitance of the probe and the transistor) |
| Frequency with hFE 120 / 400 | unchanged | 934.08 / 934.05 kHz | Agrees |
| Collector swing | about 11 Vpp (−0.55 to 10.45 V) | 11.0 Vpp (−0.55 to 10.45 V) | Agrees |
| Emitter swing | about 2.9 Vpp | 2.91 Vpp (−0.57 to 2.34 V) | Agrees |
| DC level of the base (oscillating) | about 0.2 V | 0.23 V | Agrees |
| Supply current | about 1 mA | 0.97 mA | Agrees |
| Harmonic distortion (collector / emitter) | 2.4 % / 1.0 % | 2.36 % / 1.02 % | The values in the text are LTspice readings |
| With C2 at 3.3 nF / 4.7 nF (only C2 changed in the same deck) | 0.89 / 0.86 MHz, emitter 2.1 / 1.6 Vpp | 891 / 864 kHz, 2.12 / 1.56 Vpp | The values in the text are LTspice readings |

</details>

## Sources

Original work.

See also: [Colpitts oscillator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/コルピッツ発振回路), [Colpitts oscillator (Wikipedia)](https://en.wikipedia.org/wiki/Colpitts_oscillator)
