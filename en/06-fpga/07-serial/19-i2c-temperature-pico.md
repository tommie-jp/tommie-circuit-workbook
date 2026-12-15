---
book: fpga
chapter: 7
id: 7-19
title: Reading the I2C Temperature Sensor with the Pico 2 — Building with the LM75 and Watching with the AD3
tier: 100
source: 自作
board: BB
device: PICO
ja: c51831731b349ec54ca4df11694db3af9126cd7b
---

# 7-19 Reading the I2C Temperature Sensor with the Pico 2 — Building with the LM75 and Watching with the AD3

> [!WARNING]
> **This exercise has not been built on hardware.** Writing to the Pico 2 and measuring with the LM75 and the AD3 have not been done.
> The "Values to check" are the simulation values of 7-5 and calculated values.

The I2C master of 7-5 (`i2c_read.v` and the top level `i2c_temp_top.v`) is put on the Soft-FPGA of the Pico 2; it reads the temperature of the LM75 (0x48)
every 0.5 seconds and outputs it on UART in hexadecimal. Logic of the AD3 watches SCL, SDA and TXD.
The rules of I2C and the LM75 (including the supply and the pull-up value), the Verilog and the Pico 2 pin assignment are in 7-5.

## Pull-up resistors

SCL is **52 µs (microseconds, 19.23 kHz)** (7-5).

The range of the pull-up resistor R<sub>p</sub> was calculated with the equations of Texas Instruments' SLVA689 (Sources).

| Quantity | Equation | Value (3.3 V) |
| --- | --- | --- |
| lower limit R<sub>p(min)</sub> | (V<sub>CC</sub> − V<sub>OL(max)</sub>) ÷ I<sub>OL</sub> = (3.3 − 0.4) ÷ 3 mA | 967 Ω |
| upper limit R<sub>p(max)</sub> | t<sub>r</sub> ÷ (0.8473 × C<sub>b</sub>) = 1000 ns ÷ (0.8473 × 50 pF) | 23.6 kΩ |
| value chosen | the E24 value matching the datasheet assumption | **10 kΩ** |
| current when low | 3.3 V ÷ 10 kΩ | 0.33 mA |
| rise time | 0.8473 × 10 kΩ × 50 pF | 424 ns |

- t<sub>r</sub> = 1000 ns is the upper limit of I2C standard mode (Table 2-1 of SLVA689). **C<sub>b</sub> = 50 pF is an estimate for the breadboard and wiring** and has not been measured (the I2C limit is 400 pF)
- The 424 ns rise is much shorter than a quarter period of SCL (13 µs)
- The voltage of the side driving 0 is 0.4 V or less for the LM75 (3 mA) and 0.5 V or less for the Pico 2 (RP2350 datasheet 14.9.4, IOVDD = 3.3 V). The maximum VIL of the receiving side is
  0.3 × V<sub>S</sub> = 0.99 V for the LM75 and 0.8 V for the Pico 2, so either reads it as 0

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/circuit/19-i2c-temperature-pico.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 GP4 to SDA, GP5 to SCL, reading the LM75 at 3.3 V
parts:
  MCU: pico2 3,7 mirror
  SDA: port 7.5,5.4
  SCL: port 7.5,5.8
  U1:
    type: device
    model: LM75
    at: 17,6.2
    label: LM75
    pins: [VS, SDA, SCL, OS, A0, A1, A2, GND]
  V1: vcc 12,3 3.3V
  R1: resistor 9,3.2 9,5.4 10k
  R2: resistor 10.5,3.2 10.5,5.8 10k
  C1: capacitor 13.4,3 13.4,4.3 100n
  G3: ground 13.4,4.3
  G1: ground 13.8,8.4
  TXD: port 6.5,11
  AD:
    type: device
    at: 24,9
    label: AD3
    pins: [DIO0, DIO1, DIO2, GND]
  SCL: port 22.5,8.17
  SDA: port 22.5,8.58
  TXD: port 22.5,9
  G2: ground 22.5,10.4
wires:
  - MCU.GP4 -- 7.5,5.4 -- 9,5.4 -- U1.SDA
  - MCU.GP5 -- 7.5,5.8 -- 10.5,5.8 -- U1.SCL
  - 9,3.2 -- 9,3 -- 13.4,3
  - 10.5,3.2 -- 10.5,3
  - U1.VS -- 12,5 -- 12,3
  - U1.A0 -- 13.8,6.6
  - U1.A1 -- 13.8,7
  - U1.A2 -- 13.8,7.4
  - U1.GND -- 13.8,7.8
  - 13.8,6.6 -- 13.8,8.4
  - MCU.GP15 |- 6.5,11
  - AD.DIO0 |- 22.5,8.17
  - AD.DIO1 |- 22.5,8.58
  - AD.DIO2 |- 22.5,9
  - AD.GND |- 22.5,9.42 -- 22.5,10.4
style:
  pitch: 1.2
  grid: on
```

</details>

- Terminals with the same name are connected (drawn the same way as 6-2). SDA and SCL go from GP4 and GP5 of the Pico 2 to the LM75, and through R1 and R2 (10 kΩ) to +3.3 V
- The vertical line of R2 crosses the SDA line, but there is no dot, so they are not connected
- A0, A1 and A2 go to GND, making the address 0x48. OS (the over-temperature output) is not used and left open
- C1 (100 nF) sits right next to the supply of the LM75. The supply is the 3V3 of the Pico 2 (0-3)
- The AD3 only reads DIO0 (SCL), DIO1 (SDA) and DIO2 (UART TXD) and drives nothing. When driving I2C from the AD3, make the DIO outputs and do not run the Pico 2 at the same time

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | runs the Soft-FPGA. Powered from USB |
| U2 | LM75B (SO-8 on a DIP breakout board; the 3.3 V part whose number ends in -3) | 1 | temperature sensor (I2C slave) |
| R1, R2 | 10 kΩ (E24), 1/4 W | 2 | pull-ups for SDA and SCL |
| C1 | 100 nF (E12), ceramic | 1 | bypass for the LM75 supply |
| — | breadboard (full, 63 columns) | 1 | |
| — | jumper wires | about 15 | |
| AD | Analog Discovery 3 | 1 | reads with Logic and Protocol |

The 10 µF bulk capacitor of the datasheet is left out because one is on the Pico 2 board.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/breadboard/19-i2c-temperature-pico.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Pico 2 GP4/GP5 to the LM75, read on AD3 DIO0-DIO2
board: full
parts:
  MCU: pico2 @ h5
  U1: dip8/sop @ e30 LM75
  R1: resistor j30 +b30 10k
  R2: resistor j31 +b31 10k
  C1: capacitor c34 c37 100n
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO1, GND, DIO2, DIO0]
wires:
  - a9 -- +t9 red
  - +t63 -- +b63 red
  - -t63 -- -b63 black
  - a7 -- -t7 black
  - a30 -- +t30 red
  - a31 -- -t31 black
  - a32 -- -t32 black
  - a33 -- -t33 black
  - a34 -- +t34 red
  - a37 -- -t37 black
  - j33 -- -b33 black
  - i10 -- i30 yellow [v10, h210, v-10, h190]
  - j11 -- i31 green [v10, h210, v-20, h190]
  - AD.DIO1 -- j10 yellow
  - AD.DIO0 -- h31 green [h195, v-156]
  - AD.DIO2 -- j24 blue
  - AD.GND -- -b14 black
```

</details>

- The Pico 2 plugs in at `@ h5` with its USB to the left (the same as 0-4). On the lower row (row h), pin 6 GP4 is in column 10, pin 7 GP5 in column 11 and pin 20 GP15 in column 24. On the upper row (row c), pin 36 3V3 is in column 9 and pin 38 GND in column 7
- The LM75 breakout board straddles the gap at `@ e30`. On the upper row are pin 8 VDD (column 30), pin 7 A0 (column 31), pin 6 A1 (column 32) and pin 5 A2 (column 33), and on the lower row pin 1 SDA (column 30), pin 2 SCL (column 31), pin 3 OS (column 32) and pin 4 GND (column 33)
- SDA goes from GP4 (column 10, `i10`) by a yellow wire to column 30 (`i30`), and SCL from GP5 (column 11, `j11`) by a green wire to column 31 (`i31`).
  The 2 wires run below rows i and j at staggered heights and each rises one step along the way so that they do not cross. R1 (SDA) and R2 (SCL) stand to the bottom + rail
- Power: red from 3V3 (column 9) to the top + rail. VDD (column 30) and one end of C1 (column 34) also go to the top + rail in red. The top and bottom + rails are joined at column 63
- GND: from pin 38 of the Pico 2 (column 7) to the top − rail. A0, A1 and A2 (columns 31, 32, 33) and the other end of C1 (column 37) to the top − rail. Pin 4 GND (column 33) to the bottom − rail. The AD3 GND to the bottom − rail. Black wires
- The AD3 plugs DIO1 (SDA) into column 10 (`j10`), DIO2 (TXD) into column 24 (`j24`), and DIO0 (SCL) into column 31 on the LM75 side (`h31`, entering from the right). Wire colors: SDA yellow, SCL green, TXD blue
- C1 lies horizontally across columns 34–37 and takes power from the rails near VDD of the LM75 (column 30)
- The current is 1 mA or less (at most 0.66 mA through the 2 pull-ups; the LM75 supply current is 0.25 mA typical). The signal is 19 kHz, within the range of the breadboard (3 MHz or below)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | enable DIO0 = SCL, DIO1 = SDA, DIO2 = TXD. The DIO are 3.3 V. Connect the grounds together (0-4) |
| Time base (I2C) | 250 µs/div (2.5 ms over 10 divisions. One communication is 2.46 ms). Sampling 1 MS/s (52 samples per SCL period) |
| Trigger | falling edge of DIO1 (SDA) (START). Show 40 µs before the trigger |
| Time base (UART) | 2 ms/div (20 ms over 10 divisions). Sampling 100 kS/s (21 samples per 208 µs bit). Trigger on the falling edge of DIO2 |
| Protocol | I2C. SCL = DIO0, SDA = DIO1. Rate = 19 kHz (match the SCL speed). Read with Spy (operation as in the Digilent guide in Sources). To read the UART, set Protocol to UART with RX = DIO2, 4800 bps, 8 bits, no parity, 1 stop |

## Expected Logic screen

The edge times of the simulation of 7-5 (the `EDGE` and `TXD` lines) are copied. The START of the first read (falling edge of SDA) is taken as 0 s.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/logic/19-i2c-temperature-pico-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 One LM75 temperature read, START to STOP 2.46 ms
device: ad3
time: 250us/div
start: -40us
sample: 1MHz
signals:
  SCL: dio0 edges -40us=1 -26us=0 -13us=1 13us=0 39us=1 65us=0 91us=1 117us=0 143us=1 169us=0 195us=1 221us=0 247us=1 273us=0 299us=1 325us=0 351us=1 377us=0 403us=1 429us=0 455us=1 481us=0 507us=1 533us=0 559us=1 585us=0 611us=1 637us=0 663us=1 689us=0 715us=1 741us=0 767us=1 793us=0 819us=1 845us=0 871us=1 897us=0 923us=1 949us=0 975us=1 1001us=0 1027us=1 1053us=0 1079us=1 1105us=0 1131us=1 1157us=0 1183us=1 1209us=0 1235us=1 1261us=0 1287us=1 1313us=0 1339us=1 1365us=0 1391us=1 1417us=0 1443us=1 1469us=0 1495us=1 1521us=0 1547us=1 1573us=0 1599us=1 1625us=0 1651us=1 1677us=0 1703us=1 1729us=0 1755us=1 1781us=0 1807us=1 1833us=0 1859us=1 1885us=0 1911us=1 1937us=0 1963us=1 1989us=0 2015us=1 2041us=0 2067us=1 2093us=0 2119us=1 2145us=0 2171us=1 2197us=0 2223us=1 2249us=0 2275us=1 2301us=0 2327us=1 2353us=0 2379us=1 2405us=0 2431us=1
  SDA: dio1 edges -40us=1 0us=0 26us=1 78us=0 182us=1 234us=0 481us=1 494us=0 949us=1 988us=0 1014us=1 1066us=0 1170us=1 1222us=0 1378us=1 1417us=0 1625us=1 1729us=0 1833us=1 1898us=0 1950us=1 1989us=0 2353us=1 2418us=0 2457us=1
cursors: [455us, 507us]
trigger: SDA falling at 0us
```

</details>

- SCL goes to 0 for one clock just before START (because at the head of the START slot SCL is lowered to 0 before SDA is set; this is still a correct START)
- 0 s, where SDA goes 1 → 0 while SCL is 1, is the START. The following 8 clocks send 0x90 = 1001 0000. On the 9th clock (while SCL = 1 from 442 to 494 µs) SDA is 0: that is the ACK of the LM75
- The next 8 clocks send the pointer 0x00 and its ACK; after SDA goes 0 → 1 at 949 µs, its 1 → 0 at 988 µs is the repeated START, followed by 0x91 = 1001 0001 and the ACK
- The 16 clocks after that return 2 bytes. The final STOP is SDA going 0 → 1 at 2457 µs (with SCL staying 1)
- X1 (455 µs) and X2 (507 µs) are consecutive rising edges of SCL; ΔX (Δ is delta) = 52 µs, and 1/ΔX = 19.23 kHz is the SCL frequency. SDA = 0 at X1 is the ACK of the address

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/logic/19-i2c-temperature-pico-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 The UART line sent after the read, "19 80" CR LF
device: ad3
time: 2ms/div
start: -1ms
sample: 100kHz
signals:
  TXD: dio2 edges -1ms=1 2496us=0 2704us=1 2912us=0 3536us=1 3952us=0 4368us=1 4602us=0 4810us=1 5018us=0 5434us=1 6058us=0 6474us=1 6708us=0 7956us=1 8164us=0 8580us=1 8814us=0 9646us=1 10270us=0 10686us=1 10920us=0 11960us=1 12376us=0 12792us=1 13026us=0 13234us=1 13442us=0 13650us=1 14066us=0 14898us=1 15132us=0 15548us=1 15756us=0 15964us=1 16172us=0 17004us=1
decode:
  UART: uart TXD baud 4800 8N1 ascii
cursors: [2496us, 4602us]
trigger: TXD falling at 2496us
```

</details>

- 39 µs after STOP (2.457 ms), from 2.496 ms, the 7 characters "1" "9" " " "8" "0" CR LF come out. One character is 2.106 ms (10 bits, 2.08 ms, + a 26 µs gap between characters, the same as 7-1)
- The line is finished about 17.2 ms after START (the line alone takes about 14.7 ms). The next read is 0.5 s later

## Values to check

Simulation values of 7-5 and calculated values, not measured on hardware. Read with the Logic cursors and add the results to the table.

| What to look at | Simulation / calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| period of SCL | 52 µs (4 clocks × 13 µs) | |
| frequency of SCL | 19.23 kHz (calculated value) | |
| one communication (START to STOP) | 2.457 ms | |
| read interval | 0.5 s | |
| address bytes sent | 0x90 (write), 0x91 (read) | |
| ACK (SDA on the 9th clock) | 0 at all 3 places | |
| values of the 2 bytes (at room temperature) | around 0x19 0x00 for 25 °C | |
| temperature (converted with the formula) | room temperature (within ±2 °C of a thermometer as a rough guide) | |
| change when touched with a finger | rises by a few °C (updated at the 100 ms conversion interval) | |
| high of SDA and SCL | 3.3 V (3.3 V ± 0.1 V as a rough guide) | |
| low of SDA and SCL | 0.4 V or less for the LM75 (3 mA), 0.5 V or less for the Pico 2 | |
| rise time of SDA and SCL | 424 ns (calculated value, with C<sub>b</sub> = 50 pF) | |
| one UART line | hex like `19 80` + CR LF. About 14.7 ms | |

Removing a pull-up (pulling out R1 or R2) should leave SDA or SCL unable to return to 1, so the address ACK disappears and the result is `ERR`
(check on hardware). The I2C of the AD3 Protocol shows a NACK.

## Verification by simulation

With Verilator 5.042, the simulation of 7-5 (`sim/05-i2c-master-temperature*.v` and `sim/01-uart-tx.v`) was run, and the `EDGE` and `TXD` lines were compared with the figures.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| SCL and SDA edges of Fig. 3 | from START (0 µs) to STOP (2457 µs) | same times and values (97 SCL edges, 25 SDA edges) | Agrees |
| TXD edges of Fig. 4 | from 2496 µs to 17004 µs | same | Agrees |
| rise time | 424 ns (R = 10 kΩ, C<sub>b</sub> = 50 pF) | 0.8473 × 10 kΩ × 50 pF = 423.7 ns | Agrees |

The response of a real LM75, the SDA direction switching (GPIO) and the voltage values need hardware and have not been checked.

## Sources

Original work. The voltages and pull-up value of the LM75B were read from the tables and text of the Texas Instruments
[LM75B, LM75C datasheet (SNIS153D, 2015-10)](https://www.ti.com/lit/ds/symlink/lm75b.pdf).
The pull-up equations: [SLVA689 I2C Bus Pullup Resistor Calculation](https://www.ti.com/lit/an/slva689/slva689.pdf).
The input and output voltages of the Pico 2 (RP2350): 14.9.4 of the [RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf).
How to use the Protocol of the AD3: Digilent's
[Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer).
The exercise that drives the LM75 from the AD3 is en/02-analog-discovery/07-logic/04-i2c-temperature.md (5 V, AD3 as master).
