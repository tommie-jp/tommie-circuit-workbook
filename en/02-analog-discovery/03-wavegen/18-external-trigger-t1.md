---
book: analog-discovery
chapter: 3
id: 3-18
title: Synchronizing with the external trigger (T1)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: —
ja: 04bc4eba92bbbbc5d8e67e8eba3e00bebc541bb0
---

# 3-18 Synchronizing with the external trigger (T1)

Besides the instruments, the AD3 header has two pins, **T1 and T2** (external trigger inputs and outputs). In the AD3 trigger system,
the trigger of any instrument, and signals coming in on T1 and T2, can start any instrument (specification).
Here T1 is an **input**: a "start now" pulse from an outside machine starts the Wavegen, and the same T1 also captures the Scope.
Instead of an outside machine, the AD3's own Patterns puts out a 100 Hz pulse on DIO0 into T1.
This is practice for feeding a stimulus in step with a signal from the device under test.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/18-external-trigger-t1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 DIO0 signal into T1, T1 starts W1
parts:
  V2: square 1,1 1,3 l=$\mathrm{DIO0}$
  M2: voltmeter 3,1 3,3 l=$\mathrm{CH2}$
  T1: port 5,1 in
  V1: sine 1,4 1,6 l=$\mathrm{W1}$
  M1: voltmeter 3,4 3,6 l=$\mathrm{CH1}$
  G1: ground 1,6
  G2: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,4 -- 3,4
  - 1,3 -- 3,3
  - 1,6 -- 3,6
```

</details>

- V2 (DIO0) is the Patterns Clock at 100 Hz (0 V / 3.3 V). It goes to T1 and CH2 (2+). With an outside machine, replace this with that machine's signal output
- The T1 input is 3.3 V LVCMOS, the same as the DIO, and tolerates up to 5 V (specification). A 5 V logic signal can go in as it is; a higher voltage must be divided first
- W1 is connected directly to CH1 (1+). GND, 1− and 2− are common

No wiring diagram. There are no parts: just join three AD3 wires (DIO0, T1, 2+) at one place and join W1 and 1+;
no board is used (if you insert them in the same column of the breadboard, it is the same as Fig. 2 of 3-3).

## Instrument settings

The names of items on the WaveForms screens may differ between versions (**rough guide**).

| Instrument | Setting |
| --- | --- |
| Patterns | DIO0: Clock, Frequency 100 Hz, Duty 50 % (rises every 10 ms) |
| Wavegen | W1: Sine 1 kHz, Amplitude 1 V. Select **External 1 (T1)** as the start condition (Trigger). Length per start (Run) 3 ms (3 periods), pause (Wait) 0, repeat (Repeat) infinite |
| Scope | CH1: Range 500 mV/div, CH2: Range 1 V/div. Time 1 ms/div, trigger source rising edge of **External 1 (T1)**, position −4 div |
| Device settings | Set T1 as an input (as an output it would clash) |

On every rising edge of T1, W1 puts out three periods of sine from 0 V, stops and waits for the next signal (Fig. 2). The Scope is captured by the same T1,
so the screen stops at the same place every time.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/18-external-trigger-t1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 2 W1 (CH1) runs 3 periods on each T1 (CH2) rise
time: 1ms/div
trigger: ch2 rising 1.65V at -4div
ch1: {wave: = 1V * sin(2 * pi * 1kHz * t) * step(t) * step(3ms - t), range: 500mV/div, position: 1.5div}
ch2: {wave: square 100Hz 1.65V offset 1.65V, range: 1V/div, position: -4div}
cursors: [0, 3ms]
measure: [vmax, freq]
```

</details>

Fig. 2 is drawn with the trigger on the rising edge of CH2, but on real hardware the Scope triggers on T1 (the same line as CH2).

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Burst length (cursors) | 3.00 ms (3 periods of 1 kHz) | the Run length |
| Burst interval | 10.0 ms (CH2 at 100 Hz) | W1 lines up with the T1 signal. Change the Patterns frequency and the interval follows |
| From the T1 rising edge until W1 moves | a few µs or less (**not verified**) | the delay is not published. Read it with Time shrunk to 1 µs/div. The trigger resolution is 8–20 ns (specification, 10 ns by default) |
| When Patterns is stopped | W1 stays stopped | no signal, no output. With the Scope in Normal (not Auto) the screen stops too |
| When the Wavegen Trigger is set back to None | W1 keeps running on its own, and the wave on the Scope screen moves each time | it runs regardless of the signal, so the 10 ms period and the 3 ms + pause period drift apart |

What this shows:

- **An external trigger only aligns "when to start", not "how fast to run"**. The 1 kHz of W1 is set by the clock inside the AD3.
  To match W1's frequency to an outside machine's clock, T1 can carry a reference clock out or in (the specification says "Trigger 1 can be used to export or import a reference clock". Synchronizing two units is 0-8)
- With T1 as an **output**, triggers inside the AD3, such as the Wavegen start, can be sent out. Fed into the external trigger (EXT TRIG) of a bench oscilloscope,
  it stops another oscilloscope in step with the AD3 Wavegen
- If the signal line is long, edge ringing can make one signal count as two. Keep the T1 line short and join GND at the same place

## Verification with LTspice (not applicable)

Checked by time arithmetic (the circuit only joins AD3 pins). Three periods of 1 kHz are 3 × 1 ms = 3.00 ms, the period of the Patterns 100 Hz is 10.0 ms,
and the pause is 10 − 3 = 7 ms. The T1 high of 3.3 V exceeds the DIO high minimum of 2.0 V (specification), and the low of 0 V is below the maximum of 0.8 V. These agree with the table in the text.

## Sources

Original work. Instrument names and operation from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the trigger sections of Wavegen, Scope and Patterns). Trigger sources and resolution, and the electrical characteristics of T1 and T2, are from
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Trigger System and Digital Channels tables).
