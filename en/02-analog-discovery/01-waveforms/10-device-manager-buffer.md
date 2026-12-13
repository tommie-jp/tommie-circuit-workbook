---
book: analog-discovery
chapter: 1
id: 1-10
title: Device Manager — switching how buffer length is shared among the instruments
tier: 100
source: 自作 (数値は Digilent の Analog Discovery 3 の公式資料)
board: BB
device: AD3
ja: 022a5a6438eae4d3161b9f69f78612733511f25f
---

# 1-10 Device Manager — switching how buffer length is shared among the instruments

The Analog Discovery 3 (AD3) shares its record memory among Scope, Wavegen, Logic Analyzer and Pattern
Generator according to one of **six fixed configurations**.
**Device Manager** (`Settings > Device Manager`) is the screen for choosing the configuration.
Here, check how the buffer lengths (the number of recorded points per channel) of Scope and Wavegen trade places
from one configuration to another.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/10-device-manager-buffer.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback wiring (as in 0-3)
parts:
  W1: sine 1,1 1,3 1
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

The wiring stays the loopback of 0-3. What changes here is not the wiring but the Device Manager
setting.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/breadboard/10-device-manager-buffer.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (W1 tied to 1+, as in 0-3)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [v126]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

Plug W1 and 1+ into the same column 5, and gather GND and 1− on the top − rail. There are no parts, and no power supply is used.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, 1 kHz, amplitude 1 V |
| Scope (CH1, CH2) | First check the upper limit of Buffer (the Scope field for the number of recorded points) in the current configuration |
| Device Manager | Switch from the current configuration → configuration 2, where Scope is largest → configuration 5, where Scope is smallest, and look at the upper limit of the Scope Buffer each time |

The waveform itself looks the same in every configuration. A configuration changes only the number of recorded points (the upper limit of Buffer). Fig. 3 is
the 1 kHz, 1 V amplitude sine wave that can be read in any configuration.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/scope/10-device-manager-buffer.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Same CH1 in any configuration — 2.00 Vpp, 1.000 kHz
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
cursors: [0, 1ms]
measure: [vpp, freq]
```

</details>

## Values to check (AD3)

The AD3 Reference Manual (Device Configuration section, Table 1) lists the buffer lengths of configurations 1–6.
The unit KiS is 1024 samples (1 KiS = 1,024 points).

| Configuration | Scope | Wavegen (carrier) | Logic Analyzer | Pattern Generator |
| --- | --- | --- | --- | --- |
| 1 | 16 KiS (16,384 points) | 16 KiS | 16 KiS | 2 KiS |
| 2 | **32 KiS (32,768 points)** | 4 KiS | 4 KiS | 2 KiS |
| 3 | 8 KiS (8,192 points) | **32 KiS** | 2 KiS | 2 KiS |
| 4 | 16 KiS | 4 KiS | **32 KiS** | 2 KiS |
| 5 | 4 KiS (4,096 points) | 4 KiS | **32 KiS** | **32 KiS** |
| 6 | 8 KiS | 16 KiS | 2 KiS | 2 KiS |

How to read it:

- The specification "Scope buffer up to 32,768 points/ch" corresponds to the 32 KiS of configuration 2.
  Read the values in the table as per channel (the manual's table does not say whether they are per channel or a total;
  this is a judgment from the agreement with "per channel" in the specification. **Not verified**)
- A footnote of the specification says that **using only one Scope channel increases it to 65,536 points**
  (the memory of two channels is gathered into one. In configuration 2, 32,768 × 2 = 65,536)
- **Which configuration is the default is not written in the documents at hand (not verified)**. Check the configuration
  selected in Device Manager on the real instrument and the upper limit of the Scope Buffer

| Configuration | Buffer length of CH1 | Can CH2 be used |
| --- | --- | --- |
| Configuration 2 (Scope largest) | 32,768 points | Yes |
| Configuration 2, CH1 only | 65,536 points (twice) | No |
| Configuration 5 (Scope smallest) | 4,096 points | Yes |

Scope differs eightfold (32,768 ÷ 4,096) between configurations 2 and 5; in exchange, configuration 5 raises Logic Analyzer and
Pattern Generator to 32 KiS. **Take memory from the instruments the current experiment does not need, and give
a long record to the instruments it uses**: that is the idea of this screen.

For Wavegen, the number of points of a waveform that can be made with Custom (3-4, 3-10) changes with the configuration (the maximum,
32,768 points, in configuration 3). When the number of Scope points needed goes beyond this range, use the Record mode of 2-11
(streaming to the PC).

Switching the setting reconfigures the device (rewrites the FPGA), and the device may look
disconnected for a moment. The waveform of an experiment in progress is lost, so switch between
measurements (this reconfiguration behavior is general WaveForms behavior and is not written in that
section of the AD3 manual. **Not verified**).

## Verification with LTspice (not applicable)

This exercise is about how the instrument memory is shared, and the circuit is the loopback of 0-3. KiS is 1024 samples, so 16 KiS = 16,384 points, 32 KiS = 32,768 points, 8 KiS = 8,192 points and 4 KiS = 4,096 points. With only one Scope channel, 32,768 × 2 = 65,536 points. The ratio between configurations 2 and 5 is 32,768 / 4,096 = 8 times. This agrees with the values in the text.

## Sources

Original work. The buffer lengths are from Digilent's
[Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
(Table 1 of Device Configuration) and
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Horizontal System section).
