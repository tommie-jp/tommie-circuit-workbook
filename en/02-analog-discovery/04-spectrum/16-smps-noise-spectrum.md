---
book: analog-discovery
chapter: 4
id: 4-16
title: Noise Spectrum of a Switching Power Supply
tier: 200
source: 自作 (回路は回路の教科書 5-6 と同じモジュール。発振周波数は TI の LM2596 のデータシート)
board: BB
ja: b11859b1304423e514670c3378d9d4350bf263c4
---

# 4-16 Noise Spectrum of a Switching Power Supply

The output of a switching power supply (the buck module of 5-6 of the circuits book) carries a **ripple** at the switching frequency and **spikes** at the moments of switching.
On Scope it is "a small jagged edge on 5 V", but on Spectrum it becomes **a row of lines (a comb) at the switching frequency and its integer multiples**.
The harmonics of the ripple (close to a triangle wave) fall quickly as 1/n², while the harmonics of the narrow spikes hardly fall and go on into the MHz range.
This "comb that does not fall" is what the noise of a switching power supply really is when it gets into nearby radios and measurements.

The IC of the module (Akizuki MBC2596-01) is the LM2596, whose datasheet oscillator frequency is 150 kHz (127–173 kHz at 25 °C).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/16-smps-noise-spectrum.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Buck module (LM2596) output DC-blocked into CH1
parts:
  V1: vsource vin gnd 12
  G1: ground gnd
  M1:
    type: device
    model: MBC2596-01
    at: 7,3
    label: Buck DC-DC
    pins: [IN+, IN-, OUT+, OUT-]
  Rload: resistor 7,5 7,7 100
  G2: ground 7,7
  Cb: capacitor 9,5 11,5 1u
  M2: voltmeter 11,5 11,7 l=$\mathrm{CH1}$
  G3: ground 11,7
  G4: ground 4,7
points:
  vin: 2,2
  gnd: 2,4
wires:
  - vin -- 4.5,2 |- M1.IN+
  - gnd -- 3.5,4 |- M1.IN-
  - M1.OUT+ -| 5,5
  - 5,5 -- 7,5
  - 7,5 -- 9,5
  - M1.OUT- -| 4,7
style:
  pitch: 1.2
```

</details>

- A 12 V AC adapter goes to IN+ and IN− of M1. Set the output of M1 to 5 V with its trimmer beforehand (the same as 5-6). Rload, 100 Ω (ohms), draws 50 mA (0.25 W, so a 1/2 W resistor)
- Cb (1 µF; µ is micro) blocks the 5 V DC and feeds CH1. The high-pass corner with the 1 MΩ input of CH1 is 1 / (2π (π is pi) × 1 µF × 1 MΩ) = 0.16 Hz,
  so the 150 kHz noise passes as it is. Because the DC is blocked, Scope can stay on the fine scale (the ±2.5 V side)
- The Supplies of the AD3 cannot put out 12 V, so the power supply is an AC adapter. The AD3 is used for Scope only

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/16-smps-noise-spectrum.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Load and DC-blocking capacitor on the 5 V output
board: half
parts:
  ADP:
    type: device
    at: top
    label: 12 V AC adapter (DC out)
    pins: [GND, 12V]
  M1:
    type: device
    model: MBC2596-01
    at: top
    label: Buck DC-DC module (set to 5 V)
    pins: [IN+, OUT+, OUT-, IN-]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1+, 1-]
  Rload: resistor/half c10 c14 100
  Cb: capacitor d18 g18 1u
wires:
  - ADP.12V -- M1.IN+ red
  - ADP.GND -- -t1 black
  - M1.IN- -- -t26 black
  - M1.OUT+ -- +t3 red [v36, h-272]
  - M1.OUT- -- -t4 black [v50, h-325]
  - +t10 -- a10 red
  - a14 -- -t14 black
  - +t18 -- a18 red
  - -t2 -- -b2 black
  - SC.1+ -- j18 orange
  - SC.1- -- -b20 black
```

</details>

The LED is removed from Fig. 2 of 5-6, and Cb goes from column 18 of the top + rail (the 5 V output) across the gap to column 18 of the bottom half. 1+ of CH1 (orange) is at the bottom column 18, and 1− on the bottom − rail.
The 12 V connects directly to M1 and does not go onto the breadboard rails (the + rail carries only 5 V).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Scope | CH1: DC (Cb blocks the DC), 5 mV/div. Time 2 µs/div. Trigger: rising edge of CH1 at 0 V |
| Spectrum | Source: Channel 1. Start 0 Hz, Stop 2 MHz, 8192 FFT points (bin width 625 Hz), Window: Flat-top. Unit: dBm |

Right after power-on Cb charges to 5 V, so CH1 sees 5 V for a moment (it withstands up to ±25 V, so it is not damaged). Read after a few seconds, once it has settled around 0 V.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/16-smps-noise-spectrum.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Assumed ripple, 150 kHz Vpp 20 mV (no spikes)
time: 2us/div
trigger: ch1 rising 0V
ch1: {wave: triangle 150kHz 10mV, range: 5mV/div}
cursors: [0, 6.667us]
measure: [vpp, freq]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/16-smps-noise-spectrum.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 Comb, spike lines stay near −48 dBm into MHz
device: ad3
sweep: 0-2MHz
samples: 8192
window: flattop
unit: dBm
ref: -20dBm
signal:
  - triangle 150kHz 10mV
  - pulse 150kHz 15mV offset 14.4mV duty 2%
markers: [150kHz, 300kHz, 450kHz, 1.5MHz]
```

</details>

The sizes of the ripple and spikes in Figs. 3 and 4 are **assumptions** (ripple: triangle wave Vpp 20 mV; spikes: height 30 mV, width 2% of the period = 133 ns, mean 0),
and the real ones change with the module, the load and the wiring. The frequency pattern (integer multiples of 150 kHz) is not an assumption: the IC sets it.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| M1 | buck DC-DC module (LM2596, Akizuki MBC2596-01) | output set to 5 V |
| Rload | resistor (load, 1/2 W type) | 100 Ω (Ω is ohm) |
| Cb | film or ceramic capacitor (blocks DC, rated 16 V or more) | 1 µF (105) |
| — | power supply | 12 V AC adapter — a buck converter needs an input higher than its output (the same as 5-6) |

## Values to check

Calculated values (from the assumed waveforms). The nth order of a triangle wave (amplitude A) is 8A ÷ (π²n²), odd orders only, and the nth order of a pulse (height H, duty cycle D) is
2HD × |sin(πnD) ÷ (πnD)|, nearly constant while nD is small.

| Line | Frequency | Ripple only | Ripple + spikes (Fig. 4) |
| --- | --- | --- | --- |
| 1st order | 150 kHz | 8.11 mV (−31.82 dBm) | −31.73 dBm |
| 2nd order | 300 kHz | 0 (a triangle wave has no even orders) | −48.44 dBm (spikes only) |
| 3rd order | 450 kHz | 0.90 mV (−50.91 dBm) | −46.51 dBm |
| 10th order | 1.5 MHz | 0 | −49.00 dBm (spikes only) |
| height of the spike lines | 150 kHz to 2 MHz | — | 1.20 to 1.12 mV (−48.4 to −49.0 dBm) |
| where the comb falls to half (−6 dB) | — | — | from x = 1.90 where sin(x)/x = 0.5, 1.90 ÷ (π × 133 ns) ≈ 4.5 MHz |

What it shows:

- **The line spacing is the switching frequency.** Depending on the individual M1 and the temperature it stands somewhere in 127–173 kHz, and changing the load hardly changes the spacing (a fixed-frequency IC)
- **The ripple falls quickly; the spikes do not.** The 3rd order of the ripple is 19 dB below the 1st (1/9), but the spike comb stays only 17 dB below the 1st even at 2 MHz.
  The narrower the spikes (the faster the switching), the higher in frequency the comb continues. Some lines of the comb also fall into medium-wave radio (0.53–1.6 MHz)
- Adding an LC filter (a ferrite bead and a capacitor) to the output lowers the comb from its high side. The output of the linear 7805 (5-3) does not show these lines
- In the Scope time waveform the spike height is hard to read (it changes with the bandwidth and the probe's GND lead). Comparing the line heights on Spectrum lets you compare before and after a fix in numbers

## Verification with LTspice

The inside of the buck module (the switch of the LM2596) was not modeled in SPICE. `sim/16-smps-dc-block.cir` solves with .ac only the high-pass formed by the DC-blocking Cb and the CH1 input (1 MΩ ∥ 24 pF).
The comb heights were calculated by arithmetic from the Fourier series of the assumed waveforms and compared with the readings of `check`.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice or arithmetic | Verdict |
| --- | --- | --- | --- |
| corner of Cb and 1 MΩ | 0.16 Hz | 0.159 Hz (LTspice) | Agrees |
| passage of 150 kHz | nearly 1 time | 0.99998 times (LTspice) | Agrees |
| 1st order of the triangle wave | 8.11 mV (−31.82 dBm) | 8 × 10 mV ÷ π² = 8.106 mV | Agrees |
| 3rd order of the triangle wave | 0.90 mV (−50.91 dBm) | 8.106 ÷ 9 = 0.901 mV | Agrees |
| 1st order of the spikes | 1.20 mV | 2 × 30 mV × 0.02 × 0.9993 = 1.199 mV | Agrees |

</details>

## Sources

Original work. The module and the wiring are the same as 5-6 of the circuits book. The oscillator frequency is the Oscillator frequency in TI's [LM2596 datasheet (SNVS124G)](https://www.ti.com/lit/ds/symlink/lm2596.pdf).

Reference: [DC-DC converter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/DC-DCコンバータ), [Buck converter (Wikipedia)](https://en.wikipedia.org/wiki/Buck_converter)
