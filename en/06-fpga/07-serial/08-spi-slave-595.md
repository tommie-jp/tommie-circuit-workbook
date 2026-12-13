---
book: fpga
chapter: 7
id: 7-8
title: SPI Slave — Imitating the 74HC595
tier: 200
source: 自作
board: BB
device: PICO
ja: f3cb16d494cea937b2c3e6be26c71faa806bedb7
---

# 7-8 SPI Slave — Imitating the 74HC595

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint, and a PC simulation
> sent 258 characters at each SCK speed from 1 kHz to 38 kHz. Writing to the Pico 2 and measuring with the AD3 have not been done.
> The "Values to check" are simulation values and calculated values.

In 7-4 and 7-18 the Pico 2 was the master and the 74HC595 partner was the slave. In this exercise the direction is swapped:
**the Soft-FPGA on the Pico 2 plays the 74HC595**. The master is the AD3 Protocol (SPI), and the Pico 2 is the side that receives SCK.

A slave cannot make SCK itself. It has to read signals that move with the partner's clock
using its own clock (13 µs (microseconds), 76.923 kHz, the same as 7-1). The main subject of this exercise is how it reads them, and the **upper limit of SCK** that follows from that.

## What of the 74HC595 is imitated

| 74HC595 pin | Role in SPI | Verilog of this exercise |
| --- | --- | --- |
| SRCLK (pin 11) | SCK | on the rising edge, shifts the shift register `sh` by one stage and puts SER into the bottom |
| SER (pin 14) | MOSI | the bit that goes into `sh` |
| RCLK (pin 12) | CS | on the rising edge, copies `sh` to the outputs `q` (QA–QH) |
| QH' (pin 9) | MISO | the top of `sh`. The character sent before comes out |

As in the real 74HC595, it shifts if SCK comes even while CS is 1. OE and SRCLR are not imitated (always outputs, never clears).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/circuit/08-spi-slave-595.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 AD3 DIO0-DIO3 is the SPI master, DIO4-DIO7 read QA-QD
parts:
  MCU: pico2 3,7 mirror
  MISO: port 6.5,4.6
  SCK: port 6.5,5
  CS: port 6.5,5.4
  MOSI: port 6.5,5.8
  G1: ground 7.5,8.2
  QA: port 6.5,6.6
  QB: port 6.5,7
  QC: port 6.5,7.4
  QD: port 6.5,7.8
  AD:
    type: device
    at: 16,7
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, GND]
  SCK: port 13,5.33
  MOSI: port 13,5.75
  MISO: port 13,6.17
  CS: port 13,6.58
  QA: port 13,7
  QB: port 13,7.42
  QC: port 13,7.83
  QD: port 13,8.25
  G2: ground 13,9.4
wires:
  - MCU.GP2 |- 6.5,4.6
  - MCU.GP3 |- 6.5,5
  - MCU.GP4 |- 6.5,5.4
  - MCU.GP5 |- 6.5,5.8
  - MCU.GP6 |- 6.5,6.6
  - MCU.GP7 |- 6.5,7
  - MCU.GP8 |- 6.5,7.4
  - MCU.GP9 |- 6.5,7.8
  - MCU.GND13 -- 7.5,8.2
  - AD.DIO0 |- 13,5.33
  - AD.DIO1 |- 13,5.75
  - AD.DIO2 |- 13,6.17
  - AD.DIO3 |- 13,6.58
  - AD.DIO4 |- 13,7
  - AD.DIO5 |- 13,7.42
  - AD.DIO6 |- 13,7.83
  - AD.DIO7 |- 13,8.25
  - AD.GND |- 13,8.67 -- 13,9.4
style:
  pitch: 1.2
  grid: on
```

</details>

- Terminals with the same name are connected (drawn the same way as 6-2). SCK, MOSI and CS are driven by the AD3, and MISO and QA–QD by the Pico 2
- QE–QH exist inside the Verilog but are not brought out to pins
- The DIO of the AD3 are 3.3 V, so they can go straight into the Pico 2 pins (0-3). Power comes from the USB of the Pico 2

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | the Soft-FPGA that plays the 74HC595. Powered from USB |
| — | breadboard (half, 30 columns) | 1 | |
| — | jumper wires | 9 | |
| AD | Analog Discovery 3 | 1 | SPI master with Protocol, reads 8 lines with Logic |

The supply is **3.3 V** (the Pico 2 pins, 0-3), not the book's default of 5 V.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/breadboard/08-spi-slave-595.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 GP2-GP9 to the AD3 DIO, GND in column 17
board: half
parts:
  MCU: pico2 @ h5
  AD:
    type: device
    at: bottom
    label: AD3 Protocol/Logic
    pins: [DIO2, DIO0, DIO3, DIO1, DIO4, DIO5, DIO6, DIO7, GND]
wires:
  - AD.DIO2 -- j8 green
  - AD.DIO0 -- j9 blue
  - AD.DIO3 -- j10 orange
  - AD.DIO1 -- j11 yellow
  - AD.DIO4 -- j13 purple
  - AD.DIO5 -- j14 white
  - AD.DIO6 -- j15 gray
  - AD.DIO7 -- j16 brown
  - AD.GND -- j17 black
```

</details>

- `pico2 @ h5` is the same orientation as 0-4. On the lower row, from pin 4 GP2 (column 8) to pin 12 GP9 (column 16), plug into row j of the same column (leave column 12, GND pin 8, empty). GND is pin 13 (column 17)
- The signal is 5 kHz, within the range of the breadboard (3 MHz or below)

## Verilog

The whole is `sim/08-spi-slave-595.v`. Only the working part is shown.

```verilog
    always @(posedge clk)
        ...
        end else begin
            s1    <= {cs_n, mosi, sck};      // stage 1
            s2    <= s1;                     // stage 2. From here on, signals of our own clock
            sck_d <= sck_s;
            cs_d  <= cs_s;
            if (sck_s && !sck_d) sh  <= {sh[6:0], mosi_s};   // rising edge of SCK
            if (cs_s && !cs_d)   q_r <= sh;                  // rising edge of CS
        end
    assign miso = sh[7];
```

- SCK, MOSI and CS change at times unrelated to the Pico 2 clock. **All 3 are received through 2 stages of FFs before use** (9-2).
  The received value `sck_s` is compared with the value one clock earlier, `sck_d`, to find the rising edge (the edge detection of 2-10)
- MOSI goes through the same 2 stages, so the MOSI read on the same clock as SCK goes into `sh`. A mode 0 master
  changes MOSI on the falling edge of SCK, so at the rising edge it has been settled for half a period
- `sh` is **not driven by SCK** (it is not written as `always @(posedge sck)`). Written that way, the circuit would have 2 clocks, SCK and `clk`, and
  the copy from `sh` to `q` would cross between the 2 clocks. This exercise keeps a single clock, `clk`, and reads SCK as an ordinary input

The Verilator lint gives 0 warnings with `-Wall` (`-Wno-DECLFILENAME` added: only the file name and the module name differ).

### Pico 2 pin assignment

How to build it is in 5-3 and 5-7 (the model is `verilator-TD4/main.cpp` in [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4)).

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | changed 0 → 1 and evaluated by a timer interrupt **every 13 µs** (5-7) |
| `rst` | (no pin) | — | 1 for the first clock after start-up only |
| `miso` | GP2 | output | |
| `sck` | GP3 | input | pull-down (the mode 0 idle 0 even before the AD3 is connected) |
| `cs_n` | GP4 | input | pull-up (1 = not selected) |
| `mosi` | GP5 | input | |
| `q[0]`–`q[3]` | GP6–GP9 | output | QA–QD |

## Run it — simulation on a PC

The testbench (`sim/08-spi-slave-595-tb.v`) is a master in place of the AD3; in mode 0, MSB first, it sends the 258 characters 0x5A, 0xA5 and 0x00–0xFF.
For each character it counts whether `q` 65 µs after the rising edge of CS is the character sent, and whether the previous character came back from MISO.
The master's timing is set independently of the clock, and it was run 10 times with different SCK speeds.

```bash
# bash on WSL2
for f in 1000 2000 5000 10000 12000 15000 19000 25000 30000 38000; do
  verilator --binary --timing --top-module tb_spi_slave -GSCK_HZ=$f.0 \
            08-spi-slave-595-tb.v 08-spi-slave-595.v
  ./obj_dir/Vtb_spi_slave | grep SCK
done
```

```text
SCK   1000 Hz (1 period 77 clocks): of 256 chars, q differs 0, MISO differs 0
SCK   5000 Hz (1 period 15 clocks): of 256 chars, q differs 0, MISO differs 0
SCK  10000 Hz (1 period 8 clocks): of 256 chars, q differs 0, MISO differs 0
SCK  19000 Hz (1 period 4 clocks): of 256 chars, q differs 0, MISO differs 0
SCK  25000 Hz (1 period 3 clocks): of 256 chars, q differs 0, MISO differs 0
SCK  30000 Hz (1 period 3 clocks): of 256 chars, q differs 0, MISO differs 228
SCK  38000 Hz (1 period 2 clocks): of 256 chars, q differs 0, MISO differs 252
```

(Run with Verilator 5.042. The lines for 2, 12 and 15 kHz show 0 differences like 1 and 5 kHz and are left out. The number of clocks per period is rounded.)

### The upper limit of SCK is set by MISO

- `q` is right even at 38 kHz. As long as the 1 and the 0 of SCK each last longer than one clock (13 µs), the 2 stages of FFs always see each at least once
- **MISO is right up to 25 kHz and wrong from 30 kHz.** MISO (= `sh[7]`) changes 2 to 3 clocks after the rising edge of SCK
  (the 2 synchronizer stages and the 1 stage of `sh`. 26.2–37.2 µs in Fig. 3). The master reads MISO on the **next** rising edge, so
  unless one SCK period is longer than 3 clocks (39 µs), it reads the value before the change. The limit is 1 ÷ 39 µs ≈ 25.6 kHz (calculated value)
- QH' of a real 74HC595 changes 13 ns typical after the rising edge of SRCLK (at 5 V). The Soft-FPGA 74HC595 is about 3,000 times slower
- With margin, this exercise uses **SCK at 5 kHz** (one period 200 µs = 15.4 clocks)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Protocol (sending side) | SPI Master. Select = DIO3 (selects at 0), Clock = DIO0, MOSI = DIO1, MISO = DIO2. Mode 0 (CPOL = 0, CPHA = 0), MSB first, 8 bits, **Frequency 5 kHz**. Send 0x5A and 0xA5 in a row. The procedure is Digilent's "Using the Protocol Analyzer" |
| Logic | enable DIO0–DIO7. Make DIO4–DIO7 a bus of QA–QD. Connect the grounds together (0-4) |
| Time base | 200 µs/div (2 ms over 10 divisions. The 1.7 ms of CS = 0 for one character fits). Sampling 1 MS/s |
| Trigger | falling edge of DIO3 (CS). Trigger on the 2nd character |

## Expected Logic screen

The edges of the 2nd character (0xA5) of the simulation are copied. The falling edge of CS is taken as 0 s.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/logic/08-spi-slave-595.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Send 0xA5, MISO returns 0x5A, Q becomes 0x5
device: ad3
time: 200us/div
start: -100us
sample: 1MHz
signals:
  SCK:  dio0 edges -100us=0 100us=1 200us=0 300us=1 400us=0 500us=1 600us=0 700us=1 800us=0 900us=1 1000us=0 1100us=1 1200us=0 1300us=1 1400us=0 1500us=1 1600us=0
  MOSI: dio1 edges -100us=0 0s=1 200us=0 400us=1 600us=0 1000us=1 1200us=0 1400us=1
  MISO: dio2 edges -100us=0 131.2us=1 326.2us=0 534.2us=1 937.2us=0 1132.2us=1 1327.2us=0 1535.2us=1
  CS:   dio3 edges -100us=1 0s=0 1700us=1
  QA:   dio4 edges -100us=0 1730.2us=1
  QB:   dio5 edges -100us=1 1730.2us=0
  QC:   dio6 edges -100us=0 1730.2us=1
  QD:   dio7 edges -100us=1 1730.2us=0
buses:
  Q: QD QC QB QA hex
cursors: [50us, 250us]
trigger: CS falling at 0s
```

</details>

- MOSI changes on the falling edges of SCK, and at the rising edges it is 1, 0, 1, 0, 0, 1, 0, 1 of 0xA5 = 1010 0101
- Lining up the values of MISO just before the rising edges gives 0, 1, 0, 1, 1, 0, 1, 0 = 0x5A. The previous character came back
- MISO changes 26.2–37.2 µs after the rising edge of SCK (the first at 131.2 µs for the rising edge at 100 µs). This is the delay of the Soft-FPGA (2 to 3 clocks)
- X1 (50 µs) and X2 (250 µs) are in the middle of the 1st and 2nd bits. ΔX is one period of SCK, 200 µs, and 1/ΔX is 5 kHz
- 30.2 µs after the rising edge of CS (1700 µs), Q changes from 0xA to 0x5 (the lower 4 bits of 0xA5)

## Values to check

Simulation values and calculated values. Not measured on hardware. Read with the Logic cursors and add the results to the table.

| What to look at | Simulation / calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| period of SCK | 200 µs (5 kHz. AD3 setting) | |
| from the rising edge of SCK until MISO changes | 26.2–37.2 µs (2 to 3 clocks) | |
| from the rising edge of CS until QA–QD change | 30.2 µs (this simulation run. 2 to 3 clocks) | |
| decoding of MISO (2nd character) | 0x5A (the previous character) | |
| QA–QD (after 0xA5) | 1, 0, 1, 0 (Q = 0x5) | |
| differences when sending 258 characters (5 kHz) | q 0, MISO 0 | |
| upper SCK limit at which MISO is right | right at 25 kHz, wrong at 30 kHz (simulation). 25.6 kHz by calculation | |

On hardware, raise the Protocol Frequency from 5 kHz and find the speed at which the MISO decoding breaks down.
If the period of the Pico 2 clock is off, the limit moves by that much (5-10).

## Verification by simulation

With Verilator 5.042, `sim/08-spi-slave-595.v` and `sim/08-spi-slave-595-tb.v` were run.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`, `spi_slave595`) | 0 warnings | 0 | Agrees |
| 1, 2, 5, 10, 12, 15, 19, 25 kHz | 0 differences in both q and MISO | same | Agrees |
| 30 kHz, 38 kHz | MISO differs 228, 252; q differs 0 | same | Agrees |
| edges of Fig. 3 | times of the `edge` lines | same times, same values | Agrees |

The combination of a real Pico 2 and AD3 has not been checked.

## Sources

Original work. The pin functions and typical delay (13 ns) of the 74HC595 were read from the tables of the Texas Instruments
[SN54HC595, SN74HC595 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc595.pdf). The SPI terms are the ones in general use.
How to use the Protocol and Logic of the AD3: Digilent's
"Using the Protocol Analyzer" and
"Using the Logic Analyzer".
