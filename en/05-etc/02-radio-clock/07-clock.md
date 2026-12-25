---
book: etc
chapter: 2
id: 2-7
title: Clock — count 32.768 kHz into hours, minutes and seconds, and set it with the on-the-hour pulse
tier: 300
scale: large
source: 自作
board: BB
ja: 961dad9c2b748a2d5e3083b9e6b90fab68307a59
---

# 2-7 Clock — count 32.768 kHz into hours, minutes and seconds, and set it with the on-the-hour pulse

> [!WARNING]
> **This exercise has not yet been verified with a real circuit.** The schematics, wiring diagrams, waveforms and numbers were made from the design by calculation and estimate, not built and measured. The power-on time and the display current are estimates from typical values. When you build it, check each unit as you go.

In the whole project, this is ④ clock of [01-block.md](01-block.md). The 32.768 kHz of the crystal is divided down to 1 Hz,
and hours, minutes and seconds are counted and displayed. When the on-the-hour pulse of [04-state-machine.md](04-state-machine.md) comes,
the clock is set to the hour.

> [!NOTE]
> **An Advanced (large-scale) exercise.** The knowledge used goes only up to the Advanced tier, but the size of the circuit far exceeds the limit for one exercise (6 ICs, up to 2 full breadboards)
> (31 ICs, 8 units). **Build the oscillator and divider (unit 1) in [2-5](05-oscillator.md) and the seconds (unit 2) in [2-6](06-seconds.md) first and get them running**,
> and in this exercise add the remaining units (minutes, hours, +1 buttons, window check, synchronization and setting, display). Check each unit on its own as you go.

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/plantuml/07-clock.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
top to bottom direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "Crystal oscillator\n32.768 kHz" as XTAL
rectangle "Clock divider\n÷ 32768 → 1 Hz" as DIV
rectangle "Seconds counter\n00 to 59" as SEC
rectangle "Minutes counter\n00 to 59" as MIN
rectangle "Hours counter\n00 to 23" as HOUR
rectangle "Display\nh : m : s" as DISP #FFF8E1
rectangle "Acceptance check\nwithin ±30 s of the hour?" as GATE #E6F4EA
rectangle "On-the-hour pulse\n(from 2-4)" as PULSE #FFF8E1
rectangle "Synchronized\n(one flip-flop)" as SYNC #E6F4EA
rectangle "+1 buttons\nminute +1, hour +1\n(debouncing)" as PLUS #FFF8E1
rectangle "Set button\n(debouncing)" as SET #FFF8E1
rectangle "Power-on\n(power-on reset)" as POR #FFF8E1

XTAL --> DIV
DIV --> SEC : 1 Hz
SEC --> MIN : carry
MIN --> HOUR : carry
SEC --> DISP
MIN --> DISP
HOUR --> DISP
PULSE --> GATE
PULSE --> SYNC : H at the first one
SYNC --> GATE : window used only when synchronized
POR --> SET : same as the set button
PLUS --> HOUR : +1
PLUS --> MIN : +1
SET --> HOUR : set to 0
SET --> MIN : set to 0
SET --> SEC : set to 0
SET --> DIV : set to 0
SET --> SYNC : make not synchronized
MIN --> GATE : minutes
SEC --> GATE : tens digit of seconds
GATE --> DIV : reset
GATE --> SEC : reset
GATE --> MIN : reset
GATE --> HOUR : hour +1
@enduml
```

</details>

## Initial setting of the time — hours and minutes with the +1 buttons, seconds with the first on-the-hour pulse

The time signal carries no time information (it only tells the hour), so **a person sets the hours and minutes with the +1 buttons**.
There are two buttons, "minute +1" and "hour +1", and **while held, they advance by one at every 8 Hz clock**.
Advancing the minutes all the way to 59 takes about 7.4 seconds, the hours to 23 about 2.9 seconds. There is no seconds button (the seconds are set to 0 by the first on-the-hour pulse).

1. When the power is turned on or the set button is pressed, the clock becomes **00:00:00** and the "not synchronized" LED lights.
2. Press hour +1 and minute +1 to advance to the present time. When the minutes go from 59 to 00, the carry advances the hours by one too
   (because it goes the same way as when the clock runs normally). It is best to set the hours after the minutes.
3. When the first on-the-hour pulse comes, the minutes, seconds and clock divider are set to 0.
   **If the minutes of the clock are 30 or more, the hour is advanced by one** (rounded to the nearest hour). If the minutes are set within ±30 minutes, the time signal gives the correct hour.
4. The "synchronized" flip-flop is set to 1 (the LED goes out). From then on the window is in effect.

A time set with the buttons is off from the real time by a few seconds to a few tens of seconds. Pulses outside the window on the hour (next section) are thrown away,
so with the window alone it may never synchronize. So **while not synchronized, the window is not used, and the first on-the-hour pulse is always accepted**.

| State | Handling of the on-the-hour pulse |
| --- | --- |
| not synchronized | accepted without the window. Minutes, seconds and clock divider set to 0, hour +1 if the minutes are 30 or more. Becomes synchronized |
| synchronized | accepted only inside the window of the next section |

"Minutes 30 or more" is known from whether the tens digit of the minutes (0 to 5 in BCD) is 3 or more.
3 = 011, 4 = 100, 5 = 101, so it holds when **bit 2 is 1, or bit 1 and bit 0 are both 1**.
Looking at bit 1 alone also catches 2 (010), so it is not enough. "Seconds 30 or more", used in the window check, is made the same way:
the same circuit is placed twice, for the tens digit of the seconds and for the tens digit of the minutes.

**The +1 buttons are made just by ORing them into the enable of their digit** (Fig. 3). The enable of the ones digit of the minutes is the OR of ENMU (the carry from the seconds) and
the minute button (ENM); the enable of the ones digit of the hours is the OR of the OR of the carry CM from the minutes and the hour button (CMB) and the +1 on the hour (HP).
The counters are synchronous and run on the 8 Hz CLK anyway, so while a button is H they advance by one each clock.
No circuit that catches the moment of pressing only once (edge detection) is needed. Like the set button, each button has debouncing of 10 kΩ and 1 µF (10 ms),
shaped by a Schmitt inverter (74HC14).

The parts to add are the two +1 buttons and their debouncing, the OR gates, the set button (with debouncing),
counters with parallel load (74HC163), the one synchronized bit (one flip-flop),
and a power-on reset that does the same as the set button at power-on.
There are also the 74HC160 and 74HC162, which count in BCD. But using the same 74HC163 as [04-state-machine.md](04-state-machine.md)
means only one type in stock, and the pin names appear in the schematics and wiring diagrams. The 74HC163 is a 4-bit binary counter, so
the wraparound at 0 to 9 and 0 to 5 is made **by loading 0**, as in "Wraparound" of the next section.
All the data inputs of the counters are GND, so they always load 0 (13 fewer wires than a design that loads the time from switches).
Until it synchronizes, the minutes shown are not accurate, so the "not synchronized" LED tells you.

No RTC IC (DS3231 and so on) is used. Reading and writing the time over I2C needs a microcontroller,
which goes against the intent of practicing handling time with logic. It is reset every hour, so precision is not needed either.

## Rules of the on-the-hour reset

**When synchronized**, the on-the-hour pulse is accepted only within 30 seconds before or after the clock's hour. The check is made from the minutes and the tens digit of the seconds;
the ones digit of the seconds is not looked at.

The tens digit of the seconds is 0 to 5 in BCD (000 to 101). **Whether the seconds are 30 or more is whether the tens digit is 3 or more**:
it holds when bit 2 is 1, or bit 1 and bit 0 are both 1. Call this X.

| Clock at the pulse | Condition | Action |
| --- | --- | --- |
| 59 min 30 s or later | minutes 59 and X | add 1 to the hour, set the minutes, seconds and clock divider to 0 |
| up to 00 min 29 s | minutes 00 and not X | the hour stays, set the minutes, seconds and clock divider to 0 |
| outside the above | — | do nothing |

Adding 1 to the hour wraps from 23 to 0 (23 → 00). The gates of the check, the detection of "59" and "00" of the minutes,
the check of X, and the ANDs and ORs come to a dozen or so (Fig. 4 of the next section, "Schematic").

## Putting the circuit together

### Making it synchronous

In the clock part, **every counter and flip-flop is moved by the rising edge of the 8 Hz CLK**.
CLK is Q12 of the CD4040B in Fig. 1 of 2-5, the same as CLK in [04-state-machine.md](04-state-machine.md).
1 Hz is expressed by another signal, TICK. TICK is H for one clock once every 8 clocks.
Each digit counts only when "the digit below is at its maximum value and TICK has come" (an enable chain).
The gate delays (tens of ns) are negligible compared with 125 ms, so the gate outputs always settle before the next clock.

### Wraparound

When LOAD is L, the 74HC163 loads its data inputs at the rising clock edge, regardless of the enables.
So both the wraparound (seconds 59 → 00 and so on) and the reset (on the hour and when setting) are **made with LOAD**. All the data inputs are GND, so it always loads 0.

- Wraparound: when "the digit is at its maximum and enabled", LOAD goes L and 0 is loaded.
- Reset (on the hour and when setting): RS (ACC or SET) also pulls the same LOAD L. The hours are set to 0 only by SET (not on the hour).

### The clock divider is not stopped

The on-the-hour pulse does not reset the CD4040B (÷ 4096, the side that puts out 8 Hz). Stopping it would stop CLK,
the clock that clears E880 in [04-state-machine.md](04-state-machine.md) would not come, and the on-the-hour pulse would stay on.
Instead, only the ÷ 8 74HC163 (U20) is returned to 8 by RS.
The precision of setting is the 8 Hz grid (± 0.125 seconds), plus the detection delay of the time signal. That is enough for a clock.

### Units

| Unit | Figure | Main ICs | Role |
| --- | --- | --- | --- |
| 1 oscillator and divider | Fig. 1 of 2-5 | U18 (CD4069UB), U19 (CD4040B), U20 (74HC163), U46 (74HC02) | 32.768 kHz → 8 Hz CLK → 1 Hz TICK |
| 2 seconds | Fig. 1 of 2-6 | U21, U22 (74HC163), U33 (74HC08), U42 (74HC02) | ones digit (0 to 9) and tens digit (0 to 5) of the seconds |
| 3 minutes | Fig. 1 | U23, U24 (74HC163), U34 (74HC08), U42 (74HC02) | ones and tens digits of the minutes |
| 4 hours | Fig. 2 | U25, U26 (74HC163), U35, U36 (74HC08), U40 (74HC32), U43 (74HC02) | ones digit (0 to 9) and tens digit (0 to 2) of the hours, 23 → 00 |
| 5 +1 buttons | Fig. 3 | U47 (74HC14), U48 (74HC32), S1, S2 | advance the minutes and hours one at a time |
| 6 window check | Fig. 4 | U36, U37 (74HC08), U38 to U40 (74HC32), U43 (74HC02) | whether to accept the on-the-hour pulse, whether to add 1 to the hour |
| 7 synchronization and setting | Fig. 5 | U41 (74HC32), U44 (74HC74), U45 (CD40106B) | synchronized, set button, power-on |
| 8 display | Fig. 6 | U27 to U32 (CD4511B), D1 to D6 | turn BCD into 7 segments (6 digits) |

| Unit | Exercise where it is built |
| --- | --- |
| 1 oscillator and divider | Figs. 1 and 2 of [2-5](05-oscillator.md) |
| 2 seconds | Figs. 1 to 3 of [2-6](06-seconds.md) |
| 3 to 8 | this exercise |

### Signal names

Terminals with the same name are connected, even in different figures.

| Name | Meaning |
| --- | --- |
| CLK | the 8 Hz clock (Q12 of U19). Also CLK of 2-4 |
| TICK | H for one clock once a second. RCO of U20 |
| SU0 to SU3, ST0 to ST2 | ones digit and tens digit of the seconds (QA is the least significant. ST3 is not used) |
| MU0 to MU3, MT0 to MT2 | ones digit and tens digit of the minutes |
| HU0 to HU3, HT0, HT1 | ones digit and tens digit of the hours |
| ENST, ENMU, ENMT, CM | carries. Seconds → tens digit, seconds → ones digit of the minutes, ones digit of the minutes → tens digit, minutes → hours |
| P | on-the-hour pulse (OUT of 2-4). H for one clock |
| X | seconds 30 or more |
| ACC | accept the on-the-hour pulse |
| SY, NSY | synchronized, not synchronized (the inverse of SY) |
| SET, SETN | H while setting (button or power-on), its inverse |
| RS | reset (ACC or SET) |
| LDSU and so on | the LOAD of each counter (L loads) |
| BM, BH | the minute +1 and hour +1 buttons. H while held (after debouncing) |
| ENM | enable of the ones digit of the minutes. ENMU or BM |
| CMB | the carry that advances the ones digit of the hours. CM (carry from the minutes) or BH |

## Schematic

The circuit is split into eight units. Unit 1 is in Fig. 1 of 2-5, unit 2 in Fig. 1 of 2-6, and this exercise draws units 3 to 8 in Figs. 1 to 6.
Gates are drawn with logic symbols, with the IC pin numbers (PIN) beside the symbol pins.
The supply (PIN 14 or 16) and GND (PIN 7 or 8) of the ICs are given in a note under the figure or in the text.
Connect the inputs of unused gates to GND.

### Unit 3: minutes

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/07-clock-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Minutes counter (unit 3)
parts:
  U23: ic 12,8 74HC163
  GND4: ground 8.4,6.5 r90
  ENM: port 8.4,8.75 in
  CLK: port 8.4,9.5 in
  VCC: vcc 11.5,4.6 5V
  GND1: ground 12,10.6
  MU0: port 31,7 out
  MU1: port 31,7.5 out
  MU2: port 31,8 out
  MU3: port 31,8.5 out
  U34A: and 20,10.75 74HC08
  U34B: and 26,10.99 74HC08
  ENM: port 22.5,11.23 in
  U42C: nor 32,11.41 74HC02
  RS: port 30,9.8 in
  U24: ic 12,19 74HC163
  GND2: ground 8.4,17.5 r90
  ENMT: port 8.4,19.75 in
  CLK: port 8.4,20.5 in
  VCC: vcc 11.5,15.6 5V
  GND3: ground 12,21.6
  MT0: port 31,18 out
  MT1: port 31,18.5 out
  MT2: port 31,19 out
  MT3: port 31,19.5 out
  U34C: and 20,21.75 74HC08
  U34D: and 26,21.99 74HC08
  ENMT: port 22.5,22.23 in
  U42D: nor 32,22.41 74HC02
  RS: port 30,20.8 in
  ENMT: port 36,13.5 out
  CM: port 36,24.5 out
wires:
  - U23.A -| 9.5,6.5
  - U23.B -| 9.5,7
  - U23.C -| 9.5,7.5
  - U23.D -| 9.5,8
  - 9.5,6.5 -- 9.5,7
  - 9.5,7 -- 9.5,7.5
  - 9.5,7.5 -- 9.5,8
  - 9.5,6.5 -- 8.4,6.5
  - U23.ENP -| 9.5,8.5
  - U23.ENT -| 9.5,9
  - 9.5,8.5 -- 9.5,8.75
  - 9.5,8.75 -- 9.5,9
  - 9.5,8.75 -- 8.4,8.75
  - U23.CLK -| 8.4,9.5
  - 11.5,5.2 -| U23.VCC
  - 12,5.2 -| U23.CLR
  - 11.5,5.2 -- 12,5.2
  - 11.5,5.2 -- 11.5,4.6
  - 12,10.6 -| U23.GND
  - U23.QA -| 14.5,7
  - 14.5,7 -- 31,7
  - U23.QB -| 31,7.5
  - U23.QC -| 31,8
  - U23.QD -| 15.5,8.5
  - 15.5,8.5 -- 31,8.5
  - 15.5,8.5 |- U34A.a
  - 14.5,7 |- U34A.b
  - U34A.out -- 23.5,10.75
  - 23.5,10.75 |- U34B.a
  - 22.5,11.23 |- U34B.b
  - U34B.out -| 29,11.65
  - 29,11.65 |- U42C.b
  - 29,11.65 -- 29,13.5
  - 29,13.5 -- 36,13.5
  - 30,9.8 |- U42C.a
  - U42C.out -| 34,5.7
  - U23.LOAD |- 34,5.7
  - U24.A -| 9.5,17.5
  - U24.B -| 9.5,18
  - U24.C -| 9.5,18.5
  - U24.D -| 9.5,19
  - 9.5,17.5 -- 9.5,18
  - 9.5,18 -- 9.5,18.5
  - 9.5,18.5 -- 9.5,19
  - 9.5,17.5 -- 8.4,17.5
  - U24.ENP -| 9.5,19.5
  - U24.ENT -| 9.5,20
  - 9.5,19.5 -- 9.5,19.75
  - 9.5,19.75 -- 9.5,20
  - 9.5,19.75 -- 8.4,19.75
  - U24.CLK -| 8.4,20.5
  - 11.5,16.2 -| U24.VCC
  - 12,16.2 -| U24.CLR
  - 11.5,16.2 -- 12,16.2
  - 11.5,16.2 -- 11.5,15.6
  - 12,21.6 -| U24.GND
  - U24.QA -| 14.5,18
  - 14.5,18 -- 31,18
  - U24.QB -| 31,18.5
  - U24.QC -| 15.5,19
  - 15.5,19 -- 31,19
  - U24.QD -| 31,19.5
  - 15.5,19 |- U34C.a
  - 14.5,18 |- U34C.b
  - U34C.out -- 23.5,21.75
  - 23.5,21.75 |- U34D.a
  - 22.5,22.23 |- U34D.b
  - U34D.out -| 29,22.65
  - 29,22.65 |- U42D.b
  - 29,22.65 -- 29,24.5
  - 29,24.5 -- 36,24.5
  - 30,20.8 |- U42D.a
  - U42D.out -| 34,16.7
  - U24.LOAD |- 34,16.7
notes:
  - text 13.5,4.1 small left: U23 74HC163 (minutes, ones)
  - text 13.5,15.1 small left: U24 74HC163 (minutes, tens)
  - text 22,5.3 tiny left: LDMU
  - text 22,16.3 tiny left: LDMT
  - text 22.5,10.4 tiny left: MU9
  - text 22.5,21.4 tiny left: MT5
  - text 3,27.5 small left: 74HC08 and 74HC02 have PIN 14 +5V, PIN 7 GND
style:
  pitch: 1
```

</details>

- Almost the same as the seconds; the enable starts from ENM (the OR of the carry ENMU from the seconds and the minute +1 button. Fig. 3). All the data inputs are GND.
- The outputs MU0 to MU3 of the ones digit (U23) run to the right and connect directly to U34A (the check for 9, MU9), U34B (ENMT, which advances the tens digit) and U42C (which makes the LOAD LDMU) below them. LDMU goes around the top back to LOAD of U23. The tens digit (U24, U34C, U34D, U42D) has the same shape, and the output of U34D is the carry CM that goes to the hours.
- CM of U34D (carry when the minutes are 59) goes to the hours unit.

### Unit 4: hours

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/07-clock-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Hours counter (unit 4)
parts:
  U40C: or 4.5,8.75 74HC32
  CMB: port 1,7.6 in
  HP: port 1,9.9 in
  U25: ic 12,8 74HC163
  GND4: ground 8.4,6.5 r90
  CLK: port 8.4,9.5 in
  VCC: vcc 11.5,4.6 5V
  GND1: ground 12,10.6
  HU0: port 40,7 out
  HU1: port 40,7.5 out
  HU2: port 40,8 out
  HU3: port 40,8.5 out
  U35A: and 20,10.75 74HC08
  U35B: and 26,10.99 74HC08
  ENHT: port 35,9.5 out
  U40D: or 38,11.23 74HC32
  U43A: nor 44,10.99 74HC02
  SET: port 41,9.8 in
  U35C: and 20,14.5 74HC08
  U35D: and 26,14.74 74HC08
  U36A: and 32,14.98 74HC08
  U43B: nor 44,14.74 74HC02
  SET: port 41.5,13.5 in
  U26: ic 12,21 74HC163
  GND2: ground 8.4,19.5 r90
  ENHT: port 8.4,21.75 in
  CLK: port 8.4,22.5 in
  VCC: vcc 11.5,17.6 5V
  GND3: ground 12,23.6
  HT0: port 40,20 out
  HT1: port 40,20.5 out
  HT2: port 40,21 out
  HT3: port 40,21.5 out
wires:
  - 1,7.6 |- U40C.a
  - 1,9.9 |- U40C.b
  - U40C.out -- 7,8.75
  - 7,8.75 -- 9.5,8.75
  - U25.ENP -| 9.5,8.5
  - U25.ENT -| 9.5,9
  - 9.5,8.5 -- 9.5,8.75
  - 9.5,8.75 -- 9.5,9
  - 7,8.75 -- 7,12.8
  - 7,12.8 -- 24.5,12.8
  - 24.5,12.8 |- U35B.b
  - 24.5,12.8 -- 30,12.8
  - 30,12.8 |- U36A.b
  - U25.A -| 9.5,6.5
  - U25.B -| 9.5,7
  - U25.C -| 9.5,7.5
  - U25.D -| 9.5,8
  - 9.5,6.5 -- 9.5,7
  - 9.5,7 -- 9.5,7.5
  - 9.5,7.5 -- 9.5,8
  - 9.5,6.5 -- 8.4,6.5
  - U25.CLK -| 8.4,9.5
  - 11.5,5.2 -| U25.VCC
  - 12,5.2 -| U25.CLR
  - 11.5,5.2 -- 12,5.2
  - 11.5,5.2 -- 11.5,4.6
  - 12,10.6 -| U25.GND
  - U25.QA -| 14.5,7
  - 14.5,7 -- 40,7
  - U25.QB -| 16.5,7.5
  - 16.5,7.5 -- 40,7.5
  - U25.QC -| 40,8
  - U25.QD -| 15.5,8.5
  - 15.5,8.5 -- 40,8.5
  - 15.5,8.5 |- U35A.a
  - 14.5,7 -- 14.5,10.99
  - 14.5,10.99 |- U35A.b
  - 14.5,10.99 -- 14.5,14.74
  - 14.5,14.74 |- U35C.b
  - 16.5,7.5 |- U35C.a
  - U35A.out -- 23.5,10.75
  - 23.5,10.75 |- U35B.a
  - U35B.out -- 35,10.99
  - 35,10.99 |- U40D.a
  - 35,10.99 -- 35,9.5
  - U40D.out -- 41.5,11.23
  - 41.5,11.23 |- U43A.b
  - 41,9.8 |- U43A.a
  - U43A.out -| 47,5.7
  - U25.LOAD |- 47,5.7
  - U35C.out -- 23.5,14.5
  - 23.5,14.5 |- U35D.a
  - U35D.out -- 29.5,14.74
  - 29.5,14.74 |- U36A.a
  - U36A.out -- 36.5,14.98
  - 36.5,14.98 |- U40D.b
  - 36.5,14.98 -- 41,14.98
  - 41,14.98 |- U43B.b
  - 41.5,13.5 |- U43B.a
  - U43B.out -| 48,18.7
  - U26.LOAD |- 48,18.7
  - U26.A -| 9.5,19.5
  - U26.B -| 9.5,20
  - U26.C -| 9.5,20.5
  - U26.D -| 9.5,21
  - 9.5,19.5 -- 9.5,20
  - 9.5,20 -- 9.5,20.5
  - 9.5,20.5 -- 9.5,21
  - 9.5,19.5 -- 8.4,19.5
  - U26.ENP -| 9.5,21.5
  - U26.ENT -| 9.5,22
  - 9.5,21.5 -- 9.5,21.75
  - 9.5,21.75 -- 9.5,22
  - 9.5,21.75 -- 8.4,21.75
  - U26.CLK -| 8.4,22.5
  - 11.5,18.2 -| U26.VCC
  - 12,18.2 -| U26.CLR
  - 11.5,18.2 -- 12,18.2
  - 11.5,18.2 -- 11.5,17.6
  - 12,23.6 -| U26.GND
  - U26.QA -| 40,20
  - U26.QB -| 23,20.5
  - 23,20.5 -- 40,20.5
  - 23,20.5 |- U35D.b
  - U26.QC -| 40,21
  - U26.QD -| 40,21.5
notes:
  - text 13.5,4.1 small left: U25 74HC163 (hours, ones)
  - text 13.5,17.1 small left: U26 74HC163 (hours, tens)
  - text 5.5,12.4 tiny left: ENH
  - text 22,10.4 tiny left: HU9
  - text 39.5,10.7 tiny left: O8
  - text 30,5.3 tiny left: LDHU
  - text 22,14.1 tiny left: H3
  - text 28,14.3 tiny left: H23
  - text 34,14.6 tiny left: WH
  - text 30,18.3 tiny left: LDHT
  - text 3,26.5 small left: 74HC08, 74HC32, 74HC02 have PIN 14 +5V, PIN 7 GND
style:
  pitch: 1
```

</details>

- The enable of the hours, ENH, is the OR of CMB and the +1 on the hour (HP) (U40C). CMB is the OR of the carry CM from the minutes and the hour +1 button (Fig. 3).
- U35A means the ones digit of the hours is 9. U35B means ENH has come at 9 (ENHT), which advances the tens digit by one.
- 23 → 00: when the ones digit is 3 (U35C) and the tens digit is 2 (HT1) (U35D), and ENH comes (WH of U36A), both load 0. The ones digit also returns to 0 from 9 (U40D is the OR of ENHT and WH).
- All the data inputs are GND.

### Unit 5: +1 buttons

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/07-clock-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 Minute and hour +1 buttons (unit 5)
parts:
  VCC: vcc 6,3.5 5V
  R1: resistor 6,4.5 6,7.5 10k
  S1: button 6,7.5 6,10.5
  GND1: ground 6,10.5
  C3: capacitor 9,7.5 9,10.5 1u
  GND2: ground 9,10.5
  U47A: not 15,7.5 74HC14
  ENMU: port 20,6 in
  U48A: or 26,6.75 74HC32
  ENM: port 30,6.75 out
  VCC: vcc 6,13.5 5V
  R2: resistor 6,14.5 6,17.5 10k
  S2: button 6,17.5 6,20.5
  GND3: ground 6,20.5
  C4: capacitor 9,17.5 9,20.5 1u
  GND4: ground 9,20.5
  U47B: not 15,17.5 74HC14
  CM: port 20,16 in
  U48B: or 26,16.75 74HC32
  CMB: port 30,16.75 out
wires:
  - 6,3.5 -- 6,4.5
  - 6,7.5 -- 9,7.5
  - 9,7.5 -- 12,7.5
  - 12,7.5 -- U47A.in
  - U47A.out -- 22.5,7.5
  - 22.5,7.5 |- U48A.b
  - 20,6 -- 22.5,6
  - 22.5,6 |- U48A.a
  - U48A.out -- 30,6.75
  - 6,13.5 -- 6,14.5
  - 6,17.5 -- 9,17.5
  - 9,17.5 -- 12,17.5
  - 12,17.5 -- U47B.in
  - U47B.out -- 22.5,17.5
  - 22.5,17.5 |- U48B.b
  - 20,16 -- 22.5,16
  - 22.5,16 |- U48B.a
  - U48B.out -- 30,16.75
notes:
  - text 10,4.6 small left: Minute +1 (advances at 8 Hz while held)
  - text 10,14.6 small left: Hour +1
  - text 18,7.1 tiny left: BM
  - text 18,17.1 tiny left: BH
  - text 3,24 small left: 74HC14, 74HC32 PIN 14 +5V, PIN 7 GND. Unused inputs to GND
style:
  pitch: 1
```

</details>

- The buttons are made like the set button (Fig. 5): pulled up to +5 V by 10 kΩ, debounced for about 10 ms by 1 µF,
  and shaped by a Schmitt inverter (U47, 74HC14). Pressing makes BM and BH H.
- U48A gives ENM = ENMU or BM, U48B gives CMB = CM or BH. ENM goes to the minute counter (Fig. 1), CMB to U40C, which makes the enable of the hours (Fig. 2; the board of Fig. 7).
  The hour button is added on the CM side. The output ENH of U40C also goes into the 23 → 00 check (U36A), so pressing it at 23 also returns to 00.
- While held, it advances by one at every 8 Hz clock. Even if the bounce of a button straddles a rising clock edge, the debouncing keeps it from advancing one extra.
- Connect the inputs of the four unused gates of the 74HC14 (PIN 5, 9, 11, 13) and of the two unused gates of the 74HC32 (PIN 9, 10, 12, 13) to GND.

### Unit 6: window check

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/07-clock-4.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 4 Window check (unit 6)
parts:
  U36C: and 8,4 74HC08
  ST1: port 4.5,3.7 in
  ST0: port 4.5,4.3 in
  U39C: or 15,3.76 74HC32
  ST2: port 11.5,2.6 in
  U36D: and 8,8 74HC08
  MT1: port 4.5,7.7 in
  MT0: port 4.5,8.3 in
  U40B: or 15,7.76 74HC32
  MT2: port 11.5,6.6 in
  U36B: and 8,12 74HC08
  MT5: port 4.5,11.7 in
  MU9: port 4.5,12.3 in
  U38A: or 8,16 74HC32
  MT2: port 4.5,15.7 in
  MT1: port 4.5,16.3 in
  U38B: or 8,19.4 74HC32
  MT0: port 4.5,19.1 in
  MU3: port 4.5,19.7 in
  U38C: or 8,22.8 74HC32
  MU2: port 4.5,22.5 in
  MU1: port 4.5,23.1 in
  U38D: or 15,17.7 74HC32
  U39A: or 15,23.04 74HC32
  MU0: port 11.5,24.4 in
  U39B: or 22,20.6 74HC32
  U37A: and 30,9 74HC08
  U43D: nor 30,14 74HC02
  U39D: or 37,11.5 74HC32
  U40A: or 44,11.26 74HC32
  NSY: port 41.5,10 in
  U37B: and 51,11.02 74HC08
  P: port 48.5,9.8 in
  U37C: and 58,11.26 74HC08
  ACC: port 62,9.5 out
  HP: port 62,11.26 out
wires:
  - 4.5,3.7 |- U36C.a
  - 4.5,4.3 |- U36C.b
  - U36C.out -- 12.5,4
  - 12.5,4 |- U39C.b
  - 11.5,2.6 |- U39C.a
  - 4.5,7.7 |- U36D.a
  - 4.5,8.3 |- U36D.b
  - U36D.out -- 12.5,8
  - 12.5,8 |- U40B.b
  - 11.5,6.6 |- U40B.a
  - 4.5,11.7 |- U36B.a
  - 4.5,12.3 |- U36B.b
  - 4.5,15.7 |- U38A.a
  - 4.5,16.3 |- U38A.b
  - 4.5,19.1 |- U38B.a
  - 4.5,19.7 |- U38B.b
  - 4.5,22.5 |- U38C.a
  - 4.5,23.1 |- U38C.b
  - U38A.out -- 12.5,16
  - 12.5,16 |- U38D.a
  - U38B.out -- 13,19.4
  - 13,19.4 |- U38D.b
  - U38C.out -- 12.5,22.8
  - 12.5,22.8 |- U39A.a
  - 11.5,24.4 |- U39A.b
  - U38D.out -- 19.5,17.7
  - 19.5,17.7 |- U39B.a
  - U39A.out -- 20,23.04
  - 20,23.04 |- U39B.b
  - U39C.out -- 27.5,3.76
  - 27.5,3.76 -- 27.5,9.24
  - 27.5,9.24 |- U37A.b
  - 27.5,9.24 -- 27.5,14.24
  - 27.5,14.24 |- U43D.b
  - U36B.out -- 26,12
  - 26,12 |- U37A.a
  - U39B.out -- 27,20.6
  - 27,20.6 |- U43D.a
  - U37A.out -- 34,9
  - 34,9 |- U39D.a
  - U43D.out -- 34.5,14
  - 34.5,14 |- U39D.b
  - U39D.out -- 41,11.5
  - 41,11.5 |- U40A.b
  - 41.5,10 |- U40A.a
  - U40A.out -- 48,11.26
  - 48,11.26 |- U37B.b
  - 48.5,9.8 |- U37B.a
  - U37B.out -- 54.5,11.02
  - 54.5,11.02 |- U37C.a
  - 54.5,11.02 -- 54.5,9.5
  - 54.5,9.5 -- 62,9.5
  - U40B.out -- 55.5,7.76
  - 55.5,7.76 |- U37C.b
  - U37C.out -- 62,11.26
notes:
  - text 16.5,3.1 tiny left: X
  - text 16.5,7.1 tiny left: M30
  - text 9.5,11.4 tiny left: M59
  - text 23.5,20 tiny left: OF
  - text 31.5,8.4 tiny left: W59
  - text 31.5,13.4 tiny left: W00
  - text 38.5,10.9 tiny left: O2
  - text 45.5,11.5 tiny left: O3
  - text 2,1.2 small bold left: Seconds, minutes 30 or more, minutes 59
  - text 2,14.4 small bold left: Minutes 00 (OF is H if any bit is 1)
  - text 29,6.2 small bold left: Window check and hour +1
  - text 3,27 small left: 74HC08, 74HC32, 74HC02 have PIN 14 +5V, PIN 7 GND
style:
  pitch: 1
```

</details>

- At the top left: "are the seconds 30 or more" (X from U36C and U39C), "are the minutes 30 or more" (M30 from U36D and U40B), "are the minutes 59" (M59 = MT5 and MU9 from U36B. MT5 and MU9 come from U34 in Fig. 1).
- At the bottom left: whether any one of the seven bits of the minutes is 1 (OF from U38A to U38D, U39A, U39B). Only when OF is L are the minutes 00.
- At the right: the window check. W59 is "minute 59 and X", W00 is "minutes 00 and not X" (NOR). O2 is their OR, O3 the OR with not synchronized (NSY). ACC = P and O3. HP = ACC and M30 (the hour is advanced only when the minutes are 30 or more).
- When not synchronized, O3 is 1, so ACC = P, and the pulse is accepted without looking at the window.

### Unit 7: synchronization and setting

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/07-clock-5.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 5 Synchronized flag and setting (unit 7)
parts:
  VCC: vcc 6,2 5V
  R14: resistor 6,3 6,6 10k
  S14: button 6,6 6,9
  GND1: ground 6,9
  C14: capacitor 9,6 9,9 1u
  GND2: ground 9,9
  U45A: not 15,6 CD40106B
  VCC: vcc 6,11 5V
  R15: resistor 6,12 6,15 100k
  C15: ecap 9,15 9,18 10u
  GND3: ground 9,18
  U45B: not 15,15 CD40106B
  U41C: or 22,6.24 74HC32
  U41B: or 30,6 74HC32
  ACC: port 27,4.6 in
  RS: port 33,6 out
  U45C: not 29,9.5 CD40106B
  SET: port 31,12.5 out
  U41A: or 36,8 74HC32
  ACC: port 32.5,8.24 in
  U37D: and 42,8.24 74HC08
  U44A:
    type: ic3
    at: 49,8.24
    label: 74HC74
    pins: [D, CLK, Q]
  CLK: port 49,11.74 in
  U45D: not 56,12 CD40106B
  R23: resistor 59,12 63,12 330
  D7: led 63,12 67,12
  GND4: ground 67,12
  NSY: port 63,14 out
wires:
  - 6,2 -- 6,3
  - 6,6 -- 9,6
  - 9,6 -- 12,6
  - 12,6 -- U45A.in
  - 6,11 -- 6,12
  - 6,15 -- 9,15
  - 9,15 -- 12,15
  - 12,15 -- U45B.in
  - U45A.out -- 19,6
  - 19,6 |- U41C.a
  - U45B.out -- 19.5,15
  - 19.5,15 |- U41C.b
  - U41C.out -- 26,6.24
  - 26,6.24 |- U41B.b
  - 27,4.6 |- U41B.a
  - U41B.out -- 33,6
  - 26,6.24 -- 26,9.5
  - 26,9.5 |- U45C.in
  - 26,9.5 -- 26,12.5
  - 26,12.5 -- 31,12.5
  - U45C.out -- 40,9.5
  - 40,9.5 |- U37D.b
  - 32.5,8.24 |- U41A.b
  - U41A.out -- 39.5,8
  - 39.5,8 |- U37D.a
  - U37D.out -- 45,8.24
  - 45,8.24 -- U44A.D
  - 49,11.74 -- U44A.CLK
  - U44A.Q -- 53,8.24
  - 53,8.24 -- 53,3.5
  - 53,3.5 -- 34.5,3.5
  - 34.5,3.5 |- U41A.a
  - 53,8.24 -- 53,12
  - 53,12 |- U45D.in
  - U45D.out -- 59,12
  - 59,12 -- 59,14
  - 59,14 -- 63,14
notes:
  - text 9,3.4 small left: Set button (H when pressed)
  - text 9,12.2 small left: Power-on (H for about 0.9 s)
  - text 16.5,5.4 tiny left: BTN
  - text 16.5,14.4 tiny left: PON
  - text 23.5,5.6 tiny left: SET
  - text 30.5,9 tiny left: SETN
  - text 37.5,7.4 tiny left: SYD1
  - text 43.5,7.6 tiny left: SYD
  - text 50.5,7.6 tiny left: SY
  - text 60,11.2 small left: Not-synced LED
  - text 44,15.5 tiny left: U44A has D on PIN 2, CLK on PIN 3, Q on PIN 5
  - text 3,21 small left: 74HC74 PIN 1, 4, 10, 13, 14 to +5V, PIN 11, 12, 7 to GND
  - text 3,22.2 small left: 74HC32, 74HC08, CD40106B have PIN 14 +5V, PIN 7 GND
style:
  pitch: 1
```

</details>

- The set button is pulled up to +5 V by 10 kΩ, debounced for about 10 ms by 1 µF, and becomes BTN through a Schmitt inverter (U45A). Pressing makes BTN H.
- The power-on reset passes the rise of 100 kΩ and 10 µF (time constant 1 second) through a Schmitt inverter (U45B). PON is H for about 0.9 seconds after the power is turned on.
- SET = BTN or PON (U41C). SETN is its inverse (U45C). RS = ACC or SET (U41B).
- The synchronized flag SY is one D flip-flop of a 74HC74. D = (SY or ACC) and SETN. It becomes 1 when an on-the-hour pulse is accepted, and returns to 0 while setting. CLR and PRE of the 74HC74 go to +5 V; D and CLK of the unused half go to GND. NSY lights a red LED (not synchronized).

### Unit 8: display

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/07-clock-6.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 6 Display (one digit, all six the same)
parts:
  U27: ic 13,9 CD4511B
  SU0: port 9.4,8.5 in
  SU1: port 9.4,9 in
  SU2: port 9.4,9.5 in
  SU3: port 9.4,10 in
  VCC: vcc 12.5,5.4 5V
  GND1: ground 13,12.4
  R16: resistor 20,3 24,3 330
  R17: resistor 20,4.8 24,4.8 330
  R18: resistor 20,6.6 24,6.6 330
  R19: resistor 20,8.5 24,8.5 330
  R20: resistor 20,10.2 24,10.2 330
  R21: resistor 20,12 24,12 330
  R22: resistor 20,13.8 24,13.8 330
  D1: seg7 36,9
  GND2: ground 32.5,11.5
wires:
  - 9.4,8.5 |- U27.INA
  - 9.4,9 |- U27.INB
  - 9.4,9.5 |- U27.INC
  - 9.4,10 |- U27.IND
  - 12.5,6 -| U27.VDD
  - 13,6 -| U27.LT
  - 13.5,6 -| U27.BL
  - 12.5,6 -- 13,6
  - 13,6 -- 13.5,6
  - 12.5,6 -- 12.5,5.4
  - 13,11.8 -| U27.VSS
  - 13.5,11.8 -| U27.LE/STROBE
  - 13,11.8 -- 13.5,11.8
  - 13,11.8 -- 13,12.4
  - U27.Oa -| 16.5,3
  - 16.5,3 -- 20,3
  - 24,3 -| 31.5,7
  - 31.5,7 |- D1.a
  - U27.Ob -| 17,4.8
  - 17,4.8 -- 20,4.8
  - 24,4.8 -| 31,7.5
  - 31,7.5 |- D1.b
  - U27.Oc -| 17.5,6.6
  - 17.5,6.6 -- 20,6.6
  - 24,6.6 -| 30.5,8
  - 30.5,8 |- D1.c
  - U27.Od -| 18,8.5
  - 18,8.5 -- 20,8.5
  - 24,8.5 -- 30,8.5
  - 30,8.5 |- D1.d
  - U27.Oe -| 17.5,10.2
  - 17.5,10.2 -- 20,10.2
  - 24,10.2 -| 28.5,9
  - 28.5,9 |- D1.e
  - U27.Of -| 17,12
  - 17,12 -- 20,12
  - 24,12 -| 29,9.5
  - 29,9.5 |- D1.f
  - U27.Og -| 16.5,13.8
  - 16.5,13.8 -- 20,13.8
  - 24,13.8 -| 29.5,10
  - 29.5,10 |- D1.g
  - 32.5,11 |- D1.COM1
  - 32.5,11.5 |- D1.COM2
  - 32.5,11 -- 32.5,11.5
notes:
  - text 3,17.8 small left: U27 CD4511B. LT, BL at +5V, LE at GND show BCD on the 7-seg
  - text 3,19.2 small left: D1 common-cathode 7-seg. R16 to R22 330 Ω (a to g, top down)
style:
  pitch: 1
```

</details>

- The CD4511B turns BCD into 7-segment signals. With LT and BL at +5 V and LE at GND, the input shows directly on the display.
- The figure is the example of the ones digit of the seconds (SU0 to SU3). The other five digits use the same circuit, with only the inputs differing as in the table below. A 330 Ω resistor in series with each segment lights it at about 9 mA. The 7-segment displays are common cathode.

| Part | Digit shown | INA to IND |
| --- | --- | --- |
| U27 | ones digit of the seconds | SU0 SU1 SU2 SU3 |
| U28 | tens digit of the seconds | ST0 ST1 ST2 ST3 |
| U29 | ones digit of the minutes | MU0 MU1 MU2 MU3 |
| U30 | tens digit of the minutes | MT0 MT1 MT2 MT3 |
| U31 | ones digit of the hours | HU0 HU1 HU2 HU3 |
| U32 | tens digit of the hours | HT0 HT1 HT2 HT3 |

## Parts

| Part | Quantity | Note |
| --- | --- | --- |
| 32.768 kHz crystal (X1) | 1 | assumed load capacitance 12.5 pF |
| CD4069UB | 1 | U18. Choose UB (unbuffered). Used for the crystal oscillator |
| CD4040B | 1 | U19. A 74HC4040 also works |
| 74HC163 | 7 | U20 to U26 |
| CD4511B | 6 | U27 to U32 |
| 74HC08 | 5 | U33 to U37 (quad 2-input AND) |
| 74HC32 | 5 | U38 to U41, U48 (2-input OR) |
| 74HC02 | 3 | U42, U43, U46 (2-input NOR). Only one gate of U46 is used |
| 74HC74 | 1 | U44 |
| CD40106B | 1 | U45 (Schmitt inverter) |
| 74HC14 | 1 | U47 (Schmitt inverter). Debouncing of the +1 buttons |
| 7-segment LED (common cathode) | 6 | D1 to D6 |
| tactile switch | 3 | S1 (minute +1), S2 (hour +1), S14 (set button) |
| LED (red) | 1 | D7 (not synchronized) |
| resistor 10 MΩ | 1 | R<sub>f</sub> |
| resistor 270 kΩ | 1 | R<sub>d</sub> |
| resistor 100 kΩ | 1 | R15 |
| resistor 10 kΩ | 3 | R1, R2, R14 |
| resistor 330 Ω | 43 | R23 and 7 per digit × 6 digits for the display |
| ceramic capacitor 18 pF | 2 | C1, C2 (E12) |
| ceramic capacitor 1 µF | 3 | C3, C4, C14 |
| electrolytic capacitor 10 µF | 1 | C15 |
| 0.1 µF ceramic capacitor | 31 | beside the supply of each IC |

The part values are E24 (C is E12). Resistors R16 to R22 are for one digit of the display; six digits need 42.

## Wiring diagram

The highest frequency of the circuit on the breadboards is the 8 Hz clock (the oscillator is on the board of 2-5), within the rough guide for a breadboard of 3 MHz or less.
The supply is 5 V, and the current of the logic part is a few mA (estimate). The 7-segment display takes up to about 60 mA per digit,
and six digits come close to the rough guide of 500 mA for a whole breadboard, so **the display is built separately, off the breadboards**.

**The oscillator and divider (unit 1) use Fig. 2 of 2-5, and the seconds (unit 2) Figs. 2 and 3 of 2-6, as they are.** The new figures in this exercise are four:
**window check (Figs. 7 and 8)**, **synchronization and setting (Fig. 9)** and **+1 buttons (Fig. 10)**.
Fig. 9 does not fit in 30 columns with its ICs and parts, so it is a full breadboard; Figs. 7 and 8 are split into three ICs each on half boards, and Fig. 10 is a half breadboard too.
In the window check the six ICs are all wired to one another, and drawn on one board the wires overlap and cannot be followed.
Wires between breadboards are passed by the names of the terminals of the "links to other boards" boxes (join the same names).
Insert 0.1 µF beside the supply of each IC (not drawn in the figures). In every figure, run the supply and GND to both the top and bottom rails.
RS of the boards of 2-5 and 2-6 is disconnected from GND in this exercise and connected to RS of the window check. The C and D inputs of U42 on the gate board of 2-6 are also disconnected from GND and connected to the wires of the minute counter.

The perfboard figures of the same circuit, for keeping the window check and the synchronization and setting by soldering, are split out into [2-11](11-clock-perfboard.md).

### Breadboards 2 and 3: window check

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/07-clock-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 7 Window check breadboard 1/2 (unit 6)
board: half
parts:
  PS:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  XT:
    type: device
    at: top
    label: Links (top)
    pins: [MT0, MT1, ST0, ST1, XA, ENHT, O8, CMB, SETN, SYD1, SYD]
  XB:
    type: device
    at: bottom
    label: Links (bottom)
    pins: [H23, ENH, WH, MT5, MU9, NSY, O2, MT2, X, W59, P, ACC]
  AD:
    type: device
    at: bottom
    label: AD3 (Logic)
    pins: [DIO12, GND]
  U36: dip14 @ e6 74HC08
  U40: dip14 @ e14 74HC32
  U37: dip14 @ e22 74HC08
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t1 black
  - +t2 -- +b2 red
  - -t2 -- -b2 black
  - XT.MT0 -- a7 gray
  - XT.MT1 -- a8 orange
  - XT.ST0 -- a10 yellow
  - XT.ST1 -- a11 green
  - XT.XA -- a12 blue
  - XT.ENHT -- a16 purple
  - XT.O8 -- a17 white
  - XT.CMB -- a19 pink
  - XT.SETN -- a23 brown
  - XT.SYD1 -- a24 gray
  - XT.SYD -- a25 orange
  - XB.H23 -- j6 yellow
  - XB.ENH -- j7 yellow
  - XB.WH -- j8 purple
  - XB.MT5 -- j9 green
  - XB.MU9 -- j10 blue
  - XB.NSY -- j14 purple [v-40, h70]
  - XB.O2 -- j15 white
  - XB.MT2 -- j17 pink
  - XB.X -- j23 brown
  - XB.W59 -- j24 gray
  - XB.P -- j25 white
  - XB.ACC -- j27 orange
  - AD.DIO12 -- j29 pink
  - AD.GND -- -b30 black
  - a6 -- +t6 red
  - a14 -- +t14 red
  - a22 -- +t22 red
  - j12 -- -b12 black
  - j20 -- -b20 black
  - j28 -- -b28 black
  - e29 -- f29 orange
  - e13 -- f13 yellow
  - e21 -- f21 green
  - e5 -- f5 blue
  - e4 -- f4 purple
  - g5 -- g18 blue
  - h11 -- h22 white
  - d4 -- d15 purple
  - d18 -- d28 pink
  - i16 -- i26 brown
  - c13 -- c20 yellow
  - i7 -- i13 yellow
  - c21 -- c26 green
  - c5 -- c9 blue
  - h4 -- h8 purple
  - c27 -- c29 orange
  - g27 -- g29 orange
  - g19 -- g21 green
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/07-clock-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 8 Window check breadboard 2/2 (unit 6)
board: half
parts:
  PS:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  XT:
    type: device
    at: top
    label: Links (top)
    pins: [MU1, MU2, W59, O2, XA, ST2, X]
  XB:
    type: device
    at: bottom
    label: Links (bottom)
    pins: [MT2, MT1, MT0, MU3, MU0, LDHU, SET, O8, LDHT, WH]
  U38: dip14 @ e6 74HC32
  U39: dip14 @ e14 74HC32
  U43: dip14 @ e22 74HC02
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t1 black
  - +t2 -- +b2 red
  - -t2 -- -b2 black
  - XT.MU1 -- a10 orange
  - XT.MU2 -- a11 yellow
  - XT.W59 -- a16 green
  - XT.O2 -- a17 blue
  - XT.XA -- a18 purple
  - XT.ST2 -- a19 white
  - XT.X -- a20 pink
  - XB.MT2 -- j6 pink
  - XB.MT1 -- j7 brown
  - XB.MT0 -- j9 gray
  - XB.MU3 -- j10 orange
  - XB.MU0 -- j15 yellow
  - XB.LDHU -- j22 green
  - XB.SET -- j23 brown
  - XB.O8 -- j24 blue
  - XB.LDHT -- j25 purple
  - XB.WH -- j27 white
  - a6 -- +t6 red
  - a14 -- +t14 red
  - a22 -- +t22 red
  - j12 -- -b12 black
  - j20 -- -b20 black
  - j28 -- -b28 black
  - a27 -- -t27 black
  - a28 -- -t28 black
  - e5 -- f5 orange
  - e13 -- f13 yellow
  - e21 -- f21 green
  - e4 -- f4 blue
  - e29 -- f29 purple
  - g4 -- g17 blue
  - g19 -- g29 purple
  - d12 -- d21 green
  - c15 -- c23 white
  - h14 -- h21 green
  - c7 -- c13 yellow
  - d4 -- d9 blue
  - d25 -- d29 purple
  - b20 -- b24 pink
  - b5 -- b8 orange
  - h5 -- h8 orange
  - h23 -- h26 brown
  - h11 -- h13 yellow
  - i16 -- i18 gray
```

</details>

- The two boards carry the six ICs of the window check (U36 to U40, U43). Signals that come from off the breadboard (ST0 to ST2, MT0 to MT2, MU0 to MU3 and so on) come in from the upper box, and signals that go out (ACC, LDHU and so on) leave to the lower box.
- P on the lower box of Figure 7 is the input for the on-the-hour pulse. Bring it from OUT on the board of [2-4](04-state-machine.md) to 2A of U37.
- ACC is made on the board of Fig. 7 and passed to the board of Fig. 9 (U41, U44).

### Breadboard 4: synchronization and setting

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/07-clock-3.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 9 Sync flag and setting, breadboard (unit 7)
board: full
parts:
  PS:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  XT:
    type: device
    at: top
    label: Links (top)
    pins: [NSY]
  XB:
    type: device
    at: bottom
    label: Links (bottom)
    pins: [SET, SETN, ACC, SYD1, RS, SYD, CLK]
  AD:
    type: device
    at: bottom
    label: AD3 (Logic)
    pins: [DIO0, GND]
  R14: resistor b4 b8 10k
  S14: switch e4 e7
  C14: capacitor/ceramic b10 b12 1u
  R15: resistor b15 b19 100k
  C15: capacitor/electrolytic d15 d18 10u v=16V
  U45: dip14 @ e24 CD40106B
  U41: dip14 @ e34 74HC32
  U44: dip14 @ e44 74HC74
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t1 black
  - +t2 -- +b2 red
  - -t2 -- -b2 black
  - XT.NSY -- a30 brown
  - XB.SET -- j28 purple
  - XB.SETN -- j29 gray
  - XB.ACC -- j35 pink
  - XB.SYD1 -- j36 orange
  - XB.RS -- j39 yellow
  - XB.SYD -- j45 green
  - XB.CLK -- j46 blue
  - AD.DIO0 -- i46 blue
  - AD.GND -- -b52 black
  - j44 -- +b44 red
  - j47 -- +b47 red
  - a8 -- +t8 red
  - a19 -- +t19 red
  - a24 -- +t24 red
  - a34 -- +t34 red
  - a44 -- +t44 red
  - a45 -- +t45 red
  - a48 -- +t48 red
  - j30 -- -b30 black
  - j40 -- -b40 black
  - j50 -- -b50 black
  - a7 -- -t7 black
  - a12 -- -t12 black
  - a18 -- -t18 black
  - a25 -- -t25 black
  - a27 -- -t27 black
  - a35 -- -t35 black
  - a36 -- -t36 black
  - a46 -- -t46 black
  - a47 -- -t47 black
  - e10 -- f10 orange
  - e31 -- f31 yellow
  - e15 -- f15 green
  - e32 -- f32 blue
  - e41 -- f41 purple
  - e33 -- f33 white
  - g10 -- g24 orange
  - g34 -- g48 white
  - h15 -- h26 green
  - h28 -- h38 purple
  - d31 -- d39 yellow
  - d4 -- d10 orange
  - g25 -- g31 yellow
  - c32 -- c38 blue
  - i27 -- i32 blue
  - b29 -- b33 white
  - i38 -- i41 purple
  - i35 -- i37 pink
  - d40 -- d41 purple
  - i33 -- i34 white
```

</details>

### Breadboard 5: +1 buttons

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/07-clock-4.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 10 Minute and hour +1 buttons (unit 5)
board: half
parts:
  PS:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  XB:
    type: device
    at: bottom
    label: Links (bottom)
    pins: [ENMU, ENM, CM, CMB]
  S1: button @ f3
  S2: button @ f7
  R1: resistor j3 +b3 10k
  C3: capacitor j5 -b5 1u
  R2: resistor j7 +b7 10k
  C4: capacitor j9 -b9 1u
  U47: dip14 @ e12 74HC14
  U48: dip14 @ e21 74HC32
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t1 black
  - +t29 -- +b29 red
  - -t30 -- -b30 black
  - a3 -- -t3 black
  - a7 -- -t7 black
  - a12 -- +t12 red
  - j18 -- -b18 black
  - j16 -- -b16 black
  - a13 -- -t13 black
  - a15 -- -t15 black
  - a17 -- -t17 black
  - a21 -- +t21 red
  - j27 -- -b27 black
  - a22 -- -t22 black
  - a23 -- -t23 black
  - a25 -- -t25 black
  - a26 -- -t26 black
  - h5 -- h12 white
  - i9 -- i14 white
  - g13 -- g22 green
  - h15 -- h25 green
  - XB.ENMU -- j21 orange
  - XB.ENM -- j23 orange
  - XB.CM -- j24 purple
  - XB.CMB -- j26 purple
```

</details>

- The buttons S1 (minute +1) and S2 (hour +1) are inserted across the gap. The upper row goes to the − rail; the lower row is the button node, pulled to the + rail by R1 and R2 (10 kΩ), with C3 and C4 (1 µF) to the − rail.
- The button nodes go to 1A and 2A of U47 (74HC14) (white), and 1Y and 2Y to 1B and 2B of U48 (74HC32) (green).
- ENMU of the lower box (from the gate board of 2-6) goes to 1A of U48, and ENM to the minute counter (U23, U34). CM (from U34D of the minutes) goes to 2A, and CMB to the CMB terminal of the board of Fig. 7 (3A of U40).
- The inputs of unused gates go to the − rail (PIN 5, 9, 11, 13 of U47; PIN 9, 10, 12, 13 of U48).

### The counters and display are shown by wiring tables

The seconds, minutes and hours counters (U21 to U26), their gates (U33 to U35, U42) and the display (U27 to U32) repeat the same shape,
needing two or three ICs and about 30 wires per digit. Drawing two or more digits on one board makes the wires overlap and unreadable, so
no wiring diagram is drawn; they are shown by wiring tables. **Wire the schematics (Fig. 1 of 2-6, and Figs. 1, 2 and 6 of this exercise) to the IC pins in the order of the following tables.**

The 74HC163 counters. PIN 1 (CLR) and PIN 16 (VCC) go to +5 V, PIN 2 (CLK) to CLK, PIN 8 (GND) to GND; PIN 15 (RCO) is not used (TICK only on U20).
ENP (PIN 7) and ENT (PIN 10) connect to the same signal.

| Part | Digit | A to D (PIN 3 to 6) | ENP, ENT (PIN 7, 10) | LOAD (PIN 9) | QA to QD (PIN 14 to 11) |
| --- | --- | --- | --- | --- | --- |
| U20 | divide by 8 | GND GND GND VCC | VCC | LDD | — — — — |
| U21 | ones digit of the seconds | GND GND GND GND | TICK | LDSU | SU0 SU1 SU2 SU3 |
| U22 | tens digit of the seconds | GND GND GND GND | ENST | LDST | ST0 ST1 ST2 ST3 |
| U23 | ones digit of the minutes | GND GND GND GND | ENM | LDMU | MU0 MU1 MU2 MU3 |
| U24 | tens digit of the minutes | GND GND GND GND | ENMT | LDMT | MT0 MT1 MT2 MT3 |
| U25 | ones digit of the hours | GND GND GND GND | ENH | LDHU | HU0 HU1 HU2 HU3 |
| U26 | tens digit of the hours | GND GND GND GND | ENHT | LDHT | HT0 HT1 HT2 HT3 |

The gate ICs (PIN 14 to +5 V, PIN 7 to GND). Connect the inputs of unused gates to GND.

| Part | Pins | Expression |
| --- | --- | --- |
| U33A | 1, 2 → 3 | SU9 = SU3 and SU0 |
| U33B | 4, 5 → 6 | ENST = SU9 and TICK |
| U33C | 9, 10 → 8 | ST5 = ST2 and ST0 |
| U33D | 12, 13 → 11 | ENMU = ST5 and ENST |
| U34A | 1, 2 → 3 | MU9 = MU3 and MU0 |
| U34B | 4, 5 → 6 | ENMT = MU9 and ENM |
| U34C | 9, 10 → 8 | MT5 = MT2 and MT0 |
| U34D | 12, 13 → 11 | CM = MT5 and ENMT |
| U35A | 1, 2 → 3 | HU9 = HU3 and HU0 |
| U35B | 4, 5 → 6 | ENHT = HU9 and ENH |
| U35C | 9, 10 → 8 | H3 = HU1 and HU0 |
| U35D | 12, 13 → 11 | H23 = H3 and HT1 |
| U42A | 2, 3 → 1 | LDSU = NOR (RS, ENST) |
| U42B | 5, 6 → 4 | LDST = NOR (RS, ENMU) |
| U42C | 8, 9 → 10 | LDMU = NOR (RS, ENMT) |
| U42D | 11, 12 → 13 | LDMT = NOR (RS, CM) |

## Probing

The instrument is the Analog Discovery 3 (AD3). The logic signals are seen with the logic analyzer (DIO).
Connections: DIO0 = CLK (`i46` of Fig. 9), DIO12 = ACC (`j29` of Fig. 7), DIO1 to DIO7 = seconds (as in Fig. 2 of 2-6), DIO8 to DIO11 = ones digit of the minutes MU0 to MU3 (PIN 14 to 11 of U23. Remove ENMU, which was on DIO8 in 2-6), DIO13 = TICK (RCO of U20, PIN 15), DIO14 = HU0 (PIN 14 of U25). The GND of the AD3 goes to the − rail of Figs. 7 and 9. The supply stays the `Power 5V` box (with the display, six digits take about 360 mA (up to 60 mA per digit), more than the rough guide for the USB-powered Supplies (1 W for the two rails, 200 mA at 5 V)).
The crystal oscillator waveform and the 8 Hz and TICK were seen in Figs. 3 and 4 of 2-5, and the carry of the seconds in Fig. 4 of 2-6. This exercise looks at the on-the-hour reset, which can be seen only when the whole is built.
(This exercise has no oscilloscope figure. See the clock waveform in Fig. 4 of 2-5)
The next figure is **the expected screen calculated from the design**, not measured.

### Reset by the on-the-hour pulse

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/logic/07-clock.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 11 On-the-hour reset, hour +1 (calc.)
device: ad3
window: 2.5s
sample: 1kHz
signals:
  CLK: dio0 clock 8Hz
  ACC: dio12 edges 0s=0 0.5s=1 0.625s=0
  TICK: dio13 edges 0s=0 0.125s=1 0.25s=0 1.5s=1 1.625s=0
  SU: dio1..dio4 counter on CLK rising sequence 4 4 5 5 5 0 0 0 0 0 0 0 0 1 1 1 1 1 1 1 1
  ST: dio5..dio7 counter on CLK rising sequence 4 4 4 4 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
  MU: dio8..dio11 counter on CLK rising sequence 9 9 9 9 9 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
  HU0: dio14 edges 0s=0 0.625s=1
buses:
  Sec1: SU3..SU0 dec
  Sec10: ST2..ST0 dec
  Min1: MU3..MU0 dec
cursors: [0.5625s, 1.5625s]
```

</details>

The on-the-hour pulse returns the minutes and seconds to 0 and adds 1 to the hour.

## Values to check

Readings of Fig. 11 (calculated). Check them with the logic analyzer.

| Where to look | Value to check | Reading by check |
| --- | --- | --- |
| cursor X1 (562.5 ms, while ACC is H) | still 10:59:45 | Sec1 5, Sec10 4, Min1 9, HU0 0 |
| cursor X2 (1.563 s, the TICK one second after the reset) | minutes and seconds 0, ones digit of the hours becomes 1 | Sec1 0, Sec10 0, Min1 0, HU0 1, TICK 1 |
| sequence of the ones digit of the seconds | 4 → 5 → 0 (625 ms) → 1 (1.625 s) | 4@0, 5@250 ms, 0@625 ms, 1@1625 ms |
| ΔX (Δ is delta) | 1 second from the reset to the next TICK | 1.000 s (1.000 Hz) |

- After the one clock in which ACC was H, at the rising edge at 0.625 s the seconds and minutes become 0, and the ÷ 8 loads 8 and starts counting again. The first TICK goes H 8 clocks later (1.5 seconds), and at 1.625 s the seconds become 01. The ones digit of the hours goes 0 → 1 (10 → 11 o'clock).

### Calculations and estimates (not verified)

The following numbers are calculations from the design and estimates from typical values, not measured.

| Item | Estimate | Basis |
| --- | --- | --- |
| debouncing of the set button and +1 buttons | 10 ms | 10 kΩ × 1 µF |
| speed of advance with the +1 buttons | 8 per second. About 7.4 seconds to advance the minutes by 59, about 2.9 seconds to advance the hours by 23 | CLK 8 Hz |
| H length of the power-on reset | about 0.9 seconds (0.6 to 1.3 seconds) | RC = 1 second, 1 × ln (5 ÷ (5 − 2.9)) with a Schmitt threshold of 2.9 V (typical value) |
| time to hold the set button | 0.125 seconds or more | one CLK period. The power-on reset of about 0.9 seconds is enough |
| precision of synchronization | ± 0.125 seconds + detection delay of the time signal | set on the 8 Hz grid |
| display current | about 9 mA per segment, up to about 60 mA per digit | 330 Ω, LED forward voltage 2 V (assumed) |

Cautions when building:

- The estimates of the crystal oscillation and load capacitance are in "Values to check" of 2-5.
- Always connect the unused inputs of the gate ICs to GND. Left floating, they raise the supply current and make the operation unstable.
- After turning on the power or pressing the set button, the "not synchronized" LED stays lit until the first on-the-hour pulse. It stays not synchronized even after setting with the +1 buttons.

## Verification with LTspice

The logic of the counters, the window check and the synchronization is out of scope for SPICE. Only the analog values were checked with `sim/07-clock.cir` (the LED is an assumed red model, and the 100 Ω output resistance of the CD4511B is an assumption. Not measured).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| time PON is H at power-on (100 kΩ × 10 µF, threshold 2.9 V) | about 0.9 seconds | 0.87 seconds (0.58 to 1.27 seconds for thresholds 2.2 to 3.6 V) | Agrees |
| debouncing of the set button and +1 buttons (10 kΩ × 1 µF) | about 10 ms | 10 ms | Agrees |
| current of one segment of the 7-segment display (330 Ω) | about 9 mA | 7.0 mA (with 100 Ω output resistance; 9.1 mA at 0 Ω) | Agrees (7 to 9 mA depending on the output resistance of the CD4511B) |

</details>

The load capacitance of the crystal and the division ratio for 8 Hz were checked in "Verification with LTspice" of 2-5.

## Sources

Original work. See also: [TI SN74HC163 datasheet (SCLS298D)](https://www.ti.com/lit/ds/symlink/sn74hc163.pdf),
[TI CD4511B datasheet](https://www.ti.com/lit/ds/symlink/cd4511b.pdf),
[TI CD40106B datasheet](https://www.ti.com/lit/ds/symlink/cd40106b.pdf),
[TI SN74HC74 datasheet (SCLS094F)](https://www.ti.com/lit/ds/symlink/sn74hc74.pdf),
[TI SN74HC14 datasheet (SCLS085L)](https://www.ti.com/lit/ds/symlink/sn74hc14.pdf),
[Seven-segment display (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/7セグメントディスプレイ).
