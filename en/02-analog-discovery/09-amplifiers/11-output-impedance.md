---
book: analog-discovery
chapter: 9
id: 9-11
title: Output impedance (load method)
tier: 200
source: 自作 (計器の操作は Digilent の Using the Oscilloscope)
board: BB
ja: 809ec12d4ee5fd032eddfd8ffef4c46c852ef21a
---

# 9-11 Output impedance (load method)

The output of an amplifier can be seen as "an ideal voltage source V<sub>o</sub> with an output impedance
Z<sub>out</sub> in series" (the Thévenin equivalent). Connecting a load RL lowers the output through the divider of
Z<sub>out</sub> and RL, so comparing **the output with the load removed, V<sub>o</sub>**, with **the output with it
connected, V<sub>L</sub>**, gives Z<sub>out</sub>.

Z<sub>out</sub> = RL × (V<sub>o</sub> / V<sub>L</sub> − 1)

The subject is the emitter follower of 2-2 of the circuits book. Its low output impedance of a few tens of Ω (ohms)
is the strength of this circuit, and here it is checked with numbers. RL is 47 Ω, about the same as Z<sub>out</sub>
(as with Rs in 9-10, reading errors affect the result least).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/11-output-impedance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Connect and remove RL on the follower output
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [2+, V+, W1, 1+, 1-, 2-, GND]
  Cin: ecap 7,6 5,6 10u
  R1: resistor 8,3 8,6 22k
  R2: resistor 9,6 9,9.5 10k
  Q1: npn 11,6 2SC1815
  RE: resistor 12,7.5 12,9.5 1k
  Cout: ecap 12,7.5 15,7.5 100u
  RL: resistor 15,7.5 15,9.5 47
wires:
  - AD.2+ -| 16,7.5
  - 16,7.5 -- 15,7.5
  - AD.V+ -| 8,3
  - 8,3 -- 12,3
  - Q1.C -| 12,3
  - AD.W1 -| 5,6
  - AD.1+ -| 4,6
  - 4,6 -- 5,6
  - 7,6 -- 8,6
  - 8,6 -- 9,6
  - 9,6 -- Q1.B
  - Q1.E -| 12,7.5
  - AD.1- -| 3,9.5
  - AD.2- -| 3,9.5
  - AD.GND -| 3,9.5
  - 3,9.5 -- 9,9.5
  - 9,9.5 -- 12,9.5
  - 12,9.5 -- 15,9.5
```

</details>

- R1 (22 kΩ), R2 (10 kΩ), RE (1 kΩ) and Cin (10 µF; µ is micro) are the same as 2-2. I<sub>e</sub> ≈ 0.83 mA
- Cout is changed from the 10 µF of 2-2 to **100 µF**. With 47 Ω, 10 µF would roll off below 339 Hz, but 100 µF puts
  that at 34 Hz, and at 10 kHz it is 0.16 Ω, negligible next to RL
- CH1 (1+) is on W1 (input), CH2 (2+) after Cout (output). Neither carries DC, so both can be viewed at fine scales

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/11-output-impedance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD (RL plugged in and out)
board: half
parts:
  Cin: capacitor/electrolytic c20(+) c16(-) 10uF v=16V
  R1: resistor b24 b20 22k
  Cout: capacitor/electrolytic d22(+) d27(-) 100uF v=16V
  RL: resistor a27 -t27 47
  Q1: transistor g20(B) g21(C) g22(E) 2SC1815
  R2: resistor h20 h15 10k
  RE: resistor h22 h27 1k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, W1, 1+, 1-, 2-, 2+]
wires:
  - AD.V+ -- +t8 red
  - AD.GND -- -t9 black
  - AD.W1 -- a16 yellow [h-10]
  - AD.1+ -- b16 orange [h10]
  - AD.1- -- -t18 black
  - AD.2- -- -t23 black
  - AD.2+ -- b27 purple
  - a24 -- +t24 red
  - a21 -- +t21 red
  - e20 -- f20 orange
  - e21 -- f21 red
  - e22 -- f22 gray
  - j15 -- -b15 black
  - j27 -- -b27 black
  - -t30 -- -b30 black
```

</details>

- The orientation of Q1 is the same as 9-1 (flat face to the back). Short wires across the gap carry the base
  (column 20), collector (column 21) and emitter (column 22) to the upper block. The collector goes to the + rail
  through `a21 -- +t21`
- Cin goes from column 16 (W1) to column 20 (base), with + on the base side (the base is at 1.5 V DC, W1 at 0 V).
  Cout has + on column 22 (emitter, 0.83 V DC) and − on column 27 (output)
- RL (47 Ω) goes straight from a of column 27 to the top − rail. **Pull RL out when measuring V<sub>o</sub>.** This is
  the only part that is plugged in and pulled out

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Wavegen | W1: Sine, 10 kHz, Amplitude 20 mV |
| Scope | Both CH1 and CH2 at 5 mV/div, 50 µs/div, average 16 times (rough guide). Vpp in Measurements. Read once with RL pulled out and once with it in |

The amplitude is kept to 20 mV because a class A emitter follower can swing only so far on the negative side.
The point where the current through the transistor reaches 0 in the negative half cycle is
I<sub>e</sub> × (RE ∥ RL) = 0.83 mA × 44.9 Ω = 37 mV, and an input of 20 mV (output 12 mV) stays within a third of it.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/scope/11-output-impedance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 With RL 47 Ω, CH2 drops to 0.59 × CH1 (calc.)
time: 50us/div
trigger: ch1 rising 0V
ch1: {wave: sine 10kHz 20mV, range: 5mV/div}
ch2: {wave: sine 10kHz 11.8mV, range: 5mV/div}
measure: [vpp, freq]
```

</details>

Fig. 3 shows calculated values with RL plugged in. With RL pulled out, CH2 returns to 19.4 mV (38.8 mVpp).
CH1 and CH2 are at the same 5 mV/div, so the ratio of the heights is the gain directly.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1, R2 | Resistor (1/4 W) | 22 kΩ, 10 kΩ |
| RE | Resistor (1/4 W) | 1 kΩ |
| RL | Resistor (1/4 W) | 47 Ω (the load plugged in and pulled out; 1.5 µW at 12 mV) |
| Cin | Electrolytic capacitor | 10 µF |
| Cout | Electrolytic capacitor | 100 µF (changed from the 10 µF of 2-2 so that 10 kHz does not drop with a 47 Ω load) |
| Q1 | NPN transistor | 2SC1815 |
| — | Power supply | V+ of the Analog Discovery (5 V) |

## Values to check

Calculated values, assuming hFE = 150, I<sub>e</sub> = 0.83 mA (the same assumptions as 2-2) and an output resistance
of 0 for W1.

| Item | Calculated value | What it shows |
| --- | --- | --- |
| r<sub>e</sub>′ = 26 mV / I<sub>e</sub> | 31.3 Ω | the resistance inside the emitter |
| Z<sub>out</sub> = RE ∥ (r<sub>e</sub>′ + (source resistance ∥ R1 ∥ R2 + r<sub>bb′</sub>) / hFE) | 30.5 Ω | with r<sub>bb′</sub> = 30 Ω. The source side shrinks to 1/hFE |
| Output with RL pulled out, V<sub>o</sub> | 19.4 mV (gain 0.969) | only the 1 MΩ of CH2 loads it |
| Output with RL 47 Ω connected, V<sub>L</sub> | 11.8 mV (gain 0.59) | falls by nearly the ratio 47 / (47 + 30.5) |
| Z<sub>out</sub> from the two = 47 Ω × (19.4 / 11.8 − 1) | 30.3 Ω | agrees with the calculation above |

- **A resistance in the signal source raises Z<sub>out</sub>.** With 10 kΩ between W1 and Cin,
  (10 kΩ ∥ 6.9 kΩ) / 150 = 27 Ω is added and Z<sub>out</sub> becomes about 57 Ω. This shows that an emitter follower
  presents the source resistance divided by hFE
- Error: a 1 % error in the ratio of V<sub>o</sub> to V<sub>L</sub> shifts Z<sub>out</sub> by about 2.5 % (with
  RL = 47 Ω). With RL at 1 kΩ the ratio is 0.97, and the same 1 % becomes about 33 %. **Choose RL close to the
  Z<sub>out</sub> you want to measure**
- With RL plugged in, the upper and lower peaks of the output differ slightly (+12.2 mV and −11.5 mV in LTspice).
  The signal moves I<sub>e</sub> and changes r<sub>e</sub>′; it becomes clear at larger amplitudes. Read half the
  Vpp

## Verification with LTspice

`sim/11-output-impedance.cir` (AC) and `sim/11-output-impedance-tran.cir` (transient, 20 mV input) solve Fig. 1, run with RL at 1 MΩ (pulled out) and 47 Ω.
Q1 uses the same 2SC1815 model as 9-1 (BF at 150 to match the assumption of 2-2). **It is an assumption, not a measured value**.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| I<sub>e</sub> | 0.83 mA | 0.889 mA | higher by the amount the model's V<sub>BE</sub> is below 0.7 V |
| Gain at 10 kHz (no RL, 47 Ω) | 0.969, 0.59 | 0.970, 0.596 | Agrees |
| Z<sub>out</sub> = 47 Ω × (V<sub>o</sub> / V<sub>L</sub> − 1) (10 kHz) | 30.3 Ω | 29.6 Ω | Agrees (the larger I<sub>e</sub> makes r<sub>e</sub>′ smaller) |
| Same formula at 100 Hz | — | 31.4 Ω | the reactance of 100 µF (16 Ω) mixes in a little. Measure at 10 kHz |
| Output amplitude (no RL, 47 Ω, transient) | 19.4, 11.8 mV | 19.4, +12.2 / −11.5 mV | Agrees. The up/down difference with RL is as the text notes |

</details>

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope).
Reference: [Emitter follower (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/エミッタフォロワ)
