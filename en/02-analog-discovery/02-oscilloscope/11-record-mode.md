---
book: analog-discovery
chapter: 2
id: 2-11
title: Long captures in Record mode (to disk)
tier: 100
source: 自作
board: BB
ja: 854759e640e7b8a25b7c7cdfa89f6ba848f70dc4
---

# 2-11 Long captures in Record mode (to disk)

Besides the usual Repeated mode, the Scope has a **Record** acquisition mode.
Record does not keep the data in the AD3's own buffer: it records while **streaming** to the PC's
RAM or disk, so it can capture lengths beyond the buffer limit
(the 4,096 to 65,536 points/ch seen in 1-10).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/11-record-mode.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Making and measuring a sine wave (as in 1-2)
parts:
  W1: sine 1,1 1,3 1
  R1: resistor 3,1 3,3 1k
  M1: voltmeter 5,1 5,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 5,3
```

</details>

The same circuit as 1-2: sine wave → load resistor → CH1.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/11-record-mode.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Measuring a sine wave on the breadboard (as in 1-2)
board: half
parts:
  R1: resistor c5 c10 1k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, W1, 1-, GND]
wires:
  - AD.W1 -- b5 yellow
  - AD.GND -- b10 black
  - AD.1+ -- a5 orange
  - AD.1- -- a10 black
```

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, 1 kHz, amplitude 1 V |
| Scope (CH1) | DC, switch the acquisition mode to **Record**, Sample Rate 1 MS/s, set a recording time of 10 s and save to a file |

Fig. 3 is 5 ms (5 periods) picked out by scrolling after the recording. The whole 10 s does not fit on the screen, so
zoom in on a part of it. The waveform itself is the same as in Repeated mode. Only the length of the recording differs.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/11-record-mode.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 5 ms of the 10 s record, 1.000 kHz, Vpp 2.00 V
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
cursors: [0, 1ms]
measure: [vpp, freq]
```

</details>

## Values to check

| Item | Value | What it shows |
| --- | --- | --- |
| Number of samples in 10 seconds at 1 MS/s | 10 million points (calculated) | **more than 150 times** the Scope's own buffer (at most 65,536 points/ch on the AD3, 1-10) (10 million ÷ 65,536 ≈ 153) |
| Length the built-in buffer alone can record at 1 MS/s | 65,536 points ÷ 1 MS/s ≈ 65.5 ms (AD3, CH1 only) | in the usual Repeated mode, old data is pushed off the screen beyond this length |
| Rough guide to the streaming speed to the PC in Record mode | up to ~10 MS/s in total to the PC's RAM, up to about ~5 MS/s in total to a file on disk (official specification. Depends on the PC's performance) | 1 MS/s is well below both limits, so it records for 10 seconds without a break |
| Number of periods in the recorded waveform | 1 kHz × 10 s = 10,000 periods | a length that does not fit on one screen (Fig. 3 shows 5 periods) can still be followed later by scrolling through the whole waveform |

The real limits of Record mode (the sample rate and the length that can be recorded) depend on the PC's
processing power and the speed of its disk. The ~10 MS/s and ~5 MS/s here are rough guides, and
a slow PC may record steadily only at lower speeds.

## Verification with LTspice (not applicable)

Checked by arithmetic on the recording length. 1 MS/s × 10 s = 10 million points, 10 million / 65,536 = 153 times, 65,536 / 1 MS/s = 65.5 ms, 1 kHz × 10 s = 10,000 periods. These agree with the values in the text.

## Sources

Original work. The rough guide to the transfer speed of Record mode is from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Horizontal System section).
