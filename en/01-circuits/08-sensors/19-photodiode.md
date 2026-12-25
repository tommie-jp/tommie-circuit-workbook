---
book: circuits
chapter: 8
id: 8-19
title: Short-Circuit Current of a Photodiode
tier: 200
source: 自作
board: BB
ja: 5cd1b4223284384f84666ff3275a4bd6daaac27d
---

# 8-19 Short-Circuit Current of a Photodiode

A photodiode is a diode that gives a current proportional to the strength of light (the photocurrent) when light falls on its PN junction.
It is faster than the CdS of 8-1 or the phototransistor of 8-5 (the rise of the BPW34 is 100 ns), and the proportion between light and current holds over a wide range.
It is the basic part of light meters, optical communication receivers and remote-control receivers.

But only **the current with the voltage across it held at 0 V (the short-circuit current)** is proportional. If you take out a voltage with a single resistor,
as the voltage rises, part of the photocurrent flows back through the diode itself in the forward direction, and the voltage levels off at 0.3–0.4 V
(the open-circuit voltage, which rises only with the logarithm of the strength of light).

So an op-amp is used to build a **current-to-voltage converter (transimpedance amplifier)**. The op-amp holds the − input at the same 0 V as the + input (GND) (virtual ground, seen in 4-3),
so the photodiode is as good as shorted. All the photocurrent goes round through Rf to the output, and the output voltage is **V = I × Rf**.

In this exercise, you build a current-to-voltage converter with a BPW34 and an MCP6002, let it receive the light of a red LED blinked by W1 of the Analog Discovery 3 (AD3),
and watch the output square wave on the oscilloscope (the current-to-voltage converter circuit itself is also covered in 4-14). Then you remove the op-amp and compare with receiving through 47 kΩ alone.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/19-photodiode.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 MCP6002 turns the BPW34 photocurrent into a voltage
parts:
  W1: square 2,5 2,7 l=$\mathrm{W1}$
  G0: ground 2,7
  M2: voltmeter 3,3 3,5 l=$\mathrm{CH2}$
  G5: ground 3,5
  R2: resistor 4,3 6,3 330
  D2: led 6,3 6,5 red
  G6: ground 6,5
  PD1: photodiode 8,8 8,5 l=$\mathrm{PD1}$
  G1: ground 8,8
  U1A: opamp 11,6 +down
  G2: ground 9.5,8
  Rf: resistor 10,3.2 12,3.2 47k
  Cf: capacitor 10,1.4 12,1.4 22p
  M1: voltmeter 14,6 14,8 l=$\mathrm{CH1}$
  G3: ground 14,8
  C1: capacitor 16,2 16,4 100n
  VCC: vcc 16,2 5V
  G4: ground 16,4
wires:
  - 2,5 -- 2,3 -- 3,3 -- 4,3
  - 8,5 -- 9,5
  - 9,5 |- U1A.-
  - 9,1.4 -- 9,3.2 -- 9,5
  - 9,1.4 -- 10,1.4
  - 9,3.2 -- 10,3.2
  - 12,1.4 -- 13,1.4 -- 13,3.2
  - 12,3.2 -- 13,3.2
  - 13,3.2 -- 13,6
  - U1A.out -- 13,6 -- 14,6
  - U1A.+ -| 9.5,8
notes:
  - text 2,9.5 blue left: "Shine D2 on PD1 (aim it from about 1 cm)"
  - text 2,10.5 blue left: "U1 is MCP6002 (pin 8 +5V, pin 4 GND). C1 across pins 8, 4"
style:
  grid: on
  pitch: 1.2
spice:
  U1A: vp=5 vn=0
```

</details>

- **PD1 (BPW34)** has its anode on GND and its cathode on the − input of U1A. When light falls on it, the photocurrent I flows in the direction in which, in the outside circuit, current flows into the cathode
  (the direction that makes the anode + when seen as a battery)
- **U1A** holds the − input at 0 V (the same as the + input). The voltage across PD1 stays 0 V, and all of I goes through Rf. The output is **+I × Rf**
  (with 47 kΩ, 47 mV at 1 µA and 0.94 V at 20 µA). The MCP6002 swings its inputs and output almost to the supply rails (rail-to-rail), so it handles signals from near 0 V on a single 5 V supply
- **How to choose Rf**: the short-circuit current of the BPW34 is typically 70 µA at 1,000 lx (lux) of incandescent light (illuminant A) (Vishay datasheet). 47 kΩ was chosen to give 3.3 V at 70 µA.
  By a bright window the output levels off at 5 V; in that case lower Rf to 10 kΩ
- **Cf (22 pF)**: the junction capacitance of PD1 (70 pF at 0 V) on the − input delays the feedback of the op-amp and makes it prone to oscillate. Cf in parallel with Rf lowers the gain at high frequencies and stops it.
  The bandwidth is 1 / (2π (π is pi) × 47 kΩ × 22 pF) ≈ **154 kHz**, and the rise of a square wave is 2.2 × 47 kΩ × 22 pF ≈ **2.3 µs**
- **Light source**: a 0 to 4 V square wave from W1 blinks the red LED D2 through R2 (330 Ω). The current while lit is (4 − 1.9) V ÷ 330 Ω ≈ 6.4 mA,
  within the current W1 can supply (about 10 mA). CH2 watches W1
- The second section of U1 (U1B) is not used. Connect its + input to GND and its − input to its output (do not leave them floating)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/19-photodiode.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 BPW34 and MCP6002 converter (bend D2 toward PD1)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies, W1, CH2)
    pins: [V+, GND, 2+, W1, 2-]
  U1: dip8 @ e12 MCP6002
  C1: capacitor/ceramic c9 c12 100n
  Rf: resistor h8 h13 47k cap=left
  Cf: capacitor/ceramic i8 i13 22p
  PD1: photodiode h20 h17
  R2: resistor c22 c26 330
  D2: led b26(A) b28(K) red i=6.4mA vf=1.9V
  SC:
    type: device
    at: bottom
    label: Analog Discovery 3 (CH1)
    pins: [1+, 1-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t1 -- -b1 black
  - +t12 -- a12 red
  - a9 -- -t9 black
  - b13 -- b14 white
  - a15 -- -t15 black
  - j15 -- -b15 black
  - j14 -- -b14 black
  - g12 -- g8 orange
  - g13 -- g17 green
  - j20 -- -b20 black
  - AD.W1 -- a22 yellow
  - b22 -- b20 yellow
  - AD.2+ -- a20 blue
  - AD.2- -- -t24 black
  - a28 -- -t28 black
  - SC.1+ -- j12 orange
  - SC.1- -- -b11 black
```

</details>

- 5 V goes from V+ of the AD3 Supplies to the top + rail. Join the top and bottom − rails at the left end
- The **MCP6002** straddles the gap with its notch to the left. Pin 1 (VOUTA) is at the lower left, `f12`, and pin 8 (VDD) at the upper left, `e12`. Pin 2 (VINA−) is column 13 below, pin 3 (VINA+) is column 14 and goes to the − rail,
  and pin 4 (VSS) is column 15 and goes to the − rail. Connect pin 8 to the + rail, and put C1 in columns 9–12 (above)
- **U1B (unused)**: join pin 7 (VOUTB, column 13 above) and pin 6 (VINB−, column 14) with a short white wire, and connect pin 5 (VINB+, column 15) to the − rail
- **Rf and Cf**: extend output pin 1 (column 12) to column 8 with an orange wire, put Rf (columns 8–13) and Cf (columns 8–13) side by side, and return to column 13 of pin 2
- **PD1**: extend column 13 of pin 2 to column 17 with a green wire, and insert the cathode of the BPW34 into `h17` and the anode into `h20` (column 20 goes to the − rail).
  The BPW34 is a flat box; point its receiving face up. Tell the cathode by the mark at the base of the pins (outline drawing of the datasheet)
- **Light source**: W1 (yellow) goes to `a22`. Through R2 (columns 22–26) to the anode of D2 (`b26`), and the cathode (`b28`, column 28 to the − rail).
  Bend D2 with its pins left long, and shine its light on the receiving face of PD1 from about 1 cm above. CH2 (2+, blue) is on `a20` of column 20, extended from column 22 with a short yellow wire
- Oscilloscope CH1 (1+, orange) is on output column 12 (`j12`)
- The currents are 6.4 mA for D2 while lit (from W1), about 0.2 mA for the MCP6002, and the photocurrent flowing from the output into Rf (100 µA or less). They are well within the range of the AD3 and of the breadboard

## Instrument settings

The instrument is the AD3. Set V+ of the Supplies to 5 V. Set W1 to a square wave, 1 kHz, amplitude 2 V, offset 2 V (0 to 4 V).
In Scope, put CH1 on the output (column 12) and CH2 on W1 (column 20), with 200 µs/div horizontally, 200 mV/div for CH1 and 2 V/div for CH2. Trigger on a rising edge of CH2 at 2 V.
The room light also reaches PD1, so at first cover PD1 and D2 with your hand so that only the light of D2 reaches it.

The screen you should see (a calculated value **assuming** that the light of D2 gives a photocurrent of 20 µA, not measured. The photocurrent varies a lot with the distance and direction between D2 and PD1).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/scope/19-photodiode.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 W1 (CH2) blinks the LED, CH1 is photocurrent × Rf
time: 200us/div
trigger: ch2 rising 2V at -4div
ch1: {wave: square 1kHz 0.47V offset 0.47V, range: 200mV/div, position: -3div}
ch2: {wave: square 1kHz 2V offset 2V, range: 2V/div, position: 0div}
measure: [vmax, vmin, freq]
cursors: [100us, 600us]
```

</details>

- CH1 is a 1 kHz square wave like CH2, with a height of 0.94 V (= 20 µA × 47 kΩ). Divide the height you read by 47 kΩ to get the photocurrent
- Take your hand away and let in the room light, and the whole of CH1 is lifted (about 1.65 V for 35 µA at 500 lx, assumed). In a room with LED lighting or fluorescent lamps,
  a flicker at twice the mains frequency rides on it (100 Hz for the 50 Hz of eastern Japan, 120 Hz for the 60 Hz of western Japan). The photodiode sees a flicker the human eye cannot
- At 2 µs/div horizontally, you can see the rise take about 2.3 µs (set by the Rf × Cf time constant and the speed of the op-amp)
- **Compare with receiving through 47 kΩ alone**: pull out U1, insert a single 47 kΩ between column 13 and the − rail, and put CH1 on column 13. Received through a resistor, PD1 makes
  its cathode negative, and the same light gives only about −0.32 V. Even 3.5 times the light (20 → 70 µA) moves it only to −0.36 V (logarithmic)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| PD1 | PIN photodiode | BPW34 (Vishay. Short-circuit current typically 70 µA at 1,000 lx, junction capacitance 70 pF at 0 V) |
| U1 | Rail-to-rail op-amp | MCP6002 (one of its two sections is used) |
| Rf | Resistor (1/4 W) | 47 kΩ |
| Cf | Ceramic capacitor (CH characteristic or C0G) | 22 pF (220) |
| C1 | Multilayer ceramic capacitor | 0.1 µF (104) |
| R2 | Resistor (1/4 W) | 330 Ω |
| D2 | LED (red, light source) | V<sub>F</sub> ≈ 1.9 V. A clear high-brightness part is easy to aim |
| — | Power supply, signal | V+ of the AD3 Supplies (5 V), W1 (0 to 4 V, 1 kHz square wave) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Output (CH1), completely dark | 0 V to a few mV | The photocurrent is 0. Only the offset of the MCP6002 (up to ±4.5 mV) remains |
| Output (CH1), D2 lit | About 0.94 V (assuming a photocurrent of 20 µA) | V = I × Rf. I is proportional to the strength of light |
| Voltage of pin 2 (− input) | Almost 0 V (a few tens of µV) | Virtual ground. PD1 is as good as shorted |
| Rise of the output (10–90 %) | A few µs (2.3 µs calculated) | 2.2 × Rf × Cf |
| Flicker of the room light | 100 Hz or 120 Hz | Twice the mains frequency (50 / 60 Hz) |
| Column 13 when received through 47 kΩ alone | About −0.32 V (20 µA), about −0.36 V (70 µA) | Received through a resistor, it approaches the open-circuit voltage and is not proportional to the light |

## Verification with LTspice

`sim/19-photodiode.cir` solves Fig. 1. The BPW34 is modeled as "photocurrent + diode + 70 pF junction capacitance", with the diode chosen to match Vishay's values
(47 µA short-circuit current and 350 mV open-circuit voltage at 1 mW/cm²) (assumed). The MCP6002 is a model with 1 MHz GBW, 0.6 V/µs slew rate and an output of 5 mV to 4.975 V
(assumed, made from typical datasheet values). Photocurrents of 20 µA and 70 µA, and with the amplifier or with 47 kΩ alone, are swept with `.step`.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Output (photocurrent 20 µA) | 0.94 V | 0.940 V | Agrees |
| Output (photocurrent 70 µA) | 3.29 V | 3.29 V | Agrees |
| Voltage of the − input (20 µA) | Almost 0 V | −9 µV | Agrees |
| Rise of the output (10–90 %) | A few µs (2.3 µs calculated) | 1.6–3.9 µs | Agrees (the larger the photocurrent, the slower, because of the slew rate) |
| Received through 47 kΩ alone (20 µA) | About −0.32 V | −0.317 V | Agrees |
| Received through 47 kΩ alone (70 µA) | About −0.36 V | −0.358 V | Agrees (it would be −3.3 V if proportional. It levels off logarithmically) |

</details>

How many µA the light of D2 gives is not calculated (it changes by more than a factor of ten with the distance, the direction and the brightness of the LED). Divide the measured output height by 47 kΩ and replace the 20 µA of the text with it.

## Sources

Original work. The values of the BPW34 are from Vishay's [BPW34 datasheet](https://www.vishay.com/docs/81521/bpw34.pdf) (Basic Characteristics: short-circuit current, open-circuit voltage, junction capacitance),
and the values of the MCP6002 from Microchip's [MCP6001/1R/1U/2/4 datasheet](https://ww1.microchip.com/downloads/en/DeviceDoc/MCP6001-1R-1U-2-4-1-MHz-Low-Power-Op-Amp-DS20001733L.pdf) (GBWP, slew rate, output swing).

See also: [Photodiode (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/フォトダイオード), [Transimpedance amplifier (Wikipedia)](https://en.wikipedia.org/wiki/Transimpedance_amplifier)
