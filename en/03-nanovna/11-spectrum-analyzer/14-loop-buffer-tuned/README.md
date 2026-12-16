---
title: "Side note: receiving the loop of 11-14 with a JFET and tuning it — (b) the buffer and (c) the tuned loop"
ja: 1320428be2e178c1fec93e68d815cb09b2666e9c
---

# Side note: receiving the loop of 11-14 with a JFET and tuning it — (b) the buffer and (c) the tuned loop

A side note to [11-14 Estimating the field strength of very-low-power radio — antenna factor and cable loss](../14-field-strength.md). It is not an exercise, so it does not appear in the contents or the progress table.

## (b) Receiving an untuned 6-turn loop with a JFET source follower

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/14-loop-buffer-tuned/circuit/README-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 (b) Untuned 6-turn loop into a JFET source follower
parts:
  VCC: vcc 7,1 5V
  L1: inductor 2,3 2,5 50u
  RG: resistor 4,3 4,5 1M
  J1: njfet 7,3
  RS: resistor 7,4 7,6 1k
  C1: capacitor 7,4 9,4 100n
  R1: resistor 9,4 11,4 51
  CB: capacitor 8,1 8,2 100n
  X1:
    type: device
    at: 13,4
    label: tinySA
    pins: [RF, GND]
  G1: ground 2,6
  G2: ground 4,6
  G3: ground 7,6
  G4: ground 12,6
  G5: ground 8,2
wires:
  - 2,3 -- 4,3
  - 4,3 -| J1.G
  - 7,1 -- J1.D
  - 7,1 -- 8,1
  - J1.S -- 7,4
  - 2,5 -- 2,6
  - 4,5 -- 4,6
  - 11,4 -| X1.RF
  - X1.GND -| 12,6
notes:
  - text 1,2: 6-turn loop (untuned)
```

</details>

| Part | Value | Role |
| --- | --- | --- |
| L1 | 6-turn loop (about 50 µH, rough guide) | Receives the magnetic field |
| RG | 1 MΩ | Holds the gate at 0 V. Does not weigh the loop down with 50 Ω |
| J1 | J310 (another N-channel JFET such as the 2SK208 also works) | Source follower. High input impedance, low output impedance |
| RS | 1 kΩ | Self-bias. The source rises by a few V, and the drain current is a few mA |
| C1 | 100 nF (104) | Blocks DC |
| R1 | 51 Ω | In series with the 50 Ω of the tinySA. Makes the load seen by J1 about 100 Ω and suppresses oscillation |
| CB | 100 nF (104) | Bypass capacitor of +5 V |

- The gain of the source follower is below 1, and it drops further when the 50 Ω of the tinySA is connected (around −10 dB as a rough guide).
  **Do not calculate the gain; measure it.** Feed CH0 of the NanoVNA into the gate through a 50 Ω resistor, receive the output with CH1 and read S21
  (with the AD3, Network does the same). Subtract the S21 in dB at the measured frequency from the reading
- The open-circuit voltage of the loop is equivalent to −91.0 dBm (1 MHz, exactly at the limit). It is 15.6 dB (20 log 6) higher than with 1 turn, and
  the buffer, whose gain you have measured, delivers a voltage about 11 dB higher than the −102.3 dBm reading of the 2 turns of (a)
- The number of turns is kept to 5–8 because of the self-resonance. Assuming 20 pF of stray capacitance, f<sub>SRF</sub> of 6 turns is about 5.0 MHz, and
  with 10 turns it drops to about 3.0 MHz. The stray capacitance changes with how the loop is wound, so measure it with the NanoVNA once it is made

**The only circuit to build is (b)**. It works in the medium-wave band (3 MHz or below), so it can be built on a breadboard. Connect the two wires of the loop straight to the gate of J1 and to GND.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/14-loop-buffer-tuned/breadboard/README.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 JFET buffer (b) (bottom red +5V, blue GND)
board: half
parts:
  PS:
    type: device
    at: bottom
    label: 5 V (USB adapter)
    pins: [+, GND]
  LP:
    type: device
    at: bottom
    label: 6-turn loop
    pins: [B, A]
  SA:
    type: device
    at: bottom
    label: tinySA
    pins: [RF, GND]
  J1: transistor f8 f9 f10 J310
  RS: resistor j9 -b9 1k
  RG: resistor j10 -b10 1M
  CB: capacitor +b17 -b18 100n
  C1: capacitor h9 h12 100n cap=right
  R1: resistor j12 j16 51
wires:
  - PS.+ -- +b1 red
  - PS.GND -- -b1 black
  - LP.A -- i10 orange
  - LP.B -- -b6 black
  - +b8 -- j8 red
  - SA.RF -- j16 orange
  - SA.GND -- -b21 black
```

</details>

- Plug in J1 with the flat face toward you, in the order D, S, G from the left (the pinout of the onsemi J310. The gate is at the end). The InterFET part is S, D, G, with D and S swapped (it works either way round). Check with the datasheet of the part you bought before plugging it in
- RS (1 kΩ) goes upright from the S column to the GND rail, and RG (1 MΩ) upright from the G column to the GND rail. C1 goes from the S column to R1 (51 Ω), and the far end of R1 goes to RF of the tinySA
- Take the 5 V supply from a USB adapter or similar. The drain current is a few mA, within the range of the breadboard (200 mA per hole)
- The loop with the polyvaricon of (c) receives with the antenna itself and there is no circuit to put on a breadboard, so it has no wiring diagram

## (c) Tuning the loop with a polyvaricon and taking the signal out through a link

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/14-loop-buffer-tuned/circuit/README-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 (c) Loop tuned by a polyvaricon, output by a link
parts:
  L1: inductor 3,2 3,4 175u
  C2: capacitor-var 5,2 5,4 30p-280p
  S1: switch 5,2 7,2
  C3: capacitor 7,2 7,4 220p
  L2: inductor 10,2 10,4 1.4u
  X1:
    type: device
    at: 13,2
    label: tinySA
    pins: [RF, GND]
  G1: ground 3,5
  G2: ground 10,5
  G3: ground 12,5
wires:
  - 3,2 -- 5,2
  - 3,4 -- 5,4
  - 5,4 -- 7,4
  - 3,4 -- 3,5
  - 10,2 -| X1.RF
  - 10,4 -- 10,5
  - X1.GND -| 12,5
notes:
  - text 1,1: 11-turn loop
  - text 6,1: S1 on adds 220 pF (low range)
  - text 9,6: 1-turn link (wound over L1)
```

</details>

Fig. 4 shows Fig. 3 built. L1 is 11 turns on a cross-shaped frame 32 cm square, and the link L2 is 1 turn inside it.
The tuning box (C2, S1, C3) connects to the two ends of L1, and the SMA and coax to the two ends of L2.

![Fig. 4 How to make the tuned loop for the medium-wave band](14-loop-antenna.svg)

The capacitance needed for tuning is C = 1 / (ω² L) (ω (omega)). Calculated values with L taken from the rough guide above:

| Loop | L (rough guide) | 531 kHz | 1602 kHz |
| --- | --- | --- | --- |
| 10 turns | 140 µH | 642 pF | 70.5 pF |
| 11 turns (Fig. 3) | 175 µH | 513 pF | 56.4 pF |
| 15 turns | 324 µH | 277 pF | 30.5 pF |

- With a single-gang polyvaricon for AM radios (maximum about 260–280 pF, rough guide), 10 turns do not reach below about 800 kHz.
  15 turns reach the low end, but the stray capacitance (if it is 20 pF) is added and the top end comes down to about 1.25 MHz
  ("Rough guide to the self-resonance for each number of turns" in 11-15). **Fig. 3 uses 11 turns (about 175 µH, rough guide) and switches 220 pF (E12) with S1
  to split the band in two.** Calculated with 20 pF of stray capacitance added, it tunes about 0.70–1.70 MHz with S1 off and
  about 0.53–0.73 MHz with S1 on, and the two ranges overlap. With 10 turns and 330 pF, a gap that cannot be tuned
  remains at 0.69–0.78 MHz
- When tuned, the voltage across the loop is about Q times the open-circuit voltage. For Q = 50 that is +34 dB (rough guide).
  The bandwidth is f / Q, 20 kHz at 1 MHz. Broadcast stations at distant frequencies become weaker
- The signal is taken out through a 1-turn link (L2), which lowers the voltage with an 11:1 turns ratio to match 50 Ω.
  The loss here, and how much the 50 Ω lowers Q, are hard to settle by calculation. You may also connect the buffer of (b) directly to L1
- **Calibration is needed.** There are two ways
  1. Look at S11 of the link with the NanoVNA and get Q from the −3 dB bandwidth (Q = f / bandwidth).
     The coupling loss is still unknown, so this alone is rough
  2. **Make a magnetic field of known size and apply it.** Drive a current I through a small transmitting loop (10 cm on a side, A = 0.01 m², 1 turn)
     from the Wavegen of the AD3 through 51 Ω. Get I by reading the voltage across the 51 Ω on the oscilloscope.
     The magnetic field on the axis of the loop at distance r (far enough compared with the size of the loop, and near enough compared with λ / 2π (λ is lambda)) is
     H = N I A / (2π r³). Calculated values for I = 10 mA:

| Distance r | H (calculated value) | E = Z0 · H (calculated value) |
| --- | --- | --- |
| 0.5 m | 1.27 × 10⁻⁴ A/m | 48 mV/m (93.6 dBµV/m) |
| 1 m | 1.59 × 10⁻⁵ A/m | 6.0 mV/m (75.6 dBµV/m) |

- Place the receiving loop on the same axis as the transmitting loop, with the faces toward each other. The difference between the reading P and the E of this table is
  the AF at that frequency and that tuning. The distance acts as r³, so a 10 % error in distance changes it by 2.5 dB. Measure with a tape measure between 30 cm and 1 m
- The AF changes every time you retune. Record the calibrated frequency and the position of the polyvaricon

## Verification with LTspice

Checked by arithmetic.

- Tuning capacitance C = 1 / (ω² L): at 175 µH, 513 pF for 531 kHz and 56.4 pF for 1602 kHz (agrees with the table above).
- Transmitting loop for calibration: H = N I A / (2π r³) = 10 mA × 0.01 m² ÷ (2π × 0.5³) = 1.27 × 10⁻⁴ A/m, E = 377 × H = 48 mV/m (agrees with the table above).
