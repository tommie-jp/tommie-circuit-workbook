---
book: analog-discovery
chapter: 7
id: 7-17
title: Evaluating a debouncing circuit (Static I/O + Scope)
tier: 200
source: 自作 (計器の操作は WaveForms のヘルプの Static I/O と Scope)
board: BB
ja: cc48e39bc4692a24ee651cdc79d305120486b0b0
---

# 7-17 Evaluating a debouncing circuit (Static I/O + Scope)

7-9 caught contact bounce with Logic, and 10-9 of the circuits book built a circuit that removes it with RC + a Schmitt trigger (74HC14).
This exercise **evaluates** that circuit. Looking at a single waveform may only show a press that happened to go well. So two 4-bit counters of a 74HC393
(two in one IC) are added, and the LEDs of Static I/O read **the number of pulses counted from the output Y1 that passes through the RC and from the output Yraw that does not**.
Press many times and check that "presses = count of Y1" holds, find where it breaks as C1 is made smaller, and measure the delay after a press with Scope.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/17-debounce-evaluation.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 74HC393 counts both outputs of the 10-9 RC + 74HC14
parts:
  VCC: vcc 2,1 5V
  R1: resistor 2,1 2,3 10k
  SW: button 2,3 2,5 l=$\mathrm{SW}$
  GSW: ground 2,5
  R2: resistor 3,3 5,3 10k
  C1: capacitor 5,4 5,6 1u
  GC1: ground 5,6
  U1A: not 8,3 74HC14
  U1B: not 8,8 74HC14
  U2: ic 14,6 74HC393
  VCC: vcc 14,3.25 5V
  G9: ground 14,9
  LA:
    type: device
    at: 20,6
    label: AD3 Logic (Static I/O)
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7]
wires:
  - 2,3 -- 3,3
  - 5,3 -- 5,4
  - 5,3 -- U1A.in
  - 3,3 -- 3,8 -- U1B.in
  - U1A.out -- 10,3
  - U2.1CLK -| 10,3
  - U1B.out -- 10,8
  - U2.2CLK -| 10,8
  - U2.VCC |- 14,3.25
  - U2.GND |- 13.5,9
  - U2.1CLR |- 14,9
  - U2.2CLR |- 14.5,9
  - 13.5,9 -- 14,9
  - 14,9 -- 14.5,9
  - U2.1QA -- 18.5,4.5
  - 18.5,4.5 -- 18.5,5.25
  - 18.5,5.25 -- LA.DIO0
  - U2.1QB -- 18,5
  - 18,5 -- 18,5.5
  - 18,5.5 -- LA.DIO1
  - U2.1QC -- 17.5,5.5
  - 17.5,5.5 -- 17.5,5.75
  - 17.5,5.75 -- LA.DIO2
  - U2.1QD -- LA.DIO3
  - U2.2QA -- 17,6.5
  - 17,6.5 -- 17,6.25
  - 17,6.25 -- LA.DIO4
  - U2.2QB -- 17.5,7
  - 17.5,7 -- 17.5,6.5
  - 17.5,6.5 -- LA.DIO5
  - U2.2QC -- 18,7.5
  - 18,7.5 -- 18,6.75
  - 18,6.75 -- LA.DIO6
  - U2.2QD -- 18.5,8
  - 18.5,8 -- 18.5,7
  - 18.5,7 -- LA.DIO7
notes:
  - text 1,10 small left: "Scope 1+ on A, 2+ on B (as 10-9). U1, U2 on V+ 5 V"
  - text 1,10.5 small left: "Unused U1 (74HC14) inputs 5, 9, 11, 13 to GND"
style:
  grid: on
```

</details>

- The left half is the same as 10-9. Not pressed, A and B are at 5 V. Pressed, A drops to 0 V, while B falls slowly through R2 and C1 with τ (tau) = 10 kΩ (ohm) × 1 µF (microfarad) = 10 ms
- U1A (input pin 1, output pin 2) takes B and gives Y1; U1B (pins 3 and 4) takes A directly and gives Yraw. Both go H when the button is pressed
- U2 (74HC393) is a 4-bit counter that counts one on each **falling edge** of CLK. Y1 goes to 1CLK and Yraw to 2CLK. 1CLR and 2CLR (H resets to 0) are tied to GND,
  so the counters keep counting. Y1 falls once on release, so each press and release advances it by one. Yraw also falls each time A bounces back
- 1QA–1QD go to DIO0–DIO3, and 2QA–2QD to DIO4–DIO7. The 5 V outputs enter the DIOs, but the DIO of the AD3 tolerates up to 5 V (7-9)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/17-debounce-evaluation.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (10-9 left, 74HC393 right)
board: half
parts:
  PS:
    type: device
    at: top
    label: AD3 Supplies, Scope
    pins: [V+, GND, 1+, 1-, 2+, 2-]
  LB:
    type: device
    at: top
    label: AD3 DIO4-7
    pins: [DIO4, DIO5, DIO6, DIO7]
  LA:
    type: device
    at: bottom
    label: AD3 DIO0-3
    pins: [DIO0, DIO1, DIO2, DIO3]
  R1: resistor b1 b3 10k
  SW: button @ e3
  R2: resistor b5 b8 10k
  C1: capacitor/ceramic i8 i10 1u
  U1: dip14 @ e14 74HC14
  U2: dip14 @ e24 74HC393
wires:
  - PS.V+ -- +t2 red
  - PS.GND -- -t4 black
  - -t21 -- -b21 black
  - a1 -- +t1 red
  - j3 -- -b3 black
  - j10 -- -b10 black
  - e8 -- f8 orange
  - h8 -- h14 orange
  - d5 -- d12 yellow
  - e12 -- f12 yellow
  - g12 -- g16 yellow
  - a14 -- +t14 red
  - a15 -- -t15 black
  - a17 -- -t17 black
  - a19 -- -t19 black
  - j18 -- -b18 black
  - j20 -- -b20 black
  - PS.1+ -- a5 blue
  - PS.1- -- -t6 black
  - PS.2+ -- a8 green
  - PS.2- -- -t9 black
  - i15 -- i24 white
  - j17 -- j22 purple
  - f22 -- e22 purple
  - b22 -- b25 purple
  - a24 -- +t24 red
  - j25 -- -b25 black
  - a26 -- -t26 black
  - j30 -- -b30 black
  - LA.DIO0 -- j26 yellow
  - LA.DIO1 -- j27 green
  - LA.DIO2 -- i28 blue
  - LA.DIO3 -- j29 orange
  - LB.DIO4 -- a27 yellow
  - LB.DIO5 -- a28 green
  - LB.DIO6 -- a29 blue
  - LB.DIO7 -- a30 orange
```

</details>

- Columns 1–20 are the same as Fig. 2 of 10-9 (with R3, the LED and the Logic wires removed). U1 is in columns 14–20
- U2 (74HC393) is in columns 24–30, with pin 1 (1CLK) at the lower left, f24. Pin 14 VCC (top of column 24) goes to the + rail; pin 7 GND (bottom of column 30), pin 2 1CLR (bottom of column 25) and pin 12 2CLR (top of column 26) go to the − rail
- Y1 (pin 2 of U1, bottom of column 15) goes by a white wire to 1CLK (bottom of column 24). Yraw (pin 4 of U1, bottom of column 17) goes by a purple wire out to column 22, across the gap and up to 2CLK (column 25)
- 1QA–1QD (bottom of columns 26–29) go to DIO0–DIO3 of the lower AD3 box, and 2QA–2QD (top of columns 27–30) to DIO4–DIO7 of the upper box. There is one AD3; the figure splits its terminals into three boxes
- The upper and lower − rails are joined at column 21

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Static I/O | Set group 7-0 to Bit I/O and DIO0–DIO7 to LED (input display). DIO3–DIO0 are the count of Y1 and DIO7–DIO4 the count of Yraw (binary, least significant on the right) |
| Scope CH1 (1+), CH2 (2+) | A and B. 1 V/div, 0 V one division from the bottom. 250 µs/div for the bounce, 10 ms/div for the delay. Trigger on the falling edge of CH1 at 2.5 V, Single |

**Evaluation procedure**: (1) Note the two counts right after power-on (they are not necessarily 0). (2) Press and release the button 5 times, about 1 s apart.
(3) Read how far each count has advanced. They are 4 bits, so they wrap to 0 at 16; reading after at most 5 presses at a time avoids confusing a full wrap.
(4) Repeat this 3 times and judge from the total of 15 presses. (5) Change C1 to 0.1 µF and 0.01 µF and do the same.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/17-debounce-evaluation.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 After a press, A (CH1) bounces, B (CH2) only sags
time: 250us/div
trigger: ch1 falling 2.5V at -4div
ch1: {wave: = 5V * (step(-t) + step(t - 0.3ms) * step(0.6ms - t) + step(t - 1ms) * step(1.3ms - t)), range: 1V/div, position: -3div}
ch2: {wave: = 5V * (step(-t) + step(t) * exp(-t / 10ms)), range: 1V/div, position: -3div}
cursors: [0.45ms, 1.15ms]
measure: [vmax, vmin]
```

</details>

Fig. 3 is an ideal screen calculated from an assumed bounce, not a measurement (the contact is taken to open at 0.3–0.6 ms and 1.0–1.3 ms after the press, the same assumption as 10-9).
X1 and X2 are where A has bounced back to 5 V; B is at 4.78 V and 4.46 V there. That is far above V<sub>T−</sub> of the 74HC14 (about 1.7 V, a rough guide at 5 V), so Y1 does not move.
B in the figure leaves out the small recharge during the bounces (10-9's LTspice run, which includes it, gives a minimum of 4.62 V).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Schmitt-trigger inverter (6 gates) | 74HC14 (DIP-14) |
| U2 | 4-bit binary counter (2 counters) | 74HC393 (DIP-14) |
| R1, R2 | Resistor (1/4 W) | 10 kΩ × 2 |
| C1 | Multilayer ceramic capacitor | 1 µF (105). Changed to 0.1 µF (104) and 0.01 µF (103) for the evaluation |
| SW | Tactile switch | 1 |
| — | Power supply, instruments | Analog Discovery 3 (Supplies 5 V, Static I/O, Scope) |

## Values to check

The numbers are for 3 presses with the assumed bounce of LTspice (below). A real bounce changes with the way you press and with the part, so the count of Yraw may differ from these.

| C1 | Count of Y1 (3 presses) | Count of Yraw | Press to Y1 H | Release to Y1 L | Verdict |
| --- | --- | --- | --- | --- | --- |
| 1 µF | 3 (1 per press) | 9 (3 per press) | about 11 ms | about 17 ms | OK |
| 0.1 µF | 3 | 15 (5 per press) | about 1.9 ms | about 2.5 ms | OK (depends on how long the bounce lasts) |
| 0.01 µF | 15 (5 per press) | 15 | about 0.1 ms | — (switches on every bounce) | **Not OK** (the bounce passes to Y1) |

- If **count of Y1 = number of presses** holds over 15 presses, that C1 is enough for your button. Even one extra count means it is not
- Count of Yraw − number of presses is the number of extra counts caused by bounce. Compare it with the bounce count seen in 7-9
- Read the delay on Scope at 10 ms/div with the cursors, from the falling edge of A (the instant of the press) to where B, standing in for Y1, crosses V<sub>T−</sub>.
  A larger C1 is more reliable but lengthens the time from press to response. The evaluation is decided by both "no extra counts" and "not too slow"
- Yraw rises with C1 at 0.1 µF because A returns faster on release, so the bounce on release also gets through (with 1 µF, as 10-9 explains, A stops at 2.5 V and no release bounce appears)

## Verification with LTspice

`sim/17-debounce-count.cir` uses the same circuit and bounce assumption as 10-9 (two 0.3 ms bounces right after each press and each release), presses 3 times with C1 set to 1 µF, 0.1 µF and 0.01 µF,
and counts the falling edges of Y1 and Yraw (the direction the 74HC393 counts). The 74HC14 is replaced by the LTspice SCHMITT element (thresholds 2.8 V and 1.7 V, rough guides). Both the bounce and the thresholds are assumptions, not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Falling edges of Y1 (1 µF, 0.1 µF, 0.01 µF) | 3, 3, 15 | 3, 3, 15 | agrees |
| Falling edges of Yraw (same) | 9, 15, 15 | 9, 15, 15 | agrees |
| Press to Y1 H (1 µF, 0.1 µF, 0.01 µF) | about 11 ms, about 1.9 ms, about 0.1 ms | 11.4 ms, 1.85 ms, 0.11 ms | agrees (1 µF is the same as 10-9) |
| Release to Y1 L (1 µF, 0.1 µF) | about 17 ms, about 2.5 ms | 16.9 ms, 2.5 ms | agrees |

</details>

CH2 of Fig. 3 is the arithmetic 5 V × e<sup>−t/10 ms</sup>: 4.78 V at 0.45 ms and 4.46 V at 1.15 ms.

## Sources

Original work. Instrument names and operation from the WaveForms help (Static I/O Bit I/O, Scope).

See also: [Texas Instruments SN74HC14 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc14.pdf), [Texas Instruments SN74HC393 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc393.pdf), [Contact bounce (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/チャタリング)
