---
book: circuits
chapter: 7
id: 7-5
title: Servo — angle set by pulse width
tier: 100
board: BB
source: 自作
era: 今
ja: 190447c3aa14c6a4ab89cc7597c411694dba404a
---

# 7-5 Servo — angle set by pulse width

A servo motor is a part whose shaft angle itself is commanded by the width of a pulse. Inside are a DC motor, a
reduction gear, a sensor that measures the angle and a control circuit, and it turns by itself to the commanded angle
and stops there. Servos are used for the rudders of radio-controlled models and the joints of robots.
One pulse is sent every 20 ms period. If its H time (pulse width) is short the shaft turns toward 0°, and if it is long
the shaft turns toward 180°.
With the stepper motor of 7-4 the angle had to be counted from the number of steps sent. A servo does not need that:
sending the same pulse width over and over keeps it at that angle.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/circuit/05-servo-pulse-angle.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Commanding a servo angle by pulse width
parts:
  M1:
    type: device
    at: 5,3
    label: SG90
    pins: [VCC, SIG, GND]
  VCC: vcc 4,2 5V
  G1: ground 4,4
  PWM: square 2,4 2,6 5 l=$\mathrm{PWM}$
  G2: ground 2,6
wires:
  - 4,2 |- M1.VCC
  - M1.GND -| 4,4
  - 2,4 |- M1.SIG
style:
  grid: on
  pitch: 1.2
```

</details>

- M1 (SG90 micro servo) has three wires: VCC, SIG and GND. VCC is 5 V (USB or batteries), and SIG (signal) can take
  pulses of either 3.3 V or 5 V logic
- PWM stands for a square wave with a period of 20 ms (50 Hz). The widely used rough correspondence is 0° at a pulse
  width of 1.0 ms, 90° (center) at 1.5 ms and 180° at 2.0 ms
  (some units accept 0.5–2.5 ms)
- Even a small servo like the SG90 cannot draw its supply current from the GPIO of a microcontroller
  (around 100 mA even without load, and the start can exceed 600 mA). Connect only SIG to the GPIO and take VCC from a
  separate 5 V supply. Share GND with the microcontroller.
  Without a common GND, the reference of the pulse voltage differs on the servo side and the pulse does not arrive
  correctly

## Wiring diagram

No part of this exercise sits on the breadboard. The SG90 is a module with three wires (brown = GND, red = VCC,
orange = SIG), and building it is only wiring.
However, the servo current is about 100 mA without load and the start can exceed 600 mA, above the limits of 200 mA
per hole and 500 mA for the whole breadboard.
So **the power of the servo (red and brown) does not go through the breadboard; it is connected directly from a
separate 5 V supply**. Only the signal (SIG) and the reference GND go through the breadboard.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/breadboard/05-servo-pulse-angle.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Servo power off the board, only SIG and GND on it
board: half
parts:
  PSU:
    type: device
    at: top
    label: 5 V supply (1 A or more)
    pins: ["-", "+"]
  MTR:
    type: device
    at: top
    label: Servo SG90
    pins: [VCC, GND, SIG]
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Wavegen and Scope)
    pins: [W1, 1+, 1-, GND]
wires:
  - PSU.+ -- MTR.VCC red
  - PSU.- -- MTR.GND black
  - PSU.- -- -t1 black [h-15, v72]
  - AD.W1 -- a15 yellow
  - MTR.SIG -- b15 orange
  - AD.1+ -- c15 blue
  - AD.1- -- -t24 black
  - AD.GND -- -t26 black
```

</details>

- The 5 V supply is a separate supply (a USB adapter or the like that can deliver 1 A or more). Connect red (VCC) of
  the servo to + and brown (GND) to −, directly, without going through the breadboard
- The wires that go into the breadboard are W1 of the AD3 (yellow, the PWM signal source) to `a15` on column 15, orange
  (SIG) of the servo to `b15` on the same column 15, and 1+ (blue) of Scope to `c15`. These three are in the same group
  of five holes, so the signal of W1 reaches the servo and Scope as it is
- The − of the supply and the GND of the AD3 (including 1− and GND) are shared on the upper − rail. This is the real
  form of "share GND with the microcontroller". The only current through the breadboard is the few mA of SIG, within
  the limits of the breadboard
- The servo draws about 600 mA when it starts, above the rough guide for Supplies of a USB-powered AD3 (200 mA at
  5 V), so Supplies is not used. W1 outputs 3.3 V pulses (Amplitude 1.65 V, Offset 1.65 V) and connects directly to SIG
  of the SG90 (3.3 V or 5 V are both fine)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| M1 | Micro servo (SG90, 180° class) | Operating voltage 4.8–6 V, no-load current about 100 mA, up to around 600 mA when moving |
| — | Power supply | 5 V (USB or batteries, taken separately from the GPIO) |
| PWM | Pulse generator (a microcontroller GPIO also works) | Period 20 ms, pulse width 1.0–2.0 ms. W1 of the AD3 (Square, 50 Hz, 0–3.3 V, Symmetry 7.5 % for 1.5 ms) |
| — | Instruments | Scope of the Analog Discovery 3 (1+ = SIG, 1− and GND = GND). The supply is a separate 5 V, not Supplies of the AD3 (the servo draws 600 mA when it starts) |

## Instrument settings

The instruments are W1 of the Analog Discovery 3 (the PWM signal source) and Scope. The pulse width is seen as a
waveform over time, so a multimeter is not enough.
Set W1 to Simple, Square, Frequency 50 Hz (period 20 ms), Amplitude 1.65 V, Offset 1.65 V (0–3.3 V), Symmetry 7.5 %
(pulse width 1.5 ms).
In Scope, put 1+ on SIG, set channel 1 to 500 mV/div and 500 µs/div, and look at the width of one pulse.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/scope/05-servo-pulse-angle.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Reading a 1.5 ms pulse (90°, center) with cursors
time: 500us/div
trigger: ch1 rising 1.65V
ch1: {wave: pulse 50Hz 1.65V offset 1.65V duty 7.5%, range: 500mV/div, position: -3div}
cursors: [0, 1.5ms]
measure: [vmax, vmin, vpp]
```

</details>

Fig. 3 shows the ideal shape. SIG is a 3.3 V pulse, and the time from the rising edge (0) to the falling edge (1.5 ms)
is the pulse width. The cursors are placed on the rising edge (X1 = 0) and the falling edge (X2 = 1.5 ms), so the
voltage partway up an edge is not read; only ΔX (Δ is delta) = 1.500 ms is read. If ΔX is 1.5 ms, the servo points
to 90° (center).
With Symmetry at 5 % the width is 1.0 ms (0°), and at 10 % it is 2.0 ms (180°). The window (5 ms) is shorter than the
20 ms period, so the next pulse is not visible.

## Values to check

The values in the table are calculated values or typical datasheet values. The relation between the pulse width t [ms]
and the angle θ (theta) [°] is the straight-line approximation θ ≈ (t − 1.0) × 180, with 1.0 ms at 0° and 2.0 ms at
180°.
The duty cycle (seen in 7-2) is the pulse width ÷ the 20 ms period.
Check the pulse width being sent with the oscilloscope of the Analog Discovery (1+ on SIG, 1− on GND).

| Pulse width | Angle (calculated) | Duty cycle (20 ms period) |
| --- | --- | --- |
| 1.0 ms | 0° | 5.0 % |
| 1.5 ms | 90° (center) | 7.5 % |
| 2.0 ms | 180° | 10.0 % |
| When the period is moved away from 20 ms | The angle does not change (rough guide) | The servo looks only at the pulse width, so a small change in the period has no large effect |
| When the pulses stop | The shaft goes limp and turns freely (depends on the unit) | It holds the angle only while pulses keep coming at regular intervals |

## Verification with LTspice (not applicable)

The servo is a finished product containing its own control circuit and motor, and the only thing to check is the
correspondence between the pulse width sent and the angle. It is not a subject for circuit simulation.
The numbers in the text were checked by arithmetic. The angle is (1.5 ms − 1.0 ms) × 180 = 90°, and the duty cycles are
1.0 / 20 = 5.0 %, 1.5 / 20 = 7.5 % and 2.0 / 20 = 10.0 %.

## Sources

Original work.

See also: [SG90 datasheet](https://www.friendlywire.com/projects/ne555-servo-safe/SG90-datasheet.pdf), [Servomotor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/サーボモーター), [Pulse-width modulation (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/パルス幅変調)
