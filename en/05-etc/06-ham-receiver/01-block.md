---
book: etc
chapter: 6
id: 6-1
title: Block diagram of a 7 MHz CW receiver — background and what changes from medium wave
tier: 300
source: 自作
board: —
ja: e1a94f0bb3b65085ea4c504b42c9dfc9846a28b4
---

# 6-1 Block diagram of a 7 MHz CW receiver — background and what changes from medium wave

> [!WARNING]
> **This project (Chapter 6, ham-receiver) has not yet been verified on a real circuit.** The schematics, wiring diagrams and numbers (tuning values, gain, bandwidth, waveforms, spectra and so on)
> were made by calculation, simulation and estimate, and it is not certain that they work correctly. When you build it, check each step yourself as you go.

This exercise has no wiring diagram, Analog Discovery 3 or oscilloscope figure — it is only a block diagram and a route, with no circuit to build (circuits and waveforms start at 6-2).

Chapters 6–8 are a project to listen to and send **CW (Morse code telegraphy) on the 7 MHz amateur radio band** with machines you build yourself.
This Chapter 6 is the **receiver**, ordered from the easiest thing to build. Chapter 7 is the transmitter, and Chapter 8 the antenna and finishing (not written yet).
Receiving alone needs no license. The circuits of this chapter do not transmit.

## The route — from a medium-wave radio to a transceiver

Home-built amateur radio is split into 4 stages, from the easiest to build. The stages are divided not by how hard the circuit is but by
**whether it transmits** and **whether it needs a license**. ① and ② only listen, ③ sends only into a dummy load (a 50 Ω resistor) with no antenna connected,
and only at ④ does a signal leave an antenna. The end point is a transceiver, a receiver and transmitter on one board (8-4); beyond that is outside this book.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/plantuml/01-block-1.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
skinparam packageStyle rectangle

package "① Listen to medium wave\n(no license needed)" as P1 {
  rectangle "1 Crystal radio\n(01-circuits 9-2)" as GE #E8F0FE
  rectangle "2 One-transistor radio\n(01-circuits 9-3)" as TR1 #E8F0FE
}
package "② Listen to 7 MHz\n(no license needed)" as P2 {
  rectangle "3 Antenna and tuning\n(6-2, 6-3)" as ANT #FFF8E1
  rectangle "4 Direct conversion\nthe first set (6-5)" as DC #E8F0FE
  rectangle "Side path: VXO, regenerative\n(6-6, 6-8)" as VXO #FFFFFF
}
package "③ Send into a dummy load\n(no antenna connected)" as P3 {
  rectangle "5 Dummy load and power meter\n(7-2)" as DL #E6F4EA
  rectangle "6 One-transistor transmitter and LPF\ntens of mW (7-3, 7-4)" as TX1 #FDECEA
  rectangle "7 Two-transistor 0.3 W and\nkeying (7-5, 7-6)" as TX2 #FDECEA
}
package "④ Make contacts\n(operator and station licenses)" as P4 {
  rectangle "8 SWR bridge and\ndipole (8-1, 8-2)" as SWR #FFF8E1
  rectangle "Side path: superhet for CW\n(6-9, 6-10)" as SH #FFFFFF
  rectangle "9 Transceiver\n(8-3, 8-4)" as TRX #F3E5F5
}
package "Beyond\n(outside this book)" as P5 {
  rectangle "Other bands\n3.5, 10, 14 MHz" as BAND #FFFFFF
  rectangle "SSB, digital (FT8)\nI/Q is 01-circuits Chapter 14" as SSB #FFFFFF
}

GE --> TR1
TR1 --> ANT
ANT --> DC
DC --> VXO
DC --> DL
DL --> TX1
TX1 --> TX2
TX2 --> SWR
VXO --> SH
SH --> TRX
SWR --> TRX
TRX ..> BAND
TRX ..> SSB
@enduml
```

</details>

The number at the head of each box (1–9) is the build order of the main path. White boxes are side paths: you can go on without building them.
The rules for transmitting (licenses, certification, spurious emissions) are in [7-1](../07-ham-transmitter/01-rules.md) (of Chapter 7 only 7-1 and 7-9 are written; the rest and Chapter 8 are not written yet).
No official document was found that says the dummy-load experiments of ③ need no license, so the exercises that run a transmitter assume a reader who holds an operator license and a station license (the promise of 7-1).

**Difficulty is counted as the number of the following 6 items that apply** (0–6 points). They were chosen so that anyone looking at an exercise gets the same score, not by the writer's feeling.

| Mark | 1 point if it applies | Why it gets harder |
| --- | --- | --- |
| A | above 3 MHz | a breadboard cannot be used; build on a perfboard with short wires |
| B | something to adjust with an instrument | tuning, bandwidth and bias are trimmed while measuring |
| C | needs the tinySA Ultra or LiteVNA64 | the Analog Discovery 3 alone cannot check it |
| D | combines 2 or more units | more places to suspect when it does not work |
| E | handles 0.1 W or more | heat, harmonics, a load mismatch that kills the transistor |
| F | has an active device | needs a power supply and bias, and may oscillate |

| No. | What you build | Exercise | A | B | C | D | E | F | Points |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | crystal radio | [01-circuits 9-2](../../01-circuits/09-rf/02-crystal-radio.md) | | | | | | | 0 |
| 2 | one-transistor radio | [01-circuits 9-3](../../01-circuits/09-rf/03-one-transistor-radio.md) | | | | | | ○ | 1 |
| 3 | antenna and tuning | [6-2](02-wire-antenna.md), [6-3](03-input-tuning.md) | ○ | ○ | ○ | | | | 3 |
| 4 | direct-conversion receiver | [6-5](05-direct-conversion.md) | ○ | | | ○ | | ○ | 3 |
| 5 | dummy load and power meter | 7-2 | ○ | | ○ | | | | 2 |
| 6 | one-transistor transmitter and low-pass filter | 7-3, 7-4 | ○ | ○ | ○ | | | ○ | 4 |
| 7 | two-transistor 0.3 W and keying | 7-5, 7-6 | ○ | ○ | ○ | | ○ | ○ | 5 |
| 8 | SWR bridge and dipole | 8-1, 8-2 | ○ | ○ | ○ | | | | 3 |
| 9 | transceiver | 8-3, 8-4 | ○ | ○ | ○ | ○ | ○ | ○ | 6 |

The scores from No. 5 on are estimates from the plan of exercises not yet written. They will be scored again when the exercises are written.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/graph/01-block.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Build order and difficulty — drops at tool steps 5, 8
x: Build order no 1..9
y:
  - Difficulty points 0..6
lines:
  Difficulty points:
    - 1 0: crystal radio
    - 2 1: 1-transistor radio
    - 3 3: antenna, tuning
    - 4 3: first set
    - 5 2: dummy load
    - 6 4: 1-transistor TX
    - 7 5: 2-transistor 0.3 W
    - 8 3: SWR bridge
    - 9 6: transceiver
```

</details>

- **The biggest step is 2 → 3** (from medium wave to 7 MHz). The board and the instruments change at once. No. 3 is a separate exercise, given over to practicing tuning the tuned circuit alone with the LiteVNA64
- **No. 4 (the first set) has the same score as No. 3**. The tuning is done in No. 3, so only the IC and the local oscillator are added
- **The score drops at No. 5 and No. 8**. The dummy load, power meter and SWR bridge are measuring tools made only of passive parts, used to check the next exercises (6 and 9)

## Background

This chapter assumes you have read (and if possible built) the following exercises. The same explanations are not repeated; the exercise is pointed to instead.
**Bold** marks the exercises without which you cannot follow the circuits of this chapter.

| What you should know | Exercise | Where this chapter uses it |
| --- | --- | --- |
| LC resonance and Q | **[01-circuits 9-1 LC tuning](../../01-circuits/09-rf/01-lc-resonance.md)**, [9-32 current wave at resonance](../../01-circuits/09-rf/32-lc-resonance-phase.md) | input tuned circuit (6-3), small loop (6-7) |
| hearing broadcasts with tuning and detection | **[01-circuits 9-2 crystal radio](../../01-circuits/09-rf/02-crystal-radio.md)**, [9-3 one-transistor radio](../../01-circuits/09-rf/03-one-transistor-radio.md) | the whole chapter. Build "a set that always receives" on medium wave first |
| mixing frequencies and taking the difference (mixer) | **[01-circuits 9-12 balanced mixer](../../01-circuits/09-rf/12-balanced-mixer.md)**, [05-etc 3-1 one-transistor mixer](../03-mixer-2sc1815/01-mixer.md) | the SA612 mixer (6-5, 6-10) |
| superheterodyne and intermediate frequency (IF) | [01-circuits 9-10 superheterodyne](../../01-circuits/09-rf/10-superheterodyne.md) | superheterodyne for CW (6-10) |
| direct conversion (straight to audio with a local oscillator just beside the signal) | [01-circuits 14-5 Tayloe detector](../../01-circuits/14-iq/05-tayloe-detector.md) | direct-conversion receiver (6-5) |
| crystal oscillation and Colpitts oscillation | **[01-circuits 3-5 crystal oscillator](../../01-circuits/03-oscillators/05-crystal-oscillator.md)**, [3-10 Colpitts oscillator](../../01-circuits/03-oscillators/10-colpitts.md) | crystal VXO (6-6), regenerative (6-8) |
| setting a frequency numerically from a microcontroller | **[01-circuits 9-16 DDS module](../../01-circuits/09-rf/16-dds-sdr-module.md)**, [11-5 I2C](../../01-circuits/11-microcontrollers/05-i2c-temperature.md) | the Si5351 and Pico 2 local oscillator (6-5, 6-10) |
| using the LM386 | [01-circuits 12-6 intercom (LM386)](../../01-circuits/12-projects/06-intercom-lm386.md) | audio stage (6-4) |
| winding your own coils | [01-circuits 6-3 home-made transformer](../../01-circuits/06-transformers/03-diy-transformer.md), [03-nanovna 4-14 toroidal core materials](../../03-nanovna/04-components/14-toroid-materials.md) | the tuning coil wound on a T37-2 (6-3) |
| NanoVNA calibration and reading SWR and S21 | **[03-nanovna 1-1 SOLT calibration](../../03-nanovna/01-calibration/01-solt.md)**, [7-1 reading SWR and impedance](../../03-nanovna/07-antennas/01-swr-impedance-reading.md) | tuned circuit (6-3), loop (6-7), ladder filter (6-9) |
| measuring crystals with the NanoVNA | [03-nanovna 4-6 crystal](../../03-nanovna/04-components/06-crystal.md), [6-7 crystal ladder filter (3 crystals)](../../03-nanovna/06-filters/07-crystal-ladder.md) | VXO (6-6), ladder filter (6-9) |
| center, span and RBW of the tinySA | [03-nanovna 11-2 center, span, RBW](../../03-nanovna/11-spectrum-analyzer/02-center-span-rbw.md) | checking the antenna (6-2, 6-7) |
| discharging an antenna before connecting it | **[03-nanovna 0-4 static electricity and antenna charge](../../03-nanovna/00-tools/04-esd-antenna-discharge.md)** | every exercise from 6-2 on that connects an antenna to an instrument or receiver |
| direction of bar antennas and loops (null) | [05-etc 2-12 antenna comparison](../02-radio-clock/12-antenna-compare.md), [03-nanovna 7-7 loop antenna](../../03-nanovna/07-antennas/07-loop-antenna.md) | small loop (6-7) |

Morse code itself (practice reading the code by ear) is not covered in this textbook. It is fine if you hear CW but cannot read it —
if you hear a 700 Hz "beep" keyed on and off, the receiver is working.

## Why CW on 7 MHz

- **CW makes both the receiver and the transmitter the simplest**. The carrier is only switched on and off, so no voice modulation or demodulation is needed. The receiver only has to "mix in a frequency just beside the signal and turn the difference into sound"
- **On 7 MHz some part of Japan can be heard all day**. By day it reaches a few hundred km, at night much farther. There are many stations
- **There are strong test signals just above**. 7.2–7.45 MHz is the 41 m shortwave broadcast band, full of strong AM broadcast stations. When no amateur CW can be heard, a broadcast tells you whether the receiver works
- **It can be built on a perfboard**. 7 MHz is inside this textbook's range for perfboards (10 MHz or below, short wiring, simple circuits. ["Usable range of each board" in the rules of 01-circuits](../../01-circuits/rules.md#usable-range-of-each-board-limits-used-in-this-textbook))

The Japanese 7 MHz band is 7.000–7.200 MHz, and the bottom 7.000–7.030 MHz is a CW-only segment (the JARL band plan). CW may also be sent above that, but most of it gathers in these 30 kHz.

| Frequency | What you hear | Use in this chapter |
| --- | --- | --- |
| 7.000–7.030 MHz | amateur radio CW | the signal you want to hear |
| 7.030–7.200 MHz | amateur radio SSB (voice), digital, CW | the 6-5 receiver can also receive SSB |
| 7.200–7.450 MHz | shortwave broadcasting (AM) | checking that the receiver and antenna work |

## What changes from medium wave

The experience of building a medium-wave (1 MHz) radio is useful as it is. What changes is the following.

| Item | Medium wave (01-circuits Chapter 9) | 7 MHz (this chapter) |
| --- | --- | --- |
| wavelength | 300 m (1 MHz) | 42 m (7.1 MHz). A quarter wavelength is about 10.6 m |
| board | breadboard (3 MHz or below) | perfboard. Keep the 7 MHz lines short and GND wide |
| tuning coil | ferrite bar antenna (a few hundred µH) | hand-wound on a T37-2 toroidal core (about 4 µH) |
| weight of 5 pF stray capacitance | small against a tuning capacitance of the 200 pF class | 4 % of a tuning capacitance of the 120 pF class, moving the frequency by 2 % (about 140 kHz). Trim it with a trimmer |
| antenna | a bar antenna alone is enough | needs a wire outside. A 5 m wire (6-2) or a tuned loop (6-7) |
| detection | envelope detection (diode) | mix with a local oscillator and turn the difference into sound (mixer). With envelope detection CW is heard only as "thump-thump" |
| frequency stability | anything within the broadcast bandwidth (±7.5 kHz) is fine | a drift of 100 Hz changes the pitch by 100 Hz. The local oscillator is a crystal or a PLL referenced to a crystal |
| signal strength | broadcast stations are in the mV class | amateur stations are in the µV class. The noise floor is set not by the receiver but by the noise the antenna picks up |
| instruments | Analog Discovery 3 | AD3 for audio and power, tinySA Ultra and LiteVNA64 for 7 MHz. The AD3 signal generator can serve as a 7 MHz test signal |

## The two receivers

The receivers built in this chapter split into two by principle.

**Direct conversion (6-5)**: put the local oscillator 700 Hz beside the signal and amplify the mixed difference (700 Hz) directly as audio.
There are 4 blocks and 2 ICs (not counting the local oscillator). Its weakness is that signals 700 Hz above and 700 Hz below the local oscillator make the same tone (the opposite sideband).

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/plantuml/01-block-2.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "Antenna\n(6-2 wire, 6-7 loop)" as ANT #FFF8E1
rectangle "Input tuning\nT37-2 and 123 pF\n(6-3)" as TUNE #E8F0FE
rectangle "Mixer\nSA612\n(6-5)" as MIX #FDECEA
rectangle "Audio stage\nLM386, 46 dB\n(6-4)" as AF #E6F4EA
rectangle "Headphones" as HP #FFF8E1
rectangle "LO 7.0093 MHz\nSi5351 and Pico 2 (6-5)\nor crystal VXO (6-6)" as LO #F3E5F5

ANT --> TUNE : 7.0100 MHz
TUNE --> MIX
MIX --> AF : 700 Hz
AF --> HP
LO --> MIX
@enduml
```

</details>

**Superheterodyne (6-10)**: first convert to an intermediate frequency (4.9155 MHz, the center of a filter made of 4.9152 MHz crystals), pass it through a crystal ladder filter (6-9) with a bandwidth of about 460 Hz,
then mix once more to get sound. The filter removes the opposite sideband, so each signal is heard in only one place. There are 3 ICs (not counting the local oscillator).

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/plantuml/01-block-3.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "Antenna" as ANT #FFF8E1
rectangle "Input tuning\n(6-3)" as TUNE #E8F0FE
rectangle "1st mixer\nSA612" as MIX1 #FDECEA
rectangle "Crystal ladder filter\n4.9152 MHz, 4 crystals\n(6-9)" as XF #E8F0FE
rectangle "2nd mixer\nSA612\n(product detector)" as MIX2 #FDECEA
rectangle "Audio stage\nLM386 (6-4)" as AF #E6F4EA
rectangle "1st LO 2.1145 MHz\nSi5351 CLK0" as LO1 #F3E5F5
rectangle "BFO 4.9162 MHz\n(700 Hz above the filter center)\nSi5351 CLK1" as BFO #F3E5F5

ANT --> TUNE : 7.0300 MHz
TUNE --> MIX1
MIX1 --> XF : 4.9155 MHz
XF --> MIX2
MIX2 --> AF : 700 Hz
LO1 --> MIX1
BFO --> MIX2
@enduml
```

</details>

**Regenerative (6-8)** is a separate line: positive feedback is applied to a one-transistor detector circuit to gain sensitivity and selectivity. It has the fewest parts, but adjusting it takes practice.

## Order to follow

The exercises are ordered from the easiest to build. Up to 6-5 is the first set; from 6-6 on, build only the exercises you like.

| Exercise | What you build | Board | New instrument needed |
| --- | --- | --- | --- |
| [6-2 First antenna](02-wire-antenna.md) | a 5 m indoor wire and a counterpoise | — | tinySA Ultra |
| [6-3 Input tuned circuit](03-input-tuning.md) | a T37-2 coil and a trimmer | perfboard | LiteVNA64 |
| [6-4 Audio stage](04-audio-lm386.md) | LM386, gain of 200 | breadboard | AD3 |
| [6-5 Direct-conversion receiver](05-direct-conversion.md) | add an SA612 and a local oscillator to 6-3 and 6-4. **The first set** | perfboard + breadboard (local oscillator) | AD3 |
| [6-6 Crystal VXO](06-vxo.md) | replace the local oscillator with a crystal oscillator without a microcontroller. It covers 7.020–7.026 MHz | perfboard (7×9 cm) | AD3 |
| [6-7 Small loop](07-small-loop.md) | a tuned loop 60 cm in diameter. Nulls out the direction of the noise | — | LiteVNA64 |
| [6-8 Regenerative receiver](08-regenerative.md) | a one-transistor regenerative detector and an LM386 | perfboard (7×9 cm) | AD3, tinySA Ultra |
| [6-9 Crystal ladder filter](09-crystal-ladder-filter.md) | a band-pass filter of 4 crystals of 4.9152 MHz | perfboard | LiteVNA64 |
| [6-10 Superheterodyne for CW](10-cw-superhet.md) | insert the 6-9 filter to remove the opposite sideband | 2 perfboards (5×7 cm and 7×9 cm) | AD3 |

- **The order lets you narrow down the cause when something does not work**. 6-3 (tuning) and 6-4 (audio) are checked alone before they are combined in 6-5, so if 6-5 makes no sound, only the SA612 and the local oscillator are suspect
- If you would rather not use a microcontroller, read the 6-5 schematic and build only the local oscillator as the 6-6 VXO. The range you can hear is limited to the 5.5 kHz just below the marking on the crystal (7.0200–7.0255 MHz)
- 6-8 (regenerative) is independent of 6-5. After 6-3 and 6-4, build either one first

## Main parts used in the chapter

Each exercise has its own parts list. This is the list of things to gather first.

| Part | Qty | Exercises | Note |
| --- | --- | --- | --- |
| SA612A (NE612 and NE602 are the same) | 2 | 6-5, 6-6, 6-10 | DIP8. An IC with a mixer and an oscillator transistor. 2 used in 6-10 |
| LM386N-1 | 1 | 6-4 on | DIP8. Audio amplifier |
| T37-2 toroidal core (red) | 2–3 | 6-3, 6-5, 6-8 | outer diameter 9.5 mm. Wind it with φ0.3 mm polyurethane enameled wire (UEW) |
| FT37-61 toroidal core | 3 | 6-6, 6-9, 6-10 | the VXO series coil (47 µH) and the ladder filter matching (18 µH × 2) |
| trimmer capacitor, 50 pF class | 2 | 6-3, 6-5 | trimming the tuning |
| polyvaricon (single gang, 260 pF class) | 1–2 | 6-6, 6-7, 6-8 | the kind for medium-wave radios |
| 2SC1815 | 1 | 6-8 | regenerative detector |
| Si5351A module | 1 | 6-5, 6-10 | an oscillator set over I2C. 3 outputs |
| Raspberry Pi Pico 2 | 1 | 6-5, 6-10 | sets the local oscillator |
| crystal 7.030 MHz | 1 | 6-6 | VXO. Where to buy it is in 6-6 |
| crystal 4.9152 MHz | 4 or more | 6-9, 6-10 | select from crystals in the same bag |
| headphones (32 Ω) and 3.5 mm jack | 1 | 6-4 on | smartphone earphones are fine |
| perfboard 5×7 cm | 4 | 6-3, 6-5, 6-9, 6-10 | with edge pads, double-sided plated through-holes |
| perfboard 7×9 cm | 1–3 | 6-6, 6-8, 6-10 | same as above. Used in the exercises that put the whole receiver on one board |
| edge-mount SMA connector | 4 | 6-3, 6-9 | fixtures for measuring with the VNA |

## Values to check

There is nothing to build in this exercise, so there are no values to check with an instrument here. The values to check are in each exercise from 6-2 on.

## Verification with LTspice

This is an exercise of a block diagram and a route, with no circuit to calculate. It is outside the scope of SPICE. The numbers in the text (wavelength, quarter wavelength, local oscillator frequencies) were checked by arithmetic.

<details><summary>Results table</summary>

| What is checked | Value in the text | Arithmetic | Verdict |
| --- | --- | --- | --- |
| wavelength and quarter wavelength at 7.1 MHz | 42 m, about 10.6 m | 299.79 ÷ 7.1 = 42.22 m, 10.56 m | Agrees |
| local oscillator of direct conversion (7.0100 MHz to a 700 Hz tone) | 7.0093 MHz | 7.0100 − 0.0007 = 7.0093 MHz | Agrees |
| 1st local oscillator of the superheterodyne (7.0300 MHz, filter center 4.915514 MHz. 6-9) | 2.1145 MHz | 7.0300 − 4.915514 = 2.114486 MHz | Agrees |
| BFO (700 Hz above the filter center) | 4.9162 MHz | 4.915514 + 0.0007 = 4.916214 MHz | Agrees |
| frequency shift from 5 pF of stray capacitance (tuning capacitance 123 pF, 7.1 MHz) | about 2 %, about 140 kHz | 7.1 × (1 − √(123 ÷ 128)) = 0.140 MHz (1.97 %) | Agrees |

</details>

## Sources

Original work. The segments of the 7 MHz band follow the [JARL amateur band plan (in force from September 25, 2023) (in Japanese)](https://www.jarl.org/Japanese/A_Shiryo/A-3_Band_Plan/bandplan20230925.pdf).
See also: [Direct-conversion receiver (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ダイレクトコンバージョン受信機),
[Superheterodyne receiver (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/スーパーヘテロダイン受信機),
[Regenerative circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/再生回路),
[Shortwave broadcasting (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/短波放送),
[Amateur radio frequency bands (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/アマチュア無線の周波数帯),
[Morse code (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/モールス符号).
