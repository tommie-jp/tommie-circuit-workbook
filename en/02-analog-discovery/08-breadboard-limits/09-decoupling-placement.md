---
book: analog-discovery
chapter: 8
id: 8-9
title: Where to put the decoupling capacitor (near / far)
tier: 200
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: BB
ja: 996b7d8f0fa91bc4745a44fdf99da6e0dd5d1f8c
---

# 8-9 Where to put the decoupling capacitor (near / far)

A decoupling capacitor (bypass capacitor) is supposed to go "right next to the power pin of the IC".
Even with the same 100 nF, when it sits away from the IC, the inductance of the rails and jumpers in between
(8-3, 8-6) comes in series with the capacitor, and it stops working at high frequencies.
This exercise compares the **impedance of the power supply** seen from the column where the IC power pin goes (the VCC point),
with the capacitor placed near and placed far.

A change in the current the IC draws is the same as pushing current into and out of this point. So instead of an IC,
a small AC current goes in from W1 through 100 Ω (ohm), and CH2 reads the voltage that appears at the VCC point.
The smaller the voltage, the lower the impedance of the power supply (the better the capacitor works).
While measuring, turn the Supplies off and pull out the V+ wire (so as not to mix in the output impedance of the supply).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/circuit/09-decoupling-placement.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Current into VCC, voltage with near C2 vs far C1
parts:
  W1: sine 2,3 2,6 l=$\mathrm{W1}$
  M1: voltmeter 4,3 4,6 l=$\mathrm{CH1}$
  Rinj: resistor 5,3 8,3 100 l=$\mathrm{R_{inj}}$
  C2: capacitor 9,3 9,6 100n
  M2: voltmeter 12,3 12,6 l=$\mathrm{CH2}$
  Lpath: inductor 13,3 16,3 100n l=$\mathrm{L_{path}}$
  C1: capacitor 16,3 16,6 100n
  G1: ground 9,6
wires:
  - 2,3 -- 4,3
  - 4,3 -- 5,3
  - 8,3 -- 9,3
  - 9,3 -- 12,3
  - 12,3 -- 13,3
  - 2,6 -- 4,6
  - 4,6 -- 9,6
  - 9,6 -- 12,6
  - 12,6 -- 16,6
style:
  pitch: 1.2
```

</details>

- W1 is the AD3 Wavegen, and CH1 and CH2 are the two Scope inputs (CH1 is 1+/1−, CH2 is 2+/2−)
- The node above C2 is the VCC point of the IC (the column of the power pin), and the node below is the GND point of the IC. CH2 sits across these two points
- C2 is the **near** position (plugged straight into the VCC and GND columns), and C1 is the **far** position (the end of the rails at the power entry).
  **Plug in only one of them at a time when measuring**
- L<sub>path</sub> is not a part. It is the equivalent inductance of the rails (+ and − out and back) and jumpers from C1 to the VCC point,
  estimated at about 100 nH with the empirical formula of 8-3 (an assumption; see "Values to check" below)
- The inductance of the capacitor's own pins and contacts (ESL), about 5 nH, and its resistance (ESR), 50 mΩ, are not drawn but are included in the calculation (assumptions)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/breadboard/09-decoupling-placement.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Near C2 (cols 20, 22) or far C1 (cols 2, 4)
board: half
parts:
  C1: capacitor/ceramic c2 c4 100n
  Rinj: resistor c15 c20 100
  C2: capacitor/ceramic e20 e22 100n
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (V+ unplugged)
    pins: [1-, W1, 1+, 2+, 2-, GND]
wires:
  - a2 -- +t2 red
  - a4 -- -t4 black
  - a20 -- +t20 red
  - a22 -- -t22 black
  - AD.1- -- -t10 black
  - AD.W1 -- a15 yellow [h-10]
  - AD.1+ -- b15 orange [h10]
  - AD.2+ -- b20 white
  - AD.2- -- b22 gray [h-10]
  - AD.GND -- c22 black [h10]
```

</details>

- Column 20 is the VCC point and column 22 the GND point. In a real circuit the IC's power pin (PIN 14 on a 74HC04) and its GND pin (PIN 7) would go here.
  In this exercise no IC is plugged in
- Columns 2 and 4 are the power entry (the left end of the rails). With C1 plugged in here, the path from C1 to the VCC point runs through 18 holes of the positive rail, 18 holes of the GND rail
  and the 4 jumpers down to the rails
- AD.GND and 2− both go into column 22 (the GND point). The W1 current returns to the AD from this point, so
  CH2 shows only the voltage between the VCC point and the GND point (without mixing in the rail potential difference seen in 8-6)

## Instrument settings

The instrument is the Analog Discovery 3 Network (Wavegen and Scope together). It reads the ratio to CH1, so errors in the W1 amplitude cancel out.

| Instrument | Setting |
| --- | --- |
| Supplies | **Off** (pull out the V+ wire) |
| Network | Sweep 100 kHz–10 MHz, 101 points, W1 amplitude 1 V, Reference = CH1, CH2 Range 50 mV/div (to read small voltages) |
| Scope | Look at the single point of 5 MHz with CH1 = W1 and CH2 = the VCC point |
| Procedure | Plug in only C2 and sweep → remove C2, plug in C1 and sweep again |

10 MHz is above the bandwidth of the AD3 2×15 header used directly (9 MHz @ −3 dB), so fit the **BNC adapter**
(as in 8-5 and 8-7). The ratio of CH1 and CH2 is read, so as long as the two channels have the same bandwidth the effect is small (rough guide).
The W1 current is at most 1 V / 100 Ω = 10 mA (smaller than that even when the capacitor impedance is large at low frequencies).

From the ratio read, H = V<sub>CH2</sub> / V<sub>CH1</sub>, the impedance of the VCC point is |Z| ≈ 100 Ω × |H / (1 − H)|.
While H is small, |Z| ≈ 100 Ω × |H|, so −40 dB corresponds to 1 Ω and −60 dB to 0.1 Ω.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/scope/09-decoupling-placement.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Far C1 at 5 MHz, 29.8 mV at VCC, 87° ahead of CH1
time: 50ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 5MHz 1V, range: 500mV/div}
ch2: {wave: sine 5MHz 29.8mV phase 87.3deg, range: 10mV/div}
measure: [vpp, freq, phase]
```

</details>

CH2 swings only about 1/30 of CH1, so the two have different V/div. With the near C2, the same 5 MHz gives only 1.69 mV (1/18 of Fig. 3).

## Parts

| Part | Value / type | Note |
| --- | --- | --- |
| C1, C2 | 100 nF (104), 50 V, X7R, leaded multilayer ceramic capacitor | Two of the same part. Plug in only one of them when measuring |
| R<sub>inj</sub> | 100 Ω, 1/4 W | Sets the current. The current is at most 10 mA and the power at most 5 mW |
| Jumpers | 4 (wires down to the rails) | About 1 cm long |
| Power supply | Not used (Supplies off) | Keeps the supply output out of the impedance measurement |

## Values to check

Calculated values. The capacitor is modeled as 100 nF in series with ESR 50 mΩ and ESL 5 nH (pins and contacts, assumption).
L<sub>path</sub> for the far position comes from the formula of 8-3, L (nH) = 0.2 × l × (ln(2l / 0.64) − 0.75) (l in mm):
18 holes of rail (45.7 mm) are 38.5 nH, 77 nH for the two rails + and −, and the 4 jumpers of 1 cm down to the rails are 21.5 nH, about 100 nH in all
(**assumption**: a rough upper bound that ignores the cancellation of the outgoing and return paths running side by side).

| Frequency | \|Z\| near C2 | H near C2 | \|Z\| far C1 | H far C1 |
| --- | --- | --- | --- | --- |
| 100 kHz | 15.9 Ω | −16.1 dB | 15.9 Ω | −16.1 dB |
| 1 MHz | 1.56 Ω | −36.1 dB | 0.93 Ω | −40.6 dB |
| 5 MHz | 0.169 Ω | −55.5 dB | 2.98 Ω | −30.5 dB |
| 10 MHz | 0.163 Ω | −55.8 dB | **6.44 Ω** | **−23.8 dB** |

- The self-resonance (the frequency where the series L and C cancel) is 1/(2π (pi) √(5 nH × 100 nF)) = 7.12 MHz for the near C2,
  and 1/(2π√(105 nH × 100 nF)) = 1.55 MHz for the far C1. **Far away, the self-resonance drops to 1/4.6 of the frequency**.
  At self-resonance, \|Z\| is only the ESR of 50 mΩ (the dips in Fig. 4)
- Above self-resonance the capacitor **behaves as a coil** (which is why CH2 in Fig. 3 leads by nearly 90°).
  At 10 MHz, the 6.44 Ω of the far C1 is about 40 times the 0.163 Ω of the near C2
- At 1 MHz alone, the far C1 is lower (0.93 Ω). Near self-resonance L cancels C. So it is not that
  "far is always worse": **the range of frequencies where it works becomes narrower**

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/graph/09-decoupling-placement.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Far C1 bottoms at 1.55 MHz, 40× near C2 at 10 MHz
x: Frequency Hz log 100k..10M
y: Impedance Ω log 0.01..100
lines:
  Near C2 Ω: sqrt(0.05^2+(2*pi*x*5n-1/(2*pi*x*100n))^2)
  Far C1 Ω: sqrt(0.05^2+(2*pi*x*105n-1/(2*pi*x*100n))^2)
notes:
  - mark 1.55M
  - mark 7.12M
  - mark 10M
```

</details>

When a real IC switches its current, this difference becomes ripple on the power supply. If a 74HC output
switches 20 mA in 5 ns (rough guide), the current slope is 4 × 10⁶ A/s, and
VCC dips for an instant by 105 nH × 4 × 10⁶ A/s ≈ 0.42 V with the far C1 and by only 5 nH × 4 × 10⁶ A/s = 20 mV with the near C2 (arithmetic).
For a 74HC at 5 V, a 0.42 V dip is large enough to shake the input threshold of the neighboring gate.

**Plug the bypass capacitor straight into the columns of the IC power pin and GND pin.** When one is not enough,
split parts that work at different frequencies by position: 100 nF close by, and a 10 µF (microfarad) electrolytic at the power entry
(the 5–10 MHz band is handled by the near 100 nF, low frequencies by the large capacitance at the entry).

## Verification with LTspice

`sim/09-decoupling-placement.cir` runs an AC analysis of W1 → R<sub>inj</sub> 100 Ω → the VCC point, with either the near C2 (100 nF, ESR 50 mΩ, ESL 5 nH) or
the far C1 (the same part + L<sub>path</sub> 100 nH) connected (the parasitics are the assumptions in the text).

<details><summary>Results table</summary>

| Condition | Value in the text (H) | LTspice | Result |
| --- | --- | --- | --- |
| Near, 100 kHz / 1 MHz | 0.157 / 0.0156 | 0.1571 / 0.01560 | Match |
| Near, 5 MHz / 10 MHz | 0.00169 / 0.00163 | 0.001693 / 0.001634 | Match |
| Far, 1 MHz | 0.00933 | 0.009328 | Match |
| Far, 5 MHz | 0.0298, +87.3° | 0.02978, +87.27° | Match |
| Far, 10 MHz | 0.0642 | 0.06422 | Match |

</details>

The dips of 0.42 V and 20 mV are L × di/dt arithmetic and were not solved in LTspice.

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer).
The empirical formula for the inductance of jumpers and rails is the same as in 8-3.
