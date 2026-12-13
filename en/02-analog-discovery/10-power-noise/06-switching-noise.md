---
book: analog-discovery
chapter: 10
id: 10-6
title: Switching noise
tier: 200
source: 自作 (値の目安は TI LM2596 のデータシート、計器の操作は Digilent の Using the Spectrum Analyzer)
board: BB
ja: 012b85e6e413b9cfc2f2700145b5726d4d839a7d
---

# 10-6 Switching noise

The output of the buck DC-DC module built in 5-6 of the circuits book carries a swing that follows the switch turning on and off. This is switching noise,
and a linear regulator (10-3) does not have it. The swing appears as lines at the switching frequency and its integer multiples, so the time waveform (**Scope**) shows its shape and
**Spectrum** (FFT) gives its frequency and height. Akizuki's MBC2596-01 is a module carrying TI's LM2596, and the LM2596 oscillates at a **fixed 150 kHz** (datasheet; tolerance ±15 %).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/circuit/06-switching-noise.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Output noise of a buck module (LM2596) on CH1
parts:
  V1: vsource vin gnd 12
  G1: ground gnd
  M1:
    type: device
    model: MBC2596-01
    at: 7,3
    label: Buck DC-DC
    pins: [IN+, IN-, OUT+, OUT-]
  R1: resistor 9,5 9,7 100
  M2: voltmeter 11,5 11,7 l=$\mathrm{CH1}$
  G2: ground 9,7
points:
  vin: 2,2
  gnd: 2,4
wires:
  - vin -- 4.5,2 |- M1.IN+
  - gnd -- 3.5,4 |- M1.IN-
  - M1.OUT+ -| 5,5
  - 5,5 -- 9,5 -- 11,5
  - 9,7 -- 11,7
style:
  grid: on
  pitch: 1.2
```

</details>

- V1 is a 12 V AC adapter (DC output). M1 is the module set to 5 V (how to set it is in 5-6)
- R1 (100 Ω (ohms), 1/2 W) is the load, 50 mA. OUT− is not drawn. In this module the input and output GND are connected on the board (5-6)
- CH1 is the output. With AC coupling on the AD3's BNC adapter, the 5 V DC is removed and only the swing is seen

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/breadboard/06-switching-noise.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 5 V output to the top red rail, not 12 V
board: half
parts:
  ADP:
    type: device
    at: top
    label: 12 V AC adapter (DC out)
    pins: [GND, 12V]
  M1:
    type: device
    model: MBC2596-01
    at: top
    label: Buck DC-DC module (set to 5 V)
    pins: [IN+, OUT+, OUT-, IN-]
  SC:
    type: device
    at: bottom
    label: AD3 Scope/Spectrum + BNC adapter (CH1 AC)
    pins: [1+, 1-]
  R1: resistor/half c10 c14 100
wires:
  - ADP.12V -- M1.IN+ red
  - ADP.GND -- -t1 black
  - M1.IN- -- -t26 black
  - M1.OUT+ -- +t3 red [v36, h-272]
  - M1.OUT- -- -t4 black [v50, h-325]
  - +t10 -- a10 red
  - a14 -- -t14 black
  - SC.1+ -- +t8 orange
  - SC.1- -- -t17 black
```

</details>

- The wiring of Fig. 2 of 5-6 with the indicator LED removed. The 12 V goes from the adapter straight to IN+ of the module and does not enter the breadboard rails
- The top red rail is 5 V (OUT+) and the blue rail GND. R1 is in columns 10–14. For CH1, touch the core of a BNC cable (one with clips at the end) to the red rail and its outer shell to the blue rail

## Instrument settings

The AD3's own pins are DC-coupled only, and 5 V of DC cannot be cancelled on the fine scales (5-6 and 10-1). So attach the **BNC adapter** and set the CH1 jumper to AC.

| Instrument | Setting |
| --- | --- |
| Scope | CH1 AC-coupled, 10 mV/div, 2 µs/div (µs is microseconds), trigger CH1 rising at 0 V |
| Spectrum | CH1, 0–1.2 MHz, Hann window, 8 averages (rough guide), unit dBm |

Fig. 3 draws the waveform from the LTspice model (section below) approximated by a rounded rectangular pulse (calculated).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/scope/06-switching-noise.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Output swing (AC), 30 mVpp peaks at 150 kHz
time: 2us/div
trigger: ch1 rising 0V
ch1: {wave: pulse 150kHz 15.2mV duty 17% offset 10mV | rc 200ns, range: 10mV/div}
cursors: [0, 6.67us]
measure: [vpp, freq]
```

</details>

The peak rises during the roughly 1.1 µs the switch is on (17 % of the 6.67 µs period). The inductor current flows through the ESR (equivalent series resistance) of the output capacitor and the voltage jumps.
After the switch turns off, the inductor current falls to 0 and stops (discontinuous current, because the load is light). During this time, on the real part, the voltage at the switch node rings slightly
(section 8.4.1 of the datasheet, which says it is "normal, not a feedback instability").

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/spectrum/06-switching-noise.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 FFT, lines at 150 kHz and its multiples (model)
device: ad3
sweep: 0-1.2MHz
samples: 8192
window: hann
unit: dBm
ref: -20dBm
signal:
  - sine 150kHz -31.0dBm
  - sine 300kHz -34.8dBm
  - sine 450kHz -42.0dBm
  - sine 600kHz -52.7dBm
  - sine 750kHz -55.9dBm
  - sine 900kHz -60.0dBm
  - sine 1050kHz -56.5dBm
markers: [150k, 300k, 450k]
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| M1 | Buck DC-DC module | MBC2596-01 (LM2596, set to 5 V) |
| R1 | Resistor (1/2 W) | 100 Ω (5² / 100 = 0.25 W; 1/4 W is not enough) |
| — | Power supply | 12 V AC adapter. A buck converter needs an input higher than its output (same as 5-6) |
| — | Instruments | AD3 Scope and Spectrum (CH1), BNC adapter (AC coupling) and BNC cable |

## Values to check

Calculated. The values of the inductor and capacitor inside the module are not published, so these are the values of a model assuming 33 µH and 220 µF (ESR 0.1 Ω) (section below).
The real heights vary several times with the parts. The frequency is set by the LM2596 and does not change.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Frequency of the swing | **150 kHz** (127–173 kHz, ±15 %) | the LM2596's oscillation. It does not move when the load changes |
| Size of the swing | about 30 mVpp (0.6 % of 5 V) | ESR × the peak of the inductor current (about 0.26 A) |
| FFT lines | −31 dBm at 150 kHz, −35 dBm at 300 kHz, −42 dBm at 450 kHz | the peaks are sharp, so the lines at 2× and 3× are high |
| Output DC | 5.0 V | the value set with the trimmer |

- **Lines unrelated to the 50 / 60 Hz of the mains** (they appear at different places from the 100 / 120 Hz ripple of 10-1). The figure is the same in either region
- At the instants the switch turns on and off, thin ringing (spikes) of tens of MHz may ride on top. It comes from the slight inductance and capacitance of the wiring and the diode
  and is not in the model. It is outside the bandwidth of the breadboard and of the AD3's Scope (9 MHz), so its shape is not seen correctly (rough guide)
- With a heavier load (R1 as two in parallel, 50 Ω, 1 W) the inductor current becomes continuous, the peak shape approaches a triangle and the higher-order lines fall
- Whether a linear regulator after it can remove (or cannot remove) this noise is 10-7. As Fig. 4 of 10-3 shows, the PSRR of the 7805 is only about 43 dB at 150 kHz

## Verification with LTspice

`sim/06-switching-noise.cir` runs Fig. 1 for 60 ms and reads the last 0.1 ms. The inside of the module is assumed (L 33 µH with 0.1 Ω winding, output 220 µF with ESR 0.1 Ω and ESL 10 nH,
switch on-resistance 0.2 Ω, a generic Schottky model). The feedback of the LM2596 is left out, and a fixed duty cycle (17.2 %) that brings the output close to 5 V is given.
The FFT was calculated from 15 periods taken from the LTspice waveform.

<details><summary>Results table</summary>

| Item | Number in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Output DC | 5.0 V | 4.96 V | agrees (the duty cycle was matched) |
| Swing | about 30 mVpp | 30.3 mVpp (Fig. 3 reads 30.3 mVpp) | agrees |
| Peak of the inductor current | about 0.26 A (discontinuous) | 0.257 A, minimum −0.012 A | agrees |
| FFT at 150, 300, 450 kHz | −31, −35, −42 dBm | −31.0, −34.8, −42.0 dBm | agrees (Fig. 4 is drawn with the LTspice values) |
| Input current | — | 21.7 mA (95 % efficiency; the LM2596's own consumption is not included) | for reference |

</details>

## Sources

Original work. The oscillation frequency and the ringing in discontinuous mode are from the [TI LM2596 datasheet (SNVS124G)](https://www.ti.com/lit/ds/symlink/lm2596.pdf).
The instrument names and operations are from Digilent's [Using the Spectrum Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-spectrum-analyzer).
