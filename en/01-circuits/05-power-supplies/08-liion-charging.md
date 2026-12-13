---
book: circuits
chapter: 5
id: 5-8
title: Li-ion charging (TP4056 module) and protection
tier: 100
board: BB
source: 自作
era: 今
ja: 9be4abfe901e764ef8702e3d48849f4b9337a313
---

# 5-8 Li-ion charging (TP4056 module) and protection

Charge a Li-ion (lithium-ion) battery from the 5 V of USB, and run a load (an LED) while charging.
Li-ion batteries are the batteries of smartphones and portable devices. Unlike other batteries, charging them the wrong
way carries a risk of fire or bursting. To use them safely you need charging by a fixed procedure and a protection
circuit that guards the battery.

- Charging runs in two stages. First it charges at a constant current (constant current), and when the battery reaches
  4.2 V it holds the voltage at 4.2 V while the current decreases (constant voltage)
- The protection circuit disconnects the battery on overcharge, overdischarge (the battery voltage falling too low),
  overcurrent and short circuit

The standard TP4056 module puts all of this on one board, and this time a board with a protection circuit
(DW01A + FS8205A) is used.

> [!WARNING]
> A Li-ion battery carries a **risk of fire or bursting if handled wrongly**.
> Always use a battery with a protection circuit (protected cell), and **never short** B+/B− or OUT+/OUT− with a tool
> or a meter lead. In a short circuit the battery can pass a current of tens of amperes in an instant, which can
> cause burns, smoke or fire.
> The protection circuit of the module is only insurance. Do not rely on it alone.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/circuit/08-liion-charging.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Li-ion charging with a TP4056 (with protection)
parts:
  J1: usb-c 2,3
  M1:
    type: device
    model: TP4056-MODULE
    at: 11,3
    label: TP4056 + Protect
    pins: [IN+, IN-, B+, B-, OUT+, OUT-]
  B1: battery 4,5 6,5 3.7
  Rled: resistor 7,4 7,6 390
  Dled: led 7,6 7,8 red
wires:
  - J1.VBUS -- M1.IN+
  - J1.GND -- M1.IN-
  - M1.B+ -| 4,5
  - M1.B- -| 6,5
  - M1.OUT+ -| 7,4
  - M1.OUT- -| 9,8
  - 9,8 -- 7,8
style:
  grid: on
  pitch: 1.2
```

</details>

- B1 is assumed to be a protected 18650 cell (a cylindrical Li-ion battery 18 mm in diameter and 65 mm long).
  The protection on the module (DW01A + FS8205A) and the battery's own protection circuit give double safety
- J1 is USB Type-C, and only VBUS (+5 V) and GND are used. If no power comes over a C-to-C cable, use an A-to-C cable,
  because the board has no 5.1 kΩ (kilohm) on CC (seen in 5-4)
- The battery connects to B+ and B-, and the load to OUT+ and OUT-. This time Rled and Dled stand in for "a device that
  keeps running while charging". The protection IC sits only in the OUT path. When the battery voltage falls too low
  (overdischarge), or a short circuit or overcurrent occurs on the OUT side, it protects the battery by disconnecting
  OUT from it
- The load loop closes as OUT+ → Rled → Dled → OUT−. The return of Dled goes to OUT−, not directly to B− (the − side of
  the battery) or to the GND of USB. The switch of the protection IC (FS8205A) sits between B− and OUT−, so joining B−
  and OUT− outside bypasses the switch and the protection no longer works
- The charging current is set by a resistor on the module board (R<sub>PROG</sub>; often 1.2 kΩ for a 1 A setting) and
  cannot be changed from outside. Check that the battery's rating matches the charging current.
  The rating is written in a unit called C, where 1 C is the current in mA equal to the number of the battery's
  capacity (mAh). Most 18650 cells allow 0.5 C to 1 C, which for 2000 mAh is 1 to 2 A

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/breadboard/08-liion-charging.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Charging off the board, only the LED load on it
# Upper red rail = OUT+ (battery voltage), blue rail = OUT− (load GND). USB 5 V goes to the USB socket of M1, the battery to B+ / B− (not on the breadboard)
board: half
parts:
  M1:
    type: device
    model: TP4056-MODULE
    at: top
    label: TP4056 + protection (USB in via board socket)
    pins: [OUT+, OUT-, B+, B-]
  PK:
    type: device
    at: top
    label: Li-ion battery (18650, protected)
    pins: ["-", "+"]
  SC:
    type: device
    at: bottom
    label: AD3 Scope (OUT voltage)
    pins: [1+, 1-]
  Rled: resistor c10 c14 390
  Dled: led b14(A) b18(K) red i=4.9mA vf=2.0V
wires:
  - M1.B+ -- PK.+ red
  - M1.B- -- PK.- black
  - M1.OUT+ -- +t1 red
  - M1.OUT- -- -t2 black
  - +t10 -- a10 red
  - a18 -- -t18 black
  - SC.1+ -- e10 orange
  - SC.1- -- e18 black
notes:
  - text below: Upper red rail OUT+ (3.0 to 4.2 V). USB 5 V and battery stay off the board
```

</details>

- **The charging current (about 1 A) exceeds the breadboard's range of 200 mA per hole and 500 mA for the whole breadboard. So USB, the module and the battery are connected outside the breadboard, and only the load on the OUT side goes on the breadboard.** The only current through the breadboard is about 5 mA for Dled
- In Fig. 2 the 5 V of USB enters by USB cable into the USB socket on the board of M1 (corresponding to J1 in Fig. 1; IN+/IN− connect here). The battery (PK) connects straight to B+/B- with thicker wires. Keep B+/B- and OUT+/OUT- away from each other above the breadboard
  (a short circuit passes tens of amperes; read the warning at the start again)
- OUT+ goes to the upper red rail and OUT- to the upper blue rail. Rled (390 Ω, columns 10 to 14) is fed from OUT+ by `+t10 → a10`, and Dled (the LED) is plugged in with the anode in column 14 and the cathode in column 18, going to OUT- by `a18 → -t18`
- Supplies on the AD3 is not used (the USB charger delivers the 5 V, and the battery runs the load). Connect 1+ (orange) of Scope to `e10` (column 10, the same as Rled = OUT+) and 1− (black) to `e18` (column 18, the same as the cathode of Dled = OUT−), from the bottom of the breadboard. The AD3 input accepts up to ±25 V (the 4.2 V of the battery fits easily)

## Instrument settings

Use Scope on the Analog Discovery 3 (AD3) as a voltmeter. The battery voltage is a slowly changing DC (several hours up to the full charge of 4.2 V),
so **no oscilloscope waveform figure is given** (this exercise looks only at quantities that do not change with time).

| Setting | Value |
| --- | --- |
| Scope CH1 (OUT+, upper red rail) | DC, 1 V/div. Read the average (DC) in Measurements |
| Value to watch | Battery voltage (3.0 to 4.2 V). Currents over 1 A are not measured with the AD3 |

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| J1 | USB Type-C (power only, VBUS and GND) | — |
| M1 | Li-ion charging module (TP4056 + DW01A/FS8205A protection, 03962A type) | Note: **check on the real part. There is no drawing from the maker, and the pad positions rest on three personal sources that agree. Check the real board against its printing** |
| B1 | Li-ion battery (18650, with protection circuit) | Nominal 3.7 V |
| Rled | Resistor (current limit for the load LED) | 390 Ω |
| Dled | LED (red, 5 mm, in place of a load) | V<sub>F</sub> ≈ 2.0 V |
| — | Power supply | USB 5 V (charger or power bank) |
| — | Instruments | Scope 1+ / 1− of the AD3 (voltmeter). Current with the multimeter's current range |

## Values to check

The values in the table are calculated values or typical values from the datasheet. Measure the battery voltage between B+ and B- with the multimeter's DC voltage range.
Measure the charging current by putting the multimeter's current (A) range in series between B+ and the + of the battery.
Touching the meter leads across the battery while on the current range is a short circuit, so always check the range before touching.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Upper limit of the charging voltage (constant-voltage region) | 4.20 V ± 1 % | The fixed reference voltage of the TP4056 |
| Charging current (constant-current region, board set with 1.2 kΩ) | about 1 A (typical value) | The datasheet equation I<sub>chg</sub> (mA) ≈ 1200 / R<sub>PROG</sub> (kΩ) = 1200 / 1.2 |
| Current threshold taken as full charge | about 1/10 of the charging current (about 100 mA) | When the current falls to this value in the constant-voltage region, the red LED on the board goes out and full charge is shown |
| Current in Dled (load) | about 4.9 mA | (3.9 V − 2.0 V) ÷ 390 Ω (battery voltage assumed to average 3.9 V) |
| Overdischarge threshold of the module (DW01A typical value) | cuts OUT at about 2.4 V | Protects the battery from overdischarge |
| Overcurrent threshold of the module (typical value) | cuts OUT at about 3 A | Protects the battery from short circuit and overload |

The module board already carries indicator LEDs (red = charging, blue or green = full charge), so an external indicator
LED is not really needed. Dled here is placed as a load to show "running a device on the OUT side while charging".

## Verification with LTspice (not applicable)

The charging module carrying the TP4056 and DW01A is a part that works inside its ICs and has not been modeled in SPICE (the values are typical values from the datasheet).
The numbers in the text were checked by arithmetic. The charging current is 1200 ÷ 1.2 kΩ = 1000 mA = about 1 A, the full-charge threshold is 1/10 of that, about 100 mA,
and Dled is (3.9 V − 2.0 V) ÷ 390 Ω ≈ 4.9 mA.

## Sources

Original work. Composed with reference to the common construction of general-purpose module boards that combine the [TP4056](https://dlnmh9ip6v2uc.cloudfront.net/datasheets/Prototyping/TP4056.pdf) (Nanjing Top Power ASIC Corp.) with
the protection ICs DW01A + FS8205A.

See also: [Lithium-ion battery (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/リチウムイオン電池)
