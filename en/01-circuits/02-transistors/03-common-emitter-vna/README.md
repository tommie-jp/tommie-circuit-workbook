---
title: "Side note: 2-3 the common-emitter amplifier on the VNA — S21 with the 50 Ω of CH1 as the load, and the equivalent circuit of the input (S11)"
ja: 8cbc0952753d1d7c2fc6b4213c30891e78e7200c
---

# Side note: 2-3 the common-emitter amplifier on the VNA — S21 with the 50 Ω of CH1 as the load, and the equivalent circuit of the input (S11)

A side note to [2-3 Common-Emitter Amplifier](../03-common-emitter.md). It is not an exercise, so it does not appear in the contents or the progress table. The circuit and the parts are those of 2-3 (what changes when the VNA is connected is in the first bullet below).

Connect a VNA (LiteVNA64) in place of W1, CH1 and CH2 of the AD (Fig. 1), and look at the transmission (S21) from 50 kHz to 100 MHz (Fig. 2).
How to read S21, S11 and the Smith chart, and the THRU calibration, are the same as in [the side note to 2-2](../02-emitter-follower-vna/README.md).

- Connect CH0 (through the attenuator) to the left end of `CIN` (input column 5) and CH1 to the right end of `COUT` (output column 27)
  (Fig. 1). Connect to the breadboard with SMA-to-clip cables, plugging in the **center conductor and the shield as a pair**. The shield goes to the − rail
  right next to the signal hole, with wires as short as possible (a long GND return upsets the response from around 10 MHz)
- The output of the VNA is below 0 dBm (1 mW), but it depends on the model and the frequency (0-3 of the NanoVNA book).
  Taking −7 dBm as a rough guide, that is 0.28 Vpp into 50 Ω, which is too large for this circuit. The input of an amplifier with a gain of 79 times
  should be kept to a few mV. **Stack two 20 dB SMA attenuators (40 dB in total) on CH0 and
  do the THRU calibration with them in place** (the calibration removes the attenuators' share). With 40 dB the amplitude at the base is about 6 mVpp
  (with a single 20 dB it is about 55 mVpp; the collector current swings to its limit and the waveform is clipped)

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/03-common-emitter-vna/breadboard/README.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 1 VNA hookup (center + shield in pairs)
board: half
parts:
  R1: resistor b3 b9 20k
  R2: resistor c9 c13 10k
  RC: resistor b15 b20 2.2k
  Q1: transistor e19(B) e20(C) e21(E) 2SC1815 cap=below
  CIN: capacitor/film d5 d9 1uF
  RE: resistor a21 -t21 1k cap=left
  CE: capacitor/electrolytic b21(+) b26(-) 100uF cap=above v=16V
  COUT: capacitor/film d20 d27 1uF
  AD:
    type: device
    at: top
    label: AD (supply)
    pins: [V+, GND]
  CH0:
    type: device
    at: top
    label: CH0 (via 20 dB ATT ×2)
    pins: [shield, center]
  CH1:
    type: device
    at: top
    label: CH1
    pins: [center, shield]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - CH0.center -- a5 yellow
  - CH0.shield -- -t4 black
  - CH1.center -- a27 orange
  - CH1.shield -- -t28 black
  - +t3 -- a3 red
  - a13 -- -t13 black
  - e9 -- d19 orange [v-10]
  - +t15 -- a15 red
  - a26 -- -t26 black
```

</details>

Fig. 2 is a graph of S21 **calculated** with the transistor replaced by its small-signal model (hybrid-π (pi))
(it is not a VNA screen).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/03-common-emitter-vna/graph/README.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 2 S21 (calculated), +10.6 dB, 180°, −3 dB at 13 MHz
x: Frequency Hz log 50k..100M
y:
  - Magnitude dB
  - Phase deg
lines:
  S21 (calculated) dB:
    - 50k 10.60
    - 549.8k 10.60
    - 1.05M 10.58
    - 2.049M 10.50
    - 3.049M 10.37
    - 4.048M 10.20
    - 5.048M 9.99
    - 7.046M 9.48
    - 9.046M 8.89
    - 11.04M 8.24
    - 13.04M 7.58
    - 15.04M 6.92
    - 20.04M 5.35
    - 25.04M 3.94
    - 30.04M 2.69
    - 40.03M 0.63
    - 50.02M -1.01
    - 60.02M -2.32
    - 70.02M -3.39
    - 80.01M -4.28
    - 90M -5.04
    - 100M -5.71
  S21 phase (calculated) deg:
    - 50k 180.0
    - 549.8k 177.2
    - 1.05M 174.6
    - 2.049M 169.5
    - 3.049M 164.5
    - 4.048M 159.7
    - 5.048M 155.0
    - 7.046M 146.3
    - 9.046M 138.4
    - 11.04M 131.4
    - 13.04M 125.2
    - 15.04M 119.7
    - 20.04M 108.2
    - 25.04M 99.0
    - 30.04M 91.2
    - 40.03M 78.2
    - 50.02M 67.0
    - 60.02M 56.5
    - 70.02M 46.2
    - 80.01M 35.9
    - 90M 25.1
    - 100M 13.8
notes:
  - level 0dB
  - level 7.6dB
  - mark 1M
  - mark 13M
  - mark 50M
```

</details>

- The dashed line at 0 dB is the thru. At low frequencies S21 is **about +10.6 dB
  (|S21| ≈ 3.4) with a phase of 180°** (inverted). It is much smaller than the 79 times (+38 dB) seen on the oscilloscope because
  **the 50 Ω of CH1 loads the collector through `COUT`**. The gain drops to gm × (RC ∥ 50 Ω)
  = 35.8 mA/V × 48.9 Ω ≈ **1.75 times**
- On the input side, the input impedance of the amplifier seen from the 50 Ω of CH0 is high, R1 ∥ R2 ∥ β·re
  = 6.7 kΩ ∥ 4.2 kΩ ≈ **2.6 kΩ** (β (beta) = hFE = 150; re = 26 mV ÷ Ie ≈ 28 Ω is the resistance inside the emitter seen in 2-2). It hardly loads the 50 Ω, so the base gets
  about twice the voltage it would have if connected straight to a 50 Ω line. S21 ≈ 2 × 1.75 ≈ 3.4 (+10.6 dB) is the product of these two.
  S11 (Fig. 3) is near the right end of the Smith chart also because the input has a high impedance
- **There is no corner at the low end.** `CIN` with 50 Ω + 2.6 kΩ gives about 60 Hz, `COUT` with 2.2 kΩ + 50 Ω gives
  about 70 Hz, and `CE` with the about 29 Ω seen from the emitter (re plus the share of the source) gives about 56 Hz. All are far below the VNA's
  lower limit of 50 kHz, so the response is flat from 50 kHz. To see the low corner, use the network
  analyzer of the AD (from 1 Hz)
- **The high end is −3 dB at 13 MHz** (+7.6 dB), and about −1.0 dB at 50 MHz (below the thru). The phase also
  lags further and further from 180°. What counts is the pole on the input side:
  - The fT of the 2SC1815 drops as the current and V<sub>CE</sub> get smaller. The 80 MHz (minimum) of the datasheet is the value at
    V<sub>CE</sub> 10 V and I<sub>C</sub> 1 mA; for this circuit (0.93 mA, about 2 V) around 45 MHz is assumed.
    Because gm is large, the base-emitter capacitance is also large, Cπ = gm / (2π fT) ≈ 127 pF
  - C<sub>ob</sub> (Cµ) is 4 pF at a VCB of about 1.3 V. Through the Miller effect (the capacitance between base and collector
    looks larger by the gain) it looks like (1 + gm × 48.9 Ω) ≈ 2.8 times that, about 11 pF (much lighter than the about 80 times with a 2.2 kΩ load)
  - The sum of these is charged through the base spreading resistance (rbb′, about 50 Ω) and the 50 Ω of the source, so
    a pole (the frequency at which the gain starts to fall) forms around 1 / (2π × about 100 Ω × about 138 pF) ≈ 12 MHz
  - The lead wires of the SMA-to-clip cables (about 80 nH for 10 cm) and the stray capacitance of the breadboard holes (a few pF each)
- Values used in the calculation of Fig. 2: Ic 0.93 mA, hFE 150, fT 45 MHz, Cob 4 pF and rbb′ 50 Ω, plus 80 nH of clip lead (input and output)
  and 5 pF of stray capacitance at each node. Where the fall really starts depends on the length of the leads and how the circuit is built

The input side (S11) is replaced by an equivalent circuit, as in 2-2, and drawn in Fig. 3. In order from CH0, place the clip lead (80 nH), the stray capacitance of the base node (5 pF),
the bias R1 ∥ R2 (6.7 kΩ) and rbb′ (50 Ω), and last, in parallel, the input of the transistor rπ (= β / gm ≈ 4.2 kΩ) and
Cπ with the Miller share added (127 pF + 11 pF ≈ 138 pF). The emitter is tied to AC GND by `CE`.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/03-common-emitter-vna/vna/README.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: litevna64
sweep: 50k-100M 201
title: Fig. 3 Input S11 (calculated), low end at Smith right
dut:
  - series L 80n
  - shunt C 5p
  - shunt R 6k7
  - series R 50
  - shunt R 4k2
  - shunt C 138p
  - open
traces:
  - S11 logmag
  - S11 smith
markers:
  - 1M
  - 13M
  - 50M
```

</details>

- Fig. 2 and Fig. 3 are calculated, not measured. After measuring, put the Touchstone file (`.s2p`) next to the exercise file and overlay it on Fig. 3 with `data:`

## Verification with LTspice

S21 was read with `../sim/03-common-emitter.cir`, the same file as in 2-3. The model of Q1 is also the same as in 2-3. This is the VNA arrangement with a 50 Ω source and load (small signal, without the 20 dB ATT); the clip leads and the stray capacitance are not included.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| S21 (1 MHz, 50 Ω load) | +10.6 dB | +10.9 dB | Agrees |
| S21 (13 MHz) | +7.6 dB (the −3 dB point) | +7.6 dB | Agrees |
| S21 (50 MHz) | about −1.0 dB | −1.7 dB | Agrees (Fig. 2 includes 80 nH of lead and 5 pF of stray capacitance) |

</details>

## Sources

Original work.
