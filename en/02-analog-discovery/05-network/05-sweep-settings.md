---
book: analog-discovery
chapter: 5
id: 5-5
title: Sweep settings — start, stop, steps, amplitude, average
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: f29a2376d952ac8d90028175ea8d9818c82e6d29
---

# 5-5 Sweep settings — start, stop, steps, amplitude, average

Check how the Network sweep parameters (Start, Stop, Steps, Type, Amplitude, Average) affect the
measurement with a **through (reference) measurement** that has no DUT in it. With W1 connected directly to
both CH1 and CH2, the result should ideally be **0 dB and 0° at every frequency**, and any departure from that
shows the effect of the sweep settings.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/05-sweep-settings.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Through (reference) connection
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  M2: voltmeter 5,1 5,3 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 5,3
```

</details>

Connect W1 directly to both CH1 and CH2 (the same idea as the through reference used in 5-8; the wiring is Fig. 2).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/05-sweep-settings.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (W1 to both 1+ and 2+)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 2+, 1-, 2-]
wires:
  - AD.W1 -- a5 yellow [h23, v106]
  - AD.1+ -- b5 orange [h3, v126]
  - AD.2+ -- c5 blue [h3, v146]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
  - AD.2- -- -t12 black
```

</details>

Plug W1, 1+ and 2+ into the same column 5. GND, 1− and 2− all go to the top − rail. There are no parts.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: compare different Amplitude values (table below) |
| Network | Change Start, Stop, Steps, Type (Linear/Log) and Average as in the table below |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/05-sweep-settings.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Through, CH2 lies on CH1 (100 kHz, 0 dB, 0°)
time: 2us/div
trigger: ch1 rising 0V
ch1: {wave: sine 100kHz 1V, range: 500mV/div}
ch2: {wave: sine 100kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

Fig. 3 shows the single 100 kHz point of the through measurement as a time waveform on the oscilloscope (calculated). The two traces lie on top of each other and look like one: that is 0 dB and 0°.
An error from the sweep settings shows up as a departure from this overlap.

## Values to check

Calculated values. **Steps and Type**: with Start 100 Hz, Stop 1 MHz, Steps 201,

| Sweep type | How the frequency grows per step |
| --- | --- |
| Linear | a fixed interval Δf (Δ is delta) = (1 MHz − 100 Hz) / 200 ≈ **4999.5 Hz** per step |
| Log | a fixed ratio ×(1 MHz / 100 Hz)^(1/200) ≈ **×1.0471** (about 4.7% per step) |

Fig. 4 plots the frequency of each of the 201 points against the step number.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/05-sweep-settings.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Linear is 5.1 kHz at step 1, Log ×10 per 50
x: Step number step 0..200
y: Frequency Hz log 100..1M
lines:
  Linear Hz: 100+4999.5*x
  Log Hz: 100*pow(10,0.02*x)
notes:
  - mark 1
  - mark 50
  - mark 100
```

</details>

What it shows (Fig. 4):

- The Linear points are at 5.1 kHz from the first step on; there is not a single point between 100 Hz and 5 kHz
- The Log points are evenly spaced on the vertical log axis: ×10 every 50 steps (100 Hz → 1 kHz → 10 kHz …)

What it shows:

- **Linear steps far too coarsely at low frequencies.** Near 100 Hz the next point is 5 kHz away
  ("50 times" further), so the shape of the low-frequency curve can hardly be seen. **For a range of many decades,
  as in a Bode plot, choose Log**; that is the rule (5-1 to 5-4 all use Log)
- **More Steps give a finer resolution but a longer sweep.** A low-frequency point in particular
  takes longer to measure because its period is longer, so the lower the Start, the longer the whole sweep
- **More Average reduces the scatter of each point's reading** (the same
  10 log₁₀(N) dB idea as in 4-5 applies to the reading at one frequency point of Network).
  But the sweep takes Steps × Average times longer, so first look at the overall shape with Average 1,
  then raise Average only at the frequencies you care about
- **A larger Amplitude improves the SNR but raises the risk of damaging the DUT or driving it
  nonlinear.** For a measurement through an op amp or a transistor (Chapter 9), choose
  a small amplitude (tens of mV) that does not saturate the output

## Verification with LTspice (not applicable)

Checked by arithmetic on the sweep settings of the through measurement (no DUT). Linear steps by (1 MHz − 100 Hz) / 200 = 4999.5 Hz; Log by (10<sup>4</sup>)<sup>1/200</sup> = 10<sup>0.02</sup> = ×1.0471 (about 4.7 %). ×10 every 50 steps. This agrees with the values in the text.

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section).
