---
book: fpga
chapter: 15
id: 15-7
title: Reading a TF Card in SPI Mode — Initialization and One 512-Byte Block
tier: 200
source: 自作
board: BB
device: FPGA
ja: 055f718e30c6ffd17dbeb8a028584070d7f004d4
---

# 15-7 Reading a TF Card in SPI Mode — Initialization and One 512-Byte Block

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint, the bytes that arrive were checked in a PC simulation with a homemade card model connected,
> and synthesis, place-and-route and bitstream generation were run on a local PC. Programming the board and the answers of a real card have not been checked.
> The "Values to check" are simulation values and calculated values.

The Tang Nano 9K has a TF card (microSD) slot. Besides its own fast protocol, an SD card has an **SPI mode**,
in which it can be read and written over the same 4 lines as in 7-4. This exercise **initializes** the card in SPI mode and reads **the 512 bytes of the first block (block 0)**.
Of what it reads, it sends the first 16 bytes and the last 2 bytes, together with the card's answers, to the PC over the board's USB serial (8-26).

Nothing is written to the card. It only reads, so a card with data on it is not damaged (still, do not use a card whose contents you cannot afford to lose).

The Analog Discovery 3 is not used. All 4 lines of the slot are connected to the FPGA on the board, and they are also brought out to header pins 1–4 (`IO38` CS, `IO37` MOSI, `IO36` SCLK, `IO39` MISO; Sipeed's pinout diagram). While a card is inserted, do not use these 4 pins for other wiring. The wiring diagram shows only the wiring that runs the board from batteries (Fig. 3).
The screen figure is drawn from the transition times of the simulation (Fig. 2). Sending and receiving one byte uses the `spi_byte` of 15-6 as it is.

## Lines and command format

| FPGA pin | SPI name | Card terminal name | Direction |
| --- | --- | --- | --- |
| 36 | SCLK | CLK | FPGA → card |
| 37 | MOSI | CMD | FPGA → card |
| 39 | MISO | DAT0 | card → FPGA. Needs a pull-up |
| 38 | CS | DAT3 | FPGA → card |

SPI is mode 0. **A command is 6 bytes**, sent with CS at 0.

| Byte | Content |
| --- | --- |
| 1 | the 2 bits `01` and the 6-bit command number. 0x40 for CMD0, 0x40 + 17 = 0x51 for CMD17 |
| 2–5 | the 32-bit argument (high byte first) |
| 6 | the 7 bits of CRC7 and a final 1 |

- After receiving a command, the card returns **R1** (1 byte) after a gap of 0–8 bytes. While it waits, MISO stays 1 (0xFF), so
  **the first byte whose top bit is 0** is R1. The FPGA reads while sending 0xFF
- The lowest bit of R1 means "initialization in progress" (1 = in progress). 0x01 is "in progress, no error", and 0x00 is "initialization done, no error". Bit 2 (0x04) is "illegal command"
- For some commands, 4 more bytes follow R1 (R7 for CMD8, R3 for CMD58)

## Order of initialization

Right after power-up the card is not in SPI mode. Put it into SPI mode in the following order and wait for initialization to finish.

| Step | What to send | 6 bytes | Card's answer | What it does |
| --- | --- | --- | --- | --- |
| 0 | 74 or more clocks with CS = 1 and MOSI = 1 | (10 bytes of 0xFF = 80 clocks) | none | after waiting at least 1 ms from power-up. The card becomes ready to accept commands |
| 1 | CMD0 | 40 00 00 00 00 95 | R1 = 01 | reset. Receiving it with CS = 0 puts the card in SPI mode |
| 2 | CMD8 | 48 00 00 01 AA 87 | R1 = 01, then 00 00 01 AA | voltage (2.7–3.6 V) and the check pattern 0xAA. If the same value comes back, it is a card of the newer specification (Ver.2 or later) |
| 3 | CMD55 | 77 00 00 00 00 65 | R1 = 01 | prefix meaning "next is an ACMD" |
| 4 | ACMD41 | 69 40 00 00 00 77 | R1 = 01 (not yet) or 00 (done) | starts initialization. Bit 30 of the argument (HCS) means "high-capacity cards accepted too". **Repeat 3 and 4 until 00 comes back** |
| 5 | CMD58 | 7A 00 00 00 00 FD | R1 = 00, then the 4 bytes of the OCR | if bit 30 of the OCR (CCS) is 1, the card is high capacity (SDHC, SDXC) |

- **During initialization, SCK is 100–400 kHz**. This exercise uses 27 MHz ÷ 68 = **397 kHz** to the end (it may be raised after initialization, but this exercise does not)
- A card that returns R1 = 05 (illegal command) to CMD8 is of the old specification (Ver.1) or an MMC, and its initialization order is different. This exercise leaves it out of scope and lights the error LED
- A card in SPI mode does not check the CRC, but **CMD0 and CMD8 need a correct CRC** (at the time of CMD0 the card is not yet in SPI mode).
  Correct values are put in the other commands as well

### CRC7

CRC7 is the 7-bit remainder of dividing the first 5 bytes (40 bits) of the command by the polynomial x⁷ + x³ + 1. It advances one bit at a time from the top bit, as follows.

```python
def crc7(data):                     # data is the first 5 bytes
    c = 0
    for byte in data:
        for i in range(7, -1, -1):
            feedback = ((c >> 6) & 1) ^ ((byte >> i) & 1)
            c = (c << 1) & 0x7F
            if feedback:
                c ^= 0x09           # x^3 + 1
    return (c << 1) | 1             # add the final 1 to make the 6th byte
```

With this formula CMD0 gives 0x95 and CMD8 (argument 0x1AA) gives 0x87, matching the widely used values. There are only 6 commands with fixed arguments, so
the circuit does not compute the CRC: the calculated value is written as the 6th byte in the table.

## Reading a block

**CMD17** (51, argument = block number, 55) reads one block. The answer comes in this order.

1. R1 = 00
2. some bytes of 0xFF (while the card gets the data ready)
3. **the data token 0xFE**
4. the 512 bytes of data
5. the 2 bytes of CRC16 (read even though they are not needed)

- For a high-capacity card the argument is the block number; for an old low-capacity card (CCS = 0) it is the byte address. **Block 0 has argument 0 in both cases**, so this exercise does not tell them apart
- Block 0 is usually an MBR (partition table) or a FAT boot sector, and **its last 2 bytes are 0x55 0xAA**. They are used as a sign that the read worked
- After CS goes back to 1, one more byte of 0xFF is sent. The card needs clocks to release MISO

## How it is connected

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/plantuml/07-tf-card-spi.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 sd_read sets the order of the commands and passes the card's answers and part of the block to the UART

rectangle "TF card\n(SPI mode)" as F #E8F0FE
rectangle "spi_byte (15-6)\nHALF = 34 (397 kHz)" as S #E6F4EA
rectangle "sd_read\nstep = which command\nmode = which kind of byte" as C #FFF8E1
rectangle "uart_tx (7-1)\n115 200 bps" as U #E6F4EA
rectangle "PC\n(board's USB serial)" as PC
rectangle "LED pin 10: read OK\nLED pin 11: error" as LED

C --> S : byte to send, start
S --> C : byte read, done
S --> F : SCLK (36), MOSI (37)
F --> S : MISO (39)
C --> F : CS (38)
C --> U : answers and data
U --> PC : txd (17)
C --> LED
@enduml
```

</details>

**32 bytes** go to the PC. As in 15-6, the next SCK is held back until the UART is free.

| Order | Bytes | Content | Value in the model |
| --- | --- | --- | --- |
| 1 | 1 | R1 of CMD0 | 01 |
| 2 | 5 | R1 and 4 bytes of CMD8 | 01 00 00 01 AA |
| 3 | 1 | last R1 of ACMD41 (the 01 replies during the repeats are not sent) | 00 |
| 4 | 5 | R1 and OCR of CMD58 | 00 C0 FF 80 00 |
| 5 | 1 | R1 of CMD17 | 00 |
| 6 | 1 | data token | FE |
| 7 | 16 | first 16 bytes of block 0 | `TF card block 0!` |
| 8 | 2 | end of block 0 (bytes 510 and 511) | 55 AA |

If the card gives an unexpected answer on the way, the circuit stops there and lights the error LED. **The number of bytes that arrived tells which command it stopped at.**

## Verilog

`sd_read.v` decides what to do with each byte it sends and receives by `mode` (what kind of byte it is now). The full text is in `sim/07-tf-card-spi.v`; copied here are the command table and the part that decides the next step at the end of a command.

```verilog
    function [47:0] frame(input [2:0] s);
        case (s)
            C_CMD0:   frame = 48'h40_00000000_95;   // reset. Put the card in SPI mode
            C_CMD8:   frame = 48'h48_000001AA_87;   // voltage (2.7-3.6 V) and check pattern 0xAA
            C_CMD55:  frame = 48'h77_00000000_65;   // prefix: next is an ACMD
            C_ACMD41: frame = 48'h69_40000000_77;   // start initialization. HCS = 1 (accept high capacity)
            C_CMD58:  frame = 48'h7A_00000000_FD;   // read the OCR
            default:  frame = 48'h51_00000000_55;   // CMD17: read block 0
        endcase
    endfunction

    wire [47:0] fr  = frame(step);
    wire [7:0]  txb = (mode == M_CMD) ? fr[47 - 8 * cnt[2:0] -: 8] : 8'hFF;   // send 0xFF except for commands

    // (omitted) handling of each byte sent and received, by mode
                        M_RESP:                           // the byte with top bit 0 is R1. Until then 0xFF
                            if (!rx[7]) begin
                                r1  <= rx;
                                cnt <= 13'd0;
                                // during the repeats (CMD55, and ACMD41 still at 0x01) nothing goes to the PC
                                if (step != C_CMD55 && !(step == C_ACMD41 && rx != 8'h00)) begin
                                    tx_data  <= rx;
                                    tx_start <= 1'b1;
                                end
                                if (extra != 3'd0)                        mode <= M_EXTRA;
                                else if (step == C_CMD17 && rx == 8'h00)  mode <= M_TOKEN;
                                else begin
                                    cs_n <= 1'b1;
                                    mode <= M_END;
                                end
                            end else if (cnt == 13'd8) state <= S_ERR;    // no answer after waiting 8 bytes
    // (omitted)
                        default: begin                    // M_END: sent 1 byte of 0xFF with CS = 1. Decide the next step
                            cs_n <= 1'b0;
                            mode <= M_CMD;
                            cnt  <= 13'd0;
                            case (step)
                                C_CMD0:   if (r1 == 8'h01) step <= C_CMD8;  else state <= S_ERR;
                                C_CMD8:   if (r1 == 8'h01) step <= C_CMD55; else state <= S_ERR;
                                C_CMD55:  step <= C_ACMD41;
                                C_ACMD41:
                                    if (r1 == 8'h00) step <= C_CMD58;
                                    else if (r1 == 8'h01 && tries != RETRY[11:0]) begin
                                        tries <= tries + 12'd1;
                                        step  <= C_CMD55;
                                    end else state <= S_ERR;
                                C_CMD58:  if (r1 == 8'h00) step <= C_CMD17; else state <= S_ERR;
                                default:  state <= (r1 == 8'h00) ? S_FIN : S_ERR;
                            endcase
                        end
```

- There are 7 `mode`s: `M_DUMMY` (the first 80 clocks), `M_CMD` (the 6 command bytes), `M_RESP` (waiting for R1), `M_EXTRA` (the 4 following bytes),
  `M_TOKEN` (waiting for 0xFE), `M_DATA` (512 + 2 bytes) and `M_END` (1 byte with CS raised)
- ACMD41 is repeated up to 4095 times. One pair of CMD55 and ACMD41 takes 365 µs (simulation), so if it is not done after waiting 1.5 seconds, it becomes an error (calculated value)
- The top level `top.v` (`sim/07-tf-card-spi-top.v`) has the same form as in 15-6. Every time the button (pin 4) is released, it starts again from initialization

The 4 card lines in the constraints file are as follows. MISO gets a pull-up (some cards fail to initialize without one).

```text
IO_LOC "tf_sclk" 36;
IO_PORT "tf_sclk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "tf_mosi" 37;
IO_PORT "tf_mosi" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "tf_cs_n" 38;
IO_PORT "tf_cs_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "tf_miso" 39;
IO_PORT "tf_miso" IO_TYPE=LVCMOS33 PULL_MODE=UP;
```

## Run it

From synthesis to programming it is the same 4 steps as in 8-4 (the `--mspi_as_gpio` of 15-6 is not needed).

```bash
# bash on WSL2
yosys -p "read_verilog top.v sd_read.v spi_byte.v uart_tx.v; synth_gowin -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

Programming (line 4) has **not been run**. Insert a card, open the port on the PC, then press and release the button S2 (pin 4) on the board.

```python
import serial

with serial.Serial("/dev/ttyUSB1", 115200, timeout=5) as port:
    data = port.read(32)
print(len(data), "bytes:", data.hex(" "))
if len(data) == 32:
    print("first 16 bytes:", data[14:30], " end:", data[30:].hex(" "))
```

## Expected waveforms of SCK, MOSI and MISO

The transition times of the simulation are copied. The falling edge of CS for the first command (CMD0) is 0 s.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/logic/07-tf-card-spi.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 CMD0 sent, then R1 = 0x01 after one 0xFF
device: generic
time: 20us/div
start: -20us
signals:
  CS: edges -20us=1 0us=0 162.37us=1
  SCK: edges -20us=0 -18.96us=1 -17.70us=0 -16.44us=1 -15.19us=0 -13.93us=1 -12.67us=0 -11.41us=1 -10.15us=0 -8.89us=1 -7.63us=0 -6.37us=1 -5.11us=0 -3.85us=1 -2.59us=0 -1.33us=1 -0.07us=0 1.33us=1 2.59us=0 3.85us=1 5.11us=0 6.37us=1 7.63us=0 8.89us=1 10.15us=0 11.41us=1 12.67us=0 13.93us=1 15.19us=0 16.44us=1 17.70us=0 18.96us=1 20.22us=0 21.63us=1 22.89us=0 24.15us=1 25.41us=0 26.67us=1 27.93us=0 29.19us=1 30.45us=0 31.70us=1 32.96us=0 34.22us=1 35.48us=0 36.74us=1 38.00us=0 39.26us=1 40.52us=0 41.93us=1 43.19us=0 44.45us=1 45.70us=0 46.96us=1 48.22us=0 49.48us=1 50.74us=0 52.00us=1 53.26us=0 54.52us=1 55.78us=0 57.04us=1 58.30us=0 59.56us=1 60.82us=0 62.22us=1 63.48us=0 64.74us=1 66.00us=0 67.26us=1 68.52us=0 69.78us=1 71.04us=0 72.30us=1 73.56us=0 74.82us=1 76.08us=0 77.34us=1 78.59us=0 79.85us=1 81.11us=0 82.52us=1 83.78us=0 85.04us=1 86.30us=0 87.56us=1 88.82us=0 90.08us=1 91.34us=0 92.59us=1 93.85us=0 95.11us=1 96.37us=0 97.63us=1 98.89us=0 100.15us=1 101.41us=0 102.82us=1 104.08us=0 105.34us=1 106.60us=0 107.85us=1 109.11us=0 110.37us=1 111.63us=0 112.89us=1 114.15us=0 115.41us=1 116.67us=0 117.93us=1 119.19us=0 120.45us=1 121.71us=0 123.11us=1 124.37us=0 125.63us=1 126.89us=0 128.15us=1 129.41us=0 130.67us=1 131.93us=0 133.19us=1 134.45us=0 135.71us=1 136.97us=0 138.23us=1 139.49us=0 140.74us=1 142.00us=0 143.41us=1 144.67us=0 145.93us=1 147.19us=0 148.45us=1 149.71us=0 150.97us=1 152.23us=0 153.49us=1 154.74us=0 156.00us=1 157.26us=0 158.52us=1 159.78us=0 161.04us=1 162.30us=0
  MOSI: edges -20us=1 0.07us=0 2.59us=1 5.11us=0 101.56us=1 104.08us=0 109.11us=1 111.63us=0 114.15us=1 116.67us=0 119.19us=1
  MISO: edges -20us=1 142.00us=0 159.78us=1
cursors: [0us, 142us, 162.37us]
```

</details>

- Left of 0 s are the last 8 of the 80 clocks sent with CS = 1. MOSI stays 1
- On MOSI, the 1 of 0x40 (0100 0000) lasts one bit from 2.59 µs, then the zeros of the argument follow, and from 101.56 µs comes the CRC 0x95 (1001 0101). After that, 0xFF
- After the 7th byte (0xFF), MISO shows **0000 0001 in the 8th byte** (0 for 7 bits from 142.00 µs, and the last bit is 1). This is R1 = 0x01
- X1 is the falling edge of CS, X2 the start of R1 (142.00 µs), and X3 the rising edge of CS (162.37 µs). One period of SCK is 2.52 µs (397 kHz), so nearly 8 of them fit in one division of this figure
- After this, SCK stops while R1 is sent over the UART (86.8 µs)

## Running from batteries

Fig. 3 is the wiring that runs the programmed Tang Nano 9K from 3 AA batteries (4.5 V). The values read go to the PC over the USB serial, so keep the USB connected while the PC reads (thanks to D<sub>1</sub>, the batteries can stay connected too).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/07-tf-card-spi.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 Tang Nano 9K run from 3 AA batteries
board: full
parts:
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  U1: tang-nano-9k @ b10 onboard=TF,S2
  W1:
    type: usb-cable
    from: U1.USB
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - -t32 -- a32 black
```

</details>

- The battery + goes into column 1 (`a1`) and, through the Schottky diode D<sub>1</sub> (1N5819; `c1` is the anode, the cathode on the striped side is `c5`), to
  the top + rail (from `a5`). A red wire runs down from the + rail to the board's `5V` (pin 31, column 27).
  The battery − goes to the top − rail, and the board's `GND` (pin 26, column 32) also goes to the − rail
- **D<sub>1</sub> stops the 5 V of USB from flowing into the batteries when the USB cable and the batteries are connected at the same time** (the same idea as on the VSYS of the Pico 2 in 11-11 of the circuits book).
  The 4.5 V of the batteries drops by about 0.3 V in D<sub>1</sub>, so about 4.2 V reaches `5V` (calculated value). With USB connected, the 5 V of USB is higher, so the board takes its power from USB
- The board is inserted from column 10, leaving columns 1–9 on the left free for the batteries and D<sub>1</sub>. The USB-C cable is needed only for programming (left of the figure)
- The card slot is on the **back** of the board, at the USB-C end (the dashed "TF (back)" in the figure; whether a card can be inserted and removed while the board is on the breadboard has not been checked). The button to press is S2
- **Whether the board runs on power fed into the `5V` pin, and whether the power supplies on the board (3.3 V and others) come up from 4.2 V, has not been checked** (the board's schematic has not been read).
  If it does not run, change to 4 NiMH batteries (4.8 V) or feed it from USB-C
- The only current through the breadboard is the board's current (expected around 100 mA; not measured), which is within the limits of the board (200 mA per hole, 500 mA in all)

## Values to check

Simulation values and calculated values. Not measured on hardware. Read the bytes that arrive at the PC and add them to the table.

| What to look at | Simulation / calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| bytes that arrive at the PC | 32 | |
| R1 of CMD0 | 01 | |
| answer to CMD8 | 01 00 00 01 AA | |
| OCR from CMD58 | C0 FF 80 00 (model value; the leading C0 means "initialization done" and "high capacity") | differs by card |
| data token | FE | |
| end of block 0 | 55 AA | |
| LEDs | pin 10 lights, pin 11 stays off | |
| SCK period | 2518.58 ns (397.05 kHz; 27 MHz ÷ 68) | — (whether it can be measured on the headers is not verified) |
| length of CS = 0 for CMD0 | 162.37 µs (8 bytes) | — |
| from reset until reading ends | 16.46 ms (with a model in which ACMD41 finishes on the 3rd try) | differs by card |
| resources used | LUT4 391, ALU 94, DFF 142, IOB 9 (as nextpnr counts) | — |

Read where it stopped from the bytes that arrived.

| What arrived | Likely cause |
| --- | --- |
| 0 bytes and LED pin 11 | no answer to CMD0. No card inserted, MISO and MOSI swapped, pin numbers |
| `01 05 FF FF FF FF` and LED pin 11 | an old card that does not know CMD8 (out of scope). Checked that a model set up as an old card gives the same sequence |
| stops at 6 bytes, LED pin 11 after 1.5 seconds | ACMD41 does not finish. The repeat limit was exceeded |
| stops before 14 bytes (up to FE) | R1 of CMD17 is not 00, or 0xFE does not come |

How many tries a real card needs for ACMD41 differs by card (the source document says it "can take hundreds of ms, longer for larger cards"). Measure the time until the bytes arrive and add it.

## Verification by simulation

Run with Icarus Verilog 12.0 and Verilator 5.042. Synthesis with Yosys 0.70+16, place-and-route with nextpnr-himbaechel 0.11.1-63, bitstream with gowin_pack (Apicula 0.35.dev3).
The files are `sim/07-tf-card-spi.v`, `sim/07-tf-card-spi-top.v`, `sim/07-tf-card-spi.cst`, and for the test `sim/07-tf-card-spi-model.v` and `sim/07-tf-card-spi-tb.v`.
`spi_byte` is the original of 15-6 (`sim/06-spi-flash-read-spi-byte.v`), and `uart_tx` is the original of 7-1.

The card model is homemade and answers as follows: it stays silent until it has received 74 clocks with CS = 1; it computes CRC7 itself for each command and compares, returning R1 = 0x09 on a mismatch;
ACMD41 advances only when HCS in the argument is 1, and returns 00 on the 3rd try; CMD17 returns 0xFE and 512 bytes after 2 bytes of 0xFF.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | (not stated) | 0 warnings | Agrees |
| CRC7 (the Python formula) | CMD0 = 0x95, CMD8 = 0x87, CMD55 = 0x65, ACMD41 = 0x77, CMD58 = 0xFD, CMD17 = 0x55 | same | Agrees |
| bytes that arrive | 32 bytes (sequence in the table) | 32 bytes, 0 differences. `fin` = 1, `err` = 0 | Agrees |
| commands the model received | 0 CRC7 mismatches | 10 commands (ACMD41 3 times), 0 CRC7 mismatches | Agrees |
| clocks before the first CS = 0 | 80 | 80 | Agrees |
| SCK | 2518.58 ns (397.05 kHz) | same | Agrees |
| start of R1 of CMD0, length of CS = 0 | 142.00 µs, 162.37 µs | same | Agrees |
| until reading ends | 16.46 ms | 16.46 ms | Agrees |
| old-card model (`V1` = 1) | `01 05 FF FF FF FF` with `err` = 1 | same | Agrees |
| nextpnr resources | LUT4 391, ALU 94, DFF 142, IOB 9 | same | Agrees |
| maximum frequency | (not stated) | 130.99 MHz (PASS at 27 MHz; changes with each placement) | — |
| `gowin_pack` | a `.fs` is made | 2,069,320 bytes | Agrees |

The model and the circuit were written by the same person from the same document, so **this test cannot find a misreading of the document.** Until it is checked with a real card, the initialization order is only "written as the document says".
Values not checked: programming the board, and the answers and timing of a real card (both need hardware).

## Sources

Original work.

- SPI-mode commands, initialization order, R1, data token, clock rules: ChaN's [How to Use MMC/SDC](http://elm-chan.org/docs/mmc/mmc_e.html).
  The original specification is the SD Association's Physical Layer Simplified Specification (not read directly for this exercise)
- Pins of the TF card slot (36–39): the [pin diagram](https://github.com/sipeed/sipeed_wiki/blob/main/docs/hardware/zh/tang/Tang-Nano-9K/assets/clip_image010.webp) on Sipeed's wiki and
  `spisdcard` in LiteX's [sipeed_tang_nano_9k.py](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/platforms/sipeed_tang_nano_9k.py)
- Board specifications: Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
