---
book: circuits
chapter: 1
id: 1-10
title: Voltage Multiplier — With Diodes and Capacitors (Cockcroft–Walton)
tier: 200
source: 自作
board: BB
era: 古
ja: 85d2d0c8ac8cb76c8cd023dfce6c4fab9aec68c3
---

# 1-10 Voltage Multiplier — With Diodes and Capacitors (Cockcroft–Walton)

The clamper of 1-9 lifted the whole waveform with one capacitor and one diode. Store the peaks of the lifted wave
in another capacitor through one more diode, and you get **DC at twice** the input amplitude V<sub>p</sub>.
Stack this in stages and you can raise it to 4 times, 6 times and so on. In 1932 Cockcroft and Walton made several hundred thousand volts with this ladder and
were the first to split an atomic nucleus artificially in an accelerator. This is the **Cockcroft–Walton circuit** (CW circuit), which has been used for the high voltages of
television picture tubes, copying machines, static electricity demonstrators and more, and still is.

In this exercise you build a 2-stage (×4) ladder and make about 9 V DC from a ±3 V (6 Vpp) square wave.
You confirm that the voltage rises with only capacitors and diodes, without a transformer.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/circuit/10-cockcroft-walton.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 2-stage Cockcroft-Walton, AC row on top, DC row below
parts:
  W1: square 2,4 2,6 l=$\mathrm{W1}$
  G1: ground 2,6
  M2: voltmeter 4,4 4,6 l=$\mathrm{CH2}$
  G5: ground 4,6
  RS: resistor 4,2 6,2 560
  C1: capacitor 6,2 8,2 1u
  C3: capacitor 8,2 12,2 1u
  D1: diode 6,5 8,2
  D2: diode 8,2 10,5
  D3: diode 10,5 12,2
  D4: diode 12,2 14,5
  C2: capacitor 6,5 10,5 1u
  C4: capacitor 10,5 14,5 1u
  G2: ground 6,6
  RL: resistor 16,5 16,7 100k
  G3: ground 16,7
  M1: voltmeter 19,5 19,7 l=$\mathrm{CH1}$
  G4: ground 19,7
wires:
  - 2,4 -- 2,2
  - 2,2 -- 4,2
  - 4,2 -- 4,4
  - 6,5 -- 6,6
  - 14,5 -- 16,5
  - 16,5 -- 19,5
notes:
  - text 8.3,1.5: A
  - text 12.3,1.5: C
  - text 10,5.9: B
  - text 14,5.9: D
style:
  grid: on
  pitch: 1.2
```

</details>

The upper row (`C1`, `C3`) is the side shaken by the AC of W1, and the lower row (`C2`, `C4`) is the side where the DC piles up. Four diodes zigzag across between them.

- **First stage (`C1`, `D1`, `D2`, `C2`)**: while W1 is at −3 V, `D1` conducts and charges `C1` to about 3 V (the same as the clamper of 1-9).
  When W1 jumps to +3 V, A rises to 3 + 3 = 6 V and charges `C2` through `D2`. B is about **2V<sub>p</sub> = 6 V** (voltage doubler)
- **Second stage (`C3`, `D3`, `D4`, `C4`)**: the same thing is done once more, standing on B. C swings at a level 2V<sub>p</sub> higher than A,
  and through `D4` the charge is stored at the top of `C4` (D). D is about **4V<sub>p</sub> = 12 V**
- **Difference from the ideal**: current passes through four diodes, and each keeps about 0.5 V (lower than the 0.7 V of 1-9 because the current is small).
  Each time the load `RL` (100 kΩ) draws current, the charge on each capacitor drops a little, so the voltage is lower still. In LTspice D is **9.0 V** and B is 4.5 V
- **The capacitors of the upper row do not pass DC**, so the average current seen from W1 is almost 0. The power W1 delivers to the load is carried by small transfers of charge in each AC period

`RS` (560 Ω) is a resistor that limits the current flowing into the empty capacitors right after power-up to below the roughly 10 mA of the AD3 Wavegen
(in LTspice the starting peak is 9.5 mA; with 470 Ω it was 11 mA).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/breadboard/10-cockcroft-walton.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Stage 1, D3, D4 in upper block, C3, C4 below
board: half
parts:
  RS: resistor b3 b6 560
  C1: capacitor/film d6 d9 1u
  D1: diode -t9 a9 1N4148
  D2: diode b9 b13 1N4148
  C2: capacitor/film a13 -t13 1u
  D3: diode c13 c17 1N4148
  D4: diode b17 b21 1N4148
  RL: resistor d21 d25 100k
  C3: capacitor/film g9 g17 1u
  C4: capacitor/film j13 j21 1u
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [2+, W1, GND, 2-, 1+, 1-]
wires:
  - AD.2+ -- a2 blue
  - e2 -- e3 blue
  - AD.W1 -- a3 yellow
  - AD.GND -- -t5 black
  - AD.2- -- -t7 black
  - e9 -- f9 orange
  - e17 -- f17 green
  - e13 -- f13 purple
  - e21 -- f21 white
  - AD.1+ -- a21 white
  - a25 -- -t25 black
  - AD.1- -- -t27 black
```

</details>

- **Upper block** (the ladder copied from left to right): W1 (column 3) → `RS` → column 6 → `C1` → **column 9 = A**. `D1` is plugged vertically with its anode on the − rail and its cathode (stripe) on A.
  `D2` goes from A to **column 13 = B**, and `C2` vertically from B to the − rail. `D3` goes from B to **column 17 = C**, and `D4` from C to **column 21 = D** (the output)
- **Lower block**: A, B, C and D above are carried down by wires in the same columns (orange, purple, green, white), and `C3` is plugged between A (column 9) and C (column 17), `C4` between B (column 13) and D (column 21)
- From the output D (column 21), `RL` goes to column 25, and column 25 to the − rail. 1+ of CH1 is on D, and 2+ of CH2 on W1 (column 2 joined to column 3 with the blue wire)
- Every diode has its stripe (cathode) to the right or up. If even one is plugged in backwards, D does not rise

The 9 to 11 V at D is within the limits of the breadboard (12 V or less continuous). With W1 at ±5 V it exceeds 18 V without a load, so do not go above ±3 V.

## Instrument settings

The instruments are the AD3 Wavegen and Scope. The square-wave input and the output that has become DC are compared on the same screen.

| Item | Value |
| --- | --- |
| Wavegen W1 | Square wave, 1 kHz, amplitude 3 V (6 Vpp), offset 0 V |
| Scope CH1 (output D) | 2 V/div, Position −4 div (0 V at the bottom of the screen) |
| Scope CH2 (input W1) | 2 V/div (not drawn in Fig. 3. Only to confirm the ±3 V of W1) |
| Time | 5 ms/div, with the trigger point moved to the left edge of the screen |
| Trigger | Set the trigger source of the WaveForms Scope to Wavegen, and with Single capture from the moment W1 starts |

If you start W1 after emptying the capacitors (stop W1 and discharge D and B by touching each briefly to GND through about 100 Ω),
you can capture the output rising step by step.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/scope/10-cockcroft-walton.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 D (CH1) reaches 90 %, 8.1 V, in about 18 ms (guide)
time: 5ms/div
trigger: ch1 rising 50mV at -5div
ch1: {wave: = 9.0V * step(t) * (1 - exp(-t/7.9ms)), range: 2V/div, position: -4div}
cursors: [0, 18ms]
measure: [vmax]
```

</details>

The curve in Fig. 3 is a rough guide: an exponential with a time constant of 7.9 ms fitted so that the time to reach 90 % (18.2 ms) matches the LTspice rise (4.1 V at 5 ms, 8.0 V at 20 ms). The real rise is
a staircase with a small step every period (1 ms) (charge is sent to `C2` and `C4` while W1 is at +3 V, and to `C1` and `C3` while it is at −3 V).
Once fully risen, the average is 9.0 V and it ripples by only 0.18 Vpp each period. The ripple can be seen with CH1 at 50 mV/div and Offset −9.0 V.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| C1 to C4 | Film capacitor | 1 µF (105), rated 50 V (at most about 6 V is applied) |
| D1 to D4 | Small-signal diode | 1N4148 |
| RS | Resistor (1/4 W) | 560 Ω (limits the W1 current) |
| RL | Resistor (1/4 W) | 100 kΩ (the load. Remove it for no load) |
| — | Signal | W1 of the AD3 (1 kHz, ±3 V square wave) |

## Values to check

Measure the DC voltages with a multimeter at B and D, with GND as the reference (the 10 MΩ input of the multimeter is 1 % of the 100 kΩ load, so the reading hardly changes).

| Measure | Expected value (calculated value) | What it shows |
| --- | --- | --- |
| B (first stage, RL 100 kΩ) | about 4.5 V | Lower than 2V<sub>p</sub> (6 V) by two diodes and the load. A voltage doubler |
| D (second stage, RL 100 kΩ) | about 9.0 V | Lower than 4V<sub>p</sub> (12 V) by four diodes and the load |
| Ripple at D (RL 100 kΩ) | about 0.18 Vpp | The load current (90 µA) drains from the capacitors each period |
| D (RL removed) | about 10.9 V | Without a load it approaches the ideal (12 V − V<sub>F</sub> of four diodes), and the ripple drops to 0.01 Vpp |
| From switching on W1 until D reaches 90 % | about 18 ms | Charge is sent a little at a time per stage, so it does not rise at once |

**Adding stages** raises the ideal value as 2n V<sub>p</sub> (n is the number of stages), but the drop and the ripple under load grow with the square to the cube of the number of stages
(the farther a stage is, the more capacitors its charge must pass through). This is why CW circuits are used only for high voltages at small currents (µA to mA).

## Verification with LTspice

`sim/10-cockcroft-walton.cir` feeds a ±3 V, 1 kHz square wave into Fig. 1, runs it to 400 ms, and reads the average and the ripple of the last 20 ms.
The diode is a stand-in model for the 1N4148 (the same D4148 as in 1-9; not a measurement). The load is either 100 kΩ or 1 GΩ (no load).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| B (RL 100 kΩ) | about 4.5 V | 4.53 V | Match |
| D (RL 100 kΩ) | about 9.0 V | 9.01 V | Match |
| Ripple at D (RL 100 kΩ) | about 0.18 Vpp | 0.180 Vpp | Match |
| D, ripple (no load) | about 10.9 V, 0.01 Vpp | 10.93 V, 0.011 Vpp | Match |
| Until D reaches 90 % (8.1 V) | about 18 ms | 18.2 ms (4.1 V at 5 ms, 8.0 V at 20 ms) | Match |
| Peak current of W1 (start / steady) | 10 mA or less | 9.5 mA / +0.80 mA, −0.71 mA | Match |

</details>

The 9.0 V, 4.5 V and 0.18 Vpp in the text are values written from this result.

## Sources

Original work.

See also: [Cockcroft–Walton circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/コッククロフト・ウォルトン回路), [Voltage multiplier (Wikipedia)](https://en.wikipedia.org/wiki/Voltage_multiplier), [1N4148 datasheet (Vishay, 81857)](https://www.vishay.com/docs/81857/1n4148.pdf)
