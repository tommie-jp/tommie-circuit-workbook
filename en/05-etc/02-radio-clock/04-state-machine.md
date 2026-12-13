---
book: etc
chapter: 2
id: 2-4
title: State machine for the time signal — count 440 Hz three times and give the on-the-hour pulse at 880 Hz
tier: 300
source: 自作
board: —
ja: 7bdaad2d001a2298774d935742abf755e86ff75e
---

# 2-4 State machine for the time signal — count 440 Hz three times and give the on-the-hour pulse at 880 Hz

> [!WARNING]
> **The circuit of this exercise has not yet been verified with a real circuit.** The schematics were compared through the check netlist, but have not been built and checked (the wiring diagrams are in 2-9). The numbers (timing) were also made by calculation and simulation, and it is not certain that they work correctly.

In the whole project, this is ③ state machine of [01-block.md](01-block.md). When T880 comes after T440 has come three times one second apart,
it puts out one on-the-hour pulse.

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/plantuml/04-state-machine-1.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
top to bottom direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "T440 / T880\n(from 2-3, asynchronous H / L)" as IN #FDECEA
rectangle "Synchronization and edge detection\nsample at 8 Hz and turn the rising edges\ninto one-clock pulses E440 / E880" as SYNC #E6F4EA
rectangle "Interval timer\n4 bits counting 8 Hz\nrestarts at every E440\nmakes the window W (time to wait for the next tone)\nand the timeout TO" as TMR #E6F4EA
rectangle "State register ST\n2 bits, 0 to 3\nmoved by E440 / E880 / W / TO" as FSM #E6F4EA
rectangle "Output\nE880 and W during S3" as OUT #E6F4EA
rectangle "On-the-hour pulse\n(one H pulse)" as PULSE #FFF8E1
rectangle "8 Hz clock\n(divider of 2-5)" as CLK #F3E5F5

IN --> SYNC
CLK --> SYNC
CLK --> TMR
CLK --> FSM
SYNC --> TMR : E440
SYNC --> FSM : E440 / E880
TMR --> FSM : W (window) / TO (timeout)
FSM --> OUT : ST
SYNC --> OUT : E880
TMR --> OUT : W (window)
OUT --> PULSE
@enduml
```

</details>

The inputs are T440 and T880 of [03-detect.md](03-detect.md). The output is the on-the-hour pulse that goes to [07-clock.md](07-clock.md).

The signals in the figure mean the following.

| Signal | Meaning |
| --- | --- |
| E440 | a one-clock (0.125 seconds) pulse telling that a 440 Hz tone has **started** |
| E880 | a one-clock pulse telling that an 880 Hz tone has **started** |
| **W (window)** | **a signal that is H only during "the time when the next tone may come".** The warning tones of the time signal are one second apart, so it is H only for about 1 second (0.875 to 1.125 seconds) after the previous E440. A tone that comes outside this time is taken as not being in the order of the time signal |
| TO (timeout) | goes H when the next tone has not come after waiting about 1.25 seconds from the previous E440. Returns the state to waiting (S0) |
| ST (state) | a number from 0 to 3. Remembers how many warning tones have been heard so far (S0 to S3) |

W is the mechanism that keeps "noise or another sound from being mistaken for the time signal", and it serves as **the ruler that measures the one-second interval**. The interval timer makes W go H: it restarts at every E440, and makes W H only while the count is within a set range.

## Design policy

This circuit **replaces time with states and numbers**. To measure one second, it counts a clock of fixed period instead of using a one-second monostable circuit.

- **The clock is 8 Hz**. It is taken from the middle of the clock divider of 2-5 (32.768 kHz ÷ 4096) (Q12 of the CD4040). One clock is 0.125 seconds
- **T440 and T880 change independently of the clock**. A D flip-flop samples them in step with 8 Hz, a second stage delays them once more, and only the rising edges become one-clock pulses (E440, E880)
- **The interval timer** is a 4-bit counter counting 8 Hz. It **loads the value 2** at every E440, and looks at the count until the next E440 (how many 0.125 seconds)
- **Window W**: the interval of the warning tones of the time signal is 1 second (8 clocks). Sampling shifts it by ±1 clock, so only an interval of 7 to 9 clocks (0.875 to 1.125 seconds) is accepted as in order. In timer values, that is 8, 9 and 10 (starting from 2 means fewer gates for the check)
- **Timeout TO**: when the count reaches 11 (an interval of 10 clocks or more), the order is taken as broken and the state returns to S0
- **The state ST** is 2 bits, 0 to 3 (S0 to S3)

## How the states move

| State | Meaning |
| --- | --- |
| S0 | waiting |
| S1 | heard the warning tone (440 Hz) once |
| S2 | heard it twice |
| S3 | heard it three times. Waits for 880 Hz |

| Event | Condition | Action |
| --- | --- | --- |
| E440 | the state is S1 or S2, and **W is H** (inside the window) | advance the state by one. Restart the timer from 2 |
| E440 | the state is S3 | **return the state to S0** (a fourth 440 Hz is not in the order of the time signal) |
| E440 | anything other than the above: the state is S0, or S1 or S2 with **W L** (outside the window) | set the state to S1 (count again). Restart the timer from 2 |
| E880 | the state is S3, and **W is H** (inside the window) | **put out the on-the-hour pulse. Return the state to S0** |
| E880 | anything other than the above: the state is not S3, or **W is L** (outside the window) | return the state to S0 |
| timeout TO | the timer count is 11 | return the state to S0 |
| power-on | — | set the state to S0 |

**"Outside the window" means "not W" (the negation of W, when W is L).** The state diagram writes "not W", and the text calls it "outside the window". While W is H is "inside the window"; everything else is "outside the window".

| Phrase | Meaning | Value of W |
| --- | --- | --- |
| inside the window (W) | about 1 second (0.875 to 1.125 seconds) after the previous tone | H |
| outside the window (not W) | too early (before 0.875 seconds) or too late (after 1.125 seconds) | L |

An E440 outside the window sets **S1 (count again)**, not S0. This is so that the real time signal can still be caught when a noise tone has come first. But an E440 that comes in S3 is a tone out of order, so it returns to S0.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/plantuml/04-state-machine-2.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
hide empty description
[*] --> S0
S0 --> S1 : E440
S1 --> S2 : E440 and W
S2 --> S3 : E440 and W
S3 --> S0 : E880 and W\n(on-the-hour pulse)
S1 --> S1 : E440 and not W\n(outside the window)
S2 --> S1 : E440 and not W\n(outside the window)
S1 --> S0 : TO, or E880
S2 --> S0 : TO, or E880
S3 --> S0 : TO, E440, or\nE880 and not W (outside the window)
@enduml
```

</details>

## Timing (calculated from the design)

What happens when an ordinary time signal comes in was **calculated** from the design. 440 Hz rises at 0.04, 1.04 and 2.04 seconds, and 880 Hz rises at 3.04 seconds. These are not waveforms from hardware. TM is the count of the interval timer, ST the state.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/logic/04-state-machine-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 Three 440 Hz, then 880 Hz, pulse (calc.)
device: ad3
window: 4s
sample: 1kHz
signals:
  CLK: dio0 clock 8Hz
  T440: dio1 edges 0s=0 40ms=1 240ms=0 1.04s=1 1.24s=0 2.04s=1 2.24s=0
  T880: dio2 edges 0s=0 3.04s=1
  TM: dio3..dio6 counter on CLK rising sequence 1 2 2 3 4 5 6 7 8 9 2 3 4 5 6 7 8 9 2 3 4 5 6 7 8 9 10 11 12 13 14 15 0
  ST: dio7..dio8 counter on CLK rising sequence 0 0 1 1 1 1 1 1 1 1 2 2 2 2 2 2 2 2 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0
  OUT: dio9 edges 0s=0 3.125s=1 3.25s=0
buses:
  Timer: TM3..TM0 dec
  State: ST1..ST0 dec
cursors: [1.09375s, 3.21875s]
```

</details>

- At the first E440 (0.125 to 0.25 seconds) ST becomes 1 and the timer starts counting from 2. The second and third go the same way at the same interval (the timer counts up to 9, then the next E440), and **ST becomes 3 (2.25 seconds)**
- Cursor X1 (1.094 seconds) is between the first and second E440 (Timer 8, State 1). X2 (3.219 seconds) is during E880 (Timer 9, State 3, OUT H)
- The E880 of 880 Hz (3.125 to 3.25 seconds) comes while ST = 3, inside the window (timer 9), so **a one-clock (0.125 seconds) pulse appears on OUT and ST returns to 0 (3.25 seconds)**

### What happens when the order breaks

Besides the correct time signal, look at the cases where **no pulse must be put out**. All are calculated, not waveforms from hardware.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/logic/04-state-machine-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Four 440 Hz tones, no pulse (calc.)
device: ad3
window: 5s
sample: 1kHz
signals:
  CLK: dio0 clock 8Hz
  T440: dio1 edges 0s=0 40ms=1 240ms=0 1.04s=1 1.24s=0 2.04s=1 2.24s=0 3.04s=1 3.24s=0
  T880: dio2 edges 0s=0 4.04s=1
  TM: dio3..dio6 counter on CLK rising sequence 1 2 2 3 4 5 6 7 8 9 2 3 4 5 6 7 8 9 2 3 4 5 6 7 8 9 2 3 4 5 6 7 8 9 10 11 12 13 14 15 0
  ST: dio7..dio8 counter on CLK rising sequence 0 0 1 1 1 1 1 1 1 1 2 2 2 2 2 2 2 2 3 3 3 3 3 3 3 3 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
  OUT: dio9 low
buses:
  Timer: TM3..TM0 dec
  State: ST1..ST0 dec
cursors: [3.1875s, 4.1875s]
```

</details>

When 440 Hz comes four times in a row, the state returns to waiting at the fourth, and no on-the-hour pulse is put out.

| Where to look | Reading | Meaning |
| --- | --- | --- |
| cursor X1 (3.1875 seconds) | Timer 9, State 3, T440 H | the fourth 440 Hz has come. Still in S3 |
| changes of State | 0 → 1 (0.25 seconds), 2 (1.25 seconds), 3 (2.25 seconds), 0 (3.25 seconds) | returns to S0 at the clock after the fourth E440 |
| cursor X2 (4.1875 seconds) | Timer 9, State 0, T880 H, OUT 0 | when 880 Hz comes the state is S0, so no pulse |
| changes of OUT | 0 | no on-the-hour pulse |

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/logic/04-state-machine-3.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 2nd tone 1.5 s late, recount (calc.)
device: ad3
window: 4.5s
sample: 1kHz
signals:
  CLK: dio0 clock 8Hz
  T440: dio1 edges 0s=0 40ms=1 240ms=0 1.54s=1 1.74s=0 2.54s=1 2.74s=0
  T880: dio2 edges 0s=0 3.54s=1 3.74s=0
  TM: dio3..dio6 counter on CLK rising sequence 1 2 2 3 4 5 6 7 8 9 10 11 12 13 2 3 4 5 6 7 8 9 2 3 4 5 6 7 8 9 10 11 12 13 14 15 0
  ST: dio7..dio8 counter on CLK rising sequence 0 0 1 1 1 1 1 1 1 1 1 1 0 0 1 1 1 1 1 1 1 1 2 2 2 2 2 2 2 2 0 0 0 0 0 0 0
  OUT: dio9 low
buses:
  Timer: TM3..TM0 dec
  State: ST1..ST0 dec
cursors: [1.4375s, 3.6875s]
```

</details>

When the second tone is 1.5 seconds late, the timeout returns the state and counting starts again.

| Where to look | Reading | Meaning |
| --- | --- | --- |
| cursor X1 (1.4375 seconds) | Timer 11, State 1 | waited 11 clocks after the first tone. The instant of the timeout (TO) |
| changes of State | 1 (0.25 seconds), 0 (1.5 seconds), 1 (1.75 seconds), 2 (2.75 seconds), 0 (3.75 seconds) | the timeout returns to S0, and counting starts again in S1 from the late tone |
| cursor X2 (3.6875 seconds) | Timer 9, State 2, T880 H, OUT 0 | 880 Hz came in the middle of recounting (S2), so no pulse |
| changes of OUT | 0 | no on-the-hour pulse |

These two cases correspond to the rows of four 440 Hz tones and of tones with long intervals in the next section, "Numerical simulation".

**Caution:** This calculation takes T440 as H for about 0.2 seconds. In the calculation of [03-detect.md](03-detect.md),
T440 stays H for about 0.11 seconds for a tone of about 0.1 seconds, shorter than the 8 Hz sampling period (0.125 seconds).
If the sampling instant falls outside H, the tone is missed. Revise R<sub>p</sub> or TH of 2-3 to make H well longer than 0.125 seconds before use.

## Numerical simulation

This design was checked with a program (Python) that imitates the action of the flip-flops and counters. **It was not measured on a built circuit.**

| What was checked | Result |
| --- | --- |
| 25 cases with the phase at which the time signal comes shifted (0 to 0.125 seconds) | exactly one on-the-hour pulse every time |
| the four rising edges shifted by ±30 ms from the one-second positions (4000 runs) | 0 failures |
| the same, shifted by ±100 ms (4000 runs) | 270 failures (about 6.8 %) |
| three 440 Hz tones at intervals of 0.5, 0.6, 0.7, 1.3, 1.5 and 2 seconds, then 880 Hz (500 runs each) | no on-the-hour pulse (all 500 runs) |
| 440 Hz **four times** one second apart, then 880 Hz (500 runs) | no on-the-hour pulse (all 500 runs) |

- The window allows only up to ±1 clock (±125 ms), so when the rising edges shift by ±100 ms or more, together with the sampling shift they can fall outside
- The interval of the broadcast time signal is exactly one second, so normally the problem is the spread of the detection delay on the receiver side (tens of ms)

## Schematic

The circuit is split into **four units**. Each unit has at most four ICs, a size that fits on one full-size breadboard (the perfboard sizes are given in "Wiring diagram" of 2-9). Between units, terminals with the same name are joined by wires.

| Unit | Role | ICs | Inputs | Outputs |
| --- | --- | --- | --- | --- |
| 1 synchronization and edge detection | sample T440 and T880 at 8 Hz and turn the rising edges into one-clock pulses | U5, U6 (74HC74), U7 (74HC04), U8 (74HC08) | T440, T880, CLK | E440, NE440 (inverse of E440), E880 |
| 2 interval timer and window | count from one E440 to the next at 8 Hz, and make the window W and the timeout TO | U9 (74HC163), U10 (74HC08), U11 (74HC02) | NE440, CLK | W, TO |
| 3 conditions that move the state | make the commands to the state register from the events and the window | U12 (74HC86), U13 (74HC08), U14 (74HC32), U15 (74HC02) | QA, QB, S3, W, TO, NE440, E440, E880, PON | LOADN, EN, CLRN |
| 4 state register and output | hold the state ST (QA, QB) and put out the on-the-hour pulse OUT | U16 (74HC163), U17 (74HC08) | LOADN, EN, CLRN, CLK, E880, W | QA, QB, S3, OUT |

- CLK is the 8 Hz clock (made in [05-oscillator.md](05-oscillator.md)); PON is a signal that is H at power-on (the power-on reset of [07-clock.md](07-clock.md))
- NE440, LOADN and CLRN are **active low** signals (N marks the inversion)
- All the ICs run on 5 V. The supply pins of the ICs (PIN 14 of the 74HC74, 74HC08 and so on, PIN 16 of the 74HC163) go to +5 V, the GND pins (PIN 7, PIN 8 of the 74HC163) to GND
- For the gate pins, the figures give the numbers of the gates used in the 74HC74, 74HC04, 74HC08, 74HC86, 74HC32 and 74HC02 (connect the inputs of unused gates to GND)

### Unit 1: synchronization and edge detection

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/04-state-machine-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 4 Synchronization and edge detection (unit 1)
parts:
  T440: port 2,4
  T880: port 2,10
  CLK: port 2,6
  U5A:
    type: ic3
    at: 7,4
    label: 74HC74
    pins: [D, CLK, Q]
  U5B:
    type: ic3
    at: 15,4
    label: 74HC74
    pins: [D, CLK, Q]
  U6A:
    type: ic3
    at: 7,10
    label: 74HC74
    pins: [D, CLK, Q]
  U6B:
    type: ic3
    at: 15,10
    label: 74HC74
    pins: [D, CLK, Q]
  U7A: not 20,4
  U8A: and 25,4
  U7C: not 30,4
  U7B: not 20,10
  U8B: and 25,10
  E440: port 33,2
  NE440: port 37,4
  E880: port 33,10
wires:
  - 2,4 -- U5A.D
  - U5A.Q -- 11,4 -- U5B.D
  - 11,4 -- 11,2 -- 23,2
  - 23,2 |- U8A.a
  - U5B.Q -- U7A.in
  - U7A.out -| U8A.b
  - U8A.out -- 28,4 -- U7C.in
  - 28,4 -- 28,2 -- 33,2
  - U7C.out -- 37,4
  - 2,10 -- U6A.D
  - U6A.Q -- 11,10 -- U6B.D
  - 11,10 -- 11,8 -- 23,8
  - 23,8 |- U8B.a
  - U6B.Q -- U7B.in
  - U7B.out -| U8B.b
  - U8B.out -- 33,10
  - 2,6 -- 4,6 -- 7,6 -- 15,6
  - U5A.CLK -- 7,6
  - U5B.CLK -- 15,6
  - 4,6 -- 4,12 -- 7,12 -- 15,12
  - U6A.CLK -- 7,12
  - U6B.CLK -- 15,12
notes:
  - text 19.4,3.6 tiny center: "1"
  - text 20.6,3.6 tiny center: "2"
  - text 24.1,3.5 tiny center: "1"
  - text 24.1,4.6 tiny center: "2"
  - text 25.7,3.6 tiny center: "3"
  - text 29.4,3.6 tiny center: "5"
  - text 30.6,3.6 tiny center: "6"
  - text 19.4,9.6 tiny center: "3"
  - text 20.6,9.6 tiny center: "4"
  - text 24.1,9.4 tiny center: "4"
  - text 24.1,10.6 tiny center: "5"
  - text 25.7,9.6 tiny center: "6"
  - text 5.7,3.6 tiny center: "2"
  - text 8.3,3.6 tiny center: "5"
  - text 7.3,4.9 tiny center: "3"
  - text 13.7,3.6 tiny center: "12"
  - text 16.3,3.6 tiny center: "9"
  - text 15.3,4.9 tiny center: "11"
  - text 5.7,9.6 tiny center: "2"
  - text 8.3,9.6 tiny center: "5"
  - text 7.3,10.9 tiny center: "3"
  - text 13.7,9.6 tiny center: "12"
  - text 16.3,9.6 tiny center: "9"
  - text 15.3,10.9 tiny center: "11"
  - text 2,1 small left: Two 74HC74. PIN 14 +5V, PIN 7 GND, PIN 1, 4, 10, 13 +5V
style:
  pitch: 1
```

</details>

- T440 and T880 change independently of the clock. Two stages of D flip-flops (U5A→U5B, U6A→U6B) bring them in step with 8 Hz, and the **difference** between the output of the first stage (T4s) and the output of the second stage (T4d) finds the rising edge
- E440 is T4s and "the inverse of T4d", a one-clock H pulse. NE440 is its inverse, used by units 2 and 3

### Unit 2: interval timer and window

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/04-state-machine-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 5 Interval timer and window (unit 2)
parts:
  NE440: port 3,1
  CLK: port 3,6.5
  U9: ic 10,5 74HC163
  VCC1: vcc 10,2 5V
  GND1: ground 10,8
  U10A: and 20,4
  U11A: nor 26,5
  U10C: and 32,3
  U10B: and 32,7
  W: port 38,7
  TO: port 38,3
wires:
  - 3,1 -| U9.LOAD
  - 3,6.5 |- U9.CLK
  - U9.VCC |- 10,2
  - U9.CLR |- 10,2
  - U9.GND |- 10,8
  - U9.A |- 5,3.5
  - U9.B |- 5,4
  - U9.C |- 5,4.5
  - U9.D |- 5,5
  - U9.ENP |- 5,5.5
  - U9.ENT |- 5,6
  - U9.QA |- U10A.a
  - U9.QB -| U10A.b
  - U10A.out -- 23,4
  - 23,4 -| U11A.a
  - U9.QC |- 24,5 -| U11A.b
  - 23,4 -- 28,4 -- 28,3
  - 28,3 |- U10C.a
  - U9.QD |- 30,5.5
  - 30,5.5 |- U10C.b
  - 30,5.5 |- U10B.a
  - U11A.out -- 28,5 |- U10B.b
  - U10C.out -- 38,3
  - U10B.out -- 38,7
notes:
  - text 4,3.5 tiny right: GND
  - text 4,4 tiny right: +5V
  - text 4,4.5 tiny right: GND
  - text 4,5 tiny right: GND
  - text 4,5.5 tiny right: +5V
  - text 4,6 tiny right: +5V
  - text 3,9 small left: Only B is +5V, so each E440 loads the value 2
  - text 18.9,3.5 tiny center: "1"
  - text 18.9,4.6 tiny center: "2"
  - text 20.7,3.6 tiny center: "3"
  - text 30.9,2.4 tiny center: "9"
  - text 30.9,3.6 tiny center: "10"
  - text 32.7,2.6 tiny center: "8"
  - text 30.9,6.5 tiny center: "4"
  - text 30.9,7.6 tiny center: "5"
  - text 32.7,6.6 tiny center: "6"
  - text 24.9,4.5 tiny center: "2"
  - text 24.9,5.6 tiny center: "3"
  - text 26.7,4.6 tiny center: "1"
style:
  grid: on
  pitch: 1
```

</details>

- The 74HC163 (U9) is a 4-bit counter. LOAD is active low (NE440 goes in). **At the rising clock edge of E440 it loads the data inputs (B = 1, A, C, D = 0, that is, the value 2)**. At other times it counts 8 Hz
- m = QA and QB (U10A). k = neither QC nor m (U11A). **W = QD and k** (U10B). W is H when the count is 8, 9 or 10
- **TO = m and QD** (U10C). It goes H when the count reaches 11

### Unit 3: conditions that move the state

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/04-state-machine-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 6 Conditions that move the state (unit 3)
parts:
  W: port 2,1
  QA: port 2,2
  QB: port 2,4
  NE440: port 2,5
  E440: port 2,7
  E880: port 2,10
  TO: port 2,12
  S3: port 2,14
  PON: port 2,17
  U12A: xor 9,3
  U13A: and 18,3
  U14A: or 26,6
  U13B: and 26,8
  U14B: or 9,11
  U13C: and 14,15
  U14C: or 21,13
  U15A: nor 27,17
  LOADN: port 31,6
  EN: port 31,8
  CLRN: port 31,17
wires:
  - 2,2 |- U12A.a
  - 2,4 |- U12A.b
  - U12A.out -- 12,3 -| U13A.b
  - 2,1 -- 15,1 |- U13A.a
  - U13A.out -- 21,3
  - 21,3 |- U14A.b
  - 21,3 |- U13B.b
  - 2,5 |- U14A.a
  - 2,7 -- 6,7
  - 6,7 |- U13B.a
  - 6,7 |- U13C.b
  - 2,10 |- U14B.a
  - 2,12 |- U14B.b
  - U14B.out -| U14C.a
  - 2,14 |- U13C.a
  - U13C.out -- 18,15 |- U14C.b
  - U14C.out -| U15A.a
  - 2,17 |- U15A.b
  - U14A.out -- 31,6
  - U13B.out -- 31,8
  - U15A.out -- 31,17
notes:
  - text 7.8,2.4 tiny center: "1"
  - text 7.8,3.6 tiny center: "2"
  - text 9.7,2.6 tiny center: "3"
  - text 16.9,2.4 tiny center: "1"
  - text 16.9,3.6 tiny center: "2"
  - text 18.7,2.6 tiny center: "3"
  - text 24.9,5.5 tiny center: "1"
  - text 24.9,6.6 tiny center: "2"
  - text 26.7,5.6 tiny center: "3"
  - text 24.9,7.5 tiny center: "4"
  - text 24.9,8.6 tiny center: "5"
  - text 26.7,7.6 tiny center: "6"
  - text 7.8,10.4 tiny center: "4"
  - text 7.8,11.6 tiny center: "5"
  - text 9.7,10.6 tiny center: "6"
  - text 12.8,14.4 tiny center: "9"
  - text 12.8,15.6 tiny center: "10"
  - text 14.7,14.6 tiny center: "8"
  - text 19.9,12.4 tiny center: "9"
  - text 19.9,13.6 tiny center: "10"
  - text 21.7,12.6 tiny center: "8"
  - text 25.9,16.4 tiny center: "2"
  - text 25.9,17.6 tiny center: "3"
  - text 27.7,16.6 tiny center: "1"
  - text 9,19 small left: 74HC86, 74HC08, 74HC32, 74HC02 have PIN 14 +5V, PIN 7 GND
style:
  pitch: 1
```

</details>

- x = QA and QB differ (U12A) means the state is S1 or S2. ADV = W and x (U13A) means "inside the window, the state may advance by one"
- LOADN = NE440 or ADV (U14A). When L, the value 1 (S1) is loaded into the state register. It goes L only at E440 when not ADV
- EN = E440 and ADV (U13B). When H, the state register advances by one
- CLRN = NOT (E880 or TO or (S3 and E440) or PON). Made from U14B (E880 or TO), U13C (S3 and E440), U14C (OR) and U15A (NOR). When L, the state returns to 0. **S3 and E440** is an E440 that comes while the state is S3 (a fourth 440 Hz), returned to S0 as a tone out of order

### Unit 4: state register and output

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/04-state-machine-4.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 7 State register and output (unit 4)
parts:
  LOADN: port 3,1
  CLRN: port 3,2
  EN: port 3,5.5
  CLK: port 3,6.5
  U16: ic 12,5 74HC163
  GND1: ground 12,8
  U17A: and 22,4
  U17B: and 22,7
  U17C: and 32,5
  E880: port 18,7
  W: port 18,8
  OUT: port 38,5
  QA: port 38,2
  QB: port 38,9.5
  S3: port 38,3
wires:
  - 3,1 -| U16.LOAD
  - 3,2 -| U16.CLR
  - U16.VCC |- 5,3
  - U16.GND |- 12,8
  - 3,6.5 -| U16.CLK
  - 3,5.5 -- 7,5.5
  - 7,5.5 |- U16.ENP
  - 7,5.5 |- U16.ENT
  - U16.A |- 5,3.5
  - U16.B |- 5,4
  - U16.C |- 5,4.5
  - U16.D |- 5,5
  - U16.QA |- 16,4
  - 16,4 |- U17A.a
  - 16,4 -- 16,2 -- 38,2
  - U16.QB |- 16,4.5
  - 16,4.5 -| U17A.b
  - 16,4.5 -- 16,9.5 -- 38,9.5
  - 18,7 |- U17B.a
  - 18,8 |- U17B.b
  - U17A.out -- 24,4
  - 24,4 -- 28,4 |- U17C.a
  - 24,4 -- 24,3 -- 38,3
  - U17B.out -- 28,7 |- U17C.b
  - U17C.out -- 38,5
notes:
  - text 4,3.5 tiny right: +5V
  - text 4,4 tiny right: GND
  - text 4,4.5 tiny right: GND
  - text 4,5 tiny right: GND
  - text 4,3 tiny right: +5V
  - text 3,11 small left: 74HC163 loads the value 1 at each E440 (only A is +5V)
  - text 20.9,3.5 tiny center: "1"
  - text 20.9,4.6 tiny center: "2"
  - text 22.7,3.6 tiny center: "3"
  - text 20.9,6.5 tiny center: "4"
  - text 20.9,7.6 tiny center: "5"
  - text 22.7,6.6 tiny center: "6"
  - text 30.9,4.5 tiny center: "9"
  - text 30.9,5.6 tiny center: "10"
  - text 32.7,4.6 tiny center: "8"
  - text 9,10 small left: 74HC08 has PIN 14 +5V, PIN 7 GND
style:
  grid: on
  pitch: 1
```

</details>

- The 74HC163 (U16) holds the two bits of the state ST (QA, QB). Priority goes in the order CLRN (L resets to 0), LOADN (L loads the value 1), EN (H advances by one)
- n1 = QA and QB (U17A) means "the state is S3", and also goes to unit 3 as S3. n2 = E880 and W (U17B). **OUT = n1 and n2 (U17C)** is the on-the-hour pulse (one clock of H)
- QA and QB also go back to unit 3

## Parts

| Part | Quantity | Note |
| --- | --- | --- |
| 74HC74 | 2 | U5, U6 (dual D flip-flop) |
| 74HC04 | 1 | U7 (three of the six inverters are used) |
| 74HC08 | 4 | U8, U10, U13, U17 (quad 2-input AND) |
| 74HC163 | 2 | U9 (interval timer), U16 (state) |
| 74HC02 | 2 | U11, U15 (quad 2-input NOR) |
| 74HC86 | 1 | U12 (2-input XOR) |
| 74HC32 | 1 | U14 (2-input OR) |
| 0.1 µF ceramic capacitor | 13 | beside the supply of each IC |
| 10 kΩ resistor (1/4 W), push button (normally open) | 1 each | for testing (Fig. 5 of 2-9). Pull-down for T880 and a button to make T880 H |

There are 13 ICs in all. Each unit has at most four, so one unit goes on one full-size breadboard. On perfboards, each unit goes on a board of its own size ("Wiring diagram" of 2-9).

## Wiring diagram

The wiring diagrams of the four units (breadboard and perfboard) and the procedure for testing with the Analog Discovery 3 are split out into
[09-state-machine-build.md](09-state-machine-build.md) (2-9).
This exercise has no wiring diagram, Analog Discovery 3 or oscilloscope figure — it is a design exercise (calculation and simulation) and is not built here (building and measuring is 2-9).

## Values to check

Readings of Figs. 1 to 3, calculated from the design (not measured). The values to check when built are in "Values to check" of 2-9.

| Item | Value to check | Basis |
| --- | --- | --- |
| clock | 8 Hz (one clock 0.125 seconds) | Q12 of the CD4040 (32.768 kHz ÷ 4096) |
| while the window W is H | 0.875 to 1.125 seconds after the previous E440 (timer values 8, 9, 10) | 7 to 9 clocks |
| timeout TO | timer value 11 (about 1.25 seconds after the previous E440) | 10 clocks |
| time when the state ST becomes 3 | 2.25 seconds | Fig. 1 |
| on-the-hour pulse OUT | 3.125 to 3.25 seconds, width 0.125 seconds (one clock) | Fig. 1 |
| when 440 Hz comes four times in a row | returns to S0 at the clock after the fourth E440 (3.25 seconds), and OUT does not appear | Fig. 2 |
| when the second tone is 1.5 seconds late | Timer reaches 11 (timeout) at 1.4375 seconds, returns to S0 and counts again. OUT does not appear | Fig. 3 |

## Verification with LTspice

The state machine circuit is logic (a combination of 74HC parts) and out of scope for SPICE. The text has a table of numerical simulation; here only the arithmetic of the times was checked.

<details><summary>Results table</summary>

| Item | Value in the text | Arithmetic | Verdict |
| --- | --- | --- | --- |
| clock (Q12 of the CD4040) | 8 Hz (0.125 seconds) | 32768 / 4096 = 8 Hz | Agrees |
| window (7 to 9 clocks) | 0.875 to 1.125 seconds | 7 × 0.125 = 0.875, 9 × 0.125 = 1.125 seconds | Agrees |
| timer values in the window | 8, 9, 10 | starting from 2, the value at an E440 n clocks later is n + 1 (n = 7 to 9) | Agrees |
| timeout (timer 11) | about 1.25 seconds | 10 clocks = 1.25 seconds | Agrees |
| sampling period (8 Hz) and H length of T440 (about 0.109 seconds) | 0.109 seconds < 0.125 seconds (missed) | the same | As the caution in the text says |

</details>

## Sources

Original work. See also: [Time signal (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/時報), [Finite automaton (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/有限オートマトン),
[TI SN74HC74 datasheet (SCLS094F)](https://www.ti.com/lit/ds/symlink/sn74hc74.pdf),
[TI SN74HC163 datasheet (SCLS298D)](https://www.ti.com/lit/ds/symlink/sn74hc163.pdf).
