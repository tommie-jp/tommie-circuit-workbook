---
book: circuits
chapter: 4
id: 4-12
title: Precision rectifier and peak hold
tier: 200
source: 自作
ja: 3c5f023e784ebba58da2a1176456291a3a4b460f
---

# 4-12 Precision rectifier and peak hold

A half-wave rectifier with one diode does not pass a signal smaller than the forward voltage (about 0.6 V). Feed it a sine wave with amplitude 0.5 V
and only the tips of the peaks, about 0.1 V, show; most of it disappears. **Put the diode inside the feedback of an op amp**
and the gain of the op amp cancels the forward voltage, so even a signal of a few tens of mV is rectified without losing its shape. This is a **precision rectifier**,
used in AC voltmeters, volume meters (VU meters) and AGC detectors. Follow it with a **peak hold** (a circuit that stores the peak value in a capacitor and keeps it)
and you can read the amplitude of an AC signal as a DC voltage.

In this exercise you build a precision rectifier and a peak hold with the two amplifiers of an LM358, and check that a sine wave with amplitude 0.5 V becomes a 0.5 V half wave
and that the peak hold output becomes a DC voltage of about 0.5 V.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/12-precision-rectifier.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Precision rectifier (U1, D1, D2), hold (U2, D3, C1)
parts:
  VP: vsource vp mid 5
  VN: vsource mid vm 5
  G1: ground 3,4
  W1: sine 4,5 4,7 0.5 l=$\mathrm{W1}$
  GW: ground 4,7
  R1: resistor 5,5 7,5 10k
  U1: opamp 10,6 +down
  GU1: ground 8,7
  D1: diode 8,3 11,3 1N4148
  R2: resistor 8,2 13,2 10k
  D2: diode 11,6 13,6 1N4148
  U2: opamp 16,7 +up
  D3: diode 17,7 19,7 1N4148
  C1: capacitor 21,7 21,9 1u
  GC1: ground 21,9
  R3: resistor 23,7 23,9 100k
  GR3: ground 23,9
  RECT: port 13,8 out
  HOLD: port 24,7 out
points:
  vp: 2,1
  vm: 2,7
  mid: 2,4
wires:
  - mid -- 3,4
  - 4,5 -- 5,5
  - 7,5 -- 8,5
  - 8,5 |- U1.-
  - 8,7 |- U1.+
  - 8,5 -- 8,3
  - 8,3 -- 8,2
  - U1.out -- 11,6
  - 11,6 -- 11,3
  - 13,6 -- 13,2
  - 13,6 -- 14,6
  - 14,6 |- U2.+
  - 13,6 -- 13,8
  - U2.out -- 17,7
  - 19,7 -- 21,7 -- 23,7 -- 24,7
  - 19,7 -- 19,9 -- 14,9
  - 14,9 |- U2.-
style:
  grid: on
  pitch: 1.2
spice:
  U1: vp=5 vn=-5
  U2: vp=5 vn=-5
```

</details>

- VP and VN on the left are the ±5 V supply. They are made with V+ and V− of the AD3 Supplies, as in 4-1
- **U1 is the inverting amplifier of 4-3 (R1 = R2 = 10 kΩ) with two diodes in its feedback.** While the input is negative, the U1 output swings positive,
  D2 conducts and the feedback through R2 works. RECT gets −1 times the input, that is, the **positive half wave**. While the input is positive, the U1 output swings negative,
  D1 conducts and returns it to the − input (virtual ground). D2 is reverse biased and off, and R2 pulls RECT to the 0 V of the virtual ground
- In both half periods, **the op amp output swings extra and cancels** the forward voltage of the diode. The U1 output (between D1 and D2) sits
  about 0.6 V above RECT or about 0.6 V below 0 V. No forward voltage is left on RECT
- D1 is there to stop the U1 output at 0.6 V while the input is positive, so that it does not saturate at −5 V. In the next half period
  the output only has to move 0.6 V, so even with the slow slew rate of the LM358 (0.3 V/µs) the top of the half wave is hardly cut
- **U2, D3 and C1 are the peak hold**. The − input of U2 is taken from beyond D3 (HOLD), so the forward voltage of D3 disappears here as well.
  D3 conducts and charges C1 only while RECT is higher than HOLD. When RECT falls, D3 turns off and C1 keeps its voltage
- R3 (100 kΩ) is the discharge path of C1. HOLD falls with the time constant τ (tau) = C1 × R3, and follows the amplitude down when it gets smaller.
  Without R3, a peak value once stored would stay forever

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/12-precision-rectifier.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (top rectifier, bottom peak hold)
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies ±5V, W1)
    pins: [V+, GND, V-, W1]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [2+, 1+, 1-, 2-]
  U1: dip8 @ e20 LM358
  R1: resistor d22 d27 10k
  R2: resistor b22 b16 10k cap=left
  D1: diode c22(A) c18(K) 1N4148 cap=left
  D2: diode a18(A) a16(K) 1N4148 cap=above
  D3: diode h20(A) h12(K) 1N4148 cap=left
  C1: capacitor c12 c9 1u
  R3: resistor a12 -t12 100k
wires:
  - AD3.V+ -- +t1 red
  - AD3.GND -- -t2 black
  - AD3.V- -- -b3 blue
  - AD3.W1 -- a27 yellow
  - +t20 -- a20 red
  - a23 -- -t23 black
  - j23 -- -b23 blue
  - d21 -- d18 green
  - e16 -- f16 orange
  - g16 -- g22 orange
  - i21 -- i12 white
  - e12 -- f12 white
  - a9 -- -t9 black
  - SC.1+ -- j16 orange
  - SC.2+ -- j12 white
  - SC.1- -- -t29 black
  - SC.2- -- -t30 black
notes:
  - text below: Top red +5V, top blue GND, bottom blue −5V (V−)
```

</details>

- V+ of the AD3 Supplies goes to the top red rail, GND to the top blue rail and V− to the bottom blue rail (split as in 4-10; the bottom red rail is not used).
  The current is a few mA, within the rough guide for the USB-powered Supplies (1 W for the two rails, 200 mA at 5 V)
- The LM358 sits in columns 20 to 23. **The amplifier on the upper-block side (pins 5–7) is U1 (precision rectifier), and the one on the lower-block side (pins 1–3) is U2 (peak hold)**.
  Pin 8 (column 20) goes to +5 V by `+t20 → a20`, pin 4 (column 23) to −5 V by `j23 → -b23`, and the + input of U1 (pin 5, column 23) to GND by `a23 → -t23`
- **Column 22 is the − input of U1 (pin 6)**. W1 (yellow) enters column 27 and goes through R1 (row d) to column 22. R2 (row b) sits between column 22 and column 16 of RECT
- The U1 output (pin 7, column 21) goes out to column 18 by the green wire `d21 → d18`. D1 sits between column 22 (anode) and column 18 (cathode),
  and D2 between column 18 (anode) and column 16 (cathode). Match the stripe (cathode) of each diode to the figure
- RECT (column 16) goes down to the lower block by the orange wire `e16 → f16`, and on to the + input of U2 (pin 3) by `g16 → g22`
- From the U2 output (pin 1, column 20), D3 (row h) goes to column 12 of HOLD. The white wire `i21 → i12` returns HOLD to the − input of U2 (pin 2, column 21),
  and `e12 → f12` takes it up to column 12 of the upper block. In the upper column 12 go C1 (columns 12 to 9; column 9 goes to GND by `a9 → -t9`) and R3 (from column 12 to the top blue rail)
- Scope 1+ (orange) goes to column 16 of RECT (`j16`), and 2+ (white) to column 12 of HOLD (`j12`). 1− and 2− go to the top blue rail (GND)

## Instrument settings

Use the Analog Discovery 3 (AD3) Scope as the oscilloscope. This exercise looks at a 1 kHz half wave and a DC voltage side by side, far lower than 10 MHz.
W1 is a 1 kHz sine wave with amplitude 0.5 V. Connect RECT to CH1 and HOLD to CH2, both DC coupled at the same scale.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Sine, 1 kHz, amplitude 0.5 V, offset 0 V |
| Scope CH1 (RECT, column 16) | DC, 100 mV/div. Set the offset to −0.2 V to fit 0–0.6 V on the screen |
| Scope CH2 (HOLD, column 12) | DC, 100 mV/div. Same offset as CH1 |
| Time | 500 µs/div (five periods of 1 kHz) |
| Trigger | CH1, rising edge, 0.25 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/scope/12-precision-rectifier.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH1 half wave 0–0.5 V, hold (CH2) about 0.5 V
time: 500us/div
trigger: ch1 rising 0.25V
ch1: {wave: sine 1kHz 0.5V phase 180deg | clip 0V, range: 100mV/div, position: -2div}
ch2: {wave: dc 0.497V, range: 100mV/div, position: -2div}
cursors: [-833us, 167us]
measure: [vmax, vmin, avg, freq]
```

</details>

CH1 in Fig. 3 is a half wave that rises from 0 V to 0.5 V (5 divisions): only the negative half period of the input comes out, folded to positive. During the positive half period of the input it stays at 0 V.
CH2 (HOLD) is a DC level held at the height of the half-wave peaks. Between peaks it falls slightly as C1 discharges through R3 (about 5.5 mV per period; not visible on the screen).
Cursors X1 and X2 are on peaks of CH1 (two peaks one period apart).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1, U2 | Op amp (the two amplifiers of one LM358) | LM358 |
| R1, R2 | Resistors (gain −1 of the precision rectifier) | 10 kΩ each |
| D1, D2, D3 | Small-signal diodes | 1N4148 |
| C1 | Film capacitor (peak hold; one with low leakage) | 1 µF |
| R3 | Resistor (discharges C1) | 100 kΩ |
| — | Signal source | 1 kHz sine wave, amplitude 0.5 V |
| — | Power supply | ±5 V (AD3 Supplies; V+ = +5 V, V− = −5 V) |
| — | Instrument | AD3 W1 (signal source), Scope 1+/2+ (RECT and HOLD), multimeter |

## Values to check

Feed W1, then measure RECT and HOLD on the oscilloscope, and HOLD and the average of RECT on the DC voltage range of the multimeter. The values in the table are calculated.
HOLD discharges through R3 in parallel with the 1 MΩ input of the Scope (90.9 kΩ), so τ = 1 µF × 90.9 kΩ ≈ 91 ms.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Peak of RECT | 0.50 V | The input amplitude as it is. No forward voltage is left |
| Average of RECT (multimeter) | about 0.16 V | Average of a half wave = amplitude / π (pi). An AC voltmeter converts this value to its scale |
| U1 output (between D1 and D2, column 18) | about −0.5 V to +1.0 V | It moves between a forward voltage above RECT and a forward voltage below 0 V |
| HOLD (multimeter) | about 0.49 V | It keeps the peak value |
| Drop of HOLD per period | about 5.5 mV | 0.5 V × 1 ms / 91 ms. Making τ much longer than the period reduces the drop |
| HOLD after W1 is stopped | falls to 0.18 V (1/e) in about 91 ms | When the amplitude drops, HOLD follows with τ. A longer τ holds better and follows more slowly |
| Comparison: half wave with one diode + 10 kΩ | peak about 0.12 V | A 0.5 V signal is eaten by the forward voltage and hardly passes |

For C1 of the peak hold, use a film capacitor with low leakage and low dielectric absorption (the voltage coming back a little after discharge).
An electrolytic capacitor has a large leakage current, and the voltage falls during the hold.

## Verification with LTspice

`sim/12-precision-rectifier.cir` runs Fig. 1 as a transient analysis for 1 second, and the last 0.1 second is read. The comparison "half wave with one diode" is solved in the same file.
The op amp is a simple one-pole model (GBW 1 MHz, slew rate 0.3 V/µs, output tops out at V+ − 1.5 V and V− + 0.1 V). It is an **assumption** modeled on the LM358, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Peak of RECT | 0.50 V | 0.500 V | Match |
| Average of RECT | about 0.16 V | 0.159 V | Match |
| Trough of RECT | 0 V | −10 mV (only at the moment of switching) | Match (the switching spike is set by the slew rate of U1) |
| U1 output | about −0.5 V to +1.0 V | −0.45 V to +0.95 V | Match |
| Average of HOLD | about 0.49 V | 0.494 V | Match |
| Ripple of HOLD | drop of about 5.5 mV per period | 0.478–0.513 V (35 mVpp) | Close (see the note below) |
| Peak of the half wave with one diode | about 0.12 V | 0.117 V | Match |

</details>

The ripple of HOLD is larger than the calculated 5.5 mV because the U2 output saturates at −4.9 V during the troughs of RECT, and at the next peak it takes
about 18 µs at the slew rate to come back up to HOLD. When it catches up it overshoots and charges C1 about 13 mV extra,
and for the next few periods C1 is not charged and falls by that much. A faster op amp, or a diode added to stop the U2 output from saturating, reduces the ripple.

## Sources

Original work.

See also: [Precision rectifier (Wikipedia)](https://en.wikipedia.org/wiki/Precision_rectifier), [Peak detector (Wikipedia)](https://en.wikipedia.org/wiki/Peak_detector), [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf)
