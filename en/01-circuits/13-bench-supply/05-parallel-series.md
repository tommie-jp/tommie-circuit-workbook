---
book: circuits
chapter: 13
id: 13-5
title: Adding current and voltage in parallel and in series
tier: 200
source: 自作
ja: 18db93a502f51a0c89daa03790f8e450aee855bc
---

# 13-5 Adding current and voltage in parallel and in series

When one output is not enough, connect the two outputs of the bench power supply to add them.

- **Series** (connect the − of A to the + of B) — the **voltages** add. This is the same connection as in 13-4, but
  the junction is not made GND; you use the span between the + of A and the − of B.
  A 6.0 V + B 6.0 V = 12.0 V. The same current flows through both, and the maximum is the smaller current limit
- **Parallel** (+ to +, − to −) — the **currents** add. But the voltages of the two outputs are never exactly the same.
  The higher one supplies current first, hits its own current limit and enters CC (constant current), and the lower
  one supplies the rest in CV (constant voltage)

Parallel has a pitfall. A bench power supply cannot sink current, so with a light load only the higher output works
and the lower one gives nothing (no current flows back into it either).
It can give at most the sum of the two current limits, and one of them works while staying in CC. This exercise
looks at how the current divides in parallel with the voltages of two 1 Ω shunts.
Series was built in 13-4, so here it is checked with a table.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/circuit/05-parallel-series.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Outputs A and B in parallel add current to one load
parts:
  UA:
    type: device
    at: 2,3
    label: A
    pins: ["+", "-"]
    turn: mirror
  UB:
    type: device
    at: 2,7
    label: B
    pins: ["+", "-"]
    turn: mirror
  RSA: resistor 5,3 8,3 1
  RSB: resistor 5,7 8,7 1
  M1: voltmeter 5,1.8 8,1.8 l=$\mathrm{CH1}$
  M2: voltmeter 5,5.8 8,5.8 l=$\mathrm{CH2}$
  SW1: switch 10,5 12,5
  RL: resistor 12,5 12,9 100
  G1: ground 12,9
  G2: ground 4,8.5
  G3: ground 4,4.5
wires:
  - UA.+ -- 5,3
  - UB.+ -- 5,7
  - 5,3 -- 5,1.8
  - 8,1.8 -- 8,3
  - 5,7 -- 5,5.8
  - 8,5.8 -- 8,7
  - 8,3 -- 9,3 -- 9,5 -- 9,7 -- 8,7
  - 9,5 -- 10,5
  - UA.- -| 4,4.5
  - UB.- -| 4,8.5
style:
  grid: on
  pitch: 1.2
```

</details>

- Set A to 5.05 V and B to 5.00 V (50 mV apart on purpose; on a real supply the two differ by tens of mV even when the
  displays read the same), both with a current limit of 30 mA
- RSA and RSB (1 Ω) are shunts that show the current of each output. CH1 is the current of A (1 mV per 1 mA), and CH2
  the current of B
- RL (100 Ω) is a load that draws 50 mA. The 30 mA current limit of one output is not enough. SW1 switches it in

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/breadboard/05-parallel-series.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 RSA and RSB join at columns 8 and 9
board: half
parts:
  PSU:
    type: device
    at: top
    label: Bench supply (A 5.05 V, B 5.00 V, both limit 30 mA)
    pins: [A-, A+, B-, B+]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope)
    pins: [1+, 1-, 2-, 2+, GND]
  RSA: resistor g3 g8 1
  RSB: resistor g13 g9 1
  SW1: switch i9 i12
  RL: resistor/half j12 -b11 100
wires:
  - PSU.A- -- -t2 black
  - PSU.A+ -- a3 red
  - e3 -- f3 red
  - PSU.B- -- -t11 black
  - PSU.B+ -- a13 red
  - e13 -- f13 red
  - h8 -- h9 blue
  - AD.1+ -- j3 yellow
  - AD.1- -- j8 blue
  - AD.2- -- j9 blue
  - AD.2+ -- j13 green
  - AD.GND -- -b20 black
  - -t30 -- -b30 black
```

</details>

- A+ (red) comes down to column 3 and B+ (red) to column 13, and short red wires carry them to the lower block. A− and
  B− (black) go to the top blue rail (GND)
- RSA (`g3`–`g8`) and RSB (`g13`–`g9`) meet at columns 8 and 9 (the short blue wire `h8`–`h9`). This is the point where
  the two outputs are put side by side
- After SW1 (`i9`–`i12`) comes RL (from `j12` to the bottom blue rail). The top and bottom blue rails are joined on
  column 30
- CH1 is differential, with 1+ on `j3` and 1− on `j8`; CH2 has 2+ on `i13` and 2− on `j9`. The GND of the AD3 goes to
  the bottom blue rail
- RL dissipates 50 mA × 5 V = 0.25 W, so use a **1 W resistor** (the figure draws it at the size of a 1/2 W part). The
  current through the breadboard is 50 mA, within the range (200 mA per hole)

## Instrument settings

The power comes from the two outputs of the bench power supply (the subject of this exercise). The AD3 is used only
for Scope.

1. With SW1 off, set A to 5.05 V and 30 mA, and B to 5.00 V and 30 mA, and turn the output on. The current displays of
   the bench power supply read 0 mA for both A and B
2. Set Scope to 10 mV/div for both CH1 and CH2, 0 V one division up from the bottom (−4 div), time base 1 ms/div.
   Trigger: single, on a rising edge of CH1 at 15 mV
3. Turn SW1 on (t = 0). On the bench power supply display, also see that A goes to CC and B stays in CV

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/scope/05-parallel-series.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 SW1 on, A at its 30 mA limit, B gives the other 20 mA
time: 1ms/div
trigger: ch1 rising 15mV at -4div
ch1: {wave: "= 30mV * step(t)", range: 10mV/div, position: -4div}
ch2: {wave: "= 19.8mV * step(t)", range: 10mV/div, position: -4div}
cursors: [3ms]
measure: [vmax]
notes:
  - text ch1 1ms 30mV: A (CC)
  - text ch2 1ms 19.8mV: B (CV)
```

</details>

Fig. 3 is the ideal (calculated) screen. With SW1, CH1 (A) rises to 30.0 mV (= 30 mA) and CH2 (B) to 19.8 mV
(= 19.8 mA). Together they are 49.8 mA, the current RL draws.
On a real supply a peak from the supply's response may appear at the moment of switching; read the settled value.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| RSA, RSB | Resistor (1/4 W) | 1 Ω (0.9 mW at 30 mA) |
| RL | Resistor (**1 W**) | 100 Ω (0.25 W; with 1/4 W or 1/2 W it exceeds half the rating) |
| SW1 | Slide switch | — |
| — | Power supply | The two outputs of the bench power supply (A 5.05 V, B 5.00 V, both current limit 30 mA). This is an exercise of this chapter, so the bench power supply is used |
| — | Instruments | Scope of the AD3 (CH1 = across RSA, CH2 = across RSB) |

## Values to check

**Parallel** (the values in the table are calculated values, the same as LTspice)

| Measure | Expected value | What it shows |
| --- | --- | --- |
| currents of A and B before SW1 is on | 0 mA and 0 mA | with no load neither gives current. No current flows from A into B either |
| current of A (CH1) | 30.0 mA, the supply in CC | A, with the higher voltage, gives first and hits its own current limit |
| current of B (CH2) | 19.8 mA, the supply in CV | B gives the rest in CV at 5.00 V |
| voltage of RL | 4.98 V | 5.00 V of B minus 19.8 mV of RSB |
| output voltage of A | 5.01 V (below the 5.05 V setting) | A is in CC, so it balances at a voltage below its setting |

With RL at 220 Ω (22.8 mA), A alone is enough, so A gives everything in CV at 5.05 V and B gives 0 mA (calculated
value). To split the current in half in parallel, put shunts of the same value (ballast resistors), somewhat large
(for example 2 Ω), in both outputs, and let their voltage drop absorb the voltage difference.

**Series** (2.4 kΩ connected between the + of A and the − of B with the wiring of 13-4; calculated values)

| Measure | Expected value | What it shows |
| --- | --- | --- |
| between A+ and B− | 12.0 V (A 6.0 V + B 6.0 V) | the voltages add |
| current (displays of A and B) | both 5.0 mA | in series the current is the same |

## Verification with LTspice

`sim/05-parallel-series.cir` solves Fig. 1 and the series circuit. Each output of the bench power supply is a CV/CC
model (a current-limit current source and an ideal diode that clamps to the set voltage), with an ideal blocking
diode at the output so that it cannot sink current. Output resistance and response delay are not included.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| currents of A and B before SW1 | 0 mA | 0.00005 mA and 0 mA | Agrees |
| currents of A and B (after SW1) | 30.0 mA and 19.8 mA | 30.0 mA and 19.80 mA | Agrees |
| voltage of RL | 4.98 V | 4.980 V | Agrees |
| output voltages of A and B | 5.01 V and 5.00 V | 5.010 V and 5.000 V | Agrees |
| series voltage and current | 12.0 V and 5.0 mA | 12.0 V and 5.00 mA | Agrees |

</details>

The model outputs are ideal, so the difference in response between real supplies (the wobble of A and B pulling
against each other at the switchover) is not checked.

## Sources

Original work.

See also: [Regulated power supply (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/安定化電源), [Current source (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/定電流源)
