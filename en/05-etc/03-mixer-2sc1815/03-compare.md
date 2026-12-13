---
book: etc
chapter: 3
id: 3-3
title: Comparing three mixers by simulation — conversion gain, leakage and P1dB
tier: 300
source: 自作
board: —
ja: 096cdc32aaeeb6f9755bb4658b0d66f3bf187fba
---

# 3-3 Comparing three mixers by simulation — conversion gain, leakage and P1dB

The three mixers 3-1 (one 2SC1815), 3-2 (2SC1815 differential pair) and 4-1 (3SK291) are **analyzed by the same procedure** to the same specification (RF 0.53–1.6 MHz, IF 455 kHz, 5 V supply) and compared.
The items compared are how the conversion gain depends on LO power, RF frequency and RF power, the LO and RF leakage, P1dB and the supply current.
All three have the same output circuit (455 kHz tuned circuit → R7 2 kΩ → ceramic filter → 50 Ω IF OUT), and the conversion gain reads with the same definition (power at IF OUT ÷ available power of RF).

## Conclusion — the differential pair (3-2) is recommended

**If you pick one for a medium-wave superheterodyne, the 2SC1815 differential pair (3-2) is recommended.** There are 4 reasons.

- **The gain does not depend on the conditions**: +0.3 dB. With the LO anywhere in −5 to +16 dBm, and with an LO source of 0 Ω or 50 Ω, it moves only ±0.2 dB.
  The +9.3 dB of the one-transistor mixer holds only when the LO source is 0 Ω (Wavegen); with a 50 Ω signal generator it becomes +1.2 dB. The 3SK291 gives +1.4 dB at LO +7 dBm
- **Flat over the whole medium-wave band**: +0.3 to +0.4 dB over 0.53–1.6 MHz. The one-transistor mixer drops about 2 dB at the low end
- **A small LO is enough**: −10 dBm will do (only 1.1 dB below 0 dBm). The 3SK291 needs +7 dBm
- **RF is canceled**: before the filter, RF is 36 dB below the IF (the one-transistor mixer has it 7 dB above). The current is small, 1.45 mA, and the parts are three leaded 2SC1815s and two 2SA1015s, easy to get

There are 2 things to keep to when using the differential pair.

- **Match the left and right**: use 1 % parts for the 220 Ω at the mirror emitters, and pick the transistors from the same bag. If the 220 Ω is 4.5 % off, the cancellation becomes shallower, 32 dB (analysis)
- **The IF filter is needed**: the LO is not canceled and appears 10 dB above the IF before the filter

Depending on the purpose, one of the other two may suit better.

| Purpose | Recommended | Reason |
| --- | --- | --- |
| Build one medium-wave radio | **differential pair (3-2)** | the 4 points above |
| Minimum parts, to see how mixing works | one transistor (3-1) | one transistor. With the LO from a 0 Ω source (Wavegen), +9.3 dB, the largest of the three. But RF and LO both appear above the IF at the collector, and P1dB is about −14 dBm |
| Withstand large inputs near a strong broadcast station | 3SK291 (4-1) | P1dB is about 0 dBm, the highest of the three, and RF and LO go into separate gates. But it needs +7 dBm of LO and about 10 mA of current, and the part is surface-mount |

This conclusion comes only from simulation with stand-in models and has not been checked on hardware (cautions below).
In particular, the depth of cancellation of the differential pair is expected to become shallower on the real part, 20–30 dB.
**The conversion gains of the three all line up around 0 to +1.5 dB** (except when the one-transistor mixer is driven from a 0 Ω source). In a medium-wave radio, IF amplification is needed after the mixer.

> [!WARNING]
> **All of these are from simulation only and have not been measured on hardware.** The 2SC1815 and 2SA1015 are stand-in models made from rough figures for hFE, fT and Cob,
> and the 3SK291 is also the stand-in model of 4-2. **A comparison between stand-in models is for seeing trends**, and the numbers will change on hardware.
> The main points (6 points of conversion gain) were also cross-checked in LTspice and agreed with ngspice within 0.1 dB ("What was cross-checked" below).

This exercise has no wiring diagram, Analog Discovery 3 or oscilloscope figure — it looks only at simulation results, and there is no circuit to build (the circuits to build are the figures of 3-1, 3-2 and 4-1).

## What was left out of the comparison — the diode ring (DBM)

The diode ring (DBM) is a standard in receiver textbooks, but it does not fit the 5 V, medium-wave, 50 Ω specification (its conversion gain is negative and its LO is +7 dBm or more), and winding the toroids is a lot of work, so it is left out of the comparison. The detailed reasons are split off into [side note: what was left out of the comparison in 3-3 (in Japanese)](../../../05-etc/03-mixer-2sc1815/03-dbm/README.md).

## Analysis method

- Tool: ngspice 39 (a Debian Docker image). The netlists use only standard SPICE elements.
  The one-transistor mixer is reproduced by `lib.py` (circuit description and FFT) and `main.py` (sweeps) in sim/, with results in `sim/results.json`.
  The differential pair (3-2) is `diff_output.py` (results in `sim/diff_output.json`), and the comparison under matched conditions is `compare_gain.py` (results in `sim/compare_gain.json`).
  The netlists of the one-transistor mixer and the differential pair are `sim/single.cir` and `sim/diff.cir`
- Stand-in model of the 2SC1815: IS = 2 × 10<sup>−14</sup>, BF = 250, VAF = 100, RB = 30 Ω, CJE = 8 pF, CJC = 2 pF, TF = 2 ns. **The values are assumptions made from commonly known rough figures (hFE about 250, fT about 80 MHz, Cob about 2 pF)**; the datasheet text itself was not read directly.
  The 2SA1015 (the current mirror of 3-2) is a PNP built the same way with BF = 200, VAF = 50, CJC = 4 pF (assumed)
- The 3SK291 uses the values from the analysis of 4-2 as they are (stand-in model; LO +7 dBm is the standard)
- Ceramic filter: the same as 4-2. A third-order LC ladder of 1.5 kΩ with a bandwidth of about 12 kHz (not a model of a real part number; its stopband is much deeper than the real part's)
- Conditions: RF −30 dBm (10 mV<sub>p</sub>), LO 0 dBm (0.32 V<sub>p</sub>), LO = RF + 455 kHz. **Both LO and RF are sine waves. The sources are 0 Ω (the same as Wavegen)**, and the amplitude is the port voltage (equivalent to the power matched to 50 Ω). The last 1 ms of a 1.4 ms transient analysis is put through an FFT (Hanning window)
- **Conversion gain = power at IF OUT (50 Ω) ÷ available power of RF** (dB). With a 50 Ω load this equals the IF voltage ÷ the RF port voltage
- Leakage (LO, RF) was measured at the collector for the one-transistor mixer and at the mirror output for the differential pair (both before the filter)

## Summary of results

| Item | One transistor (3-1) | Differential pair (3-2) | 3SK291 (4-1) |
| --- | --- | --- | --- |
| Conversion gain (LO 0 dBm) | **+9.3 dB** | +0.3 dB | −4.1 dB |
| Conversion gain (standard LO) | +9.3 dB (0 dBm) | +0.3 dB (0 dBm) | +1.4 dB (+7 dBm; +1.2 dB with a 0 Ω source) |
| Conversion gain (LO source 50 Ω) | **+1.2 dB** (regardless of LO) | +0.3 dB | −4.1 / +1.4 dB (LO 0 / +7 dBm) |
| Lowest sufficient LO (gain within 2 dB) | **−10 dBm** | **−10 dBm** | +4 dBm |
| With the LO raised | +10.6 dB at +7 dBm (rises gently) | +0.4 dB at +7 dBm (almost constant) | +2.2 dB at +10 dBm (keeps rising) |
| Variation of conversion gain across medium wave | 7.5–9.6 dB (low at 0.53 MHz) | 0.3–0.4 dB | around 1.4 dB (±0.1 dB) |
| Input 1 dB compression point (P1dB) | about −14 dBm | about −13 dBm | about 0 dBm (the model is optimistic) |
| LO leakage (relative to the IF, before the filter) | +8.9 dB above the IF | +10 dB above the IF (not removed) | LO at the drain in 4-2 is 1.17 V<sub>p</sub> |
| RF leakage (relative to the IF, before the filter) | +7.3 dB above the IF | **−36 dB relative to the IF** (canceled) | RF at the drain in 4-2 is 52 mV<sub>p</sub> |
| Supply current (no signal) | 0.84 mA | 1.45 mA | about 10 mA |
| Parts | one transistor | five transistors (2SC1815 × 3, 2SA1015 × 2) | one FET (SMD) |
| Output | 50 Ω (with filter) | 50 Ω (with filter) | 50 Ω (with filter) |

**Difference from the original version**: the differential pair in this table is the present 3-2, with the output combined into one line by a current mirror.
The original 3-2 had 3.3 kΩ on each of the two collectors and was given as +12.1 dB from the ratio of the difference voltage. That was a voltage ratio at a point whose output is not 50 Ω; with one side connected to the same output circuit as the one-transistor mixer and the 3SK291, it was −20.7 dB (section below).
The analysis of the original version is kept in `main.py` and under `diff` in `sim/results.json`.

- **The one-transistor mixer needs only a small LO** (the gain nearly levels off at −5 dBm), but **RF and LO both appear above the IF at the collector**. It relies on the IF filter to remove them. **The +9.3 dB holds when the LO source is 0 Ω**; with a 50 Ω source it is +1.2 dB
- **The differential pair cancels RF** (36 dB below the IF before the filter), but **the LO does not disappear**. Raising the LO up to +16 dBm does not make the cancellation shallower (in the original version it became shallower from +4 dBm, probably because the 3.3 kΩ outputs swung widely with the LO. In the mirror without a tuned circuit, too, the LO swing made the cancellation shallower, −15 dB. In the present version the tuned circuit removes the LO)
- **The 3SK291 needs +7 dBm of LO.** The higher the LO, the more the gain keeps rising. RF and LO go in through **separate entrances**, the two gates, so RF and LO do not go into the same junction as in a single transistor (a comparison of the leakage levels cannot be put in this table, because 4-2 gives only values after the filter)

## Figures

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/03-mixer-2sc1815/graph/03-compare-1.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 1 Conversion gain vs LO power (RF 1 MHz −30 dBm)
x: LO power dBm -20..10
y: Conversion gain dB -8..14
lines:
  One transistor dB:
    - -20 1.8
    - -15 5.2
    - -10 7.3
    - -5 8.4
    - 0 9.3
    - 4 10.0
    - 7 10.6
  Differential pair dB:
    - -20 -7.0
    - -15 -3.2
    - -10 -0.8
    - -5 0.1
    - 0 0.3
    - 4 0.4
    - 7 0.4
    - 10 0.5
  3SK291 dB:
    - 0 -4.1
    - 4 0.0
    - 7 1.4
    - 10 2.2
```

</details>

The one-transistor mixer's gain nearly levels off at LO −5 dBm. The differential pair is almost constant from −5 dBm up (+0.1 to +0.5 dB). The 3SK291 uses the values of 4-2, and its gain keeps rising as the LO gets larger.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/03-mixer-2sc1815/graph/03-compare-2.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 2 Conversion gain vs RF frequency (RF −30 dBm)
x: RF frequency Hz 500k..1.7M
y: Conversion gain dB -2..14
lines:
  One transistor dB:
    - 0.53M 7.5
    - 0.6M 8.0
    - 0.8M 8.9
    - 1.0M 9.3
    - 1.2M 9.5
    - 1.4M 9.6
    - 1.6M 9.6
  Differential pair dB:
    - 0.53M 0.4
    - 0.6M 0.4
    - 0.8M 0.4
    - 1.0M 0.3
    - 1.2M 0.3
    - 1.4M 0.4
    - 1.6M 0.3
  3SK291 dB:
    - 0.53M 1.5
    - 0.6M 1.4
    - 0.7M 1.4
    - 0.8M 1.4
    - 1M 1.4
    - 1.2M 1.4
    - 1.4M 1.4
    - 1.6M 1.4
```

</details>

The LO is RF + 455 kHz, at +7 dBm for the 3SK291 and 0 dBm for the 2SC1815.
The differential pair and the 3SK291 are flat over the whole medium-wave band. The one-transistor mixer is about 2 dB lower at the 0.53 MHz end (cause not verified; the LO is at its low end, 0.985 MHz).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/03-mixer-2sc1815/graph/03-compare-3.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 Conversion gain vs RF power
x: RF power dBm -40..5
y: Conversion gain dB -14..14
lines:
  One transistor dB:
    - -40 9.3
    - -30 9.3
    - -20 9.1
    - -15 8.6
    - -10 7.1
    - -7 5.4
    - -5 3.8
    - 0 -1.1
    - 5 -6.3
  Differential pair dB:
    - -40 0.4
    - -30 0.3
    - -20 0.2
    - -15 -0.2
    - -10 -1.4
    - -7 -2.8
    - -5 -4.0
    - 0 -8.3
    - 5 -13.3
  3SK291 dB:
    - -40 1.4
    - -30 1.4
    - -20 1.4
    - -15 1.3
    - -10 1.3
    - -5 1.1
    - 0 -0.2
```

</details>

The LO is 0 dBm for the 2SC1815 and +7 dBm for the 3SK291.
At small signal the gain is constant. As the signal grows, the one-transistor mixer and the differential pair fall at almost the same point (about 2 dB and 1.7 dB at −10 dBm), and the 3SK291 holds up to 0 dBm (the stand-in model is square-law and optimistic).

## Why the gain of the 3SK291 is small — separating the causes under matched conditions

The +1.4 dB of the 3SK291 is smaller than the +9.3 dB of the one-transistor mixer. To separate **whether it is low because it is a FET, or because of the measurement method and conditions**, the analysis was redone under the same conditions.
To reproduce: `sim/compare_gain.py` (results in `sim/compare_gain.json`). It is an ngspice transient analysis, with the same models and circuit values as the analysis above.

> [!WARNING]
> **This separation is done on stand-in models; the hardware was not measured.** There is no SPICE model of the 3SK291; it and the 2SC1815 are stand-ins (a square-law MOSFET and a bipolar transistor made from rough figures).
> The main points were also cross-checked in LTspice ("What was cross-checked" below). Read the dB differences as trends and do not give meaning to the decimal places.

### How the conditions were matched

- **Definition of gain**: "power of the 455 kHz delivered to the load ÷ available power of RF" (power gain). The available power of RF is the power of the port voltage produced by a source matched to 50 Ω (10 mV<sub>p</sub> at −30 dBm). With a 50 Ω load it equals the voltage ratio
- **Output circuit**: for all three, "tuned circuit (220 µH, 560 pF) → R7 (2 kΩ) → ceramic filter → 50 Ω". The differential pair is the present 3-2 (difference combined into one line by a current mirror)
- **Signal source**: 0 Ω (Wavegen), as in 3-1 and 3-2, is the reference; the case with only the LO from a 50 Ω source was also measured. The 3SK291 was also measured with the 50 Ω source of the original 4-2
- **A comparison independent of the load**: the output was fed into a 0 V ammeter (short circuit) to get the **conversion transconductance** G<sub>c</sub> = IF short-circuit current ÷ RF port voltage. This compares the devices even when the output circuits differ

### Results — conversion gain with the same output circuit

RF −30 dBm, RF 1.000 MHz. The unit is dB (power of the IF delivered to the load ÷ available power of RF). The differential pair values are from `sim/diff_output.py`.

| Condition | One transistor | Differential pair (3-2) | 3SK291 |
| --- | --- | --- | --- |
| LO 0 dBm, with R7 (2 kΩ) | +9.3 | +0.3 | −4.2 |
| LO +7 dBm, with R7 | +10.6 | +0.4 | +1.2 |
| LO +13 dBm, with R7 | +11.5 | +0.5 | +2.5 |
| LO +7 dBm, without R7 | +15.8 | +5.2 | +6.3 |
| LO +13 dBm, without R7 | +16.7 | +5.2 | +7.7 |
| **LO source 50 Ω**, LO 0 / +7 dBm, with R7 | **+1.2** / +1.2 | +0.3 / +0.4 | −4.2 / +1.3 |

- For the 3SK291 and the differential pair, the gain changes only ±0.1 dB whether the source is 0 Ω or 50 Ω (their LO entrances are high impedance). **For the one-transistor mixer it changes by 8 dB depending on whether the LO source is 0 Ω or 50 Ω**: the emitter input is low, about 30 Ω; a 0 Ω source swings it while holding its voltage, but the voltage of a 50 Ω source drops
- The original 3-2 (3.3 kΩ each, +12.1 dB from the ratio of the difference voltage) was −20.7 dB with one side connected to the same output circuit. Combining the output into one line with a current mirror added +5 dB, and splitting the 470 Ω at the emitter of Q3 into 47 Ω + 430 Ω (bypassed) added +16 dB, giving the present +0.3 dB ("Comparing output methods and choosing one" in 3-2)

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/03-mixer-2sc1815/graph/03-compare-4.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Gain with the same output circuit (RF −30 dBm)
x: LO power dBm -10..16
y: Conversion gain dB -16..14
lines:
  One transistor (0 Ω LO) dB:
    - -10 7.3
    - -5 8.4
    - 0 9.3
    - 4 10.1
    - 7 10.6
    - 10 11.1
    - 13 11.5
    - 16 11.9
  One transistor (50 Ω LO) dB:
    - -10 -0.3
    - -5 0.9
    - 0 1.2
    - 4 1.2
    - 7 1.2
    - 10 1.1
    - 13 1.1
    - 16 1.1
  3SK291 dB:
    - -10 -14.6
    - -5 -9.5
    - 0 -4.2
    - 4 -0.1
    - 7 1.2
    - 10 2.1
    - 13 2.5
    - 16 2.7
  Differential pair (3-2) dB:
    - -10 -0.8
    - -5 0.1
    - 0 0.3
    - 4 0.4
    - 7 0.4
    - 10 0.5
    - 13 0.5
    - 16 0.5
```

</details>

The one-transistor mixer is large only when the LO source is 0 Ω; with 50 Ω it is +1.1 to +1.2 dB regardless of the LO, the same as the 3SK291 at +7 dBm (+1.2 dB).
The 3SK291 bends at LO +7 dBm and is still only +2.7 dB at +16 dBm. The differential pair is almost constant from −5 dBm up, +0.1 to +0.5 dB.

### Results — comparing the devices themselves (conversion transconductance)

G<sub>c</sub> measured with the output shorted (independent of the load). I<sub>DD</sub> is the supply current with the signals applied (for the differential pair, excluding the divider at the mirror output).

| Device and condition | G<sub>c</sub> | I<sub>DD</sub> | G<sub>c</sub> ÷ I<sub>DD</sub> |
| --- | --- | --- | --- |
| one transistor, LO source 0 Ω, LO 0 dBm | 19.9 mS | 1.27 mA | 15.7 mS/mA |
| one transistor, LO source 50 Ω, LO 0 / +7 dBm | 7.8 / 7.8 mS | 1.14 / 1.65 mA | 6.8 / 4.7 mS/mA |
| 3SK291, LO 0 dBm | 4.3 mS | 9.6 mA | 0.45 mS/mA |
| 3SK291, LO +7 dBm | 8.0 mS | 8.5 mA | 0.94 mS/mA |
| 3SK291, LO +13 dBm | 9.1 mS | 7.2 mA | 1.3 mS/mA |
| differential pair (3-2), LO 0 / +7 dBm | 7.6 / 7.7 mS | 1.33 mA | 5.7 / 5.8 mS/mA |
| original 3-2 (RE 470 Ω, current of one side) | 0.62 mS | 1.33 mA | 0.47 mS/mA |

**With an LO source of 50 Ω, the G<sub>c</sub> of the one-transistor mixer (7.8 mS), the differential pair (7.6 mS) and the 3SK291 (8.0 mS at +7 dBm) are almost the same.** The difference is the current: the 3SK291 passes about 5 times as much (8.5 mA against 1.3–1.65 mA) to reach the same G<sub>c</sub>.
What puts the FET at a disadvantage is not the gain itself but **the current and LO level needed for the same conversion transconductance** (a square-law FET has a small g<sub>m</sub> ÷ I<sub>D</sub>).

### How much each cause contributes to keeping the 3SK291 at +1.4 dB

The change when one condition at a time is altered, taking the 3SK291 (LO +7 dBm, +1.24 dB with a 0 Ω source) as the reference.

| Cause | Effect on gain | How it was separated |
| --- | --- | --- |
| (a) the roughly 6 dB of the 51 Ω on the RF side | **0 dB** | the gain reference is "the port voltage of a matched source", which does not include the division by the 51 Ω at the port (the actual gate voltage is only 0.1 dB above the reference). The statement in 4-2 that it "includes an attenuation of about 6 dB" was wrong and has been corrected. The one-transistor mixer and the differential pair use the same reference |
| (b) R7 = 2 kΩ (the price of matching IF OUT to 50 Ω) | **−5.0 dB** (+6.3 dB without R7) | the one-transistor mixer also loses 5.2 dB and the differential pair 4.7 dB, so **it makes no difference in comparing the three**, but the absolute values look small. With R7 removed, IF OUT is not matched to 50 Ω, the −3 dB width narrows from 11.6 kHz to 7.8 kHz, and the rejection at ±20 kHz becomes shallower, from 30 dB to 17–20 dB (4-2) |
| (c) the scale of the original 3-2 | only the original 3-2 looked 33 dB larger | the +12.1 dB was a voltage ratio of outputs with 3.3 kΩ each. With the same output circuit it is −20.7 dB. Unrelated to the 3SK291 versus the one-transistor mixer. The present 3-2 gives +0.3 dB with the same output circuit |
| (d) G2 = 1.41 V | **0 to 0.1 dB** | at LO +7 dBm the maximum is at 1.3–1.5 V (+1.1 to +1.25 dB). At LO 0 dBm the optimum shifts to about 1.6 V, where it is 2 dB better (LO 0 dBm is not the standard). The reason for the shift is in 4-2 (the point where the top of the midpoint swing meets the saturation boundary of M1 moves to the high side of G2 as the LO gets smaller) |
| (e) G1 (drain current) | **0 dB** | maximum at 1.24 V (8.5 mA). 1.4 V (10.7 mA) gives −0.1 dB and 1.0 V (5 mA) −3.2 dB |
| (f) LO at +7 dBm | **+1.3 dB** (+13 dBm), +1.5 dB (+16 dBm) | bends at +7 dBm, and gains little beyond. −5.5 dB at LO 0 dBm |
| (g) the device (the nature of a FET) | **0 dB** against the one-transistor mixer and differential pair with a 50 Ω LO source (G<sub>c</sub> 8.0 against 7.8 and 7.6 mS) | against the one-transistor mixer with a 0 Ω LO source (+9.3 dB) it is about 8–9 dB smaller, but that is the advantage the one-transistor mixer gets from a 0 Ω source. The FET's disadvantage is **5 times the current and an LO of +7 dBm or more** |
| (h) threshold and capacitances of the real 3SK291 | **not verified** | λ (lambda), the threshold and the G2-side capacitance of the stand-in model are assumptions. They will differ on hardware |

**Answer: the gain is small mainly because of the output circuit (R7), and because in the original comparison the one-transistor mixer had the favorable condition of a 0 Ω LO source. The gain is not low because it is a FET.** The weakness of the 3SK291 shows not in gain but in **current (about 8.5 mA) and LO level (+7 dBm or more)**.
Its strengths are P1dB (about 0 dBm, though the model is optimistic) and being able to put RF and LO into separate gates.

To improve the 3SK291 under matched conditions, remove R7 and set the LO to +13 dBm for +7.7 dB (source 0 Ω, G2 and G1 unchanged; but IF OUT is then not matched to 50 Ω, and the bandwidth narrows).
With the IF load set to 20 kΩ for all (the power before the filter), at LO +7 dBm the 3SK291 gives +12.1 dB and the one-transistor mixer +23.8 dB. With this load too, the difference between the FET and the one-transistor mixer comes mainly from the one-transistor mixer's LO source being 0 Ω (the G<sub>c</sub> table).

## What was cross-checked

- **LTspice**: 6 points of conversion gain — the 3SK291 and the one-transistor mixer (LO +7 dBm, with and without R7) and the differential pair (LO 0 dBm, with and without R7) — were also analyzed in LTspice and agreed with ngspice **within 0.1 dB**
  (3SK291 +1.24 / +1.20 dB, without R7 +6.27 / +6.20 dB; one transistor +10.58 / +10.56 dB, without R7 +15.80 / +15.76 dB; differential pair +0.34 / +0.33 dB, without R7 +5.05 / +5.03 dB; ngspice first).
  The netlists and tables are in sim/ltspice/. This is a cross-check of the same stand-in models in two simulators, not a check that the models are right

## What has not been checked

- **Correspondence with hardware**: every model is a stand-in. In particular the gain of the 2SC1815 (around +9 dB) and its P1dB will change with the hFE, fT and base resistance of the real part
- **The depth of cancellation of the differential pair**: the left and right of the model are identical, so it is deeper than on the real part. Expect 20–30 dB on the real part (32 dB if the 220 Ω of the mirror is 4.5 % off, by analysis)
- **The cause of the gain drop of the one-transistor mixer at 0.53 MHz**: not verified
- **The fairness of the three-way comparison**: the standard LO levels differ (0 dBm for the 2SC1815, +7 dBm for the 3SK291). Figs. 1 and 4 put them on the same axes, so read the comparison at equal LO there
- **The stopband of the ceramic filter**: the model is an ideal LC ladder and too deep. The levels of LO and RF left at IF OUT are set by the real filter
- There is no tuned circuit in front, so images and cross-modulation from strong broadcast signals are not suppressed (as in 4-1)

## Sources

- The analysis values of 4-2 (3SK291) and the analyses of 3-1 and 3-2
- The models of the 2SC1815 and 2SA1015 are stand-ins made from rough figures (the datasheet text itself was not read directly)
- See also: [Mixer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ミキサ), [Frequency mixer (Wikipedia)](https://en.wikipedia.org/wiki/Frequency_mixer)
