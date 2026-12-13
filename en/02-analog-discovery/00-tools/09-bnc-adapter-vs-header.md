---
book: analog-discovery
chapter: 0
id: 0-9
title: The AD3 with and without the BNC adapter (straight from the header) — bandwidth and buffer length
tier: 200
source: 自作 (数値は Digilent の Analog Discovery 3 の公式仕様と TI の SN74HC14 のデータシート)
board: BB
ja: 8db829c6331136ae0dca45510f997b52cbff48f6
---

# 0-9 The AD3 with and without the BNC adapter (straight from the header) — bandwidth and buffer length

0-5 looked at the bandwidth difference with and without the BNC adapter through the numbers of the specification, and 0-6 and 2-10 through a Wavegen square wave.
In a loopback, however, the bandwidths of two stages, Wavegen and the oscilloscope, overlap, and the difference of the oscilloscope stage alone cannot be seen.
In this exercise the Wavegen square wave goes through a 74HC14 (Schmitt-trigger inverter) to make **edges faster than Wavegen's**,
and the same point is measured straight from the header (supplied wires) and with the BNC adapter + a 10:1 probe. A table also lists what the adapter changes
(input type, coupling) and what it does not (buffer length).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/circuit/09-bnc-adapter-vs-header.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 square wave through a 74HC14 for fast edges
parts:
  W1: square 1,2 1,4 l=$\mathrm{W1}$
  U1F: not 4,2 74HC14
  M1: voltmeter 7,2 7,4 l=$\mathrm{CH1}$
  G1: ground 1,4
  G2: ground 7,4
  VCC: vcc 9,1 5V
  C1: capacitor 9,1 9,3 100n
  G3: ground 9,3
wires:
  - 1,2 -- U1F.in
  - U1F.out -- 7,2
notes:
  - text 1,5.5 small left: "U1 is a 74HC14. Pin 14 to +5V, pin 7 to GND"
  - text 1,6 small left: "Unused inputs, pins 1, 3, 5 to GND, 9, 11 to +5V"
```

</details>

- W1 is a 0–5 V square wave (amplitude 2.5 V, offset 2.5 V) at 100 kHz. The rise of W1's edge (about 39 ns on the supplied wires) only decides
  when the 74HC14 threshold is crossed; the speed of the output edge is set by the 74HC14
- U1F is the sixth inverter of the 74HC14 (pin 13 → 12). CH1 reads the output 6Y
- The supply is the 5 V of V+. C1 (0.1 µF (microfarads)) is the decoupling capacitor right next to the IC

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/breadboard/09-bnc-adapter-vs-header.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 CH1 reads 6Y of the 74HC14 (column 12)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, 1-, W1, 1+]
  U1: dip14 @ e10 74HC14
  C1: capacitor/ceramic b6 b8 100n
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - -t1 -- -b1 black
  - a6 -- +t6 red
  - a8 -- -t8 black
  - a10 -- +t10 red
  - AD.1- -- -t5 black
  - AD.W1 -- a11 yellow
  - AD.1+ -- a12 orange
  - a13 -- +t13 red
  - a15 -- +t15 red
  - j10 -- -b10 black
  - j12 -- -b12 black
  - j14 -- -b14 black
  - j16 -- -b16 black
```

</details>

- Pin 1 of the 74HC14 is at the lower left (f10). On the upper row, from the right, are pin 14 (VCC, e10), 13 (6A, e11) and 12 (6Y, e12)
- Unused inputs: 4A (e15) and 5A (e13) on the upper row go to the +5 V rail, and 1A (f10), 2A (f12) and 3A (f14) on the lower row go to the bottom GND rail
- The bottom − rail is joined to the top − rail by the black wire at the left end (column 1). C1 is plugged between the two top rails in columns 6 and 8
- When measuring with the BNC adapter, instead of the 1+ supplied wire, put the tip of the 10:1 probe in a free hole of column 12 and its ground clip on column 16 (GND)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable |
| Wavegen (W1) | Square, 100 kHz, amplitude 2.5 V, offset 2.5 V |
| Device Manager | the configuration with the largest Scope buffer (32,768 points; 1-10) |
| Scope (CH1) | Range about 2 V/div, trigger on the CH1 rising edge at 2.5 V, 20 ns/div. Rise Time in Measurements. With the BNC adapter, set the probe attenuation to 10× and finish the compensation beforehand (2-9) |
| Device Options | set the system frequency to its maximum, 125 MHz (the sample interval becomes 8 ns) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/scope/09-bnc-adapter-vs-header.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Same 6Y edge, header about 40 ns, BNC about 14 ns
time: 20ns/div
trigger: ch1 rising 2.5V
ch1: {wave: square 100kHz 2.5V offset 2.5V | rc 18ns, range: 1V/div, position: -2.5div}
ch2: {wave: square 100kHz 2.5V offset 2.5V | rc 6.5ns, range: 1V/div, position: -2.5div}
measure: [rise, vpp]
```

</details>

ch1 in Fig. 3 is the expected trace straight from the header (supplied wires), and ch2 the same point measured with the BNC adapter + 10:1 probe.
The waves, measured in two separate runs, are drawn on top of each other at the same scale. Both are ideal shapes approximated by a first-order RC (τ (tau) = t<sub>r</sub> ÷ 2.2)
(ch1 with τ = 18 ns gives t<sub>r</sub> 39.2 ns, ch2 with τ = 6.5 ns gives 14.3 ns); the real waves have a little overshoot and steps.

## Parts

| Symbol | Part | Value / type | Note |
| --- | --- | --- | --- |
| U1 | Schmitt-trigger inverter | 74HC14 | 5 V. Output transition time typically 8 ns (V<sub>CC</sub> 4.5 V, 50 pF load) |
| C1 | Multilayer ceramic | 0.1 µF | decoupling |
| — | BNC adapter and 10:1 probe | Digilent BNC Adapter Board | the side being compared. Use a probe whose bandwidth is well above the oscilloscope's (100 MHz class) |

## Values to check

The rise time is estimated as the square root of the sum of squares of t<sub>r</sub> of the connected stages (rough guide). For the oscilloscope stage t<sub>r</sub> ≈ 0.35 ÷ bandwidth (2-10).

| | Straight from the header (supplied wires) | BNC adapter + 10:1 probe |
| --- | --- | --- |
| Oscilloscope bandwidth (−3 dB) | 9 MHz | 30 MHz or more |
| t<sub>r</sub> of the oscilloscope stage | 0.35 ÷ 9 MHz = 38.9 ns | 0.35 ÷ 30 MHz = 11.7 ns or less |
| t<sub>r</sub> combined with the 74HC14 output (8 ns) | √(38.9² + 8²) = **39.7 ns** | √(11.7² + 8²) = **14.2 ns** or less |
| Input type | differential (1+ and 1−) | single-ended (the outer shell of the BNC is GND) |
| Input coupling | DC only | DC or AC (−3 dB of AC at 1.6 Hz) |
| Buffer length | up to 32,768 points / ch (set by the Device Manager configuration) | **the same** (the adapter only reroutes the signal) |
| Input impedance | 1 MΩ (megohm) ‖ 24 pF | the same (about 10 MΩ with a 10:1 probe) |

- The 39.7 ns straight from the header is set almost entirely by the oscilloscope's own bandwidth. The 8 ns of the 74HC14 cannot be seen
- The 14 ns with the BNC adapter is less than twice the sample interval (8 ns). WaveForms interpolates between samples when drawing, so
  a reading appears, but this is close to the lower limit of the speed the AD3 can measure (rough guide)
- The buffer length is the same, so on the same 20 ns/div screen the length of time that can be recorded does not change. What the adapter changes is
  only the bandwidth and the input type and coupling

## Verification with LTspice

`sim/09-bnc-adapter-vs-header.cir` takes the output of the 74HC14 as a trapezoidal step with an 8 ns 10–90 % time (assumption),
passes it through the oscilloscope stage as first-order low-pass filters with f<sub>−3dB</sub> = 9 MHz and 30 MHz (assumption), and reads the 10–90 % time.

<details><summary>Results table</summary>

| Item | Text | LTspice | Verdict |
| --- | --- | --- | --- |
| t<sub>r</sub> straight from the header (9 MHz) | 39.7 ns | 39.65 ns (input step 8.00 ns) | agrees |
| t<sub>r</sub> with the BNC adapter (30 MHz) | 14.2 ns | 14.36 ns | agrees (0.2 ns longer) |

</details>

The square root of the sum of squares is the formula for stages with Gaussian responses, and it is slightly off for a first-order low-pass combined with a trapezoid, but the difference was 0.2 ns or less. The τ values of Fig. 3 (18 ns and 6.5 ns) were chosen to match these two values.

## Sources

Original work. The oscilloscope bandwidth (9 MHz on the header, 30 MHz or more with BNC), the input type and coupling, the 1.6 Hz of AC coupling, the input impedance,
the buffer length and the range of the system frequency are from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Analog Input Channels section). The transition time and pinout of the 74HC14 are from TI's
[SN74HC14 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc14.pdf).
