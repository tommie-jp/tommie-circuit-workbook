---
book: circuits
chapter: 5
id: 5-6
title: Step-down switching (MC34063 or a module)
tier: 100
board: BB
source: 自作
era: 今
ja: 6eb2646127f6c749db18c82d70b6424d386e0c30
---

# 5-6 Step-down switching (MC34063 or a module)

Make 5 V from 12 V without producing much heat. The three-terminal regulator and the LDO of 5-3 and 5-4 drop the voltage
by throwing away the difference between input and output voltage as heat (the linear method). With a large current, the
heat is large too.
The **switching method** turns a current on and off quickly with a transistor and moves energy into and out of a coil a
little at a time to make the voltage (the same idea as the Joule thief of 5-5). Less becomes heat, and the efficiency
(output power ÷ input power) is good.
A circuit that turns one DC voltage into another DC voltage is called a DC-DC converter, and one that lowers the voltage
is called a step-down (buck) type.
Using a ready-made DC-DC module (an MC34063 or a dedicated IC mounted on a board) is the easiest way in practice.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/circuit/06-buck-converter.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Step-down DC-DC module
parts:
  V1: vsource vin gnd 12
  G1: ground gnd
  M1:
    type: device
    model: MBC2596-01
    at: 7,3
    label: Buck DC-DC
    pins: [IN+, IN-, OUT+, OUT-]
  Rload: resistor 7,5 7,7 100
  Rled: resistor 9,5 9,7 330
  Dled: led 9,7 9,9 red
  GD: ground 9,9
  G2: ground 7,7
points:
  vin: 2,2
  gnd: 2,4
wires:
  - vin -- 4.5,2 |- M1.IN+
  - gnd -- 3.5,4 |- M1.IN-
  - M1.OUT+ -| 5,5
  - 5,5 -- 7,5
  - 7,5 -- 9,5
style:
  grid: on
  pitch: 1.2
```

</details>

- M1 is a commercial step-down DC-DC module board (an MC34063 with the coil, diode and capacitors around it, all on one
  board). Only four terminals come out: IN+, IN-, OUT+ and OUT-. Set the output voltage to 5 V with the trimmer on the
  board (a semi-fixed resistor whose value you set by turning it with a screwdriver) before connecting the load (turn it
  while reading the voltage between OUT+ and OUT- on a multimeter)
- Fig. 1 does not wire OUT-. In a non-isolated module (one whose input and output are not separated by a transformer),
  OUT- and IN- are connected to the same GND inside the board. Returning the load to the common GND is enough
- Rload (100 Ω (ohms)) is a load that stands in for a circuit running on 5 V, and Rled and Dled are an LED that shows
  by eye whether the output is present. The dissipation in Rload is 5² / 100 = 0.25 W, right at the rating of a 1/4 W
  resistor, so use a resistor of 1/2 W or more
- Unlike the linear method (5-3, 5-4), the larger the difference between input and output voltage, the greater the
  advantage. In a conversion with a large difference, such as 12 V → 5 V, the difference in efficiency shows clearly
- In Fig. 1 all the pins of the module are drawn on the left of the box, so the output (OUT+) also leaves on the left and
  goes around to the load on the right

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/breadboard/06-buck-converter.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard load on the 5 V output of the module
# Upper red rail = +5V (module output), blue rail = GND. 12 V does not go on a rail; it goes straight from the adapter to the module
board: half
parts:
  ADP:
    type: device
    at: top
    label: 12 V AC adapter (DC out)
    pins: [GND, 12V]
  M1:
    type: device
    model: MBC2596-01
    at: top
    label: Buck DC-DC module (set to 5 V)
    pins: [IN+, OUT+, OUT-, IN-]
  SC:
    type: device
    at: bottom
    label: AD3 Scope + BNC adapter (CH1 AC coupled)
    pins: [1+, 1-]
  Rload: resistor/half c10 c14 100
  Rled: resistor c18 c21 330
  Dled: led b21(A) b24(K) red i=9.1mA vf=2.0V
wires:
  - ADP.12V -- M1.IN+ red
  - ADP.GND -- -t1 black
  - M1.IN- -- -t26 black
  - M1.OUT+ -- +t3 red [v36, h-272]
  - M1.OUT- -- -t4 black [v50, h-325]
  - +t10 -- a10 red
  - a14 -- -t14 black
  - +t18 -- a18 red
  - a24 -- -t24 black
  - SC.1+ -- +t8 orange
  - SC.1- -- -t17 black
notes:
  - text below: Upper red rail is +5V (OUT+), blue rail is GND. Keep 12 V off the red rail
```

</details>

- M1 in Fig. 2 is a commercial module (outside the breadboard). Connect the 12 V of the 12 V AC adapter (ADP) straight to IN+ of M1, and put the GND of the adapter and IN- of M1 into the blue rail (GND). **12 V does not go on a rail of the breadboard. The red rail carries only the 5 V output** (a mix-up puts 12 V on the 5 V circuit). IN- is also connected to the blue GND rail
- Supplies on the AD3 cannot deliver 12 V (±5 V at most). **This 12 V exercise is powered by an AC adapter, and the AD3 is used only as the Scope that watches the output ripple.** 12 V is the upper limit of the breadboard's range (12 V or less continuous)
- OUT+ (5 V) of the module goes to the upper red rail and OUT- to the upper blue rail. The current through the breadboard is about 59 mA on the output side (Rload 50 mA + LED about 9 mA) and about 33 mA on the input side, within the range of 200 mA per hole and 500 mA for the whole breadboard
- Rload (100 Ω) sits in columns 10 to 14 and Rled (330 Ω) in columns 18 to 21. The dissipation in Rload is 0.25 W, so the breadboard figure also uses a resistor of 1/2 W or more. Plug the LED (Dled) in with the anode in column 21 and the cathode in column 24
- Connect 1+ (orange) of Scope to the upper red rail (the 5 V output) and 1− (black) to the upper blue rail (GND).
  This exercise measures with a BNC adapter fitted to the AD3 (the reason is in "Instrument settings"). The center of the BNC cable (one with clips on the end) is 1+,
  and the shield (GND) is 1−

## Instrument settings

Use Scope on the Analog Discovery 3 (AD3) as the oscilloscope. The exercise looks at the shape and size of the output ripple, and a switching frequency of tens of kHz is far below 10 MHz.
You want to see only the ripple, enlarged, without the 5 V DC. But the inputs on the pins of the AD3 itself (the 2×15 header) are DC coupled only,
and the Offset that cancels DC can move only up to ±2.5 V on the fine scales of 0.5 V/div and below. It cannot cancel the full 5 V of DC.
So fit a **BNC adapter** to the AD3 and set the CH1 jumper to AC (AC coupling). AC coupling cuts DC and components below about 1.6 Hz,
and passes the 50 kHz ripple as it is.

| Setting | Value |
| --- | --- |
| Scope CH1 (5 V output, upper red rail) | AC coupling with the jumper on the BNC adapter, 20 mV/div |
| Time | 10 µs/div (microseconds, a few periods are visible) |
| Trigger | CH1, rising edge, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/scope/06-buck-converter.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Output ripple (AC), guide for 50 kHz, 50 mVpp
time: 10us/div
trigger: ch1 rising 0V
ch1: {wave: triangle 50kHz 0.05Vpp, range: 20mV/div}
cursors: [-5us, 5us]
measure: [vpp, freq]
```

</details>

Fig. 3 is a **rough-guide figure** that assumes an MC34063-type module. The size and frequency of the ripple change with the type of module and the load (this figure assumes 50 kHz and 50 mVpp).
The cursors sit on a valley (X1, −25 mV at −5 µs) and a peak (X2, +25 mV at +5 µs). The difference of 50 mV is the size of the ripple (Pk-Pk), and the 10 µs between X1 and X2 is half a period (half of the 20 µs period of 50 kHz).
The reading on the real circuit appears in Pk-Pk and Frequency under Measurements in the figure. The output of the linear method (the 7805 of 5-3) has almost none of this periodic wobble, and the feature of the switching method shows.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| M1 | Step-down DC-DC converter module (MC34063 type, set to a fixed 5 V output) | — |
| Rload | Resistor (load, use a 1/2 W part) | 100 Ω |
| Rled | Resistor (LED current limit) | 330 Ω |
| Dled | LED (red, 5 mm) | V<sub>F</sub> ≈ 2.0 V |
| — | Instruments | Scope 1+ / 1− of the AD3 (watches the output ripple with AC coupling). Multimeter (voltage, current) |
| — | BNC adapter for the AD3 and a BNC cable (with clips on the end) | Used for AC coupling |
| — | Power supply | 12 V (AC adapter) — a step-down (buck) converter needs an input higher than the output. The larger the difference from the 5 V output, the more clearly the efficiency difference from the linear method shows |

## Values to check

The values in the table are calculated values. The efficiency at light load is assumed to be 75 % (in reality it depends on the module and the load current).
Measure voltages with the multimeter's DC voltage range. Measure the input current by putting the multimeter's current (mA) range in series between the + of the power supply and IN+.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Voltage at OUT+ | 5.0 V | The fixed output set with the trimmer of the module |
| Current in Rload | 50 mA | 5.0 V ÷ 100 Ω |
| Current in Dled | about 9.1 mA | (5.0 − 2.0) ÷ 330 Ω |
| Total output current | about 59 mA | Rload + Dled |
| Input current (efficiency assumed 75 %) | about 33 mA | (5.0 V × 0.059 A ÷ 0.75) ÷ 12 V |
| Input current if the same load were made from 12 V by the linear method (such as the 7805 of 5-3) | 59 mA (I<sub>in</sub> ≈ I<sub>out</sub> unchanged) | The linear method does not convert current (it only drops the voltage and turns it into heat). The input power is 12 V × 59 mA ≈ 0.71 W, about 1.8 times that of switching (12 V × 33 mA ≈ 0.39 W) |

If you build with a bare MC34063 yourself, calculate the external capacitor that sets the oscillation frequency
(C<sub>T</sub>), the inductor, the rectifier diode (Schottky recommended) and the output capacitor with the equations in
the datasheet. A module has already taken care of these on its board, so no calculation of values is needed, but in
exchange you cannot change what is inside.

## Verification with LTspice (not applicable)

The step-down module (a board carrying an MC34063) is a module with an IC and parts inside, and its internal switching has not been modeled in SPICE.
The numbers in the text were checked by arithmetic. The current in Rload is 5.0 V ÷ 100 Ω = 50 mA, in Dled (5.0 − 2.0) V ÷ 330 Ω ≈ 9.1 mA, for a total of about 59 mA.
The input current is (5.0 V × 0.059 A ÷ 0.75) ÷ 12 V ≈ 33 mA, so the input power is 12 V × 33 mA ≈ 0.39 W. The linear method takes 12 V × 59 mA ≈ 0.71 W, about 1.8 times that, which agrees with the table.

## Sources

Original work.

See also: [TI MC34063A datasheet](https://www.ti.com/lit/ds/symlink/mc34063a.pdf), [DC-DC converter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/DC-DCコンバータ), [Buck converter (Wikipedia)](https://en.wikipedia.org/wiki/Buck_converter)
