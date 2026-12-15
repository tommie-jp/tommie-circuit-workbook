---
book: fpga
chapter: 7
id: 7-7
title: Echo Back — Return the Characters Received
tier: 100
source: 自作
board: BB
device: PICO
ja: 5cd7af8b41c23c8698b7b5febd29fdc881838757
---

# 7-7 Echo Back — Return the Characters Received

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint, and a PC simulation
> sent 256 characters and counted the characters that came back. Writing to the Pico 2 and measuring with the AD3 have not been done.
> The "Values to check" are simulation values and calculated values.

Echo back is a circuit that sends back the characters it receives as they are. It is used to show the characters typed on a terminal (serial monitor) on the screen, to check that the communication path is connected, and so on.

It can be made by **connecting the transmitter of 7-1 and the receiver of 7-2 in one top level**. However, after the receiver hands over a character it has to wait until the transmitter is free,
and the way it waits decides whether characters are dropped.

The clock and baud rate are **13 µs (microseconds) and 4800 bps**, the same as 7-1 to 7-3.

## How it is connected

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/plantuml/07-echo.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Receiver → waiting place for 1 character → transmitter

rectangle "RXD (GP14)" as RXD
rectangle "uart_rx\n(7-2)" as RX #E6F4EA
rectangle "pend\n1 character" as PEND #FFF8E1
rectangle "uart_tx\n(7-1)" as TX #E6F4EA
rectangle "TXD (GP15)" as TXD

RXD --> RX
RX --> PEND : valid and data
PEND --> TX : start when the transmitter is free
TX --> TXD
@enduml
```

</details>

- When `uart_rx` finishes receiving a character, it sets `valid` to 1 for one clock only and puts the character on `data`
- `pend` is a place (for 1 character) where a character waits only while the transmitter is busy. If the transmitter is free, it goes straight to `uart_tx`
- If one more character comes while the waiting place is occupied, it is dropped. In that case `err` is set to 1 and stays

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/circuit/07-echo.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 AD3 DIO0 sends to GP14, echo from GP15 read on DIO1
parts:
  MCU: pico2 3,6 mirror
  RXD: port 6.5,9.8
  TXD: port 6.5,10.2
  G1: ground 1.2,9.2
  AD:
    type: device
    at: 12,9
    label: AD3
    pins: [DIO0, DIO1, GND]
  RXD: port 10,8.58
  TXD: port 10,9
  G2: ground 10,10.2
wires:
  - MCU.GP14 |- 6.5,9.8
  - MCU.GP15 |- 6.5,10.2
  - MCU.GND23 -- 1.2,9.2
  - AD.DIO0 |- 10,8.58
  - AD.DIO1 |- 10,9
  - AD.GND |- 10,9.42 -- 10,10.2
style:
  pitch: 1.2
  grid: on
```

</details>

- Terminals with the same name are connected (drawn the same way as 6-2). GP14 of the Pico 2 receives the characters that DIO0 of the AD3 outputs, and DIO1 reads the characters GP15 returns
- Connect the GND of the AD3 to the GND of the Pico 2 (pin 18) (0-4)
- The only parts are the Pico 2 and the AD3. The DIO outputs are also 3.3 V, so they can go straight into GP14 (0-3). Power comes from the USB of the Pico 2
- The time the receiver read the line, `smp`, goes out on GP16. It is not wired in this exercise (seen in 7-2)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/breadboard/07-echo.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 DIO0 sends to GP14, echo from GP15 read on DIO1
board: half
parts:
  MCU: pico2 @ h5
  AD:
    type: device
    at: bottom
    label: AD3 Protocol/Logic
    pins: [GND, DIO0, DIO1]
wires:
  - AD.GND -- j22 black
  - AD.DIO0 -- j23 yellow
  - AD.DIO1 -- j24 green
```

</details>

- `pico2 @ h5` is the same orientation as 0-4. In the row j holes of the same columns: yellow from DIO0 (the AD3 outputs characters) to GP14 (pin 19, column 23), green from DIO1 (reads the echo) to GP15 (pin 20, column 24), and black to GND (pin 18, column 22). Red is not used
- The current is tiny and the signal is 4800 bps, within the range of the breadboard (3 MHz or below)

## Verilog

The `uart_tx.v` of 7-1 and the `uart_rx.v` of 7-2 are used as they are, and a top level `echo_top.v` that connects them is added.

```verilog
// Echo back: sends back the characters received as they are. The top level to put on the Pico 2.
// When the receiver (uart_rx) issues valid, it waits for the transmitter (uart_tx) to be free and sends.
// Only 1 character to send back can be kept waiting (pend). If another one comes, it is dropped.
// Drops and stop bits of 0 (framing errors) are kept by setting err to 1
module echo_top #(
    parameter CLK_HZ = 76_923,
    parameter BAUD   = 4800
) (
    input  clk,
    input  rst,
    input  rxd,          // GP14
    output txd,          // GP15
    output smp,          // GP16 1 only right after the receiver reads the line (sample of 7-2)
    output err           // GP25 (LED on the Pico 2 board). Stays 1 after a drop or a framing error
);
    wire [7:0] rdata;
    wire       valid, frame_err, sample;

    uart_rx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_rx (
        .clk(clk), .rst(rst), .rxd(rxd),
        .data(rdata), .valid(valid), .frame_err(frame_err), .sample(sample));

    reg  [7:0] pend;       // the character waiting to be sent
    reg        pend_v;     // pend holds a character
    reg        err_r;
    reg  [7:0] tx_data;
    reg        tx_start;
    wire       tx_busy;

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(tx_data), .start(tx_start), .txd(txd), .busy(tx_busy));

    assign smp = sample;
    assign err = err_r;

    always @(posedge clk)
        if (rst) begin
            pend     <= 8'h00;
            pend_v   <= 1'b0;
            err_r    <= 1'b0;
            tx_data  <= 8'h00;
            tx_start <= 1'b0;
        end else begin
            tx_start <= 1'b0;

            // if the transmitter is free and a character is waiting, send it
            if (pend_v && !tx_busy && !tx_start) begin
                tx_data  <= pend;
                tx_start <= 1'b1;
                pend_v   <= 1'b0;
            end

            // keep the received character waiting. If the waiting place is occupied, it is dropped
            if (frame_err) err_r <= 1'b1;
            if (valid) begin
                if (pend_v && (tx_busy || tx_start)) err_r <= 1'b1;   // the waiting place is occupied
                else begin
                    pend   <= rdata;
                    pend_v <= 1'b1;
                end
            end
        end
endmodule
```

- When a received character (`valid`) comes and the transmitter is busy (`tx_busy`, or `tx_start` right after handing over), it is put in `pend` to wait. If `pend` already holds a character, it is a drop
- When the transmitter is free and `pend` holds a character, `tx_start` is set to 1 for one clock only to hand it over. `pend_v` returns to 0 on the same clock
- `err` becomes 1 and stays on a drop or a framing error (stop bit of 0). It is connected to the LED on the Pico 2 board (GP25)

The Verilator lint passes with no warnings (`verilator --lint-only -Wall --top-module echo_top echo_top.v uart_rx.v uart_tx.v`, checked).

### Pico 2 pin assignment

How to build it is in 5-3 and 5-7 (the model is `verilator-TD4/main.cpp` in [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4)).

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | changed 0 → 1 and evaluated by a timer interrupt **every 13 µs** (5-7) |
| `rst` | (no pin) | — | 1 for the first clock after start-up only |
| `rxd` | GP14 | input | enable the internal pull-up (keeps it at the idle 1 before the AD3 is connected) |
| `txd` | GP15 | output | outputs 1 (idle) right after start-up |
| `smp` | GP16 | output | not wired in this exercise |
| `err` | GP25 | output | the LED on the Pico 2 board |

## Run it — simulation on a PC

A sender (in place of the AD3 Protocol) sends the 256 characters 0x00–0xFF, and the characters `echo_top` returns are read at 4800 bps and counted.
5 cases are tried.

1. A sender at exactly 4800 bps sends continuously **with no gaps between characters**
2. The same sender sends with a gap of **4 clocks (52 µs)** between characters
3. The sender is 1 % fast (one bit is 1 % shorter)
4. The sender is 4 % fast
5. The sender is 4 % slow

```verilog
`timescale 1ns / 1ps
// A sender (in place of the AD3 Protocol) sends 0x00-0xFF, and the characters echo_top returns are received at 4800 bps and counted.
// SKEW   : one bit of the sender / one bit of the receiver (208 us = 16 clocks x 13 us)
// GAP_CLK: time left between characters (clocks)
module tb_echo;
    parameter real    SKEW    = 1.0;
    parameter integer GAP_CLK = 0;
    localparam real BIT_NS = 208000.0;

    reg clk;
    initial begin
        clk = 1'b0;
        forever #6500 clk = ~clk;              // 13 us
    end
    reg  rst;
    reg  line;
    wire txd, smp, err;
    echo_top dut (.clk(clk), .rst(rst), .rxd(line), .txd(txd), .smp(smp), .err(err));

    task automatic send(input [7:0] b);
        integer k;
        begin
            line = 1'b0; #(BIT_NS * SKEW);
            for (k = 0; k < 8; k = k + 1) begin
                line = b[k]; #(BIT_NS * SKEW);
            end
            line = 1'b1; #(BIT_NS * SKEW);
            if (GAP_CLK > 0) #(GAP_CLK * 13000.0);
        end
    endtask

    // read the returned characters. Correct if they increase in the order sent (dropped characters are missing)
    reg [7:0] rx;
    integer   b, nback = 0, last = -1, nbad = 0;
    initial begin
        #1000;
        forever begin
            @(negedge txd);
            #(BIT_NS * 1.5);
            for (b = 0; b < 8; b = b + 1) begin
                rx[b] = txd;
                #(BIT_NS);
            end
            if (rx > last[7:0] || last < 0) nback = nback + 1;
            else                            nbad  = nbad + 1;
            last = {24'd0, rx};
        end
    end

    // times of the head of the first character and of the head of the echo
    realtime t_in, t_out;
    reg      seen_in = 1'b0, seen_out = 1'b0;
    always @(negedge line) if (!seen_in && !rst) begin t_in = $realtime; seen_in = 1'b1; end
    always @(negedge txd)  if (!seen_out && !rst) begin t_out = $realtime; seen_out = 1'b1; end

    integer i;
    initial begin
        line = 1'b1; rst = 1'b1;
        #26000 rst = 1'b0;
        #(5 * BIT_NS);
        for (i = 0; i < 256; i = i + 1) send(i[7:0]);
        #(30 * BIT_NS);
        $display("SKEW %5.2f  GAP %2d clocks: sent 256 chars, returned %3d, out of order %0d, err (LED) = %b",
                 SKEW, GAP_CLK, nback, nbad, err);
        if (SKEW == 1.0 && GAP_CLK == 0)
            $display("head of first char to head of echo %0.1f us", (t_out - t_in) / 1000.0);
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
for cfg in "1.0 0" "1.0 4" "0.99 0" "0.96 0" "1.04 0"; do set -- $cfg
  verilator --binary --timing --top-module tb_echo -GSKEW=$1 -GGAP_CLK=$2 \
            tb_echo.v echo_top.v uart_rx.v uart_tx.v
  ./obj_dir/Vtb_echo
done
```

```text
SKEW  1.00  GAP  0 clocks: sent 256 chars, returned 253, out of order 0, err (LED) = 1
head of first char to head of echo 2047.5 us
SKEW  1.00  GAP  4 clocks: sent 256 chars, returned 256, out of order 0, err (LED) = 0
SKEW  0.99  GAP  0 clocks: sent 256 chars, returned 251, out of order 0, err (LED) = 1
SKEW  0.96  GAP  0 clocks: sent 256 chars, returned 243, out of order 0, err (LED) = 1
SKEW  1.04  GAP  0 clocks: sent 256 chars, returned 256, out of order 0, err (LED) = 0
```

(Run with Verilator 5.042. `SKEW` is one bit of the sender ÷ one bit of the receiver (208 µs).)

- **Sending 256 characters in a row with no gaps drops 3 characters even at the same 4800 bps** (only 253 come back). `err` becomes 1
- With a gap of 4 clocks between characters, all 256 come back (when a person types on a keyboard, characters are several ms or more apart, so it does not happen)
- With the sender 1 % fast, 251 characters; 4 % fast, 243. On the slow side (4 % slow), all 256 come back
- The receiving side does not misread characters at ±4 % (7-6). The drops are because the returning side does not have enough waiting room

### Why characters are dropped

The transmitter of 7-1 leaves **a gap of 2 clocks (26 µs) after finishing one character before starting the next**. On the receiving side a character comes every 10 bits = 2080 µs, so
the returning side falls 26 µs further behind with each character. The delay reaches the length of one character (2080 µs) after 2080 ÷ 26 = 80 characters;
then it no longer fits in the waiting place (1 character), and one character is lost. In 256 characters this happens 3 times (3 characters).

- The faster the sender, the faster the delay builds up. At 1 % fast it is about 47 µs per character, and one character in about 44 is lost (5 in 256)
- There are 2 fixes. (1) Make the waiting place hold many characters (FIFO, 7-10). (2) Let the transmitter start characters back to back so there is no gap
- Without either, **this circuit is only for partners that leave gaps between characters (such as a terminal)**

For the first character, the time from the head of the sender's 1st character (falling edge of the start bit) to the head of the echo is **2047.5 µs**.
The receiver settles the character in the middle of the stop bit (9.5 bits = 1976 µs), and the transmitter starts about 72 µs (5 to 6 clocks) after that.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Protocol (sending side) | UART. **TX = DIO0**, 4800 bps, 8 bits, no parity, 1 stop. Send strings such as `Hello` or `ABC` with Send. The DIO are 3.3 V |
| Logic | enable DIO0 (characters sent) and DIO1 (characters returned). Connect the grounds together (0-4) |
| Time base | 500 µs/div (5 ms over 10 divisions. One character of 10 bits, 2.08 ms, and the echo delay of 2.05 ms fit). Sampling 1 MS/s |
| Trigger | falling edge of DIO0 (start bit) |
| Decoding | add 2 UART decoders to Logic (DIO0 and DIO1. Both 4800 bps, 8 bits, no parity, 1 stop) |
| Procedure | Digilent's [Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer) |

## Expected Logic screen

The edge times of the simulation are copied. One `A` (0x41) was sent. The falling edge of DIO0 is taken as 0 s.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/logic/07-echo.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Send "A" (0x41), the same "A" returns ~2.05 ms later
device: ad3
time: 500us/div
start: -500us
sample: 1MHz
signals:
  RXD: dio0 edges -500us=1 0s=0 208us=1 416us=0 1456us=1 1664us=0 1872us=1
  TXD: dio1 edges -500us=1 2047.5us=0 2255.5us=1 2463.5us=0 3503.5us=1 3711.5us=0 3919.5us=1
decode:
  IN: uart RXD baud 4800 8N1 ascii
  ECHO: uart TXD baud 4800 8N1 ascii
cursors: [0us, 2047.5us]
trigger: RXD falling at 0s
```

</details>

- `A` = 0x41 = 0100 0001 is sent from the least significant bit, so after the start come 1, 0, 0, 0, 0, 0, 1, 0, and last the stop 1. DIO0 and DIO1 have the same pattern
- The falling edge of DIO1 (echo) is at 2047.5 µs. The echo starts while the character on DIO0 is still in its stop bit (until 2080 µs). UART sends and receives on separate lines, so both can run at the same time
- From X1 (0 s) to X2 (2047.5 µs) is the echo delay (the 488 Hz of 1/ΔX (Δ is delta) has no meaning)

## Values to check

Simulation values and calculated values. Not measured on hardware. Read with the Logic cursors and add the results to the table.

| What to look at | Simulation / calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| length of one bit (both DIO0 and DIO1) | 208 µs (16 clocks × 13 µs) | |
| length of one character (10 bits) | 2.080 ms | |
| echo delay (head of the character to head of the echo) | 2047.5 µs | |
| decoding | the same characters as sent come back | |
| echo when 256 characters are sent with no gaps | 253 characters (3 dropped) | |
| with 52 µs between characters | 256 characters | |
| Pico 2 LED (GP25) on a drop | lights (`err` = 1) | |
| error of the length of one bit of the echo | +0.16 % (4808 bps. Calculated value) | |

As a continuation of 7-20, you can **shift the Rate of the AD3 Protocol UART away from 4800 bps** and measure the boundary where the Pico 2 receiver misreads.
Rate = 4807.7 ÷ (1 + error): for an error of +5.0 % it is 4579 bps, +5.55 % 4555 bps, −4.0 % 5008 bps, −4.35 % 5026 bps (calculated values).
If the returned character differs from the one sent, the boundary has been crossed. Whether the AD3 Rate can be set at this resolution, and how accurate it is, have not been checked.

## Verification by simulation

With Verilator 5.042, `echo_top.v` and `tb_echo.v` were extracted from the text and run again together with the `uart_tx.v` of 7-1 and the `uart_rx.v` of 7-2.
They are kept as `sim/07-echo.v` and `sim/07-echo-tb.v` (transmitter and receiver are `sim/01-uart-tx.v` and `sim/02-uart-rx.v`).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `echo_top`) | 0 warnings | 0 | Agrees |
| 256 characters with no gaps (SKEW 1.00, GAP 0) | 253 returned, err = 1 | same | Agrees |
| echo delay | 2047.5 µs | 2047.5 µs | Agrees |
| GAP 4 clocks | 256 characters, err = 0 | same | Agrees |
| SKEW 0.99 / 0.96 / 1.04 | 251 / 243 / 256 characters | same | Agrees |
| the run command in the text (building `tb_echo.v` as it is) | works | a WIDTHEXPAND warning on `last = rx;` stopped the build | **Fixed** |

What was fixed: `last = rx;` in the testbench (assigning 8 bits to an `integer`) was changed to `last = {24'd0, rx};`.
Before the fix, the warning was fatal even without `-Wall` and the build failed. The numbers do not change.

The combination of a real Pico 2 and AD3 has not been checked.

## Sources

Original work. The form of the UART transmitter follows the same idea as `examples/03-uart`
(`uart_tx.v`) in [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga); this exercise connects the `uart_tx.v` and `uart_rx.v` of 7-1 and 7-2. How to use the Logic and Protocol of the AD3: Digilent's
[Using the Logic Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-logic-analyzer) and
[Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer).
