---
book: analog-discovery
chapter: 3
id: 3-6
title: A single pulse with burst and trigger
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 81b5e4faef73d7bda123e4c8245717fc17595e1a
---

# 3-6 A single pulse with burst and trigger

With Repeat (the repeat count) set to 1, Wavegen **puts out exactly one cycle of the waveform each time you press Run,
then returns to the Idle voltage**. This is burst operation,
a special case of the continuous waveform (3-1). Here one cycle of Square goes out as a single pulse,
Scope **Single** (1-6) catches it, and an LED serves as evidence of the current.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/06-burst-pulse.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Lighting an LED with a burst output
parts:
  V1: square 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  R1: resistor 5,1 7,1 100
  D1: led 7,1 9,1
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 9,3
  - 9,1 -- 9,3
```

</details>

- V1 (W1) is Square, and Idle is the Offset value. With Repeat 1, only one pair, high (High) → low (Low),
  comes out and it returns to Idle — the low part is at the same voltage as Idle, so all you see is **a pulse of
  one high**
- R1 (100 Ω) and D1 (LED) are the series load on W1. CH1 reads the W1 output itself (across R1+D1)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/breadboard/06-burst-pulse.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3
board: half
parts:
  R1: resistor c5 c10 100
  D1: led d10(A) d12(K) red i=10mA vf=2.0V
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 1-]
wires:
  - AD.GND -- -t2 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.1- -- -t8 black
  - a12 -- -t12 black
```

</details>

Build R1 (100 Ω) and the LED in series across columns 5 to 12. CH1 (`1+`) takes another hole in column 5,
the same column as W1.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Square, Frequency **2 kHz**, Amplitude 1.5 V, Offset 1.5 V, **Repeat: 1** (one cycle each time you press Run) |
| Scope | CH1: DC coupling, Range 500 mV/div, Offset (position) −1.5 V to put 0 V one division above the bottom (0–3 V fills 6 divisions), Time/div 100 µs/div. Trigger: level 1.5 V, rising, **Single** (arm Single before pressing Run in Wavegen) |

Offset 1.5 V ± Amplitude 1.5 V, so Idle (Low) is **0 V** and the high (High) is
**3.0 V**. It stays High for half a cycle of 2 kHz.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/06-burst-pulse.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 One Run lifts 0 V to 3.0 V for 250 µs
time: 100us/div
trigger: ch1 rising 1.5V at -3div
ch1: {wave: = 3V * step(t) * step(250us - t), range: 500mV/div, position: -3div}
cursors: [0, 250us]
measure: [vmax, vmin]
```

</details>

## Values to check

Calculated values.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| High level of CH1 | 3.00 V (= Offset + Amplitude) | Offset and Amplitude read the same way as in 3-1 |
| Idle (Low) level of CH1 | 0.00 V (= Offset − Amplitude) | the idle voltage with Repeat 1 |
| Pulse width (time at High) | 250 µs (= 1 / (2 × 2 kHz), the first half of one cycle) | how Repeat 1 makes "one cycle only" |
| Peak current of the LED (D1) | 10.0 mA (= (3.0 V − V<sub>F</sub> 2.0 V) ÷ 100 Ω) | 1/3 of the 30 mA the AD3 can deliver without distortion (3-5). No problem as a Wavegen load |

What it shows:

- **Single trigger (1-6) together with Repeat 1 reliably catches the one event you want.**
  With the Auto trigger the screen keeps updating without waiting for a trigger while there is no pulse,
  so a one-off pulse scrolls past and disappears
- A pulse as short as 250 µs is too fast to follow by eye when it happens once (the LED only flashes
  for an instant). **You look at the LED as evidence that current flowed**; this is not an experiment
  in checking brightness or blinking by eye
- Set Repeat back to a large number (or continuous) and you get the ordinary continuous Square seen in 3-1.
  To repeat single pulses with gaps between them, combine Wavegen Wait (the pause time) with
  Repeat, set Scope to the **Normal** trigger and make the **holdoff** (2-1) longer than the
  pulse width for a stable display

## Verification with LTspice (not applicable)

Checked by arithmetic. High = 1.5 + 1.5 = 3.0 V, Idle = 0 V, and the pulse width is 1 / (2 × 2 kHz) = 250 µs. Assuming the LED V<sub>F</sub> = 2.0 V, the current is (3.0 − 2.0) / 100 Ω = 10.0 mA. These agree with the values in the text.

## Sources

Original work. Instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen section).
