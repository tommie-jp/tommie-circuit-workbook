---
book: analog-discovery
chapter: 2
id: 2-1
title: Trigger basics — edge, level and holdoff
tier: 50
source: 自作 (公式は Digilent Using the Oscilloscope ガイド)
board: BB
ja: 9b496be2d76f39e02a045551b51d3be4afb8ac1e
---

# 2-1 Trigger basics — edge, level and holdoff

The oscilloscope can hold a waveform still on the screen thanks to the **trigger**. Using a square wave,
check three settings: edge, level and holdoff.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/01-trigger-basics.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Making a square wave and measuring it
parts:
  W1: square 1,1 1,3 1.65
  R1: resistor 3,1 3,3 1k
  M1: voltmeter 5,1 5,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 5,3
```

</details>

W1 is a square wave with an amplitude of 1.65 V and an offset of 1.65 V (it swings between 0 V and 3.3 V).
R1 (1 kΩ (kilohm)) is the load. CH1 reads it.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/01-trigger-basics.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Measuring a square wave on the breadboard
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
| Wavegen (W1) | Square, 2 kHz, amplitude 1.65 V, offset 1.65 V (0–3.3 V) |
| Scope (CH1) | DC, Range about 0–3.3 V |
| Trigger (Edge) | Source CH1, Rising, Level 1.65 V |
| Trigger (Level) | Source CH1, Above/Below 1.65 V (stops on a level, not an edge) |
| Trigger (Holdoff) | About 0.45 ms (a little shorter than the 0.5 ms period) |

Triggering on the rising edge (Rising) makes the wave rise at t = 0 (the center of the screen).
With the falling edge (Falling), the same wave shifts by half a period (250 µs (microseconds)) and falls at the center.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/01-trigger-basics-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Rising at 1.65 V, it rises at the center
time: 100us/div
trigger: ch1 rising 1.65V
ch1: {wave: square 2kHz 1.65V offset 1.65V, range: 500mV/div, position: -3div}
measure: [vpp, freq]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/01-trigger-basics-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Changed to Falling, it falls at the center
time: 100us/div
trigger: ch1 falling 1.65V
ch1: {wave: square 2kHz 1.65V offset 1.65V, range: 500mV/div, position: -3div}
measure: [vpp, freq]
```

</details>

## Values to check

| Setting | What you see | What it shows |
| --- | --- | --- |
| Edge, Rising, Level 1.65 V | the waveform stops on the rising edge | the most basic trigger |
| Change Edge to Falling | the stopping point moves by half a period, to the falling edge | the edge direction changes the moment that is caught |
| Level trigger | reacts at the moment the signal crosses the threshold (looks almost the same as Edge, but it can also be set not to retrigger while the signal stays across) | the difference between level and edge |
| Holdoff set a little shorter than the period | the display is steady and does not jitter | on a signal with a run of similar-looking edges, it thins out unwanted early triggers |
| Holdoff set to 0 | (no change with this square wave. A noisy signal jitters) | the effect of holdoff shows more the dirtier the signal is (how a noisy wave looks is in 2-7) |

## Verification with LTspice (not applicable)

This exercise is about trigger settings, and the circuit is only a square wave and a resistor. It was checked by arithmetic. The period at 2 kHz is 500 µs, half a period is 250 µs (triggering on the falling edge shifts by half a period). A holdoff of 0.45 ms is a little shorter than the 0.5 ms period. These agree with the values in the text.

## Sources

Original work. The instrument names and operations follow Digilent's
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope).
