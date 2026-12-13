---
book: nanovna
chapter: 11
id: 11-5
title: Square-wave harmonics — 555 and CMOS oscillator circuits
tier: 100
source: 自作
board: BB
device: SA
ja: f06e37647b0c599fce19d128af5ee20760b49e8c
---

# 11-5 Square-wave harmonics — 555 and CMOS oscillator circuits

3-2 of the circuits book (555 astable) was a slow oscillation (about 1.4 Hz) that blinks an LED. Here you build **a circuit whose frequency is raised into the range the tinySA can measure
(the 100 kHz range)**, and compare real 555 and CMOS (40106) oscillator circuits using the same formula as 4-2 of the Analog Discovery book
(the harmonics of an ideal square wave).

**The duty cycle of a 555 astable does not come out at exactly 50%** (as confirmed in 3-2 of the circuits book and 2-8 of the Analog Discovery
book: it charges through Ra+Rb and discharges through Rb alone, so High is longer). **The Schmitt RC oscillation of the 40106 is close to 50%** (3-8 of the circuits book. About 48% with the typical
thresholds of the datasheet).
This difference shows up as **whether the even harmonics are present** on the spectrum analyzer.

This exercise looks at the spectrum on the tinySA, so it does not use an oscilloscope figure.

## Schematic

With the 555 at Ra 1 kΩ, Rb 3.3 kΩ, C 1 nF, f = 1.44 / ((Ra+2Rb)×C) ≈
**189.5 kHz**, and the duty cycle D = (Ra+Rb)/(Ra+2Rb) ≈ **56.6%**. Compared with 3-2 of the circuits book (1.4 Hz),
Ra and Rb are 1/10 and C is 1/10000.

Fig. 1 puts the oscillator circuit in one box and draws the connection to the tinySA. **Inside, the oscillator circuit has the same form as Fig. 1 of 3-2 of the circuits
book**, with the values changed as above and the LED (R1, D1) removed. The wiring of the parts is in Fig. 2.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/circuit/05-square-wave-harmonics-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 555 oscillator through a 20 dB pad into the tinySA
parts:
  X1:
    type: device
    at: 1,2
    label: NE555 189.5 kHz
    pins: [OUT, GND]
    turn: mirror
  P1: resistor 6,2 8,2 43
  P2: resistor 8,2 8,4 11
  P3: resistor 8,2 10,2 43
  X2:
    type: device
    at: 12,2
    label: tinySA
    pins: [RF, GND]
  GO: ground 5,4
  GP: ground 8,4
  GM: ground 11,4
wires:
  - X1.OUT -| 6,2
  - 10,2 -| X2.RF
  - X1.GND -| 5,4
  - X2.GND -| 11,4
```

</details>

- The High of the output of a 555 (NE555, bipolar) is lower than the supply. In the TI datasheet,
  V<sub>OH</sub> at 5 V with 100 mA drawn is typically 3.3 V (about 1.7 V below the supply).
  The input of the pad is about 52.8 Ω, so about 62 mA flows at High, and the output swings between **0 and about 3.3 V**
  (within the output rating of 200 mA). The values to check are calculated with this 3.3 V
- Connected directly to the tinySA (50 Ω), the fundamental alone would be about +16 dBm, above the input
  limit of the tinySA (absolute maximum +6 dBm, 11-1). **Always put in the same 20 dB T pad as 0-3 (43 Ω, 11 Ω, 43 Ω)**
  (P1–P3 in the figure)
- `Cc` (bypass of pin 5, CTRL) stays for the same reason as in 3-2

The 40106 version (Rf 10 kΩ, C 470 pF, ≈ **177.3 kHz** by the rough-guide formula of 3-8, f = 1/(1.2×Rf×C),
duty cycle close to 50%) has an oscillating part (U1, Rf, C1) that is the same circuit as 3-8 of the circuits book,
with the values changed to raise the frequency. Only the second 40106 (U2), used as a buffer in 3-8, is replaced with
**one gate of a 74HC14**. **The output of the 40106 can only supply about 1 mA at 5 V
(typically 1 mA at 4.6 V in the TI datasheet), and cannot drive a pad of about 53 Ω**.
The absolute maximum output rating of the 74HC14 is also ±25 mA per pin, so connecting it directly to the pad would exceed it at
about 5 V ÷ (output resistance about 45 Ω + 52.8 Ω) ≈ 51 mA. **Put Rs 150 Ω in series to hold it to
about 20 mA** (the output resistance of about 45 Ω is a rough guide estimated from V<sub>OH</sub> 4.3 V and
V<sub>OL</sub> 0.17 V at 4.5 V, 4 mA in the datasheet).
This one is only a schematic for comparison and is not built on the breadboard.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/circuit/05-square-wave-harmonics-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 40106 RC osc + 74HC14 buffer + pad into the tinySA
parts:
  U1: not 3,3 40106
  Rf: resistor 2,1 4,1 10k
  C1: capacitor 2,3 2,5 470p
  G1: ground 2,5
  U2: not 6,3 74HC14
  Rs: resistor 8,3 9,3 150
  P1: resistor 9,3 11,3 43
  P2: resistor 11,3 11,5 11
  P3: resistor 11,3 13,3 43
  X2:
    type: device
    at: 15,3
    label: tinySA
    pins: [RF, GND]
  GP: ground 11,5
  GM: ground 14,5
wires:
  - 2,1 -- 2,3 -- U1.in
  - 4,1 -- 4,3
  - U1.out -- 4,3 -- U2.in
  - U2.out -- 8,3
  - 13,3 -| X2.RF
  - X2.GND -| 14,5
```

</details>

- The voltage at the input of the pad is 5 V × 52.8 / (45 + 150 + 52.8) ≈ **1.07 V** at High and 0 V at Low.
  The amplitude is smaller than in the 555 version, and every harmonic comes out about 10 dB lower
- The supplies of the 40106 and the 74HC14 (pin 14 5 V, pin 7 GND) and the wires tying unused inputs to GND
  are left out of the figure (as in 3-8). The output of the 40106 (0–5 V) swings the input of the 74HC14 fully

## Wiring diagram

Only the 555 version is built on the breadboard. Remove the LED (R1, D1) from the wiring of 3-2 of the circuits book,
and send pin 3 (OUT) to the tinySA through ATT.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/breadboard/05-square-wave-harmonics.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On a breadboard (189.5 kHz version)
board: half
parts:
  U1: dip8 @ e10 NE555
  Ra: resistor a11 +t11 1k
  Rb: resistor c11 c12 3.3k
  C1: capacitor i11 i7 1n
  Cc: capacitor d13 d20 10n
  PS:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  ATT:
    type: device
    at: bottom
    label: ATT 20dB
    pins: [IN, OUT]
  SA:
    type: device
    at: bottom
    label: tinySA
    pins: [RF, GND]
wires:
  - PS.+5V -- +t3 red
  - PS.GND -- -t4 black
  - +t1 -- +b1 red
  - -t1 -- -b1 black
  - +t10 -- a10 red
  - c20 -- -t20 black
  - g11 -- g9 -- b9 -- b12 orange
  - j7 -- -b7 black
  - j10 -- -b10 black
  - i13 -- +b13 red
  - g12 -- ATT.IN orange
  - ATT.OUT -- SA.RF orange
  - SA.GND -- -b19 black
```

</details>

- Feed 5 V into the top red rail (V+ of the Supplies of the Analog Discovery 3, or the 5 V of USB). The top and bottom rails are bridged at column 1
- How to insert the DIP8 and the reasoning for the supply and RESET are the same as in 3-2 of the circuits book (insert it across the gap,
  pin 4 tied to +5 V)
- Pin 2 (TRIG) and pin 6 (THR) are joined by the orange wire that goes around the left of the IC (g11 → g9 → b9 → b12).
  C1 (1 nF) goes from the column of pin 2 to GND in the bottom block, and Ra from the column of pin 7 to the top +5 V rail
- Pin 3, OUT (bottom block, column 12) goes to `ATT.IN`. ATT (the 20 dB pad) is built on a small separate board like
  3-5 and connected to the breadboard with a short coax or
  clip leads (the holes of a breadboard are not suited to 50 Ω matching at high frequency)

## Instrument settings

| General name | Value | tinySA Ultra menu |
| --- | --- | --- |
| Start and stop | 100 kHz–1.5 MHz (both versions fit up to the fifth harmonic. Even if the frequency of the 40106 version rises to 262 kHz, its fifth harmonic at 1.31 MHz still fits) | `FREQUENCY` → `START` / `STOP` |
| RBW | 10 kHz (fine enough to separate the fundamental, the harmonics and nearby signals) | `FREQUENCY` → `RBW` |
| Reference level | +10 dBm (the highest peak, −3.7 dBm, is about 1.4 divisions below the top) | `LEVEL` → `REF LEVEL` |

## Values to check

Calculated values. The amplitude (0-peak) of the nth harmonic of a square wave with High V<sub>H</sub> and Low 0 V is
(2×V<sub>H</sub>/(nπ))×\|sin(nπD)\| (π (pi); the same formula as 4-2 and 4-9 of the Analog Discovery book).
This is the voltage at the input of the pad; the voltage after the pad (into the 50 Ω of the tinySA) is
0.1001 times that (−19.99 dB). The power is V<sub>peak</sub>² / (2×50 Ω). The loss at high orders from the rise and fall times
(typically 100 ns for the NE555) is under 0.2 dB even at the fifth harmonic, so it is ignored.

**555 (D ≈ 56.6%, V<sub>H</sub> ≈ 3.3 V)**:

| Order n | Frequency | Power including the pad (calculated value) | Difference from the fundamental |
| --- | --- | --- | --- |
| 1 (fundamental) | 189.5 kHz | −3.7 dBm | 0 dB |
| 2 | 378.9 kHz | −17.5 dBm | −13.8 dB |
| 3 | 568.4 kHz | −14.9 dBm | −11.1 dB |
| 4 | 757.9 kHz | −18.3 dBm | −14.5 dB |
| 5 | 947.4 kHz | −23.3 dBm | −19.6 dB |

**40106 + 74HC14 (D ≈ 47.9%, V<sub>H</sub> ≈ 1.07 V at the input of the pad)**:

D is calculated from the typical thresholds of the datasheet (V<sub>T+</sub> 2.9 V, V<sub>T−</sub> 1.9 V at 5 V).
Inverted by the 74HC14, D is 52.1%, but the sizes of the harmonics are the same.
The frequency is written as the 177.3 kHz of the rough-guide formula of 3-8. Calculated with the same typical thresholds,
the period is 0.81×Rf×C (about 262 kHz), and it moves a lot with the spread of the thresholds.
**Find the actual fundamental on the tinySA, and read the second and higher harmonics at its integer multiples**.

| Order n | Frequency (rough guide) | Power including the pad (calculated value) | Difference from the fundamental | At exactly D = 50% |
| --- | --- | --- | --- | --- |
| 1 (fundamental) | 177.3 kHz | −13.4 dBm | 0 dB | −13.4 dBm |
| 2 | 354.6 kHz | −37.2 dBm | −23.8 dB | 0 (buried in the noise floor) |
| 3 | 531.9 kHz | −23.1 dBm | −9.7 dB | −22.9 dBm |
| 4 | 709.2 kHz | −37.3 dBm | −23.9 dB | 0 (buried in the noise floor) |
| 5 | 886.5 kHz | −27.8 dBm | −14.4 dB | −27.3 dBm |

What it shows:

- **Compare by the difference from the fundamental** (the two versions have different amplitudes, so they cannot be compared in dBm as they are).
  **In the 555, the second and fourth (even) harmonics are clearly visible at around −14 dB from the fundamental. In the 40106 version they are
  around −24 dB, about 10 dB lower than the 555**. If D were exactly 50% they would be buried in the noise floor —
  the deviation of the duty cycle from 50% can be judged from the spectrum analyzer screen alone
  (the same idea as 11-3 and 4-9 of the AD book)
- The thresholds V<sub>T+</sub> and V<sub>T-</sub> of the 40106 vary between units and with the supply voltage, and D moves with them.
  The difference (dB) between the second harmonic and the fundamental is 20 log₁₀(\|sin 2πD\| / (2\|sin πD\|)), so
  **measuring the difference lets you work back to the duty-cycle deviation of your own unit** (−24 dB means D ≈ 48%)
- 4-9 of the Analog Discovery book looks at the same idea in the 1 kHz range with an **FFT analyzer (Spectrum)**.
  The difference from a swept analyzer is in 11-1

## Verification with LTspice

`sim/05-square-wave-harmonics.cir` modeled the 555 (D = 56.6 %, V<sub>H</sub> = 3.3 V, 189.5 kHz) and the 40106 + 74HC14 (D = 47.9 %, 74HC14 output resistance 45 Ω + R<sub>s</sub> 150 Ω, V<sub>H</sub> = 5 V, 177.3 kHz) as
ideal pulse sources (rise and fall 100 ns), and read the voltage after the 20 dB pad (50 Ω) with `.four`. The power is V<sub>peak</sub>² / (2 × 50 Ω). The thresholds and duty cycles are the values in the text, not measured.

<details><summary>Results table</summary>

| Version | Order | Power / difference from the fundamental in the text | LTspice | Result |
| --- | --- | --- | --- | --- |
| 555 | 1 | −3.7 dBm / 0 dB | −3.7 dBm / 0 dB | Agrees |
| 555 | 2 | −17.5 dBm / −13.8 dB | −17.5 dBm / −13.7 dB | Agrees |
| 555 | 3 | −14.9 dBm / −11.1 dB | −14.9 dBm / −11.2 dB | Agrees |
| 555 | 4 | −18.3 dBm / −14.5 dB | −18.3 dBm / −14.6 dB | Agrees |
| 555 | 5 | −23.3 dBm / −19.6 dB | −23.5 dBm / −19.8 dB | Agrees (the fifth harmonic loses about 0.15 dB to the 100 ns rise time) |
| 40106 + 74HC14 | 1 | −13.4 dBm / 0 dB | −13.4 dBm / 0 dB | Agrees |
| (same) | 2 | −37.2 dBm / −23.8 dB | −37.0 dBm / −23.6 dB | Agrees |
| (same) | 3 | −23.1 dBm / −9.7 dB | −23.1 dBm / −9.7 dB | Agrees |
| (same) | 4 | −37.3 dBm / −23.9 dB | −37.1 dBm / −23.8 dB | Agrees |
| (same) | 5 | −27.8 dBm / −14.4 dB | −27.9 dBm / −14.6 dB | Agrees |

</details>

The frequencies in the text (189.5 kHz, 177.3 kHz), D (56.6 %), the voltage at the input of the pad (1.07 V) and the current at High (62 mA) also agree by arithmetic. Deriving D from the thresholds (V<sub>T+</sub> 2.9 V, V<sub>T−</sub> 1.9 V) and the High of the NE555 output (3.3 V) are datasheet values, outside the scope of SPICE.

## Sources

Original work. The 555 astable connection is from 3-2 of the circuits book, and the RC oscillation of the 40106 from 3-8 of the circuits
book. V<sub>OH</sub> of the NE555, the
output current and thresholds of the CD40106B, and the output rating and V<sub>OH</sub>, V<sub>OL</sub> of the SN74HC14 are from the TI datasheets
([NE555](https://www.ti.com/lit/ds/symlink/ne555.pdf), [CD40106B](https://www.ti.com/lit/ds/symlink/cd40106b.pdf),
[SN74HC14](https://www.ti.com/lit/ds/symlink/sn74hc14.pdf)). The Fourier-series formula of the rectangular wave is the same as in 4-2 and 4-9 of the Analog Discovery book.
The pad values are the same 20 dB T pad as in 0-3.
