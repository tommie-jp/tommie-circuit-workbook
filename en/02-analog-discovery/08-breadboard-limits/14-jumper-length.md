---
book: analog-discovery
chapter: 8
id: 8-14
title: How long a jumper can carry a 10 MHz square wave
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 71301701742e9a78a79a10dc82287589dcf55af7
---

# 8-14 How long a jumper can carry a 10 MHz square wave

When a logic output is sent to the input of another IC over a jumper, a long jumper produces
**overshoot and ringing** at the corners of the waveform on the receiving side. The jumper inductance (8-3) and
the input capacitance of the receiver form a series resonant circuit. This exercise sends a 10 MHz square wave from a 74HC14 output
to the input of the next gate over jumpers 5, 10, 20 and 30 cm long, and looks at **up to what length it still arrives as a square wave**.
Finally, a 100 Ω (ohm) series resistor on the output side suppresses the ringing.

There are two criteria for "arrives". (1) The receiving voltage does not exceed the supply (5 V) by more than 0.5 V (no current into the input protection diodes),
and (2) it settles to 5 V ± 0.25 V before the next corner (50 ns later).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/circuit/14-jumper-length.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 74HC14 output (U1A) to U1B input through jumper Lj
parts:
  W1: sine 2,4 2,7 l=$\mathrm{W1}$
  U1A: not 5,4 74HC14
  M1: voltmeter 8,4 8,7 l=$\mathrm{CH1}$
  Lj: inductor 9,4 12,4 227n l=$\mathrm{L_j}$
  M2: voltmeter 13,4 13,7 l=$\mathrm{CH2}$
  U1B: not 16,4 74HC14
  Y2: port 19,4 out
  G1: ground 8,7
wires:
  - 2,4 -- U1A.in
  - U1A.out -- 8,4
  - 8,4 -- 9,4
  - 12,4 -- 13,4
  - 13,4 -- U1B.in
  - U1B.out -- 19,4
  - 2,7 -- 8,7
  - 8,7 -- 13,7
notes:
  - text 1,9 small left: "U1 is a 74HC14. PIN 14 VCC to +5V, PIN 7 to GND"
  - text 1,10 small left: "100 nF across PIN 14 and 7. U1A PIN 1 to 2, U1B PIN 3 to 4"
  - text 1,11 small left: "Unused inputs PIN 5, 9, 11, 13 to GND"
style:
  pitch: 1.2
```

</details>

- W1 is the AD3 Wavegen. The Schmitt trigger of U1A turns a 10 MHz sine wave (0.5–4.5 V) into a square wave
- L<sub>j</sub> is not a part but the equivalent inductance of the jumper under test (equivalent circuit; the figure shows 227 nH for 20 cm). Estimate it from the length with the formula of 8-3
- CH1 is the output of U1A (sending side) and CH2 the input of U1B (receiving side). **The 24 pF input capacitance of CH2 is also a load on the receiving side** (larger than the 3 pF input of U1B)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/breadboard/14-jumper-length.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Jumper under test joins col 11 (1Y) and col 12 (2A)
board: half
parts:
  U1: dip14 @ e10 74HC14
  C1: capacitor/ceramic c8 c10 100n
  JMP:
    type: device
    at: bottom
    label: Test jumper (5/10/20/30 cm)
    pins: [A, B]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [V+, GND, 1-, 2-, W1, 1+, 2+]
wires:
  - AD.V+ -- +b1 red
  - AD.GND -- -b2 black
  - +b30 -- +t30 red
  - -b29 -- -t29 black
  - a10 -- +t10 red
  - a8 -- -t8 black
  - j16 -- -b16 black
  - j14 -- -b14 black
  - a15 -- -t15 black
  - a13 -- -t13 black
  - a11 -- -t11 black
  - AD.W1 -- j10 yellow
  - AD.1+ -- h11 orange
  - JMP.A -- j11 green
  - JMP.B -- j12 green
  - AD.2+ -- h12 white
  - AD.1- -- -b4 black
  - AD.2- -- -b6 black
```

</details>

- U1 PIN 1 (1A) is at f10, PIN 2 (1Y) at f11 and PIN 3 (2A) at f12. PIN 14 (VCC) is at e10, going from a10 to the + rail. Plug C1 100 nF between VCC (column 10) and GND (column 8)
- The unused inputs (PIN 5, 9, 11, 13) go to the GND rail with short black wires (do not leave CMOS inputs floating)
- The two green wires are the two ends of the jumper under test. In reality one jumper goes into columns 11 and 12, and its length is changed to 5, 10, 20 and 30 cm.
  Do not make it a ring; stretch it out on the desk in a U shape
- The AD3 sits at the bottom. Power comes in on the bottom rails (+b, −b) and crosses to the top rails at the right end

## Instrument settings

The instruments are the Analog Discovery 3 Supplies, Wavegen and Scope (with the BNC adapter).

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V |
| Wavegen | W1: Sine, 10 MHz, Amplitude 2 V, Offset 2.5 V (0.5–4.5 V) |
| Scope | CH1 = U1A output (column 11), CH2 = U1B input (column 12). Range 1 V/div for both, time base 20 ns/div |
| Measure | Maximum, Minimum and Rise of CH2 |
| Procedure | Jumper 5 → 10 → 20 → 30 cm. At 20 cm, add R<sub>s</sub> 100 Ω between the U1A output and the jumper |

**The bandwidth of the AD3 Scope (30 MHz or more with the BNC adapter, rough guide) is below the ringing frequency (50–150 MHz).**
The ringing on the screen looks smaller and more rounded than it really is (the 51 MHz of 30 cm is still visible; the 148 MHz of 5 cm is hardly visible).
Fig. 3 is a calculation of the real voltage on the receiving side (20 cm). If the ringing in the measured waveform is smaller than in the figure, that is the bandwidth of the instrument.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/scope/14-jumper-length.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 20 cm jumper, CH2 peaks at 6.7 V, rings at 64 MHz
time: 20ns/div
trigger: ch1 rising 2.5V
ch1: {wave: square 10MHz 2.5V offset 2.5V | rc 1.5ns, range: 2V/div, position: -2div}
ch2: {wave: ch1 | lc 64.3MHz 1.83, range: 2V/div, position: -2div}
measure: [vmax, vmin, freq]
```

</details>

## Parts

| Part | Value / type | Note |
| --- | --- | --- |
| U1 | 74HC14 (six Schmitt-trigger inverters) | Input capacitance 3 pF (typ), input clamp current ±20 mA (absolute maximum, datasheet values) |
| C1 | 100 nF (104), multilayer ceramic capacitor | Right next to the power pin of U1 (8-9) |
| Jumper | 0.64 mm solid wire, 5, 10, 20 and 30 cm | Swap them one at a time |
| R<sub>s</sub> | 100 Ω, 1/4 W | Series resistor added at 20 cm. Power below 1 mW |
| Power supply | AD3 Supplies 5 V | The 74HC14 draws a few mA |

## Values to check

Calculated values. The U1A output is a trapezoid rising 0→5 V in 5 ns, with an output resistance of 50 Ω (both **assumptions**; the datasheet's
output transition time is 8 ns typ with a 50 pF load). Receiving capacitance C = 3 pF + 24 pF = 27 pF. The jumper L is from the formula of 8-3 (**assumption**; the wire capacitance is ignored).
Resonance f<sub>0</sub> = 1 / (2π√(LC)) (π (pi)), Q = √(L/C) / R.

| Jumper | L | f<sub>0</sub> | Q | Receiving maximum | Settles (± 0.25 V) | Arrives? |
| --- | --- | --- | --- | --- | --- | --- |
| 5 cm | 43 nH | 148 MHz | 0.80 | 5.19 V | 6 ns | **Arrives** |
| 10 cm | 100 nH | 96.9 MHz | 1.22 | 5.82 V | 11 ns | exceeds (1) |
| 20 cm | 227 nH | 64.3 MHz | 1.83 | **6.72 V** | 28 ns | exceeds (1) |
| 30 cm | 366 nH | 50.6 MHz | 2.33 | 7.32 V | 45 ns | exceeds (1), and (2) is borderline |
| 20 cm + R<sub>s</sub> 100 Ω | 227 nH | 64.3 MHz | 0.61 | **5.05 V** | 12 ns | **Arrives** (the rise slows to 7.7 ns) |

- On the falling edge it overshoots below 0 V by the same amount (−1.72 V at 20 cm)
- **To send a 10 MHz square wave with 74HC, keep the jumper to about 5 cm.** For a longer one, put a series resistor (here 100 Ω) on the output side
  to bring Q below 0.7. A rough guide for the resistor value is 2√(L/C) − 50 Ω (for 20 cm, 2√(227 nH / 27 pF) − 50 = 133 Ω; the E24 value 100 Ω gives Q 0.61)
- The part of the ringing above the supply is, in the real thing, sent to the supply by the input protection diodes. The current in the jumper reaches about 30 mA (calculated value),
  so at 10 cm or more it may exceed the input clamp current of ±20 mA (rough guide; the model has no diodes)
- Of the 27 pF on the receiving side, 24 pF is the CH2 input capacitance. **Connecting an instrument changes the circuit**: with a 10:1 probe (0-5) the receiving side is lighter,
  so f<sub>0</sub> rises and Q rises too (the ringing becomes faster and larger)

## Verification with LTspice

`sim/14-jumper-length.cir` runs a transient analysis of a trapezoidal source (0→5 V, 5 ns) → 50 Ω (→ R<sub>s</sub>) → jumper L → 27 pF,
and reads from the waveform the maximum on the rise of the third period and the time to enter 5 V ± 0.25 V (L and the output model are the assumptions in the text).

<details><summary>Results table</summary>

| Jumper | Value in the text (maximum, settling) | LTspice | Result |
| --- | --- | --- | --- |
| 5 cm | 5.19 V, 6 ns | 5.19 V, 6.0 ns | Match |
| 10 cm | 5.82 V, 11 ns | 5.82 V, 11.2 ns | Match |
| 20 cm | 6.72 V, 28 ns, minimum −1.72 V | 6.72 V, 28.4 ns, −1.72 V | Match |
| 30 cm | 7.32 V, 45 ns | 7.32 V, 44.7 ns | Match |
| 20 cm + R<sub>s</sub> 100 Ω | 5.05 V, 12 ns | 5.05 V, 11.5 ns | Match |

</details>

Fig. 3 is drawn by passing an ideal square wave through an RC (1.5 ns) and a second-order low-pass (64.3 MHz, Q 1.83), so the shape of the corners differs a little from the trapezoid and 50 Ω model.

## Sources

Original work. Instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual).
The input capacitance, transition time and input clamp current of the 74HC14 are from the [TI SN74HC14 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc14.pdf).
