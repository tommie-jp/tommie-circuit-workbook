---
book: analog-discovery
chapter: 3
id: 3-3
title: AM / FM modulation
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: b0c8d8ca5a2e709957bcf4186ad67f80c51facf4
---

# 3-3 AM / FM modulation

W1 of Wavegen makes more than simple waveforms: on its own it also makes **AM (amplitude modulation)** and **FM (frequency modulation)**.
Put a low-frequency signal (Modulation) on the carrier (Carrier) and read the envelope (AM) or the change of period (FM)
on the Scope time axis. This is the basis for the experiments that look at the sidebands with the FFT
in Chapter 4 (4-7, 4-8).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/03-am-fm.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback (W1 straight to 1+)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

1+ reads the W1 output directly (wiring in Fig. 2).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/breadboard/03-am-fm.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (W1 straight to 1+)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.W1 -- a5 yellow [h10]
  - AD.1+ -- b5 orange [h-19]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 and 1+ just plug into column 5 and connect inside the column. GND and 1− share the top − rail. There are no parts.

## Instrument settings

| Instrument | Setting (AM) | Setting (FM) |
| --- | --- | --- |
| Wavegen | Carrier: Sine 100 kHz, Amplitude 1 V. AM: Modulation Sine 1 kHz, Depth 50% | Carrier: Sine 100 kHz, Amplitude 1 V. FM: Modulation Sine 1 kHz, Deviation 2 kHz |
| Scope | CH1: 200 µs/div, Range 500 mV/div (the envelope of two modulation cycles is visible) | CH1: 2 µs/div, Range 500 mV/div (read one carrier cycle with the cursors) |

For AM, widen to 200 µs/div so that one modulation cycle (1 ms) fits (Fig. 3).
For FM the periods differ by only 2 %, so narrow to 2 µs/div and read one cycle at the modulation peak (t = 0) with the cursors (Fig. 4).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/03-am-fm-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 AM envelope traces the modulation, 1.5 V to 0.5 V
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: = 1V * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 100kHz * t), range: 500mV/div}
measure: [vmax]
notes:
  - text 250us 1.5V: peak 1.5 V
  - text 750us -0.5V: trough 0.5 V
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/03-am-fm-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 At the FM peak one cycle is 9.804 µs (102 kHz)
time: 2us/div
trigger: ch1 rising 0V
ch1: {wave: = 1V * sin(2 * pi * 100kHz * t + 2 * sin(2 * pi * 1kHz * t)), range: 500mV/div}
cursors: [0, 9.804us]
measure: [vpp]
```

</details>

## Values to check

Calculated values. For AM, Depth (modulation depth) m = 0.5 and carrier amplitude A<sub>c</sub> = 1 V.

| Measure (AM) | Expected value | What it shows |
| --- | --- | --- |
| Envelope peak (largest amplitude) | A<sub>c</sub>(1+m) = 1.5 V | the carrier is largest at the peak of the modulating signal |
| Envelope trough (smallest amplitude) | A<sub>c</sub>(1−m) = 0.5 V | it is smallest at the trough of the modulating signal |
| Amplitude of one sideband (relative to the carrier) | m/2 = 0.25 times = −12.0 dB | the FFT in 4-7 shows lines at 99 kHz and 101 kHz at this height |

For FM the modulation index β (beta) = Δf / f<sub>m</sub> = 2 kHz / 1 kHz = 2 (Δ is delta). Check the instantaneous frequency by reading the
period with the cursors.

| Measure (FM) | Expected value | What it shows |
| --- | --- | --- |
| Period at the peak of the modulating signal | 1 / 102 kHz ≈ 9.804 µs | the instantaneous frequency is f<sub>c</sub> + Δf = 102 kHz |
| Period where the modulating signal is 0 | 1 / 100 kHz = 10.000 µs | the instantaneous frequency stays at f<sub>c</sub> |
| Period at the trough of the modulating signal | 1 / 98 kHz ≈ 10.204 µs | the instantaneous frequency is f<sub>c</sub> − Δf = 98 kHz |

In AM the **amplitude** traces the shape of the modulating signal; in FM the **period (instantaneous frequency)** traces it.
Read the period at the peak, the trough and the zero point with the Scope cursors, and the three points line up
as calculated.

## Verification with LTspice (not applicable)

Checked by arithmetic on the modulation. For AM, depth m = 0.5 gives a peak of 1 × (1 + 0.5) = 1.5 V, a trough of 0.5 V and sidebands of m / 2 = 0.25 times = −12.04 dB. For FM, β = 2 kHz / 1 kHz = 2, and the periods at the instantaneous frequencies 100 ± 2 kHz are 1 / 102 kHz = 9.804 µs and 1 / 98 kHz = 10.204 µs. These agree with the values in the text.

## Sources

Original work. Instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen section).
