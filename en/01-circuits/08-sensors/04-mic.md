---
book: circuits
chapter: 8
id: 8-4
title: Responding to Sound with a Microphone
tier: 50
source: 自作
board: BB
ja: 2a75d76899d7d668f4bb734f40d2164db4f3c3e7
---

# 8-4 Responding to Sound with a Microphone

This exercise builds a circuit in which the brightness of an LED wavers in response to sound.
An electret condenser microphone (ECM) turns the vibration of air caused by sound into a very small voltage change
(a few mV). That is too small to see as it is, so the signal goes through a one-transistor amplifier (the common
emitter from 2-3), and the sound becomes visible as wavering brightness of an LED.
In the second half, instead of the microphone, the signal generator of the Analog Discovery feeds in a signal of a
fixed size, and the oscilloscope checks the gain of the amplifier.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/04-mic-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 The LED wavers with the sound of the mic
parts:
  VCC: vcc 2,2 5V
  R1: resistor 2,2 2,4 2.2k
  MK1: mic 2,4 2,6 l=$\mathrm{MK1}$
  G1: ground 2,6
  C1: capacitor 2,4 4,4 1u
  VCC: vcc 4,2 5V
  R2: resistor 4,2 4,4 100k
  Q1: npn 6,6 2SC1815
  VCC: vcc 6,2 5V
  R3: resistor 6,2 6,4 220
  D1: led 6,4 6,5
  G2: ground 6,7
wires:
  - 4,4 |- Q1.B
  - 6,5 -- Q1.C
  - Q1.E -- 6,7
style:
  grid: on
  pitch: 1.2
```

</details>

- An ECM contains a small amplifying element (a FET) and needs a DC current (bias current) to work. MK1 (the
  microphone) takes its bias current from the supply through R1 (2.2 kΩ).
  The output of the microphone (a small AC voltage that follows the vibration of the sound) passes through C1 (1 µF,
  the coupling capacitor from 2-2) to the next stage, and the DC voltage is stopped by C1
- R2 (100 kΩ) is a fixed-bias resistor that gives the base of Q1 its DC operating point (the current and voltages when
  there is no sound; the simplest bias, a single resistor passing current to the base). Q1 is an amplifier with the LED (D1) placed directly in the collector. Even with no sound the LED is
  faintly lit, and when sound arrives its brightness wavers with the vibration
- R3 (220 Ω) limits the current of the LED. How far the collector voltage can swing is also set by R3

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/04-mic-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building it on the breadboard
# Top red rail = +5V, blue rail = GND (carried to the lower rails at columns 29 and 30)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies)
    pins: [V+, GND]
  R1: resistor b3 b7 2.2k
  C1: capacitor c7 c12 1u
  R2: resistor b12 b16 100k
  MK1: mic h7 h10
  Q1: transistor h12(B) h13(C) h14(E) 2SC1815
  D1: led f18(A) f13(K) red i=4.3mA vf=2.0V
  R3: resistor h18 h22 220
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - +t3 -- a3 red
  - +t16 -- a16 red
  - e7 -- f7 yellow
  - j10 -- -b10 black
  - e12 -- f12 green
  - j14 -- -b14 black
  - j22 -- +b22 red
  - -t29 -- -b29 black
  - +t30 -- +b30 red
notes:
  - text: Blow on the mic or clap your hands, and the LED wavers
```

</details>

- Connect V+ (+5 V) and GND of the AD3 to the upper rails, and carry them to the lower rails at the right end
  (columns 29 and 30)
- In the upper block, place R1 (columns 3 to 7), C1 (columns 7 to 12) and R2 (columns 12 to 16). Column 7 is the node
  of the microphone and column 12 is the node of the base of Q1
- C1 is a multilayer ceramic capacitor (1 µF) with no polarity. The DC level of column 7 is about 4.3 V in Fig. 2 and
  about 0.22 V in Fig. 4, so which side is higher than the base (about 0.7 V) swaps, and a polarized electrolytic
  capacitor is not suitable
- Plug the microphone (ECM) into columns 7 and 10 of the lower block, connect column 7 to column 7 of the upper block
  with a yellow wire, and column 10 to the lower − rail.
  A real ECM has polarity (Fig. 2 draws it with no direction).
  Find the GND side from the marking at the back or the pin joined to the case, and plug it into column 10
- Q1 (2SC1815) reads E, C, B from the left when you face the flat side. Here it is inserted with the flat side facing
  the back (the f-row side), and B, C, E go into columns 12, 13 and 14 of row h. The base (column 12) goes to column 12
  of the upper block by a green wire, and the emitter (column 14) goes to the lower − rail
- The cathode of D1 is on the collector (column 13), and from the anode of D1 (column 18) a path through R3 (columns 18
  to 22) leads to the lower + rail

## Trying it with the signal generator of the AD (1 kHz) instead of the microphone

If the signal generator W1 of the Analog Discovery feeds in a 1 kHz sine wave instead of the microphone,
you can check the amplification again and again with a signal of the same size.

The output of an electret microphone is a few mV to a few tens of mV (RMS) for the loudness of speech.
W1 shows noticeable noise when turned down to a few mV (a guide), so it outputs 1 V and a divider of 10 kΩ (R<sub>S</sub>)
and 100 Ω (R<sub>D</sub>) lowers it to about 1/100 and feeds it to the node where the microphone was (between R1 and
C1) (Fig. 3).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/04-mic-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 W1 replaces the mic (CH2 in, CH1 out)
parts:
  W1: sine 2,4 2,6 l=$\mathrm{W1}$
  G0: ground 2,6
  RS: resistor 2,4 4,4 10k
  VCC: vcc 4,2 5V
  R1: resistor 4,2 4,4 2.2k
  RD: resistor 5,4 5,6 100
  G1: ground 5,6
  M2: voltmeter 6,5 6,7 l=$\mathrm{CH2}$
  G2: ground 6,7
  C1: capacitor 6,4 8,4 1u
  VCC: vcc 8,2 5V
  R2: resistor 8,2 8,4 100k
  Q1: npn 10,6 2SC1815
  VCC: vcc 10,2 5V
  R3: resistor 10,2 10,4 220
  D1: led 10,4 10,5
  G3: ground 10,7
  M1: voltmeter 12,5 12,7 l=$\mathrm{CH1}$
  G4: ground 12,7
wires:
  - 4,4 -- 5,4 -- 6,4
  - 6,4 -- 6,5
  - 8,4 |- Q1.B
  - 10,5 -- Q1.C
  - Q1.E -- 10,7
  - 10,5 -- 12,5
style:
  grid: on
  pitch: 1.2
```

</details>

- W1 is a sine wave of 1 kHz, amplitude 1 V (2 Vpp), offset 0 V
- The divider ratio is 100 Ω ÷ (10 kΩ + 100 Ω) ≈ 1/101. However, the supply side of R1 (2.2 kΩ) is the
  same as GND for AC, so R1 is in parallel with R<sub>D</sub> and
  makes 96 Ω (a ratio of about 1/106). In addition, the input resistance of Q1 beyond C1 (about 160 Ω at 1 kHz) is a
  load: about 0.6 kΩ (= h<sub>FE</sub> × 26 mV / 4.3 mA). Together these bring the AC at the node to about 1/119 of W1,
  16.8 mVpp (about 5.9 mV RMS), the same order as the microphone for speech
- The DC at the node is about 0.22 V, set by the divider of R1 and R<sub>D</sub>. C1 blocks it, so it does not affect the
  bias of Q1. About 2 mA flows from the supply through R<sub>D</sub>, but V+ has margin
- Put CH2 (2+) on the node and CH1 (1+) on the collector of Q1 (the cathode side of the LED), with 2− and 1− on GND.
  CH1 has the swing on top of 2.1 V DC. The inputs of the AD3 are DC-coupled only, so cancel the DC with
  **Offset** in WaveForms. With Offset at −2.1 V for CH1 and −0.22 V for CH2, the DC moves to the center of the screen,
  and only the swing is seen on a fine scale (the scales are in the instrument settings table).
  The DC differs a little between parts, so if the wave drifts from the center, set Offset again to the value you read
  with the multimeter

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/04-mic-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 Mic removed, W1 fed through a 10 kΩ and 100 Ω divider
# V+ (5 V) of the AD goes to the lower + rail and GND to the lower − rail, carried to the upper rails at columns 29 and 30
board: half
parts:
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [V+, GND, W1, 2+, 2-, 1+, 1-]
  R1: resistor b3 b7 2.2k
  C1: capacitor c7 c12 1u
  R2: resistor b12 b16 100k
  RS: resistor i3 i7 10k
  RD: resistor h7 h10 100
  Q1: transistor h12(B) h13(C) h14(E) 2SC1815
  D1: led f18(A) f13(K) red i=4.3mA vf=2.0V
  R3: resistor h18 h22 220
wires:
  - AD.V+ -- +b1 red
  - AD.GND -- -b2 black
  - AD.W1 -- j3 yellow
  - AD.2+ -- j7 blue
  - AD.2- -- -b8 black
  - AD.1+ -- j13 orange
  - AD.1- -- -b15 black
  - +t3 -- a3 red
  - +t16 -- a16 red
  - e7 -- f7 yellow
  - j10 -- -b10 black
  - e12 -- f12 green
  - j14 -- -b14 black
  - j22 -- +b22 red
  - -t29 -- -b29 black
  - +t30 -- +b30 red
```

</details>

Pull the microphone MK1 out of Fig. 2 and plug R<sub>D</sub> (100 Ω) into its columns 7 and 10. The black wire from column 10
to the lower − rail is used as it is. The other parts stay as in Fig. 2. Place the Analog Discovery below the breadboard, and plug its wires into the
lower rails and row j.

- W1 (yellow): to `j3`. It passes through R<sub>S</sub> (10 kΩ, `i3` to `i7`) and joins the input node (column 7 of the
  lower block)
- Column 7 holds the yellow wire to column 7 of the upper block (`f7`), R<sub>D</sub> (`h7`), the right pin of
  R<sub>S</sub> (`i7`) and 2+ of CH2 (blue, `j7`)
- 1+ of CH1 (orange): `j13`, on the collector of Q1 (column 13)
- V+ of the AD goes to the lower + rail (red), and GND, 2− and 1− go to the lower − rail (black). The upper and lower
  rails are joined at columns 29 and 30 at the right end

Set V+ to 5 V in Supplies of WaveForms, then turn W1 on.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/scope/04-mic.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 Input (CH2) and output (CH1), inverted
time: 200us/div
trigger: ch2 rising 0.22V
ch1: {wave: sine 1kHz 0.50Vpp phase 193deg offset 2.1V, range: 200mV/div, position: -10.5div}
ch2: {wave: sine 1kHz 16.8mVpp offset 0.22V, range: 5mV/div, position: -44div}
measure: [vpp, freq, avg]
```

</details>

CH2 (the node) is a 1 kHz sine wave of about 16.8 mVpp and CH1 (the collector) one of about 0.50 Vpp. The gain (output
amplitude ÷ input amplitude) is about 30 (the LTspice value at h<sub>FE</sub> = 100 and a collector current of 4.3 mA; see the LTspice section for how it
is obtained). The output is
nearly inverted: when CH1 is at a trough, CH2 is at a peak (they are about 13° off because of C1 and the input
resistance).
At 1 kHz the wavering of the LED is too fast to see, and it looks almost steadily lit.
The swing of the collector is about 0.25 V (amplitude), and the LED current swings by about ±1 mA (= 0.25 V ÷ 233 Ω).
To get this much swing from the microphone, you need a sound as loud as a hand clap right in front of it (table below).
The center of the screen is the DC level cancelled by Offset, and Avg in Measurements shows the DC values, 2.10 V (CH1)
and 220 mV (CH2).

## Instrument settings

The instrument is the Analog Discovery 3 (AD3). One unit serves as the power supply, the signal source (W1) and the oscilloscope,
and Scope can show the 1 kHz waveform. The current drawn is about 7 mA in total: about 4.3 mA for the LED, about 2 mA in the divider and about
0.3 mA for the bias of the microphone. This is within the book's guide for the AD3 Supplies on USB power (1 W for both rails, 200 mA at 5 V) and within the 200 mA per
hole of the breadboard.

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, output ON |
| Wavegen W1 | Sine, 1 kHz, amplitude 1 V (2 Vpp), offset 0 V |
| Scope CH1 (1+ on the collector, 1− on GND) | 200 mV/div, Offset −2.1 V (cancels the DC), time base 200 µs/div |
| Scope CH2 (2+ on the node, 2− on GND) | 5 mV/div, Offset −0.22 V. Trigger on a rising edge of CH2 at 0.22 V (the middle of the wave) |

Fig. 5 is the waveform you see with these settings.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| MK1 | Electret condenser microphone | — |
| R1 | Resistor (bias of the microphone) | 2.2 kΩ |
| C1 | Multilayer ceramic capacitor (coupling, no polarity) | 1 µF |
| R2 | Resistor (base bias) | 100 kΩ |
| Q1 | NPN transistor | 2SC1815 |
| R3 | Resistor (LED current) | 220 Ω |
| RS | Resistor (divider for W1, for testing in place of the microphone) | 10 kΩ |
| RD | Resistor (divider for W1, for testing in place of the microphone) | 100 Ω |
| D1 | LED (red) | V<sub>F</sub> ≈ 2.0 V |
| — | Signal generator, power supply, oscilloscope | Analog Discovery 3 (W1, V+ = 5 V, 1 and 2 of Scope). V+ also supplies Fig. 2 |

## Values to check

The values in the table are calculated values. h<sub>FE</sub> = 100 is assumed. Most 2SC1815 parts available today are
rank Y (h<sub>FE</sub> 120 to 240) or rank GR (200 to 400). If R2 stays at 100 kΩ, the collector current increases, Q1
comes close to saturation (1 V or less across C-E), and the LED stays bright and does not waver.
First measure the DC voltage between the collector (column 13) and GND with a multimeter, and choose R2 so that it is
around 2 V. A rough guide is R2 ≈ h<sub>FE</sub> × 1 kΩ (= 4.3 V ÷ (4.3 mA ÷ h<sub>FE</sub>); 200 kΩ for an h<sub>FE</sub> of 200, 330 kΩ for 330).
With a large h<sub>FE</sub> the input resistance of Q1 (h<sub>FE</sub> × 26 mV / 4.3 mA) also rises, so the gain becomes a
little larger than the 30 in the table.
Measure DC on the multimeter's DC voltage range, and view the AC on the oscilloscope as in Fig. 5.

| Measure | Expected value | What it tells you |
| --- | --- | --- |
| Base current of Q1 | about 43 µA (= (5 − 0.7) / 100 kΩ) | Set by R2 |
| Collector current of Q1 (no sound) | about 4.3 mA | The LED faintly lit is the operating point |
| Collector-emitter voltage of Q1 (no sound) | about 2.1 V (= 5 − 2.0 − 4.3 mA × 220 Ω) | There is room to swing up and down with the signal |
| Input node (CH2) with W1 at 1 kHz, 2 Vpp (in place of the microphone) | about 16.8 mVpp | About 1/119 because of the divider and the load of the input resistance of Q1 |
| Collector of Q1 (CH1) at the same time | about 0.50 Vpp, nearly inverted (gain about 30) | Calculated value for h<sub>FE</sub> = 100 |
| Swing of the collector for a loud sound (sound pressure 1 Pa) (estimate) | about 0.05 V (RMS value) | Assumes a microphone sensitivity of −44 dBV/Pa (about 6.3 mV at 1 Pa). The output resistance of the microphone is as high as R1, 2.2 kΩ, so connecting the input resistance of Q1 (about 0.6 kΩ) lowers the signal to about 0.22 times: 6.3 mV × 0.22 × 38 ≈ 0.05 V. The LED current swings by 0.05 V ÷ 233 Ω ≈ 0.2 mA, which is hard to see. Clap or blow right in front of it and the swing becomes visible |

The bias current of the microphone (R1 = 2.2 kΩ) assumes a typical ECM value (about 0.3 mA).
If you have the datasheet of the real part, choose R1 again from its value.

## Verification with LTspice

`sim/04-mic.cir` runs a transient analysis with W1 (1 kHz, 2 Vpp) fed in as in Fig. 3. Q1 is a substitute model fitted
to h<sub>FE</sub> = 100, and the LED is the same assumed model as in 1-1 (not measured).

<details><summary>Results table</summary>

| Item | Number in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Base current of Q1 | about 43 µA | 43.2 µA | agrees |
| Collector current of Q1 (no sound) | about 4.3 mA | 4.26 mA | agrees |
| Collector-emitter voltage of Q1 (no sound) | about 2.1 V | 2.10 V | agrees |
| Input node (CH2) | about 16.8 mVpp | 16.8 mVpp | agrees |
| Collector (CH1) | about 0.50 Vpp, gain about 30 | 0.50 Vpp (29.7 times), phase 193° | corrected (it first said 0.62 Vpp and 38 times) |

</details>

The first figure of 38 times was g<sub>m</sub> × (R3 + the operating resistance of the LED) = 0.164 S × 233 Ω, without the
division (about 0.78) by C1, which is 160 Ω at 1 kHz, and the input of Q1 (r<sub>π</sub> (r-pi) about 0.6 kΩ), r<sub>bb′</sub>. The text, Fig. 5
and the table were corrected to this value.

## Sources

Original work.

See also: [Microphone (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/マイクロホン), [Electret microphone (Wikipedia)](https://en.wikipedia.org/wiki/Electret_microphone)
