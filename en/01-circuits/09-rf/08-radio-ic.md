---
book: circuits
chapter: 9
id: 9-8
title: Radio IC (LMF501T / TA7642)
tier: 100
source: 自作
board: BB
ja: 504c34443ed26d8081f4ec0ef16b632b9022da8a
---

# 9-8 Radio IC (LMF501T / TA7642)

The TA7642 (Toshiba, the same family as the ZN414/MK484) and the
LMF501T (Mitsumi Denki) are the standard "one-chip AM radios" that put RF amplification, detection and AGC (automatic gain control) into one 3-pin IC.
Both are out of production, but compatible parts (such as the UTC 7642) can be had
by mail order and from parts shops for radio building.
The amplification and detection built from a transistor and parts in 9-3 are replaced by one IC.

> [!NOTE]
> The pin order and ratings were checked in the datasheet of the compatible [UTC 7642](https://www.kyohritsu.com/eclib/PDF/7/7642.pdf) (TO-92).
> The original Toshiba TA7642 datasheet could not be obtained. Some types of the LMF501T and the ZN414 family have a different order, so
> always check the pins in the datasheet of the unit you obtained.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/08-radio-ic.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 TA7642 application circuit (1.5 V supply)
parts:
  ANT: antenna 1,4
  VC1: capacitor-var 2,4 2,6 l=$\mathrm{VC}_1$
  GVC: ground 2,6
  L1: inductor 4,4 4,6 250u
  Cb: capacitor 4,6 4,8 0.01u
  GCb: ground 4,8
  IC1:
    type: ic3
    model: TA7642
    at: 9,3
    label: TA7642
    pins: [GND, IN, OUT]
  GIC1: ground 7,3
  Rfb: resistor 6,6 8,6 100k
  Rload: resistor 12,3 12,1 1k
  VCC: vcc 12,1 1.5V
  Csup: capacitor 13,1 15,1 10u
  GCsup: ground 15,1
  Cdet: capacitor 13.5,3 13.5,5 0.1u
  GCdet: ground 13.5,5
  Cout: capacitor 15,3 16,3 0.1u
  EAR: earphone 18,3 18,5 l=$\mathrm{EAR}$
  GEAR: ground 18,5
wires:
  - 1,4 -- 8,4
  - 8,4 -| IC1.2
  - IC1.1 -- 7,3
  - 4,6 -- 6,6
  - 8,6 -- 11,6
  - 11,6 -- 11,3
  - IC1.3 -- 11,3
  - 11,3 -- 15,3
  - 12,1 -- 13,1
  - 16,3 -- 18,3
notes:
  - text 8,2.7 small blue center: "PIN 1"
  - text 8.8,3.7 small blue right: "PIN 2"
  - text 10,2.7 small blue center: "PIN 3"
  - text 11.3,6.6 small blue left: "PIN 3 (OUT) is output and supply input"
```

</details>

The constants around the IC follow the application circuit (APPLICATION CIRCUIT) and the test circuit (TEST CIRCUIT) of the datasheet.

- **PIN 1 = GND, PIN 2 = input, PIN 3 = output, which is also the supply input** (the TO-92 pin assignment G, I, O in the datasheet)
- **Tuned circuit**: L1 (250 µH) and VC1 (20–260 pF) are the same as 9-2. Connect the top end straight to PIN 2.
  The input resistance is high, 3 MΩ (typ), so it hardly disturbs the tuned circuit
- **Rfb (100 kΩ) and Cb (0.01 µF)**: the DC bias of PIN 2 is given from PIN 3 through Rfb and L1.
  So the bottom end of L1 is not connected straight to GND; Cb drops only the high frequency to GND. **If L1 is connected straight to GND, PIN 2 goes to 0 V and the IC does not work**
- **The power supply is 1.5 V**: the supply voltage VCC is 1.2–1.6 V (typ 1.3 V), and the absolute maximum rating is 6 V. 5 V is beyond the operating range, so
  in this exercise V+ of Supplies is set to 1.5 V (one AA battery also works)
- **Rload (1 kΩ)**: RAGC in the datasheet. It sits between the power supply and PIN 3, and the detected audio appears on PIN 3 as the voltage drop across this resistor.
  The quiescent current is 0.14–0.30 mA (typ 0.20 mA), so the DC on PIN 3 is 1.5 V − 0.20 mA × 1 kΩ ≈ 1.3 V
- **Cdet (0.1 µF, the value of the test circuit)** drops the high frequency left on PIN 3 to GND. **Cout (0.1 µF)** blocks DC and passes it to EAR.
  To drive a speaker, add a low-frequency amplifier such as the LM386 (12-6) after this
- **EAR** is the same crystal earphone as 9-2 (capacitance about 15 nF, 1/(2π (π is pi) × 1 kHz × 15 nF) ≈ 10.6 kΩ at 1 kHz).
  A dynamic type of 8 Ω or 32 Ω does not sound with the small output of this IC
- The capacitance seen from PIN 3 is Cdet plus the series of Cout and EAR (about 13 nF), about 113 nF in total. The high-frequency cutoff with Rload is
  1/(2π × 1 kΩ × 113 nF) ≈ 1.4 kHz (a rough guide that does not count the output resistance of the IC). Voices can be made out, but the sound is muffled
- Csup (10 µF) is the supply bypass. Without it, a "boo" oscillation (motorboating) is likely
- The AGC range is typ 30 dB. On strong stations the gain drops automatically

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/08-radio-ic.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building it on the breadboard
board: half
parts:
  VC1:
    type: device
    at: top
    label: Polyvaricon 260pF
    pins: [E, A]
  ANT:
    type: device
    at: top
    label: Antenna
    pins: ["1"]
  EAR:
    type: device
    at: bottom
    label: Crystal earphone
    pins: [B, A]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [1+, W1, 2+, 2-, 1-, GND, V+]
  L1a: inductor/axial b9 b5 220u
  L1b: inductor/axial e5 g5 33u cap=left
  IC1: ic3 h10 h11 h12 TA7642 cap=left:0,-1
  Rfb: resistor j5 j12 100k cap=above
  Cb: capacitor/ceramic i5 i3 0.01u cap=above
  Ct: capacitor/ceramic d11 d14 0.01u
  RS: resistor c14 c19 1k cap=above
  Rload: resistor g12 g16 1k cap=right
  Cdet: capacitor/ceramic i12 i14 0.1u cap=right
  Cout: capacitor/ceramic f12 f15 0.1u cap=above
  Csup: capacitor/electrolytic b23 b27 10u v=16V
wires:
  - VC1.E -- -t7 black
  - VC1.A -- a9 yellow
  - ANT.1 -- a11 yellow
  - c9 -- c11 yellow
  - e11 -- f11 yellow
  - a10 -- -t10 black
  - e10 -- f10 black
  - j3 -- -b3 black
  - j14 -- -b14 black
  - j16 -- +b16 red
  - h15 -- h17 green
  - EAR.A -- j15 green
  - EAR.B -- -b13 black
  - e19 -- f19 orange
  - AD.W1 -- j19 orange
  - i19 -- i20 orange
  - AD.2+ -- j20 blue
  - AD.1+ -- j17 blue
  - AD.2- -- -b21 black
  - AD.1- -- -b22 black
  - AD.GND -- -b23 black
  - AD.V+ -- +b24 red
  - +t23 -- a23 red
  - a27 -- -t27 black
  - -t29 -- -b29 black
  - +t30 -- +b30 red
```

</details>

- Red rail = +1.5 V, blue rail = GND. The upper and lower + rails are joined by a wire in column 30, and the − rails by a wire in column 29
- IC1 is in columns 10, 11 and 12 (PIN 1, 2, 3) of row h in the lower block. With the flat printed face toward you (down), it is PIN 1, 2, 3 from the left (the outline drawing of the datasheet).
  PIN 1 (column 10) is brought out to the upper column 10 by a black wire across the gap, and goes from `a10` to the upper − rail
- The upper columns 9 and 11 are the top end of the tuned circuit. Put A of VC1 in `a9` and the antenna in `a11`, and join them with the short yellow wire in row c.
  Column 11 enters PIN 2 by a yellow wire across the gap
- L1 is L1a (220 µH) and L1b (33 µH) in series. L1a runs from column 9 to column 5 in row b. L1b is inserted vertically across the gap in column 5 (`e5` and `g5`).
  The lower column 5 is the bottom end of L1, where Cb (`i5`–`i3`; column 3 goes to the − rail) and Rfb (`j5`–`j12`) are inserted
- The lower column 12 is PIN 3. Besides Rfb, insert Cout (row f, to column 15), Rload (row g, from column 16 to the + rail) and Cdet (row i, from column 14 to the − rail).
  This fills the 5 holes of column 12
- The lower column 15 is the exit of Cout; put A of EAR in `j15`. The green wire in row h branches it to column 17, and 1+ of the AD3 goes to `j17`
- For the test, the AM signal of W1 (Wavegen) enters the tuned circuit (upper column 11) through RS (1 kΩ) and Ct (0.01 µF), and the ANT wire is removed.
  Without Ct, W1, whose output resistance is almost 0 Ω, pulls the bias of PIN 2 to 0 V. W1 goes in `j19`, 2+ in `j20`, branched by the wire in row i,
  1−, 2− and GND in the lower − rail, and V+ in the lower + rail
- The current is under 1 mA, and the frequency is around 1 MHz. Both are within the range of the breadboard

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| IC1 | Radio IC | TA7642 (UTC 7642) |
| L1 (L1a and L1b in Fig. 2) | 2 inductors (axial) | 250 µH (L1a 220 µH and L1b 33 µH in series. 9-2) |
| VC1 | Polyvaricon | 20–260 pF |
| Rfb | Resistor | 100 kΩ |
| Rload | Resistor | 1 kΩ |
| Cb | Ceramic capacitor | 0.01 µF |
| Cdet, Cout | 2 ceramic capacitors | 0.1 µF |
| Csup | Electrolytic capacitor | 10 µF (16 V or more) |
| EAR | Crystal earphone | Capacitance about 15 nF |
| RS, Ct | Resistor, ceramic capacitor (for the test) | 1 kΩ, 0.01 µF |
| — | Power supply | 1.5 V — the supply voltage of the TA7642 is 1.2–1.6 V (set V+ of the Analog Discovery 3 to 1.5 V. One AA battery also works) |
| — | Test signal source, oscilloscope | Analog Discovery 3 (W1, Scope 1 and 2) |

## Instrument settings

The instrument is the Analog Discovery 3 (AD3). The 1 MHz carrier is within the range of Scope (10 MHz or less), and what we want to see is the waveform of the audio after detection, so the oscilloscope is chosen.
Turn VC1 to about 100 pF beforehand (f<sub>0</sub> = 1 / (2π√(250 µH × 100 pF)) ≈ 1.007 MHz. Cb in series adds about 0.5 %, which tuning absorbs).

| Item | Value |
| --- | --- |
| Supplies V+ | **+1.5 V** (not 5 V. Set the voltage first, then turn the output ON) |
| Wavegen W1 | Carrier Sine 1 MHz, amplitude 10 mV<sub>p</sub>, Modulation: AM, modulating wave Sine 1 kHz, modulation depth 50 % |
| Scope CH1 (1+ = exit of Cout) | Coupling DC, 5 mV/div, Offset +10 mV (0 V two divisions above the center of the screen) |
| Scope CH2 (2+ = output side of W1) | Coupling DC, 10 mV/div, Offset −15 mV (0 V 1.5 divisions below the center) |
| Scope time base and trigger | 200 µs/div, rising edge of CH1 |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/08-radio-ic.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 AM test signal CH2, detector output CH1
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: = 0.01V * sin(2 * pi * 1kHz * t), range: 5mV/div, position: 2div}
ch2: {wave: = 0.01V * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 1MHz * t), range: 10mV/div, position: -1.5div}
measure: [vpp, freq]
cursors: [250us, 750us]
```

</details>

- Fig. 3 is a rough-guide screen, not a measurement. CH2 is the AM signal set on W1 (the 1 MHz looks like a filled band, and the thickness of the band swells and shrinks at 1 kHz).
  CH1 is the 1 kHz after detection through Cout, and its amplitude of 10 mV (20 mVpp) is **an assumed value**.
  The detector output in the datasheet ranges widely, 5–30 mV (typ 15 mV) with a 10 mV input and 30 % modulation depth. Read it again with the value of the real part
- The points to look at are that CH1 moves at the same 1 kHz as the swelling and shrinking of the band of CH2, and that the 1 kHz on CH1 disappears when W1 is stopped.
  Check the direction of CH1 (whether it rises or falls where the band is thick) on the real part

### Verification with LTspice (the range left out of scope)

There is no LTspice deck for this exercise. The datasheet has no SPICE model, and the voltage of PIN 3, the size of the detector output (the 10 mV of Fig. 3 is an assumption) and how the AGC acts
are set inside the IC, so they are out of scope. The numbers set by equations were checked by hand calculation: the DC on PIN 3 is 1.5 V − 0.20 mA × 1 kΩ = 1.30 V
(1.36–1.20 V for a quiescent current of 0.14–0.30 mA), f<sub>0</sub> is 1 / (2π√(250 µH × 100 pF)) = 1.007 MHz
(1.012 MHz when VC1 is taken to look like 99 pF in series with Cb), and the high-frequency cutoff is 1/(2π × 1 kΩ × 113 nF) = 1.41 kHz.
The tuned circuit (L1, VC1) uses the same elements as `sim/02-crystal-radio.cir` of 9-2.

### Looking at the tuned circuit alone with the VNA

The procedure and the screen for removing only L1 and VC1 from the circuit and looking at them with the LiteVNA64 are in
[side note: 9-2 the tuned circuit on the VNA (in Japanese)](../../../01-circuits/09-rf/02-crystal-radio-vna/README.md).

## Values to check

Calculated values. The power supply is 1.5 V.

| Measure | Expected value |
| --- | --- |
| DC voltage on PIN 3 (multimeter, referenced to GND) | About 1.3 V (1.2–1.36 V, the spread of the quiescent current of 0.14–0.30 mA) |
| Current through Rload (measure the voltage across Rload with a multimeter and divide by 1 kΩ) | About 0.2 mA (about 0.2 V across it. Quiescent current 0.14–0.30 mA in the datasheet) |
| DC voltage on PIN 2 | Not 0 V (if it is 0 V, check the wiring of Rfb and Cb. The value is set inside the IC and is not in the datasheet) |
| Turn VC1 | The station received changes (the tuning acts as in 9-2 and 9-3) |
| Switch between weak and strong stations | The difference in volume is smaller than in 9-3 (no AGC) (the AGC range is typ 30 dB) |

## Sources

Original work. The circuit and values come from the pin assignment, absolute maximum ratings, electrical characteristics, test circuit and application circuit
in the UTC 7642 datasheet (Unisonic Technologies; a compatible part of the TA7642, not the Toshiba original)
([QW-R110-015.C](https://www.kyohritsu.com/eclib/PDF/7/7642.pdf). The older edition [QW-R110-015,A](https://akizukidenshi.com/goodsaffix/UTC7642.pdf) has the same values).
The capacitance of the crystal earphone, as in 9-2, comes from the specifications of a commercial product ([Kyoritsu Electronics Industry CH905](https://eleshop.jp/shop/g/gE7P361/)) and
an example of measurement ([Characteristics of ceramic earphones](https://www.crystal-set.com/report/s100.htm)).
