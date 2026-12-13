---
book: fpga
chapter: 8
id: 8-26
title: Talking to the PC over the board's USB serial — the echo of 7-7 at 27 MHz and 115 200 bps
tier: 100
source: 自作
board: BB
device: FPGA
ja: 373c334717f5777dd576b9584f8f299d645d8669
---

# 8-26 Talking to the PC over the board's USB serial — the echo of 7-7 at 27 MHz and 115 200 bps

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passed Verilator lint, a simulation on a PC sent 256 characters and counted the replies,
> and synthesis, place-and-route and bitstream generation were run on a PC. Programming, the exchange in a terminal on the PC and the measurement with the AD3 have not been done.
> The "Values to check" are simulation values and calculated values.

Besides programming, the USB-C of the Tang Nano 9K also serves as a **USB serial** port. The programming chip on the board (BL702) shows the PC one serial port,
and its other end is connected to FPGA pins 17 and 18. **Without adding a UART adapter cable or a jumper wire, the FPGA circuit can exchange characters with the PC.**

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
rectangle "Board USB serial\n(BL702)" as USB #E8F0FE
rectangle "echo_top (7-7)\nCLK_HZ = 27 000 000\nBAUD = 115 200" as E #FFF8E1
rectangle "Pin 10\nboard LED (lit by 0)" as LED
rectangle "IO38, IO37\nbreadboard → AD3" as MON

PC --> USB : USB-C
USB --> E : rxd (pin 18)
E --> USB : txd (pin 17)
E --> LED : err inverted (err_n)
E --> MON : copies of rxd and txd
@enduml
```

</details>

- Pins 17 and 18 are connected to the USB serial on the board and do not appear on the header. So **copies** of the same signals go to IO38 and IO37, where the AD3 reads them
- Directions are written as seen from the FPGA. `rxd` (pin 18) is the line from the PC, and `txd` (pin 17) the line to the PC

## Verilog

`echo_top.v`, `uart_tx.v` and `uart_rx.v` are the ones from 7-7, 7-1 and 7-2 as they are (not copied here). Only the top level `top.v` is new.

```verilog
// Top level for the Tang Nano 9K. Uses the echo_top of 7-7 with the values for 27 MHz and 115 200 bps
module top (
    input  clk,        // pin 52. The board's 27 MHz
    input  rst_n,      // pin 4. Board push button (0 when pressed)
    input  rxd,        // pin 18. PC → FPGA (the board's USB serial)
    output txd,        // pin 17. FPGA → PC
    output err_n,      // pin 10. Board LED (lit by 0). Stays lit after an overrun or a framing error
    output rxd_mon,    // pin 38 (IO38). Copy of rxd. Out to the breadboard, read by the AD3
    output txd_mon     // pin 37 (IO37). Copy of txd
);
    wire err;
    wire smp;          // the time the receiver read the line (7-2). Not used in this exercise

    echo_top #(.CLK_HZ(27_000_000), .BAUD(115_200)) u (
        .clk(clk), .rst(~rst_n), .rxd(rxd), .txd(txd), .smp(smp), .err(err));

    assign err_n   = ~err;
    assign rxd_mon = rxd;
    assign txd_mon = txd;

    wire unused = smp;
endmodule
```

The constraints file `top.cst` is the one from 8-4 with 4 lines added.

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

Pins 17 and 18 are the same numbers as in the Sipeed example (`uart/src/top.cst` of TangNano-9K-example). The lint (`verilator --lint-only -Wall`) gives 0 warnings.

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

From synthesis to programming, the same 4 steps as 8-4.

```bash
# bash on WSL2
yosys -p "read_verilog top.v echo_top.v uart_tx.v uart_rx.v; synth_gowin -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

Programming (the 4th command) is **not run**. After programming, open a terminal on the PC.

```bash
# bash on WSL2
python3 -m serial.tools.miniterm /dev/ttyUSB1 115200
```

- `miniterm` is the terminal included in Python's pyserial. It sends typed characters as they are and shows received characters on screen. Quit with Ctrl+]
- The port name varies with the PC (`/dev/ttyUSB0`, `/dev/ttyUSB1`, or `COM3` and so on on Windows). The board shows two ports, one for programming and one for serial, so
  if no characters come back, try the other one (**not verified**. To be added when it is connected)
- If the typed characters appear on screen, the round trip PC → FPGA → PC works. `miniterm` does not show typed characters itself, so the characters you see are the ones the FPGA returned
- While the push button on pin 4 is held, the circuit is in reset and no characters come back

## Schematic

The connection is the same as in 8-3. DIO0 reads IO38 (the copy of `rxd`) and DIO1 reads IO37 (the copy of `txd`).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/26-usb-uart.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 AD3 DIO0, DIO1 read copies of rxd, txd (IO38, IO37)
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

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 9K (GW1NR-9) | 1 | The FPGA board. Power, programming and USB serial from USB-C |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | 8 | 3 for GND, 2 for DIO, 3 for the battery + |
| — | USB-C cable (one that carries data) | 1 | The PC and the board. Programming and USB serial |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC (8-3). Not used in this exercise |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries |
| AD | Analog Discovery 3 | 1 | Logic reads IO38 and IO37 |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V, because 5 V on an FPGA pin destroys it (0-3).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/26-usb-uart-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Wired as in 8-3, IO38 (j1) to DIO0, IO37 (j2) to DIO1
board: full
parts:
  U1: tang-nano-9k @ b1
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky c28 c31 1N5819 cap=below:1,0
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a28 red
  - BAT.- -- -t29 black
  - a31 -- +t31 red
  - +t18 -- a18 red
  - a23 -- -t23 black
  - -t32 -- -b32 black
  - AD.GND -- -b29 black
  - AD.DIO0 -- j1 green
  - AD.DIO1 -- j2 yellow
```

</details>

- The battery wiring is the same as in 8-3 (D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time. Whether it runs on power fed into `5V` is not verified).
  **This exercise exchanges characters with the PC over USB-C, so do not disconnect the USB-C cable.** The batteries are only for placing the programmed echo away from the PC, and then no characters can be exchanged

### Building it with the Tang Nano 20K

On the 20K too, USB-C also serves as the USB serial. The layout is the same as Fig. 4 of 8-3, and the two copies go to pins 1 and 2 (IO73, IO74).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/26-usb-uart-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 With the 20K, copies on pins 1, 2 (IO73, IO74)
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

| Signal | 9K | 20K |
| --- | --- | --- |
| Clock `clk` (27 MHz) | pin 52 | pin 4 |
| Button (S1) | pin 4 (`rst_n`, 0 when pressed) | pin 88 (`btn`, 1 when pressed. Inverted by the wrapper and passed to `rst_n`) |
| `rxd` (PC → FPGA) | pin 18 | pin 70 |
| `txd` (FPGA → PC) | pin 17 | pin 69 |
| `err_n` (board LED) | pin 10 | pin 15 |
| `rxd_mon` (to DIO0) | pin 38 (header pin 1) | pin 73 (header pin 1) |
| `txd_mon` (to DIO1) | pin 37 (header pin 2) | pin 74 (header pin 2) |

`top.v` is unchanged and wrapped in `sim/26-usb-uart-20k.v` (`top20k`), which inverts the button. These are the only lines that change in the 20K constraints file `sim/26-usb-uart-20k.cst`.

```text
IO_LOC "clk" 4;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "rxd" 70;
IO_LOC "txd" 69;
IO_LOC "err_n" 15;
IO_LOC "rxd_mon" 73;
IO_LOC "txd_mon" 74;
```

- Synthesis, place-and-route and bitstream generation passed on the 20K side of the 4 steps of 8-25 (programming not run). The amount used is LUT4 117, ALU 32, DFF 75, IOB 7, and the estimated maximum frequency is 360.10 MHz
- The USB serial chip of the 20K is a BL616, which the PC sees as the 2 ports of an FT2232 (`0403:6010`). On Linux, `/dev/ttyUSB0` is programming (JTAG) and **`/dev/ttyUSB1` is the FPGA UART**, with the by-id name `usb-SIPEED_USB_Debugger_…-if01-port0` (checked on WSL2 on 2026-12-12. How to find it is in 8-27). Open `/dev/ttyUSB1` in the terminal as above. Whether the echo comes back has not been seen yet, because programming has not been run
- **The 20K's USB serial (BL616) drops characters when sending and receiving at the same time.** Even with the inside of the FPGA reduced to one wire (`txd = rxd`), sending 80 characters or more at once returned only 65 ("sending and receiving at the same time drops characters" in the [side note of 8-27 (in Japanese)](../../../06-fpga/08-fpga-board/27-uart-limit/README.md), 2026-12-12). When trying the echo on the 20K, send at most 64 characters at a time

The signals are 115 200 bps (the narrowest pulse is 8.7 µs (microseconds)), within the range of the breadboard (3 MHz or below).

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
title: Fig. 5 Type "A" (0x41), the same "A" returns 85 µs later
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
| Reply when 256 characters are sent with no gap | 256 characters. The LED stays off | |
| Amount used | LUT4 112, ALU 32, DFF 75, IOB 7 (as nextpnr counts) | — |
| Maximum clock frequency | 180.90 MHz (nextpnr estimate. PASS at 27 MHz) | — |

The exact rate of the 115 200 bps produced by the board's USB serial has **not been measured**. Measuring the length of one character (10 bits) on DIO0 with Logic will tell.
If it is faster than 115 385 bps, sending continuously with no gap drops characters and lights the LED. Then put a FIFO between the receiver and the transmitter (7-10).

## Verification by simulation

The `top.v` of the text was run with the originals of 7-7, 7-1 and 7-2 in Icarus Verilog 12.0 and Verilator 5.042.
The files are `sim/26-usb-uart-top.v`, `sim/26-usb-uart.cst` and `sim/26-usb-uart-tb.v` (a test with a 27 MHz clock that sends 0x00–0xFF in place of the PC and counts the replies.
`BAUD_PC` sets the baud rate of the PC side and `GAP_BITS` the gap between characters). Synthesis is Yosys 0.70+16 and place-and-route nextpnr-himbaechel 0.11.1-63.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| 256 characters at 115 200 bps with no gap | 256 characters, the LED stays off | 256 characters, `err` = 0 | Agrees |
| One bit of the reply | 8.667 µs (115 385 bps) | 8.667 µs (115 382 bps, from rounding of the times) | Agrees |
| Delay of the reply | 85.03 µs | 85.03 µs | Agrees |
| Range where all come back with a 2-bit gap | 109 000 to 118 000 bps | misreads at 108 000 and 119 000 bps, 256 characters from 109 000 to 118 000 bps (tried in 1 000 bps steps) | Agrees |
| Upper boundary with no gap | comes back up to 115 500 bps, drops at 116 000 bps | same (tried with 256 characters. Sending longer would drop even just above 115 385 bps) | Agrees |
| nextpnr usage | LUT4 112, ALU 32, DFF 75, IOB 7 | same | Agrees |
| Maximum frequency | 180.90 MHz | 180.90 MHz (moves by a few MHz with each placement) | Agrees |
| `gowin_pack` | makes a `.fs` | 2,069,320 bytes | Agrees |
| 20K (`top20k`, `sim/26-usb-uart-20k.v`, `sim/26-usb-uart-20k.cst`) | LUT4 117, ALU 32, DFF 75, IOB 7, 360.10 MHz | same. 4,618,782 bytes with `gowin_pack -d GW2A-18C` | Agrees |

Numbers not checked: programming (9K and 20K), the port name on the PC, the actual baud rate of the USB serial, and the AD3 measurement (they need the hardware).

## Sources

Original work. `echo_top`, `uart_tx` and `uart_rx` are the originals of 7-7, 7-1 and 7-2.

- USB serial pins (17 and 18) and how to write the constraints: `uart/src/top.cst` of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
- The board's USB serial (BL702) and its specifications: Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- Terminal: [miniterm of pySerial](https://pyserial.readthedocs.io/en/latest/tools.html)
