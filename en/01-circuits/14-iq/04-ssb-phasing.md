---
book: circuits
chapter: 14
id: 14-4
title: Making SSB — the Transmit Side of the Phasing Method
tier: 200
board: BB
source: 自作
era: 古
ja: 5346eed959e784505ef4a4ce88b93e5dbfc8380f
---

# 14-4 Making SSB — the Transmit Side of the Phasing Method

The **AM** of 9-7 puts, on either side of the carrier f<sub>c</sub>, an **upper sideband (f<sub>c</sub> + f<sub>a</sub>) and a lower sideband (f<sub>c</sub> − f<sub>a</sub>)**, each away from it by the audio frequency f<sub>a</sub>.
The audio content is in both sidebands equally, and the carrier contains nothing.
**SSB (single sideband)** is modulation that sends only one of the sidebands. It takes half the width of AM and spends no power on a carrier that carries no content.

There are two ways to remove one sideband: the **filter method**, which cuts it with a steep filter, and the **phasing method**, which adds two sets of multiplications shifted by 90° so that it cancels.
The phasing method is a classic that R. V. L. Hartley patented in the nineteen-twenties, and it uses the same idea as 14-3 (image rejection on receive) for transmitting.
Build a phasing SSB modulator from the two SA612 and the RC-CR network of 14-2, and check on the spectrum of the Analog Discovery 3 (AD3) that **only one side stands**.

**Why it cancels (checked with trigonometry).** The LO network (the 680 Ω and 470 pF of 14-1) splits W1 into **+45° (high-pass side)** and **−45° (low-pass side)**,
and the audio network (1.6 kΩ, 100 nF) splits W2 likewise into +45° and −45°. U1 and U2 multiply the following pairs (amplitudes omitted).

| Mixer | LO | Audio | Product = ½{sum + difference} |
| --- | --- | --- | --- |
| U1 | high-pass side cos(ω<sub>0</sub>t (ω is omega) + 45°) | low-pass side cos(ω<sub>a</sub>t − 45°) | ½{cos(ω<sub>0</sub> + ω<sub>a</sub>)t + cos((ω<sub>0</sub> − ω<sub>a</sub>)t + 90°)} |
| U2 | low-pass side cos(ω<sub>0</sub>t − 45°) | high-pass side cos(ω<sub>a</sub>t + 45°) | ½{cos(ω<sub>0</sub> + ω<sub>a</sub>)t + cos((ω<sub>0</sub> − ω<sub>a</sub>)t − 90°)} |

- The sum frequency (upper sideband) has phase 0° in both, so **it remains when they are added**
- The difference frequency (lower sideband) is at +90° and −90°, opposite in direction, so **it vanishes when they are added**
- With the LO at 498 kHz and audio at 995 Hz, **only 499 kHz (upper sideband) stands, and 497 kHz (lower sideband) vanishes**
- Swap the pairs (U1 = high-pass side of the LO × high-pass side of the audio, U2 = low-pass × low-pass), and this time **the lower sideband at 497 kHz remains**.
  On the real circuit, swap the two outputs of the audio network (the inputs of C7 and C8)

**The numbers that set how the networks work.** An RC-CR network has **a phase difference of 90° at every frequency**, and the amplitudes are equal only at f<sub>c</sub> = 1/(2πRC (π is pi)) (14-1).
The LO network has f<sub>c</sub> = 1/(2π · 680 Ω · 470 pF) = 497.9 kHz, which is fine because the LO at 498 kHz does not move.
The audio network has f<sub>c</sub> = 1/(2π · 1.6 kΩ · 100 nF) = 994.7 Hz, so **W2 is fixed at a single tone of 995 Hz**.

- The outputs of the audio network connect through 1 µF to the inputs of the SA612 (about 1.5 kΩ, typical value in the datasheet).
  The load is the same on both, so **the phase difference stays 90° and the amplitudes stay equal**; only the size drops from 0.707 to **0.428** (calculated value)
- With W2 at an amplitude of 20 mV (40 mVpp), PIN 1 of each SA612 gets 20 mV × 0.428 × 0.994 (the divider of 1 µF and 1.5 kΩ) = **8.5 mV (17 mVpp)**.
  This is about the same as the RF in 9-12 and 14-2 (10 mV, 20 mVpp), and the SA612 does not saturate
- If the pitch changes, the phase difference stays 90° but the amplitude ratio drifts, and the lower sideband is not fully removed (table below, calculated values).
  Practical phasing transmitters use an **all-pass network** (one with a flat amplitude that only turns the phase) that keeps 90° over the whole of 300 to 3000 Hz.
  The network in this exercise works only at one tone

| W2 frequency | Low-pass side : high-pass side (network outputs, with load) | Rejection of the lower sideband (calculated for the network alone) |
| --- | --- | --- |
| 500 Hz | 0.466 : 0.234 | 9.6 dB |
| 900 Hz | 0.436 : 0.394 | 26.0 dB |
| 995 Hz | 0.428 : 0.428 | 70 dB or more with ideal parts |
| 1100 Hz | 0.419 : 0.464 | 26.0 dB |
| 2000 Hz | 0.342 : 0.688 | 9.5 dB |

**How far it cancels on a real circuit.** On a real circuit, mismatch of R and C in the networks and the gain difference between the two SA612 leave a residue.
A calculation of 20,000 runs with the network R and C spread uniformly (both the LO network and the audio network) gave the following.

| Part tolerance | Median rejection | Value at the worst 10 % |
| --- | --- | --- |
| ±1 % | 47 dB | 42 dB |
| ±5 % | 33 dB | 28 dB |
| ±10 % | 27 dB | 22 dB |

- Even a 5 % gain difference between the two SA612 caps the rejection at 32 dB (a phase error of 3° also gives 32 dB).
  As on the receive side in 14-3, **with ±5 % parts, expect 25 to 35 dB**
- For deeper cancellation, replace R6 with 3.9 kΩ + a 2 kΩ trimmer and match the size of the two outputs (the same role as the trimmer in 14-3)
- **The carrier (498 kHz)** does not appear with an ideal multiplication. On a real circuit the LO leaks through the imbalance of the SA612, by an amount set by the part and the wiring.
  The figures in this exercise assume a leak of 4 mV<sub>p</sub> at PIN 5 of each SA612 (rough guide)

**Receiving and transmitting are the same box.** This exercise reverses the signal direction of the receiver of 14-3 (which removes the image on one side) into a transmitter that removes one sideband.
Both are made of the same equation: two sets of multiplications 90° apart, added so that one side cancels.

> **Do not connect an antenna.** 499 kHz is just below the medium-wave broadcast band, and radiating it from an antenna could interfere with reception nearby.
> As in 9-16, connect the output only to the AD3 scope directly by cable.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/circuit/04-ssb-phasing.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Phasing SSB modulator (W1 is LO, W2 is audio)
parts:
  W2: sine 1,8 1,10 l=$\mathrm{W2}$
  G4: ground 1,10
  R3: resistor 3,8 4,8 1.6k
  C5: capacitor 5,8 5,9 100n
  G5: ground 5,9
  C7: capacitor 7,8 8,8 1u
  C6: capacitor 3,19 4,19 100n
  R4: resistor 5,19 5,20 1.6k
  G6: ground 5,20
  C8: capacitor 7,19 8,19 1u
  U1: ic 16,10 SA612
  VCC: vcc 16,7 5V
  G8: ground 16,13
  C9: capacitor 11,11 11,12 1u
  G7: ground 11,12
  U2: ic 16,21 SA612
  VCC: vcc 16,18 5V
  G10: ground 16,24
  C10: capacitor 11,22 11,23 1u
  G9: ground 11,23
  W1: sine 5,14 5,16 l=$\mathrm{W1}$
  G1: ground 5,16
  C2: capacitor 8,14 9,14 470p
  R2: resistor 10,14 10,15 680
  G3: ground 10,15
  C3: capacitor 12,14 13,14 10n
  R1: resistor 7,14 7,16 680
  C1: capacitor 7,16 7,17 470p
  G2: ground 7,17
  C4: capacitor 9,20 9,21 10n
  R5: resistor 20,13 20,15 4.7k
  R6: resistor 20,17 20,19 4.7k
  C13: capacitor 22,16 23,16 100n
  M1: voltmeter 25,16 25,18 l=$\mathrm{CH1}$
  G11: ground 25,18
  VCC: vcc 23,21 5V
  C11: capacitor 23,21 23,23 100n
  G12: ground 23,23
  C12: capacitor 26,21 26,23 100n
  G13: ground 26,23
wires:
  - 1,8 -- 2,8
  - 2,8 -- 3,8
  - 2,8 -- 2,19
  - 4,8 -- 5,8
  - 5,8 -- 7,8
  - 8,8 -- 13,8
  - U1.IN_A -| 13,8
  - 2,19 -- 3,19
  - 4,19 -- 5,19
  - 5,19 -- 7,19
  - 8,19 -- 13,19
  - U2.IN_A -| 13,19
  - U1.IN_B -| 11,11
  - U2.IN_B -| 11,22
  - U1.GND |- 16,13
  - U2.GND |- 16,24
  - U1.VCC |- 16,7
  - U2.VCC |- 16,18
  - 5,14 -- 7,14
  - 7,14 -- 8,14
  - 9,14 -- 10,14
  - 10,14 -- 12,14
  - U1.OSC_B -| 13,14
  - 7,16 -- 9,16
  - 9,16 -- 9,20
  - 9,21 -- 9,25
  - 9,25 -- 13,25
  - U2.OSC_B -| 13,25
  - U1.OUT_B -| 20,13
  - 20,15 -- 20,16
  - 20,16 -- 20,17
  - U2.OUT_B -| 20,19
  - 20,16 -- 22,16
  - 23,16 -- 25,16
  - 23,21 -- 26,21
notes:
  - text 10,13 small center: LO +45°
  - text 8.5,15.5 small center: LO -45°
  - text 5,7 small center: Audio -45°
  - text 5,18 small center: Audio +45°
  - text 19,16 small center: Sum
style:
  pitch: 1
```

</details>

- **LO (W1)** has an amplitude of 0.25 V (0.5 Vpp). The two outputs of the LO network are about 0.35 Vpp each,
  which meets the SA612 requirement for an external LO (200 mVpp or more), as in 14-2. C3 and C4 (10 nF) block the DC before PIN 6
- **Audio (W2)** has an amplitude of 20 mV (40 mVpp). The low-pass side of the audio network (R3 → C5) is −45°, and the high-pass side (C6 → R4) +45°.
  C7 and C8 (1 µF) block the DC before PIN 1. PIN 2 goes down to GND for AC only through C9 and C10 (1 µF).
  The 10 nF of 9-12 would be as much as 16 kΩ at 995 Hz and would not be an AC ground, so 1 µF is used
- **The output is PIN 5 (OUT_B)**. It is opposite in phase to PIN 4 (OUT_A), so
  if both use PIN 5 the sum does not change (the sidebands just invert together). PIN 4 and PIN 7 are not connected
- **The sum is taken with passive resistors**. R5 and R6 (4.7 kΩ) bring the two PIN 5 together at one point. Each output comes out through the internal 1.5 kΩ, so
  the sum point is the **average** of the two outputs (½ of the sum). An op amp summer such as the MCP6002 has a GBW of about 1 MHz and cannot add 500 kHz
- C13 (100 nF) blocks the DC (about 4 V) before CH1. The AD3 scope has an input of about 1 MΩ and hardly pulls on the sum point
- C11 and C12 bypass the power of U1 and U2. +5 V is V+ of the AD3 (5 V in Supplies)
- Fig. 1 has the same arrangement as 14-2 (audio enters the IC from above, the LO from below, the sum on the right).
  There is one crossing (the LO and audio wires to U2), with no dot, not connected

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/breadboard/04-ssb-phasing.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 LO network top left, audio bottom left, sum right
board: full
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, W2, W1, 1+, 1-]
  R1: resistor b6 b13 680
  C1: capacitor/ceramic a13 -t13 470p
  C2: capacitor/ceramic d6 d10 470p
  R2: resistor a10 -t10 680
  C3: capacitor/ceramic b19 b24 10n
  U1: dip8 @ e22 SA612
  C11: capacitor/ceramic +t20 -t20 100n
  R5: resistor a25 a30 4k7
  C4: capacitor/ceramic c34 c42 10n
  U2: dip8 @ e40 SA612
  C12: capacitor/ceramic +t38 -t38 100n
  R6: resistor c43 c48 4k7
  C13: capacitor/ceramic d48 d53 100n
  R3: resistor g3 g13 1k6
  C6: capacitor/film i3 i8 100n
  R4: resistor j8 -b8 1k6
  C5: capacitor/film j13 -b13 100n
  C7: capacitor/film h18 h22 1u
  C9: capacitor/film h23 h27 1u
  C8: capacitor/film i37 i40 1u
  C10: capacitor/film h41 h45 1u
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.W2 -- a3 yellow
  - e3 -- f3 yellow
  - AD.W1 -- a6 green
  - e10 -- e19 green
  - d13 -- d34 white
  - a22 -- +t22 red
  - a40 -- +t40 red
  - b30 -- b48 orange
  - AD.1+ -- a53 orange
  - AD.1- -- -t55 black
  - f8 -- f19 purple
  - g19 -- g37 purple
  - i13 -- i18 blue
  - j24 -- -b24 black
  - j27 -- -b27 black
  - j42 -- -b42 black
  - j45 -- -b45 black
  - -t62 -- -b62 black
```

</details>

- The circuit goes up to 498 kHz, within the breadboard's 3 MHz or below. The 470 pF of the LO network is small, so cut its pins short before plugging it in
- **Power**: V+ of the AD3 (red) to the top + rail, GND (black) to the top − rail. The top and bottom − rails are joined at column 62.
  Red wires go from PIN 8 of U1 (column 22) and PIN 8 of U2 (column 40) to the + rail. C11 (column 20) and C12 (column 38) plug straight in between the + and − rails
- **LO network (top left)**: W1 (green) into a6. R1 (b6 to b13) and C1 (a13 to the − rail) are the low-pass side, and column 13 is the LO at −45°.
  C2 (d6 to d10) and R2 (a10 to the − rail) are the high-pass side, and column 10 is the LO at +45°
  - +45° goes from the green wire e10 to e19 through C3 (b19 to b24) to PIN 6 of U1 (column 24)
  - −45° goes from the white wire d13 to d34 through C4 (c34 to c42) to PIN 6 of U2 (column 42)
- **Audio network (bottom left)**: plug W2 (yellow) into a3, and take it by the yellow wire e3 to f3 to column 3 of the lower half. R3 (g3 to g13) and C5 (j13 to the − rail) are the low-pass side,
  and column 13 is the audio at −45°. C6 (i3 to i8) and R4 (j8 to the − rail) are the high-pass side, and column 8 is the audio at +45°
  - −45° goes from the blue wire i13 to i18 through C7 (h18 to h22) to PIN 1 of U1 (column 22)
  - +45° goes from the purple wires f8 to f19 and g19 to g37 through C8 (i37 to i40) to PIN 1 of U2 (column 40)
- **SA612**: U1 straddles the gap at columns 22 to 25, and U2 at columns 40 to 43 (notch on the left, PIN 1 at the lower left). PIN 2 goes from C9 and C10 (row h) by black wires at columns 27 and 45 to the − rail,
  and PIN 3 by black wires at columns 24 and 42 to the − rail
- **Sum**: from PIN 5 of U1 (column 25) through R5 (a25 to a30) and the orange wire b30 to b48 to column 48. From PIN 5 of U2 (column 43) through R6 (c43 to c48) to column 48.
  Column 48 is the sum point. Through C13 (d48 to d53), plug 1+ of CH1 (orange) into a53, and 1− (black) goes to the − rail

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1, U2 | double-balanced mixer IC | SA612A (NE612A), DIP8 |
| R1, R2 | resistor (LO network) | 680 Ω (±1 % metal film gives deeper rejection) |
| C1, C2 | ceramic capacitor (LO network, NP0/C0G) | 470 pF (471) |
| R3, R4 | resistor (audio network) | 1.6 kΩ (E24) |
| C5, C6 | film capacitor (audio network) | 100 nF (104) |
| C3, C4 | ceramic capacitor (LO coupling) | 10 nF (103) |
| C7, C8 | film capacitor (audio coupling) | 1 µF (105) |
| C9, C10 | film capacitor (PIN 2 to GND for AC) | 1 µF (105) |
| C11, C12 | ceramic capacitor (power supply bypass) | 100 nF (104) |
| R5, R6 | resistor (takes the sum) | 4.7 kΩ |
| C13 | ceramic capacitor (blocks DC) | 100 nF (104) |
| — | signal source, instrument, power supply | Analog Discovery 3 (W1, W2, Scope, Spectrum, V+ 5 V) |

- Just measuring R with a multimeter and pairing two close ones for the two branches of a network makes the rejection deeper

## Instrument settings

Only the Analog Discovery 3 is used. W1 and W2 make the LO and the audio, and Spectrum (FFT) separates the lines 1 kHz on either side of 498 kHz.
The same sum point is also viewed on Scope, comparing by the shape of the envelope whether there is one sideband (SSB) or two (double sideband).

| Item | Setting |
| --- | --- |
| Supplies | V+ = 5 V (V− not used) |
| Wavegen W1 (LO) | Sine, 498 kHz, amplitude 0.25 V (0.5 Vpp), offset 0 V |
| Wavegen W2 (audio) | Sine, 995 Hz, amplitude 20 mV (40 mVpp), offset 0 V |
| Scope | CH1 = 1+ after C13, 1− to GND. 50 mV/div, 200 µs/div, trigger on the rising edge of CH1 at 0 V. Sampling 5 MS/s or more (so 499 kHz does not alias) |
| Spectrum | start 490 kHz, stop 506 kHz, FFT 32768 points, Flat Top window, vertical axis dBm (50 Ω), REF 3 dBm. Channel CH1 |

- Sampling is 506 kHz × 2.56 ≈ 1.30 MHz, and the resolution is 1.30 MHz ÷ 32768 ≈ **39.5 Hz**. The lines at 497, 498 and 499 kHz, 1 kHz apart, separate clearly.
  With the settings of 9-12 (0 to 2.5 MHz, 8192 points, resolution 0.78 kHz), a line 1 kHz away is buried in the width of Flat Top and does not separate
- For comparison, also capture screens with **R6 pulled out, U1 only** (Fig. 4 and Fig. 6). With U1 only, the result is double sideband (AM with the carrier suppressed)

## Instrument screen

Rough guides. Taking the conversion gain of each SA612 as 17 dB as in 9-12 (7.08 times, one output side, per sideband), each sideband at PIN 5 is
8.5 mV × 7.08 = 60.3 mV<sub>p</sub>. The sum point is the average of the two, so the upper sideband remains at **60.3 mV<sub>p</sub> = −14.4 dBm** (expressed in rms).
The size changes on a real circuit, but **the ratio of the upper to the lower sideband (the rejection) is set by how well the networks and gains match** (table above). Fig. 3 is drawn with the median for ±5 % parts, 33 dB.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/spectrum/04-ssb-phasing-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 SSB (U1 + U2) — upper 498.995 kHz, lower 33 dB down
device: ad3
sweep: 490k-506k
samples: 32768
window: flattop
unit: dBm
ref: 3dBm
signal:
  - sine 498.995kHz 60.3mV
  - sine 497.005kHz 1.35mV
  - sine 498kHz 2.83mV
markers: [498.995k, 497.005k, 498k]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/spectrum/04-ssb-phasing-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 U1 only (R6 out) — DSB, same scale as Fig. 3
device: ad3
sweep: 490k-506k
samples: 32768
window: flattop
unit: dBm
ref: 3dBm
signal:
  - sine 498.995kHz 60.3mV
  - sine 497.005kHz 60.3mV
  - sine 498kHz 4mV
markers: [498.995k, 497.005k, 498k]
```

</details>

- The markers snap to the 39.5 Hz steps of the FFT resolution, so the frequencies read are slightly off, such as 499.003 kHz
- In Fig. 3, marker 1 is the upper sideband (498 kHz + 995 Hz = 498.995 kHz), 2 the lower sideband (497.005 kHz), and 3 the carrier leak (498 kHz)
- Fig. 4 is U1 only, so the upper and lower sidebands stand at the same height. It is the AM of 9-7 with the carrier removed, called **double sideband (DSB)**.
  Compared with Fig. 3, it shows that **just adding U2 drops the lower sideband by 33 dB while the upper sideband keeps the same height**
- The carrier (marker 3) is 4 mV with U1 only (rough guide). When the two are added, the two leaks are 90° apart through the LO network, so it becomes 0.707 times, 2.83 mV

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/04-ssb-phasing-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 SSB (U1 + U2) — flat envelope (one sine wave)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: = 60.3mV * sin(2 * pi * 498.995kHz * t) + 1.35mV * sin(2 * pi * 497.005kHz * t) + 2.83mV * sin(2 * pi * 498kHz * t), range: 50mV/div}
measure: [vpp, freq]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/04-ssb-phasing-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 6 U1 only — nulls at 2 × 995 Hz, same scale as Fig. 5
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: = 120.6mV * cos(2 * pi * 995Hz * t) * sin(2 * pi * 498kHz * t) + 4mV * sin(2 * pi * 498kHz * t), range: 50mV/div}
cursors: [-251.3us, 251.3us]
measure: [vpp]
```

</details>

- Fig. 5 is a single sine wave at 498.995 kHz, so on a 2 ms screen it looks like a uniform band. Its width is about 2 × 60 mV.
  The residues of the lower sideband and the carrier (−33 dB, −27 dB) make the edges of the band wobble slightly
- Fig. 6 is the sum of the two sidebands = 120.6 mV × cos(2π · 995 Hz · t) × sin(2π · 498 kHz · t). The envelope has the shape of |cos|, and
  **swells and comes close to 0 every 502.5 µs (1/(2 × 995 Hz))**. The cursors are on two of those troughs (−251.3 µs and +251.3 µs)
- A single-tone SSB signal is simply a sine wave at a frequency 995 Hz away from the LO

## Values to check

Calculated values. The sizes are rough guides from the conversion gain in 9-12 (17 dB), and the rejection in dB comes from the network calculation (table above).

| What to check | Expected value |
| --- | --- |
| Audio at PIN 1 of each SA612 | 8.5 mV (17 mVpp). The network output is 0.428 times with load |
| LO at PIN 6 of each SA612 | about 0.35 Vpp (200 mVpp or more) |
| Upper sideband in Fig. 3 (marker 1) | −14.39 dBm at 499.003 kHz (rough guide, 60.3 mV<sub>p</sub>) |
| Lower sideband in Fig. 3 (marker 2) | −47.40 dBm at 496.987 kHz. 33 dB below the upper sideband (median for ±5 % parts; expect 25 to 35 dB) |
| Carrier in Fig. 3 (marker 3) | −40.96 dBm at 498.015 kHz (rough guide, set by the balance of the SA612) |
| Upper and lower sidebands in Fig. 4 (U1 only) | −14.39 dBm and −14.40 dBm. The same height (double sideband). Carrier −37.96 dBm (rough guide) |
| CH1 in Fig. 5 | 129 mVpp, 499.0 kHz. Flat envelope |
| Spacing of the envelope troughs in Fig. 6 | ΔX (Δ is delta) = 502.6 µs (1/ΔX = 1.990 kHz = twice the tone) |
| Swap the outputs of the audio network | 497.005 kHz remains, and 498.995 kHz drops by about 33 dB |
| Set W2 to 2 kHz | the rejection of the lower sideband falls to 9.5 dB (the network amplitudes do not match). The phase difference stays 90° |
| Stop W1 | the sidebands vanish (nothing to multiply with) |

## Verification with LTspice

The deck is `sim/04-ssb-phasing.cir` (transient analysis. The LO network, the audio network, the SA612 and the sum of R5 and R6 follow the schematic).
**The SA612 is a multiplier model, an assumption, not measured**: the peak of each sideband at PIN 5 is taken as 7.08 × (audio peak at PIN 1) (the rough guide of the 17 dB conversion gain in 9-12), input and output both 1.5 kΩ, and the PIN 6 input 10 kΩ.
The carrier leak is not in the model (ideal multiplication).

<details><summary>Results table</summary>

| What was checked | Number in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Audio at PIN 1 of each SA612 (995 Hz) | 8.5 mV<sub>p</sub> (0.428 times) | 8.51 mV, 8.51 mV | Agrees |
| Rejection of the lower sideband at 500 Hz | 9.6 dB | 9.6 dB | Agrees |
| Rejection of the lower sideband at 900 Hz | 26.0 dB | 26.0 dB | Agrees |
| Rejection of the lower sideband at 995 Hz | 70 dB or more with ideal parts | 80 dB (the numerical floor of LTspice) | Agrees |
| Rejection of the lower sideband at 1100 Hz | 26.0 dB | 26.0 dB | Agrees |
| Rejection of the lower sideband at 2000 Hz | 9.5 dB | 9.5 dB | Agrees |
| Network outputs at 2000 Hz (low-pass side : high-pass side) | 0.342 : 0.688 (÷ 20 mV) | 6.84 mV : 13.75 mV (÷ 20 mV = 0.342 : 0.687) | Agrees |
| Upper sideband (995 Hz) | 60.3 mV<sub>p</sub> (−14.4 dBm, rough guide) | 58.0 mV<sub>p</sub> (−14.7 dBm) | Within the rough guide (below) |

</details>

- The difference in the upper sideband (60.3 → 58.0 mV, 4 %) is because LTspice includes the 10 kΩ load of PIN 6 on the LO network outputs (0.707 → 0.683 times). The input resistance of PIN 6 has not been checked on a real part, so the numbers in the figures are left as rough guides and not changed
- The network outputs at 500 Hz (0.466 : 0.234) in the table in the text do not include the 1 µF coupling (0.978 times at 500 Hz). LTspice, with the coupling, gives 9.12 mV : 4.59 mV (÷ 20 mV = 0.456 : 0.229). The rejection of 9.6 dB is the same with the coupling
- The table of 20,000 runs (47 dB at ±1 %, and so on) is a Python calculation and was not run in LTspice

## Sources

Original work. The pinout of the SA612A (PIN 1 and 2 = RF input, 3 = GND, 4 and 5 = outputs, 6 and 7 = oscillator, 8 = VCC), the input and output resistance of 1.5 kΩ,
the conversion gain (typical 17 dB) and the external LO of 200 mVpp or more come from the NXP SA612A datasheet and application note AN1983.
SSB by the phasing method is a classic scheme from R. V. L. Hartley's patent ([US 1,666,206](https://patents.google.com/patent/US1666206A/en), nineteen-twenties).
The rejection in dB is a calculated value from the transfer functions of the networks (with the 1.5 kΩ input of the SA612 included as a load) and from 20,000 runs with R and C spread uniformly (Python).
