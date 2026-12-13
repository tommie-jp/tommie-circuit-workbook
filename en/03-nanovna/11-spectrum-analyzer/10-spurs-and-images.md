---
book: nanovna
chapter: 11
id: 11-10
title: Spurs and images — is the peak you see real?
tier: 200
source: 自作
board: —
device: SA
ja: 103552e29a6a9e1c2bb291f2870a45f12a5456e5
---

# 11-10 Spurs and images — is the peak you see real?

The peaks on the screen of a spectrum analyzer are not only signals really present at the input. **Peaks made inside the spectrum analyzer** are mixed in.

- **Distortion**: when the input is strong, the mixer at the entrance distorts and makes peaks of harmonics and intermodulation
- **Spurs**: an internal oscillator (the clock of the microcontroller and so on) leaks and makes peaks that stand even with no input
- **Images**: a receiver that changes frequency with a mixer also receives, besides the intended frequency, "the opposite side across the intermediate frequency".
  They appear in bands where the low-pass at the entrance cannot remove them

In this exercise a strong 1 MHz sine wave is deliberately fed in at 0 dB attenuation to make distortion peaks, and you confirm that
**when the attenuation is raised by 10 dB, real peaks do not move, and only the peaks made inside drop**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/circuit/10-spurs-and-images.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 1 MHz through 220 Ω, -4.7 dBm into the tinySA
parts:
  X1:
    type: device
    at: 1,2
    label: Analog Discovery
    pins: [W1, GND]
    turn: mirror
  R1: resistor 5,2 7,2 220
  X2:
    type: device
    at: 9,2
    label: tinySA
    pins: [RF, GND]
  GA: ground 4,4
  GM: ground 8,4
wires:
  - X1.W1 -| 5,2
  - 7,2 -| X2.RF
  - X1.GND -| 4,4
  - X2.GND -| 8,4
```

</details>

- Set W1 to a 1 MHz sine wave with an amplitude of 1 V. What reaches the tinySA is 1 V × 50/(220 + 50) = 0.185 V<sub>p</sub>,
  **about −4.7 dBm** (calculated value). The current of W1 is about 3.7 mA
- The absolute maximum input of the tinySA Ultra is +6 dBm (0 dB attenuation), and the 1 dB compression point is −1 dBm (official specification).
  −4.7 dBm is below both, but much stronger than the specification's "for good measurements, below −25 dBm". **It is made strong on purpose
  to see distortion**. When finished, set the attenuation back to automatic
- At 0 dB attenuation the input of the tinySA is not exactly 50 Ω (it is 50 Ω at 10 dB or more, official specification).
  Even if the reading at 0 dB differs a little from that at 10 dB, that alone does not mean distortion. Judge by whether 3 MHz moves by 20 dB
- This exercise has no new wiring diagram. Just replace R1 (1 kΩ) with 220 Ω on the breadboard of Fig. 2 of 11-2

## Instrument settings

The instrument is the tinySA Ultra, and the signal is W1 of the AD3. The oscilloscope is not used (an exercise that looks at frequency).

| General name | Value | tinySA Ultra menu |
| --- | --- | --- |
| Start and stop | 0–4.49 MHz, 450 points (1 point = 10 kHz) | `FREQUENCY` → `START` / `STOP` |
| RBW | 10 kHz | `FREQUENCY` → `RBW` |
| Reference level | 0 dBm | `LEVEL` → `REF LEVEL` |
| Input attenuator | **0 dB → 10 dB → 20 dB (manual)** | `LEVEL` → `ATTENUATE` |

The reading is corrected for the attenuation. Raising the attenuation raises the noise floor by the same amount
(at RBW 10 kHz, about −106.8 / −96.8 / −86.8 dBm at 0 / 10 / 20 dB. 11-3).

## Instrument screen

**The screen you should see**, with the internal distortion estimated from the specified IIP3 (third-order input intercept point) of +15 dBm
(the model of "Values to check" below. The harmonics of W1 itself are not drawn).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/spectrum/10-spurs-and-images-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 2 Atten 0 dB — internal peak at 3 MHz (−53.5 dBm)
device: tinysa-ultra
unit: dBm
sweep: 0-4.49M 450
rbw: 10kHz
atten: 0dB
ref: 0dBm
signal:
  - sine 1MHz -4.74dBm
  - sine 3MHz -53.48dBm
markers: [1M, 3M]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/spectrum/10-spurs-and-images-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Atten 10 dB — 1 MHz stays, only 3 MHz drops 20 dB
device: tinysa-ultra
unit: dBm
sweep: 0-4.49M 450
rbw: 10kHz
atten: 10dB
ref: 0dBm
signal:
  - sine 1MHz -4.66dBm
  - sine 3MHz -73.48dBm
markers: [1M, 3M]
```

</details>

## Values to check

Calculated values (a model that treats the entrance as an amplifier with only third-order distortion. The real form of the distortion inside the tinySA is not published, so
this is a **rough guide** derived from IIP3).

| Attenuation | 1 MHz reading | 3 MHz reading | 3 MHz − 1 MHz | Floor |
| --- | --- | --- | --- | --- |
| 0 dB | −4.7 dBm | −53.5 dBm | −48.7 dBc | −106.8 dBm |
| 10 dB | −4.7 dBm | −73.5 dBm | −68.8 dBc | −96.8 dBm |
| 20 dB | −4.7 dBm | (−93.5 dBm, below the floor) | not visible | −86.8 dBm |

What it shows:

- **How to tell them apart**: when the attenuation is raised by 10 dB, **the reading of a real peak does not change**, while internal second-order distortion drops by 10 dB
  and third-order by 20 dB (third-order distortion is proportional to the cube of the input, so if the input is 1/10 (−10 dB) it is 1/1000 (−30 dB);
  take off the +10 dB correction of the reading and it is −20 dB). Raise the attenuation until the peaks stop dropping, and measure at that attenuation (the procedure of the official Harmonic measurement page. Also used in 11-6)
- **Too much attenuation raises the floor**. At 20 dB the 3 MHz distortion disappears, but small real peaks also sink into the floor.
  Choose the point where "the distortion has gone and the floor is still low enough"
- The same test works with an external attenuator. In that case the reading also drops by 10 dB, so
  either enter −10 in `EXT GAIN` to correct it, or take as the reference that real peaks also drop by 10 dB

### Peaks that stand with no input, peaks that move

| What to suspect | How to check |
| --- | --- |
| Spurs of the internal clock (the 48 MHz of the microcontroller and its multiples) | If a peak remains with the input terminated in 50 Ω, it is made inside. It stands out with the supplied antenna and narrow RBW (official caution. Reduced in newer firmware) |
| Images (Ultra mode, above 800 MHz) | Above 800 MHz the low-pass at the entrance is bypassed and mixing uses harmonics, so images and spurs appear. With `CONFIG` → `SPUR REMOVAL` on automatic (the default), it measures twice with the frequency shifted and removes the peaks that move. The removal does not work for short signals, wide signals (over 1 MHz) and swept signals |
| Strong outside radio waves (FM broadcasting, mobile phones) | What remains with the input terminated is radio waves that got in through the shielding. If it disappears when the antenna is removed, it is a real radio wave |
| Checking with a prefilter | Put in front a filter that passes only the band you want to see (the low-pass of 6-1, an antenna for the band). A peak outside the band that does not disappear is an image made inside |

- In Ultra mode, the local oscillator (LO) leaks out of the RF connector at up to about −10 dBm (official description).
  When connecting a circuit that handles weak signals (the entrance of a receiver and so on) directly, remember that this leak goes into the circuit

## Verification with LTspice

`sim/10-spurs-attenuator.cir` treated the entrance of the tinySA as an amplifier y = x − a<sub>3</sub>x³ (a<sub>3</sub> = 0.4217 from IIP3 = +15 dBm),
fed in the 1 MHz, 1 V of W1 through 220 Ω, and read `.four` for three attenuations, 0, 10 and 20 dB.
The readings are corrected for the attenuation. The model is an assumption (not measured).

<details><summary>Results table</summary>

| Attenuation | Value in the text (1 MHz / 3 MHz) | LTspice | Result |
| --- | --- | --- | --- |
| 0 dB | −4.7 / −53.5 dBm | −4.74 / −53.48 dBm | Agrees |
| 10 dB | −4.7 / −73.5 dBm | −4.66 / −73.48 dBm | Agrees |
| 20 dB | −4.7 / −93.5 dBm | −4.65 / −93.48 dBm | Agrees |

</details>

3 MHz drops by 20.00 dB every 10 dB, and 1 MHz moves only 0.09 dB (the slight compression at 0 dB attenuation).
The third-harmonic formula a<sub>3</sub>A³/4 (A = 0.1852 V) = 0.670 mV<sub>p</sub> also agrees by arithmetic. The noise floor is arithmetic.
Spurs, images and the LO leak are properties of the instrument, outside the scope of SPICE.

## Sources

Original work. The IIP3, 1 dB compression point and input limit of the tinySA Ultra are from the
[official specification](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification), the procedure of checking by changing the attenuation from the
[Harmonic measurement page](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.IMD), the images of Ultra mode, their removal and the LO leak from the
[Ultra mode page](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Ultra), and the 48 MHz spurs and outside radio waves from the
[FAQ](https://tinysa.org/wiki/pmwiki.php?n=Main.FAQ) and the [limitations page](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Limitations)
(all checked on 2026-11-14).
