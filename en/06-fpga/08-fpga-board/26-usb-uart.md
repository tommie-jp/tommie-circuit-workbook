---
book: fpga
chapter: 8
id: 8-26
title: Talking to the PC over the board's USB serial — the echo of 7-7 at 27 MHz and 115 200 bps
tier: 100
source: 自作
board: BB
device: FPGA
ja: f721f6c6b804a0034ae2e7a741511cd2c1748ad9
---

# 8-26 Talking to the PC over the board's USB serial — the echo of 7-7 at 27 MHz and 115 200 bps

> [!WARNING]
> **On hardware, only the echo on the Tang Nano 20K has been checked.** On 2026-12-15 it was loaded into the SRAM of the 20K, and all 256 characters sent from the PC came back without pressing S1.
> The measurement with the AD3 and programming the 9K have not been done.
> The "Values to check" are simulation values and calculated values.

Besides programming, the USB-C of the Tang Nano 20K also serves as a **USB serial** port. The programming chip on the board (BL616) shows the PC a serial port,
and its other end is connected to FPGA pins 69 and 70. **Without adding a UART adapter cable or a jumper wire, the FPGA circuit can exchange characters with the PC.**
To build it with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

This exercise puts the echo-back of 7-7 (`echo_top`) on the board without changing the Verilog. Only two `parameter` values change:
the clock to 27 MHz and the baud rate to **115 200 bps**. Characters typed in a terminal on the PC pass through the FPGA and come back to the screen.

The projects of 12-5 and 12-6 take instructions from the PC and send results over this USB serial. This is their foundation.

## How it connects

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/26-usb-uart.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 PC terminal → USB serial → echo_top → USB serial → PC terminal

rectangle "PC terminal\n115 200 bps, 8N1" as PC
rectangle "Board USB serial\n(BL616)" as USB #E8F0FE
rectangle "echo_top (7-7)\nCLK_HZ = 27 000 000\nBAUD = 115 200" as E #FFF8E1
rectangle "Pin 15\nboard LED (lit by 0)" as LED
rectangle "IO73, IO74\nbreadboard → AD3" as MON

PC --> USB : USB-C
USB --> E : rxd (pin 70)
E --> USB : txd (pin 69)
E --> LED : err inverted (err_n)
E --> MON : copies of rxd and txd
@enduml
```

</details>

- Pins 69 and 70 are connected to the USB serial on the board and do not appear on the header. So **copies** of the same signals go to IO73 and IO74 (header positions 01 and 02), where the AD3 reads them
- Directions are written as seen from the FPGA. `rxd` (pin 70) is the line from the PC, and `txd` (pin 69) the line to the PC

## Verilog

`echo_top.v`, `uart_tx.v` and `uart_rx.v` are the ones from 7-7, 7-1 and 7-2 as they are (not copied here). The top level `top.v` and the wrapper `top20k.v` for the 20K button are new.
`top.v` is the same for the 9K and the 20K, and the pins are set by the constraints file.

```verilog
// Top level that uses the echo_top of 7-7 with the values for 27 MHz and 115 200 bps (same for 9K and 20K. Pins are set by the constraints file)
module top (
    input  clk,        // The board's 27 MHz (pin 4 on the 20K, pin 52 on the 9K)
    input  rst_n,      // Reset by 0 (on the 20K the wrapper inverts the button and passes it)
    input  rxd,        // PC → FPGA (the board's USB serial. Pin 70 on the 20K, pin 18 on the 9K)
    output txd,        // FPGA → PC (pin 69 on the 20K, pin 17 on the 9K)
    output err_n,      // Board LED (lit by 0. Pin 15 on the 20K, pin 10 on the 9K). Stays lit after an overrun or a framing error
    output rxd_mon,    // Copy of rxd (IO73 on the 20K, IO38 on the 9K). Out to the breadboard, read by the AD3
    output txd_mon     // Copy of txd (IO74 on the 20K, IO37 on the 9K)
);
    wire err;
    wire smp;          // the time the receiver read the line (7-2). Not used in this exercise

    // For the first 8 clocks after programming, reset even if the button is not pressed (2-18).
    // Without this the state of uart_rx starts from a value that is no state, and on hardware it kept sending 0x00
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk) if (!por[3]) por <= por + 1'b1;
    wire rst = !rst_n || !por[3];

    echo_top #(.CLK_HZ(27_000_000), .BAUD(115_200)) u (
        .clk(clk), .rst(rst), .rxd(rxd), .txd(txd), .smp(smp), .err(err));

    assign err_n   = ~err;
    assign rxd_mon = rxd;
    assign txd_mon = txd;

    wire unused = smp;
endmodule
```

The 20K button reads 1 when pressed, so `top` is wrapped in `top20k` (`sim/26-usb-uart-20k.v`), which inverts the button and passes it to `rst_n` (8-25).

```verilog
// Wrapper that puts the top of 8-26 on the Tang Nano 20K. The 20K button reads 1 when pressed, so it is inverted and passed to rst_n (8-25)
module top20k (
    input  clk,        // pin 4. The board's 27 MHz
    input  btn,        // pin 88. Board push button S1 (1 when pressed)
    input  rxd,        // pin 70. PC → FPGA (the board's USB serial)
    output txd,        // pin 69. FPGA → PC
    output err_n,      // pin 15. Board LED (lit by 0)
    output rxd_mon,    // pin 73 (header position 01). Copy of rxd
    output txd_mon     // pin 74 (header position 02). Copy of txd
);
    top u (.clk(clk), .rst_n(~btn), .rxd(rxd), .txd(txd), .err_n(err_n),
           .rxd_mon(rxd_mon), .txd_mon(txd_mon));
endmodule
```

The constraints file `top.cst` (stored as `sim/26-usb-uart-20k.cst`).

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "rxd" 70;
IO_PORT "rxd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "txd" 69;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "err_n" 15;
IO_PORT "err_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "rxd_mon" 73;
IO_PORT "rxd_mon" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "txd_mon" 74;
IO_PORT "txd_mon" IO_TYPE=LVCMOS33 DRIVE=8;
```

Pins 69 and 70 are the same numbers as in the Sipeed example (`uart/src/top.cst` of TangNano-20K-example) (8-25). The lint (`verilator --lint-only -Wall`) gives 0 warnings.

## How many clocks is one bit

27 MHz divided by 115 200 bps is 234.375, which does not divide evenly. The transmitter and the receiver round differently, so **the two baud rates are not the same.**

| Where | How it counts | Clocks per bit | Baud rate | Difference from 115 200 bps |
| --- | --- | --- | --- | --- |
| Transmitter (7-1) | 27 000 000 ÷ 115 200 rounded to the nearest | 234 | 115 385 bps | +0.16 % |
| Receiver (7-2) | the 16× tick 27 000 000 ÷ (115 200 × 16) = 14.65 rounded to 15, 16 ticks per bit | 240 | 112 500 bps | −2.34 % |

- The receiver realigns at the head of each character (the start bit), so even at −2.34 % the read times stay within the bits for 10 bits (7-6)
- But the margin is lopsided. If the PC drifts to the fast side, the difference from the slow receiver grows. In simulation, with 2 bits of gap between characters,
  all 256 characters came back in the range **109 000 to 118 000 bps (−5.4 % to +2.4 %)**
- When sending continuously with no gap, the upper boundary is set by the transmit speed. If the PC is faster than 115 385 bps, the echo cannot keep up and drops characters (7-7).
  In simulation, 256 characters came back up to 115 500 bps, and characters were dropped at 116 000 bps

## Run it

From synthesis to programming, the same 4 steps as 8-4, with the device names as in "How to type the 4 steps" of 8-25.

```bash
# bash on WSL2
yosys -p "read_verilog top20k.v top.v echo_top.v uart_tx.v uart_rx.v; synth_gowin -family gw2a -top top20k -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

After programming (the 4th command), open a terminal on the PC.

```bash
# bash on WSL2
python3 -m serial.tools.miniterm /dev/ttyUSB1 115200
```

- `miniterm` is the terminal included in Python's pyserial. It sends typed characters as they are and shows received characters on screen. Quit with Ctrl+]
- The USB serial chip of the 20K is a BL616, which the PC sees as the 2 ports of an FT2232 (`0403:6010`). On Linux, `/dev/ttyUSB0` is programming (JTAG) and **`/dev/ttyUSB1` is the FPGA UART**, with the by-id name `usb-SIPEED_USB_Debugger_…-if01-port0` (checked on WSL2 on 2026-12-12. How to find it is in step 3 of 8-3). On Windows it becomes `COM3` or similar. On 2026-12-15, 256 characters (0x00–0xFF) sent to the 20K 32 at a time all came back
- If the typed characters appear on screen, the round trip PC → FPGA → PC works. `miniterm` does not show typed characters itself, so the characters you see are the ones the FPGA returned
- While push button S1 (pin 88) is held, the circuit is in reset and no characters come back
- **The 20K's USB serial (BL616) drops characters when sending and receiving at the same time.** Even with the inside of the FPGA reduced to one wire (`txd = rxd`), sending 80 characters or more at once returned only 65 ("sending and receiving at the same time drops characters" in the [side note of this exercise (in Japanese)](../../../06-fpga/08-fpga-board/26-uart-limit/README.md), 2026-12-12). When trying the echo, send at most 64 characters at a time

## Schematic

The connection is the same as in 8-3. DIO0 reads IO73 (the copy of `rxd`) and DIO1 reads IO74 (the copy of `txd`).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/26-usb-uart-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 AD3 DIO0, DIO1 read copies of rxd, txd (IO73, IO74)
parts:
  AD:
    type: device
    at: 4,4
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-20k 8,6
  G1: ground 5.5,5
  G2: ground 10.5,5
wires:
  - AD.DIO0 -- U1.IO73
  - AD.DIO1 -- U1.IO74
  - AD.GND -| 5.5,5
  - U1.GND39 -| 10.5,5
```

</details>

- IO73 and IO74 are 3.3 V pins. All header pins of the 20K are 3.3 V (8-2)

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | The FPGA board. Power, programming and USB serial from USB-C |
| — | Breadboard (half, 30 columns) | 1 | The board covers columns 10 to 29, and the batteries and D<sub>1</sub> go in columns 1 to 9 on the left |
| — | Jumper wires | 8 | 3 for GND, 2 for DIO, 3 for the battery + |
| — | USB-C cable (one that carries data) | 1 | The PC and the board. Programming and USB serial |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC (8-3). Not used in this exercise |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries |
| AD | Analog Discovery 3 | 1 | Logic reads IO73 and IO74 |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V, because 5 V on an FPGA pin destroys it (0-3).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/26-usb-uart-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 As in 8-3, IO73 (i10) to DIO0, IO74 (i11) to DIO1
board: half
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t30 -- -b30 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- i10 green
  - AD.DIO1 -- i11 yellow
```

</details>

- The placement and the wire colors are the same as Fig. 2 of 8-3 (`@ b10`). The two copies go to header positions 01 and 02 (IO73, IO74. Columns 10 and 11 of the lower row)
- The battery wiring is the same as in 8-3 (D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time. Whether it runs on power fed into `5V` is not verified).
  **This exercise exchanges characters with the PC over USB-C, so do not disconnect the USB-C cable.** The batteries are only for placing the programmed echo away from the PC, and then no characters can be exchanged

The signals are 115 200 bps (the narrowest pulse is 8.7 µs (microseconds)), within the range of the breadboard (3 MHz or below).

### Building it with the Tang Nano 9K

<details><summary>9K schematic, wiring diagram, pin table, constraints, commands and results (Fig. 5, Fig. 6)</summary>

On the 9K (8-2) too, USB-C also serves as the USB serial. The programming chip is a BL702, and its other end is connected to FPGA pins 17 and 18.
The placement is the same as in "Building it with the Tang Nano 9K" of 8-3 (`@ b10` on a full breadboard), and the two copies go to IO38, IO37 (positions 01 and 02).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/26-usb-uart-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 5 AD3 DIO0, DIO1 read copies of rxd, txd (IO38, IO37)
parts:
  AD:
    type: device
    at: 1,3.8
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-9k 8,6
  G1: ground 3.5,4.8
  G2: ground 10.5,9
wires:
  - AD.DIO0 -| 5,3.24
  - U1.IO38 |- 5,3.24
  - AD.DIO1 -| 5.5,3.48
  - U1.IO37 |- 5.5,3.48
  - AD.GND -| 3.5,4.8
  - U1.GND -| 10.5,9
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/26-usb-uart-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 6 With the 9K, IO38 (j10) to DIO0, IO37 (j11) to DIO1
board: full
parts:
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t39 -- -b39 black
  - AD.GND -- -b14 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
```

</details>

| Signal | 20K | 9K |
| --- | --- | --- |
| Clock `clk` (27 MHz) | pin 4 | pin 52 |
| Button (S1) | pin 88 (`btn`, 1 when pressed. Inverted by the wrapper and passed to `rst_n`) | pin 4 (`rst_n`, 0 when pressed. `top` is the top level) |
| `rxd` (PC → FPGA) | pin 70 | pin 18 |
| `txd` (FPGA → PC) | pin 69 | pin 17 |
| `err_n` (board LED) | pin 15 | pin 10 |
| `rxd_mon` (to DIO0) | pin 73 (header position 01) | pin 38 (header position 01) |
| `txd_mon` (to DIO1) | pin 74 (header position 02) | pin 37 (header position 02) |

The 9K constraints file `sim/26-usb-uart.cst`. Pins 17 and 18 are the same numbers as in the Sipeed example (`uart/src/top.cst` of TangNano-9K-example).

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "rxd" 18;
IO_PORT "rxd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "txd" 17;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "err_n" 10;
IO_PORT "err_n" PULL_MODE=UP DRIVE=8;
IO_LOC "rxd_mon" 38;
IO_PORT "rxd_mon" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "txd_mon" 37;
IO_PORT "txd_mon" IO_TYPE=LVCMOS33 DRIVE=8;
```

The 4 steps for the 9K (programming not run):

```bash
# bash on WSL2
yosys -p "read_verilog top.v echo_top.v uart_tx.v uart_rx.v; synth_gowin -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

- The amount used is LUT4 120, ALU 38, DFF 79, IOB 7 (as nextpnr counts), and the estimated maximum clock frequency is 192.72 MHz (PASS at 27 MHz). The `.fs` is 2,069,320 bytes
- The port name varies with the PC (`/dev/ttyUSB0`, `/dev/ttyUSB1`, or `COM3` and so on on Windows). The 9K also shows two ports, one for programming and one for serial, so
  if no characters come back, try the other one (**not verified**. To be added when it is connected)
- The 9K reset is the push button on pin 4, and while it is held no characters come back
- **`IO79` to `IO86` in the right column (BANK3) are 1.8 V**, so this book does not use them for lines to measure (0-3). IO38 and IO37 are 3.3 V

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0 (copy of `rxd`) and DIO1 (copy of `txd`). The DIO is 3.3 V. Share GND (0-4) |
| Time base | 20 µs/div (200 µs window. One character of 86.8 µs and the returned character fit). Sampling 10 MS/s (87 points per bit of 8.68 µs) |
| Trigger | falling edge of DIO0 (the start bit) |
| Decoding | add 2 UART decoders in Logic (DIO0, DIO1. Both 115 200 bps, 8 bits, no parity, 1 stop bit) |

## Expected Logic screen

The times are copied from the simulation. `A` (0x41) was typed once in the PC terminal. The falling edge of DIO0 is taken as 0 s.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/logic/26-usb-uart.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Type "A" (0x41), the same "A" returns 85 µs later
device: ad3
time: 20us/div
start: -20us
sample: 10MHz
signals:
  RXD: dio0 edges -20us=1 0us=0 8.68us=1 17.36us=0 60.76us=1 69.44us=0 78.12us=1
  TXD: dio1 edges -20us=1 85.03us=0 93.7us=1 102.36us=0 145.7us=1 154.36us=0 163.03us=1
decode:
  IN: uart RXD baud 115200 8N1 ascii
  ECHO: uart TXD baud 115385 8N1 ascii
cursors: [0us, 85.03us]
trigger: RXD falling at 0s
```

</details>

- The falling edge of DIO1 (the reply) is at 85.03 µs. The reply starts in the middle of the stop bit of the character on DIO0 (78.1 to 86.8 µs)
- The receiver reads with ticks 2.34 % slow, so it reads the stop bit later than 9.5 bits from the head of the character. That is why the head of the reply is later than in 7-7
- From X1 (0 s) to X2 (85.03 µs) is the delay of the reply (1/ΔX (delta X) has no meaning here)

## Values to check

Simulation values and calculated values. Not measured on hardware. Read them with the Logic cursors and add them to the table.

| Where to look | Simulation, calculated value | Hardware (measure and write) |
| --- | --- | --- |
| Length of one bit from the PC (DIO0) | 8.68 µs (115 200 bps. Calculated value) | |
| Length of one bit of the reply (DIO1) | 8.667 µs (234 clocks. 115 385 bps, +0.16 %) | |
| Delay of the reply (head of the character to head of the reply) | 85.03 µs | |
| Decoding | the same character as typed comes back | |
| Reply when 256 characters are sent with no gap | 256 characters. The LED stays off (simulation of the inside of the FPGA. Send at most 64 characters at a time over the 20K's USB serial) | |
| Amount used | LUT4 133, ALU 38, DFF 79, IOB 7 (as nextpnr counts) | — |
| Maximum clock frequency | 369.41 MHz (nextpnr estimate. PASS at 27 MHz) | — |

The exact rate of the 115 200 bps produced by the board's USB serial has **not been measured**. Measuring the length of one character (10 bits) on DIO0 with Logic will tell.
If it is faster than 115 385 bps, sending continuously with no gap drops characters and lights the LED. Then put a FIFO between the receiver and the transmitter (7-10).

## Verification by simulation

The `top.v` of the text was run with the originals of 7-7, 7-1 and 7-2 in Icarus Verilog 12.0 and Verilator 5.042.
The files are `sim/26-usb-uart-top.v`, `sim/26-usb-uart-20k.v`, `sim/26-usb-uart-20k.cst` and `sim/26-usb-uart-tb.v` (a test with a 27 MHz clock that sends 0x00–0xFF in place of the PC and counts the replies.
`BAUD_PC` sets the baud rate of the PC side and `GAP_BITS` the gap between characters). The 9K uses `sim/26-usb-uart.cst`. Synthesis is Yosys 0.70+16 and place-and-route nextpnr-himbaechel 0.11.1-63.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| 256 characters at 115 200 bps with no gap | 256 characters, the LED stays off | 256 characters, `err` = 0 | Agrees |
| One bit of the reply | 8.667 µs (115 385 bps) | 8.667 µs (115 382 bps, from rounding of the times) | Agrees |
| Delay of the reply | 85.03 µs | 85.03 µs | Agrees |
| Range where all come back with a 2-bit gap | 109 000 to 118 000 bps | misreads at 108 000 and 119 000 bps, 256 characters from 109 000 to 118 000 bps (tried in 1 000 bps steps) | Agrees |
| Upper boundary with no gap | comes back up to 115 500 bps, drops at 116 000 bps | same (tried with 256 characters. Sending longer would drop even just above 115 385 bps) | Agrees |
| Starting without ever pressing S1 (`sim/26-usb-uart-20k-tb.v`, Icarus Verilog) | 0x41 comes back | it came back. Without `por`, `txd` stays x and the test says FAIL | Agrees |
| Echo on the real 20K (S1 not pressed) | 256 characters come back | all 8 blocks of 32 characters came back (2026-12-15) | Agrees |
| 20K nextpnr usage (`top20k`, `GW2AR-LV18QN88C8/I7`) | LUT4 133, ALU 38, DFF 79, IOB 7 | same (re-run on 2026-12-15) | Agrees |
| 20K maximum frequency | 369.41 MHz | 369.41 MHz (341.88 MHz estimated before routing) | Agrees |
| 20K `gowin_pack` | makes a `.fs` | 4,618,782 bytes with `-d GW2A-18C` | Agrees |
| 9K nextpnr usage | LUT4 120, ALU 38, DFF 79, IOB 7 | same | Agrees |
| 9K maximum frequency | 192.72 MHz | 192.72 MHz (moves by a few MHz with each placement) | Agrees |
| 9K `gowin_pack` | makes a `.fs` | 2,069,320 bytes | Agrees |

With the version without `por` on the 20K, 0x00 kept arriving at the PC and no character came back as long as S1 was not pressed. yosys had turned the `state` of the receiver into one-hot form (one FF per state, with only the FF of the current state at 1).
In this form all zeros is no state at all, and that is where it starts if it is never reset. `sim/26-usb-uart-tb.v` applies a reset first, so it does not show this.

Numbers not checked: programming the 9K, the port name on the 9K PC, the actual baud rate of the USB serial, and the AD3 measurement (they need the hardware).

## Sources

Original work. `echo_top`, `uart_tx` and `uart_rx` are the originals of 7-7, 7-1 and 7-2.

- 20K USB serial pins (69 and 70), button (88), LED (15) and how to write the constraints: `uart/src/top.cst` and others of Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) (8-25)
- The 20K board's USB serial (BL616) and its specifications: Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- 9K USB serial pins (17 and 18) and how to write the constraints: `uart/src/top.cst` of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
- The 9K board's USB serial (BL702) and its specifications: Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- Terminal: [miniterm of pySerial](https://pyserial.readthedocs.io/en/latest/tools.html)
