---
title: "Side note: 2-2 the emitter follower on the VNA — S21 from 50 kHz to 100 MHz and the equivalent circuit of the input (S11)"
ja: 3f21307ec42b9998b2606f495df54305e76541a7
---

# Side note: 2-2 the emitter follower on the VNA — S21 from 50 kHz to 100 MHz and the equivalent circuit of the input (S11)

A side note to [2-2 Emitter Follower](../02-emitter-follower.md). It is not an exercise, so it does not appear in the contents or the progress table. The circuit and the parts are those of 2-2 (what changes when the VNA is connected is in the first bullet below).

Connect a VNA (vector network analyzer; the standard one in this book is the LiteVNA64) in place of W1, CH1 and CH2 of the AD (Fig. 1),
and look at the transmission (S21) from 50 kHz to 100 MHz (Fig. 2). The NanoVNA-H4 measures it with the same procedure.
S21 is the fraction of the signal sent out of CH0 that reaches CH1,
expressed in dB (seen in 1-5; 0 dB is 1 times). S11 is the fraction that is reflected back at the input.

- Connect CH0 (through the attenuator) to the − side of `CIN` (input column 4) and CH1 to the − side of `COUT` (output column 18)
  (Fig. 1). **Remove RL** — the 50 Ω of CH1 becomes the load as it is. Connect to the breadboard with SMA-to-clip cables, plugging in the **center conductor and the shield as a pair**. The shield goes to the − rail
  right next to the signal hole, with wires as short as possible (a long GND return upsets the response from around 10 MHz)
- The output of the VNA is too large for this circuit (when the output drives 50 Ω, the 0.83 mA of the emitter
  clips the bottom half). **Put a 20 dB SMA attenuator on CH0 and
  do the THRU calibration with it in place** (the calibration removes the attenuator's share)
- The power supply is as before, V+ (5 V) of the AD to columns 1 and 2 at the left end

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/02-emitter-follower-vna/breadboard/README.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 1 VNA hookup (center + shield pairs, no RL)
board: half
parts:
  R1: resistor b5 b10 22k
  R2: resistor a10 -t10 10k
  CIN: capacitor/electrolytic d4(-) d10(+) 10uF v=16V
  Q1: transistor e10(B) e12(C) e14(E) 2SC1815
  RE: resistor a14 -t14 1k
  COUT: capacitor/electrolytic b14(+) b18(-) 10uF v=16V
  AD:
    type: device
    at: top
    label: AD (supply)
    pins: [V+, GND]
  CH0:
    type: device
    at: top
    label: CH0 (via 20 dB ATT)
    pins: [shield, center]
  CH1:
    type: device
    at: top
    label: CH1
    pins: [center, shield]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - CH0.center -- a4 yellow
  - CH0.shield -- -t3 black
  - CH1.center -- a18 orange
  - CH1.shield -- -t19 black
  - +t5 -- a5 red
  - +t12 -- a12 red
```

</details>

Fig. 2 is a graph of S21 **calculated** with the transistor replaced by its small-signal model (hybrid-π (pi))
(it is not a VNA screen).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/02-emitter-follower-vna/graph/README.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 2 S21 (calculated), +1.5 dB, falls from a few MHz
x: Frequency Hz log 50k..100M
y:
  - Magnitude dB
  - Phase deg
lines:
  S21 (calculated) dB:
    - 50k 1.52
    - 549.8k 1.52
    - 1.05M 1.51
    - 2.049M 1.49
    - 3.049M 1.46
    - 4.048M 1.41
    - 5.048M 1.36
    - 7.046M 1.22
    - 9.046M 1.04
    - 11.04M 0.84
    - 13.04M 0.63
    - 15.04M 0.40
    - 20.04M -0.17
    - 25.04M -0.70
    - 30.04M -1.16
    - 40.03M -1.85
    - 50.02M -2.29
    - 60.02M -2.55
    - 70.02M -2.68
    - 80.01M -2.71
    - 90M -2.68
    - 100M -2.59
  S21 phase (calculated) deg:
    - 50k 0.1
    - 549.8k -1.0
    - 1.05M -2.0
    - 2.049M -3.9
    - 3.049M -5.8
    - 4.048M -7.6
    - 5.048M -9.4
    - 7.046M -12.9
    - 9.046M -16.2
    - 11.04M -19.3
    - 13.04M -22.1
    - 15.04M -24.7
    - 20.04M -30.2
    - 25.04M -34.6
    - 30.04M -38.3
    - 40.03M -44.6
    - 50.02M -50.3
    - 60.02M -56.0
    - 70.02M -62.0
    - 80.01M -68.5
    - 90M -75.5
    - 100M -83.2
notes:
  - level 0dB
  - mark 1M
  - mark 20M
  - mark 50M
```

</details>

- The dashed line at 0 dB is the thru, CH0 connected straight to CH1. S21 lies above it,
  at **about +1.5 dB (|S21| ≈ 1.19) at low frequencies**. The voltage gain is below 1, yet S21 is above 1, because
  the input has a high impedance (about 4.4 kΩ at low frequencies) and hardly loads the 50 Ω of CH0, and the output has a low
  impedance (about 32 Ω) and can drive the 50 Ω of CH1. It receives twice the voltage it would have if connected straight to a 50 Ω
  line, and passes 0.6 times that on to 50 Ω — this is impedance conversion
- **It falls from a few MHz**: +1.5 dB at 1 MHz, about 0 dB at 20 MHz (the same as the thru), about −2.3 dB at 50 MHz.
  Three reasons add up:
  - The fT of the 2SC1815 drops as the current and V<sub>CE</sub> get smaller. The 80 MHz (minimum) of the datasheet is the value at
    V<sub>CE</sub> 10 V and I<sub>C</sub> 1 mA; for this circuit (0.83 mA, about 4.2 V) around 40 MHz is assumed
    (fT is the frequency at which the current gain drops to 1). As the frequency rises, the AC current gain β (beta) drops and the output impedance rises
  - The base spreading resistance (rbb′, about 50 Ω) and C<sub>ob</sub> (3 pF at a VCB of about 3.5 V) make a pole on the input side as well
  - The lead wires of the SMA-to-clip cables (about 80 nH for 10 cm) and the stray capacitance of the breadboard holes (a few pF each)
- Values used in the calculation of Fig. 2: Ie 0.83 mA, hFE 150, fT 40 MHz, Cob 3 pF and rbb′ 50 Ω, plus 80 nH of clip lead (input and output)
  and 5 pF of stray capacitance at each node. The shorter the leads, the higher the frequency up to which it stays flat

For the input side (S11), replacing the circuit seen from the base with an equivalent circuit of only resistors, capacitors and inductors lets it
be drawn directly as a VNA screen (Fig. 3). In order from CH0, place the clip lead (80 nH), the stray capacitance of the base node (5 pF),
the bias R1 ∥ R2 (6.9 kΩ), C<sub>ob</sub> (3 pF), rbb′ plus the resistance on the emitter side (50 Ω + RE ∥ 50 Ω ≈ 98 Ω),
and last the input of the transistor (rπ ∥ Cπ). Because the emitter moves together with the signal, rπ (4.7 kΩ) looks
1 + gm × 47.6 Ω ≈ 2.5 times larger, 11.8 kΩ, and Cπ (127 pF) looks 1/2.5 as large, 50 pF
(gm = Ie / 26 mV ≈ 31.9 mA/V, Cπ = gm / (2π × fT)).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/02-emitter-follower-vna/vna/README.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: litevna64
sweep: 50k-100M 201
title: Fig. 3 Input S11 (calculated), low end at Smith right
dut:
  - series L 80n
  - shunt C 5p
  - shunt R 6k9
  - shunt C 3p
  - series R 98
  - shunt R 11k8
  - shunt C 50p
  - open
traces:
  - S11 logmag
  - S11 smith
markers:
  - 1M
  - 20M
  - 50M
```

</details>

- S11 (Fig. 3) is near the right end of the Smith chart at low frequencies. The Smith chart is S11 drawn as a map of impedance:
  the right end is open, the center is 50 Ω and the left end is short. As the frequency rises, the capacitance of the transistor
  turns it around toward the bottom (capacitive)
- Fig. 2 and Fig. 3 are calculated, not measured. After measuring, put the VNA's Touchstone file (`.s2p`) next to the exercise file and
  write `data: <file name>.s2p` in the fence of Fig. 3; the measured line is then overlaid as a solid line

## Verification with LTspice

S21 was read with `../sim/02-emitter-follower.cir`, the same file as in 2-2. The model of Q1 is also the same as in 2-2. This is the VNA arrangement, with a 50 Ω source and load and R<sub>L</sub> removed; the clip leads and the stray capacitance are not included.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| S21 (1 MHz) | +1.5 dB | +1.7 dB | Agrees |
| S21 (20 MHz) | about −0.2 dB | +0.1 dB | Agrees |
| S21 (50 MHz) | about −2.3 dB | −2.3 dB | Agrees |
| S21 (100 MHz) | about −2.6 dB | −3.5 dB | The trend agrees (Fig. 2 is calculated with 80 nH of lead and 5 pF of stray capacitance, and differs by 1 dB) |

</details>

## Sources

Original work.
