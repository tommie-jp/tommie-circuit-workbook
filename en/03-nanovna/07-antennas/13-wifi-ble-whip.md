---
book: nanovna
chapter: 7
id: 7-13
title: 2.4 GHz Wi-Fi / BLE whip
tier: 200
source: 自作
board: —
device: V2
ja: 09b1d32812268c3c982c63e4060d446ab14519d6
---

# 7-13 2.4 GHz Wi-Fi / BLE whip

Measure the small SMA antennas for 2.4 GHz fitted to radio modules such as the ESP32.
They come in two forms: **a straight rod** (a quarter-wavelength wire inside, about 3 cm) and **a short spring (helical) antenna**
(the wire coiled to shrink it to 1–2 cm). Both are made to resonate near 2.44 GHz, but
**their bandwidths differ**. Check with the SWR whether the difference matters for Wi-Fi and BLE (Bluetooth Low Energy),
which use the 2.4 GHz band from end to end.

The method is the same as 7-12 (920 MHz), at 2.6 times the frequency.
The NanoVNA-H4 goes only up to 1.5 GHz and cannot reach it. Measure this exercise with the V2 (up to 3 GHz) or the LiteVNA64.

## Bands used

| System | Band | Edge frequencies |
| --- | --- | --- |
| Wi-Fi (2.4 GHz band) | 2400–2483.5 MHz (the centers of channels 1–13 in Japan are 2412–2472 MHz) | 2412 MHz, 2472 MHz |
| BLE | 2402–2480 MHz (40 channels, every 2 MHz) | 2402 MHz, 2480 MHz |

The BLE **advertising channels (for finding the other device)** are the three at 2402, 2426 and 2480 MHz, placed at both ends and
in the middle of the band. If the antenna leans to one side of the band, the channels at the far end reach less well.
So the markers of this exercise are placed at 2402, 2440 and 2480 MHz.

## Equations checked in this experiment

| Equation | Meaning |
| --- | --- |
| **l ≈ 71.5 / f[MHz] [m]** | rough guide to the length of a quarter-wavelength whip (same as 7-3). 2.9 cm at 2440 MHz |
| **Q = ω<sub>0</sub>L (ω is omega) / R** | Q of a series RLC. The higher the Q, the narrower the bandwidth |
| **fractional bandwidth = 83.5 / 2441.75 = 3.4 %** | the width of the 2.4 GHz band divided by its center frequency. If the width with SWR 2 or less is wider than this, the whole band is usable |

Making an antenna smaller reduces its radiation resistance and raises Q (narrows the bandwidth).
A spring antenna can be short in exchange for this narrow bandwidth.

## Schematic

The whip is represented by the equivalent circuit of its feed point (series R-L-C). No board is used; it screws directly onto CH0 of the V2.
The values of R1, L1 and C1 differ between the two antennas.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/13-wifi-ble-whip.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 2.4 GHz whip feed point (series RLC equivalent)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 l=$R_1$
  L1: inductor 6,2 8,2 l=$L_1$
  C1: capacitor 8,2 10,2 l=$C_1$
  G1: ground 2,3
  G2: ground 10,3
wires:
  - J1.1 -- 4,2
  - 10,2 -- 10,3
  - J1.2 -- 2,3
```

</details>

| Antenna | R1 | L1 | C1 | Resonance f<sub>0</sub> | Q |
| --- | --- | --- | --- | --- | --- |
| quarter-wavelength rod | 36 Ω | 14 nH | 0.304 pF | 2439.6 MHz | 6.0 |
| short spring antenna | 30 Ω | 47 nH | 0.0905 pF | 2440.3 MHz | 24 |

Both are **equivalent-circuit** values (rough guide). The rod's R = 36 Ω is, as in 7-3 and 7-12, the rough guide to the feed-point
resistance of a quarter-wavelength monopole. The spring's R and Q are values chosen as an example of a short antenna. Determine the real values by measuring.

## Sweep settings

The instrument is the VNA. The figures of this exercise are drawn with the NanoVNA V2 (a historical model), and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

This exercise has no wiring diagram — it measures the antenna itself screwed directly onto CH0, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 2.0 GHz–3.0 GHz (includes the slopes on both sides outside the band) |
| Points | 201 (every 5 MHz) |
| Calibration | SOLT (with this range and number of points, at the CH0 connector; if you insert an adapter, calibrate at its end) |
| Display | S11 SWR, Smith chart |

- **Orientation of the antenna**: Point the rod upward and keep it at least 30 cm from desks, hands and metal (7-11, 9-5).
  A quarter wavelength at 2.4 GHz is only 3 cm, so nearby objects have a much larger effect than at 430 MHz
- **Radio waves around you**: Wi-Fi routers, smartphones and microwave ovens use the 2.4 GHz band.
  The antenna picks them up and the S11 trace becomes jagged (9-12). Average, or stop nearby Wi-Fi while measuring

**Radio waves are emitted**: When you sweep with an antenna connected, the output of the VNA is radiated as it is.
The limit for a very-low-power radio station, which needs no license, is 35 µV/m at a distance of 3 m (322 MHz–10 GHz) (Article 6 of the Enforcement Regulations for the Radio Act).
**Sweep only while you measure, and do not keep sweeping with the antenna connected** (same as 7-12).

The **screen you should see** for the quarter-wavelength rod.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/13-wifi-ble-whip-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2G-3G 201
title: Fig. 2 Quarter-wave rod — SWR 1.45 or less over the band
dut:
  - series R 36
  - series L 14n
  - series C 0.304p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 2402M
  - 2440M
  - 2480M
notes:
  - band 2400M 2483.5M: 2.4 GHz band
```

</details>

The **screen you should see** for the short spring antenna (same settings as Fig. 2).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/13-wifi-ble-whip-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2G-3G 201
title: Fig. 3 Short spring — SWR 2.15 and 2.17 at the band edges
dut:
  - series R 30
  - series L 47n
  - series C 0.0905p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 2402M
  - 2440M
  - 2480M
notes:
  - band 2400M 2483.5M: 2.4 GHz band
```

</details>

- In Fig. 2 the dip is shallow and wide. Inside the band (2400–2483.5 MHz) the SWR is nearly flat, and the points on the Smith chart
  gather in a short arc left of the center
- In Fig. 3 the dip is narrow. The SWR exceeds 2 at both ends of the band, and the arc on the Smith chart is longer than in Fig. 2 (over the same frequency width
  the reactance moves 4 times faster)
- The SWR frame has the same scale in both figures. The depth of the dip (the SWR at resonance) is set by R1, and the width of the dip by Q

## Values to check

Calculated values (equivalent circuit; R, L and C are rough guides).

| Antenna | 2402 MHz | 2440 MHz | 2480 MHz | Width with SWR 2 or less |
| --- | --- | --- | --- | --- |
| quarter-wavelength rod | 36 − j6.7 Ω, SWR 1.44 | 36 + j0.1 Ω, SWR 1.39 | 36 + j7.0 Ω, SWR 1.44 | 2293–2595 MHz (302 MHz, 12 %) |
| short spring antenna | 30 − j22.8 Ω, SWR 2.15 | 30 − j0.2 Ω, SWR 1.67 | 30 + j23.2 Ω, SWR 2.17 | 2409–2472 MHz (63 MHz, 2.6 %) |

- **The rod has SWR 2 or less over 3.5 times the width of the band**. Even if the length is a little off (even if the resonance
  moves by 50 MHz from cutting too much or from the effect of a case), the whole band is usable
- **For the spring, the width with SWR 2 or less (2.6 %) is narrower than the band (3.4 %)**. The advertising channels at 2402 MHz and 2480 MHz
  fall outside SWR 2. The loss to reflection at SWR 2.15 is 13 % (0.6 dB),
  not enough to stop communication, but if the resonance shifts by 30 MHz, one end exceeds SWR 3 (rough guide).
  If you choose a spring antenna, choose **one whose measured dip is in the middle of the band**
- Whether an unmarked antenna is for 2.4 GHz, dual-band with 5 GHz, or for the 900 MHz band (7-12) shows from
  the position of the dip in this sweep. The 5 GHz dip cannot be seen with the V2 (up to 3 GHz; the Plus4 goes up to 4.4 GHz)

## Verification with LTspice

`sim/13-wifi-ble-whip.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source;
one port, so the end is shorted; the series resistance of the inductor is fixed at 1 µΩ). `.meas` reads |Γ (gamma)| = |2·V − 1| from the voltage at CH0,
which is converted to SWR = (1 + |Γ|)/(1 − |Γ|). This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 2402 MHz | SWR / \|X\| | 1.44 / 6.7 Ω | 1.438 / 6.67 Ω | Agrees |
| Fig. 2 | 2440 MHz | SWR | 1.39 | 1.389 | Agrees |
| Fig. 2 | 2480 MHz | SWR / \|X\| | 1.44 / 7.0 Ω | 1.444 / 7.05 Ω | Agrees |
| Fig. 3 | 2402 MHz | SWR / \|X\| | 2.15 / 22.8 Ω | 2.148 / 22.8 Ω | Agrees |
| Fig. 3 | 2440 MHz | SWR | 1.67 | 1.667 | Agrees |
| Fig. 3 | 2480 MHz | SWR / R / \|X\| | 2.17 / 30 Ω / 23.2 Ω | 2.165 / 30.0 Ω / 23.2 Ω | Agrees |

</details>

LTspice's `.meas` dropped the sign of the imaginary part (it returns only the magnitude), so X was compared by magnitude.
The sign (capacitive at 2402 MHz, inductive at 2480 MHz) follows from the series RLC equation. The width with SWR 2 or less was obtained by arithmetic (the SWR computed
in Python every 1 kHz).

## Sources

Original work. The 40 BLE channels and the advertising channels (2402, 2426, 2480 MHz) follow
[Bluetooth Low Energy (Wikipedia)](https://en.wikipedia.org/wiki/Bluetooth_Low_Energy),
and the Wi-Fi channels of the 2.4 GHz band follow [List of WLAN channels (Wikipedia)](https://en.wikipedia.org/wiki/List_of_WLAN_channels).
The field-strength limit for a very-low-power radio station follows [Article 6, Paragraph 1, Item 1 of the Enforcement Regulations for the Radio Act](https://laws.e-gov.go.jp/law/325M50080000014).
The rough guide to the R at the feed point (about 36 Ω) is the same as 7-3.

See also: [Rubber ducky antenna (Wikipedia)](https://en.wikipedia.org/wiki/Rubber_ducky_antenna)
