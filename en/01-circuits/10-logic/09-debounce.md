---
book: circuits
chapter: 10
id: 10-9
title: Debouncing — RC + Schmitt Trigger
tier: 200
source: 自作
ja: 3a685b731ca6d259cc185087fd56f689107ac209
---

# 10-9 Debouncing — RC + Schmitt Trigger

The contacts of a push button bounce for a few ms at the instant it is pressed and at the instant it is released, turning on and off many times (contact bounce).
To the human eye it is one press, but fast logic such as the T-FF of 10-5 or the 74HC595 of 10-6 counts each bounce,
and one press advances it by two or more.

In this exercise, an RC (resistor and capacitor) smooths out the bounce, and a Schmitt-trigger inverter, the 74HC14, turns the rounded voltage back into
a clean 0 / 1. For comparison, the contact voltage without the RC also goes into another inverter of the same 74HC14,
and the logic analyzer of the Analog Discovery 3 (AD3) shows that it puts out as many pulses as there are bounces.

## Equations checked in this experiment

When the button is pressed, the voltage V<sub>B</sub> of capacitor C1 falls toward 0 V through R2 with τ<sub>press</sub> = R2 · C1 (τ is tau).
When it is released, it returns toward 5 V through R1 + R2 with τ<sub>release</sub> = (R1 + R2) · C1. The delay until the output switches is

- On press: t = τ<sub>press</sub> · ln(5 V ÷ V<sub>T−</sub>)
- On release: t = τ<sub>release</sub> · ln(5 V ÷ (5 V − V<sub>T+</sub>))

V<sub>T+</sub> and V<sub>T−</sub> are the input thresholds of the 74HC14 (the voltages at which the output switches on the way up and on the way down).
There is a gap between the two (hysteresis), so even if the rounded voltage wobbles near a threshold, the output switches only once.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/circuit/09-debounce.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RC smooths the bounce, 74HC14 restores 0 and 1
parts:
  VCC: vcc 2,1 5V
  R1: resistor 2,1 2,3 10k
  SW: button 2,3 2,5 l=$\mathrm{SW}$
  GSW: ground 2,5
  R2: resistor 3,3 5,3 10k
  C1: capacitor 5,4 5,6 1u
  GC1: ground 5,6
  U1A: not 8,3 74HC14
  R3: resistor 10,3 12,3 330
  D1: led 12,3 12,5 red
  GD1: ground 12,5
  U1B: not 8,8 74HC14
  YRAW: port 11,8 out
wires:
  - 2,3 -- 3,3
  - 5,3 -- 5,4
  - 5,3 -- U1A.in
  - U1A.out -- 10,3
  - 3,3 -- 3,8 -- U1B.in
  - U1B.out -- 11,8
notes:
  - text 2.5,2.5 blue center: A
  - text 5.5,2.5 blue center: B
  - text 9,2.5 blue center: Y1
  - text 1,10 small left: "U1 74HC14 (14 to +5V, 7 GND), unused in 5, 9, 11, 13 GND"
style:
  grid: on
  pitch: 1.2
```

</details>

- When the button is not pressed, A is pulled up to +5 V by R1 (10 kΩ), and C1 (1 µF) is charged to 5 V through R1 and R2.
  The input B of U1A (input pin 1, output pin 2) is H, so the output Y1 is L and D1 is off
- Pressing SW brings A to 0 V. C1 discharges through R2 with τ<sub>press</sub> = 10 kΩ × 1 µF = 10 ms.
  Even if a bounce opens the contact for 0.3 ms, B recovers only slightly in that time, with a time constant of 20 kΩ × 1 µF = 20 ms (from about 4.6 V to 4.9 V in LTspice), and does not reach the threshold
- When B falls below V<sub>T−</sub>, Y1 goes H and D1 lights. On release, C1 charges through R1 + R2 with τ<sub>release</sub> = 20 ms,
  and Y1 returns to L where B crosses V<sub>T+</sub>
- U1B (input pin 3, output pin 4) is the comparison, fed with A directly. A swings between 0 V and 5 V at each bounce, so
  the output Yraw puts out as many pulses as there are bounces
- R2 also serves as a resistor that keeps the contact from shorting C1 directly at the instant of pressing (without R2, C1 at 5 V would discharge all at once through the contact)
- In the TI SN74HC14 datasheet, the typical thresholds are V<sub>T+</sub> 2.5 V and V<sub>T−</sub> 1.6 V on a 4.5 V supply,
  and 3.3 V and 2.0 V on 6 V. For 5 V the values were read on a straight line between them: V<sub>T+</sub> ≈ 2.8 V and V<sub>T−</sub> ≈ 1.7 V (rough guide).
  The minimum hysteresis is 0.4 V at 4.5 V, so depending on the part, the delays differ from the table below by a few ms
- U1A and U1B in Fig. 1 are inverters inside the same 74HC14 (6 circuits in one package). They are drawn with the ordinary inverter symbol

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/breadboard/09-debounce.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard, Scope A and B, Logic Yraw and Y1
board: half
parts:
  PS:
    type: device
    at: top
    label: AD3 Supplies, Scope
    pins: [V+, GND, 1+, 1-, 2+, 2-]
  LA:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO1, DIO0]
  R1: resistor b1 b3 10k
  SW: button @ e3
  R2: resistor b5 b8 10k
  C1: capacitor/ceramic i8 i10 1u
  U1: dip14 @ e14 74HC14
  R3: resistor i15 i22 330
  D1: led g22(A) g25(K) red i=9mA vf=2.0V
wires:
  - PS.V+ -- +t1 red
  - PS.GND -- -t2 black
  - -t30 -- -b30 black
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
  - j25 -- -b25 black
  - PS.1+ -- a5 blue
  - PS.1- -- -t6 black
  - PS.2+ -- a8 green
  - PS.2- -- -t9 black
  - LA.DIO0 -- j17 white
  - LA.DIO1 -- j15 purple
```

</details>

- For power, V+ (5 V) of Supplies on the AD3 goes to the top red rail and GND to the top blue rail. The bottom blue rail is joined to the top one at column 30 (the right end)
- SW (a tactile switch) straddles the center gap at columns 3 to 5. Columns 3 and 5 on the upper side are A (connected inside), and column 3 on the lower side is GND.
  R1 runs from column 1 (+5 V) to column 3, and R2 from column 5 to column 8 (B). C1 runs from column 8 to column 10 (GND) in the lower block
- B goes to pin 1 of U1 (lower side of column 14) by an orange wire across the center gap (column 8) and a wire on row h.
  A is carried by a yellow wire along row d to column 12, crosses the center gap, and goes by a wire on row g to pin 3 of U1 (lower side of column 16)
- U1 (74HC14) occupies columns 14 to 20, with the notch on the left and pin 1 at the lower left (f14). Pin 14 (upper side of column 14) goes to +5 V and pin 7 (lower side of column 20) to GND.
  The unused inputs, pin 13 (upper side of column 15), pin 11 (upper side of column 17), pin 9 (upper side of column 19) and pin 5 (lower side of column 18), go to GND
- Pin 2 (Y1, lower side of column 15) goes to GND through R3 (330 Ω) and D1. Pin 4 (Yraw, lower side of column 17) is connected only to DIO0 of Logic
- Plug 1+ of the AD3 into A (column 5) and 2+ into B (column 8). Plug DIO0 of Logic into Yraw (column 17) and DIO1 into Y1 (column 15).
  The DIO of the AD3 are 3.3 V inputs that tolerate up to 5 V (7-1 of the Analog Discovery book)

## Instrument settings

The instruments are Supplies (+5 V), Scope (the voltages of A and B) and Logic (the 0 / 1 of Yraw and Y1) on the AD3. Each bounce has a different shape
and does not repeat, so set both Scope and Logic to Single (capture only once) and catch the instant the button is pressed.
Fig. 3 and Fig. 4 are calculated screens with assumed bounces, not measurements (the contact is assumed to open twice right after pressing, at 0.3 to 0.6 ms and 1.0 to 1.3 ms).

| Item | Value |
| --- | --- |
| Supplies | V+ at 5 V, turn on Master Enable |
| Scope CH1 (1+) | A. 1 V/div, 0 V one division up from the bottom |
| Scope CH2 (2+) | B. Same scale as CH1 |
| Scope time | 10 ms/div. Trigger on the falling edge of CH1 at 2.5 V, Single. Place the trigger point one division from the left |
| Scope cursors | X1 = 10.8 ms (B falls below V<sub>T−</sub>), X2 = 66.4 ms (B crosses V<sub>T+</sub>; the button was released at 50 ms) |
| Logic | DIO0 (Yraw), DIO1 (Y1). Sampling 1 MHz, 2 ms/div, trigger on the rising edge of DIO0, Single |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/scope/09-debounce.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 A drops to 0 V, B has τ 10 and 20 ms (calc.)
time: 10ms/div
trigger: ch1 falling 2.5V at -4div
ch1: {wave: = 5V*(1-step(t)) + 5V*(step(t-0.3ms)-step(t-0.6ms)+step(t-1ms)-step(t-1.3ms)) + step(t-50ms)*(5V-2.48V*exp(-(t-50ms)/20ms)), range: 1V/div, position: -3div}
ch2: {wave: = 5V*(1-step(t)) + step(t)*(1-step(t-50ms))*5V*exp(-t/10ms) + step(t-50ms)*(5V-4.97V*exp(-(t-50ms)/20ms)), range: 1V/div, position: -3div}
cursors: [10.8ms, 66.4ms]
measure: [vmax, vmin]
notes:
  - text ch2 10.8ms 1.7V: VT− 1.7 V
  - text ch2 66.4ms 2.8V: VT+ 2.8 V
```

</details>

- CH1 (A) drops to 0 V at the press (0 ms) and returns to 5 V only for the two bounces (thin spikes on this time axis).
  When the button is released at 50 ms, it jumps up to 2.5 V and from there returns to 5 V as half of B plus 2.5 V (because A is midway between R1 and R2)
- CH2 (B) falls with a 10 ms time constant after the press and crosses V<sub>T−</sub> at cursor X1 (10.8 ms).
  After the release it rises with a 20 ms time constant and crosses V<sub>T+</sub> at X2 (66.4 ms, 16.4 ms after the release). The bounces hardly show on B.
  Fig. 3 leaves out the small recovery of B during the bounces. LTspice, which includes it, gives 11.4 ms and 16.9 ms (the table below)

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/logic/09-debounce.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Yraw rises per bounce, Y1 (RC) once (calc.)
device: ad3
time: 2ms/div
start: -2ms
sample: 1MHz
signals:
  YRAW: dio0 edges -2ms=0 0s=1 300us=0 600us=1 1ms=0 1.3ms=1
  Y1:   dio1 edges -2ms=0 10.8ms=1
cursors: [1.3ms, 10.8ms]
trigger: YRAW rising at 0s
```

</details>

- YRAW rises 3 times, at 0, 0.6 and 1.3 ms. Feed this into the clock of a counter and one press advances it by 3
- Y1 rises only once, at 10.8 ms (11.4 ms in LTspice with the bounces included). The delay of about 11 ms from the press to the output change is the price paid for removing the bounce with an RC

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Schmitt-trigger inverter (6 circuits) | 74HC14 (DIP-14) |
| R1, R2 | resistor (1/4 W), pull-up and RC | 10 kΩ × 2 |
| C1 | multilayer ceramic capacitor | 1 µF (105), 16 V or more |
| R3 | resistor (1/4 W), LED current limiting | 330 Ω |
| D1 | LED (red) | 5 mm, V<sub>F</sub> about 2.0 V |
| SW | tactile switch | 1 |
| — | power supply, instruments | Analog Discovery 3 |

The current is 5 V ÷ 10 kΩ = 0.5 mA in R1 while the button is pressed, (5 V − 2.0 V) ÷ 330 Ω ≈ 9 mA in D1 (calculated value), and a few µA for the 74HC14.
About 10 mA in total, which is within the breadboard limits and within Supplies of the AD3. The power in R3 is (9 mA)² × 330 Ω ≈ 27 mW, less than half of 1/4 W.

## Values to check

| Item | Calculation | Where to look |
| --- | --- | --- |
| Time constant on press τ<sub>press</sub> | R2 · C1 = 10 ms | how B (CH2) falls |
| Time constant on release τ<sub>release</sub> | (R1 + R2) · C1 = 20 ms | how B (CH2) rises |
| From press until Y1 goes H | 10 ms × ln(5 ÷ 1.7) = 10.8 ms (11.4 ms in LTspice because of the bounces) | cursor X1 |
| From release until Y1 returns to L | 20 ms × ln(5 ÷ 2.2) = 16.4 ms (16.9 ms likewise) | cursor X2 − 50 ms |
| Rising edges of Yraw for one press | number of bounces + 1 (3 in Fig. 4) | DIO0 on Logic |
| Rising edges of Y1 for one press | 1 | DIO1 on Logic |

- The length of real bounce varies from a little under 1 ms to about 10 ms depending on the kind of button. Make τ<sub>press</sub> well longer than the bounce.
  If Yraw rises only once however many times you press, the button hardly bounces at all
- Connect Y1 to CLK2 of the T-FF of 10-5 and it inverts exactly once per press. Connect Yraw and the number of inversions varies
- With a 74HC04 (an inverter that is not a Schmitt trigger) instead, the output may chatter while B passes slowly near the threshold.
  A slowly changing input should be received by a Schmitt trigger: that is the reason for using the 74HC14

## Verification with LTspice

In `sim/09-debounce.cir`, the button is a voltage-controlled switch (with the bounces assumed above), and the 74HC14 is replaced by the LTspice SCHMITT element
(thresholds 2.8 V / 1.7 V).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| From press until Y1 goes H | calculated 10.8 ms, about 11 ms with the bounces | 11.4 ms | Agrees |
| From release until Y1 goes L | calculated 16.4 ms, about 17 ms with the bounces | 16.9 ms (66.9 ms − 50 ms) | Agrees |
| Minimum of B during the bounces | well above the 1.7 V threshold | 4.62 V | Agrees |
| A just after release (contact opened) | about 2.5 V | 2.54 V | Agrees |
| Number of rising edges of Y1 | 1 | 1 (no second one) | Agrees |
| Number of rising edges of Yraw (on press) | 3 | 3 (the third at 1.30 ms) | Agrees |

</details>

The bounce on release does not show even on Yraw. At the instant the contact opens, A is about 2.5 V, which lies between V<sub>T+</sub> and V<sub>T−</sub>, so
the Schmitt output does not change until B passes 0.6 V and A reaches 2.8 V (in LTspice it falls only once, at 53.0 ms).
This is due to the shape of this circuit, in which R1 and R2 divide A in half; the bounce on release does not disappear for every button.

## Sources

Original work.

See also: [SN74HC14 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc14.pdf), [Contact bounce (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/チャタリング), [Schmitt trigger (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/シュミットトリガ)
