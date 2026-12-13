---
book: analog-discovery
chapter: 0
id: 0-8
title: Synchronizing two units with the trigger I/O (T1 / T2)
tier: 200
source: 自作 (結線と役目は Digilent の Analog Discovery 3 の公式資料と Dual Mode の記事)
board: —
ja: e66aad9121606dae04c350df156452efbabdccfa
---

# 0-8 Synchronizing two units with the trigger I/O (T1 / T2)

The oscilloscope of the Analog Discovery 3 (AD3) has only 2 channels. To compare waveforms at three or more points at the same instant,
put two AD3 units side by side and link them with **the trigger I/O pins T1 and T2**. WaveForms can treat the two units as one 4-channel
oscilloscope (Dual Mode).

- **T1** passes the reference clock. Trigger 1 of the AD3 can accept an external reference clock of 10–50 MHz,
  and the second unit samples with the clock of the first (the External Clocking section of the Reference Manual)
- **T2** passes the trigger. The trigger of the first unit comes out on T2, and the second unit starts recording at the same instant

In this exercise W1 of the first unit's Wavegen goes into CH1 of both units at once, to see whether the same wave lines up at the same time.
The difference from leaving T1 and T2 unconnected is also checked.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/circuit/08-trigger-io-dual.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 T1, T2 and GND of two units linked, W1 into both CH1
parts:
  A:
    type: device
    at: 2,3
    label: AD3 A
    turn: mirror
    pins: [W1, 1+, T1, T2, 1-, GND]
  B:
    type: device
    at: 9,3.25
    label: AD3 B
    pins: [1+, T1, T2, 1-, GND]
  G1: ground 6,4.25
wires:
  - A.W1 -- 4,2.5 -- 4,2.75
  - A.1+ -- 4,2.75
  - 4,2.75 -- B.1+
  - A.T1 -- B.T1
  - A.T2 -- B.T2
  - A.1- -- 5,3.5
  - 5,3.5 -- B.1-
  - 5,3.5 -- 5,3.75
  - A.GND -- 5,3.75
  - 5,3.75 -- 6,3.75
  - 6,3.75 -- B.GND
  - 6,3.75 -- 6,4.25
```

</details>

- A is the first unit and B the second. W1 of A (a 1 kHz sine wave) goes into both 1+ of the first unit and 1+ of the second
- Link T1 to T1 and T2 to T2. **Always link GND as well** (to reduce crosstalk. Twist T1 with a GND wire and keep the wires short)
- Connect both 1− to GND (the differential input of 0-1)

No wiring diagram is given. No board is used: the supplied wires are joined with the 6-pin header supplied with the AD3
(plug W1 and the two 1+ into adjacent pins of one header, and solder the pins together with short wires beforehand). Fig. 1 serves directly as the connection list.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Device Manager | Plug both units in by USB, choose the first unit with **Select + Dual**, and choose the same model as the second |
| Wavegen (W1 of the first unit) | Sine, 1 kHz, amplitude 1 V |
| Scope | Show CH1 of the first unit and CH1 of the second (in Dual Mode the inputs of the second unit are listed next to those of the first). DC, Range about ±2 V. Trigger on CH1 of the first unit, rising, 0 V |

The names of the Dual Mode operations are from Digilent's article (Sources). The names on the screen may change between WaveForms versions (rough guide).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/scope/08-trigger-io-dual.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 T1/T2 linked, the two CH1 overlap, phase 0°
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 1kHz 1V, range: 500mV/div, position: 0.5div}
measure: [vpp, freq, phase]
```

</details>

ch2 in Fig. 2 is CH1 of the second unit. So that the traces do not hide each other, only its reference position is raised by 0.5 division (the scale is the same 500 mV/div).

## Values to check

| Check | With T1 and T2 linked (Dual Mode) | Without the link (two units in separate windows) |
| --- | --- | --- |
| Phase difference between the two waves | 0° (Fig. 2; Phase in Measurements) | undefined. The two units trigger separately, so time 0 is a different instant for each |
| Frequency of the two | both 1.000 kHz (sampled with the same clock) | the readings may differ by the difference between the oscillators of the first and second units |
| Press Run on the first unit | the second unit also starts recording at the same time | the second unit starts with its own Run |

The time resolution of the trigger is 10 ns (with the default system frequency of 100 MHz; Trigger System in the Specifications).
Against one period of 1 kHz (1 ms) that is 1 ms ÷ 10 ns = 1 part in 100,000, or as an angle 360° × 10 ns × 1 kHz = 0.0036°.
At 1 kHz the two waves should appear on top of each other.

Raising the frequency makes the remaining offset visible. Digilent's article says that because of the delay of the clock along the T1 wire,
a small phase difference can remain between the two units even when synchronized, and recommends zooming in on the trigger point to correct the phase offset.
If the offset is read as a time Δt (Δ is delta), the phase difference is 360° × f × Δt. For example, if Δt is 5 ns, it is 1.8° at 1 MHz and 0.018° at 10 kHz
(5 ns is an example for the calculation, not a hardware value).

Connecting three or more AD3 units, and mixing an AD2 with an AD3, are not covered in this exercise (the article covers **two units of the same model**).

## Verification with LTspice (not applicable)

The circuit is only wiring (W1 split into two inputs), so it was checked by arithmetic. One period of 1 kHz is 1 ms, its ratio to the 10 ns trigger resolution is
1 ms / 10 ns = 100,000, and the angle is 360 × 10 ns × 1 kHz = 0.0036°. The Δt = 5 ns example gives 360 × 1 MHz × 5 ns = 1.8° and
360 × 10 kHz × 5 ns = 0.018°. These agree with the values in the text.

## Sources

Original work. That T1 passes the reference clock (10–50 MHz), and that the trigger pins accept outside signals and can output the trigger bus signal, are from
Digilent's
[Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
(the External Clocking and Trigger System sections). The 10 ns trigger resolution is from
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(Trigger System). Linking T1 to T1, T2 to T2 and GND, twisting T1, the Select + Dual operation and correcting the remaining phase difference are from
[Extending Channel Counts Using Dual Mode with Analog Discovery 3 (a Digilent article on DesignSpark)](https://www.rs-online.com/designspark/extending-channel-counts-using-dual-mode-with-analog-discovery-3).
