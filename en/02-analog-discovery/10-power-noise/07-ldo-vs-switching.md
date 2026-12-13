---
book: analog-discovery
chapter: 10
id: 10-7
title: LDO versus switching
tier: 200
source: 自作 (値の目安は TI LM340・LM2596 のデータシート、計器の操作は Digilent の Using the Spectrum Analyzer)
board: BB
ja: b47b115588530c0c3ef7d36f4cc6b5d53f0abb92
---

# 10-7 LDO versus switching

Three ways of making 5 V at 50 mA from 12 V are compared side by side for **efficiency** (output power ÷ input power) and **output noise**. A linear regulator (a 7805 or an LDO) is quiet but
turns the voltage difference straight into heat. A switching regulator (10-6) makes little heat but produces 150 kHz noise. A common compromise is to step down with a switching regulator to a slightly higher voltage
and put a linear regulator after it (a post-regulator). **Spectrum** checks how much the PSRR of the 7805 (10-3) removes the noise.

| Case | Connection | What changes |
| --- | --- | --- |
| A linear only | 12 V → 7805 → 5 V | remove the module and put the adapter's 12 V on the top red rail |
| B switching only | 12 V → module (5 V) → load | same as 10-6 |
| C switching + linear | 12 V → module (7.5 V) → 7805 → 5 V | Fig. 1 and Fig. 2 |

The 7805 is not an LDO (it needs 2 V between input and output). With an LDO (such as the AMS1117 of 5-4 of the circuits book) the 7.5 V of C can be lowered to about 6 V,
and the efficiency rises a little. The mechanism that removes the noise is the same, so this exercise compares with the 7805 you have.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/circuit/07-ldo-vs-switching.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Buck module at 7.5 V followed by a 7805 (case C)
parts:
  V1: vsource vin gnd 12
  G1: ground gnd
  M1:
    type: device
    model: MBC2596-01
    at: 7,3
    label: Buck DC-DC
    pins: [IN+, IN-, OUT+, OUT-]
  M3: voltmeter 6.5,5 6.5,7 l=$\mathrm{CH2}$
  C1: capacitor 8.5,5 8.5,7 0.33u
  U1: regulator 11,5 7805
  C2: capacitor 13,5 13,7 0.1u
  R1: resistor 15,5 15,7 100
  M2: voltmeter 17,5 17,7 l=$\mathrm{CH1}$
  G2: ground 11,7
points:
  vin: 2,2
  gnd: 2,4
wires:
  - vin -- 4.5,2 |- M1.IN+
  - gnd -- 3.5,4 |- M1.IN-
  - M1.OUT+ -| 5,5
  - 5,5 -- 6.5,5 -- 8.5,5 -- U1.in
  - U1.out -- 13,5 -- 15,5 -- 17,5
  - U1.gnd -- 11,7
  - 6.5,7 -- 8.5,7 -- 11,7 -- 13,7 -- 15,7 -- 17,7
style:
  grid: on
  pitch: 1.2
```

</details>

- M1 is the module of 10-6, with its output reset to 7.5 V with the trimmer (2.5 V between the 7805's input and output, leaving margin over the 2 V dropout)
- C1 and C2 are the input and output capacitors of the 7805 (the same values as 10-3). R1 (100 Ω (ohms), 1/2 W) is the 50 mA load
- CH1 is the output of the 7805 (5 V) and CH2 the output of the module (7.5 V). Both see only the swing through the AC coupling of the BNC adapter

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/breadboard/07-ldo-vs-switching.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Top red rail 7.5 V, bottom red rail 5 V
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
    label: Buck DC-DC module (set to 7.5 V)
    pins: [IN+, OUT+, OUT-, IN-]
  SC:
    type: device
    at: bottom
    label: AD3 Scope/Spectrum + BNC adapter (AC)
    pins: [1+, 1-, 2+, 2-]
  U1: regulator/to220 f15 f16 f17 7805
  C1: capacitor g15 g16 0.33uF cap=left
  C2: capacitor h16 h17 0.1uF cap=right
  R1: resistor/half i17 i21 100
wires:
  - ADP.12V -- M1.IN+ red
  - ADP.GND -- -t1 black
  - M1.IN- -- -t26 black
  - M1.OUT+ -- +t3 red [v36, h-272]
  - M1.OUT- -- -t4 black [v50, h-325]
  - +t11 -- a11 orange
  - e11 -- f11 orange
  - h11 -- h15 orange
  - i16 -- -b16 black
  - j17 -- +b17 red
  - j21 -- -b21 black
  - -t30 -- -b30 black
  - SC.1+ -- +b24 yellow
  - SC.1- -- -b26 black
  - SC.2+ -- +t28 orange
  - SC.2- -- -b28 black
```

</details>

- The top red rail is the module's 7.5 V. It comes down into the upper block in column 11, crosses the gap, and goes from column 11 of the lower block to IN of the 7805 (column 15) (orange)
- The 7805 is in f15–f17 (IN, GND, OUT). From OUT in column 17 to the bottom red rail (5 V). GND in column 16 goes to the bottom blue rail, and the top and bottom blue rails are joined in column 30
- 1+ (yellow) goes to the bottom red rail and 2+ (orange) to the top red rail. For case A, remove the module and plug the adapter's 12 V into the top red rail (the 7805 input becomes 12 V)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Scope | CH1 and CH2 both AC-coupled through the BNC adapter. CH1 0.2 mV/div, CH2 10 mV/div, 2 µs/div (µs is microseconds), trigger CH2 rising at 0 V |
| Spectrum | CH1 (and CH2 for case C), 0–1.2 MHz, Hann window, 8 averages (rough guide), unit dBm |
| Input current | put the mA range of a multimeter between the adapter's + and the module (the 7805 for case A) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/scope/07-ldo-vs-switching.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Case C, 32 mVpp (CH2) to 0.7 mVpp (CH1)
time: 2us/div
trigger: ch2 rising 0V
ch1: {wave: pulse 150kHz 0.345mV duty 17% offset 0.228mV | rc 200ns, range: 200uV/div}
ch2: {wave: pulse 150kHz 16.2mV duty 17% offset 10.7mV | rc 200ns, range: 10mV/div}
measure: [vpp, freq]
```

</details>

Fig. 3 draws the peak heights of the LTspice model with the same rounded pulse as 10-6 (calculated). CH1 is about 1/47 of CH2 (−33 dB), and
on a scale whose division is 1/50 as large it looks about the same shape. In the screen, CH2 is the 7.5 V swing and CH1 the swing at 5 V.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/spectrum/07-ldo-vs-switching.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 Case C 5 V FFT, 150 kHz at −74 dBm (B −31 dBm)
device: ad3
sweep: 0-1.2MHz
samples: 8192
window: hann
unit: dBm
ref: -50dBm
signal:
  - sine 150kHz -73.8dBm
  - sine 300kHz -71.6dBm
  - sine 450kHz -75.6dBm
  - sine 600kHz -78.0dBm
  - sine 750kHz -79.8dBm
  - sine 900kHz -91.2dBm
  - sine 1050kHz -89.4dBm
markers: [150k, 300k, 450k]
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| M1 | Buck DC-DC module | MBC2596-01 (set to 7.5 V for case C, 5 V for case B) |
| U1 | Three-terminal regulator (TO-220) | 7805 |
| C1 | Ceramic capacitor (334) | 0.33 µF |
| C2 | Ceramic capacitor (104) | 0.1 µF |
| R1 | Resistor (1/2 W) | 100 Ω (0.25 W) |
| — | Power supply | 12 V AC adapter. The difference between linear and switching shows more clearly the larger the difference between input and output (same as 5-6) |
| — | Instruments | AD3 Scope and Spectrum, BNC adapter, multimeter (input current) |

## Values to check

Calculated. Output 5 V, 50 mA (0.25 W). The quiescent current of the 7805 is 5 mA and that of the LM2596 is 5 mA (both typical values from the datasheets).
The inside of the module is the same assumed model as 10-6.

| Case | Input current | Efficiency | Power turned into heat | 150 kHz line at 5 V | What it shows |
| --- | --- | --- | --- | --- | --- |
| A linear only | 55 mA | 38 % | 0.41 W (7805) | none (the datasheet noise is 40 µV over 10 Hz–100 kHz) | quiet, but 7 V × 50 mA becomes heat |
| B switching only | about 27 mA | about 77 % | about 0.07 W | −31 dBm (30 mVpp) | twice the efficiency, but a 150 kHz line stands up |
| C switching + linear | about 40 mA | about 52 % | 0.23 W (of which 0.16 W in the 7805) | **−74 dBm** (0.7 mVpp) | the 7805 lowers the noise by 43 dB. The efficiency is between A and B |

- Heat of the 7805: the 0.41 W of case A raises the temperature by 10 °C with the datasheet's RθJA (θ is theta; TO-220, on the test board, 23.9 °C/W), and by about twice that if it just stands in the breadboard (rough guide).
  It stays at a temperature you can touch, but at 10 times the current a heat sink is needed
- The line of case C falls to −74 dBm by the 7805's PSRR at 150 kHz (Fig. 4 of 10-3, about 43 dB). The 300 kHz line stays higher because the PSRR is shallower there (37 dB), and at −72 dBm it is the highest
- If the difference in line height (B − C) agrees with the PSRR measured with Network in 10-3, the two exercises' measurements are seeing the same thing
- The 40 µV of noise of the 7805 in case A is the total over 10 Hz–100 kHz; as a single FFT line it is below −80 dBm (near the floor of the AD3's FFT; rough guide)

## Verification with LTspice

`sim/07-ldo-vs-switching.cir` runs case C for 60 ms and reads the last 0.1 ms. The buck converter is the same assumed model as 10-6 with a duty cycle of 27 %, and the 7805 is the same assumed model as 10-3.
Case B is `sim/06-switching-noise.cir`, and case A is arithmetic (input current = 50 mA + 5 mA). The FFT was calculated from 15 periods taken from the LTspice waveform.

<details><summary>Results table</summary>

| Item | Number in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Module output (C) | 7.5 V, 32 mVpp | 7.50 V, 32.4 mVpp | agrees |
| 7805 output (C) | 5.0 V, 0.7 mVpp | 5.00 V, 0.69 mVpp | agrees |
| 150 and 300 kHz lines at 5 V (C) | −74, −72 dBm | −73.8, −71.6 dBm | agrees (Fig. 4 uses the LTspice values) |
| Input current (C) | about 40 mA | 35.2 mA + 5 mA of the LM2596 (added, as it is not in the model) | agrees |
| Input current (B) | about 27 mA | 21.7 mA + 5 mA | agrees |

</details>

## Sources

Original work. The quiescent currents and thermal resistance are from the [TI LM340 / LM7805 datasheet (SNOSBT0L)](https://www.ti.com/lit/ds/symlink/lm340.pdf) and
the [TI LM2596 datasheet (SNVS124G)](https://www.ti.com/lit/ds/symlink/lm2596.pdf).
The instrument names and operations are from Digilent's [Using the Spectrum Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-spectrum-analyzer).
