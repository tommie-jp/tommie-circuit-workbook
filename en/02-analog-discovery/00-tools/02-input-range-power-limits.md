---
book: analog-discovery
chapter: 0
id: 0-2
title: The ±25 V input range and the supply limits — a series resistor sets the current
tier: 50
source: 自作
board: BB
ja: 833c8b22c54b5b349d3c7dead8745aa16c36e12f
---

# 0-2 The ±25 V input range and the supply limits — a series resistor sets the current

This exercise checks two limits that keep the Analog Discovery 3 (AD3) from being damaged. The **inputs**
(1+ / 1- of the oscilloscope and so on) accept up to ±25 V against GND (inside the overvoltage protection, which withstands ±50 V DC or
±30 V RMS continuously). For the **supplies**
(Supplies), when the AD3 is powered from USB alone the recommended limit is 5.5 W for the whole AD3.
The AD3 itself uses about 3.5 W without running any instrument, so about 2 W is left for the two supply channels together
(5.5 W − 3.5 W). Running instruments raises the AD3's own consumption, so this textbook takes
**up to 1 W for the two USB-powered supply channels together (200 mA at 5 V)** as the rough guide. With the separately sold 5 V external supply (3.1 A or more recommended)
connected, each channel can deliver up to 800 mA and 2.4 W.

The Supplies screen has Master Enable, Enable for Positive Supply / Negative Supply,
the output voltage and Tracking, but **no setting called Current Limit
that sets a current in mA**. What can be set is a power limit for the whole AD3 (Max Power) and
a temperature limit. These protect the AD3's internal parts. They are not a
limit in mA, and they let through a current far above the LED's rating (20 mA), so
**they do nothing to protect the LED**. The LED is destroyed before the limit acts. So
the LED current is set by a **series resistor**, the long-standing standard method (the same idea as 1-1 of
the circuits book). The detailed procedure for checking the current on the hardware with combinations of voltage and resistance
is in 1-8.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/circuit/02-input-range-power-limits.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 An LED on V+ through a series resistor
parts:
  V1: vsource 1,1 1,3 5
  R1: resistor 1,1 3,1 330
  D1: led 3,1 5,1 v=VF
  G1: ground 1,3
wires:
  - 5,1 -- 1,3
```

</details>

V+ (Supplies, 5 V) → R1 (330 Ω (ohms)) → LED → GND. If the LED is connected straight to V+ without the resistor,
its forward resistance is very small, so a large current flows and may destroy the LED or the AD3
itself. **Do not try this on the hardware**.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/breadboard/02-input-range-power-limits.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 V+ through 330 Ω and an LED to GND on the breadboard
board: half
parts:
  R1: resistor c5 c10 330
  D1: led d10(A) d14(K) red i=9.1mA vf=2.0V
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, V+]
wires:
  - AD.V+ -- a5 red
  - AD.GND -- -t3 black
  - a14 -- -t14 black
```

</details>

V+ goes into column 5, and R1 (330 Ω) and the LED are joined in column 10. The LED's longer pin (anode) goes into column 10 and the shorter pin (cathode) into column 14; column 14 returns to the GND rail.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable |

No oscilloscope figure is given. This exercise looks only at DC voltages and currents that do not change with time, so the voltmeter readings are enough.

## Values to check

Assume the LED's V<sub>F</sub> ≈ 2.0 V. Current = (V+ − V<sub>F</sub>) ÷ 330 Ω.

| Measure | Expected value (calculated) | What it shows |
| --- | --- | --- |
| Forward voltage of the LED | about 2.0 V (assumption) | a value that stays nearly constant when the current changes |
| Current through the LED | about **9.1 mA** (= (5 − 2.0) / 330) | well below the LED's rating (around 20 mA), with margin |
| Power drawn from V+ | about 45.5 mW (= 5 V × 9.1 mA) | well below the power available to Supplies (rough guide 1 W for both channels on USB power, 2.4 W per channel on external power) |
| Compared with the ±25 V input range | this circuit is at most 5 V | well inside the oscilloscope input range (±25 V), no risk of damage |

The current and the power drawn from V+, calculated as the series resistor changes, look like this
(V+ = 5 V, V<sub>F</sub> = 2.0 V).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/00-tools/graph/02-input-range-power-limits.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 330 Ω gives 9.1 mA and 45.5 mW
x: Series resistor Ω log 100..10k
y:
  - Current mA 0..30
  - Power mW 0..150
lines:
  LED current mA: (5-2.0)/x*1000
  V+ power mW: 5*(5-2.0)/x*1000
notes:
  - mark 330
  - level 20mA
```

</details>

What it shows:

- Lowering the resistor to 150 Ω reaches the 20 mA rating. The resistor is the very part that sets the current
- Even at 100 Ω the power is 150 mW, far below the Supplies rough guide (1 W for both channels on USB power). The LED's rating (20 mA) is exceeded first

Since Supplies has no Current Limit setting, **there is no case where the resistor
may be left out**. That the current changes when the V+ voltage is changed with the same resistor is
checked in 1-8.

## Verification with LTspice (not applicable)

This exercise is DC voltages and currents only, so it was checked by arithmetic. Assuming the LED's V<sub>F</sub> = 2.0 V, the current is (5 − 2.0) / 330 = 9.09 mA and the power drawn from V+ is 5 V × 9.09 mA = 45.5 mW. With a 150 Ω series resistor the current is (5 − 2.0) / 150 = 20 mA, the LED's rating, and even at 100 Ω the power is 5 V × 30 mA = 150 mW. All agree with the values in the text.

## Sources

Original work. The Supplies operations (Master Enable, Positive Supply, Negative Supply,
Voltage, Tracking) are from Digilent's
[Using the Power Supplies](https://digilent.com/reference/test-and-measurement/guides/waveforms-supplies).
The Supplies voltage ranges (0.5–5 V and −0.5 to −5 V), 800 mA and 2.4 W per channel, 5.5 W on USB power,
about 3.5 W (700 mA) for the AD3 itself, the ±25 V input and the overvoltage protection (±50 V DC, ±30 V RMS) are from
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf) and
[Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf).
That Supplies has no Current Limit in mA is a judgment from the fact that the Supplies
descriptions in these two documents list only the power and temperature limits (Max Power);
**whether the setting exists has not been verified on the hardware**.
