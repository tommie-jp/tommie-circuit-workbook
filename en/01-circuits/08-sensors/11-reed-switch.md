---
book: circuits
chapter: 8
id: 8-11
title: Reed Switch
tier: 200
source: 自作
board: BB
ja: d2f565507cc8cf28bf34da6429196f788a833153
---

# 8-11 Reed Switch

A reed switch is a switch with two thin strips of magnetic material (reeds) sealed in a glass tube. When a magnet comes near,
the two reeds are magnetized and attract each other, and the contact closes. When the magnet moves away, the spring force opens it. Reed switches are used to detect doors and windows opening and closing,
in the float of a water-level gauge, and in bicycle speedometers (counting a magnet fixed to the wheel).

The Hall switch IC of 8-8 also switches with a magnet, but inside it is a transistor, and its output switches cleanly just once.
A reed switch is a **mechanical contact**: at the moment it closes the reeds bounce back, and it opens and closes several times within tens to hundreds of µs (microseconds).
This is called **chattering** (contact bounce). If it only lights an LED you cannot see it, but connected to a counting circuit
(the counters of Chapter 10 or a microcontroller) it counts one pass as 3–4.

In this exercise the reed switch is pulled up to 5 V through 10 kΩ (kilohms), and the oscilloscope of the Analog Discovery 3 (AD3) shows the bouncing voltage of the contact.
The bounce is smoothed with the RC of R2 and C1 (the charging of 1-3), and a 74HC14 (Schmitt-trigger inverter) turns it into a single transition.
A Schmitt trigger has different thresholds for rising and falling (hysteresis, seen in 4-8), so even if the smoothed voltage wavers near a threshold, the output changes only once.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/11-reed-switch.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Removing reed switch bounce with RC and a 74HC14
parts:
  VCC: vcc 4,1 5V
  R1: resistor 4,1 4,3 10k
  S1: reed 4,3 4,5
  G1: ground 4,5
  M1: voltmeter 6,3 6,5 l=$\mathrm{CH1}$
  G4: ground 6,5
  R2: resistor 7,3 9,3 10k
  C1: capacitor 9,3 9,5 100n
  G2: ground 9,5
  U1A: not 11,3 74HC14
  M2: voltmeter 13,3 13,5 l=$\mathrm{CH2}$
  G5: ground 13,5
  R3: resistor 14,3 16,3 1k
  D1: led 16,3 16,5 red
  G3: ground 16,5
  C2: capacitor 18,1 18,3 100n
  GC2: ground 18,3
wires:
  - 4,1 -- 18,1
  - 4,3 -- 6,3 -- 7,3
  - 9,3 -- U1A.in
  - U1A.out -- 13,3 -- 14,3
notes:
  - text 14,6 blue left: "C2 is between PIN 14 (VCC) and PIN 7 (GND) of U1"
style:
  grid: on
  pitch: 1.2
```

</details>

- **While S1 is open** (no magnet), R1 pulls the contact voltage (CH1) up to 5 V. C1 is also at 5 V through R1 + R2.
  The input of the 74HC14 is H, so the output (CH2) is L and D1 is dark.
- **When S1 closes**, the contact drops to 0 V. C1 discharges through R2 with the time constant τ (tau) = R2 × C1 = 10 kΩ × 100 nF = **1 ms**.
  When the voltage of C1 falls to the lower threshold V<sub>T−</sub> of the 74HC14 (about 1.7 V at 5 V), the output goes H and D1 lights.
  This takes 1 ms × ln(5 ÷ 1.73) ≈ **1.06 ms** (a little longer by the length of the bounce).
- **During the bounce** the contact opens for tens of µs at a time, but each time C1 charges only for 30–50 µs through R1 + R2 (20 kΩ),
  and its voltage hardly moves from near 5 V. The voltage of C1 falls to V<sub>T−</sub> only after the bounce has ended, so the output changes once.
- **When S1 opens**, C1 charges through R1 + R2 (τ = 2 ms). When it passes the upper threshold V<sub>T+</sub> (about 2.8 V), the output returns to L.
  This takes 2 ms × ln(5 ÷ (5 − 2.77)) ≈ **1.6 ms**.
- The thresholds are a rough guide interpolated to 5 V from the typical values of the TI SN74HC14 (V<sub>T+</sub> 2.5 V and V<sub>T−</sub> 1.6 V at 4.5 V, 3.3 V and 2 V at 6 V).
  The spread is large: at 4.5 V, V<sub>T+</sub> is 1.55–3.13 V. The delay times also vary over a range of about 2 times.
- The current of D1 is (4.8 − 2.0) V ÷ 1 kΩ ≈ 2.8 mA. The output of the 74HC14 is guaranteed to stay at 3.84 V or more at 4 mA even with a 4.5 V supply, so at this current the output is close to 5 V.
- C2 (0.1 µF) is the decoupling capacitor of the U1 supply (as in 3-8).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/11-reed-switch.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Reed switch and 74HC14 (CH1 contact, CH2 output)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies)
    pins: [V+, GND]
  R1: resistor b2 b6 10k
  S1: reed c6 c12
  R2: resistor g6 g12 10k
  C1: capacitor/ceramic i12 -b12 100n cap=right
  U1: dip14 @ e16 74HC14
  C2: capacitor/ceramic c13 c16 100n
  R3: resistor i17 i24 1k cap=above
  D1: led h24(A) h27(K) red i=2.8mA vf=2.0V
  SC:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope)
    pins: [1+, 1-, 2-, 2+]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t3 black
  - -t1 -- -b1 black
  - +t2 -- a2 red
  - a12 -- -t12 black
  - e6 -- f6 orange
  - h12 -- h16 yellow
  - +t16 -- a16 red
  - a13 -- -t13 black
  - j22 -- -b22 black
  - a17 -- -t17 black
  - a19 -- -t19 black
  - a21 -- -t21 black
  - j18 -- -b18 black
  - j20 -- -b20 black
  - j27 -- -b27 black
  - SC.1+ -- j6 blue
  - SC.1- -- -b8 black
  - SC.2+ -- j17 green
  - SC.2- -- -b14 black
```

</details>

- 5 V goes from V+ of the AD3 Supplies (set it to 5 V in WaveForms and turn the output on) to the top + rail. Connect GND to the top − rail,
  and join the top and bottom − rails at column 1 on the left end. The bottom + rail is not used.
- **The contact is column 6**: the left end of R1 (columns 2→6) goes to the + rail with a red wire. The right end of S1 (columns 6→12, column 12) goes to the − rail with a black wire.
  Column 6 crosses the gap with an orange wire and continues to R2 (columns 6→12) in the lower block.
- **C1 is column 12 (lower)**: insert C1 between `i12` and the bottom − rail. The yellow wire `h12 -- h16` goes to PIN 1 (input 1A) of the 74HC14.
- Insert the **74HC14** across the gap with the notch to the left. PIN 1 (1A) is `f16` at the lower left and PIN 14 (VCC) is `e16` at the upper left.
  PIN 14 goes to the + rail with a red wire, and PIN 7 (GND, column 22 lower) to the − rail with a black wire. C2 goes in columns 13–16 (upper), next to PIN 14.
- **Unused inputs** (PIN 3 and 5 = columns 18 and 20 lower, PIN 9, 11 and 13 = columns 21, 19 and 17 upper) are tied to GND (a floating CMOS input
  can draw current at an intermediate voltage or oscillate). Unused outputs (PIN 4, 6, 8, 10 and 12) are left unconnected.
- **Output**: from PIN 2 (1Y, column 17 lower) through R3 (columns 17→24) and D1 (anode column 24, cathode column 27) to the − rail.
- On the oscilloscope, insert 1+ (blue) in column 6 of the contact (`j6`) and 2+ (green) in column 17 of the output (`j17`). 1− and 2− go to the bottom − rail.
- Bending the pins of a reed switch at the root of the glass cracks the tube. Hold the pin with long-nose pliers at least 3 mm from the root and bend it there.
- The current is about 2.8 mA for D1 plus 0.5 mA in R1 while the contact is closed, about 4 mA in total. This fits within the AD3 Supplies (guide on USB power: 1 W for both rails, 200 mA at 5 V) and the range of the breadboard (500 mA).

## Instrument settings

The instrument is the AD3. Set V+ of the Supplies to 5 V, Scope CH1 on the contact (column 6) and CH2 on the output of the 74HC14 (column 17).
You move the magnet by hand, so the bounce has a different shape each time. Set Scope to **Single** (capture once), trigger on a falling edge of CH1 at 2.5 V,
and put the trigger position 1 division from the left. Horizontal 200 µs/div, vertical 2 V/div for both (CH1 placed at the top, CH2 at the bottom). Bring the magnet
to the side of the glass tube of S1, and one capture stays on the screen.

The screen you should see (calculated values that **assume** the contact opens 3 times right after closing and settles at 230 µs, not measured).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/scope/11-reed-switch.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Contact (CH1) bounces, output (CH2) switches once
time: 200us/div
trigger: ch1 falling 2.5V at -4div
ch1: {wave: = 5V * (1 - step(t) + step(t - 60us) - step(t - 100us) + step(t - 140us) - step(t - 170us) + step(t - 200us) - step(t - 230us)), range: 2V/div, position: 1div}
ch2: {wave: = 4.8V * step(t - 1.17ms), range: 2V/div, position: -3div}
cursors: [0, 1.17ms]
measure: [vmax, vmin]
notes:
  - band 0 230us
  - text 350us 4V: Bounce (about 230 µs)
  - text ch2 1.17ms 2.4V: H after about 1.17 ms
```

</details>

- Right after closing, CH1 goes back and forth between 0 V and 5 V several times. The number and length depend on the strength of the magnet and how fast you bring it near.
- CH2 goes H only once, about 1.2 ms after the bounce has ended. The difference between cursor X1 (the moment of closing) and X2 (output H) is the delay.
- **Compare without C1**: with C1 removed, the input of the 74HC14 has the same voltage as the contact, and CH2 also toggles between H and L as many times as the contact bounces
  (a Schmitt trigger alone does not remove the bounce: the bounce swings between 0 V and 5 V, wider than the hysteresis between the thresholds).
- Also look at the opening side when the magnet moves away, with Single changed to a rising edge of CH1. Opening often bounces less than closing.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| S1 | Reed switch (normally open, in a glass tube) | About 15–20 mm long. The magnet is a neodymium magnet (about φ10 (φ is phi) mm) |
| R1, R2 | Resistor (1/4 W) | 10 kΩ |
| R3 | Resistor (1/4 W) | 1 kΩ |
| C1, C2 | Multilayer ceramic capacitor | 0.1 µF (104) |
| U1 | Schmitt-trigger inverter | 74HC14 (one of its 6 circuits is used) |
| D1 | LED (red) | V<sub>F</sub> ≈ 2.0 V |
| — | Power supply | 5 V (V+ of the AD3 Supplies, about 4 mA in total) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Contact voltage (CH1), without / with magnet | 5 V / 0 V | The pull-up R1 makes the open contact H |
| CH1 right after closing | Several swings between 0 V and 5 V, within a few hundred µs | Bounce of a mechanical contact (chattering) |
| From closing until the output goes H (CH2) | About 1.2 ms (including the bounce. About 0.6–2 ms with the spread of the thresholds) | Time for the discharge with τ = R2 × C1 = 1 ms to fall to V<sub>T−</sub> |
| From opening until the output goes L | About 1.6 ms | Time for the charge with τ = (R1 + R2) × C1 = 2 ms to rise to V<sub>T+</sub> |
| CH2 with C1 removed | Toggles between H and L as many times as the contact bounces | Without the RC, the bounce appears at the output as it is |
| Current of D1 (lit) | About 2.8 mA | (4.8 − 2.0) V ÷ 1 kΩ |

## Verification with LTspice

`sim/11-reed-switch.cir` solves Fig. 1. The contact is a switch that changes its resistance (0.1 Ω closed, 100 MΩ open), and the bounce is **assumed** as 3 openings of
30–60 µs right after closing (the same sequence as Fig. 3). The 74HC14 is replaced with the SCHMITT of LTspice (V<sub>T+</sub> 2.77 V, V<sub>T−</sub> 1.73 V,
output H 4.8 V).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| From closing until the output goes H | About 1.17 ms | 1.17 ms | Agrees |
| Voltage of C1 during the bounce (lowest point) | Near 5 V (does not reach the threshold) | 4.12 V | Agrees (well above V<sub>T−</sub> 1.73 V) |
| Output transitions (on closing) | 1 | 1 (one rising edge) | Agrees |
| From opening until the output goes L | About 1.6 ms | 1.60 ms | Agrees |
| Current of D1 | About 2.8 mA | 2.86 mA | Agrees |

</details>

The shape of the bounce (number and length) is an assumption. In a real part it depends on the length of the reeds and how you move the magnet. For a part whose bounce lasts nearly 1 ms,
increase C1 to 0.47 µF to make τ 4.7 ms.

## Sources

Original work. The thresholds and output voltage are from the Texas Instruments [SN74HC14 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc14.pdf)
(Electrical Characteristics: V<sub>T+</sub>, V<sub>T−</sub>, V<sub>OH</sub>).

See also: [Reed switch (Wikipedia)](https://en.wikipedia.org/wiki/Reed_switch), [Chattering (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/チャタリング)
