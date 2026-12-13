---
book: analog-discovery
chapter: 2
id: 2-7
title: Seeing noise and jitter with Persistence
tier: 50
source: 自作
board: BB
ja: 231492f818f992adac3bb6eb42b9df1b76c477e7
---

# 2-7 Seeing noise and jitter with Persistence

**Persistence** is a mode that overlays the waveforms of many triggers without erasing them.
**Jitter (the spread in time from one trigger to the next)** and **noise (the spread in amplitude)**, which a single
trace does not show, appear as the "thickness" of the line.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/07-persistence.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Making and measuring a square wave (as in 2-1)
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

The same circuit as 2-1: square wave → load resistor → CH1.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/07-persistence.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Measuring a square wave on the breadboard (as in 2-1)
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
| Wavegen (W1) | Square, 2 kHz, amplitude 1.65 V, offset 1.65 V |
| Scope (CH1) | DC, Edge trigger, Rising, Level 1.65 V |
| Display | **Persistence On**, time set to Infinite or a few seconds |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/07-persistence.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 One square wave, Persistence off (2 kHz, 0–3.3 V)
time: 100us/div
trigger: ch1 rising 1.65V
ch1: {wave: square 2kHz 1.65V offset 1.65V, range: 1V/div, position: -2div}
measure: [vpp, freq]
```

</details>

Fig. 3 is the normal display with Persistence off: a square wave with a 500 µs (microsecond) period shows cleanly as one trace.
With Persistence on, the jitter and noise at the edges pile up as a smeared band. The smear cannot be drawn
with an ideal waveform, so this figure is the reference "before the smear".

## Values to check

| Where to look | What you should see | What it shows |
| --- | --- | --- |
| Normal display (Persistence Off) | one clean square wave | only one capture of the waveform is visible |
| Persistence On, wait a while | the rising and falling edges **smear slightly into a band** | the edge position shifts by a few ns to a few tens of ns at each trigger (jitter). The sample period (10 ns at 100 MS/s) is a rough guide to the width of the smear |
| Flat parts (the 0 V and 3.3 V stretches) | stay thin lines (little smear) | the flat parts do not thicken if the amplitude noise is small. Only the edges smearing is evidence that jitter is the main cause |
| Clear Persistence (Reset) | back to one thin line | confirms that persistence is an accumulated display |

If the smear is wide enough to worry about, go back to the loopback of 0-3 first and sort out whether it is
the jitter of the AD3 itself or caused by the outside circuit (unlikely in this exercise, which has only a square wave and
a resistor).

## Verification with LTspice (not applicable)

This exercise is about how the persistence display looks, and jitter and noise do not appear in SPICE with ideal elements. The sample period is 10 ns at 100 MS/s, and the period at 2 kHz is 500 µs. These are the only quantities to calculate.

## Sources

Original work.

See also: [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope), [Jitter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ジッタ), [Oscilloscope (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/オシロスコープ)
