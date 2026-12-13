---
book: circuits
chapter: 6
id: 6-9
title: Current transformer
tier: 200
source: 自作
ja: 9f4945b061a31223dc7a24e325f5a90a00614448
---

# 6-9 Current transformer

To measure a current you normally cut the wire and insert an ammeter or a small resistor (a shunt) (0-1, 0-4). A
**current transformer** (CT) is a part that measures an AC current without cutting the wire, **just by passing the wire
through a core**. It is inside energy meters, breakers and clamp meters.

- The current I1 in the wire passed through the core (the primary, N1 turns) makes a flux, and it drives a current I2
  in the secondary (N2 turns) wound on the core. When you connect a small resistor R<sub>B</sub> (the load resistor,
  burden) to the secondary, **I2 = I1 × N1 / N2** (the inverse of the voltage ratio of 6-3; the more turns on the
  secondary, the smaller the current)
- Reading the voltage across R<sub>B</sub>, V2 = I1 × (N1 / N2) × R<sub>B</sub>, gives the primary current. The primary
  and the secondary are insulated, so the GND of the circuit being measured and that of the instrument may be separate
- **It cannot measure DC**. With DC the flux does not change, and no voltage appears on the secondary. The lower the
  frequency, the more current leaks (is shunted) through the self-inductance L2 of the secondary, and the smaller the
  reading. A rough guide for the lower limit is f<sub>c</sub> = R<sub>B</sub> / (2π L2) (π is pi); measure at
  frequencies several times above it

In this exercise you make a current transformer with a 100-turn secondary on an FT37-43, and compare its reading of the
current in the W1 circuit with the reading of the shunt RS (10 Ω, Ω is ohm). For the primary, the current wire passes
through the core 5 times (the reading is 5 times larger than with 1 pass, so even the current of about 10 mA from W1 can
be read).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/circuit/09-current-transformer.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 CT reads primary I (5 t primary, 100 t, RB 100 Ω)
parts:
  W1: sine 2,2 2,4.5 l=$\mathrm{W1}$
  G1: ground 2,4.5
  R1: resistor 2,2 4,2 220
  RS: resistor 4,2 6,2 10
  M1: voltmeter 4,1 6,1 l=$\mathrm{CH1}$
  T1: transformer 7.5,3 5t-100t
  G2: ground 6.5,4.5
  RB: resistor 9.5,2 9.5,4 100
  G3: ground 9.5,4.5
  M2: voltmeter 12,2 12,4 l=$\mathrm{CH2}$
wires:
  - 4,1 -- 4,2
  - 6,1 -- 6,2
  - 6,2 -- 6.5,2
  - 6.5,2 |- T1.A1
  - T1.A2 -| 6.5,4.5
  - T1.B1 -| 8.5,2
  - 8.5,2 -- 9.5,2
  - 9.5,2 -- 12,2
  - T1.B2 -| 8.5,4.5
  - 8.5,4.5 -- 9.5,4.5
  - 9.5,4 -- 9.5,4.5
  - 9.5,4.5 -- 12,4.5
  - 12,4 -- 12,4.5
style:
  grid: on
  pitch: 1.6
```

</details>

- The left of Fig. 1 is the circuit being measured: W1 (20 kHz, amplitude 2 V) → R1 (220 Ω, standing in for a load) →
  RS (10 Ω, the shunt for comparison) → primary of T1 → GND. The peak current is about 8.7 mA, within the range of W1
  (about 10 mA)
- T1 has a 5-turn primary (the wire passes through the core 5 times) and a 100-turn secondary. R<sub>B</sub> (100 Ω) is
  on the secondary
- CH1 reads across RS differentially (1 mV is 0.1 mA), CH2 across R<sub>B</sub>

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/breadboard/09-current-transformer.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (T1 5 t primary, 100 t secondary)
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 (W1 and Scope)
    pins: [W1, GND, 1+, 1-, 2+, 2-]
  R1: resistor c3 c8 220
  RS: resistor d8 d11 10
  T1: transformer/toroid b11(A1) b14(A2) b20(B1) b23(B2) FT37-43 5t:100t
  RB: resistor c20 c23 100
wires:
  - AD.W1 -- a3 yellow
  - AD.GND -- -t5 black
  - a14 -- -t14 black
  - a23 -- -t23 black
  - AD.1+ -- a8 orange
  - AD.1- -- a11 blue
  - AD.2+ -- a20 green
  - AD.2- -- -t21 black
```

</details>

Fig. 2 places R1 and RS on the left, T1 in the middle and R<sub>B</sub> on the right. The 4 pins of T1 are the two ends
of the primary wire (`b11` A1, `b14` A2) and the two ends of the secondary (`b20` B1, `b23` B2).

- For the primary, pass an ordinary jumper wire (insulated wire) through the hole of the core 5 times and insert both
  ends in the breadboard. For the secondary, wind 100 turns of 0.2–0.3 mm enameled wire on the core without gaps (about
  2 layers)
- W1 (yellow) goes to `a3`, and through R1 (`c3`–`c8`) and RS (`d8`–`d11`) to column 11 (A1). A2 (column 14) goes to
  the − rail (GND)
- R<sub>B</sub> (`c20`–`c23`) sits between the two ends of the secondary. B2 (column 23) goes to the − rail
- 1+ (orange) and 1− (blue) of Scope go across RS (`a8`, `a11`) differentially. 2+ (green) goes to B1 (`a20`), 2− to the
  − rail. GND of the AD3 also goes to the − rail
- **Do not pass current through the primary with the secondary open**. A current transformer is used with the secondary
  closed by R<sub>B</sub>; if it is open, a high voltage appears on the secondary (small at the 10 mA of this exercise,
  but dangerous in a CT for a large current)

## Instrument settings

The oscilloscope is Scope of the AD3. This exercise compares the amplitude ratio and the phase of two 20 kHz waves, which
is much lower than 10 MHz.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Sine, 20 kHz, amplitude 2 V, offset 0 V (also 1 kHz, 5 kHz and 100 kHz in the measurements) |
| Scope CH1 (across RS, differential) | DC, 50 mV/div |
| Scope CH2 (across R<sub>B</sub>) | DC, 50 mV/div |
| Time | 20 µs/div (µ is micro; 4 periods in 200 µs) |
| Trigger | CH1, rising, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/scope/09-current-transformer.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Shunt (CH1), CT (CH2) — ratio 0.48, 13° lead
time: 20us/div
trigger: ch1 rising 0V
ch1: {wave: sine 20kHz 174mVpp, range: 50mV/div}
ch2: {wave: sine 20kHz 83mVpp phase 13deg, range: 50mV/div}
cursors: [12.5us, 62.5us]
measure: [vpp, freq, phase]
```

</details>

Fig. 3 is an expected waveform drawn from the LTspice values. It is not a measurement. CH1 is the 8.7 mA peak × 10 Ω,
174 mVpp, and CH2 is 83 mVpp. The ratio of the two is 96 % of the ideal (N1 / N2 × R<sub>B</sub> / RS =
0.05 × 100 / 10 = 0.5). CH2 peaks a little earlier (13° lead) because the part that flows in L2 of the secondary (the
magnetizing current) is subtracted from the current of R<sub>B</sub>. The two are drawn on the same scale, so the ratio
of the heights can be read directly.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| T1 | Homemade current transformer (FT37-43) | 5-turn primary (insulated wire passed through) and 100-turn secondary (enameled wire; about 3.5 mH, rough guide from A<sub>L</sub>) |
| R1 | Resistor (load of the circuit being measured) | 220 Ω |
| RS | Resistor (shunt for comparison) | 10 Ω |
| R<sub>B</sub> | Resistor (load of the current transformer) | 100 Ω |
| — | Signal source and instruments | Wavegen W1, Scope 1+/1− (differential) and 2+ of the AD3 |

## Values to check

L2 of the secondary = 350 nH × 100² ≈ 3.5 mH and R<sub>B</sub> + winding ≈ 101 Ω, so the rough guide for the lower
limit is f<sub>c</sub> ≈ 101 / (2π × 3.5 mH) ≈ 4.6 kHz. The ratio at frequency f is 0.5 / √(1 + (f<sub>c</sub>/f)²),
and the lead is arctan(f<sub>c</sub>/f).

| Frequency of W1 | Ratio CH2 / CH1 (calculated) | Ratio (LTspice) | Lead (calculated) | Lead (LTspice) |
| --- | --- | --- | --- | --- |
| 1 kHz | 0.106 | 0.104 | 78° | 78° |
| 5 kHz | 0.368 | 0.361 | 43° | 43° |
| 20 kHz | 0.487 | 0.478 | 13° | 13° |
| 100 kHz | 0.500 | 0.489 | 3° | 3° |

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CH2 / CH1 at 20 kHz | about 0.48 | Close to the 0.5 set by the turns ratio and R<sub>B</sub>. CH2 ÷ 0.5 V/A gives the primary current |
| Ratio at 1 kHz | about 0.10 (20 % of ideal) | At low frequencies L2 acts as if it shorted R<sub>B</sub>, and the reading is small |
| With a 1-turn primary (just passed through) | about 17 mVpp at 20 kHz (one fifth of 5 turns) | The secondary current is proportional to the primary turns |
| With the primary wire passed the other way | CH2 reversed (shifted by 180°) | The same as the polarity of 6-8 |

With R<sub>B</sub> at 10 Ω, f<sub>c</sub> falls to one tenth (0.46 kHz) and the CT can be used down to lower
frequencies, but the reading also falls to one tenth. A real CT has a secondary of several thousand turns to make L2
large, so that it works at 50 Hz and 60 Hz too (the mains frequencies of Japan, which differ between east and west).

## Verification with LTspice

`sim/09-current-transformer.cir` runs a transient analysis with the frequency of W1 set to 1, 5, 20 and 100 kHz, and
reads the swing across RS and R<sub>B</sub> and the difference of their zero-crossing times. L is the rough guide from
A<sub>L</sub>; the coupling coefficient of 0.98 and the winding resistance are assumed, not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Match |
| --- | --- | --- | --- |
| Across RS (20 kHz) | about 174 mVpp | 173.7 mVpp | Agrees |
| Across R<sub>B</sub> (20 kHz) | about 83 mVpp | 83.0 mVpp | Agrees |
| Ratio (1 / 5 / 20 / 100 kHz) | 0.106 / 0.368 / 0.487 / 0.500 (calculated) | 0.104 / 0.361 / 0.478 / 0.489 | Agrees (2 % low by the coupling coefficient of 0.98) |
| Lead (1 / 5 / 20 / 100 kHz) | 78 / 43 / 13 / 3° (calculated) | 77.7 / 42.6 / 13.0 / 2.6° | Agrees |

</details>

## Sources

Original work.

See also: [Current transformer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/変流器), [Current transformer (Wikipedia)](https://en.wikipedia.org/wiki/Current_transformer)
