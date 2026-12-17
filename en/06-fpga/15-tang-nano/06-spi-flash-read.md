---
book: fpga
chapter: 15
id: 15-6
title: Reading Data from the SPI Flash — Reading the Configuration Flash from Your Own Circuit
tier: 200
source: 自作
board: BB
device: FPGA
ja: 509b578cbf7eeb3229133624343a8ec6a89278e2
---

# 15-6 Reading Data from the SPI Flash — Reading the Configuration Flash from Your Own Circuit

> [!WARNING]
> **On a real Tang Nano 20K, it has been checked that the circuit in the text reads the flash ID and contents correctly** (2026-12-17, "Results on hardware" below).
> Writing to the flash, the push button and LED, running from batteries, and the 9K have not been checked.
> Fig. 2 and the times are values of a simulation that uses a homemade flash model.

The Tang Nano 20K carries a **64 Mbit (8 MB) SPI flash**. It is the chip named in 8-12 as the place that keeps the bitstream,
and it is connected to pins 59–62 of the FPGA. If your own circuit drives these 4 pins, **you can read the flash as a place to keep data.**
Use it for large tables, pictures and programs that do not fit in the block RAM (828 kbit, 8-2).
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

This exercise reads the **3 ID bytes** of the flash and **16 bytes from address 0x100000**, and sends them to the PC over the board's USB serial (8-26).

The Analog Discovery 3 is not used. The 4 flash lines and the USB serial are wired on the board and are not brought out to the headers. There is no schematic either (no parts connect to the headers).
The wiring diagram shows only the wiring that runs the board from batteries (Fig. 3). The screen figure is drawn from the transition times of the simulation (Fig. 2).

## Flash commands

An SPI flash reads the first byte after CS goes to 0 as a **command**. The command decides how many bytes follow, and setting CS back to 1 ends it.
SPI is mode 0 (7-4). This exercise uses 3 commands.

| Command | Name | The FPGA sends | The flash returns |
| --- | --- | --- | --- |
| 0xAB | Release from power-down | only the 1 command byte | nothing. Wait until it wakes (30 µs (microseconds) in the model of the 9K example) |
| 0x9F | Read ID | the 1 command byte | 3 bytes: manufacturer, type, capacity |
| 0x03 | Read | the command and a 3-byte address (high byte first) | 1 byte at a time from that address. The address advances by 1 until CS goes high |

- The 3 commands have the same numbers that the programming tool openFPGALoader uses for every flash (`FLASH_POWER_UP` = 0xAB and `FLASH_READ` = 0x03 in `spiFlash.cpp`; the ID is 0x9F).
  Where the numbers and the 30 µs come from is Sipeed's example written up in the 9K section (a model of the Puya P25Q32H)
- **Not every 20K carries the same chip.** Sipeed's page says only "64Mbits Flash", and the schematic could not be opened.
  The author's 20K returned the ID 0x0B, 0x40, 0x17, which is XTX's XT25F64B (the same chip as in LiteX's 20K settings).
  On the other hand, the openFPGALoader log of someone who programmed a 20K shows "Winbond W25Q64". The chip may have changed between production runs
- The ID of the W25Q64 is 0xEF, 0x40, 0x17, and this value was put in the model of this exercise. **Only the first byte (the manufacturer) differs.**
  The third byte, 0x17, is the capacity and means 2 to the 23rd power bytes = 8 MB = 64 Mbit. The commands of this exercise are the same for both chips
- 0xAB is sent first because `spimemio_puya.v` in the 9K example wakes the flash before reading. Sending it to a flash that is already awake does no harm.
  How long the 20K's chip takes to wake has not been checked, but this exercise waits 100 µs
- 0x03 is the slow way of reading, and each chip has an upper limit for SCK (not verified). The SCK of this exercise is 6.75 MHz, and the author's 20K was read correctly at that speed

## How it is connected

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/plantuml/06-spi-flash-read.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 flash_read sets the order of the commands and passes each byte read to the UART

rectangle "SPI flash\n64 Mbit" as F #E8F0FE
rectangle "spi_byte\nsend/receive 1 byte" as S #E6F4EA
rectangle "flash_read\n0xAB → 0x9F → 0x03" as C #FFF8E1
rectangle "uart_tx (7-1)\n115 200 bps" as U #E6F4EA
rectangle "PC\n(board's USB serial)" as PC

C --> S : byte to send, start
S --> C : byte read, done
S --> F : SCK (59), MOSI (61)
F --> S : MISO (62)
C --> F : CS (60)
C --> U : byte read
U --> PC : txd (69)
@enduml
```

</details>

- The `spi_master` of 7-4 raises CS after every byte. A flash command **keeps CS at 0 while many bytes follow**, so `spi_byte` was made with CS left outside it
- One UART byte (86.8 µs) is much slower than one SPI byte (1.2 µs). **The master drives the SPI clock, so it can wait without giving the next SCK until the UART is free.**
  With CS at 0, the flash simply waits while SCK is stopped. No buffer is needed

## Verilog

### spi_byte.v — sending and receiving 1 byte

The `spi_master` of 7-4 with `cs_n` and the final state removed. MOSI changes while SCK is 0, and MISO is read just before SCK rises.
The original is `sim/06-spi-flash-read-spi-byte.v`; the copy here has fewer comments and packs the reset lines.

```verilog
// One SPI byte (mode 0, MSB first). The caller holds CS
module spi_byte #(
    parameter HALF = 2                 // half period of SCK (in clocks). 2 gives SCK = clock / 4
) (
    input            clk,
    input            rst,
    input            start,
    input      [7:0] tx_data,
    input            miso,
    output reg       sck,
    output reg       mosi,
    output           busy,
    output reg       done,             // 1 only in the clock when sending ends
    output reg [7:0] rx_data           // the 8 bits read, valid when done
);
    localparam integer W = (HALF > 1) ? $clog2(HALF) : 1;
    localparam [1:0] S_IDLE = 2'd0, S_LOW = 2'd1, S_HIGH = 2'd2;

    reg [1:0]   state;
    reg [W-1:0] cnt;
    reg [2:0]   nbit;
    reg [7:0]   tx_sh;
    reg [7:0]   rx_sh;
    wire        last = (cnt == HALF[W-1:0] - 1'b1);

    assign busy = (state != S_IDLE);

    always @(posedge clk)
        if (rst) begin
            state <= S_IDLE; sck <= 1'b0; mosi <= 1'b1; done <= 1'b0; rx_data <= 8'h00;
            cnt <= {W{1'b0}}; nbit <= 3'd0; tx_sh <= 8'h00; rx_sh <= 8'h00;
        end else begin
            done <= 1'b0;
            case (state)
                S_IDLE:
                    if (start) begin
                        tx_sh <= {tx_data[6:0], 1'b0};
                        mosi  <= tx_data[7];
                        nbit  <= 3'd0;
                        cnt   <= {W{1'b0}};
                        state <= S_LOW;
                    end
                S_LOW:
                    if (last) begin
                        rx_sh <= {rx_sh[6:0], miso};
                        sck   <= 1'b1;
                        cnt   <= {W{1'b0}};
                        state <= S_HIGH;
                    end else
                        cnt <= cnt + 1'b1;
                default:
                    if (last) begin
                        sck <= 1'b0;
                        cnt <= {W{1'b0}};
                        if (nbit == 3'd7) begin
                            rx_data <= rx_sh;
                            done    <= 1'b1;
                            state   <= S_IDLE;
                        end else begin
                            mosi  <= tx_sh[7];
                            tx_sh <= {tx_sh[6:0], 1'b0};
                            nbit  <= nbit + 3'd1;
                            state <= S_LOW;
                        end
                    end else
                        cnt <= cnt + 1'b1;
            endcase
        end
endmodule
```

### flash_read.v — the order of the commands

`phase` holds the command (0 = 0xAB, 1 = 0x9F, 2 = 0x03), and `idx` holds which byte of the command it is. There are 7 states. The full text is in `sim/06-spi-flash-read.v`; only the core is copied here.

```verilog
    // length of each command, and the byte to send
    wire [7:0] len  = (phase == 2'd0) ? 8'd1 : (phase == 2'd1) ? 8'd4 : 8'd4 + N[7:0];
    wire [7:0] hdr  = (phase == 2'd2) ? 8'd4 : 8'd1;  // how many leading bytes are sent by us
    reg  [7:0] txb;
    always @(*)
        if (phase == 2'd0)      txb = 8'hAB;
        else if (phase == 2'd1) txb = (idx == 8'd0) ? 8'h9F : 8'h00;
        else case (idx)
            8'd0:    txb = 8'h03;
            8'd1:    txb = ADDR[23:16];
            8'd2:    txb = ADDR[15:8];
            8'd3:    txb = ADDR[7:0];
            default: txb = 8'h00;
        endcase

    // (reset and the instances of spi_byte and uart_tx are left out)
            case (state)
                S_WAIT:                                   // after power-up, wait until the flash accepts commands
                    if (wcnt == WAIT_CK[WW-1:0]) state <= S_CS;
                    else                         wcnt  <= wcnt + 1'b1;
                S_CS: begin                               // lower CS and start the command
                    cs_n  <= 1'b0;
                    idx   <= 8'd0;
                    state <= S_GO;
                end
                S_GO:                                     // next byte if the UART is free
                    if (!tx_busy && !tx_start) begin
                        sp_start <= 1'b1;
                        state    <= S_BUSY;
                    end
                S_BUSY:
                    if (sp_done) begin
                        if (idx >= hdr) begin             // bytes read go to the PC
                            tx_data  <= sp_rx;
                            tx_start <= 1'b1;
                        end
                        state <= S_SEND;
                    end
                S_SEND:
                    if (idx == len - 8'd1) begin          // end of the command. Raise CS
                        cs_n  <= 1'b1;
                        wcnt  <= {WW{1'b0}};
                        state <= S_GAP;
                    end else begin
                        idx   <= idx + 8'd1;
                        state <= S_GO;
                    end
                S_GAP:                                    // wait with CS high. After 0xAB this is also the wake-up time
                    if (wcnt == GAP_CK[WW-1:0]) begin
                        if (phase == 2'd2) state <= S_FIN;
                        else begin
                            phase <= phase + 2'd1;
                            state <= S_CS;
                        end
                    end else
                        wcnt <= wcnt + 1'b1;
                default:                                  // S_FIN
                    if (!tx_busy && !tx_start) fin <= 1'b1;
            endcase
```

- The `parameter`s are `ADDR` (the address to start reading at, default 0x100000), `N` (the number of bytes to read, default 16), `HALF` (default 2, giving SCK = 27 MHz ÷ 4 = 6.75 MHz),
  `WAIT_CK` (the wait before the first command, 1 ms) and `GAP_CK` (the time CS stays high between commands, 100 µs)
- The values read while sending bytes that only go to the flash (the command and the address) are thrown away. Only the bytes with `idx >= hdr` go to the PC

### top.v and the constraints file

The top level treats the first 15 clocks after power-up and the time button S1 (pin 88, 1 when pressed) is held down as reset, and contains just one `flash_read`
(`top_20k` in `sim/06-spi-flash-read-top-20k.v`). It reads again every time the button is released. When sending ends, the LED (pin 15, lit at 0) lights.
The clock is pin 4, and the USB serial `txd` is pin 69 (8-25, 8-26). The constraints file is `sim/06-spi-flash-read-20k.cst`. The 4 flash lines are as follows.

```text
IO_LOC "flash_clk" 59;
IO_PORT "flash_clk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "flash_cs_n" 60;
IO_PORT "flash_cs_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "flash_mosi" 61;
IO_PORT "flash_mosi" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "flash_miso" 62;
IO_PORT "flash_miso" IO_TYPE=LVCMOS33 PULL_MODE=UP;
```

The numbers are the same as in LiteX's 20K settings (`spiflash` in `sipeed_tang_nano_20k.py`: `clk` 59, `cs_n` 60, `mosi` 61, `miso` 62).
Sipeed's 20K examples had no constraints file that uses the flash pins.
In Apicula's pin table of the GW2AR-18 (QN88) these 4 pins are named MCLK, MCS_N, MO and MI, and **they are the pins of the function by which the FPGA reads its own bitstream from the flash (MSPI)**.
On the 9K the numbers are the same, 59–62 (9K section).

## Run it

```bash
# bash on WSL2
yosys -p "read_verilog top_20k.v flash_read.v spi_byte.v uart_tx.v; synth_gowin -family gw2a -top top_20k -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C --mspi_as_gpio -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

The device names follow "the 4 steps" in 8-25. The only difference from 8-25 is **`--mspi_as_gpio`** on line 3. It tells the tools to use the 4 MSPI pins as ordinary inputs and outputs.

- Apicula describes it as "Configure MSPI pins as GPIO" and "**Warning: This disables MSPI programming functionality**".
  Because the MSPI function stops, **the FPGA cannot boot itself from this flash while this circuit is running**
- The GW2AR-18 has no flash inside the FPGA. Sipeed's page also says the firmware is kept in the external flash. The bitstream sits at the start of this flash.
  LiteX's 20K settings set `use_mspi_as_gpio` to 1 and use this flash (whether the board still boots from this flash as usual is not verified)
- After a circuit built with `--mspi_as_gpio` was written to SRAM, the next programming over USB (JTAG) worked as usual (the author's 20K). While trying things, write to SRAM (line 4; turning the power off restores the board)
- Place-and-route accepted pins 59–62 and the `.fs` was made even without `--mspi_as_gpio`. The files with and without it have the same size and differ in 14 bytes.
  **On the author's 20K, the `.fs` without it also read the flash correctly.** Keep the option anyway: this was tried on one board only, and no guarantee that it can be left out has been found

On the PC, open the port first, then press and release button S1 on the board (the circuit sends only once after reset).

```python
import serial

with serial.Serial("/dev/ttyUSB1", 115200, timeout=10) as port:
    data = port.read(19)                 # 3 ID bytes + 16 bytes of content
print("ID:", data[:3].hex(" "))
print("0x100000:", data[3:].hex(" "), data[3:])
```

### Putting data in

Addresses with nothing written return 0xFF. On the author's 20K, the first 907 kB or so held the factory circuit and program, and everything above was 0xFF.
0x100000 is above that, so reading it before writing gives 16 times 0xFF. **0xFF also appears when the line is broken, so this alone does not prove that the flash was read** ("Results on hardware" below).

To put something to read, write a file from the PC to an address in the middle of the flash.
The `--help` of openFPGALoader lists `-o` (`--offset`, "Start address (in bytes) for read/write into non volatile memory"), which sets the address, and
`--external-flash`.

```bash
# bash on WSL2
printf 'Hello, Tang 20K!' > data.bin
openFPGALoader -b tangnano20k --external-flash -o 0x100000 data.bin
```

**Not run.** Whether this command can write to address 0x100000 of the Tang Nano 20K's flash has not been checked. Which way writes the 20K's flash (`-f` or `--external-flash`) is also unverified, as in 8-12.
0x100000 (the 1 MB mark) was chosen so that it does not overlap the 20K's bitstream (about 577 kB, 8-12) even if that sits at the start.

## Expected waveforms of SCK, MOSI and MISO

The transition times of the simulation are copied. The falling edge of CS for the 0x9F command is 0 s; the figure shows the 1 command byte and the first byte that comes back.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/logic/06-spi-flash-read.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Send 0x9F and 0xEF returns in 8 clocks (model)
device: generic
time: 300ns/div
start: -300ns
signals:
  CS: edges -300ns=1 0ns=0
  SCK: edges -300ns=0 148ns=1 222ns=0 296ns=1 370ns=0 444ns=1 519ns=0 593ns=1 667ns=0 741ns=1 815ns=0 889ns=1 963ns=0 1037ns=1 1111ns=0 1185ns=1 1259ns=0 1482ns=1 1556ns=0 1630ns=1 1704ns=0 1778ns=1 1852ns=0 1926ns=1 2000ns=0 2074ns=1 2148ns=0 2222ns=1 2296ns=0 2370ns=1 2445ns=0 2519ns=1 2593ns=0
  MOSI: edges -300ns=1 222ns=0 519ns=1 1407ns=0
  MISO: edges -300ns=1 1852ns=0 2000ns=1 2593ns=0
cursors: [148ns, 296ns]
```

</details>

- MOSI sends 0x9F = 1001 1111 from the top bit. At the rising edges of SCK (from 148 ns, every 148 ns) it reads 1, 0, 0, 1, 1, 1, 1, 1
- MISO is 0xEF = 1110 1111 in the 8 clocks of the second byte (the value of the 20K model). The flash puts out the next bit on the falling edge of SCK, and the FPGA reads it just before the next rising edge.
  The falling edge at 2593 ns is the leading 0 of the second ID byte (0x40)
- Between the first and second bytes (1259 ns to 1482 ns), SCK stays low 3 clocks longer. This is the time until `flash_read` asks for the next byte
- X1 to X2 is one period of SCK, 148 ns (6.75 MHz)
- After this, SCK stops for the 86.8 µs in which 0xEF is sent over the UART. That does not fit in the window of the figure (3 µs)

## Running from batteries

Fig. 3 is the wiring that runs the programmed Tang Nano 20K from 3 AA batteries (4.5 V). The values read go to the PC over the USB serial, so keep the USB connected while the PC reads (thanks to D<sub>1</sub>, the batteries can stay connected too).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/06-spi-flash-read-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 Tang Nano 20K run from 3 AA batteries
board: full
parts:
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  U1: tang-nano-20k @ b10 onboard=S1,LED
  W1:
    type: usb-cable
    from: U1.USB
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
```

</details>

- The battery + goes into column 1 (`a1`) and, through the Schottky diode D<sub>1</sub> (1N5819; `c1` is the anode, the cathode on the striped side is `c5`), to
  the top + rail (from `a5`). A red wire runs down from the + rail to the board's `5V` (position 40, column 10).
  The battery − goes to the top − rail, and the board's `GND` (position 39, column 11) also goes to the − rail
- **D<sub>1</sub> stops the 5 V of USB from flowing into the batteries when the USB cable and the batteries are connected at the same time** (the same idea as on the VSYS of the Pico 2 in 11-11 of the circuits book).
  The 4.5 V of the batteries drops by about 0.3 V in D<sub>1</sub>, so about 4.2 V reaches `5V` (calculated value). With USB connected, the 5 V of USB is higher, so the board takes its power from USB
- The board is inserted from column 10, leaving columns 1–9 on the left free for the batteries and D<sub>1</sub>. The USB-C cable is needed only for programming (left of the figure)
- Of the parts on the board, only S1 (the button that reads again) and the LEDs (pin 15 is the leftmost one) are drawn
- **Whether the board runs on power fed into the `5V` pin, and whether the power supplies on the board (3.3 V and others) come up from 4.2 V, has not been checked** (8-3).
  If it does not run, change to 4 NiMH batteries (4.8 V) or feed it from USB-C
- The only current through the breadboard is the board's current (expected around 100 mA; not measured), which is within the limits of the breadboard (200 mA per hole, 500 mA in all)

### Building it with the Tang Nano 9K

<details><summary>9K flash, pin table, top level and constraints, commands and results, wiring diagram (Fig. 4)</summary>

The Tang Nano 9K (8-2) carries a **32 Mbit (4 MB) SPI flash**. It is connected to the same pins 59–62 as on the 20K, and `flash_read` and `spi_byte` do not change by a single line.
Only the top level and the constraints file change (`top` in `sim/06-spi-flash-read-top.v` and `sim/06-spi-flash-read.cst`).

| Signal | 20K pin | 9K pin |
| --- | --- | --- |
| `flash_clk`, `flash_cs_n`, `flash_mosi`, `flash_miso` | 59, 60, 61, 62 | 59, 60, 61, 62 (same) |
| `clk` (the board's 27 MHz) | 4 | 52 |
| button that reads again | 88 (`btn`; 1 when pressed) | 4 (`rst_n`; 0 when pressed) |
| `txd` (the board's USB serial; txd in Fig. 1) | 69 | 17 |
| LED for "sending done" (`fin_n`; lit at 0) | 15 | 10 |

- The part number of the 9K's flash is also **not verified**. Sipeed's page gives no part number, and the name of Sipeed's example (`picotiny/sim/P25Q32H.v` in TangNano-9K-example, a model of the Puya P25Q32H) is the only clue.
  The command numbers and the 30 µs to wake come from `RES`, `RDID`, `READ1X` and `tRES1` of this model
- In the same model, the 3 ID bytes are 0x85, 0x60, 0x16. The capacity 0x16 means 2 to the 22nd power bytes = 4 MB = 32 Mbit. The 9K test put this ID and the 16 characters `Hello, Tang 9K!` plus a newline in the model
- The 9K pin numbers are the same as in Sipeed's example (`flash_clk`, `flash_csb`, `flash_mosi`, `flash_miso` in `picotiny/project/picotiny.cst`).
  Gowin's pin table (UG803) also names them MCLK, MCS_N, MO and MI
- The 9K's block RAM is 468 kbit (8-11)

The 9K top level makes the reset `(por != 4'd15) || !rst_n` (because its button gives 0 when pressed). Everything else is the same as `top_20k`. The 9K constraints file is as follows.

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "flash_clk" 59;
IO_PORT "flash_clk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "flash_cs_n" 60;
IO_PORT "flash_cs_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "flash_mosi" 61;
IO_PORT "flash_mosi" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "flash_miso" 62;
IO_PORT "flash_miso" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "txd" 17;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "fin_n" 10;
IO_PORT "fin_n" PULL_MODE=UP DRIVE=8;
```

For the 9K, type the steps from synthesis to programming with the device names changed.

```bash
# bash on WSL2
yosys -p "read_verilog top.v flash_read.v spi_byte.v uart_tx.v; synth_gowin -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C --mspi_as_gpio -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

- The GW1NR-9 also has a flash inside the FPGA (Gowin's datasheet DS117). The board table of openFPGALoader also lists the Tang Nano 9K as "Flash: IF/EF" (internal and external).
  If the bitstream goes to the internal one, the whole external 32 Mbit should be usable for data, but which one gets written is **not verified**, as in 8-12
- On the 9K too, the `.fs` was made without `--mspi_as_gpio`; the files with and without it have the same size (2,069,362 bytes) and differ in 8 bytes
- The resources used are the same as on the 20K: LUT4 226, ALU 62, DFF 101, IOB 8 (as nextpnr counts). The maximum frequency is 110.12 MHz (PASS at 27 MHz)
- Write the data with `printf 'Hello, Tang 9K!\n' > data.bin` and `openFPGALoader -b tangnano9k --external-flash -o 0x100000 data.bin` (**not run**).
  It does not overlap the 9K's bitstream (about 258 kB, 8-12) either
- The answer to the 9K's ID command is 0x85 = 1000 0101 in the model (the shape of MISO in Fig. 2 differs from the 20K)

Fig. 4 is the wiring that runs the 9K from batteries.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/06-spi-flash-read-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 Tang Nano 9K run from 3 AA batteries
board: full
parts:
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  U1: tang-nano-9k @ b10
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
  the top + rail (from `a5`). A red wire runs down from the + rail to the board's `5V` (position 31, column 27).
  The battery − goes to the top − rail, and the board's `GND` (position 26, column 32) also goes to the − rail
- **D<sub>1</sub> stops the 5 V of USB from flowing into the batteries when the USB cable and the batteries are connected at the same time** (the same idea as on the VSYS of the Pico 2 in 11-11 of the circuits book).
  The 4.5 V of the batteries drops by about 0.3 V in D<sub>1</sub>, so about 4.2 V reaches `5V` (calculated value). With USB connected, the 5 V of USB is higher, so the board takes its power from USB
- The board is inserted from column 10, leaving columns 1–9 on the left free for the batteries and D<sub>1</sub>. The USB-C cable is needed only for programming (left of the figure)
- **Whether the board runs on power fed into the `5V` pin, and whether the power supplies on the board (3.3 V and others) come up from 4.2 V, has not been checked** (the board's schematic has not been read).
  If it does not run, change to 4 NiMH batteries (4.8 V) or feed it from USB-C
- The only current through the breadboard is the board's current (expected around 100 mA; not measured), which is within the limits of the breadboard (200 mA per hole, 500 mA in all)

</details>

## Values to check

Simulation values, with the values read on hardware from inside the FPGA beside them (2026-12-17, "Results on hardware" below).

| What to look at | Simulation | Hardware (20K) |
| --- | --- | --- |
| bytes that arrive at the PC | 19 | 19 |
| 3 ID bytes | EF 40 17 (the W25Q64 value put in the model) | 0B 40 17 (XT25F64B; a different chip gives a different first byte) |
| 16 bytes from 0x100000 | `Hello, Tang 20K!` (the value put in the model) | 16 times FF (nothing is written at this address) |
| SCK period | 148.15 ns (6.750 MHz) | 4 clocks (the same if the clock is 27 MHz) |
| from 0xAB to the next command | 100.1 µs | — |
| length of CS = 0 for the read command | 1.33 ms (16 bytes, including waits for 15 UART bytes) | — |
| from reset until sending ends | 2.81 ms | — |
| resources used | LUT4 226, ALU 62, DFF 101, IOB 8 (as nextpnr counts) | — |

If the ID is FF FF FF or 00 00 00, the flash is not answering. Suspect, in this order, the pin numbers, MISO and MOSI swapped, and a missing `--mspi_as_gpio`.
If the third ID byte is not 0x17, the chip is not 64 Mbit (check how to read the third byte in the chip's datasheet).

## Results on hardware

On 2026-12-17 the automatic hardware test ([`tests/fpga-hw/`](../../../tests/fpga-hw/README.md), `npm run fpga:hw -- 15-6`) was run on a Tang Nano 20K and passed all 3 times.
It needs no external parts and does not write to the flash. The expected values are what openFPGALoader on the PC read beforehand from the same addresses. That read goes by another path (JTAG) that does not use `flash_read`, so it does not share the same mistakes.

The `top_20k` of the text and 6 copies of `flash_read` with only `ADDR` and `N` changed were placed side by side and run one at a time.

| Address read | Bytes | Circuit in the text | Circuit with a broken address |
| --- | --- | --- | --- |
| 0x100000 (default of the text) | 16 | matched (all FF) | **matched anyway** |
| 0x000000 | 251 | matched (22 times FF, then the head of a bitstream, `A5 C3`) | matched anyway |
| 0x03C5A6, 0x0C3A59 | 251 each | matched | **wrong** |
| 0x13C5A6, 0x23C5A6, 0x43C5A6 | 16 each | matched (all FF) | matched anyway |

The broken circuit sends the lowest byte of the address in place of the highest byte.

- **Reading addresses that hold nothing but 0xFF does not find address mistakes.** With only the default address of the text, the answer stays FF whichever of the 23 address bits is stuck at 0 or 1, so not one of those faults is found
- Adding the two lower addresses finds mistakes in bits 0–19. The three addresses such as `0x13C5A6` are ones where **FF should come back**. If one of the top 3 bits (20–22) were lost, the contents of 0x03C5A6 would show instead
- The commands sent to the pins were 0xAB, 0x9F and 0x03, 7 times each, and no others. All 8 MB of the flash were read before and after the test and compared, and not one byte had changed

Not checked: writing to the flash, the upper limit when SCK is made faster, waking a sleeping flash with 0xAB (openFPGALoader reads it before the test, so it is awake from the start), the push button and LED, batteries, and the 9K.

## Verification by simulation

Run with Icarus Verilog 12.0 and Verilator 5.042. Synthesis with Yosys 0.70+16, place-and-route with nextpnr-himbaechel 0.11.1-179, bitstream with gowin_pack (Apicula 0.37.dev29).
The files are `sim/06-spi-flash-read-spi-byte.v` and `sim/06-spi-flash-read.v`, for the 20K `sim/06-spi-flash-read-top-20k.v` and `sim/06-spi-flash-read-20k.cst`,
for the 9K `sim/06-spi-flash-read-top.v` and `sim/06-spi-flash-read.cst`. The test uses `sim/06-spi-flash-read-model.v` (a homemade flash model that wakes on 0xAB and answers 0x9F and 0x03; the ID and the content are `parameter`s) and
`sim/06-spi-flash-read-20k-tb.v` and `sim/06-spi-flash-read-tb.v` (receive the UART in place of the PC and compare with the expected 19 bytes; 20K and 9K).
`uart_tx` is the original of 7-1 (`06-fpga/07-serial/sim/01-uart-tx.v`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`top_20k`, `-Wall`) | (not stated) | 0 warnings (checked with `DECLFILENAME` off) | Agrees |
| bytes that arrive on the 20K | 19 bytes: EF 40 17 and `Hello, Tang 20K!` | 19 bytes, 0 differences | Agrees |
| commands the 20K model received | 0xAB, 0x9F, 0x03 once each | once each, 0 other commands | Agrees |
| SCK | 148.15 ns (6.750 MHz) | same (20K and 9K) | Agrees |
| wait after 0xAB | 100.1 µs | 100.1 µs | Agrees |
| CS = 0 for the read | 1.33 ms | 1.33 ms | Agrees |
| until sending ends | 2.81 ms | 2.81 ms (20K and 9K) | Agrees |
| MISO transitions in Fig. 2 | 1852 ns, 2000 ns, 2593 ns | copied from the VCD of the 20K test | Agrees |
| 20K synthesis (`-family gw2a`) | (not stated) | LUT 164, MUX2_LUT 54, ALU 50, DFF 101 (DFF 9, DFFE 4, DFFR 3, DFFRE 74, DFFSE 11) | — |
| 20K nextpnr (`GW2AR-LV18QN88C8/I7`) | LUT4 226, ALU 62, DFF 101, IOB 8 | same (LUT4 226 / 20,736, IOB 8 / 66) | Agrees |
| 20K maximum frequency | (not stated) | 234.96 MHz (PASS at 27 MHz; changes with each placement) | — |
| 20K `gowin_pack --mspi_as_gpio` | a `.fs` is made, 14 bytes differ from the one without | 4,618,824 bytes, 14 bytes differ | Agrees |
| bytes that arrive on the 9K | 19 bytes: 85 60 16 and `Hello, Tang 9K!\n` | 19 bytes, 0 differences | Agrees |
| commands the 9K model received | 0xAB, 0x9F, 0x03 once each | once each, 0 other commands | Agrees |
| 9K nextpnr resources | LUT4 226, ALU 62, DFF 101, IOB 8 | same | Agrees |
| 9K maximum frequency | 110.12 MHz | 110.12 MHz (PASS at 27 MHz; changes with each placement) | Agrees |
| 9K `gowin_pack --mspi_as_gpio` | a `.fs` is made, 8 bytes differ from the one without | 2,069,362 bytes, 8 bytes differ | Agrees |

The model is homemade and does not look at the timing rules of the real flash (minimum time CS stays high, SCK upper limit, output delay).
The real ID and contents were checked in "Results on hardware". Not checked: the command for writing data to the flash, and the 9K on hardware.

## Sources

Original work. `spi_byte` is based on the `spi_master` of 7-4.

- 20K flash capacity (64 Mbit) and that it is the external flash: Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- 20K flash pins (59–62) and `use_mspi_as_gpio`: LiteX's [sipeed_tang_nano_20k.py (platforms)](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/platforms/sipeed_tang_nano_20k.py);
  chip name (XT25F64B): [sipeed_tang_nano_20k.py (targets)](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/targets/sipeed_tang_nano_20k.py).
  Pin names (MCLK, MCS_N, MO, MI): Apicula's data for the GW2A-18C (`pinout` in `apycula/GW2A-18C.msgpack.xz`, as installed in the local OSS CAD Suite)
- Chip name read on a 20K (Winbond W25Q64): the log of someone who programmed a 20K ([INSTALLATION_LINUX.md of MiSTeryNano](https://github.com/MiSTle-Dev/MiSTeryNano/blob/main/INSTALLATION_LINUX.md)).
  Name of the chip with ID 0x0B, 0x40, 0x17: flashrom's [flashchips.h](https://github.com/flashrom/flashrom/blob/main/include/flashchips.h) (`XTX_ID`, `XTX_XT25F64B`).
  ID of the W25Q64 and command numbers: openFPGALoader's [spiFlashdb.hpp](https://github.com/trabucayre/openFPGALoader/blob/master/src/spiFlashdb.hpp) and [spiFlash.cpp](https://github.com/trabucayre/openFPGALoader/blob/master/src/spiFlash.cpp)
- 9K flash pins (59–62): Sipeed's [picotiny.cst of TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example/blob/main/picotiny/project/picotiny.cst);
  pin names (MCLK, MCS_N, MO, MI): Gowin's [UG803 (pin table of the GW1NR-9)](https://cdn.gowinsemi.com.cn/UG803E.pdf)
- Commands (0xAB, 0x9F, 0x03), the 9K ID values, and the 30 µs to wake: [P25Q32H.v](https://github.com/sipeed/TangNano-9K-example/blob/main/picotiny/sim/P25Q32H.v) (a model of the Puya flash) and
  [spimemio_puya.v](https://github.com/sipeed/TangNano-9K-example/blob/main/picotiny/hw/spimemio_puya.v) of the same example
- `--mspi_as_gpio`: [gowin_pack](https://github.com/YosysHQ/apicula/wiki/gowin_pack) on the Apicula wiki
- 9K internal flash: Gowin's [DS117 (datasheet of the GW1NR)](https://cdn.gowinsemi.com.cn/DS117E.pdf);
  board table: [boards.yml](https://github.com/trabucayre/openFPGALoader/blob/master/doc/boards.yml) of openFPGALoader
- 9K flash capacity (32 Mbit): Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
