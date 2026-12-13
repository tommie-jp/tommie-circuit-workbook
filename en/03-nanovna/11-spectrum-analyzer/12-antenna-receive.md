---
book: nanovna
chapter: 11
id: 11-12
title: Receiving with an antenna — the FM broadcast band and 430 MHz
tier: 200
source: 自作
board: —
device: SA
ja: 3f87c4b2062a582f5a9ad5bc67543ac50186643e
---

# 11-12 Receiving with an antenna — the FM broadcast band and 430 MHz

Chapter 7 measured the SWR and resonance of antennas with the NanoVNA. In this exercise those antennas are connected to the tinySA to see
**radio waves actually in the air**. FM broadcasting (76–95 MHz) is on the air all day at the same strength, so it is good practice for estimating
field strength from the dBm you read. The 430 MHz amateur radio band carries signals that come and go, so
`MAX HOLD` is used to accumulate "when and where a signal appeared".

## How to connect

| Band | Antenna | How to make it |
| --- | --- | --- |
| FM broadcast band | Half-wave dipole, total length 1.68 m (tuned to 85.2 MHz, total length ≈ 143 / f[MHz] m) | Made the same way as 7-2 (the 144 MHz dipole), with only the length changed. Use it after checking with the NanoVNA that the bottom of the SWR is inside the band |
| 430 MHz band | Quarter-wavelength whip, λ (lambda, the wavelength) / 4 (7-3) | As in 7-3 |

- Connect the antenna **after discharging it** (0-4). A wire strung outdoors charges up strongly on dry days or when lightning is near
- Keep the coax short (for its loss, see "measuring the loss of the cable" in 11-14. In this exercise it is taken as 0 dB)
- This exercise has no schematic or wiring diagram. The coax of the antenna just connects straight to RF of the tinySA, and there is no circuit to build
- An SDR (RTL-SDR and so on, 11-1) can do the same. But the accuracy of absolute dBm values is lower than with the tinySA

## Instrument settings

The instrument is the tinySA Ultra. The AD3 and the oscilloscope are not used (it only receives, and above 10 MHz).

| General name | FM broadcast band (Fig. 1) | 430 MHz band (Fig. 2) | tinySA Ultra menu |
| --- | --- | --- | --- |
| Start and stop | 76–98.45 MHz (450 points, 1 point = 50 kHz) | 430–438.98 MHz (450 points, 1 point = 20 kHz) | `FREQUENCY` → `START` / `STOP` |
| RBW | 100 kHz | 10 kHz | `FREQUENCY` → `RBW` |
| Reference level, scale | −30 dBm, 10 dB/div | −70 dBm, 5 dB/div | `LEVEL` → `REF LEVEL`, `SCALE/DIV` |
| Input attenuator | Automatic | Automatic | `LEVEL` → `ATTENUATE` |
| Hold | None | MAX HOLD (accumulate for minutes to hours) | `TRACE` → `CALC` → `MAX HOLD` |

- One FM broadcast station swings its frequency by about ±75 kHz, so at RBW 100 kHz it appears as a peak about 200 kHz wide.
  Narrowing the RBW to 10 kHz makes the peak look broken up, but read the height of the station with the wider RBW
- 430 MHz is weak. At RBW 10 kHz the floor is about −106.8 dBm (the conversion of 11-2). To see lower,
  turn on `LEVEL` → `LNA` (the floor drops by up to 16 dB. In exchange the internal attenuation is cut, and strong signals saturate it more easily)
- Check once **that the inside of the tinySA is not distorted by strong signals**. Raise the attenuation manually by 10 dB; if the peaks do not move
  and only the floor rises, they are real (11-10). When FM broadcast stations are near, intermodulation peaks between stations may stand inside the band

## Instrument screen

**An example of the FM broadcast band** (an example of the screen you should see. The station frequencies and field strengths are made-up values; replace them with the stations of your area).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/spectrum/12-antenna-receive-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 1 FM band example — 70, 60, 50 dBµV/m on a dipole
device: tinysa-ultra
unit: dBm
sweep: 76M-98.45M 450
rbw: 100kHz
ref: -30dBm
signal:
  - sine 80MHz -43.1dBm
  - sine 82.5MHz -53.4dBm
  - sine 85.2MHz -63.7dBm
markers: [80M, 82.5M, 85.2M]
```

</details>

- The figure draws each station as one line. The real ones are peaks a little wider than the RBW because of the FM swing
- Outside the band (above 95 MHz), radio waves of other services may also be visible. To tell them from stations, look up the frequency allocation

**An example of the 430 MHz band** (MAX HOLD. A screen that has accumulated two transmissions. The frequencies and strengths are made-up values).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/spectrum/12-antenna-receive-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 2 430 MHz band — on-off signals kept by MAX HOLD
device: tinysa-ultra
unit: dBm
sweep: 430M-438.98M 450
rbw: 10kHz
ref: -70dBm
scale: 5dB
hold:
  - sine 433MHz -80dBm
  - sine 435.5MHz -90dBm
markers: [433M, 435.5M]
```

</details>

- The −89.9 dBm of marker 2 is the reading of a −90 dBm signal with the power of the floor (−106.8 dBm) slightly added
- `MAX HOLD` keeps the largest value at each point. A signal that appeared even once while you watched stays, and you can tell which frequencies
  were used. Whether it is on now is seen by overlaying another trace without `CALC`
- With `DISPLAY` → `WATERFALL` the picture flows from top to bottom over time, and when a signal appeared can also be seen

## Values to check

With the antenna factor AF (the half-wave dipole formula of 11-14, AF = 9.73 / (λ √1.64)), convert the tinySA reading P [dBm] to the field strength E:
**E [dBµV/m] = P + 107 + AF + L** (L is the loss of the cable, here 0 dB).

| Frequency | Wavelength λ | AF (calculated value) | Field strength (example) | tinySA reading (calculated value) |
| --- | --- | --- | --- | --- |
| 80.0 MHz | 3.75 m | 6.1 dB/m | 70 dBµV/m | −43.1 dBm |
| 82.5 MHz | 3.64 m | 6.4 dB/m | 60 dBµV/m | −53.4 dBm |
| 85.2 MHz | 3.52 m | 6.7 dB/m | 50 dBµV/m | −63.7 dBm |
| 433 MHz (whip) | 0.69 m | 20.8 dB/m (the dipole value used instead, rough guide) | 47.8 dBµV/m | −80 dBm (example) |

What it shows:

- Converting the readings to field strength lets you compare the strength of each station. Changing **the orientation of the dipole** (horizontal, vertical)
  changes the reading (it reads highest in the orientation that matches the polarization of the station)
- If the strongest station is −43 dBm, it is well below the recommended input limit of the tinySA (0 dBm). But with a broadcast
  transmitter nearby it can exceed −10 dBm, and then put in attenuation (11-1)
- The 430 MHz whip is λ/4, and differs from a dipole in both gain and feed. The AF in the table is a rough guide and is not
  used for comparing absolute values. Here, look at "whether something was on the air and at which frequency"
- The content of a received signal (audio) can be heard on earphones with `LEVEL` → `LISTEN` (AM only. Official specification)

## Verification with LTspice (not applicable)

This exercise receives radio waves with an antenna, and there is no circuit SPICE can model (the gain of the antenna and the arriving radio waves are not a circuit).
The numbers were checked by arithmetic: λ = 300 / f[MHz], AF = 20 log₁₀ (9.73 / (λ √1.64)) is 6.13 dB/m at 80.0 MHz,
6.40 dB/m at 82.5 MHz, 6.68 dB/m at 85.2 MHz and 20.80 dB/m at 433 MHz. P = E − 107 − AF is
−43.1 dBm at 70 dBµV/m, −53.4 dBm at 60 and −63.7 dBm at 50, and a reading of −80 dBm is 47.8 dBµV/m. These also agree with the table of 11-14 (6.1 dB/m at 80 MHz,
20.7 dB/m at 430 MHz). The floor of −106.8 dBm (RBW 10 kHz) is the same as the conversion of 11-2.

## Sources

Original work. The antenna factor formula is 11-14. The antennas are 7-2 and 7-3, and discharging is 0-4.
`MAX HOLD`, `WATERFALL`, `LISTEN` and the LNA of the tinySA are from the
[menu tree](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.MenuTree) and the
[specification](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification) (checked on 2026-11-14).
The frequencies of Japanese FM broadcasting (76–95 MHz) follow the frequency allocation plan of the Ministry of Internal Affairs and Communications.
