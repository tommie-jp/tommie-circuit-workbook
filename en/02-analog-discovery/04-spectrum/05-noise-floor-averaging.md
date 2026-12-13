---
book: analog-discovery
chapter: 4
id: 4-5
title: Noise Floor and Averaging
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: e03f2999b82b05bf3735cddf2bad95cd12bbb6e5
---

# 4-5 Noise Floor and Averaging

With the Average of Scope (repeating the capture many times and overlaying the results), W1 and Scope are
synchronized to the same clock, so **the periodic signal components stay as they are and only the random
noise gets smaller**. Check how the noise floor in the FFT goes down as you increase the number of averages.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/05-noise-floor-averaging.svg)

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

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/05-noise-floor-averaging.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3 (W1 straight to 1+)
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

W1 and 1+ just go into column 5 and are joined inside the column. GND and 1− go together on the top − rail. There are no parts.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, 1000 Hz, Amplitude 1 V |
| Scope | **Average: N times** (change N as in the table below). Synchronize Trigger to Wavegen so every capture starts at the same phase |
| Spectrum | Source: Channel 1. **Start 0 Hz, Stop 20 kHz**. Window: Rectangular (the window with the narrowest ENBW makes the noise floor easiest to compare, 4-3). Unit: dBm |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/05-noise-floor-averaging.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 1 kHz sine in time (noise not drawn)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

Fig. 3 is the same signal seen as a time waveform on Scope. Random noise cannot be drawn in an ideal waveform, so it is left out. As you increase Average, the noise riding on this waveform decreases.

## Values to check

Calculated values. The height of the fundamental (1000 Hz, +10.00 dBm) stays constant whatever the number of averages.
When you **line up N captures in the time domain and average them**, the noise amplitude becomes 1/√N, so
the noise floor drops by **10 log₁₀(N) dB** in power (dB).

| Number of averages N | Drop of the noise floor (relative to N=1) | Capture time (relative to N=1) |
| --- | --- | --- |
| 1 (no averaging) | 0 dB | 1 time |
| 4 | −6.02 dB | 4 times |
| 16 | −12.04 dB | 16 times |
| 64 | −18.06 dB | 64 times |
| 256 | −24.08 dB | 256 times |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/graph/05-noise-floor-averaging.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Each 4× in N lowers the noise floor by 6 dB
x: Number of averages N log 1..1000
y: Drop of the noise floor dB -30..0
lines:
  Drop dB: -10*log10(x)
notes:
  - mark 4
  - mark 16
  - mark 64
  - mark 256
```

</details>

What it shows:

- **Averaging does not change the height of the fundamental.** It is a periodic signal that comes out with the same phase
  and the same amplitude every time, so it overlays as it is (adding gives N times, and averaging gives the original)
- **The noise is random each time, so averaging makes it 1/√N in amplitude and 1/N in power.**
  The rule of thumb is that each time N goes up four times, the noise floor drops by 6 dB
- The more you increase N, the longer the capture takes (N times). The practical compromise is
  **raise N only when hunting for a small signal; N = 1–4 is enough normally**
- If Trigger is not synchronized to Wavegen, the signal phase shifts from capture to capture and
  averaging reduces the signal itself as well (the premise of "Values to check" breaks). Do not forget the synchronization

## Verification with LTspice (not applicable)

Checked by averaging arithmetic. The noise power is 1 / N, so at N = 4, 16, 64 and 256 it drops by 10 log N = 6.02, 12.04, 18.06 and 24.08 dB. This agrees with the table in the text.

## Sources

Original work. The names and operation of the instruments are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Scope and Spectrum sections).
