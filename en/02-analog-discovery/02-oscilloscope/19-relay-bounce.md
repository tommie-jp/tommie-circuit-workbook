---
book: analog-discovery
chapter: 2
id: 2-19
title: Relay contact bounce
tier: 200
source: 自作
board: BB
ja: f0e57c13107d0c6b91289a42fcb333fb19f1496c
---

# 2-19 Relay contact bounce

The metal contacts of a relay or switch spring back several times at the moment they close, opening and closing
repeatedly before they settle. This is **contact bounce**. To the eye and ear it is one "click", but one bounce lasts a
few tens of µs, and when the contact is connected to a microcontroller input, one operation is counted many times. The
relay driver circuit of 7-1 of the circuit book is used as it is, with one resistor added on the contact side, and the
Single trigger catches **the time from current into the coil until the contact closes (operate time) and the bounce after it closes**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/19-relay-bounce.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Contact NO1 pulled to GND by 1 kΩ, seen on CH1
parts:
  VCC: vcc 5,2 5V
  D1:  diode 3,6 3,3 1N4148
  K1:  relay 5.88,5 r180 mirror G5V-2
  Q1:  npn 5,8
  R1:  resistor 2,8 4,8 1k
  IN:  port 2,8
  G1:  ground 5,9
  R2:  resistor 9,7 9,10 1k
  M1:  voltmeter 11,7 11,10 l=$\mathrm{CH1}$
  G2:  ground 9,10
  M2:  voltmeter 1,6 1,9 l=$\mathrm{CH2}$
  G4:  ground 1,9
wires:
  - 5,2 -- 5,3 -- 3,3
  - K1.A2 |- 5,3
  - K1.A1 |- 5,6
  - 3,6 -- 5,6 -- Q1.C
  - 4,8 -- Q1.B
  - Q1.E -- 5,9
  - K1.COM1 |- 5,3
  - K1.NO1 |- 9,7
  - 9,7 -- 11,7
  - 9,10 -- 11,10
  - 3,6 -- 1,6
style:
  grid: on
  pitch: 1.2
```

</details>

- The driver side is the same as 7-1. When IN (W1 of the AD3, 0 V / 5 V) goes H, Q1 (2SC1815) saturates and about
  94 mA flows through the coil (A1-A2 of K1). D1 is the flyback diode
- On the contact side, COM1 is at 5 V and NO1 is pulled to GND by R2 (1 kΩ). With the contact open NO1 is 0 V; closed, it is 5 V. CH1 watches NO1
- CH2 is the collector of Q1. It falls from 5 V to 0.29 V the moment Q1 turns on, so it marks **the time the voltage is applied to the coil**. This is used as the trigger
- The contact carries 5 V / 1 kΩ = 5 mA, far below the contact rating of the G5V-2 (2 A at 30 V DC)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/19-relay-bounce.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Contact on 1+, collector on 2+ (W1 is IN)
board: half
parts:
  PSU:
    type: device
    at: top
    label: Supply 5V (AC adapter)
    pins: ["+", "-"]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (W1, Scope)
    pins: [W1, 2+, 1-, 2-, GND, 1+]
  K1: relay @ f10
  Q1: transistor i4(E) i5(C) i6(B) 2SC1815
  R1: resistor f1 f6 1k
  D1: diode i10(A) i13(K) 1N4148
  R2: resistor g17 g21 1k
wires:
  - PSU.+ -- +t2 red
  - PSU.- -- -t3 black
  - +t10 -- a10 red
  - g5 -- g10 yellow
  - j4 -- -b4 black
  - AD.W1 -- j1 orange
  - AD.2+ -- j5 blue
  - AD.1- -- -b7 black
  - AD.2- -- -b9 black
  - AD.GND -- -b11 black
  - AD.1+ -- j17 green
  - g13 -- +b13 red
  - j21 -- -b21 black
  - +t30 -- +b30 red
  - -t29 -- -b29 black
```

</details>

- From Fig. 2 of 7-1 the LED and 330 Ω are removed, R2 (1 kΩ) is put between NO1 (column 17) and column 21, and column 21 is taken to the bottom − rail (GND)
- 1+ (green) is on column 17 of NO1 (`j17`), and 2+ (blue) on column 5 of the Q1 collector (`j5`). W1 (orange) is on column 1 of IN. 1−, 2− and GND go to the bottom − rail
- The coil supply is a 5 V AC adapter or bench power supply (as in 7-1). The coil (about 94 mA, 0.47 W) fits the rough guide for the USB-powered Supplies (1 W for the two rails), but a separate supply protects the AD3 from the back EMF at the moment the coil is switched off.
  Always connect the AD3 GND and the − of the external supply on the bottom − rail

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Square, 5 Hz, Amplitude 2.5 V, Offset 2.5 V (0 V / 5 V; the relay switches on and off every 100 ms) |
| Scope (CH1, CH2) | DC, both 1 V/div, 0 V one division from the bottom |
| Time | 1 ms/div for Fig. 3, 50 µs/div for Fig. 4. In both, the trigger position is one division from the left |
| Trigger (Fig. 3) | Normal, CH2, Falling, 2.5 V (the collector falls = voltage is applied to the coil) |
| Trigger (Fig. 4) | Normal, CH1, Rising, 2.5 V (the moment the contact first closes) |
| Capture | **Single**. Capture one at a time and see that the number and length of the bounces differ every time |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/19-relay-bounce-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Contact (CH1) closes 3.5 ms after CH2 falls
time: 1ms/div
trigger: ch2 falling 2.5V at -4div
ch1: {wave: "= 5V * (step(t - 3.5ms) - step(t - 3.56ms) + step(t - 3.61ms) - step(t - 3.67ms) + step(t - 3.71ms) - step(t - 3.75ms) + step(t - 3.8ms))", range: 1V/div, position: -3div}
ch2: {wave: = 5V - 4.71V * step(t), range: 1V/div, position: -3div}
cursors: [0, 3.5ms]
measure: [vmax, vmin]
```

</details>

Fig. 3 is an assumed figure. From X1 (the moment the collector falls) to X2 (the moment the contact first closes) is the
**operate time**, taken here as 3.5 ms. CH1 returning to 0 V several times right after closing is the bounce. At
1 ms/div it looks only like a bundle of thin vertical lines, so Fig. 4 zooms in.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/19-relay-bounce-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Contact closing, zoomed - 3 bounces in 0.3 ms
time: 50us/div
trigger: ch1 rising 2.5V at -4div
ch1: {wave: "= 5V * (step(t) - step(t - 60us) + step(t - 110us) - step(t - 170us) + step(t - 210us) - step(t - 250us) + step(t - 300us))", range: 1V/div, position: -3div}
ch2: {wave: dc 0.29V, range: 1V/div, position: -3div}
cursors: [0, 300us]
measure: [vmax, vmin]
```

</details>

Fig. 4 is also an assumed figure; the number and spacing of the bounces change every time. From X1, where it first
closes, to X2, where it closes for the last time and stays settled, is the **bounce time**, here 0.3 ms. CH1 moves
between 5 V and 0 V without values in between because R2 pulls NO1 to 0 V the moment the contact opens.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| K1 | Relay (Omron G5V-2, 5 V) | coil resistance 50 Ω, rated coil current 100 mA |
| Q1 | NPN transistor | 2SC1815 |
| R1 | Resistor (base) | 1 kΩ |
| D1 | Small-signal diode (flyback) | 1N4148 |
| R2 | Resistor (contact pull-down) | 1 kΩ |
| — | Power supply | 5 V AC adapter or bench power supply (to protect the AD3 from the back EMF of the relay coil; the coil draws about 94 mA) |
| — | Instrument | AD3 W1 (IN) and Scope (1+ = NO1, 2+ = collector) |

## Values to check

The time values are **rough guides** read from the values in the G5V-2 datasheet
([Omron G5V-2](https://omronfs.omron.com/en_US/ecb/products/pdf/en-g5v_2.pdf)) and its characteristic graphs (the
12 V model, a distribution over 50 samples). The distribution of the 5 V model is not given.

| Item | Expected value | How to read it, source |
| --- | --- | --- |
| operate time (voltage on the coil → contact closes) | 7 ms or less. The peak of the distribution is 3 to 4 ms | Operate time in the datasheet (7 ms max.) and the distribution graph. X1→X2 in Fig. 3 |
| bounce time on operate | 0.15 to 0.6 ms (mostly 0.2 to 0.5 ms) | Operating bounce time in the distribution graph. X1→X2 in Fig. 4 |
| release time (coil switched off → contact opens) | 3 ms or less (longer with D1) | Release time (3 ms max.). D1 makes the coil current decay slowly, so it is later than the datasheet value |
| bounce time on release | 1.2 to 4 ms | Release bounce time in the distribution graph. On opening, NO1 falls to 0 V and then returns to 5 V a few times |
| coil current | about 94 mA | (5 − 0.29) V / 50 Ω. Same as 7-1 |
| NO1 with the contact closed | 5.0 V | the 5 V of COM1 comes out as it is (the contact resistance is 50 mΩ or less, so at 5 mA only 0.25 mV is dropped) |

How to check:

1. With the settings of Fig. 3, repeat Single about 10 times and write down the operate time and the number of bounces each time. The operate time is nearly the same, while the number and length of the bounces differ every time
2. Change the trigger to Rising on CH2 (the moment the coil is switched off) to watch the release. As seen in 7-1, the
   collector rises for an instant to 5.8 V, and NO1 falls a few ms later. The bounce on opening is often longer than on closing
3. To remove the bounce, put an RC on NO1 (for example 10 kΩ and 100 nF, τ (tau) = 1 ms) and receive it with the Schmitt
   trigger of 2-17. The RC smooths out the short 0 V dips of the bounce, and the Schmitt trigger stops the output from
   wobbling near the threshold. With a microcontroller, wait a few ms in software

**The point is to capture one at a time with Single.** In Run the screen is overwritten every 100 ms and the shape of the
bounce differs every time, so only blurred vertical lines remain on the screen. With Persistence (2-7), you can also
overlay several captures and see "the range over which the bounce lasts" as a band.

## Verification with LTspice

Contact bounce is mechanical motion, so SPICE cannot draw it. `sim/19-relay-bounce.cir` checks only the driver side
(the same model as 7-1; the coil inductance is **assumed** to be 100 mH, not measured).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| coil current | about 94 mA | 94.1 mA | Agrees |
| Q1 collector (saturated) | 0.29 V | 0.293 V | Agrees |
| base current | about 4 mA | 4.01 mA | Agrees |
| collector peak at the moment the coil is switched off | 5.8 V | 5.84 V | Agrees |
| until the coil current reaches 75 mA (75 % of rated) | — (part of the 3 to 4 ms operate time) | 3.03 ms | Rough guide. A value with L taken as 100 mH; it does not include the time the contact takes to move |
| from switch-off until the coil current falls to 10 mA (with D1) | release is delayed | 2.95 ms | Rough guide. Agrees in direction with the release being later than in the datasheet's measurement without D1 |

</details>

## Sources

Original work. The driver circuit is 7-1 of the circuit book. The distributions of operate time, release time and bounce
time are from the [Omron G5V-2 datasheet](https://omronfs.omron.com/en_US/ecb/products/pdf/en-g5v_2.pdf).

See also: [Contact bounce (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/チャタリング), [Relay (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/リレー)
