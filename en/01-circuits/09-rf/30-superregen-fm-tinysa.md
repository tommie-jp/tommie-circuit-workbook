---
book: circuits
chapter: 9
id: 9-30
title: Seeing the Oscillation of the Super-Regenerative FM Radio with a tinySA — Quench Sidebands and Tuning Range
tier: 100
source: 自作
board: CB
era: 古
ja: 8199d6f210850be51526bbb8314b5cdad685416b
---

# 9-30 Seeing the Oscillation of the Super-Regenerative FM Radio with a tinySA — Quench Sidebands and Tuning Range

This exercise measures the super-regenerative FM radio built in 9-6 with a tinySA, as it is. It looks at the frequency of the receiver's own oscillation that leaks out,
and at the sidebands made by the quench. It also looks at the range over which the oscillation moves when VC1 is turned, and compares it with the estimate of how much the stray capacitance and the pins of the copper-clad board lower it.
It is placed in Introductory because the subject is the FM broadcast band (75–110 MHz) and it uses the same copper-clad board as 9-6.

This exercise has no schematic, wiring diagram, Analog Discovery 3 or oscilloscope figure (it uses the same board as 9-6 as it is and only adds a way of measuring. The figures are Fig. 1 and Fig. 2 of 9-6).

> [!WARNING]
> As in 9-6, stay within the limit of a **very-low-power radio station** (322 MHz or below, field strength of 500 µV/m or less at a distance of 3 m, Article 6 of the Enforcement Regulations for the Radio Act).
> **Keep the antenna short and the coupling weak (keep Cant small)**. Turn the power on only while checking.

## Estimate of how much the tuning range drops

The calculated 79–110 MHz of 9-6 drops because of the islands and pins of the copper-clad board. The estimate is as follows (a rough guide, not measured).

- **Stray capacitance of the islands**: The largest island is the tank node COL (5×13.5 mm). Its capacitance to the GND plane on the back is
  C = ε<sub>0</sub>ε<sub>r</sub>A/h (ε is epsilon, ε<sub>r</sub> = 4.4, h = 1.6 mm, A = 67.5 mm²), **about 1.6 pF** (around 2 pF including the edges).
  That is **4–8%** of the tank capacitance, and the tuning range drops by only about 4% at the 110 MHz end and about 2% at the 79 MHz end, which VC1 can follow.
  The other islands (about 0.4 pF for 4×4 mm) sit beside parts with large capacitance or are nodes that carry no high frequency, so they have almost no effect on the tuning
- **Inductance of the pins**: A pin of 0.5 mm diameter has **around 0.7 nH per 1 mm** (L ≈ 2l[ln(4l/d) − 0.75] nH, with l and d in cm. The same estimate as 9-27).
  The pins of C1 (4 mm between islands) and C2 (6 mm), which are in the loop of the tank, add **about 7 nH**, 7% of L1 (100 nH).
  With the wiring added, the tuning range drops by about another 3%, to roughly **74–102 MHz** (which includes the FM broadcast band, 76.1–95.0 MHz).
  Cutting the pins short and placing the islands closer together is where this way of building pays off

## Quench frequency

In the LTspice run of 9-6, a part with hFE = 300 quenched at about 68 kHz, and parts with hFE = 50 and 100 did not quench and oscillated continuously.
Whether it quenches depends on whether, as the oscillation grows, the swing is large enough to pull the DC potential of the base down through Cq. A part with a small hFE does not swing enough and stays in continuous oscillation
(the same direction as 9-6 saying "if the sensitivity is not enough, choose a part with a large hFE"). The quench frequency is set not only by Rq×Cq but also by the time it takes to charge the base and the time for the oscillation to grow, so
1/(Rq×Cq) is close to the lower limit of the rough guide. Read the sideband spacing in Fig. 1 (30.3 kHz) as what it looks like "when the quench works at that frequency", and on the real thing read f<sub>q</sub> from the sideband spacing on the tinySA and match it.

## Instrument settings

The **tinySA Ultra** (a palm-sized spectrum analyzer, 100 kHz–800 MHz in normal mode, SMA input) looks at
**the circuit's own oscillation**. A super-regenerative detector is always oscillating, even while receiving, and leaks a very small amount of radio waves
(the warning of 9-6). So while the receiver is playing, you can check **the frequency at which it oscillates** and the **sidebands** made by the quench
(as seen in 9-4, lines standing on both sides of the carrier).
**Why a tinySA.** 75–110 MHz is outside the bandwidth of the Analog Discovery (10 MHz or less), and what we want to see is
not the waveform but the spectrum (the position of the carrier and the spacing of the sidebands).

Attach **an antenna wire of several tens of centimeters** (20–30 cm) to the input (LOW) of the tinySA, or place the antenna supplied with the tinySA
near the antenna wire of the receiver (a few cm to 10 cm). Do not connect it directly to the circuit; **pick it up by radio**.
Do not lengthen the antenna wire or bring it too close to the receiver (as in the warning above, the very-low-power limit is
322 MHz or below and 500 µV/m or less at a distance of 3 m). **Turn the power on only while checking**, and turn it off when done.
Keep the input at +0 dBm or less (the absolute maximum of the tinySA Ultra is +6 dBm, DC up to ±5 V). The power picked up here is in the −50 dBm range, far below the limit.

| Item | Setting | Reason |
| --- | --- | --- |
| Center / span | 85 MHz / 500 kHz | The oscillation at 85 MHz (VC1 moves it between 74 and 102 MHz) sits in the middle, with the sidebands on both sides. For a wide view, 70–110 MHz |
| Points | 450 | 1 point = about 1.1 kHz. The sideband spacing of 30.3 kHz is 27 points |
| RBW | 3 kHz | 1/10 of the sideband spacing. At 3 kHz neighboring lines separate. The floor is about −112 dBm |
| Reference level (REF) | −40 dBm | The carrier (−55 dBm) is 1.5 divisions below the top |
| Vertical scale | 10 dB/div | Default |
| Attenuation (ATT) | Auto | The input is −55 dBm, smaller than the limit |
| Markers | 1 = peak (oscillation), 2 = lower sideband, 3 = upper sideband | In the order of the text |

The procedure: first set VC1 near the middle, turn on the power, and set the span to 70–110 MHz to find the peak of the oscillation (with RBW 100 kHz,
set MAX HOLD and turn VC1 from end to end to see the range the peak moved over). Once you find the peak, center on it and
narrow to a span of 500 kHz and RBW 3 kHz to see the sidebands. Peaks from nearby FM broadcast stations may appear on the same screen.
The peak of the oscillation moves when VC1 is turned and the peaks of the stations do not, so you can tell them apart.

## Instrument screen

The carrier, and sidebands lined up every quench frequency f<sub>q</sub> = 30.3 kHz. The values in the figure are **rough guides**, with the following assumptions.
On the real thing they move by **about ±20 dB** with the strength of the coupling, the direction of the antenna and the distance.

- Carrier −55 dBm (85 MHz, a rough guide with the antenna supplied with the tinySA placed 10 cm from the receiver)
- The 1st sideband is 12 dB below the carrier, the 2nd 20 dB below and the 3rd 26 dB below (assumption. On the real thing it changes with the quench waveform.
  Further out they become a wide skirt and the floor looks raised). Left and right are taken as the same height

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/spectrum/30-superregen-fm-tinysa-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 1 Carrier and quench sidebands (every 30.3kHz)
device: tinysa-ultra
unit: dBm
center: 85MHz
span: 500kHz
points: 450
rbw: 3kHz
ref: -40dBm
signal:
  - sine 85MHz -55dBm
  - sine 84.9697MHz -67dBm
  - sine 85.0303MHz -67dBm
  - sine 84.9394MHz -75dBm
  - sine 85.0606MHz -75dBm
  - sine 84.9091MHz -81dBm
  - sine 85.0909MHz -81dBm
markers: [peak, 84.9697MHz, 85.0303MHz]
```

</details>

- Marker 1 is the oscillation (carrier). 2 and 3 are the 1st sidebands on either side of it, and their spacing is f<sub>q</sub> = 1/(Rq×Cq),
  **30.3 kHz** (calculated value). Changing Rq or Cq moves this spacing
- When the sideband spacing does not match f<sub>q</sub>, either the quench is not working (it has become ordinary continuous oscillation)
  or the values of Cq and Rq are suspect

The range over which the oscillation moves when VC1 is turned from end to end is as follows. With the tinySA on MAX HOLD, while VC1 is turned,
the track of the peak stays as the line of maximum values. On the real thing the line grows as far as you turn,
but the figure shows it after 74–102 MHz has been turned through, drawn as the line of the held trace and a lightly filled band under it.
At RBW 100 kHz the sidebands are included in the carrier, so the peak comes out about 0.6 dB higher (−54.4 dBm).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/spectrum/30-superregen-fm-tinysa-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 2 Oscillation range while turning VC1 (MAX HOLD)
device: tinysa-ultra
unit: dBm
sweep: 70M-110M 450
rbw: 100kHz
ref: -40dBm
hold: sine 74MHz..102MHz -54.4dBm
markers: [74M, 102M]
```

</details>

- Markers 1 and 2 are the two ends of the band (74 MHz and 102 MHz), both values of the held trace.
  74 MHz is with VC1 at maximum (24.5 pF) and 102 MHz at minimum (4.5 pF), the values of the copper-clad board estimate above
  (74–102 MHz, lowered by the stray capacitance and the inductance of the pins). Not measured.
  The Japanese FM broadcast band (76.1–95.0 MHz) falls within it

## Values to check

Calculated values. The tinySA heights are rough guides (not calculated values but the assumed values above).

| What to check | Expected value |
| --- | --- |
| Marker 1 of the oscillation on the tinySA (span 500 kHz, RBW 3 kHz) | 85 MHz, about −55 dBm (rough guide. ±20 dB, assuming 10 cm and an antenna gain of 0 dBi) |
| Markers 2 and 3 on the tinySA (sidebands) | ±30.3 kHz from 85 MHz (calculated f<sub>q</sub>), about −67 dBm (12 dB below the carrier, assumption) |
| Turn VC1 from end to end on the tinySA (span 70–110 MHz, MAX HOLD) | The track of the peak (the line of maximum values) becomes a band of about 74–102 MHz. The markers in the figure are about −54.4 dBm at both ends (calculated value. Not measured) |

## Sources

Original work. The technical standard for very-low-power radio stations in the Radio Act is from Article 6 of the Enforcement Regulations for the Radio Act, Ministry of Internal Affairs and Communications.
The range, input limit and floor of the tinySA Ultra are from the [specification on the tinySA wiki](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification).
