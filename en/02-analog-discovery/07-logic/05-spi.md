---
book: analog-discovery
chapter: 7
id: 7-5
title: SPI
tier: 100
source: 自作 (計器の操作は Digilent の Using the Protocol Analyzer)
board: BB
ja: 2dbd4b4ac2302c07dfb48fa3205777ffbbadfb35
---

# 7-5 SPI

In the SPI mode of **Protocol**, the AD is the master and reads the MCP3008 A/D converter
(SPI, 10 bit, 8 ch). Unlike the I2C of 7-4, SPI uses four lines, CLK, MOSI (DIN),
MISO (DOUT) and CS, and the AD itself puts out the clock. It reads a known voltage made by a voltage divider
and compares the decoded result of Protocol with your own calculation.

What is seen is 0 or 1 and their order, so the figure is a logic screen, not an oscilloscope screen.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/05-spi.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reading the MCP3008 over SPI
parts:
  VCC: vcc 2,2 3.3V
  R1: resistor 2,2 2,3.16 10k
  R2: resistor 2,3.16 2,5 10k
  G1: ground 2,5
  U1: dip16 6,4 MCP3008
  VCC: vcc 7.5,2 3.3V
  G2: ground 8,3.64 r270
  G3: ground 7.5,5
  AD:
    type: device
    at: 11,4.25
    label: Analog Discovery
    pins: [V+, DIO3, DIO2, DIO1, DIO0, GND]
  VCC: vcc 10,2 3.3V
  G4: ground 10,5
wires:
  - U1.1 -| 2,3.16
  - U1.16 -| 7.5,2
  - U1.15 -| 7.5,2
  - U1.14 -| 8,3.64
  - U1.9 -| 7.5,5
  - U1.13 -| AD.DIO3
  - U1.12 -| AD.DIO2
  - U1.11 -| AD.DIO1
  - U1.10 -| AD.DIO0
  - AD.V+ -| 10,2
  - AD.GND -| 10,5
style:
  grid: on
```

</details>

- MCP3008 (`U1`): **16=VDD and 15=VREF are both 3.3 V** (to match the H level of the DIO lines.
  The MCP3008 works from 2.7 to 5.5 V, so 3.3 V is fine). 9=DGND and 14=AGND go to GND.
  10=CS̄, 11=DIN, 12=DOUT and 13=CLK go to DIO0–DIO3 of the AD
- R1 and R2 (10 kΩ each) divide 3.3 V by 2, and the midpoint (1.65 V) goes into **1=CH0**
- CH0 is a known voltage, half of 3.3 V (1.65 V). Comparing the value read with the calculated value shows
  whether the wiring and the command are right

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/05-spi.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery
board: half
parts:
  U1: dip16 @ f12 r180 MCP3008
  R1: resistor b23 b20 10k
  R2: resistor d20 d24 10k
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [V+, GND, DIO0, DIO1, DIO2, DIO3]
wires:
  - AD.V+ -- +b9 red
  - AD.GND -- -b10 black
  - j12 -- -b12 black
  - AD.DIO0 -- j13 yellow
  - AD.DIO1 -- j14 white
  - AD.DIO2 -- j15 gray
  - AD.DIO3 -- j16 purple
  - j17 -- -b17 black
  - j18 -- +b18 red
  - j19 -- +b19 red
  - a19 -- a20 orange
  - a23 -- +t23 red
  - a24 -- -t24 black
  - +t27 -- +b27 red
  - -t28 -- -b28 black
```

</details>

- U1 (MCP3008) is placed with `r180`. 9=DGND (f12) to 16=VDD (f19) line up in the lower block, and
  1=CH0 (e19) to 8=CH7 (e12) in the upper block (the columns run the other way). This puts
  all the digital pins in the lower block, where short wires reach them from the AD below the breadboard.
  **16=VDD (j19) and 15=VREF (j18) go to 3.3 V through +b**, and 14=AGND (j17) and 9=DGND (j12)
  go to GND through -b. 10=CS̄ (j13) to 13=CLK (j16) go to DIO0–DIO3 of the AD
- R1 (b20–b23) and R2 (d20–d24) divide 3.3 V. `a19 -- a20` carries the midpoint (column 20) to
  1=CH0 (column of e19). Columns 27 and 28 bridge the top and bottom rails

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 3.3 V, turn on Master Enable |
| Protocol | SPI, CS = DIO0, MOSI (DIN) = DIO1, MISO (DOUT) = DIO2, CLK = DIO3. Mode 0 (CPOL=0, CPHA=0), Rate = **100 kHz** (well below the limit of the MCP3008). Send the bytes `0x01 0x80 0x00` with CS held low |

The instruments are Supplies (3.3 V), Logic and Protocol of the Analog Discovery 3 (the MCP3008 runs at 3.3 V, which matches the H level of the DIO lines).
The DIO lines of the AD3 use 3.3 V signals and are 5 V tolerant.

On Logic, the four lines that Protocol drives look like Fig. 3. The bytes 0x01 0x80 0x00 take 24 clocks (240 µs at 100 kHz).
CLK runs only while CS is L. In Mode 0 it idles L, and the receiver reads on the rising edge.
On MOSI, the 1 on the 8th clock is the start bit, the 1 on the 9th clock is SGL/DIFF=1, and the next 3 bits (clocks 10–12), 000, select channel 0.
On MISO, after the null bit (0) on the 14th clock, B9 = 1 on the 15th clock and B8 = 0 on the 16th clock, and the remaining B7–B0 are the zeros of clocks 17–24.
So the result is 0b10_0000_0000 = 512 (0b10 and 0x00 in the table below).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/logic/05-spi.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 The four lines while 3 bytes go out in SPI Mode 0
device: ad3
time: 30us/div
start: -30us
sample: 1MHz
signals:
  CLK:  dio3 pattern 01010101010101010101010101010101010101010101010100 bit 5us from -5us
  CS:   dio0 edges -30us=1 -15us=0 250us=1
  MOSI: dio1 pattern 000000011000000000000000 bit 10us from -5us
  MISO: dio2 pattern 000000000000001000000000 bit 10us from -5us
cursors: [142.5us, 152.5us]
trigger: CS falling at -15us
```

</details>

The cursors are at the middle of the CLK H of the 15th clock (142.5 µs) and of the 16th clock (152.5 µs). At X1 MISO is 1 (B9), at X2 it is 0 (B8).
ΔX (Δ is delta) = 10 µs (1/ΔX = 100 kHz) is the same as Rate. The waveforms in the figure are placed by calculation, and the bus (SPI) decoding is not shown in this figure.

## Values to check

Calculated values. With CH0 = 1.65 V (half of 3.3 V), VREF = 3.3 V and 10 bits (0–1023),
code = round(1023 × 1.65 / 3.3) = 512.

| Byte sent | Byte received (expected) | What it shows |
| --- | --- | --- |
| 0x01 (start bit) | (the first byte is don't care) | the MCP3008 recognizes the start bit |
| 0x80 (SGL/DIFF=1, D2D1D0=000 → CH0) | the lower 2 bits are the upper 2 bits of the result (0b10) | the upper side of code 512 = 0b10_0000_0000 |
| 0x00 (dummy, sends the remaining clocks) | 0x00 (lower 8 bits of the result) | the lower side of code 512 (0b0000_0000) |
| Assembled code | (0b10 << 8) \| 0x00 = **512** | converted back to voltage, 512 × (3.3 V / 1024) ≈ **1.65 V** — agrees with the calculated value of the divider |

**If the decoded result of Protocol (the bytes on both MOSI and MISO) matches the table above,
the wiring and the way the command is built are right.** 1 LSB = 3.3 V / 1024 ≈ 3.22 mV,
so 511 or 513 instead of exactly 512 is within the error (a voltage exactly at the middle
falls on a code boundary).

## Verification with LTspice (not applicable)

Checked by arithmetic on SPI timing and the code. 24 clocks at 100 kHz are 240 µs, the result is 1024 × 1.65 V / 3.3 V = 512 (= 0b10 0000 0000), and 1 LSB = 3.3 V / 1024 = 3.22 mV. For the pattern of Fig. 3, it was checked that the 1 on MISO is on the 15th clock (B9) and that the middles of the CLK H of the 15th and 16th clocks are at 142.5 µs and 152.5 µs. These agree with the values in the text.

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer)
(the SPI section). The pinout and command format of the MCP3008 (start bit, SGL/DIFF,
channel select, reading 10 bits in 12 clocks) are based on the manufacturer's datasheet.
