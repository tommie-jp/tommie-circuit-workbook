---
book: analog-discovery
chapter: 7
id: 7-4
title: Watching and driving I2C (temperature sensor)
tier: 50
source: 自作 (計器の操作は Digilent の Using the Protocol Analyzer)
board: BB
ja: 2c709786b67e0d0750345c831d58821ba872e42d
---

# 7-4 Watching and driving I2C (temperature sensor)

In the I2C mode of **Protocol**, the AD itself can be the master and read and write.
It reads register 0 (temperature) of the LM75 temperature sensor (address 0x48) and compares the decoded result of
Protocol with the temperature you calculate yourself.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/04-i2c-temperature.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reading the LM75 over I2C
parts:
  AD:
    type: device
    at: 2,3.25
    label: Analog Discovery
    pins: [V+, DIO0, DIO1, GND]
    turn: mirror
  U1:
    type: device
    model: LM75
    at: 10,4
    label: LM75
    pins: [SDA, SCL, OS, GND, A2, A1, A0, VS]
  R1: resistor 6,1 6,2 4.7k
  R2: resistor 8,1 8,2 4.7k
  G1: ground 5,5
wires:
  - AD.V+ -| 4,1
  - 4,1 -- 6,1
  - 6,1 -- 8,1
  - 8,1 -- 12,1
  - 12,1 -- 12,6
  - 12,6 -- 9,6
  - U1.VS -| 9,6
  - AD.DIO0 -| 6,2
  - 6,2 |- U1.SDA
  - AD.DIO1 -| 8,2
  - 8,2 |- U1.SCL
  - AD.GND -| 5,5
  - U1.GND -| 5,5
  - U1.A2 -| 5,5
  - U1.A1 -| 5,5
  - U1.A0 -| 5,5
```

</details>

- R1 and R2 are the **pull-ups (4.7 kΩ)** of SDA and SCL. I2C is open drain, so without
  pull-ups no H appears
- With A0, A1 and A2 pulled down to GND, the 7-bit address is **0x48**. Leaving all three floating or
  raising them to the supply gives another address (on some modules it is fixed by how the board is built)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/04-i2c-temperature.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery
board: half
parts:
  U1: dip8/sop @ e5 LM75
  R1: resistor g5 g2 4.7k
  R2: resistor h6 h9 4.7k
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [V+, GND, DIO0, DIO1]
wires:
  - AD.V+ -- +b3 red
  - AD.GND -- -b4 black
  - AD.DIO0 -- j5 yellow
  - AD.DIO1 -- j6 white
  - j2 -- +b2 red
  - j9 -- +b9 red
  - j8 -- -b8 black
  - a5 -- +t5 red
  - a6 -- -t6 black
  - a7 -- -t7 black
  - a8 -- -t8 black
  - +t12 -- +b12 red
  - -t13 -- -b13 black
```

</details>

**The real LM75 is sold only in SO-8 (or MSOP-8)**, so for the breadboard it is mounted on a breakout board that turns
the SOP into a DIP (`dip8/sop`) and plugged in (placement and pin numbers are the same as a DIP).
The LM75 (`U1`) has 8=VDD (e5) at the left end. 1=SDA (f5) and 2=SCL (f6) go from the free rows of the lower block
to the pull-ups and the AD. The pull-ups R1 (row g, columns 2–5) and R2 (row h, columns 6–9) are placed
**in different rows** so that they do not overlap. Their VCC ends (columns 2 and 9) go from row j to +b, and
their SDA and SCL ends (columns 5 and 6) connect in the same columns as the pins. The AD sits below the breadboard;
DIO0 and DIO1 go to j5 and j6, and V+ and GND into the bottom rails.
5=A2 (e8), 6=A1 (e7) and 7=A0 (e6) (upper block) are pulled down to GND through -t, which fixes the address at 0x48.
4=GND (f8) goes to GND through -b. Columns 12 and 13 bridge the top and bottom rails.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Protocol | I2C, SDA = DIO0, SCL = DIO1, Rate = 100 kHz. Read, Address = 0x48, 2 bytes of register 0. The pull-ups go to 5 V, and the DIO inputs of the AD3 withstand up to 5 V (5 V tolerant) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/04-i2c-temperature.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 After address 0x91 the LM75 ACKs (SDA L) at clock 9
time: 20us/div
trigger: ch2 falling 2.5V at -1div
ch1: {wave: = 5V*(step(2.5us-t)+step(t-5us)*step(95us-t)*step(sin(2*pi*100kHz*(t-5us)))+step(t-95us)), range: 2V/div, position: 1div}
ch2: {wave: = 5V*(step(-t)+step(t-2.5us)*step(12.5us-t)+step(t-32.5us)*step(42.5us-t)+step(t-72.5us)*step(82.5us-t)+step(t-100us)), range: 2V/div, position: -2div}
measure: [vmax, vmin]
notes:
  - band 0 10us: start
  - band 85us 95us: ACK
```

</details>

Fig. 3 shows calculated waveforms of SCL (CH1, DIO1) and SDA (CH2, DIO0) at Rate = 100 kHz (1 clock is 10 µs).
SDA changes while SCL is L and stays still while SCL is H. The first change, SDA going H→L while SCL is H, is the start condition.
The 8 bits 1001 0001 (0x91) are sent, and on the 9th clock (85–95 µs) the LM75 pulls SDA L as ACK.
The last change, SDA going L→H while SCL is H, is the stop condition. The 2 bytes read follow after this.

## Values to check

Register 0 of the LM75 is 2 bytes with a 9-bit value (0.5 °C steps) packed into the upper 9 bits.
The upper byte is the integer part in 1 °C steps as it is (two's complement), and the top bit of the lower byte is 0.5 °C.
Temperature = upper byte + (top bit of the lower byte) × 0.5 °C (the same as the 9-bit value ((upper << 1) | (lower >> 7)) × 0.5 °C).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Bytes read (at 25.0 °C) | `0x19 0x00` | exactly the 25 °C example in the datasheet |
| Conversion to temperature | upper 0x19 = 25 → 25 °C, top bit of lower 0x00 is 0 → +0 °C. Together 25.0 °C (the 9-bit value 0x032 = 50 × 0.5 °C gives the same) | if the decoded result of Protocol and your own calculation agree, the wiring and the address are right |
| H level of SDA and SCL | near 5 V | evidence that the pull-ups work. Without them, H floats |
| Address with A0=A1=A2=GND | 0x48 | matches the address table in the datasheet |

**Remove a pull-up (pull out R1 or R2), and Protocol returns a NACK or a garbled
value.** This shows that the I2C bus does not drive H actively (open drain).

## Verification with LTspice (not applicable)

Checked by arithmetic on I2C timing and data. 1 clock at 100 kHz is 10 µs, the read byte for address 0x48 is (0x48 << 1) | 1 = 0x91 (1001 0001), and the ACK is on the 9th clock (85–95 µs). 25.0 °C on the LM75 is 0x19 0x00 (upper 0x19 = 25, top bit of lower 0). These agree with the values in the text.

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer)
(the I2C section). The register format and the address example of the LM75 are based on the manufacturer's datasheet.
