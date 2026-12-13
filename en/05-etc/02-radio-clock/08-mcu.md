---
book: etc
chapter: 2
id: 2-8
title: Microcontroller version — everything after ① reception done with the FFT and a program on a Raspberry Pi Pico 2
tier: 300
source: 自作
board: [BB, PF]
ja: 7564fd1e38c755aed6aecdbdb3affbfabf80734b
---

# 2-8 Microcontroller version — everything after ① reception done with the FFT and a program on a Raspberry Pi Pico 2

> [!WARNING]
> **This exercise has not yet been verified with a real circuit.** The schematic, wiring diagrams and numbers (gain, waveforms, spectra) were made by calculation and estimate, and it is not certain that they work correctly. The Pico 2 program will not be called tested until it has been run and checked.

② time-signal tone detection, ③ state machine and ④ clock of [01-block.md](01-block.md) are made with
**a program on a Raspberry Pi Pico 2** instead of logic. Up to the AM detection of ① reception ([02-radio.md](02-radio.md)),
the same circuit is used, and the audio signal goes into the ADC of the Pico 2. This exercise is for building the same time signal
both as a circuit and as a program, and comparing them.

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/plantuml/08-mcu.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
top to bottom direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "① Reception (analog)\nsame as 02-radio.md\nup to AM detection" as RX #E8F0FE
rectangle "ADC front end (analog)\nAC coupling + 1.65 V bias +\nlow-pass (about 3 kHz)" as PRE #E8F0FE

package "Raspberry Pi Pico 2 (program)" as MCU #F3E5F5 {
  rectangle "ADC 8 kHz\n(timer + DMA)" as ADC
  rectangle "FFT 512 points\n(or Goertzel)" as FFT
  rectangle "② Time-signal tone detection\ncompare the strength of 440 Hz and 880 Hz\nwith a threshold" as TD
  rectangle "③ State machine\nS0 to S3 and the one-second window" as FSM
  rectangle "④ Clock\ncount h/m/s with the internal timer\nset within ±30 s of the hour" as CLK
}

rectangle "Display" as DISP #FFF8E1

RX --> PRE : audio signal
PRE --> ADC
ADC --> FFT : 512 samples
FFT --> TD : spectrum
TD --> FSM : T440 / T880
FSM --> CLK : on-the-hour pulse
CLK --> DISP
@enduml
```

</details>

## Design values of the ADC and FFT (proposal)

| Item | Value | Reason |
| --- | --- | --- |
| sampling | 8 kHz | 9 times 880 Hz, Nyquist 4 kHz. The low-pass is about 3 kHz |
| window | 512 points (64 ms) | the warning tone of about 0.1 seconds fits in the window, and 440 Hz and 880 Hz can be separated |
| frequency step | 8000 / 512 = 15.6 Hz | 440 Hz is bin 28 (437.5 Hz), 880 Hz is bin 56 (875 Hz) |
| window advance | 256 points at a time (32 ms) | a 0.1-second tone is seen in about three windows |

Only two frequencies are needed, so instead of the FFT the **Goertzel algorithm** (which calculates only the frequencies of interest)
is also enough. The calculation is lighter. Seeing the whole spectrum with the FFT makes it easier to check the tones by eye.

## How to compare with the logic version

| Item | Logic version (2-2 to 2-5) | Microcontroller version (this exercise) |
| --- | --- | --- |
| tone detection (②) | two band-pass filter channels + rectifying + comparator | compare the result of the FFT (or Goertzel) with a threshold |
| timing check (③) | window timer and state machine circuit | a state machine with `enum` and `switch`, time from a timer interrupt |
| clock (④) | crystal + divider + counters | internal timer + variables |
| changing the window (±30 seconds → ±10 seconds) | rebuild the check gates | rewrite one constant |
| parts | many ICs and passive parts | the ADC front end and the Pico 2 |

The Pico 2 runs on 3.3 V, so the ADC input is kept within 0 to 3.3 V. The reason for departing from the default 5 V of this book
is given in the parts list.

The program is written in C / C++ (Pico SDK). The MicroPython version is put off.
A 512-point FFT in pure Python is not expected to keep up with the window advance (32 ms), so writing it would need some care, such as using the Goertzel algorithm
(an estimate, not measured on hardware).
(It is yet to be written. It will not be called tested until the calculation time per window has been measured on hardware and it has been run and checked)

## Schematic

The AM detector output (OUT of [02-radio.md](02-radio.md)) has its DC cut by AC coupling, gets a 1.65 V bias from a 3.3 V divider,
passes through a one-capacitor low-pass (about 3 kHz), and goes into ADC0 (GP26) of the Pico 2. The supply is taken from the 3V3 pin of the Pico 2.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/08-mcu.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 ADC front end (AC, 1.65 V bias, about 3 kHz low-pass)
parts:
  IN: port 2,3
  C1: capacitor 3,3 7,3 0.1u
  Ra: resistor 8,1 8,3 220k
  VCC1: vcc 8,1 3.3V
  Rb: resistor 8,3 8,5 220k
  GB: ground 8,5
  Cf: capacitor 11,3 11,5 1n
  GF: ground 11,5
  U1:
    type: device
    at: 15,3
    label: Pico 2
    pins: [3V3, GP26, AGND]
  GA: ground 13,6
wires:
  - 2,3 -- 3,3
  - 7,3 -- 8,3
  - 8,3 -- 11,3
  - 11,3 |- U1.GP26
  - 8,1 -- 13,1 |- U1.3V3
  - 13,6 |- U1.AGND
notes:
  - text 2,2 small left: detector out
  - text 5,5 small blue center: high-pass corner about 7.6 Hz
  - text 8,6 small blue left: 1.65 V bias
  - text 11,7 small blue center: low-pass corner about 3.0 kHz
  - text 15,1 small blue left: GP26 is ADC0
style:
  grid: off
  pitch: 1.2
```

</details>

From the left: the AC coupling C1, the bias that halves 3.3 V with Ra and Rb, Cf, which rolls off the high frequencies gently, and the ADC input.
Ra and Rb are both 220 kΩ, so the DC at the node is half of 3.3 V, 1.65 V.

## Parts

| Part | Value | Note |
| --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | runs on 3.3 V. The ADC is 12 bits, input 0 to 3.3 V |
| C1 | 0.1 µF | AC coupling (ceramic). Cuts DC |
| Ra, Rb | 220 kΩ | bias divider. 110 kΩ in parallel |
| Cf | 1 nF | low-pass (ceramic). With about 52 kΩ, the parallel combination of Ra‖Rb and the 100 kΩ of the detector, it gives about 3 kHz |

The default of this book is 5 V, but the ADC of the Pico 2 takes up to 3.3 V, so only this part uses 3.3 V.
The 5 V detector circuit and the Pico 2 are connected only by sharing GND (each gets its own supply).

- Corner calculations: the high-pass corner is 1 / (2π (π is pi) × (100 kΩ + 110 kΩ) × 0.1 µF) = about 7.6 Hz. The low-pass corner is 1 / (2π × 52.4 kΩ × 1 nF) = about 3.04 kHz.
- The fraction passed is 110 / (100 + 110) = 0.524 (−5.6 dB). This is a calculation that takes the detector output (R5 100 kΩ of 02-radio.md) as a voltage source divided with Ra‖Rb;
  the effect of the detector's C4 (0.01 µF) is not included.
- The source resistance is high, about 52 kΩ, so the accuracy of the ADC input is expected to suffer (the recommendation for the Pico 2 ADC is not verified).
  If the accuracy is not enough, add an op-amp voltage follower in between.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/08-mcu.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Pico 2 and the ADC front end on a breadboard
board: full
parts:
  DET:
    type: device
    at: top
    label: Detector out (2-2)
    pins: [OUT, GND]
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, 1-]
  MCU: pico2 @ h5
  C1: capacitor/ceramic d29 d34 0.1u
  Ra: resistor a34 +t34 220k
  Rb: resistor a39 -t39 220k
  Cf: capacitor/ceramic a44 -t44 1n
wires:
  - DET.OUT -- a29 white
  - DET.GND -- -t31 black
  - b9 -- +t9 red
  - a12 -- -t12 black
  - c34 -- c39 blue
  - d39 -- d44 blue
  - b34 -- b14 white
  - AD.1+ -- a14 orange
  - AD.1- -- -t16 black
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/08-mcu.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 2b Pico 2 and the ADC front end on a perfboard
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
style:
  check: off
parts:
  DET:
    type: device
    at: a22
    label: Det out
    pins: OUT GND
  MCU: pico2 e9
  C1: capacitor/ceramic a17 e17 0.1u
  Ra: resistor h17 h13 220k
  Rb: resistor j17 j11 220k
  Cf: capacitor/ceramic l17 l11 1n
wires:
  - DET.GND -- b18 black
  - b18 -- o18 black
  - o18 -- o11 black
  - o11 -- l11 black
  - DET.OUT -- a17
  - j11 -- l11 black
  - l9 -- l11 black
  - e17 -- h17 white
  - h17 -- j17 white
  - j17 -- l17 white
  - l17 -- n17 white
  - n9 -- n17 white
  - h13 -- i13 red
  - i9 -- i13 red
notes:
  - mark n17 orange
  - text s15 orange: ADC0 (CH1)
  - mark o11 black
```

</details>

Fig. 2 is the breadboard, and Fig. 2b builds the same circuit on a perfboard. The description below is for Fig. 2; Fig. 2b is described under "Building on a perfboard".

On a full (63-column) breadboard, insert the Pico 2 straddling columns 5 to 24, with the USB facing left.

| Place | What to insert |
| --- | --- |
| column 9 | a red wire from 3V3 (pin 36) of the Pico 2 to the top + rail |
| column 12 | a black wire from AGND (pin 33) to the top − rail |
| column 14 | GP26 (pin 31). A white wire from `b14` to column 34. 1+ of the AD3 (orange) at `a14` |
| columns 29 to 31 | OUT of the detector output (white) at `a29`, GND (black) to the − rail at column 31 |
| columns 29 to 34 | C1 (`d29` and `d34`). Column 34 is the node |
| column 34 | Ra (from `a34` to the + rail). The white wire from `b34` to GP26 |
| columns 34 to 39 | a blue wire (`c34` to `c39`). Rb in column 39 (from `a39` to the − rail) |
| columns 39 to 44 | a blue wire (`d39` to `d44`). Cf in column 44 (from `a44` to the − rail) |

- Wire colors: red is only + supply (3.3 V), black is only GND. White is signal, blue joins nodes
- The top + rail is 3.3 V and the − rail GND. The rails are not shared with the 5 V detector circuit
- The Pico 2 is powered over USB (connected to a PC)

### Building on a perfboard

Fig. 2b is the same circuit as Fig. 2, with the same netlist (compared with check: the detector output, GND, the ADC node and 3.3 V matched).

- The perfboard is 5×7 cm (24 columns × 18 rows, laid horizontally). The Pico 2 takes 20 columns × 8 rows, sitting in columns E to X, rows 2 to 9 (USB to the left). The front-end parts go in the free rows 11 to 17 above the Pico 2, and row 18 is used for the GND wire. The thickness and material are not stated, so it is 1.6 mm FR-4
- The figure is seen from the component side. The upper row of pins of the Pico 2 (pins 40 to 21) faces the front end. 3V3 (pin 36) is `i9`, AGND (pin 33) is `l9`, GP26 (pin 31) is `n9`
- The 37 unused pins of the Pico 2 are not connected anywhere. The ERC would keep saying "not connected" for all of them, so this figure turns the check off with `style: check: off`. The pins that are connected (3V3, AGND, GP26) were checked through the check netlist
- 3.3 V goes straight up from `i9` and connects to `i13` (the lower pin of Ra)
- GND comes down from the off-board detector device to `b18`, runs right along row 18 to column O, and goes down column O to `o11`. From there it runs left along row 11 and gathers the lower pins of Rb and Cf (`j11`, `l11`). AGND (`l9`) goes up to `l11` and connects. The black wire in row 11 crosses the input wire to the ADC (column N). That is where a signal wire crosses a supply branch, so make one of them insulated wire
- The input to the ADC (GP26) goes up from `n9` to `n17`, and the wire in row 17 (white) gathers the upper pins of C1, Ra, Rb and Cf. The orange dot (`n17`) is CH1 of the oscilloscope, the black dot (`o11`) the GND clip
- The reason for soldering instead of a breadboard is to keep the small signal into the ADC (an AC part of 52 mVpp) from wobbling in the readings through unsteady contacts

| Place | What to insert |
| --- | --- |
| columns A to E (row 17) | C1 (`a17` to `e17`). The OUT wire of the detector output comes to `a17` |
| column H | Ra (`h17` to `h13`). Connect `h13` and `i13` with wire |
| column J | Rb (`j17` to `j11`) |
| column L | Cf (`l17` to `l11`) |
| row 17 | the ADC node. Connect `e17`, `h17`, `j17`, `l17`, `n17` with wire |
| row 18, column O | the GND wire. From the detector GND (`b18`) via `o18` down to `o11` |
| row 11 | the GND strip. Connect `j11`, `l11`, `o11` with wire |

This figure has not been built and checked (as the WARNING at the top of the exercise says). The frequency is 4 kHz or less and the voltage 3.3 V or less, so it is within the range of a perfboard.

## Graphs and spectra of the measured values

The instrument is the Analog Discovery 3 (AD3). As in Fig. 2, connect the Scope 1+ (orange) to `a14` in column 14 of ADC0 (GP26), and 1− (black) to column 16 of the top − rail (in Fig. 2b, the orange dot `n17` and the black dot `o11`).

### Frequency response of the front end

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/graph/08-mcu-1.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 Frequency response of the ADC front end (calc.)
x: Frequency Hz log 10..10k
y: Gain dB -40..0
lines:
  Front-end gain dB: 20*log10(0.5238 * (x/7.58)/sqrt(1+(x/7.58)^2) / sqrt(1+(x/3038)^2))
notes:
  - mark 440
  - mark 880
  - mark 4k
```

</details>

### Waveform at the ADC input

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/scope/08-mcu-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Largest ADC input swing (fits 0 to 3.3 V)
time: 1ms/div
trigger: ch1 rising 1.65V
ch1: {wave: sine 440Hz 1.5V offset 1.65V, range: 500mV/div, position: -3.3div}
measure: [vpp, avg, freq]
cursors: [0, 568us]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/scope/08-mcu-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 440 Hz 0.1 s burst (AC part of ADC input)
time: 20ms/div
trigger: ch1 rising 0V
ch1: {wave: "= 26mV * sin(2 * pi * 440Hz * t) * (step(t + 50ms) - step(t - 50ms))", range: 20mV/div}
measure: [vpp, freq]
```

</details>

### Result of the 512-point FFT

In the spectrum fence, the AD3 samples at 2.56 times the end of the sweep, and the number of samples is fixed at 1024 points or more.
That does not match the 8 kHz and 512 points of the Pico 2 (8 kHz needs a sweep end of 3.125 kHz, and 512 points is not possible).
So the FFT result that the Pico 2 program puts out is drawn with the graph fence. The window is Hann, and the vertical axis is relative, with the 440 Hz peak at 0 dB.
**These are values calculated from ideal sine waves, not measured**, and anything below −60 dB is clipped at −60 dB.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/graph/08-mcu-2.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 6 512-point FFT result (8 kHz, Hann window, calc.)
x: Frequency Hz 300..1000
y: Level dB -60..0
lines:
  440 Hz tone dB:
    - 312.5 -60.0
    - 328.125 -60.0
    - 343.75 -60.0
    - 359.375 -59.0
    - 375 -53.1
    - 390.625 -45.5
    - 406.25 -34.3
    - 421.875 -8.2
    - 437.5 0.0
    - 453.125 -4.0
    - 468.75 -28.8
    - 484.375 -41.9
    - 500 -50.2
    - 515.625 -56.3
    - 531.25 -60.0
    - 546.875 -60.0
    - 562.5 -60.0
    - 578.125 -60.0
    - 593.75 -60.0
    - 609.375 -60.0
    - 625 -60.0
    - 640.625 -60.0
    - 656.25 -60.0
    - 671.875 -60.0
    - 687.5 -60.0
    - 703.125 -60.0
    - 718.75 -60.0
    - 734.375 -60.0
    - 750 -60.0
    - 765.625 -60.0
    - 781.25 -60.0
    - 796.875 -60.0
    - 812.5 -60.0
    - 828.125 -60.0
    - 843.75 -60.0
    - 859.375 -60.0
    - 875 -60.0
    - 890.625 -60.0
    - 906.25 -60.0
    - 921.875 -60.0
    - 937.5 -60.0
    - 953.125 -60.0
    - 968.75 -60.0
    - 984.375 -60.0
    - 1000 -60.0
  880 Hz tone dB:
    - 312.5 -60.0
    - 328.125 -60.0
    - 343.75 -60.0
    - 359.375 -60.0
    - 375 -60.0
    - 390.625 -60.0
    - 406.25 -60.0
    - 421.875 -60.0
    - 437.5 -60.0
    - 453.125 -60.0
    - 468.75 -60.0
    - 484.375 -60.0
    - 500 -60.0
    - 515.625 -60.0
    - 531.25 -60.0
    - 546.875 -60.0
    - 562.5 -60.0
    - 578.125 -60.0
    - 593.75 -60.0
    - 609.375 -60.0
    - 625 -60.0
    - 640.625 -60.0
    - 656.25 -60.0
    - 671.875 -60.0
    - 687.5 -60.0
    - 703.125 -60.0
    - 718.75 -60.0
    - 734.375 -60.0
    - 750 -60.0
    - 765.625 -60.0
    - 781.25 -59.3
    - 796.875 -54.6
    - 812.5 -49.0
    - 828.125 -41.8
    - 843.75 -31.4
    - 859.375 -11.0
    - 875 -0.4
    - 890.625 -2.5
    - 906.25 -20.9
    - 921.875 -35.5
    - 937.5 -44.4
    - 953.125 -50.9
    - 968.75 -56.0
    - 984.375 -60.0
    - 1000 -60.0
notes:
  - mark 437.5
  - mark 875
```

</details>

## Values to check

Values compared with the readings of check.

| Item | Value to check | Basis |
| --- | --- | --- |
| gain at 440 Hz | −5.71 dB | Fig. 3 |
| gain at 880 Hz | −5.97 dB | Fig. 3 |
| gain at 4 kHz (Nyquist) | −9.98 dB | Fig. 3. With a single low-pass, it does not fall enough above 4 kHz |
| DC at the ADC input | 1.65 V | Avg of Fig. 4 |
| upper and lower limits of the ADC input | 0.15 V to 3.15 V (3.00 Vpp) | Fig. 4. The limit that fits within 0 to 3.3 V |
| AC part of the warning tone | 52.0 mVpp (assuming 50 mV at the detector output) | Fig. 5. About 64 times one ADC step (3.3 V / 4096 = 0.81 mV) |
| burst | about 0.1 seconds, 440 Hz | Fig. 5. About 1.6 times the FFT window (64 ms) |
| FFT peak (440 Hz tone) | bin 28 (437.5 Hz) at 0 dB, bins 27 and 29 at −8.2 and −4.0 dB | Fig. 6 |
| FFT peak (880 Hz tone) | bin 56 (875 Hz) at −0.4 dB, bins 55 and 57 at −11.0 and −2.5 dB | Fig. 6 |

- The 50 mV at the detector output is an assumed value from 02-radio.md; the actual size changes with the received signal. If it is too small, amplify it with an op amp
- The window is 64 ms against the 0.1 seconds of the warning tone, so advancing the window 32 ms at a time puts the peak in several windows
- In real operation the ADC reading carries 440 Hz centered on 1.65 V (around 2048). The program subtracts the average before the FFT

## Verification with LTspice

`sim/08-mcu.cir` runs an AC analysis of the AC coupling, bias and low-pass (Fig. 2). The FFT is out of scope for SPICE, and only the arithmetic of the bins was checked.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| gain at 440 Hz | −5.71 dB | −5.73 dB | Agrees |
| gain at 880 Hz | −5.97 dB | −5.99 dB | Agrees |
| gain at 4 kHz | −9.98 dB | −9.99 dB | Agrees |
| high-pass corner (−3 dB from midband) | about 7.6 Hz | 7.6 Hz | Agrees |
| low-pass corner | about 3.04 kHz | 3.02 kHz | Agrees |
| fraction passed (midband) | 0.524 (−5.6 dB) | 0.524 (−5.6 dB) | Agrees |
| FFT bins (8 kHz / 512 = 15.6 Hz) | 440 Hz is bin 28, 880 Hz is bin 56 | 28.2, 56.3 | Agrees |

</details>

## Sources

Original work. See also: [Raspberry Pi Pico 2 datasheet](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf),
[RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf),
[Raspberry Pi Pico-series C/C++ SDK](https://datasheets.raspberrypi.com/pico/raspberry-pi-pico-c-sdk.pdf),
[MicroPython quick reference for the RP2](https://docs.micropython.org/en/latest/rp2/quickref.html),
[Fast Fourier transform (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/高速フーリエ変換).
