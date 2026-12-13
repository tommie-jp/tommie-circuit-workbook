---
book: analog-discovery
chapter: 5
id: 5-12
title: External oscillator mode (without Wavegen)
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 11a8a5abfa93511eace7fb9eab7fc5e5060b85c7
---

# 5-12 External oscillator mode (without Wavegen)

Besides the usual "Wavegen C1", the **Source** setting of Network has **External**.
With External, Network does not sweep the frequency itself; it **searches the range from Start to Stop for the strongest component**
and measures the gain and phase at that frequency. Check that Network can measure without putting out a signal,
using W1 as "a stand-in for an external oscillator".

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/12-external-oscillator-mode.svg)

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

The same through as in 5-5 and 5-8 (W1 directly to both CH1 and CH2). Here
W1 **stands for "an external signal source"** and is not controlled from Network (the frequency is set directly on the Wavegen side,
not by the Network sweep).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/12-external-oscillator-mode.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (W1 straight to 1+ and 2+)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 2+, 1-, 2-]
wires:
  - AD.W1 -- a5 yellow [h30]
  - AD.1+ -- b5 orange [h10]
  - AD.2+ -- c5 blue [h-10]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
  - AD.2- -- -t10 black
```

</details>

Plug W1, 1+ and 2+ into the same column 5; GND, 1− and 2− all go to the top − rail. There are no parts and no power supply.
With Source: External as well, W1 is set to 2.5 kHz on the Wavegen screen, not by Network.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, **fixed at 2.5 kHz**, Amplitude 1 V (not touched from Network) |
| Network | **Source: External**. Change Start and Stop as in the table below |

It is a through, so the 2.5 kHz component that Network finds has the same waveform on CH1 and CH2 (Fig. 3).
The period is 1 / 2.5 kHz = 400 µs, both are 2.00 Vpp, and the phase difference is 0°.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/12-external-oscillator-mode.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Through at 2.5 kHz, CH1 equals CH2 (0 dB, 0°)
time: 100us/div
trigger: ch1 rising 0V
ch1: {wave: sine 2.5kHz 1V, range: 500mV/div}
ch2: {wave: ch1, range: 500mV/div}
cursors: [0, 400us]
measure: [vpp, freq, phase]
```

</details>

## Values to check

Less a calculated value than a check of "is it inside the window". It is a through, so there is no attenuation by a DUT;
as long as the frequency is caught, the result should be gain 0 dB and phase 0°.

| Start to Stop | Is the 2.5 kHz of W1 in the range? | Result you see |
| --- | --- | --- |
| 1 kHz to 4 kHz | Yes | gain ≈ 0 dB, phase ≈ 0° (2.5 kHz detected) |
| 1 kHz to 1.5 kHz | **No** | no peak is found; the result is unstable and cannot be read |
| 2 kHz to 3 kHz (narrower range) | Yes | the same result as with 1 kHz to 4 kHz, but **with a finer resolution** |

What it shows:

- **With External, Network does not make the frequency; instead it searches between Start and Stop for the frequency
  that is actually there.** In the "Wavegen C1" mode of 5-1 to 5-11 Network
  sets the frequency itself, so this failure to "find" cannot happen in principle; it is a limitation
  peculiar to External
- **The narrower the search range, the more precisely the frequency is read.** When you measure a signal whose frequency you
  roughly know, narrow Start and Stop down to near it
- **Where to use it**: when you want to read the response of a self-oscillating circuit (a circuit whose frequency you
  cannot set, like the CR oscillator of 5-10) at the frequency it is actually running at, without disturbing it.
  There is no need to force Wavegen to make the same frequency and inject it

## Verification with LTspice (not applicable)

This exercise is about a Network function (External), and it is a through (wiring only), so there is no circuit to calculate. The period is 1 / 2.5 kHz = 400 µs, 2.00 Vpp, gain 0 dB, phase 0°.

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section; that External can be chosen as Source and that it detects the strongest
component between Start and Stop are as described in the manual).
