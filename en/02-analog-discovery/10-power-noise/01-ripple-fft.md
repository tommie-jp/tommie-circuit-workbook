---
book: analog-discovery
chapter: 10
id: 10-1
title: Ripple by FFT
tier: 50
source: 自作 (計器の操作は Digilent の Using the Spectrum Analyzer)
board: BB
ja: 209bcaa961163cb3abb0d7ec99bd53f3fe82e763
---

# 10-1 Ripple by FFT

**Do not connect anything directly to the mains.** A 9 V AC adapter (a low-voltage AC output isolated
by a transformer) is rectified by a diode bridge, and a smoothing capacitor and a load resistor are
connected. The ripple of this DC supply is viewed with the AD's **Spectrum** (FFT). The AD only measures;
it supplies no power to this circuit.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/circuit/01-ripple-fft.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Bridge rectifier and smoothing
parts:
  V1: sine 4,2 4,6 12.7
  D1: diode 4,2 6,4 1N4007
  D2: diode 4,6 6,4 1N4007
  D3: diode 2,4 4,2 1N4007
  D4: diode 2,4 4,6 1N4007
  Csmooth: capacitor 8,4 8,9 470u
  Rload: resistor 10,4 10,9 1k
  AD:
    type: device
    at: 14,6.5
    label: Analog Discovery
    pins: [1+, 1-, GND]
wires:
  - 6,4 -- 8,4
  - 8,4 -- 10,4
  - 10,4 -- 11.5,4
  - 2,4 -- 2,9
  - 2,9 -- 8,9
  - 8,9 -- 10,9
  - 10,9 -- 12.5,9
  - AD.1+ -| 11.5,4
  - AD.1- -| 12.5,9
  - AD.GND -| 12.5,9
```

</details>

- V1 is the secondary of the AC adapter (9 V<sub>rms</sub> ≈ 12.7 V amplitude; the mains frequency is taken
  as 60 Hz here. In 50 Hz regions, read accordingly)
- **The supply is a 9 V AC adapter, not 5 V**. This exercise looks at the ripple of rectification and smoothing, so
  an AC supply is needed (the book's default 5 V is DC and cannot replace it)
- D1–D4 form the bridge. For either polarity of the AC, the current flows out of DC+ (`6,4`) into the load and
  returns to DC− (`2,4`)
- Csmooth (470 µF (microfarads)) and Rload (1 kΩ (kilohms)) are the smoothing and the load. The AD only looks across Rload

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/breadboard/01-ripple-fft.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  ADP:
    type: device
    at: top
    label: AC adapter 9V
    pins: ["~1", "~2"]
  D1: diode/do41 c6(A) c10(K)
  D2: diode/do41 d14(A) d10(K)
  D3: diode/do41 b3(A) b6(K)
  D4: diode/do41 b17(A) b14(K)
  Rload: resistor i10 i6 1k
  Csmooth: capacitor/electrolytic g10(+) g14(-) 470uF v=25V
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, 1+, 1-]
wires:
  - ADP.~1 -- a6 orange
  - ADP.~2 -- a14 yellow
  - a3 -- -t3 black
  - a17 -- -t17 black
  - e10 -- f10 red
  - j14 -- -b14 black
  - j6 -- -b6 black
  - -t16 -- -b16 black
  - a10 -- +t10 red
  - AD.GND -- -t19 black
  - AD.1+ -- +t22 red
  - AD.1- -- -t23 black
```

</details>

- Where D1 and D2 point (column 10) is DC+; the starting ends of D3 and D4 (columns 3 and 17) are taken
  down to the top − rail as DC−. Plug each of the four diodes in with **the unstriped anode side** facing as in the figure
- DC+ also goes to the top + rail through `a10 -- +t10`, and 1+ of the AD reads it on that rail.
  1− and GND go to the top − rail
- Rload and Csmooth are carried across the gap (`e10 -- f10`) to the lower block, and their − sides go down to the bottom − rail
  (the top and bottom − rails are joined in column 16)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Spectrum | Range 0–1 kHz, Hann window, 8 averages, CH1 = across Rload (a direct connection is fine; the FFT shows only the AC components) |

The screen is drawn treating the ripple as "a 200 mVpp, 120 Hz sawtooth wave" (the 11 V DC would be
a line at 0 Hz, so it is left out. The number of averages cannot be drawn). The nth harmonic of a sawtooth is 1/n of the fundamental.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/spectrum/01-ripple-fft.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Ripple lines at 120 Hz and multiples (model)
device: ad3
sweep: 0-1kHz
window: hann
samples: 8192
unit: dBm
ref: -7dBm
signal: sawtooth 120Hz 200mVpp
markers: [120Hz, 240Hz, 360Hz]
```

</details>

Viewing the time waveform in Scope as well shows the shape of the ripple. But it is a 0.2 V swing on about 11 V of DC,
so it cannot be magnified on the AD3's own pins (the 2×15 header). The built-in inputs are DC-coupled only, and the Offset that cancels DC
can move only ±2.5 V on the fine scales of 0.5 V/div or below. To view the time waveform, attach the **BNC adapter** to the AD3 and
set the CH1 jumper to AC (AC coupling; it cuts components below about 1.6 Hz). Touch the core of a BNC cable (one with clips at the end) to
the top + rail and its outer shell to the top − rail. The FFT separates DC into the 0 Hz line, so Spectrum can stay on the header (DC-coupled).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/scope/01-ripple-fft.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 AC part of Rload, 0.2 V sawtooth ripple at 120 Hz
time: 5ms/div
trigger: ch1 rising 0V
ch1: {wave: sine 60Hz 12.7V | abs | offset -1.4V | clip 0V | peak 470ms | offset -11.2V, range: 50mV/div}
measure: [vpp, freq]
```

</details>

Fig. 4 is the screen with the roughly 11 V DC of the rectified voltage removed by the AC coupling of the BNC adapter (calculated). At each peak the capacitor charges, and until the next peak it discharges into the load and
the voltage falls. This drop is the ripple: the same phenomenon as the 120 Hz line of the FFT, seen in time.

## Values to check

Calculated. Secondary 9 V<sub>rms</sub>, the forward voltage of the bridge assumed for two stages (1.4 V),
Csmooth = 470 µF, Rload = 1 kΩ, ripple frequency = twice the mains frequency (full-wave rectification).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Peak voltage after rectification | 9√2 − 1.4 ≈ 11.3 V | the drop of two diodes |
| Average load current | about 11.3 mA (11.3 V / 1 kΩ) | the current that charges and discharges Csmooth |
| Ripple voltage (peak-to-peak) ≈ I / (f<sub>ripple</sub>·C) | about 200 mV | f<sub>ripple</sub> = 120 Hz (60 Hz regions) |
| FFT peak frequency | **120 Hz** and its harmonics (240 Hz, 360 Hz, ...) | in full-wave rectification the fundamental is twice the mains frequency |

**In 50 Hz regions the fundamental of the ripple is 100 Hz.** Making Csmooth larger
(for example 1000 µF) reduces the ripple in inverse proportion, to about 1/2.

## Verification with LTspice

In LTspice (the 1N4007 uses the same generic model as the 1N4001; V1 is 12.7 V<sub>p</sub> at 60 Hz), the peak after rectification is 11.1 V, the average 11.0 V,
the load current 11.0 mA and the ripple 165 mVpp, smaller than the 11.3 V, 11.3 mA and about 200 mV of the table.
The peak is 0.2 V lower because, while the charging current is large, the drop of the diodes is 1.6 V, more than 1.4 V (two stages).
The ripple is smaller because the table's formula takes the discharge as a whole period (8.3 ms), while in reality charging starts before the peak and the discharge time is shorter.
The table's roughly 200 mV is an estimate on the high side, and the 200 mVpp of Fig. 3 and Fig. 4 is a model matched to that estimate (the deck is `sim/01-ripple-fft.cir`).

## Sources

Original work. The instrument names and operations are from Digilent's
[Using the Spectrum Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-spectrum-analyzer).
