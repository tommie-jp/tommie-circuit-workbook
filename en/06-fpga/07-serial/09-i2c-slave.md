---
book: fpga
chapter: 7
id: 7-9
title: I2C Slave
tier: 200
source: 自作
board: BB
device: PICO
ja: e3950b77411134f6c8c7f5316d37926fa36b649b
---

# 7-9 I2C Slave

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint, and an Icarus Verilog simulation
> checked 256 writes and read-backs at SCL speeds from 1 kHz to 20 kHz. Writing to the Pico 2 and measuring with the AD3 have not been done.
> The "Values to check" are simulation values and calculated values.

In 7-5 and 7-19 the Pico 2 was the I2C master and the LM75 the slave. In this exercise the Soft-FPGA on the Pico 2 becomes the **slave**,
the side that is written and read by the AD3 Protocol (I2C master).

The slave has one 1-byte register `r` at address **0x42** (7 bits). Writing changes `r`, and reading returns `r`.
The least significant bit of `r` goes out on the LED on the Pico 2 board (GP25).

The I2C lines and rules (open drain, ACK, start and stop) are in 7-5. What is new in this exercise is the following 2 points.

- **The slave pulls SDA only on its own turn.** If the address is its own, it outputs ACK (0) on the 9th bit, and in a read it outputs the data.
  Otherwise it releases SDA and leaves it to the master
- **Both SCL and SDA change at times set by the partner.** As in 7-8, they are received through 2 stages of FFs before the edges are looked at.
  Because of this, the ACK comes out a little after the falling edge of SCL, and that sets the upper limit of SCL

## Order of the communication

| What it does | SDA sequence (S = start, P = stop, [ ] is output by the slave) |
| --- | --- |
| write 0x5A to `r` | S, 0x84 (= 0x42 × 2 + 0, write), [ACK], 0x5A, [ACK], P |
| read `r` | S, 0x85 (= 0x42 × 2 + 1, read), [ACK], [8 bits of `r`], NACK (master), P |
| write to a different address (0x43) | S, 0x86, NACK (nobody pulls), P |

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/circuit/09-i2c-slave.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 GP15 is SDA, GP16 is SCL, pulled up to 3.3 V by 10 kΩ
parts:
  MCU: pico2 5,7 mirror
  SDA: port 8.5,11
  SCL: port 2,11
  G1: ground 8.5,8.2
  V1: vcc 12,3 3.3V
  R1: resistor 12,3 12,4.8 10k
  R2: resistor 14,3 14,4.8 10k
  SDA: port 12,5.6
  SCL: port 14,5.6
  AD:
    type: device
    at: 20,7
    label: AD3
    pins: [DIO0, DIO1, GND]
  SCL: port 17,6.58
  SDA: port 17,7
  G2: ground 17,8.4
wires:
  - MCU.GP15 |- 8.5,11
  - MCU.GP16 |- 2,11
  - MCU.GND13 -- 8.5,8.2
  - 12,3 -- 14,3
  - 12,4.8 -- 12,5.6
  - 14,4.8 -- 14,5.6
  - AD.DIO0 |- 17,6.58
  - AD.DIO1 |- 17,7
  - AD.GND |- 17,7.42 -- 17,8.4
style:
  pitch: 1.2
  grid: on
```

</details>

- Terminals with the same name are connected (drawn the same way as 6-2). SDA is GP15 (pin 20) and SCL is GP16 (pin 21).
  They are the 2 pins on either side of the lower right corner of the Pico 2, and on the breadboard they come out above and below in the same column (Fig. 2)
- R1 and R2 (10 kΩ) pull up to 3.3 V. The value and the rise-time calculation are the same as 7-19 (SCL is slower, so the margin is even larger)
- DIO0 (SCL) and DIO1 (SDA) of the AD3 pull the lines as the Protocol master and are read by Logic at the same time

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | the Soft-FPGA that becomes the I2C slave. Powered from USB |
| R1, R2 | 10 kΩ (E24), 1/4 W | 2 | pull-ups for SDA and SCL |
| — | breadboard (half, 30 columns) | 1 | |
| — | jumper wires | 7 | |
| AD | Analog Discovery 3 | 1 | I2C master with Protocol, reads SCL and SDA with Logic |

The supply is **3.3 V** (the Pico 2 pins, 0-3), not the book's default of 5 V.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/breadboard/09-i2c-slave.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 SCL (GP16) on the upper row, SDA (GP15) on the lower
board: half
parts:
  MCU: pico2 @ h5
  R1: resistor i24 i26 10k cap=right
  R2: resistor b24 b26 10k cap=right
  AT:
    type: device
    at: top
    label: AD3 (SCL)
    pins: [DIO0]
  AD:
    type: device
    at: bottom
    label: AD3 (SDA/GND)
    pins: [GND, DIO1]
wires:
  - a9 -- +t9 red
  - +t30 -- +b30 red
  - +t26 -- a26 red
  - +b26 -- j26 red
  - AT.DIO0 -- a24 green
  - AD.DIO1 -- j24 yellow
  - AD.GND -- j17 black
```

</details>

- `pico2 @ h5` is the same orientation as 0-4. The lower side (row h) of column 24 is pin 20 GP15, and the upper side (row c) is pin 21 GP16
- R2 goes from b24 to b26 on the upper row, and R1 from i24 to i26 on the lower row. Column 26 goes to the + rail with red wires both above and below. From 3V3 (pin 36, column 9) to the top + rail; the upper and lower rails are joined at column 30
- The AD3 is drawn as 2 boxes (the same AD3). SCL is on the upper row, so it comes from the top; SDA and GND from the bottom. GND is pin 13 (column 17)

## Verilog

The whole is `sim/09-i2c-slave.v` (about 100 lines). Only how start and stop are found and when SDA changes are shown.

```verilog
    wire rise  =  scl_s && !scl_d;
    wire fall  = !scl_s &&  scl_d;
    wire start =  scl_s && scl_d && sda_d && !sda_s;   // SDA 1 -> 0 while SCL is 1
    wire stop  =  scl_s && scl_d && !sda_d && sda_s;   // SDA 0 -> 1 while SCL is 1
    ...
            end else if (fall)
                case (state)
                    S_ADDR:
                        if (!ackph && cnt == 4'd8) begin
                            if (sh[7:1] == ADDR) begin ackph <= 1'b1; low_r <= 1'b1; end   // for us: ACK
                            else state <= S_IDLE;                                          // for someone else: stay quiet
```

- `scl_s` `sda_s` are the values through the 2 stages of FFs, and `scl_d` `sda_d` the values one clock before. **Start and stop are found as "only SDA changed while SCL stayed 1"**.
  Data on SDA changes only while SCL is 0, so they are not confused
- Data is read on the rising edge of SCL (`rise`), and SDA is changed on the falling edge (`fall`). The ACK is also pulled on the falling edge after the 8th bit
- The only output is `sda_low` (outputs 0 when 1), and it never drives 1. Switching the direction of the Pico 2 pin every clock is done the same way as 7-5
- No clock stretching (the slave pulling SCL to 0 to make the master wait). SCL is input only

The Verilator lint gives 0 warnings with `-Wall -Wno-DECLFILENAME`.

### Pico 2 pin assignment

How to build it is in 5-3 and 5-7 (the model is `verilator-TD4/main.cpp` in [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4)).

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | changed 0 → 1 and evaluated by a timer interrupt **every 13 µs (microseconds)** (5-7) |
| `rst` | (no pin) | — | 1 for the first clock after start-up only |
| `sda_in` | GP15 | input | value of the SDA line. The internal pull-up is not used |
| `sda_low` | GP15 | output (drives 0) / input | when 1, make it an output and drive 0; when 0, return it to input (7-5) |
| `scl` | GP16 | input | |
| `r[0]` | GP25 | output | the LED on the Pico 2 board |

## Run it — simulation on a PC

The testbench (`sim/09-i2c-slave-tb.v`) is a master in place of the AD3. SDA and SCL are `tri1` lines (1 if nobody pulls),
and the master's and slave's "pull to 0" are overlaid to make a wired AND. The master changes SDA a quarter period after the falling edge of SCL
and reads on the rising edge (an **assumption**. The real timing of the AD3 is to be checked by measurement). It writes 0x00–0xFF and reads each back, and finally writes to 0x43.

```bash
# bash on WSL2
for f in 1000 2000 5000 8000 10000 12000 15000 20000; do
  iverilog -g2012 -o a.out -Ptb_i2c_slave.SCL_HZ=$f.0 09-i2c-slave-tb.v 09-i2c-slave.v
  vvp -n a.out | grep SCL
done
```

```text
SCL   1000 Hz: 256 writes and read-backs, differ 0, NACK 0. ACK for 0x43 0, r = 0xff
SCL   5000 Hz: 256 writes and read-backs, differ 0, NACK 0. ACK for 0x43 0, r = 0xff
SCL  10000 Hz: 256 writes and read-backs, differ 0, NACK 0. ACK for 0x43 0, r = 0xff
SCL  12000 Hz: 256 writes and read-backs, differ 0, NACK 0. ACK for 0x43 0, r = 0xff
SCL  15000 Hz: 256 writes and read-backs, differ 245, NACK 255. ACK for 0x43 0, r = 0xff
SCL  20000 Hz: 256 writes and read-backs, differ 0, NACK 512. ACK for 0x43 0, r = 0x00
```

(Run with Icarus Verilog 12.0. The lines for 2 and 8 kHz show 0 differences and 0 NACKs and are left out.)

- Up to 12 kHz all 256 agree, and a write to 0x43 gets NACK (nobody pulls) and `r` does not change
- **From 15 kHz no ACK comes back.** The slave pulls SDA 2 to 3 clocks (26–39 µs) after the falling edge of SCL.
  The master reads the ACK at the end of the low half period of SCL (the rising edge), so unless the half period is longer than 39 µs, the ACK is too late.
  The limit is 1 ÷ (2 × 39 µs) ≈ 12.8 kHz (calculated value, when the 0 and 1 of SCL are half and half)
- At 20 kHz the "differ 0" of the read-back is also only an apparent match: with no ACK nothing can be written and nothing can be read (stays 0)
- It does not reach the standard I2C 100 kHz. This exercise uses **SCL at 5 kHz**. I2C has no lower speed limit, so the master side may go slower

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Protocol (sending side) | I2C. SCL = DIO0, SDA = DIO1, **Rate 5 kHz**. Write 1 byte 0x5A to address 0x42 with Write, and read 1 byte from 0x42 with Read. The procedure is Digilent's "Using the Protocol Analyzer" |
| Logic | enable DIO0 (SCL) and DIO1 (SDA). Connect the grounds together (0-4) |
| Time base | 200 µs/div (2 ms over 10 divisions. The 9 bits of the address fit). For the whole write (3.8 ms), 500 µs/div. Sampling 1 MS/s |
| Trigger | falling edge of DIO1 (SDA) (start) |

## Expected Logic screen

The edges of the first 9 bits of the simulated write (0x5A to 0x42) are copied. 50 µs before the falling edge of SDA at the start is taken as 0 s.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/logic/09-i2c-slave.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 First 9 bits of a write, slave pulls SDA for ACK
device: ad3
time: 200us/div
start: -50us
sample: 1MHz
signals:
  SCL: dio0 edges -50us=1 100us=0 200us=1 300us=0 400us=1 500us=0 600us=1 700us=0 800us=1 900us=0 1000us=1 1100us=0 1200us=1 1300us=0 1400us=1 1500us=0 1600us=1 1700us=0 1800us=1 1900us=0
  SDA: dio1 edges -50us=1 50us=0 150us=1 350us=0 1150us=1 1350us=0 1931.2us=1
cursors: [1650us, 1850us]
trigger: SDA falling at 50us
```

</details>

- The falling edge of SDA at 50 µs (SCL is 1) is the start. The stop is at 3850 µs at the end of the write (outside the window)
- SDA read at the rising edges of SCL (200, 400 … 1600 µs) is 1, 0, 0, 0, 0, 1, 0, 0 = 0x84 (0x42 and the write 0). The data 0x5A that follows is read the same way (outside the window)
- X1 (1650 µs) is in the middle of the 8th bit (the write 0), and the 0 on SDA is driven by the master. X2 (1850 µs) is in the middle of the 9th bit;
  the master released SDA at 1750 µs, so the 0 is the ACK pulled by the slave. Logic cannot tell which side pulled a 0
- The 1 at 1931.2 µs is where the slave released the ACK 31.2 µs after the falling edge of SCL (1900 µs). It is a short 1 until the master drives the 0 of the next bit (1950 µs), and since SCL is 0, it is neither data nor a start
- This write makes `r` 0x5A (LSB 0), and the LED on GP25 stays off. Writing 0x5B lights it

## Values to check

Simulation values and calculated values. Not measured on hardware. Read with the Logic cursors and add the results to the table.

| What to look at | Simulation / calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| period of SCL | 200 µs (5 kHz. AD3 setting) | |
| one write (start to stop) | 3.80 ms (50–3850 µs) | |
| position of the ACK | SDA = 0 while SCL is 1 on the 9th bit | |
| from the falling edge of SCL until the slave releases SDA | 31.2 µs, 38.2 µs (2 to 3 clocks) | |
| Protocol read | 0x5A (the value written) | |
| to 0x43 | NACK | |
| upper SCL limit that passes with 0 differences | passes at 12 kHz, fails at 15 kHz (simulation). 12.8 kHz by calculation | |

On hardware, raise the Protocol Rate from 5 kHz and find the speed at which it turns into NACK. The limit is set by the length of the SCL 0,
so also write the ratio of 0 to 1 of the AD3 SCL (readable on Logic) in the table.

## Verification by simulation

With Verilator 5.042 and Icarus Verilog 12.0, `sim/09-i2c-slave.v` and `sim/09-i2c-slave-tb.v` were run.
The testbench uses a wired AND (`tri1`), so it was run with Icarus Verilog.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`, `i2c_slave`) | 0 warnings | 0 | Agrees |
| 1, 2, 5, 8, 10, 12 kHz | differ 0, NACK 0, NACK for 0x43 | same | Agrees |
| 15 kHz, 20 kHz | NACK 255, 512 | same | Agrees |
| 1st write and read (5 kHz) | 2 ACKs, `r` = 0x5A, character read 0x5A | same | Agrees |
| edges of Fig. 3 | times of the `edge` lines | same times, same values | Agrees |

The combination of a real Pico 2 and AD3 has not been checked.

## Sources

Original work. The I2C rules for start, stop, ACK and open drain follow Texas Instruments'
[SLVA704 Understanding the I2C Bus](https://www.ti.com/lit/an/slva704/slva704.pdf) (the same as 7-5).
How to use the Protocol and Logic of the AD3: Digilent's
"Using the Protocol Analyzer" and
"Using the Logic Analyzer".
