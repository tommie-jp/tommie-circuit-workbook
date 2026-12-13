---
book: nanovna
chapter: 4
id: 4-27
title: Temperature moves the f of a crystal
tier: 200
source: 自作
board: PF
device: H4
ja: 8000ad95c67d8e4b171b2b656c293cea3d18e456
---

# 4-27 Temperature moves the f of a crystal

The resonant frequency of a crystal moves slightly with temperature. For an ordinary crystal (AT cut) the movement is a **cubic** in temperature,
centered around 25 °C, with one peak on the low side and one dip on the high side. The amount is on the order of ppm (parts per million), and
for a 10 MHz crystal 1 ppm is 10 Hz. Warm the crystal in the series fixture of 4-6 with a resistor, and read on the VNA **how many Hz the series resonance fs drops**.
You could also warm the whole fixture, or record sweeps while changing the temperature, but this exercise
uses the simple form of warming only the crystal with one resistor.

The model used in this exercise is as follows (rough guides).

| Quantity | Value | Basis |
| --- | --- | --- |
| Equivalent circuit (25 °C) | Lm 21.1 mH, Cm 12 fF, Rm 25 Ω, Co 4 pF | the same as 4-6. fs = 10.002033 MHz |
| Temperature characteristic | Δf (Δ, delta) / f = −0.25 ppm/°C × (T − 25) + 1.0 × 10⁻⁴ ppm/°C³ × (T − 25)³ | the AT-cut shape (the cubic coefficient is a typical AT-cut value. The linear coefficient is set by the cutting angle, so it is an assumption) |
| fs at 55 °C | 10.002033 MHz × (1 − 4.80 ppm) = 10.001985 MHz | 48 Hz lower. In the model this is expressed by setting Lm to 21.100203 mH |

This exercise looks at S parameters, so it has no AD3 figure and no oscilloscope figure (the figures are VNA screens).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/27-crystal-temperature.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Crystal in the fixture, heater beside it (not wired)
parts:
  J1: sma 2,2 mirror CH0
  X1: crystal 4,2 6,2 10M
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
  V1: vsource 4,4 4,6 5
  R1: resistor 6,4 6,6 22
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
  - 4,4 -- 6,4
  - 4,6 -- 6,6
notes:
  - text 7.1,5 left: heater (against X1)
```

</details>

- X1 is in the same series fixture as 4-6. R1 is **not connected electrically** to X1, only thermally
- Apply 5 V from USB to R1 and heat with 5² / 22 = 1.14 W (57% of the rating of a 2 W resistor)

## Wiring diagram

Add the heater R1 to the perfboard of 4-6.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/27-crystal-temperature.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 A 22 Ω 2 W heater against the crystal in the fixture
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  X1: crystal/hc49 f10 i10 10M
  R1: resistor/half f12 k12 22
  V1:
    type: device
    at: f22
    label: USB 5V
    pins: + -
wires:
  - a10 -- f10
  - i10 -- x10
  - 09 -- y9 black
  - V1.+ -- f12 red
  - V1.- -- g15 black
  - g15 -- k15 black
  - k15 -- k12 black
```

</details>

- **Lay the body of R1 on the can of X1 and wrap them with heat-resistant tape so they touch**. The figure draws R1 on row 12, but
  bend its pins to rest the body on the can
- Read the temperature with the tip of the multimeter's K-type thermocouple taped to the can of X1
- **The body of R1 can exceed 100 °C**. Do not touch it while powered or just after

## Parts

| Part | Value | Reason, caution |
| --- | --- | --- |
| X1 | 10 MHz crystal (HC-49) | the same as 4-6. Check the operating temperature range in the datasheet and do not heat beyond its upper limit |
| R1 | 22 Ω 2 W (metal oxide film) | a 1.14 W heater at 5 V |
| Power supply | 5 V (USB) | used only for the heater. Not connected to the VNA side |
| Thermometer | the multimeter's K-type thermocouple | reads the surface temperature of the can |

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures it with the same procedure.

| Item | Value |
| --- | --- |
| Range | 10.0015 MHz–10.0025 MHz (1 kHz wide) |
| Points | 201 (every 5 Hz) |
| Calibration | SOLT. Open / Short / Load / Thru at the cable ends (the fixture's SMA connectors) |
| Display | Log Mag (1 dB/div) and phase (20°/div) of S21 |
| Procedure | sweep at 25 °C → power R1 and unplug the USB when the can reaches 55 °C → sweep as it cools, when it passes 55 and 40 °C |

**Read fs as the frequency where the phase is 0°.** The S21 peak is wide, about 940 Hz at 3 dB (4-6), and a 48 Hz shift
can hardly be seen in the shape of the peak. Near fs the phase moves about 0.12° per Hz, so the shift shows up directly as an angle.
Of the two markers, marker 1 is 10.001985 MHz (fs at 55 °C) and marker 2 is 10.002033 MHz (fs at 25 °C).
In the readout table both are rounded and show as the same 10.002 MHz.

**25 °C** — the screen you should see.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/27-crystal-temperature-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10.0015M-10.0025M 201
title: Fig. 3 25 °C — phase 0° at fs = 10.002033 MHz
dut:
  - series C 12f esl 21.1m esr 25 cp 4p
traces:
  - S21 logmag 1dB
  - S21 phase 20deg
markers:
  - 10.001985M
  - 10.002033M
```

</details>

**55 °C** — the same sweep and markers. The model with only Lm changed to 21.100203 mH.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/27-crystal-temperature-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10.0015M-10.0025M 201
title: Fig. 4 55 °C — fs drops 48 Hz to 10.001985 MHz
dut:
  - series C 12f esl 21.100202561m esr 25 cp 4p
traces:
  - S21 logmag 1dB
  - S21 phase 20deg
markers:
  - 10.001985M
  - 10.002033M
```

</details>

**Frequency versus temperature** (the model equation).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/graph/27-crystal-temperature.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 AT-cut f vs temperature (model) — 55 °C is −4.8 ppm
x: Temperature °C -10..70
y: Frequency offset ppm
lines:
  Model ppm: -0.25*(x-25) + 0.0001*(x-25)^3
notes:
  - mark 0
  - mark 25
  - mark 55
```

</details>

## Values to check

Calculated values.

| Temperature | Δf / f | fs | Phase of S21 at 10.002033 MHz |
| --- | --- | --- | --- |
| 0 °C | +4.69 ppm | 10.002080 MHz | (not swept) |
| 25 °C | 0 | 10.002033 MHz | +0.07° |
| 40 °C | −3.41 ppm | 10.001999 MHz | (table only) |
| 55 °C | −4.80 ppm | 10.001985 MHz | −5.76° |

| Figure | Marker 1 (10.001985 MHz) | Marker 2 (10.002033 MHz) |
| --- | --- | --- |
| Fig. 3 (25 °C) | −1.97 dB / +5.87° | −1.94 dB / +0.07° (fs) |
| Fig. 4 (55 °C) | −1.94 dB / +0.06° (fs) | −1.99 dB / −5.76° |

What it shows:

- **At 55 °C, fs drops by 48 Hz** (−4.8 ppm). In a 10 MHz crystal oscillator circuit, the frequency moves this much as it warms up.
  For a clock that is 0.41 s slow per day (4.8 × 10⁻⁶ × 86,400 s)
- The curve falls above 25 °C, turns at the dip around 54 °C, and rises again (Fig. 5). **The temperatures of the dip and the peak move with the angle at which
  the crystal is cut**. If you want a crystal that does not move with temperature, choose a part whose dip or peak falls in the middle of the temperatures you use it at
  (a TCXO cancels the rest with a circuit, and an OCXO keeps the crystal warm at the dip temperature)
- The VNA's own reference frequency also moves with temperature. Do not warm the VNA while measuring (keep it away from the heater). What you read is
  **the difference between two measurements on the same VNA**, so the absolute accuracy of the VNA (on the order of ppm) has little effect on the difference
- Sweeping as it cools is simpler than holding the temperature steady at each point. There is a difference between the temperature of the can and of the crystal blank inside, so
  the slower it cools, the better the readings agree. For the cold side (0 °C) you can put the fixture in a refrigerator, but watch out for condensation

## Verification with LTspice

`sim/27-crystal-temperature.cir` runs the `dut:` models of Fig. 3 and Fig. 4 through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination,
S21 = 2·V(out) / Vs). The curve of Fig. 5 was checked by arithmetic on the equation (LTspice has no temperature model here). This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 10.001985 MHz | S21 / phase | −1.97 dB / 5.87° | −1.97 dB / 5.87° | Agrees |
| Fig. 3 | 10.002033 MHz | S21 / phase | −1.94 dB / 0.07° | −1.94 dB / 0.07° | Agrees |
| Fig. 4 | 10.001985 MHz | S21 / phase | −1.94 dB / 0.06° | −1.94 dB / 0.06° | Agrees |
| Fig. 4 | 10.002033 MHz | S21 / phase | −1.99 dB / −5.76° | −1.99 dB / 5.76° | Agrees (magnitude) |
| Fig. 5 | 55 °C | Δf / f | −4.80 ppm | (arithmetic) −0.25 × 30 + 10⁻⁴ × 30³ = −4.80 ppm | Agrees |
| Fig. 5 | 0 °C | Δf / f | +4.69 ppm | (arithmetic) −0.25 × (−25) + 10⁻⁴ × (−25)³ = +4.69 ppm | Agrees |

</details>

All 6 points agree. The phase returned by the LTspice .meas was unsigned, so the phase of Fig. 4 at 10.002033 MHz was compared by magnitude
(the sign is −, because above fs the series branch becomes an inductor, as in the figure reading).

## Sources

Original work.

See also: [Crystal oscillator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/水晶振動子), [Crystal oscillator, temperature effects (Wikipedia)](https://en.wikipedia.org/wiki/Crystal_oscillator)
