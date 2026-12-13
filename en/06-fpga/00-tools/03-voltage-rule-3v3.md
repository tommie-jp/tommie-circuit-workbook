---
book: fpga
chapter: 0
id: 0-3
title: The 3.3 V rule — never put 5 V on the pins of the Pico 2 or the FPGA
tier: 50
source: 自作
board: BB
device: PICO
ja: df06f56c81cf8b782d639c688f353da999ff5637
---

# 0-3 The 3.3 V rule — never put 5 V on the pins of the Pico 2 or the FPGA

> [!WARNING]
> **This exercise has not been built on hardware.** The numbers in "Values to check" are calculated values or rough guides, not measured values.
> When you build it, measure with your own Pico 2 and AD3 and check them.

The other books default to 5 V, but this book stays at **3.3 V** throughout.
Both the GPIO of the Pico 2 and the I/O pins of the FPGA use 3.3 V for a signal's H.
Put a 5 V signal in by mistake, and it can go past the pin's protection circuit and destroy it.

In this exercise you light one LED from the 3V3 pin of the Pico 2 and check how the power and GND lines run.
No program is used. Practice with putting out signals is in 0-4.

## Pin voltages

| Where | Pin | Voltage | Use |
| --- | --- | --- | --- |
| Pico 2 | GP0–GP28 (GPIO) | 3.3 V signal | input/output. Never put 5 V here |
| Pico 2 | 3V3 (pin 36) | 3.3 V supply | from the regulator on the board. Use it as the supply for LEDs and pull-ups |
| Pico 2 | VBUS (pin 40) | the 5 V of USB as it is | only when a 5 V supply is needed. Do not mix it into the GPIO or 3V3 lines |
| Pico 2 | VSYS (pin 39) | power input | the input when powering from outside. Not for signals |
| Tang Nano 9K | IO pins (`IO` + number) | 3.3 V signal | input/output |
| Tang Nano 9K | `IO79`–`IO86` | **1.8 V signal** | BANK3 in the right column. Do not put a 3.3 V line in directly |
| Tang Nano 9K | pins marked `5V` | 5 V supply | not for signals |

For some models, Raspberry Pi's documents allow 5 V under conditions. The conditions differ from model to model, and outside them the pin is destroyed.
So that you never need to look up the conditions, this book has one rule: **never put 5 V on a pin**.
When you take a 5 V circuit built in another book into this one, convert it to 3.3 V.

The pin voltages of the Tang Nano 9K were checked on the pinout diagram in Sipeed's wiki (see Sources). `IO79`–`IO86` of BANK3 are 1.8 V, and the other IOs are 3.3 V.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/circuit/03-voltage-rule-3v3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 From 3V3 through a resistor and an LED to GND
parts:
  U1: pico2 3,5.2
  R1: resistor 6,6 6,9 330
  D1: led 6,9 6,11 red
  G1: ground 6,11
  G2: ground 5,8.2
wires:
  - U1.3V3 -| 6,6
  - U1.GND38 -| 5,8.2
style:
  pitch: 1.2
```

</details>

- From 3V3 (pin 36) the current goes through R1 (330 Ω) and the LED and returns to GND. No signal pin is used
- The current is I = (3.3 V − V<sub>F</sub>) / R1. Taking V<sub>F</sub> of a red LED as 2.0 V gives (3.3 − 2.0) / 330 ≈ 3.9 mA (calculated value)
- 330 Ω is an E24 value. Keep the current of an LED to a few mA each
- Connect the GND of the Pico 2 (pin 38) to GND. Without a return path the LED does not light

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/breadboard/03-voltage-rule-3v3.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 3V3 to the LED, read by DIO0 of the AD3
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  R1: resistor a30 a33 330
  D1: led c33(A) c36(K) red i=3.9mA vf=2.0V
  AD:
    type: device
    at: top
    label: AD3 Logic
    pins: [DIO0, GND]
wires:
  - AD.DIO0 -- c30 yellow
  - AD.GND -- -t42 black
  - MCU.3V3 -- +t9 red
  - MCU.GND38 -- -t7 black
  - +t30 -- b30 red
  - d36 -- -t36 black
```

</details>

- `pico2 @ h5` has the USB facing left. 3V3 (pin 36) is above column 9 and GND (pin 38) above column 7
- 3V3 goes by a red wire to the top + rail, GND by a black wire to the top − rail
- From column 30 of the top + rail to R1 (a30–a33) and the LED's anode (c33). The cathode (c36) goes from d36 to the − rail
- DIO0 of the AD3 goes in before R1 (column 30, the voltage of the + rail). It looks at the 3V3 line itself, not at the point before the LED
- The GND of the AD3 goes to the − rail. The GND of the Pico 2 and the GND of the AD3 **must be common on the same rail**

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | enable DIO0. Sampling about 100 kS/s. It only reads H/L, so slow is fine |

The power comes from the Pico 2's USB. The AD3's power tool (Supplies) is not used.
The DIO of the AD3 uses 3.3 V signals, the same voltage as the Pico 2's GPIO (check the AD3's input limits in Digilent's specifications).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/logic/03-voltage-rule-3v3.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 The 3V3 line stays H and does not move
device: ad3
time: 1ms/div
sample: 100kHz
signals:
  DIO0: dio0 high
```

</details>

## Values to check

Not measured on hardware. Calculated values and rough guides are listed.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| LED | lights | the path 3V3 → R1 → LED → GND is complete |
| LED current | about 3.9 mA (calculated value, taking V<sub>F</sub> = 2.0 V for a red LED) | within the rough guide for GPIO current (a few mA each) |
| DIO0 in Logic | stays H (rough guide) | the 3V3 line is read. The GND of the AD3 is common |
| DIO0 in Logic (with the AD3's GND removed) | does not become H; unstable (rough guide) | without a common GND there is no reference. 0-4 also checks this |

If the LED does not light, suspect GND first. Connect only 3V3 and forget GND, and the current has no return path.

## Verification with LTspice (not applicable)

There is no Verilog in this exercise; the numbers are only voltage and current calculations and rough guides for hardware. The calculation (3.3 V − 2.0 V) / 330 Ω = 3.94 mA agrees with the text's about 3.9 mA.
The LED lighting, the DIO0 reading and what happens with GND removed need hardware, so they were not checked.

## Sources

Original work. The pin numbers and voltages of the Pico 2 are from Raspberry Pi's Pico 2 datasheet (the Raspberry Pi Pico-series documents).
The pin voltages of the Tang Nano 9K are from the pinout diagram in
[Sipeed's Tang Nano 9K wiki](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html).
The approach to LED current is the same as in 11-1 of the circuits book.
