---
book: etc
chapter: 3
id: 3-1
title: A one-transistor mixer — turning medium wave into a 455 kHz IF with a 2SC1815
tier: 300
source: 自作
board: BB
ja: c8a9ac49ed38baec5336113f64c2c577a574e514
---

# 3-1 A one-transistor mixer — turning medium wave into a 455 kHz IF with a 2SC1815

A circuit that mixes a local oscillator (LO) into a medium-wave signal (RF, 0.53–1.6 MHz) and turns it into a **455 kHz intermediate frequency (IF)**.
It is the mixer with the fewest parts, built from **one 2SC1815**, a standard transistor you probably have. RF goes into the base, LO into the emitter,
and a ceramic filter picks the difference frequency that appears at the collector.
The 3 ports RF, LO and IF are **50 Ω**, and the power supply is a single **5 V** supply. 3-2 (differential pair) and 4-1 of Chapter 4 (3SK291) have the same specification, so the 3 can be compared in one table (the comparison is in [3-3](03-compare.md)).

> [!WARNING]
> The characteristics are **from simulation only** and have **not been measured on hardware**. No SPICE model of the 2SC1815 was found, so
> a **stand-in model** made from commonly known rough figures (hFE about 250, fT about 80 MHz, Cob about 2 pF) was used ("Analysis method" in 3-3).
> Treat the values as starting points, and once it is built, measure and adjust (the "Adjustment" section).

## Specifications

| Item | Value |
| --- | --- |
| RF | 0.53–1.6 MHz (medium wave). 50 Ω |
| LO | RF + 455 kHz (0.985–2.055 MHz). 50 Ω. **0 dBm (0.32 V<sub>p</sub>) is the standard.** **Sine wave** |
| IF | 455 kHz. 50 Ω |
| Power supply | 5 V (single supply). Current about 0.8 mA (no signal) |
| Transistor | 2SC1815 (NPN, hFE rank GR or Y). TO-92, 3 pins |

## Why one transistor mixes

The collector current of a transistor grows exponentially with the base–emitter voltage v:
i<sub>C</sub> = I<sub>S</sub> exp(v / V<sub>T</sub>) (V<sub>T</sub> is about 26 mV).
When RF (v<sub>rf</sub>) and LO (v<sub>lo</sub>) add on v, the square term of the expanded exponential contains the **product** v<sub>rf</sub> · v<sub>lo</sub> / V<sub>T</sub><sup>2</sup>.
The product makes the sum (f<sub>RF</sub> + f<sub>LO</sub>) and difference (f<sub>LO</sub> − f<sub>RF</sub>) frequencies, and the collector tuning and the filter take out only the 455 kHz difference.
With a large LO, the transistor acts like a switch that conducts and stops in step with the LO, and the gain hardly depends on the LO amplitude any more
(Fig. 1 of 3-3; above LO −5 dBm the rise of the conversion gain slows).

The 3SK291 took RF and LO in through **separate entrances**, its two gates. In one transistor, **RF and LO go into the same junction**.
As a result, LO leaks easily into the RF entrance and RF into the LO entrance. RF and LO also appear as they are at the collector ("Values to check").

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/03-mixer-2sc1815/circuit/01-mixer.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 01 1-transistor 2SC1815 mixer (+5 V, 50 Ω, IF 455 kHz)
parts:
  VDD:  vcc 10,2 5V
  C6:   capacitor 6,3 6,5 100n
  C7:   ecap 8,3 8,5 10u
  RB1:  resistor 10,3 10,5 82k
  L1:   inductor 12,3 12,5 220u
  C3:   capacitor 14,3 14,5 560p
  RF:   port 2,8
  R1:   resistor 4,8 4,10 51
  C1:   capacitor 5,8 7,8 10n
  RB2:  resistor 10,8 10,10 22k
  Q1:   npn 12,8
  LO:   port 2,12
  R3:   resistor 4,12 4,14 51
  C2:   capacitor 5,12 7,12 10n
  RE:   resistor 12,12 12,14 470
  C4:   capacitor 16,5 18,5 10n
  R7:   resistor 20,5 20,7 2k
  FL1:  ceramic-filter 23,5 455kHz
  C5:   capacitor 27,5 27,7 1.2n
  L2:   inductor 27,5 30,5 100u
  IF:   port 32,5
  G1:   ground 6,5
  G2:   ground 8,5
  G3:   ground 4,10
  G4:   ground 10,10
  G5:   ground 4,14
  G6:   ground 12,14
  G7:   ground 20,7
  G8:   ground 23,7
  G9:   ground 27,7
wires:
  - 10,2 -- 10,3
  - 6,3 -- 8,3 -- 10,3 -- 12,3 -- 14,3
  - 10,5 -- 10,8
  - 2,8 -- 5,8
  - 4,8 -- 5,8
  - 7,8 -- 10,8
  - 10,8 -- Q1.B
  - 2,12 -- 5,12
  - 4,12 -- 5,12
  - 7,12 -- 12,12
  - Q1.E -- 12,12
  - Q1.C -- 12,5
  - 12,5 -- 14,5 -- 16,5
  - 18,5 -- 20,5 -- FL1.IN
  - FL1.GND -- 23,7
  - FL1.OUT -- 27,5
  - 30,5 -- 32,5
notes:
  - text 2,6 small left: "RF IN 50Ω"
  - text 2,10 small left: "LO IN 50Ω"
  - text 32,6 small left: "IF OUT 50Ω"
  - text 2,7 small blue left: "-30 dBm (10 mVp)"
  - text 2,11 small blue left: "0 dBm (0.32 Vp)"
  - text 32,7 small blue left: "-20.7 dBm (29 mVp) at RF -30 dBm"
  - text 14.5,2 small left: "L1, C3 tuned to about 454 kHz"
  - text 13,10 small blue left: "B 1.00 V, E 0.37 V, IC 0.79 mA"
style:
  pitch: 1.2
```

</details>

RF and LO come in from the left, Q1 in the middle mixes them, and the ceramic filter (FL1) on the right picks 455 kHz and sends it to IF OUT.
RF enters the base through C1 and LO the emitter through C2. The base sits at about 1.0 V from the divider RB1, RB2, and the emitter at about 0.37 V from the drop across RE.
Everything from the filter on (C4, R7, FL1, C5, L2) is the same as in 4-1. The blue numbers are the operating point and signal levels found by analysis.

### Three design points

- **The base sits near 1.0 V.** The 2SC1815 has a VBE of about 0.65 V, so with the emitter at 0.37 V, IC = 0.37 V ÷ 470 Ω ≈ 0.79 mA.
  The 82 kΩ and 22 kΩ divider gives 5 V × 22 ÷ 104 ≈ 1.06 V, and the drop from the base current (about 3 µA) brings it to 1.0 V. RE is 470 Ω so as not to let too much of the LO current escape
- **LO goes into the emitter.** The emitter is low, about 33 Ω (1/g<sub>m</sub> = 26 mV ÷ 0.79 mA), so a 50 Ω source can push current straight in.
  Compared with putting RF and LO side by side into the base, **the two entrances are separate and leakage is lower**. RE has no bypass capacitor (with one, LO would not reach the emitter)
- **The collector is fed through 220 µH in parallel with 560 pF.** This is the same tuning at about 454 kHz as in 4-1, and it presents a low impedance to RF and LO.
  2 kΩ (R7) in parallel with the filter input sets the source impedance seen by the filter

## Parts

| Part | Value | Note |
| --- | --- | --- |
| Q1 | 2SC1815 (GR or Y) | NPN, TO-92. With the flat face toward you, the pins are E, C, B from the left. Q1 in Fig. 2 is labeled B, C, E, so insert it by those labels |
| R1 | 51 Ω | 50 Ω termination of RF IN (in parallel with the port) |
| R3 | 51 Ω | 50 Ω termination of LO IN (in parallel with the port) |
| RB1 | 82 kΩ | base divider (upper) |
| RB2 | 22 kΩ | base divider (lower) |
| RE | 470 Ω | emitter resistor. Sets IC |
| R7 | 2 kΩ | termination of the ceramic filter input |
| R8 | 51 Ω | **for measurement**. 50 Ω load on IF OUT (outside the schematic; only in the breadboard figure) |
| C1, C2 | 10 nF | DC blocking for RF and LO (ceramic) |
| C3 | 560 pF | tunes to about 454 kHz in parallel with L1 (C0G / NP0) |
| C4 | 10 nF | IF to the filter (DC blocking) |
| C5 | 1.2 nF | output matching (shunt; C0G / NP0) |
| C6 | 100 nF | power supply decoupling (ceramic) |
| C7 | 10 µF 16 V | power supply decoupling (electrolytic; + to the supply side) |
| L1 | 220 µH | DC feed of the collector and IF tuning (low DC resistance) |
| L2 | 100 µH | output matching (series) |
| FL1 | SFU455B (455 kHz ceramic filter) | **input and output assumed to be 1.5 kΩ** (as in 4-1; to be checked by measurement) |
| Power supply | 5 V | the default supply |

The output matching is the same L network as in 4-1 (C5 and L2). It matches the filter output (1.5 kΩ) to 50 Ω.

## Wiring diagram

The highest frequency is 2.055 MHz, within the upper limit of the breadboard (3 MHz). The current is under 1 mA.
The board is `full` (63 columns). The AD3 sits at the bottom and connects the power supply, W1 (RF), W2 (LO), 1+ (IF OUT) and 2+ (the LO entrance).
Q1 goes in the upper half (rows a–e) at c12–c14, and **the B and E pins are carried to the lower half by short wires (blue, purple), while C is taken by a brown wire along row a to column 27 and then to the lower half** (it goes round the top so as not to cross the purple E wire).
In the lower half, each column of 5 holes can be used for one node, so the parts gather on 3 nodes: base (column 10), emitter (column 15) and collector (column 27).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/03-mixer-2sc1815/breadboard/01-mixer.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 02 Built on a breadboard (with AD3 W1, W2, CH1, CH2)
board: full
parts:
  Q1: transistor c12(B) c13(C) c14(E) 2SC1815
  R1: resistor i3 i6 51
  C1: capacitor/ceramic g3 g10 10n
  RB1: resistor h10 h8 82k
  RB2: resistor i10 i12 22k
  RE: resistor g15 g18 470
  C2: capacitor/ceramic h15 h21 10n
  R3: resistor i21 i24 51
  L1: inductor g27 g31 220u
  C3: capacitor/ceramic i27 i29 560p
  C4: capacitor/ceramic h27 h35 10n
  R7: resistor g35 g38 2k
  FL1: sip3 @ f35 SFU455B
  C5: capacitor/ceramic i37 i39 1.2n
  L2: inductor h37 h44 100u
  R8: resistor g44 g48 51
  C6: capacitor/ceramic g55 g58 100n
  C7: capacitor/electrolytic i55 i58 10u v=16V
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [V+, W1, GND, W2, 2+, 1-, 2-, 1+]
wires:
  - AD.V+ -- +b2 red
  - AD.GND -- -b4 black
  - +b8 -- j8 red
  - +b29 -- j29 red
  - +b31 -- j31 red
  - +b55 -- j55 red
  - -b6 -- j6 black
  - -b12 -- j12 black
  - -b18 -- j18 black
  - -b24 -- j24 black
  - -b36 -- j36 black
  - -b38 -- j38 black
  - -b39 -- j39 black
  - -b48 -- j48 black
  - -b58 -- j58 black
  - e12 -- f10 blue
  - a13 -- a27 brown
  - e27 -- f27 brown
  - e14 -- f15 purple
  - AD.W1 -- j3 yellow
  - AD.W2 -- j21 green
  - AD.2+ -- j22 green
  - g21 -- g22 green
  - AD.1+ -- j44 orange
  - AD.1- -- -b26 black
  - AD.2- -- -b28 black
style:
  text-size: 10
```

</details>

- Power: V+ of the AD3 (5 V from Supplies) goes in red to +b2 and GND in black to -b4. The base divider (RB1) is fed in red from +b at column 8, the L1 and C3 of the collector at columns 29 and 31, and the decoupling (C6, C7) at column 55
- GND wires go in black from columns 6, 12, 18, 24, 36, 38, 39, 48 and 58 down to the lower blue rail (-b)
- Q1: B (c12) → blue to f10 (base); C (c13) → brown from a13 along row a to a27, then from e27 to f27 (collector); E (c14) → purple to f15 (emitter)
- RF (yellow): W1 to j3. R1 (51 Ω) goes from column 3 to GND at column 6. C1 goes in row f from column 3 to the base at column 10
- LO (green): W2 to j21 and 2+ to j22 (the green wire g21–g22 joins the two columns). R3 (51 Ω) goes from column 21 to GND at column 24. C2 goes in row h from column 15 (emitter) to column 21
- IF (orange): 1+ to j44. 1− and 2− (black) to -b26 and -b28
- R8 (51 Ω) is the 50 Ω load of IF OUT (the AD3 input is 1 MΩ). It is a part on the instrument side, outside the schematic
- FL1 plugs into f35 (IN), f36 (GND) and f37 (OUT). It is the part with an orange rectangular body printed `SFU`

The holes of the parts are as follows.

| Part | Holes | Part | Holes |
| --- | --- | --- | --- |
| Q1 | c12 (B) c13 (C) c14 (E) | R7 2k | g35 / g38 |
| R1 51 | i3 / i6 | FL1 | f35 (IN) f36 (GND) f37 (OUT) |
| C1 10n | g3 / g10 | C5 1.2n | i37 / i39 |
| RB1 82k | h8 / h10 | L2 100u | h37 / h44 |
| RB2 22k | i10 / i12 | R8 51 | g44 / g48 |
| RE 470 | g15 / g18 | C6 100n | g55 / g58 |
| C2 10n | h15 / h21 | C7 10u | i55 (+) / i58 (−) |
| R3 51 | i21 / i24 | L1 220u | g27 / g31 |
| C3 560p | i27 / i29 | C4 10n | h27 / h35 |

## Instrument settings (Analog Discovery 3)

The instrument is the **Analog Discovery 3 (AD3)**. The IF is 455 kHz and the LO at most 2.055 MHz, all below 10 MHz, so
one unit covers the power supply, the signal generators, the oscilloscope and the spectrum analyzer.
Wire it as in the wiring diagram. The AD3 input is 1 MΩ, so **put the 50 Ω load R8 (51 Ω) on the instrument side of IF OUT**.
Without R8 the IF OUT voltage comes out about twice as large (+6 dB) and does not agree with the table.

| Item | Setting |
| --- | --- |
| Supplies | V+ = 5 V (V− is not used). Turn on the power before starting Wavegen |
| Wavegen W1 (RF) | Sine, 1.000 MHz, amplitude 32 mV (−20 dBm), offset 0 V. **Start at this level.** Once it agrees, set the amplitude to 10 mV (−30 dBm) |
| Wavegen W2 (LO) | Sine, 1.455 MHz, amplitude 0.32 V (0 dBm), offset 0 V |
| Scope CH1 | 1+ = IF OUT (top of R8), 1− = GND. 50 mV/div, time 1 µs/div |
| Scope CH2 | 2+ = the LO entrance (before C2), 2− = GND. Check that the LO amplitude is 0.32 V. 100 mV/div |
| Spectrum | channel CH1. Start 0 Hz, stop 2.5 MHz, FFT 8192 points, Flat Top window, vertical axis dBm (50 Ω) |

- The source of W1 (0 Ω) drives the 51 Ω termination R1 directly, so the W1 amplitude is the RF port voltage as it is (the same for LO, W2 and R3).
  Even at 0.32 V, W2 puts about 6 mA into 51 Ω, within the limit of Wavegen (30 mA)
- **The +9.3 dB assumes that the LO source is 0 Ω (Wavegen).** With a signal generator that has a 50 Ω output for the LO, the emitter input (about 30 Ω) loads it, the voltage drops, and the conversion gain becomes +1.2 dB ("Why the gain of the 3SK291 is small" in [3-3](03-compare.md))
- RF starts at 32 mV because at 10 mV (−30 dBm) the level is close to the resolution of Wavegen and the noise of the source shows.
  As Fig. 3 of 3-3 shows, the gain is constant up to −20 dBm, so the conversion gain reads the same at 32 mV
- The sample rate is 2.5 MHz × 2.56 = 6.4 MHz and the resolution 6.4 MHz ÷ 8192 ≈ 0.78 kHz. The IF (455 kHz) is well separated from RF and LO
- The dBm on the Spectrum vertical axis is power in 50 Ω. The −20.7 dBm of the IF stands as a peak of exactly **−20.7 dBm**
- W1 and W2 set their frequencies independently. **Set the LO yourself** to RF + 455 kHz (when you change RF, change LO too)

## Expected voltages

### DC (operating point from the analysis)

| Place | Voltage | Note |
| --- | --- | --- |
| VDD | 5.00 V | |
| Collector | 5.0 V | the drop across the DC resistance of L1 (5 Ω in the model) is 4 mV |
| Base | 1.00 V | divider of 82 kΩ and 22 kΩ |
| Emitter | 0.37 V | |
| IC | 0.79 mA | power about 3.9 mW (absolute maximum 400 mW) |
| Supply current | 0.84 mA | no signal. Includes 0.05 mA in the base divider. The average IC rises when the LO is applied |

RF IN, LO IN and IF OUT are **all at 0 V DC** (blocked by C1, C2, C4 and the filter). Do not apply DC from outside.

### AC (across the ports)

| Port | Condition | Power | RMS value | Peak value | Peak-to-peak |
| --- | --- | --- | --- | --- | --- |
| RF IN | standard (analysis condition) | −30 dBm | 7.1 mV | 10 mV | 20 mV |
| RF IN | first instrument setting | −20 dBm | 22 mV | 32 mV | 63 mV |
| RF IN | gain down by 1 dB (model) | about −14 dBm | about 45 mV | about 63 mV | about 0.13 V |
| LO IN | standard | 0 dBm | 0.22 V | 0.32 V | 0.63 V |
| LO IN | rough lower limit (conversion gain down by 2 dB) | −10 dBm | 71 mV | 0.10 V | 0.20 V |
| IF OUT | at RF −30 dBm | −20.7 dBm | 21 mV | 29 mV | 59 mV |
| IF OUT | at RF −20 dBm | −10.9 dBm | 64 mV | 91 mV | 0.18 V |

The voltage at the LO port does not appear directly across the base and emitter; **it enters the emitter, about 33 Ω, through C2**.
The voltage of W2 is across the 51 Ω R3, and at the same time current flows into the emitter through C2.

## Adjustment

1. Without RF or LO, check that **IC is about 0.8 mA** (emitter voltage about 0.37 V). If it is short, make RB2 larger (24 kΩ increases IC). Check the base voltage with an ammeter in the supply line or by the voltage across RE
2. Apply LO at 0 dBm and RF at −20 dBm (LO = RF + 455 kHz) and look at 455 kHz on IF OUT.
   Move the LO over −10 to +7 dBm and check that the gain hardly depends on the LO level
3. Move RF from 1.000 MHz to 0.6 MHz and 1.6 MHz (LO follows at RF + 455 kHz) and check that the gain stays even. On the 0.53 MHz side the gain drops by about 2 dB (Fig. 2 of 3-3)

## Instrument screen

Calculated values. IF OUT is from the analysis of 3-3 (RF −30 dBm and LO 0 dBm give **−20.7 dBm = 29 mV<sub>p</sub>** at IF OUT).
The LO and RF leakage is a **rough guide**: the collector values (3-3) multiplied by an **assumed** stopband depth of the filter (30 dB) and the attenuation of L2. It will differ on the real part (table below).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/03-mixer-2sc1815/spectrum/01-mixer.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 03 IF OUT spectrum (RF 1 MHz −30 dBm, LO 0 dBm)
device: ad3
sweep: 0-2.5MHz
samples: 8192
window: flattop
unit: dBm
ref: -17dBm
signal:
  - sine 455kHz 29mV
  - sine 1.455MHz 0.88mV
  - sine 1MHz 0.19mV
markers: [455k, 1.455M, 1M]
```

</details>

- The 455 kHz peak is the highest, at −20.7 dBm. Seen from RF −30 dBm, that is **a conversion gain of +9.3 dB**
- Besides the peak, the LO (1.455 MHz) and RF (1.000 MHz) leakage shows. **Both are well below the IF**, but
  their height is set by the stopband of the ceramic filter (table below). The values in the figure are an assumed rough guide
- The image-side (1.910 MHz) and sum (2.455 MHz) components are attenuated by the filter and L2 and do not show

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/03-mixer-2sc1815/scope/01-mixer.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 04 IF OUT waveform (RF −20 dBm, 455 kHz sine)
time: 1us/div
trigger: ch1 rising 0V
ch1: sine 455kHz 91mV
cursors: [0, 2.2us]
measure: [freq, vpp]
```

</details>

- The waveform with RF at 32 mV (−20 dBm). IF OUT is a 455 kHz sine wave of 91 mV<sub>p</sub> (0.18 Vpp)
- One period is 2.2 µs. At 1 µs/div, 10 divisions show 4.5 periods. It is set by the difference between the RF and LO frequencies, so
  moving the LO by 1 kHz moves the 455 kHz by 1 kHz too
- At RF −30 dBm the amplitude is only 29 mV<sub>p</sub>, and the noise of Wavegen and of the input makes the waveform ragged. To see its shape, use −20 dBm

### How the leakage guide was estimated

| Component | Estimate | Value at IF OUT |
| --- | --- | --- |
| LO 1.455 MHz | LO at the collector 0.50 V<sub>p</sub> (3-3) → filter stopband 30 dB (**assumed**) → L2 (914 Ω) with 50 Ω takes off 25 dB | 0.88 mV<sub>p</sub> (about −52 dBm) |
| RF 1.000 MHz | RF at the collector 77 mV<sub>p</sub> (3-3) → stopband 30 dB (**assumed**) → L2 (628 Ω) with 50 Ω takes off 22 dB | 0.19 mV<sub>p</sub> (about −64 dBm) |

The stopband of the real ceramic filter has not been checked, so **30 dB is an assumption**. If the measured leakage is larger, the stopband is shallower.

## Values to check

The 455 kHz at IF OUT is **about −20.7 dBm (peak value 29 mV)** with RF −30 dBm and LO 0 dBm.
The conversion gain is around +9 dB, and **on a real build it can be far off** (the model is a stand-in).
Measure with the Analog Discovery 3 as in Figs. 03 and 04 above.

| What to check | Expected value |
| --- | --- |
| IF frequency | 455 kHz (with RF 1.000 MHz and LO 1.455 MHz; LO − RF) |
| IF level (RF −30 dBm) | −20.7 dBm (29 mV<sub>p</sub>). Conversion gain +9.3 dB |
| IF level (RF −20 dBm) | −10.9 dBm (91 mV<sub>p</sub>). Gain +9.1 dB, almost the same |
| Halve the RF amplitude | the IF also drops by 6 dB (slope 1; the gain is constant up to −20 dBm) |
| Set RF to −10 dBm | the gain drops to +7.1 dB (compression begins). The slope becomes less than 1 |
| LO at −10 dBm (0.10 V<sub>p</sub>) | gain +7.3 dB (with RF −30 dBm the IF is about −22.6 dBm) |
| LO at +7 dBm (0.71 V<sub>p</sub>) | gain +10.6 dB (only 1.3 dB above 0 dBm) |
| Stop the LO | the IF disappears (nothing to mix with) |
| Move only RF, LO fixed | the IF moves away from 455 kHz and falls sharply outside the filter bandwidth (about 12 kHz) |
| Look at the collector (bottom of L1) | LO and RF appear higher than the IF (LO +8.9 dB, RF +7.3 dB). At IF OUT the filter takes them off |
| LO and RF leakage | well below the IF at IF OUT. The height depends on the filter (the values in Fig. 03 are a rough guide) |

## Cautions

- The medium-wave RF input has **no tuned circuit in front**. The image (LO + 455 kHz) comes out with the same gain, so
  in real use, put a tuned circuit such as a variable capacitor in front of RF
- The mixer output has one ceramic filter. How deeply RF, LO and the sum frequency are removed is set by the filter type
- In one transistor RF and LO go into the same junction, so **making the LO too large does not raise the gain and only increases leakage**. Start at 0 dBm
- The 2SC1815 has a high voltage rating and is hard to damage, but do not apply DC to the base. If DC is applied from outside to the RF or LO entrance, C1 and C2 block it, so the entrances are protected

## Verification with LTspice

The conversion gain of the one-transistor mixer was also solved in LTspice at two points, LO +7 dBm with and without R7, and compared with ngspice.
ngspice and LTspice agree within 0.1 dB: +10.58 / +10.56 dB with R7 and +15.80 / +15.76 dB without R7.
This agrees with "LO at +7 dBm: gain +10.6 dB" in the table (RF −30 dBm, source 0 Ω; the netlists and tables are in sim/ltspice/, the decks are `single_r7.cir` and `single_nor7.cir`).
The other points in the table (+9.3 dB at LO 0 dBm and so on) are ngspice values only and were not solved in LTspice.
This is a cross-check of the same stand-in model in two simulators, not a confirmation that the model or the hardware is right.

## Sources

- The electrical characteristics of the 2SC1815 (hFE, fT, Cob) are commonly known rough figures. The datasheet text itself was not read directly
- [CFX455G (Murata)](https://pdf.jiepei.com/cfx455g-28251406.html) — states an input and output of 1500 Ω (the same filter as 4-1)
- The circuit was drawn by replacing the 3SK291 of 4-1 with a 2SC1815. Unlike the self-oscillating converter of 9-10, it is **separately excited**, with the LO applied from outside
