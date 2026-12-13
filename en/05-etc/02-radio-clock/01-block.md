---
book: etc
chapter: 2
id: 2-1
title: Block diagram for detecting the time signal of medium-wave radio
tier: 300
source: 自作
board: —
ja: c3ffe73aab51ec7718e1bccf5ea8c455b81c8c67
---

# 2-1 Block diagram for detecting the time signal of medium-wave radio

> [!WARNING]
> **This project (chapter 2, radio-clock) has not yet been verified with a real circuit.** The schematics, wiring diagrams and numbers (operating points, filter values, waveforms, spectra and so on) were made by calculation and estimate, and it is not certain that they work correctly. When you build it, check each step yourself as you go.

This exercise has no wiring diagram, Analog Discovery 3 or oscilloscope figure — it is a block diagram only, with no circuit to build (the circuits and waveforms start in the next exercise).

## Intent of this project

Practice **combining analog circuits and logic circuits into one circuit**. Reception, detection and tone detection are
analog circuits; the state transitions that recognize the sequence of the time signal and the clock are logic circuits. The two hand over
through H / L signals: T440, T880 and the on-the-hour pulse.

In particular, the aim is to **make the timing of the time signal (440 Hz three times, one second apart, then 880 Hz) with a state machine circuit**,
so that the circuit can handle "time". A window timer measures one second, the state remembers "which time this is",
and counters count the time of day. It is practice in replacing the flow of time with states and numbers.

In practice, everything after the receiver part of the radio (① reception and ② time-signal tone detection) is much easier to do as a program on
a microcontroller such as a Raspberry Pi Pico. The timing checks and the clock take a few lines, and they are easy to change.
An example that does the same time signal with a microcontroller is in [08-mcu.md](08-mcu.md).
Building it in logic anyway is for following the mechanism with your eyes as the action of parts; it is not a practical shortcut.

The flow from receiving the **time signal** of NHK Radio 1 (594 kHz in Tokyo) with a medium-wave radio, detecting it with a circuit,
and putting out one pulse on the hour (at exactly the full hour) is shown in blocks.
The circuit of each block is built in later exercises. Here only **what is handed to what** is decided.

## The shape of the time signal

The time signal sounds a 440 Hz warning tone three times, and then an 880 Hz main tone on the hour.

| Time | Tone | Length |
| --- | --- | --- |
| 3 seconds before the hour | 440 Hz | short tone of about 0.1 seconds |
| 2 seconds before the hour | 440 Hz | short tone of about 0.1 seconds |
| 1 second before the hour | 440 Hz | short tone of about 0.1 seconds |
| On the hour | 880 Hz | main tone. Constant for about 1 second, then decays |

The deciding point for detection is that **880 Hz comes after three 440 Hz short tones one second apart**.
440 Hz alone, or 880 Hz alone, would be confused with music or voice on the air.

## Actual timing of the time signal

The horizontal axis is 0.1 seconds per division, and **30 is the hour** (0 is 3 seconds before the hour, 60 is 3 seconds after).
The 440 Hz warning tone is short (about 0.1 seconds), so it is a thin vertical bar. The 880 Hz main tone sounds at a constant level for about 1 second
from the hour, then decays over about 2 seconds. T440 is a signal that is H while the 440 Hz tone is present,
the same as T440 in the block diagram.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/plantuml/01-block-1.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
scale 10 as 70 pixels
binary "440 Hz warning tone" as T440
concise "Main tone 880 Hz" as S

@0
T440 is low
S is {-}
@0
T440 is high
@1
T440 is low
@10
T440 is high
@11
T440 is low
@20
T440 is high
@21
T440 is low
@30
S is "constant"
@40
S is "decay"
@60
S is {-}

highlight 30 to 40 #FFE0B2
@enduml
```

</details>

## Block diagram (overview)

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/plantuml/01-block-2.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
top to bottom direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "① Reception (analog)\nselect NHK Radio 1 (594 kHz),\nAM-detect it into an audio signal" as RX #E8F0FE
rectangle "② Time-signal tone detection (analog)\ntell the 440 Hz and 880 Hz tones apart,\nmake each an H / L signal" as TD #FDECEA
rectangle "③ State machine (logic)\nfind the 880 Hz that follows\n440 Hz three times" as LG #E6F4EA
rectangle "On-the-hour pulse\n(one H pulse)" as PULSE #FFF8E1
rectangle "④ Clock (logic)\ncrystal oscillator 32.768 kHz → 1 Hz →\nh/m/s counters → display" as CLK #F3E5F5

RX --> TD : audio signal
TD --> LG : T440 / T880
LG --> PULSE
PULSE --> CLK : on-the-hour reset\n(only within ±30 s of the hour)
@enduml
```

</details>

## The four parts

The details come in the next exercises. Here only what is handed to what is decided.

1. **Reception** ([02-radio.md](02-radio.md)): tune, amplify, and take out the audio signal by AM detection.
2. **Time-signal tone detection** ([03-detect.md](03-detect.md)): tell the 440 Hz and 880 Hz tones apart in the audio signal,
   and turn them into two signals (T440, T880) that are "H while that tone is present".
3. **State machine** ([04-state-machine.md](04-state-machine.md)): find the T880 that comes after T440 has come three times one second apart,
   and put out the on-the-hour pulse. If the order breaks, go back to waiting.
4. **Clock**: count hours, minutes and seconds with 1 Hz divided down from the 32.768 kHz of a crystal oscillator, and display them.
   If the on-the-hour pulse comes within 30 seconds before or after the clock's hour, **reset the minutes and seconds to 0, and reset the clock divider to 0 too** ("Acceptance range of the on-the-hour reset" below). The time gained or
   lost by the error of the crystal disappears every hour. While nothing can be received (no pulse comes), the clock runs on the crystal alone.

## Acceptance range of the on-the-hour reset

For simplicity, the on-the-hour pulse is accepted only **within 30 seconds before or after the clock's hour**.
The check is made from the minutes and the tens digit of the seconds only (the ones digit of the seconds is not looked at).
A pulse outside the range may be music or noise on the air mistaken for the signal, so it is thrown away.

| Clock when the pulse arrives | State of the clock | Action |
| --- | --- | --- |
| 59 min 30 s to 59 min 59 s | fast | add 1 to the hour and set 0 min 0 s |
| 00 min 00 s to 00 min 29 s | slow (or correct) | set 0 min 0 s (the hour stays) |
| outside the above | off by more than 30 seconds | not accepted (do nothing) |

This window is used only **when synchronized**. Right after power-on, or right after setting the hours and minutes with the +1 buttons (not synchronized),
the first on-the-hour pulse is accepted without a window ([07-clock.md](07-clock.md)).
The error of the crystal is a few seconds a day, so a ±30 second window is enough. The window check and adding 1 to the hour are built in
[07-clock.md](07-clock.md). For resistance to noise, the state machine (counting 440 Hz three times, then
880 Hz) works far better than the window. The window is kept as an outer safeguard, and its check is kept simple.

## Values to check

This exercise is not built, so there are no values to read on an instrument here. The values to check are in each exercise from 2-2 on, where circuits are built.

## Verification with LTspice

This exercise is about the block diagram and the definition of the time signal (the 440 Hz warning tone one second apart, then 880 Hz on the hour); the electrical numbers are checked in later exercises (2-2 to 2-8). This exercise is out of scope for SPICE (there is no circuit to calculate).

## Sources

Original work. See also: [Time signal (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/時報), [NHK Radio 1 (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/NHKラジオ第1放送),
[Medium-wave broadcasting (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/中波放送).
