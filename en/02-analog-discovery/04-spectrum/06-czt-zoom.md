---
book: analog-discovery
chapter: 4
id: 4-6
title: Looking at a Narrow Band with CZT (Zoom)
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
device: AD3
ja: 14bfe6c13170eed55ba45d1f1f943bed73f34977
---

# 4-6 Looking at a Narrow Band with CZT (Zoom)

The Spectrum of the AD3 has **CZT (Chirp-Z Transform)**. In an ordinary FFT the
bin spacing = sample rate ÷ number of points applies uniformly over the whole band, but CZT
**computes with the same number of points laid out only over the narrow band you want to see**, so in that band the bin
spacing can be made much finer. However, whether two close lines can be seen separately (resolution) is set not by the bin
spacing but by **the length of the captured time**. Look at two close tones only 50 Hz apart and check that
making the bins finer with CZT does not split them into two.

The signal is 5 MHz, above 3 MHz, but no circuit is built: the signal generator is simply connected to Scope (an exercise on the CZT function of the instrument).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/06-czt-zoom.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 and W2 added through resistors, read on CH1
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  V2: sine 5,1 5,3 l=$\mathrm{W2}$
  R1: resistor 1,1 3,1 1k
  R2: resistor 5,1 3,1 1k
  M1: voltmeter 9,1 9,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 3,1 -- 3,2 -- 8,2 -- 8,1 -- 9,1
  - 1,3 -- 5,3 -- 9,3
```

</details>

W1 and W2 are added together through 1 kΩ (kilohm) each and read by CH1 (1 MΩ, draws almost no current).
The combined voltage is nearly (W1 + W2) ÷ 2, so the two lines that appear on CH1 are
**0.25 V** each, half of Wavegen (Figs. 3 and 4 are drawn with this value).

5 MHz is inside the input bandwidth of the AD3, but without the BNC adapter (2×15 header) the bandwidth is
9 MHz (−3 dB) and 2.9 MHz (−0.5 dB), so connected with wires the reading drops by somewhere between 0.5 and 3 dB
(the value at 5 MHz is not in the specifications and is **not verified**). With the BNC adapter,
−0.5 dB is at 15 MHz, so 5 MHz is nearly flat. Neither affects the point about seeing the two lines
separately.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/06-czt-zoom.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (W1 and W2 added via 1 kΩ each)
board: half
parts:
  R1: resistor c6 c10 1k
  R2: resistor d10 d14 1k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1-, 1+, W2]
wires:
  - AD.W1 -- a6 yellow
  - AD.W2 -- a14 green
  - AD.1+ -- a10 orange
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

One end each of R1 and R2 goes into column 10 to add them together, and CH1 (1+) is taken from that column. W1 connects to the end of R in column 6, and W2 to the end in column 14. The power supply (Supplies) is not used; only the outputs of W1 and W2 are used.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, **5.000000 MHz**, Amplitude 0.5 V. W2: Sine, **5.000050 MHz** (only 50 Hz different from W1), Amplitude 0.5 V |
| Spectrum (ordinary FFT) | Source: Channel 1. Start 0 Hz, Stop 10 MHz. 32768 FFT points. Sample rate 25 MHz (an example. The values you can choose on the real instrument may shift a little through the instrument's rounding) |
| Spectrum (CZT) | From the same capture, narrow only the display band to **Start 4.99 MHz, Stop 5.01 MHz** (CZT mode) |

Seen with the ordinary FFT, it looks like this. The figure is drawn with the sample rate set by Stop 10 MHz
(25.6 MHz), so the RBW is 781 Hz, but it is still true that the two lines 50 Hz apart melt into one peak.
The CZT screen is not drawn because the tool for this figure does not have CZT.
With CZT the bins only get finer, and the peak stays the single one of Fig. 4.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/06-czt-zoom-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Ordinary FFT, two lines 50 Hz apart make one peak
device: ad3
sweep: 0-10MHz
samples: 32768
window: flattop
unit: dBm
ref: 13dBm
signal:
  - sine 5MHz 0.25V
  - sine 5.00005MHz 0.25V
markers: [5MHz]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/06-czt-zoom-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 Narrowed to 4.99 to 5.01 MHz, same RBW, one peak
device: ad3
center: 5MHz
span: 20kHz
samples: 32768
window: flattop
unit: dBm
ref: 13dBm
signal:
  - sine 5MHz 0.25V
  - sine 5.00005MHz 0.25V
markers: [5MHz]
```

</details>

In the time waveform, the 50 Hz difference between 5 MHz and 5.00005 MHz cannot be seen. The beat period is 1 / 50 Hz = 20 ms,
ten thousand times the 2 µs (microsecond) window of Fig. 5. Inside the window the two lines overlap in phase and look like a single
5 MHz sine wave of 0.5 V (Vpp 1.00 V), the sum of two lines of amplitude 0.25 V (the figure draws the sum itself as it appears on CH1).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/06-czt-zoom.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 CH1, 5 MHz at Vpp 1.00 V, no 50 Hz beat in view
time: 200ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 5MHz 0.5V, range: 200mV/div}
cursors: [0, 200ns]
measure: [vpp, freq]
```

</details>

## Values to check

Calculated values. Bin spacing = sample rate ÷ number of points (ordinary FFT), = display bandwidth ÷ number of points (CZT).
A rough guide to the separable spacing is 1 ÷ capture time T multiplied by the ENBW of the window (about 3.8 bins for Flat-top, 4-3).

| Measure | Expected value (calculated value) | What it shows |
| --- | --- | --- |
| capture time T | 1.31 ms (= 32768 ÷ 25 MHz) | FFT and CZT use the same capture |
| bin spacing of the ordinary FFT | 763 Hz (= 25 MHz ÷ 32768 = 1/T) | much coarser than the 50 Hz spacing of the two lines |
| bin spacing of CZT (20 kHz band) | 0.610 Hz (= 20 kHz ÷ 32768) | can draw the peak shape with points 1250 times finer |
| rough guide to the separable spacing | about 2.9 kHz (= 3.8 ÷ T, Flat-top) | the same for FFT and CZT. The two lines 50 Hz apart make one peak |

The sample rate of 25 MHz is an example value chosen for the explanation; the real instrument rounds it to a value it can choose.
Even so, the conclusion "the separable spacing is set by 1/T, and CZT only makes the bins finer"
does not depend on the numbers chosen.

What it shows:

- **CZT zooms by computation alone on data already captured, without capturing again.**
  Narrowing Start and Stop on the ordinary FFT (Fig. 4) only crops the display and the bins stay coarse, but
  CZT lays points densely over the narrow band. It helps you read the frequency and height of the top of the peak finely
- **The only way to split the two lines is to lengthen the capture time.** To split 50 Hz with Flat-top
  needs T ≥ 3.8 ÷ 50 Hz ≈ 76 ms. With a buffer of 32768 points (65536 points when only one channel of
  Scope is used), the sample rate becomes 430 kHz (860 kHz with 65536 points) or lower, and
  the 5 MHz signal cannot be captured correctly in the first place
- The 50 Hz difference between the two frequencies is within the frequency resolution of Wavegen (much finer than 1 Hz),
  so this setting can be made. What decides whether a 50 Hz difference is visible is
  **the capture time on the viewing side**

## Verification with LTspice (not applicable)

Checked by arithmetic on the FFT steps. Capture time T = 32768 / 25 MHz = 1.31 ms, bin spacing = 1 / T = 763 Hz, CZT (20 kHz band) is 20 kHz / 32768 = 0.610 Hz (1250 times finer). The separable spacing of Flat-top is 3.8 / T = 2.9 kHz. Splitting 50 Hz needs 3.8 / 50 Hz = 76 ms, which with 32768 points means 32768 / 76 ms = 431 kHz or lower. Adding two 0.5 V generators through 1 kΩ each gives 0.25 V each (1/2 by the divider). This agrees with the values in the text.

## Sources

Original work. The names and operation of the instruments are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Spectrum section). The Spectrum Analyzer item of the AD3 specifications (Specifications) lists FFT and CZT as the algorithms for the power spectrum.
