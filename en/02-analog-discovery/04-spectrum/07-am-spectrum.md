---
book: analog-discovery
chapter: 4
id: 4-7
title: Spectrum of an AM Wave — Carrier and Sidebands
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 76cce6a37d34297476570e20b191ae154360b221
---

# 4-7 Spectrum of an AM Wave — Carrier and Sidebands

The AM wave seen in 3-3 as an envelope on the time axis is now viewed with Spectrum.
DSB (double-sideband) AM becomes one carrier and **two sidebands** on either side of it,
separated by the modulation frequency. Check that the sideband height calculated in 3-3 (−12.0 dB) appears
as it is in the FFT.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/07-am-spectrum.svg)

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

W1 puts out the same AM wave as 3-3, and CH1 reads it.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/07-am-spectrum.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (W1 straight to 1+, as in 0-3)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 1-]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 and 1+ go into the same column 5, and GND and 1− go together on the top − rail. There are no parts and no power supply is used.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | Carrier: Sine **100 kHz**, Amplitude 1 V. AM: Modulation Sine **1 kHz**, Depth **50%** (the same as 3-3) |
| Spectrum | Source: Channel 1. **Start 90 kHz, Stop 110 kHz**. Sample rate 250 kHz, 32768 FFT points. Window: **Flat-top** (to read the amplitude correctly, 4-1 and 4-3). Unit: dBm |

The screen looks like this. One sideband stands on each side of the carrier, 1 kHz away.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/07-am-spectrum.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 One sideband each at ±1 kHz, 12 dB below the carrier
device: ad3
sweep: 90kHz-110kHz
samples: 32768
window: flattop
unit: dBm
ref: 13dBm
signal:
  - sine 100kHz 1V
  - sine 99kHz 0.25V
  - sine 101kHz 0.25V
markers: [100kHz, 99kHz, 101kHz]
```

</details>

Seen on the time axis, the same AM wave is Fig. 4. The crest is A<sub>c</sub>(1 + m) = 1.5 V and the trough is A<sub>c</sub>(1 − m) = 0.5 V
(the envelope seen in 3-3). The sideband height of −12.04 dB in Fig. 3 is set by the swing between this crest and trough (m = 0.5).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/07-am-spectrum.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 AM (depth 50 %), envelope between 1.5 V and 0.5 V
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: = 1V * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 100kHz * t), range: 500mV/div}
measure: [vmax]
```

</details>

## Values to check

Calculated values. Expanding v(t) = A<sub>c</sub>[1 + m cos(2π (π is pi) f<sub>m</sub>t)] cos(2π f<sub>c</sub>t) gives
the carrier A<sub>c</sub> and the sidebands A<sub>c</sub>m/2 (f<sub>c</sub> ± f<sub>m</sub>)
(A<sub>c</sub> = 1 V, m = 0.5, f<sub>c</sub> = 100 kHz, f<sub>m</sub> = 1 kHz).

| Peak | Frequency | Amplitude (0-peak) | dBm | Difference from the carrier |
| --- | --- | --- | --- | --- |
| carrier | 100 kHz | 1.000 V | +10.00 dBm | 0 dB (reference) |
| lower sideband | 99 kHz | 0.250 V | −2.04 dBm | −12.04 dB |
| upper sideband | 101 kHz | 0.250 V | −2.04 dBm | −12.04 dB |

What it shows:

- **The sideband height is m/2 = 0.25 times the carrier (−12.04 dB), which matches exactly the value found from the
  time axis in 3-3.** The time axis (envelope) and the frequency axis (sidebands) are
  just two ways of looking at the same modulation
- The sidebands are exactly f<sub>m</sub> (1 kHz) away from the carrier. **Changing Depth does not move
  the positions of the sidebands (99 kHz and 101 kHz); only their height changes** — f<sub>m</sub> sets the position,
  and m sets the height
- Without Flat-top as the Window, one of the three peaks may fall off the center of a bin and
  read low (4-3). The more you want to read the three at the right ratio at the same time, the more you need
  Flat-top

## Verification with LTspice (not applicable)

Checked by AM sideband arithmetic. Carrier 1 V (RMS value 0.707 V → +10.00 dBm), sidebands A<sub>c</sub> m / 2 = 0.25 V (RMS value 0.177 V, 0.625 mW in 50 Ω (ohms) = −2.04 dBm), difference from the carrier 20 log 0.25 = −12.04 dB. This agrees with the values in the text.

## Sources

Original work. The names and operation of the instruments are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen and Spectrum sections). The expansion of AM is the standard derivation found in communications engineering textbooks.
