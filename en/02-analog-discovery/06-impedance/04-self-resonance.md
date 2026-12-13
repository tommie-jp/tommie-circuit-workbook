---
book: analog-discovery
chapter: 6
id: 6-4
title: Self-resonance (SRF) — where a 100 µH inductor becomes a capacitance
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 955f7607baf9121448f9498fbc4f5dd612b8ecba
---

# 6-4 Self-resonance (SRF) — where a 100 µH inductor becomes a capacitance

The turns of an inductor have a small **parasitic capacitance Cp** between them. As the frequency rises, at one point
(the **self-resonant frequency, SRF**) L and Cp resonate, and above it the inductor
**behaves as a capacitance**. This exercise sweeps a small 100 µH (microhenry) inductor from 100 kHz to 10 MHz and
watches it cross the SRF.

The subject is crossing the SRF (about 7 MHz), so the sweep goes past 3 MHz up to 10 MHz.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/circuit/04-self-resonance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reference resistor and a 100 µH inductor (swept)
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  Rref: resistor 3,3 6,3 10k
  Ldut: inductor 9,3 12,3 100u l=$\mathrm{L_{DUT}}$
  Cp: capacitor 9,6 12,6 5p
  G1: ground 14,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 6,3
  - 6,3 -- 9,3
  - 9,3 -- 9,6
  - AD.2+ -| 9,3
  - AD.2- -| 12,3
  - 12,3 -- 12,6
  - 12,3 -- 14,3
  - AD.GND -| 14,3
```

</details>

- **Cp (5 pF)**, drawn in parallel with L<sub>DUT</sub>, is not a mounted part but the parasitic capacitance between
  the turns of the inductor. The real circuit has no such label, but it is drawn to calculate the SRF
- SRF = 1 / (2π√(L·Cp)) (π is pi) ≈ **7.12 MHz** (Cp is an assumed value. It can also be worked back from a measured SRF)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/breadboard/04-self-resonance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery
board: half
parts:
  Rref: resistor c5 c10 10k
  Ldut: inductor/axial d10 d14 100uH
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, 1+, 1-, 2+, 2-, GND]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [h10]
  - AD.1- -- a10 green
  - AD.2+ -- b10 white [h10]
  - AD.2- -- b14 gray
  - a14 -- -t14 black
  - AD.GND -- -t17 black
```

</details>

The wiring follows the same idea as 6-1 to 6-3. The parasitic capacitance does not appear on the breadboard (it is
inside the inductor), so it is not in the wiring diagram.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, **swept from 100 kHz to 10 MHz**, Amplitude 1 V |
| Scope | CH1 = across Rref, CH2 = across L<sub>DUT</sub> |
| Measure | Amplitude of CH1 and CH2, Phase of CH2 relative to CH1 (recorded at each frequency) |

Rref (10 kΩ (kilohms)) is **matched to the region near resonance**. At low frequencies the Z of L<sub>DUT</sub> is
much smaller than Rref, so the CH2 reading becomes small and the error grows. The aim of this exercise, however, is
**to find the frequency where the phase reverses** rather than an exact \|Z\|, so this does little harm.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/scope/04-self-resonance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 7.5 MHz (above SRF) CH2 lags CH1 about 90°
time: 20ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 7.5MHz 0.228V, range: 100mV/div}
ch2: {wave: sine 7.5MHz 0.972V phase -89.7deg, range: 500mV/div}
cursors: [33.3ns, 66.5ns]
measure: [vpp]
```

</details>

Fig. 3 shows one point, 7.5 MHz, as time waveforms on the oscilloscope (calculated values). CH1 (across Rref) is
proportional to the current, and CH2 is the voltage of L<sub>DUT</sub>.
In a capacitor the voltage lags the current by 90°, so CH2 lags CH1 by a quarter period (33 ns). At 7.0 MHz, below
the SRF, CH2 leads by about 89°.
The scales differ, CH1 at 100 mV/div and CH2 at 500 mV/div. The Vpp of CH2 is 1.94 V and that of CH1 is 0.46 V.

## Values to check

Calculated values (assuming L = 100 µH, Cp = 5 pF, winding resistance Rs = 3 Ω).

| Frequency | \|Z\| | Phase | What it shows |
| --- | --- | --- | --- |
| 100 kHz | 63 Ω | +87.3° | Almost an ideal L (XL = ωL, ω is omega) |
| 3 MHz | 2.3 kΩ | +89.9° | Approaching resonance, \|Z\| rises sharply |
| 7.0 MHz (just below the SRF) | 134 kΩ | +88.8° | Still an inductor (phase +) |
| 7.5 MHz (just above the SRF) | 43 kΩ | **−89.7°** | **It has turned into a capacitor** (phase −) |

**The frequency where the sign of the phase changes from + to − is the SRF.** The sign reverses on either side of
the SRF calculated here (7.12 MHz). The real winding resistance and the spread of the measurement make the
peak of \|Z\| less sharp than the calculated value.
Also, 7–10 MHz is close to the bandwidth wall of the AD itself seen in 5-8 (about 9 MHz without the BNC adapter),
where the amplitude and phase readings start to drift, so read the values near the SRF as a rough guide.

Plotting the recorded \|Z\| and phase against frequency gives this shape.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/06-impedance/graph/04-self-resonance.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 |Z| peaks at 7.12 MHz, phase flips +90° to −90°
x: Frequency Hz log 100k..10M
y:
  - Impedance Ω log
  - Phase deg -100..100
lines:
  "|Z| Ω": sqrt(3^2+(2*pi*x*100u)^2)/sqrt((1-(2*pi*x)^2*100u*5p)^2+(2*pi*x*3*5p)^2)
  Phase deg: deg(atan2(2*pi*x*100u, 3)) - deg(atan2(2*pi*x*3*5p, 1-(2*pi*x)^2*100u*5p))
notes:
  - mark 100k
  - mark 3M
  - mark 7.5M
  - level 0deg
```

</details>

What it shows:

- Up to about 1 MHz, \|Z\| rises almost in proportion to frequency and the phase is flat near +90° (an inductor)
- Past 7.12 MHz the phase jumps to −90° and \|Z\| starts to fall (a capacitor)
- The top of the peak is high in Q and narrow, so a sweep of about 101 points often misses the top

## Verification with LTspice

`sim/04-self-resonance.cir` runs an AC analysis of Fig. 1 (Rref 10 kΩ, 100 µH with a winding resistance of 3 Ω in series, and Cp 5 pF in parallel). Rs and Cp are the assumptions in the text, **not measurements**. |Z| = Rref × |V(CH2) / (V(CH1))|.

<details><summary>Results table</summary>

| Frequency | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| 100 kHz | 63 Ω, +87.3° | 62.9 Ω, +87.3° | agrees |
| 3 MHz | 2.3 kΩ, +89.9° | 2.29 kΩ, +89.9° | agrees |
| 7.0 MHz | 134 kΩ, +88.8° | 134 kΩ, +88.8° | agrees |
| 7.5 MHz | 43 kΩ, −89.7° | 42.8 kΩ, −89.7° | agrees |
| CH1 and CH2 at 7.5 MHz | 0.228 V, 0.972 V | 0.228 V, 0.972 V | agrees |
| SRF | 7.12 MHz | 1 / (2π√(100 µH × 5 pF)) = 7.118 MHz (peak of \|Z\| 6.5 MΩ) | agrees |

</details>

## Sources

Original work. The instrument names and operation are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section).
