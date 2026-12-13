---
book: circuits
chapter: 9
id: 9-9
title: Two-Transistor Radio — RF Amplification + AF Amplification
tier: 200
source: 自作
board: BB
era: 古
ja: 240d7a0aa21616e6c636a6b8d0cef1d0c12c8cc0
---

# 9-9 Two-Transistor Radio — RF Amplification + AF Amplification

The one-transistor radio of 9-3 amplified the high frequency with one transistor, detected it with a diode, and drove
the crystal earphone directly. Here **one more transistor, an amplifier stage for the low frequency (audio), is added after the detector**.
About 7 times at high frequency and about 100 times at low frequency give a voltage gain of about 700 in all.
In addition, the detector diode is close to square-law detection at small amplitudes, and its efficiency rises with larger input, so
hearing medium-wave (531–1602 kHz) stations with the bar antenna alone is limited to places where the radio waves are strong.

There is one more difference from 9-3. **The signal goes from the antenna to the base of Q1 through the secondary winding
of the bar antenna (a link coil)**. Connecting the input of Q1 (a few kΩ) straight to the tuning tank
drops the Q of the tank to near 1, and the stations cannot be separated. 9-3 avoided this by loose coupling through a small coupling capacitor (22 pF),
but here the winding does the same job. With a turns ratio of 10:1
the impedance looks 1/100 as large, so the base can be driven at a low impedance
while keeping the Q of the tank.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/09-two-transistor-radio.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two-transistor radio, W1 AM in, CH2 RF, CH1 audio
parts:
  W1: sine 2,4 2,6 l=$\mathrm{W1}$
  GW: ground 2,6
  CT: capacitor 2,4 3,4 10p
  VC1: capacitor-var 4,4 4,6 l=$\mathrm{VC}_1$
  GVC: ground 4,6
  T1: transformer 7,5
  GT2: ground 9,6
  C1: capacitor 9,5 10,5 0.01u
  M2: voltmeter 10,5 10,7 l=$\mathrm{CH2}$
  GM2: ground 10,7
  Q1: npn 13,5
  GE1: ground 13,6
  Rb1: resistor 11,3 13,3 220k
  Rc1: resistor 14,3 14,1 1.5k
  VCC1: vcc 14,1 5V
  D1: diode 14,3 16,3 1N60
  C3: capacitor 17,3 17,5 2200p
  GC3: ground 17,5
  R3: resistor 19,3 19,5 4.7k
  GR3: ground 19,5
  C4: capacitor 19,3 21,3 1u
  Q2: npn 23,5
  GE2: ground 23,6
  Rb2: resistor 21,3 23,3 470k
  Rc2: resistor 24,3 24,1 4.7k
  VCC2: vcc 24,1 5V
  EAR: earphone 26,3 26,5 l=$\mathrm{EAR}$
  GEAR: ground 26,5
  M1: voltmeter 28,3 28,5 l=$\mathrm{CH1}$
  GM1: ground 28,5
wires:
  - 3,4 -- 4,4
  - T1.A1 -| 4,4
  - T1.A2 -| 4,6
  - T1.B1 -| 9,5
  - T1.B2 -| 9,6
  - 10,5 -- 11,5
  - 11,3 -- 11,5
  - 11,5 -- Q1.B
  - 13,3 -- Q1.C
  - 13,3 -- 14,3
  - Q1.E -- 13,6
  - 16,3 -- 17,3 -- 19,3
  - 21,3 -- 21,5
  - 21,5 -- Q2.B
  - 23,3 -- Q2.C
  - 23,3 -- 24,3
  - Q2.E -- 23,6
  - 24,3 -- 26,3 -- 28,3
style:
  grid: on
  pitch: 1.2
```

</details>

`+5V` is the power output V+ of the Analog Discovery (5 V in Supplies of WaveForms). When listening to broadcasts,
remove W1, C<sub>T</sub>, CH1 and CH2; three AA batteries (4.5 V) also work.

- **Tuning (primary of T1 + VC1)**: T1 is a bar antenna (an antenna with a coil wound on a ferrite rod;
  the rod gathers the magnetic field of the radio wave). If the primary inductance is about 530 µH,
  VC1 (a polyvaricon of the 160 pF class) and the stray capacitance of the wiring (about 10 pF)
  make f = 1/(2π√(LC) (π is pi)) cover **531 kHz (C ≈ 170 pF) to 1602 kHz (C ≈ 18.6 pF)**.
  Slide the coil along the core to set the lower end
- **RF amplification (Q1)**: secondary winding → C1 → base of Q1. The bias is the same collector feedback as 9-3
  (R<sub>b1</sub> 220 kΩ, R<sub>c1</sub> 1.5 kΩ). C1 is a coupling capacitor that keeps the secondary winding from dropping
  the DC of the base to GND
- **Detection (D1)**: as in 9-3, the diode is connected straight to the collector, and a DC bias current is passed through it in advance.
  But the detector load R3 is lowered from 100 kΩ to **4.7 kΩ**. The input of the next stage Q2 (about 3.0 kΩ)
  is placed in parallel with the AC load through C4, so the ratio to the DC load, (4.7k‖3.0k) / 4.7k ≈ 0.39, is
  the upper limit of the modulation depth that can be detected without distorting the sound (negative peak clipping). If R3 stayed at 100 kΩ,
  this ratio would fall to 0.03, and even ordinary broadcasts (modulation depth around 30%) would sound crushed.
  Negative peak clipping is the flattening of the troughs of the detected wave because the AC load is heavier than the DC load
- **AF amplification (Q2)**: C4 blocks DC, Q2 (collector feedback, R<sub>b2</sub> 470 kΩ,
  R<sub>c2</sub> 4.7 kΩ) amplifies, and the collector drives the crystal earphone (EAR).
  EAR does not pass DC (it is a capacitor of about 15 nF), so it may be connected straight to the collector
- C3 (2200 pF) drops the 1 MHz left after detection to GND. 72 Ω at 1 MHz, 72 kΩ at 1 kHz

**Calculated operating point** (V<sub>CC</sub> = 5 V, hFE = 200, V<sub>BE</sub> = 0.6 V, forward voltage of D1 0.25 V):

| Stage | Equation | Result |
| --- | --- | --- |
| Q1 | I<sub>C1</sub> and the current of D1, (V<sub>C1</sub> − 0.25 V)/R3, flow through R<sub>c1</sub> | V<sub>C1</sub> ≈ 2.2 V, I<sub>C1</sub> ≈ 1.45 mA, D1 ≈ 0.42 mA |
| Q2 | I<sub>C2</sub> = (5 − 0.6)/(R<sub>b2</sub>/hFE + R<sub>c2</sub>) | I<sub>C2</sub> ≈ 0.62 mA, V<sub>C2</sub> ≈ 2.1 V |

The operating point in LTspice (a substitute model with hFE = 250, V<sub>BE</sub> = 0.65 V) is V<sub>C1</sub> = 2.04 V, I<sub>C1</sub> = 1.59 mA, I<sub>D1</sub> = 0.38 mA,
V<sub>C2</sub> = 1.86 V, I<sub>C2</sub> = 0.67 mA. It differs from the calculated values above (hFE = 200) by about 10%, from the different assumed hFE.

**Rough guide to the gain** (calculated values):

- Q1 (1 MHz): g<sub>m1</sub> = 1.45 mA / 26 mV ≈ 56mS. The AC load of the collector is R<sub>c1</sub> (1.5 kΩ) in parallel with
  the path through D1 to C3. D1 carries the bias current and looks like a small resistance
  (r<sub>d</sub> = N·V<sub>T</sub> / I<sub>D</sub> ≈ 90 Ω, about 110 Ω with the series resistance added), and C3 (2200 pF) is 72 Ω at 1 MHz, so
  this path is only about 130 Ω. The load becomes about 120 Ω, and A<sub>v1</sub> ≈ 56mS × 0.12 kΩ ≈ **7 times (17 dB)**.
  Even taking the detector input as R3/2 (about 2.35 kΩ), the gain does not reach 50 (that was the mistake of considering only R3 as the load).
  Making C3 smaller raises the gain, but weakens its power to drop the 1 MHz
- Miller effect: the collector-base capacitance looks (1 + gain) times larger from the base.
  The gain of this stage is small, and the base is driven by the low impedance of the secondary winding, so the gain is hardly reduced
- Detection: while the carrier at the collector is a few tens of mVpp, the diode is close to square-law detection even with the bias current,
  and the audio is proportional to the square of the carrier amplitude. The 1 kHz component in LTspice is a detector output of about 0.3 mVpp (CH1 about 50 mVpp) with a 3 mVpp carrier on CH2,
  8 mVpp (CH1 0.27 Vpp) at 6 mVpp, 15.5 mVpp (CH1 0.89 Vpp) at 10 mVpp, and 22 mVpp (CH1 1.6 Vpp) at 12 mVpp.
  The higher the amplitude, the higher the detection efficiency. Square-law detection also produces second-order distortion; the component at twice the frequency on CH1 is
  7% (6 mVpp) to 18% (12 mVpp) of the fundamental
- Q2 (1 kHz): g<sub>m2</sub> = 0.62 mA / 26 mV ≈ 24mS. The load is R<sub>c2</sub> (4.7 kΩ) in parallel with
  EAR (capacitive, about 10.6 kΩ at 1 kHz), |Z| ≈ 4.3 kΩ. A<sub>v2</sub> ≈ **100 times (40 dB)**, inverting (105 times in the LTspice small signal).
  The input impedance is r<sub>π</sub> (= hFE / g<sub>m2</sub>, about 8.3 kΩ) in parallel with the Miller part of R<sub>b2</sub>, about 3.0 kΩ.
  R<sub>b2</sub>, which returns from the collector to the base, also looks 1/(1 + gain) as large from the base by the Miller effect,
  470 kΩ/101 ≈ 4.7 kΩ

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/09-two-transistor-radio.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard — RF left, detector and AF right
board: full
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery (power, W1)
    pins: [GND, V+, W1]
  VC1:
    type: device
    at: top
    label: Polyvaricon 160pF
    pins: [E, A]
  BAR:
    type: device
    at: top
    label: Bar antenna (primary P, secondary S)
    pins: [P1, S1, P2, S2]
  ADM:
    type: device
    at: bottom
    label: Analog Discovery (CH2, CH1)
    pins: [2+, 2-, 1-, 1+]
  EAR:
    type: device
    at: bottom
    label: Crystal earphone
    pins: [A, B]
  CT: capacitor/ceramic c15 c19 10p
  C1: capacitor/ceramic d22 d25 0.01u
  Rb1: resistor b25 b29 220k
  Q1: transistor e25(B) e29(C) e33(E) 2SC1815 cap=below
  Rc1: resistor a29 +t29 1.5k
  D1: diode c29(A) c41(K) 1N60
  R3: resistor a41 -t41 4.7k
  C3: capacitor/ceramic b41 b45 2200p
  C4: capacitor/film d41 d47 1u
  Q2: transistor e47(B) e48(C) e49(E) 2SC1815 cap=below
  Rb2: resistor c47 c53 470k cap=below:1.5,0
  Rc2: resistor a48 +t48 4.7k cap=left
wires:
  - AD.V+ -- +t3 red
  - AD.GND -- -t1 black
  - AD.W1 -- a15 yellow
  - VC1.E -- -t17 black
  - VC1.A -- a19 yellow
  - BAR.P1 -- a20 yellow
  - b19 -- b20 yellow
  - BAR.P2 -- -t37 black
  - BAR.S1 -- a22 yellow
  - BAR.S2 -- -t39 black
  - e22 -- f22 blue
  - ADM.2+ -- j22 blue
  - ADM.2- -- -b24 black
  - a33 -- -t33 black
  - a45 -- -t45 black
  - a49 -- -t49 black
  - b48 -- b53 orange
  - e53 -- f53 green
  - h53 -- h52 green
  - ADM.1+ -- j52 orange
  - ADM.1- -- -b40 black
  - EAR.A -- j53 green
  - EAR.B -- -b55 black
  - +t30 -- +t32 red
  - -t30 -- -t32 black
  - -b30 -- -b32 black
  - -t61 -- -b61 black
```

</details>

On a full-size (63-column) breadboard, the stages are lined up from the left in the order tuning → RF amplification → detection → AF amplification.
There is one Analog Discovery, but the figure splits it into two boxes so that the wires do not cross. The upper box is the power supply and W1, and the lower box is CH2 and CH1 of the oscilloscope.
Upper red rail = +5 V (V+ of the AD, red), upper blue rail = GND (GND of the AD, black). A black wire in column 61 crosses to the lower − rail.
Some full-size breadboards have power rails that are split left and right at the center (between columns 31 and 32).
Short wires in columns 30–32 (red for +, black for −) bridge the breaks in the upper + and −, and the lower − (they do no harm on a breadboard that is not split).

- **Tuning (columns 15–22)**: insert W1 (yellow) in `a15`, and go to column 19 through C<sub>T</sub> (c15–c19).
  The A terminal of the polyvaricon (`a19`) goes in column 19. The primary P1 of the bar antenna is inserted in `a20` and joined to column 19 by the short yellow wire in row b (b19–b20)
  (so that two wires do not pass over the holes of the same column).
  The E terminal, P2 and S2 go to the upper − rail. The secondary S1 is `a22`. Yellow is the high-frequency wiring on the antenna side
- **CH2**: column 22 (the output of the secondary winding, before C1) crosses to the lower block by the blue e–f wire, and 2+ is inserted in `j22`. The same place as CH2 in the schematic
- **Q1 (row e of the upper block)**: column 25 B, column 29 C, column 33 E.
  - Base (column 25): the right pin of C1 (d22–d25) and the left pin of Rb1 (b25–b29)
  - Collector (column 29): Rc1 vertically from `a29` to the upper + rail, the right pin of Rb1, and the anode of D1 (`c29`)
  - Emitter (column 33): a black wire from `a33` to the − rail
- **Detection (column 41)**: the cathode of D1 (`c41`), R3 (vertically from `a41` to the − rail), C3 (b41–b45, with column 45 to the − rail), and the left pin of C4 (`d41`)
- **Q2 (row e, column 47 B, column 48 C, column 49 E)**: its pins are inserted close together, so the collector is brought out to column 53 by the orange wire (b48–b53).
  - Base (column 47): the right pin of C4 (`d47`) and the left pin of Rb2 (c47–c53)
  - Collector (column 48): Rc2 from `a48` to the + rail. The right pin of Rb2 is in column 53
  - Emitter (column 49): from `a49` to the − rail
  - A green wire takes e–f of column 53 to the lower block; A of the crystal earphone goes in `j53`, and B of the earphone to the lower − rail.
    1+ of CH1 (orange) is inserted in `j52`, branched to column 52 by the short green wire in row h (h53–h52) (so that it does not cross the earphone wire)
- 2− and 1− (black) of the AD go to the lower − rail. When listening to broadcasts, pull out the W1, CH1 and CH2 wires and C<sub>T</sub>
- Keep the wires of the high-frequency part (columns 16–41) as short as possible. If they are long, the output of Q1 loops around to the input side and oscillation becomes likely

## Instrument settings

In place of a broadcast, feed in **1 MHz amplitude-modulated (AM)** from W1. W1 is poured weakly onto the top of the tuning tank through C<sub>T</sub> (10 pF).
C<sub>T</sub> is in parallel with the tank, so turn VC1 a little less, by the amount of C<sub>T</sub>, than the point that tunes to 1 MHz
(about 48 pF in total for the tank).

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V (on) |
| Wavegen W1 | Sine 1 MHz, Modulation: AM, 1 kHz Sine, modulation depth 30%. Turn the amplitude down until the carrier on CH2 is 10 mVpp (rough guide 100 mVpp — the secondary winding makes it 1/10) |
| Scope | CH2 = output of the secondary winding (before C1, RF input), 5 mV/div. CH1 = collector of Q2 (audio output), 200 mV/div (0.9 Vpp is 4.5 divisions). CH1 carries the audio on a DC of about 1.9 V, so cancel the DC with Offset. The trigger is the rising edge of CH1 at 1.9 V |

The point where turning VC1 makes the amplitude of CH1 largest is the 1 MHz tuning point. Off tune, both CH2 and CH1 get smaller
(the Q of the tank is the selectivity itself).

## Instrument screen

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/09-two-transistor-radio-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 RF in CH2 (1MHz, AM 30% 1kHz), audio out CH1
time: 200us/div
trigger: ch1 rising 1.9V
ch1: {wave: sine 1kHz 0.9Vpp phase 180deg offset 1.9V, range: 200mV/div, position: -9.5div}
ch2: {wave: = 5mV * (1 + 0.3 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 1MHz * t), range: 5mV/div, position: -2.0div}
measure: [vpp, freq]
```

</details>

- On CH2 the 1 MHz carrier looks like a filled band, and its **envelope swells at 1 kHz**.
  The Vpp is 13 mVpp (= 10 mVpp × 1.3) at the peaks of the envelope and 7 mVpp at the troughs
- CH1 is the 1 kHz wave taken from the envelope and amplified, about **0.9 Vpp** (the 1 kHz component in LTspice is 0.89 Vpp. About 10% second-order distortion rides on it; the figure draws a sine wave). Q2 inverts it, so
  **CH1 is at a trough at the peaks of the envelope** (phase 180°). The 1 MHz has disappeared in detection

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/09-two-transistor-radio-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 RF in CH2 zoomed, unmodulated 1MHz 10mVpp
time: 0.5us/div
trigger: ch2 rising 0V
ch2: {wave: sine 1MHz 10mVpp, range: 2mV/div}
measure: [vpp, freq]
```

</details>

Turning off the modulation of W1 (an unmodulated carrier) and setting the time axis to 0.5 µs/div shows that the inside of the band is a 1 MHz sine wave.
The analog inputs of the AD3, with the BNC adapter, have a bandwidth of 30 MHz or more (−3 dB) and stay within −0.1 dB up to 6 MHz, so 1 MHz is seen in its true shape. Even connected straight to the 2×15-pin header they have 9 MHz (−3 dB) and 2.9 MHz (−0.5 dB), and 1 MHz can be read.

### Looking at the tuned circuit alone with the VNA

Taking only the primary of the bar antenna in parallel with the tuning capacitance out of the circuit and measuring it with a LiteVNA64 without a broadcast signal is in a side note, [9-9 the tuned circuit on the VNA (in Japanese)](../../../01-circuits/09-rf/09-two-transistor-radio-vna/README.md). S21 shows a deep dip at f<sub>0</sub> ≈ 0.998 MHz, and the dip moves as VC1 is turned (calculated).

## Values to check

Calculated values and LTspice values ("Verification with LTspice" below).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Collector voltage of Q1 | About 2.0–2.2 V | The bias current of D1 (about 0.4 mA) also flows through R<sub>c1</sub> |
| Collector voltage of Q2 | About 1.9–2.1 V | The operating point is about half the supply |
| CH2 (output of the secondary winding, unmodulated) | 10.0 mVpp, 1.000 MHz | The secondary winding gives 1/10 of the primary |
| CH2 (30% AM) | 13.0 mVpp at the peaks of the envelope, 7.0 mVpp at the troughs | Modulation depth = (13 − 7)/(13 + 7) = 0.3 |
| Carrier at the collector of Q1 | About 110 mVpp at the peaks of the envelope | RF gain about 7–9 times (6.8 times at small signal) |
| Detector output (R3) | About 15 mVpp, 1 kHz | Close to square-law detection; the larger the carrier, the higher the efficiency |
| CH1 (collector of Q2) | About 0.9 Vpp, 1.000 kHz, opposite in phase to the envelope | AF gain about 100 times (40 dB). About 1.6 Vpp with the carrier at 12 mVpp |

- Overall, a carrier of 10 mVpp at the base gives 0.9 Vpp of audio. Compared with putting the detector output of the one-transistor radio (9-3)
  straight into the earphone, the sound is 40 dB (100 times) louder
- Raising the carrier on CH2 to near 30 mVpp makes the collector of Q2 flatten on the 0 V and 5 V sides.
  With a modulation depth of 50% or more, the negative peak clipping of the detector (upper limit 0.39) crushes the troughs of CH1 first
- Returning R3 to 100 kΩ makes one side of the CH1 waveform flat even at 30% modulation. You can confirm the ratio of the AC and DC loads
  of the detector

## Verification with LTspice

The decks are `sim/09-two-transistor-radio.cir` (transient analysis. An AM 1 MHz is fed into the output of the secondary winding, and the amplitude is swept with `hf`) and
`sim/09-two-transistor-radio-ac.cir` (small-signal gain). The models are the same 2SC1815 substitute as 9-25
(IS = 2 × 10<sup>−14</sup>, BF = 250, VAF = 100, RB = 30 Ω, CJE = 8 pF, CJC = 2 pF, TF = 2 ns) and
a 1N60 substitute (IS = 250 nA, N = 1.3, RS = 20 Ω, CJO = 1 pF; a rough guide set so that 0.25 V forward gives 0.4 mA).
They are assumptions made from rough guides, not measured values.

<details><summary>Results table</summary>

| Item | Calculated value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| V<sub>C1</sub>, I<sub>C1</sub>, I<sub>D1</sub> | 2.2 V, 1.45 mA, 0.42 mA | 2.04 V, 1.59 mA, 0.38 mA | Nearly agrees (difference from the assumed hFE of 250) |
| V<sub>C2</sub>, I<sub>C2</sub> | 2.1 V, 0.62 mA | 1.86 V, 0.67 mA | Nearly agrees (same as above) |
| RF gain (1 MHz, small signal) | 51 times (old) | 6.8 times | Fixed (about 7 times. r<sub>d</sub> of D1 and C3 load it) |
| AF gain (1 kHz, small signal) | About 100 times | 105 times | Agrees |
| Detector output (carrier on CH2 10 mVpp) | 23 mVpp (old, at 3 mVpp) | 15.5 mVpp (about 0.3 mVpp at 3 mVpp) | Fixed (square-law detection depends strongly on amplitude) |
| Audio on CH1 | 2.3 Vpp (old, at 3 mVpp) | 0.89 Vpp (at 10 mVpp), 50 mVpp (at 3 mVpp) | Fixed (the rough guide for W1 set to 10 mVpp) |
| Tuning range (L = 530 µH) | 531 kHz to 1602 kHz | 530.2 kHz at 170 pF, 1602 kHz at 18.6 pF | Agrees (19 pF gives 1586 kHz, so it was fixed to 18.6 pF) |

</details>

The reception of broadcasts itself and the sensitivity of the bar antenna are set by the radio waves and the antenna, so they are out of scope for the simulation.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| T1 | Bar antenna (with secondary winding, ferrite) | Primary about 530 µH, turns ratio about 10:1 |
| VC1 | Polyvaricon (for AM, 160 pF class) | Maximum about 160 pF |
| Q1, Q2 | NPN transistor | 2SC1815 (GR) |
| D1 | Germanium diode | 1N60 |
| C1 | Ceramic capacitor | 0.01 µF |
| C3 | Ceramic capacitor | 2200 pF |
| C4 | Film capacitor | 1 µF |
| R<sub>b1</sub>, R<sub>c1</sub> | Resistor (1/4 W) | 220 kΩ, 1.5 kΩ |
| R3 | Resistor (1/4 W) | 4.7 kΩ |
| R<sub>b2</sub>, R<sub>c2</sub> | Resistor (1/4 W) | 470 kΩ, 4.7 kΩ |
| EAR | Crystal earphone (ceramic type) | About 15 nF |
| C<sub>T</sub> | Ceramic capacitor (for the test) | 10 pF |
| — | Power supply | V+ of the Analog Discovery (5 V), or three AA batteries |

- The primary inductance differs between products (around 330 µH is for a 260 pF variable capacitor).
  Choose a bar antenna that matches the variable capacitor you use, or slide the coil along the core to match
- The pins of the 2SC1815 are E, C, B from the left with the flat face toward you

## Sources

Original work.
The capacitance of the crystal earphone is the same premise as 9-3 (a commercial ceramic earphone of 15000 pF).
The AM modulation of Wavegen in WaveForms is from the
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual).
