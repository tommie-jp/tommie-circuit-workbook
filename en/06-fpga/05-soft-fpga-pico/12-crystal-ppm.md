---
book: fpga
chapter: 5
id: 5-12
title: Measuring crystal accuracy — output 1 Hz and read the ppm with the AD3
tier: 100
source: 自作
board: BB
device: PICO
ja: 936d94125f5161e47083ff6db4b50a8b3929072e
---

# 5-12 Measuring crystal accuracy — output 1 Hz and read the ppm with the AD3

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program is the same `.uf2` as 5-11. Its build was checked, but it has not been written to a board and run.
> The offset (ppm) of the Pico 2 crystal has **not been measured**. The ppm-to-seconds figures in the tables are calculated values. Fill in the blanks of "Values to check" after measuring.

The PWM of 5-11 counts the system clock made from the Pico 2 crystal. So the **average frequency of the Soft-FPGA clock is exactly the accuracy of the crystal**.
If the crystal is 20 ppm fast, the clock is also 20 ppm fast. ppm means parts per million; 20 ppm is an offset of 20 µs per second.

In this exercise the program of 5-11 makes a 1 Hz signal, the Logic of the AD3 measures it for a long time, and the crystal offset comes out in ppm.
From that we also calculate how many seconds a clock built on it would drift per day (compared with the FPGA in the clock of 12-4).

## Making 1 Hz

PWM alone cannot make 1 Hz (the lowest in 5-11 is about 8.98 Hz). So **`blink` of 2-7 is run on a 1 kHz clock**.
`blink` is built with `CLK_HZ = 1000` and `led` toggles every 500 clocks, so the period of `led` is exactly 1000 clocks.

```text
PWM:  150 MHz ÷ (3 × 50 000) = 1 kHz  (divides evenly, error 0)
blink: 1000 clocks ÷ 1 kHz = 1 s      (period of led)
```

The interrupt comes each time the PWM counter makes one turn. Even if the interrupt is late, **the counter does not accumulate the delay**
(the counter sets the next period). The average over 1000 counts depends only on the crystal and the PLL.

| Decision | Content |
| --- | --- |
| Clock | 1 kHz. The PWM hardware outputs it on GP16 |
| Circuit | `blink` of 2-7 (`CLK_HZ = 1000`). `led` is 1 Hz |
| Signal measured | Copy of `led` (GP18, DIO2 of the AD3). The LED (GP5) has the same value and blinks once a second, 0.5 s on and 0.5 s off |
| Reference signal | CLK (GP16, DIO0). Stays at 1 kHz. With a long window it fills in solid, so it is not looked at |

The program is the same as 5-11. Start with **SW1 ON, SW2 ON, SW3 OFF, SW4 ON** (1 kHz and `blink`).

## Equations for the crystal offset

The quantity measured is the time T (seconds) from one rising edge of `led` to the rising edge N periods later. The design value is N seconds.

```text
offset [ppm]       = (T − N) ÷ N × 1 000 000
drift per day [s]  = offset [ppm] × 86 400 ÷ 1 000 000 = offset [ppm] × 0.0864
```

ppm and drift per day (calculated values):

| Offset | Drift per day | Drift per hour |
| --- | --- | --- |
| 1 ppm | 0.0864 s | 3.6 ms |
| 5 ppm | 0.432 s | 18 ms |
| 10 ppm | 0.864 s | 36 ms |
| 20 ppm | 1.73 s | 72 ms |
| 50 ppm | 4.32 s | 180 ms |
| 100 ppm | 8.64 s | 360 ms |
| 200 ppm | 17.3 s | 720 ms |

## Limits of the measuring side

**What is measured is the offset against the time base of the AD3.** The AD3 also has its own time reference (oscillator), and its accuracy may be of the same order as the Pico 2.
This method gives the **difference** between two crystals. Read the result as "the Pico 2 offset" only after checking the accuracy of the AD3 time reference in Digilent's documents
(this exercise has not checked it). A positive offset means one second of the Pico 2 is longer than one second of the AD3.

The other limit is **the resolution set by the capture length**. Time can be read only in steps of one sample.

```text
resolution [ppm] = step ÷ measuring time × 1 000 000
```

| Capture | Step | Measuring time (N periods) | Resolution (calculated value) |
| --- | --- | --- | --- |
| One capture of 32 768 samples | 1 ms (sampled at 1 kHz) | 32 s (N = 32) | about 31 ppm |
| One capture of 32 768 samples | 10 ms (100 Hz) | 327 s (N = 327) | about 31 ppm |
| Long with Record | 1 ms | 100 s (N = 100) | 10 ppm |
| Long with Record | 1 ms | 1000 s (N = 1000) | 1 ppm |
| Long with Record | 0.1 ms (10 kHz) | 1000 s (N = 1000) | 0.1 ppm |

- One capture (32 768 samples) cannot read finer than about 31 ppm (= 1 ÷ 32 768) at any sample rate.
  If the crystal offset is smaller than that, all you can say is "within ±31 ppm"
- To see finer, **record for a long time**. The Scope of the AD3 has Record (02-analog-discovery/02-oscilloscope/11-record-mode.md).
  Whether Logic also has Record should be checked in the list of acquisition modes in WaveForms (this exercise has not checked it).
  If not, the copy of `led` (GP18) can be connected to CH1 of the Scope and measured there
- The longer the measurement, the more the change in room temperature enters the crystal offset. A crystal changes frequency with temperature, so do not move the board while measuring

## Schematic

Fig. 1 and Fig. 2 are the same as 5-5.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/12-crystal-ppm.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Pico 2 with 4 LEDs, a DIP switch and the AD3 Logic
parts:
  U1: pico2 8,8 mirror
  R1: resistor 13,2 15,2 330
  D1: led 15,2 17,2
  R2: resistor 13,3.2 15,3.2 330
  D2: led 15,3.2 17,3.2
  R3: resistor 13,4.4 15,4.4 330
  D3: led 15,4.4 17,4.4
  R4: resistor 13,5.6 15,5.6 330
  D4: led 15,5.6 17,5.6
  G1: ground 17.6,6.4
  G3: ground 10.2,7.6
  SW1: dip-switch4 13,10
  G2: ground 15.4,11.2
  AD:
    type: device
    at: 2,10.8
    label: AD3
    pins: [DIO5, DIO4, DIO3, DIO2, GND, DIO1, DIO0]
    turn: mirror
wires:
  - U1.GP2 -| 10,2
  - 10,2 -- 13,2
  - U1.GP3 -| 10.5,3.2
  - 10.5,3.2 -- 13,3.2
  - U1.GP4 -| 11,4.4
  - 11,4.4 -- 13,4.4
  - U1.GP5 -| 11.5,5.6
  - 11.5,5.6 -- 13,5.6
  - 17,2 -- 17.6,2 -- 17.6,3.2
  - 17,3.2 -- 17.6,3.2 -- 17.6,4.4
  - 17,4.4 -- 17.6,4.4 -- 17.6,5.6
  - 17,5.6 -- 17.6,5.6 -- 17.6,6.4
  - U1.GND8 -| 10.2,7.6
  - U1.GP10 -| 9.8,9.4
  - 9.8,9.4 |- SW1.A1
  - U1.GP11 -| 10,9.8
  - 10,9.8 |- SW1.A2
  - U1.GP12 -| 10.2,10.2
  - 10.2,10.2 |- SW1.A3
  - U1.GP13 -| 10.4,10.6
  - 10.4,10.6 |- SW1.A4
  - SW1.B1 -| 15.4,9.4
  - SW1.B2 -| 15.4,9.8
  - SW1.B3 -| 15.4,10.2
  - SW1.B4 -| 15.4,10.6
  - 15.4,9.4 -- 15.4,9.8 -- 15.4,10.2 -- 15.4,10.6 -- 15.4,11.2
  - AD.DIO5 -- U1.GP21
  - AD.DIO4 -- U1.GP20
  - AD.DIO3 -- U1.GP19
  - AD.DIO2 -- U1.GP18
  - AD.GND -- U1.GND23
  - AD.DIO1 -- U1.GP17
  - AD.DIO0 -- U1.GP16
notes:
  - text 9,12.6: GP10-GP13 use the internal pull-ups (L when ON)
style:
  pitch: 1.2
```

</details>

- The wiring is the same as 5-5. The AD3 reads GP18 (copy of `led`) on DIO2. GND is common

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/12-crystal-ppm.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 LEDs left of Pico 2, DIP switch right, AD3 on top
board: full
parts:
  U1: pico2 @ g15
  R4: resistor g3 c3 330
  D4: led b3(A) b4(K) red i=3.9mA vf=2.0V
  R3: resistor g6 c6 330
  D3: led b6(A) b7(K) red i=3.9mA vf=2.0V
  R2: resistor g9 c9 330
  D2: led b9(A) b10(K) red i=3.9mA vf=2.0V
  R1: resistor g12 c12 330
  D1: led b12(A) b13(K) red i=3.9mA vf=2.0V
  SW1: dip-switch4 @ e37 r180
  AD:
    type: device
    at: top
    label: AD3 Logic
    pins: [DIO5, DIO4, DIO3, DIO2, GND, DIO1, DIO0]
wires:
  - j22 -- -b22 black
  - -t1 -- -b1 black
  - a4 -- -t4 black
  - a7 -- -t7 black
  - a10 -- -t10 black
  - a13 -- -t13 black
  - h18 -- h12 yellow
  - i19 -- i9 yellow
  - j20 -- j6 yellow
  - j21 -- j3 yellow [v15]
  - a37 -- -t37 black
  - a38 -- -t38 black
  - a39 -- -t39 black
  - a40 -- -t40 black
  - h31 -- h37 blue
  - i30 -- i38 blue
  - j29 -- j39 blue
  - j28 -- j40 blue [v15]
  - AD.DIO5 -- a28 green
  - AD.DIO4 -- a29 green
  - AD.DIO3 -- a30 green
  - AD.DIO2 -- a31 green
  - AD.GND -- -t32 black
  - AD.DIO1 -- a33 orange
  - AD.DIO0 -- a34 white
```

</details>

- The wiring is the same as 5-5. The AD3 reads DIO2 (green, copy of `led`) and DIO0 (white, CLK)
- On the lower row the DIP switches are 4, 3, 2, 1 from the left. **The rightmost is SW1**. Turn SW1, SW2 and SW4 ON and SW3 OFF

## Parts

Same as 5-5. The supply is 3.3 V (the Pico 2 GPIO). 5 V is not applied, for the same reason as in 0-3.

## Pico 2 program

Use `clock511.cpp` of 5-11 as it is (SW1 ON, SW2 ON, SW3 OFF, SW4 ON). The working folder and the build commands are the same as 5-11.
`build/clock511.uf2` is 96 256 bytes (Verilator 5.048, Pico SDK 2.2.0). **It has not been run on hardware.**

## Instrument settings

The instrument is the Logic of the AD3.

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO2 (`led`). Sample at 1 kHz (window 32.768 s, step 1 ms) |
| Logic trigger | Rising edge of DIO2. Use a window that holds N periods after the trigger |
| Cursors | Put X1 on the trigger rising edge and X2 on the rising edge N periods later. ΔX is T |
| Long measurement | Record (the last 3 rows of the resolution table). Export the record to CSV and calculate the differences between rising-edge times |

From the CSV, `jitter.py` of 5-10 gives the minimum, maximum and average spacing of the rising edges.
The offset of the **average period** from 1 second is the ppm (equation above).

## Expected Logic screen

Fig. 3 is `led` at 1 Hz. H and L alternate every 0.5 s. ΔX is 4 periods (4 s). It is drawn with an offset of 0 (design value). On hardware, ΔX differs slightly from 4.000 s.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/12-crystal-ppm.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 led at 1 Hz, X1 to X2 is 4 periods (4 s)
device: ad3
time: 500ms/div
start: -500ms
sample: 1kHz
signals:
  MON0: dio2 edges -500ms=0 0s=1 500ms=0 1s=1 1500ms=0 2s=1 2500ms=0 3s=1 3500ms=0 4s=1 4500ms=0
cursors: [0s, 4s]
trigger: MON0 rising at 0s
```

</details>

- X1 is the trigger rising edge (0 s). X2 is the rising edge 4 periods later (4 s)
- If the 4 s reads 1 ms longer than 4.000 s, the offset is (4.001 − 4) ÷ 4 × 10⁶ = 250 ppm. One capture has a step of 1 ms, so **this reading cannot resolve finer than 250 ppm**.
  Capture longer than the window of the figure (5 s) and use more periods

## Values to check

**Not measured. Measure and fill in the blanks.** Not fixing the numbers in advance is this book's rule (the crystal accuracy is written only after it is measured).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Period of `led` (average) | difference from 1.000 s (design value): (measure and write) | The clock is set by the crystal |
| Difference between the two crystals | (measure and write) ppm | The relative offset of the Pico 2 and the AD3 |
| Measuring time and resolution | (measure and write) s, (measure and write) ppm | The resolution of the table above. Is it finer than the offset? |
| Drift per day | (measure and write) s (= ppm × 0.0864) | How far a clock built on it drifts per day |
| Spread between captures | (measure and write) ppm | Measure 3 times and see whether the results agree (including the effect of room temperature) |

This ppm is the basis for thinking in 7-6 about "how many percent of baud-rate offset is allowed".
The comparison with the FPGA crystal (the 27 MHz oscillator of the Tang Nano 9K) is in 12-4.

## Verification by simulation (including items out of scope)

This exercise has no new Verilog or `.cpp` (it uses `clock511.cpp` of 5-11). The numbers in the tables and the way `blink` makes 1 Hz were checked by calculation and a PC simulation.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| ppm and drift per day and per hour (7 rows) | 1 ppm = 0.0864 s, 3.6 ms … 200 ppm = 17.3 s, 720 ms | Same as ppm × 0.0864 s and ppm × 3.6 ms | Agrees as calculated values |
| Resolution table (5 rows) | about 31, about 31, 10, 1, 0.1 ppm | 1 ms ÷ 32 s = 31.25, 10 ms ÷ 327 s = 30.6, 1 ms ÷ 100 s = 10, 1 ms ÷ 1000 s = 1, 0.1 ms ÷ 1000 s = 0.1 ppm | Agrees as calculated values |
| Limit of one capture | 1 ÷ 32 768 = about 31 ppm | 30.5 ppm | Agrees |
| Example of 250 ppm | reading 4.001 s gives 250 ppm | (4.001 − 4) ÷ 4 = 250 ppm | Agrees |
| Period of `blink` | 1000 clocks at 1 kHz = 1 s | In the PC test of 5-7 the LED toggles every 500 clocks (period 1000 clocks) | Agrees |
| 1 kHz PWM | 150 MHz ÷ (3 × 50 000) = 1 kHz | As in the table of 5-11 (`div` = 3, `wrap` = 49 999) | Agrees |

Not verified:

- The measured crystal offset and the difference from the AD3 time reference (hardware). Whether Logic has Record has not been checked either (the text also says it has not been checked)

## Sources

Original work. The relation between crystal offset and clock drift (ppm and seconds) is by calculation. The PWM settings are from 5-11. The Logic and Record of the AD3 are in 0-4 and 02-analog-discovery/02-oscilloscope/11-record-mode.md.

See also: [Crystal oscillator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/水晶振動子), [ppm (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ppm)
