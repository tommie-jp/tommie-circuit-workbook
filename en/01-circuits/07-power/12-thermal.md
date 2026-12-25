---
book: circuits
chapter: 7
id: 7-12
title: Thermal design — heat sinking and measuring temperature
tier: 200
source: 自作
ja: 257196821152b2f61bb4fb481030ca42a7505671
---

# 7-12 Thermal design — heat sinking and measuring temperature

When the electronic load of 7-11 draws 100 mA, Q1 (IRLZ44N) turns about 0.4 W into heat. If the temperature inside the
part (the junction temperature T<sub>j</sub>) rises too far, the part fails or its life is shortened. Thermal design
**treats the flow of heat in the same form as an electric circuit**.

- Taking the heat flow P [W] as a current and the temperature difference ΔT (Δ is delta) [°C] as a voltage gives
  **ΔT = P × θ (theta)** (θ is the thermal resistance [°C/W]; the same form as Ohm's law)
- Thermal resistances add in series: junction → case (θ<sub>JC</sub>) → heat sink (θ<sub>CS</sub>, the grease between)
  → surrounding air (θ<sub>SA</sub>)
- The part and the heat sink have heat capacity (J/K). Like an electric capacitor, the temperature rises like an
  exponential with the time constant τ (tau) = θ × heat capacity

The IRLZ44N datasheet gives θ<sub>JA</sub> (junction → ambient) without a heat sink as 62 °C/W, θ<sub>JC</sub> as
1.4 °C/W and θ<sub>CS</sub> (flat greased surface) as 0.5 °C/W.
In this exercise a temperature sensor LM35 (10 mV/°C) is added to the board of 7-11 to measure the temperature of the
tab (the case) of Q1, and the rise is compared with and without a heat sink.
The thermal resistance is worked back from the measured temperature rise and the power.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/circuit/12-thermal.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Temperature sensor U2 (LM35) added to the 7-11 load
parts:
  U1: opamp 5,4 +up
  W1: square 1.2,3.6 1.2,5.4 l=$\mathrm{W1}$
  G1: ground 1.2,5.4
  C1: capacitor 3.6,6.4 6.6,6.4 10n
  R2: resistor 3.6,7.6 6,7.6 1k
  Rg: resistor 6.6,4 8.2,4 100
  Q1: nmos-e 9,3.81 IRLZ44N
  Rs: resistor 9,5.4 9,7 10
  G2: ground 9,7
  M2: voltmeter 11.2,5.4 11.2,7 l=$\mathrm{CH2}$
  G3: ground 11.2,7
  B1: battery 12.4,1 12.4,3 5 l=$\mathrm{DUT}$
  G4: ground 12.4,3
  U2:
    type: device
    at: 16,4.6
    label: LM35
    pins: [VS, VOUT, GND]
  VCC: vcc 14.4,3.6 5V
  M1: voltmeter 13.6,5.8 13.6,7.4 l=$\mathrm{CH1}$
  G5: ground 13.6,7.4
  G6: ground 15,7.4
wires:
  - 1.2,3.6 -| U1.+
  - U1.- -| 3.6,6.4
  - 3.6,6.4 -- 3.6,7.6
  - U1.out -- 6.6,4
  - 6.6,4 -- 6.6,6.4
  - 6,7.6 -- 7.8,7.6 -- 7.8,5.4 -- 9,5.4
  - 8.2,4 -| Q1.G
  - Q1.S -- 9,5.4
  - 9,5.4 -- 11.2,5.4
  - Q1.D |- 12.4,1
  - 14.4,3.6 |- U2.VS
  - U2.VOUT -| 13.6,5.8
  - U2.GND -| 15,7.4
notes:
  - text 15,8.4 center: U2 sits on the tab of Q1 (thermal link)
style:
  grid: on
  pitch: 1.2
spice:
  U1: vp=5 vn=0
```

</details>

- The electronic load (U1, Q1, Rs, R2, C1, Rg, DUT) is the same as Fig. 1 of 7-11. W1 is set to DC 1.0 V and keeps
  drawing 100 mA
- The output V<sub>OUT</sub> of U2 (LM35) is 10 mV/°C (250 mV at 25 °C). The supply V<sub>S</sub> is V+ of the AD3
  (5 V). The LM35 is not connected to Q1 electrically; it is connected **thermally** (put the flat face of the LM35
  against the metal tab of Q1 and hold it with heat-resistant tape, with a thin layer of thermal grease between)
- The tab of the IRLZ44N is connected to the drain. The body of the LM35 is plastic and may touch it, but do not let the
  pins of the LM35 or any metal other than the heat sink touch the tab

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/breadboard/12-thermal.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 LM35 (U2) added to 7-11 (U2 on the tab of Q1)
board: half
parts:
  U1: dip8 @ e5 LM358
  C1: capacitor/ceramic c6 c7 10n cap=left
  Rg: resistor d6 d18 100
  R2: resistor b7 b16 1k
  Q1: transistor/to220 j16(S) j17(D) j18(G) IRLZ44N cap=left
  Rs: resistor c16 c21 10 cap=above
  U2: ic3 h21 h22 h23 LM35
  AD:
    type: device
    at: top
    label: AD3 (V+, W1, Scope)
    pins: [V+, GND, W1, 2-, 2+]
  ADB:
    type: device
    at: bottom
    label: AD3 (Scope 1)
    pins: [1+, 1-]
  DUT:
    type: device
    at: top
    label: DUT (5V supply)
    pins: ["+", "-"]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - a5 -- +t5 red
  - AD.W1 -- a8 yellow
  - g5 -- g6 white
  - j7 -- -b7 black
  - j8 -- -b8 black
  - e18 -- f18 orange
  - e16 -- f16 green
  - a21 -- -t21 black
  - AD.2+ -- a16 green
  - AD.2- -- -t12 black
  - DUT.+ -- a17 purple
  - DUT.- -- -t26 black
  - e17 -- f17 purple
  - -t30 -- -b30 black
  - +t29 -- +b29 red
  - j21 -- +b21 red
  - j23 -- -b23 black
  - ADB.1+ -- j22 blue
  - ADB.1- -- -b25 black
```

</details>

- U2 (LM35, columns 21, 22 and 23 of the lower block; with the printed face toward you, V<sub>S</sub>, V<sub>OUT</sub>
  and GND from the left) is added to Fig. 2 of 7-11.
  Insert U2 to the right of Q1, bend its pins and put its body against the tab of Q1
- The lower + rail is tied to the upper + rail (V+ of the AD3) at column 29 and feeds V<sub>S</sub> of U2 (column 21).
  GND (column 23) goes to the lower − rail
- 1+ (blue) of Scope is on V<sub>OUT</sub> of U2 (`j22`), and 2+ (green) is on the top of Rs (`a16`, the same as in 7-11)
- To fit the heat sink, pull Q1 out, screw the heat sink to the tab (with grease), and insert Q1 back in the same holes.
  Choose the direction so that the heat sink does not touch the breadboard or the neighboring parts

## Instrument settings

The instruments are V+ (the supply of U1 and U2), W1 (the set voltage) and Scope of the Analog Discovery 3. The
temperature changes slowly, over minutes, so it is watched on a long Scope time base.
W1: Simple, DC, Offset 1.0 V (100 mA). In Scope, put 1+ on the LM35 and 2+ on the top of Rs, with 1+ at 100 mV/div, 2+ at
500 mV/div, and a time base of 60 s/div (10 minutes per screen).
On the slow time base the screen takes 10 minutes to fill. Start recording as W1 is turned on (t = 0 is the left edge of
the screen).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/scope/12-thermal-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 No heat sink — tab up 24 °C in 10 min (CH1 240 mV)
time: 60s/div
trigger: ch2 rising 500mV at -5div
ch1: {wave: "= 250mV + step(t) * 239mV * (1 - exp(-t / 91s))", range: 100mV/div, position: -4div}
ch2: {wave: "= 1V * step(t)", range: 500mV/div, position: -4div}
cursors: [0, 600s]
measure: [vmax, vmin]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/scope/12-thermal-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Heat sink (20 °C/W) — about 8 °C, slower
time: 60s/div
trigger: ch2 rising 500mV at -5div
ch1: {wave: "= 250mV + step(t) * 81mV * (1 - exp(-t / 227s))", range: 100mV/div, position: -4div}
ch2: {wave: "= 1V * step(t)", range: 500mV/div, position: -4div}
cursors: [0, 600s]
measure: [vmax, vmin]
```

</details>

Fig. 3 and Fig. 4 are ideal shapes made from the LTspice values of the thermal equivalent circuit (below), with an
ambient temperature of 25 °C. The 20 °C/W heat sink of Fig. 4 and the heat capacities are assumptions.
The two have the same scale; 100 mV on CH1 is 10 °C.

- **Fig. 3 (no heat sink)**: the tab temperature rises with a time constant of about 1.5 minutes and has almost stopped
  at 10 minutes. The rise is 239 mV = about 24 °C. ΔT ÷ P = 24 ÷ 0.395 ≈ 61 °C/W, close to the θ<sub>JA</sub> of
  62 °C/W in the datasheet minus the θ<sub>JC</sub> of 1.4 °C/W
- **Fig. 4 (with heat sink)**: the rise is about 8 °C, and the time constant is about 4 minutes (the heat sink has a large
  heat capacity). At 10 minutes it is still rising a little (75 mV at X2).
  ΔT ÷ P ≈ 20.5 °C/W = θ<sub>CS</sub> + θ<sub>SA</sub>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U2 | Temperature sensor (TO-92) | LM35 (10 mV/°C, 0 V at 0 °C) |
| — | Heat sink (small type for TO-220) | Thermal resistance θ<sub>SA</sub> around 20 °C/W (the value in the part's documentation; the calculation assumes this value) |
| — | Thermal grease and heat-resistant tape | Between the LM35 and the tab of Q1, and between Q1 and the heat sink |
| U1, Q1, Rs, Rg, R2, C1 | Same as 7-11 | LM358, IRLZ44N, 10 Ω (1 W), 100 Ω, 1 kΩ, 10 nF (103) |
| — | Power supply | U1 and U2 from V+ of the Analog Discovery 3 (5 V). The DUT is a 5 V USB adapter (100 mA) |
| — | Instruments and signal source | W1 (DC 1.0 V) and Scope (1+ = LM35, 2+ = top of Rs, 1− and 2− = GND) of the Analog Discovery 3 |

## Values to check

The values in the table are calculated values and LTspice values, not measured (ambient temperature taken as 25 °C).
Get the power in Q1 by measuring the DUT voltage and the voltage across Rs with a multimeter:
P = (V<sub>DUT</sub> − V<sub>Rs</sub>) × V<sub>Rs</sub> ÷ 10 Ω (0.4 W for 5 V and 1 V).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| LM35 output before starting | 250 mV (at 25 °C) | The ambient temperature. The rows below are rises from here |
| Tab rise after 10 minutes, no heat sink | about 24 °C (240 mV) | P × (θ<sub>JA</sub> − θ<sub>JC</sub>) = 0.395 × 60.6 |
| Time constant without heat sink (to 63 %) | about 1.5 minutes | Heat capacity of the TO-220 body (1.5 J/K assumed) × 60.6 °C/W |
| Tab rise after waiting long enough, with heat sink | about 8 °C (81 mV) | P × (θ<sub>CS</sub> + θ<sub>SA</sub>) = 0.395 × 20.5 |
| Time constant with heat sink | about 4 minutes | The heat capacity of the heat sink (10 J/K assumed) is large |
| Junction temperature (calculated) | tab + 0.4 × 1.4 ≈ tab + 0.6 °C | θ<sub>JC</sub> is small, so the tab temperature reads the junction almost directly |
| Thermal resistance worked out from the measured rise | ΔT ÷ P | Compare with the value in the heat sink documentation. If they disagree, suspect the grease or the contact |

**Estimate for a larger current**: the maximum junction temperature of the IRLZ44N is 175 °C (datasheet). To keep
T<sub>j</sub> at or below 100 °C with an ambient of 40 °C, the allowed power is (100 − 40) ÷ 62 ≈ 1 W without a heat
sink, and (100 − 40) ÷ (1.4 + 0.5 + 20) ≈ 2.7 W with a 20 °C/W heat sink.
The circuit of this exercise is limited by the 200 mA per hole of the breadboard, so the current stays at 100 mA.

## Verification with LTspice

In `sim/12-thermal.cir` the heat of Q1 was run as an electric equivalent circuit (current 1 A = 1 W, voltage
1 V = 1 °C, resistance 1 Ω = 1 °C/W, capacitance 1 F = 1 J/K).
The power of 0.395 W is the LTspice value from 7-11. The thermal resistances are datasheet values; the θ<sub>SA</sub> of
20 °C/W of the heat sink and the heat capacities (body 1.5 J/K, heat sink 10 J/K) are assumptions, not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Tab rise (no heat sink, 30 minutes) | about 24 °C | 23.9 °C | Agrees |
| Same at 10 minutes | almost stopped | 23.9 °C | Agrees |
| Time constant (no heat sink) | about 1.5 minutes | 92 s | Agrees |
| Tab rise (with heat sink, 30 minutes / 10 minutes) | about 8 °C / 7.5 °C (75 mV) | 8.1 °C / 7.5 °C | Agrees |
| Time constant (with heat sink) | about 4 minutes | 227 s | Agrees |
| Difference between junction and tab | about 0.6 °C | 0.55 °C | Agrees |

</details>

## Sources

Original work.

See also: [Infineon IRLZ44N datasheet](https://www.infineon.com/dgdl/irlz44npbf.pdf?fileId=5546d462533600a40153567217c32725), [TI LM35 datasheet](https://www.ti.com/lit/ds/symlink/lm35.pdf), [Thermal resistance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/熱抵抗)
