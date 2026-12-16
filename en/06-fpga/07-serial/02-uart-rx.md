---
book: fpga
chapter: 7
id: 7-2
title: UART Receiver — Tick at 16 Times and Read the Middle of Each Bit
tier: 50
source: 自作
board: BB
device: PICO
ja: 6b8a4214fb152c08c606a5c7aeaf52861da060b1
---

# 7-2 UART Receiver — Tick at 16 Times and Read the Middle of Each Bit

> [!WARNING]
> **On hardware, only the waveforms of `uart_rx` running inside a Tang Nano 20K have been checked** (2026-12-16, "Results on hardware" below).
> **The circuit of this exercise (Pico 2 and AD3) has not been built.** Writing to the Pico 2 and measuring with the AD3 have not been done.
> The "Values to check" are simulation values and calculated values.

The receiver does not know the clock of the sender. All it knows is "when the line drops from 1 to 0, a character starts" and the baud rate agreed in advance.
Reading the line near a bit boundary makes it easy to mix up the bit with its neighbor, so it reads **in the middle of each bit**.

To find the middle, it **ticks at 16 times the baud rate** (dividing one bit into 16 ticks).

1. While idle (1), look at the line on every tick. When it sees 0, a start bit has begun
2. The **8th tick** from there is the middle of the start bit. Check again that it is 0 (if it is 1, it was a short noise, and it goes back to idle)
3. Reading **every 16 ticks** from there hits the middle of bit0–bit7
4. Finally, if the stop bit 16 ticks later is 1, output the received character. If it is 0, the character boundaries do not line up (framing error)

Finding the 0 is up to 1 tick late after the drop. Ticking at 16 times keeps the error of the reading time within 1/16 of a bit.

The clock and baud rate are **13 µs (microseconds) and 4800 bps**, the same as 7-1. Ticks at 16 × 4800 = 76.8 kHz fall on every clock of the 13 µs clock (76.923 kHz).
On an FPGA at 27 MHz with 9600 bps, there is one tick every 176 clocks (used in Chapter 8). The Verilog is the same: only `CLK_HZ` and `BAUD` change.

## State diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/plantuml/02-uart-rx.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

[*] --> IDLE : reset
IDLE --> START : saw 0 on a tick\n(phase to 0)
START --> IDLE : 1 on the 8th tick\n(it was noise)
START --> DATA : 0 on the 8th tick\n(middle of the start bit)
DATA --> DATA : read 1 bit every 16 ticks\n(bit0 to bit6)
DATA --> STOP : read bit7
STOP --> IDLE : valid if 1 after 16 ticks\nframe_err if 0
@enduml
```

</details>

- There are 4 states. `phase` is the data that counts the ticks, in the same role as `timer` in 6-1 (cleared to 0 on the clock where the state changes)
- Each bit read goes in at the left of the shift register `shreg` and shifts right. The bits come least significant first, so after 8 bits bit0 is at the right end

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/circuit/02-uart-rx.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 RX on GP14, char GP2-GP9, VALID GP10, SMP GP11
parts:
  U1: pico2 4,6 mirror
  D0: port 6.8,3.4
  D1: port 6.8,3.8
  D2: port 6.8,4.2
  D3: port 6.8,4.6
  D4: port 6.8,5.4
  D5: port 6.8,5.8
  D6: port 6.8,6.2
  D7: port 6.8,6.6
  VALID: port 6.8,7.4
  SMP: port 6.8,7.8
  RXD: port 6.8,9.4
  G1: ground 7.6,5
  AD:
    type: device
    at: 12,6.5
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, DIO9, DIO10, GND]
  RXD: port 10,4.21
  D0: port 10,4.62
  D1: port 10,5.04
  D2: port 10,5.46
  D3: port 10,5.87
  D4: port 10,6.29
  D5: port 10,6.71
  D6: port 10,7.13
  D7: port 10,7.54
  VALID: port 10,7.96
  SMP: port 10,8.38
  G2: ground 10,9.3
wires:
  - U1.GP2 |- 6.8,3.4
  - U1.GP3 |- 6.8,3.8
  - U1.GP4 |- 6.8,4.2
  - U1.GP5 |- 6.8,4.6
  - U1.GP6 |- 6.8,5.4
  - U1.GP7 |- 6.8,5.8
  - U1.GP8 |- 6.8,6.2
  - U1.GP9 |- 6.8,6.6
  - U1.GP10 |- 6.8,7.4
  - U1.GP11 |- 6.8,7.8
  - U1.GP14 |- 6.8,9.4
  - U1.GND8 |- 7.6,5
  - AD.DIO0 |- 10,4.21
  - AD.DIO1 |- 10,4.62
  - AD.DIO2 |- 10,5.04
  - AD.DIO3 |- 10,5.46
  - AD.DIO4 |- 10,5.87
  - AD.DIO5 |- 10,6.29
  - AD.DIO6 |- 10,6.71
  - AD.DIO7 |- 10,7.13
  - AD.DIO8 |- 10,7.54
  - AD.DIO9 |- 10,7.96
  - AD.DIO10 |- 10,8.38
  - AD.GND |- 10,8.79 -- 10,9.3
style:
  pitch: 1.2
  grid: on
```

</details>

- Terminals with the same name are connected (drawn the same way as 6-2)
- The AD3 sends characters from DIO0 (UART of Protocol). GP14 of the Pico 2 is the receiving line (RXD)
- The 8 bits of the received character go out on GP2–GP9 (`D0`–`D7`), the signal that reception is done on GP10 (`VALID`), and the time the line was read on GP11 (`SMP`), and the AD3 reads them on DIO1–DIO10
- A stop bit of 0 (`frame_err`) is shown on the LED on the Pico 2 board (GP25)
- The only parts are the Pico 2 and the AD3. The pins are 3.3 V (0-3). The DIO outputs of the AD3 are also 3.3 V, so they can go straight into GP14

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/breadboard/02-uart-rx.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 DIO0 to GP14, GP2-GP11 read on DIO1-DIO10
board: half
parts:
  MCU: pico2 @ h5
  AD:
    type: device
    at: bottom
    label: AD3 Protocol/Logic
    pins: [DIO1, DIO2, DIO3, DIO4, GND, DIO5, DIO6, DIO7, DIO8, DIO9, DIO10, DIO0]
wires:
  - AD.DIO1 -- j8 green
  - AD.DIO2 -- j9 green
  - AD.DIO3 -- j10 green
  - AD.DIO4 -- j11 green
  - AD.GND -- j12 black
  - AD.DIO5 -- j13 green
  - AD.DIO6 -- j14 green
  - AD.DIO7 -- j15 green
  - AD.DIO8 -- j16 green
  - AD.DIO9 -- j18 purple
  - AD.DIO10 -- j19 orange
  - AD.DIO0 -- j23 yellow
```

</details>

- `pico2 @ h5` is the same orientation as 0-4. On the lower row (row h), pin 4 GP2 is in column 8, pin 12 GP9 in column 16, pin 14 GP10 in column 18, pin 15 GP11 in column 19, pin 19 GP14 in column 23, and pin 8 GND in column 12
- Every AD3 wire goes into row j of the same column as its pin
- Wire colors: the sending line (DIO0) is yellow, the 8 character lines green, `VALID` purple, `SMP` orange, GND black. Red is not used
- The current is tiny and the signal is 4800 bps, within the range of the breadboard (3 MHz or below)

## Verilog

### uart_rx.v — receiver

```verilog
// UART receiver (8N1). Ticks at 16 times the baud rate; after finding the start bit it reads
// on the 8th tick (middle of the start bit) and then every 16 ticks (middle of each bit)
module uart_rx #(
    parameter CLK_HZ = 76_923,
    parameter BAUD   = 4800
) (
    input            clk,
    input            rst,
    input            rxd,
    output reg [7:0] data,       // received character (held until the next one)
    output reg       valid,      // 1 only on the clock where reception finishes
    output reg       frame_err,  // the stop bit was 0
    output reg       sample      // 1 for one clock right after reading the line (to see the reading time on Logic)
);
    // 16x ticks: divide CLK_HZ by (BAUD x 16) (rounded). 1 means every clock
    localparam integer DIV16 = (CLK_HZ + BAUD * 8) / (BAUD * 16);
    localparam integer TW    = (DIV16 > 1) ? $clog2(DIV16) : 1;
    localparam integer TLAST = DIV16 - 1;

    localparam [1:0] S_IDLE = 2'd0, S_START = 2'd1, S_DATA = 2'd2, S_STOP = 2'd3;

    reg [TW-1:0] tcnt;
    wire         tick = (tcnt == TLAST[TW-1:0]);
    reg [1:0]    sync;           // receives the input, which changes independently of the clock, in 2 stages
    wire         rx = sync[1];
    reg [1:0]    state;
    reg [3:0]    phase;          // counts the ticks (0-15)
    reg [2:0]    nbit;           // which bit to read
    reg [7:0]    shreg;

    always @(posedge clk)
        if (rst || tick) tcnt <= {TW{1'b0}};
        else             tcnt <= tcnt + 1'b1;

    always @(posedge clk)
        if (rst) begin
            sync      <= 2'b11;
            state     <= S_IDLE;
            phase     <= 4'd0;
            nbit      <= 3'd0;
            shreg     <= 8'h00;
            data      <= 8'h00;
            valid     <= 1'b0;
            frame_err <= 1'b0;
            sample    <= 1'b0;
        end else begin
            sync   <= {sync[0], rxd};
            valid  <= 1'b0;
            sample <= 1'b0;
            if (tick)
                case (state)
                    S_IDLE:
                        if (!rx) begin               // saw 0 = start of the start bit
                            phase <= 4'd0;
                            state <= S_START;
                        end
                    S_START:
                        if (phase == 4'd7) begin     // 8th tick = middle of the start bit
                            sample <= 1'b1;
                            phase  <= 4'd0;
                            nbit  <= 3'd0;
                            state <= rx ? S_IDLE : S_DATA;   // if 1, it was noise, so go back
                        end else
                            phase <= phase + 4'd1;
                    S_DATA:
                        if (phase == 4'd15) begin    // 16 ticks later = middle of the next bit
                            sample <= 1'b1;
                            phase  <= 4'd0;
                            shreg <= {rx, shreg[7:1]};       // bits come LSB first, so shift right
                            nbit  <= nbit + 3'd1;
                            if (nbit == 3'd7) state <= S_STOP;
                        end else
                            phase <= phase + 4'd1;
                    default:                         // S_STOP
                        if (phase == 4'd15) begin
                            sample <= 1'b1;
                            phase  <= 4'd0;
                            state <= S_IDLE;
                            if (rx) begin
                                data      <= shreg;
                                valid     <= 1'b1;
                                frame_err <= 1'b0;
                            end else
                                frame_err <= 1'b1;
                        end else
                            phase <= phase + 4'd1;
                endcase
        end
endmodule
```

- `DIV16` is the number of clocks per 16x tick. 76 923 ÷ 76 800 = 1.002 gives 1 (every clock), and 27 000 000 ÷ 153 600 = 175.8 gives 176
- The state machine advances only on clocks where `tick` is 1 (the clock enable of 2-5)
- The 2 stages of `sync` are where the input that changes independently of the clock is received (9-2). The line value reaches `rx` 2 clocks late
- `sample` is an output only for seeing the reads from outside. Reception does not use it

The Verilator lint passes with no warnings (`verilator --lint-only -Wall uart_rx.v`, checked). `uart_rx` goes on the Pico 2 as the top level as it is.

### Pico 2 pin assignment

How to build it is in 5-3 and 5-7 (the model is `verilator-TD4/main.cpp` in [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4)).

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | changed 0 → 1 and evaluated by a timer interrupt **every 13 µs** (5-7) |
| `rst` | (no pin) | — | 1 for the first clock after start-up only |
| `rxd` | GP14 | input | enable the internal pull-up (keeps it at the idle 1 before the AD3 is connected) |
| `data[0]`–`data[7]` | GP2–GP9 | output | `data[0]` is GP2 |
| `valid` | GP10 | output | |
| `sample` | GP11 | output | |
| `frame_err` | GP25 | output | the LED on the Pico 2 board |

## Run it — simulation on a PC

The testbench checks 3 cases.

1. With the Pico 2 settings (13 µs, 4800 bps), send one `A` from **a sender at exactly 4800 bps** (in place of the AD3 Protocol) and print the times of `sample` and `valid`. Then send 0x00–0xFF with no gaps between characters and compare them with the received characters
2. Connect the output of the `uart_tx` of 7-1 to the input of `uart_rx` and compare 0x00–0xFF
3. With the FPGA settings (27 MHz, 9600 bps), compare 0x00–0xFF from a sender at exactly 9600 bps. This checks the case where the 16x ticks are made by dividing by 176 clocks

```verilog
`timescale 1ns / 1ps
// (1) Pico 2 settings (13 µs, 4800 bps): send 'A' from a sender at exactly 4800 bps (in place of the AD3 Protocol),
//     print the reading times and the time of valid. Then send 0x00-0xFF and compare
// (2) connect the uart_tx of 7-1 to uart_rx and compare 0x00-0xFF
// (3) FPGA settings (27 MHz, 9600 bps): 16x ticks made by dividing by 176 clocks. Compare 0x00-0xFF
module tb_rx;
    // ---- (1)(2) 13 µs clock
    reg clk;
    initial begin
        clk = 1'b0;
        forever #6500 clk = ~clk;
    end
    reg rst;

    reg        line;                 // the sender's line
    wire [7:0] d1;
    wire       v1, e1, s1;
    uart_rx dut1 (.clk(clk), .rst(rst), .rxd(line),
                  .data(d1), .valid(v1), .frame_err(e1), .sample(s1));

    reg  [7:0] tdat;
    reg        tstart;
    wire       txd, tbusy;
    wire [7:0] d2;
    wire       v2, e2, s2;
    uart_tx dut_tx (.clk(clk), .rst(rst), .data(tdat), .start(tstart), .txd(txd), .busy(tbusy));
    uart_rx dut2 (.clk(clk), .rst(rst), .rxd(txd),
                  .data(d2), .valid(v2), .frame_err(e2), .sample(s2));

    // ---- (3) 27 MHz clock
    reg clk27;
    initial begin
        clk27 = 1'b0;
        forever #18.518 clk27 = ~clk27;
    end
    reg        line27;
    wire [7:0] d3;
    wire       v3, e3, s3;
    uart_rx #(.CLK_HZ(27_000_000), .BAUD(9600)) dut3 (.clk(clk27), .rst(rst), .rxd(line27),
                  .data(d3), .valid(v3), .frame_err(e3), .sample(s3));

    // senders: 8N1 at 4800 bps (line) and 9600 bps (line27)
    localparam real BIT4800 = 1.0e9 / 4800.0;
    localparam real BIT9600 = 1.0e9 / 9600.0;
    task automatic send4800(input [7:0] b);
        integer k;
        begin
            line = 1'b0; #(BIT4800);
            for (k = 0; k < 8; k = k + 1) begin line = b[k]; #(BIT4800); end
            line = 1'b1; #(BIT4800);
        end
    endtask
    task automatic send9600(input [7:0] b);
        integer k;
        begin
            line27 = 1'b0; #(BIT9600);
            for (k = 0; k < 8; k = k + 1) begin line27 = b[k]; #(BIT9600); end
            line27 = 1'b1; #(BIT9600);
        end
    endtask

    // count and compare the received characters
    integer n1 = 0, n2 = 0, n3 = 0, err = 0;
    reg     trace = 1'b0;
    realtime tstart_edge;
    // look at the outputs on the falling clock edge (values changed on the rising edge, read half a period later)
    always @(negedge clk) begin
        if (v1) begin
            if (trace) $display("(1) valid    from start + %8.1f us, data = %02h '%c'", ($realtime - 6500 - tstart_edge) / 1000.0, d1, d1);
            else if (d1 !== n1[7:0]) begin err = err + 1; $display("(1) NG %02h %02h", n1[7:0], d1); end
            if (!trace) n1 = n1 + 1;
        end
        if (s1 && trace) $display("(1) sample from start + %8.1f us, shreg = %b", ($realtime - 6500 - tstart_edge) / 1000.0, dut1.shreg);
        if (v2) begin
            if (d2 !== n2[7:0]) begin err = err + 1; $display("(2) NG %02h %02h", n2[7:0], d2); end
            n2 = n2 + 1;
        end
        if (e1 || e2) begin err = err + 1; $display("frame error"); end
    end
    always @(negedge clk27) begin
        if (v3) begin
            if (d3 !== n3[7:0]) begin err = err + 1; $display("(3) NG %02h %02h", n3[7:0], d3); end
            n3 = n3 + 1;
        end
        if (e3) begin err = err + 1; $display("frame error (3)"); end
    end

    integer i;
    initial begin
        rst = 1'b1; line = 1'b1; line27 = 1'b1; tstart = 1'b0; tdat = 8'h00;
        #30000 rst = 1'b0;
        #100000;
        // (1) one 'A', print the reading times
        trace = 1'b1;
        tstart_edge = $realtime;
        send4800("A");
        #500000;
        trace = 1'b0;
        fork
            // (1) 0x00-0xFF (back to back, no gaps between characters)
            for (i = 0; i < 256; i = i + 1) send4800(i[7:0]);
            // (2) uart_tx -> uart_rx
            begin : loop2
                integer j;
                for (j = 0; j < 256; j = j + 1) begin
                    @(negedge clk);
                    while (tbusy) @(negedge clk);
                    tdat = j[7:0]; tstart = 1'b1;
                    @(negedge clk); tstart = 1'b0;
                    @(negedge clk);
                end
            end
            // (3) 27 MHz, 9600 bps
            begin : loop3
                integer m;
                for (m = 0; m < 256; m = m + 1) send9600(m[7:0]);
            end
        join
        #5000000;
        $display("(1) 4800 bps sender -> rx @13us : %0d bytes", n1);
        $display("(2) uart_tx -> uart_rx @13us    : %0d bytes", n2);
        $display("(3) 9600 bps sender -> rx @27MHz: %0d bytes", n3);
        $display("errors %0d", err);
        if (n1 == 256 && n2 == 256 && n3 == 256 && err == 0) $display("PASS");
        else                                                 $display("FAIL");
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_rx tb_rx.v uart_rx.v uart_tx.v
./obj_dir/Vtb_rx
```

```text
(1) sample from start +    136.5 us, shreg = 00000000
(1) sample from start +    344.5 us, shreg = 10000000
(1) sample from start +    552.5 us, shreg = 01000000
(1) sample from start +    760.5 us, shreg = 00100000
(1) sample from start +    968.5 us, shreg = 00010000
(1) sample from start +   1176.5 us, shreg = 00001000
(1) sample from start +   1384.5 us, shreg = 00000100
(1) sample from start +   1592.5 us, shreg = 10000010
(1) sample from start +   1800.5 us, shreg = 01000001
(1) valid    from start +   2008.5 us, data = 41 'A'
(1) sample from start +   2008.5 us, shreg = 01000001
(1) 4800 bps sender -> rx @13us : 256 bytes
(2) uart_tx -> uart_rx @13us    : 256 bytes
(3) 9600 bps sender -> rx @27MHz: 256 bytes
errors 0
PASS
```

In all 3 cases the 256 characters were received, with 0 mismatches and 0 framing errors (run with Verilator 5.042).
In (1) the sender is at exactly 4800 bps and the receiver ticks at 4808 bps (+0.16 %), and it read them despite the difference.

Read the times of `A`. The times are from the falling edge of the start bit, and are the times when `sample` on GP11 became 1.

| What was read | Time of `sample` | Time the line was read (2 clocks earlier) | Middle of that bit | Offset |
| --- | --- | --- | --- | --- |
| start | 136.5 µs | 110.5 µs | 104.2 µs | +6.3 µs |
| bit0 | 344.5 µs | 318.5 µs | 312.5 µs | +6.0 µs |
| bit7 | 1800.5 µs | 1774.5 µs | 1770.8 µs | +3.7 µs |
| stop | 2008.5 µs | 1982.5 µs | 1979.2 µs | +3.3 µs |

- `sample` comes every 208 µs (16 clocks). The line was read 2 clocks (26 µs) earlier, the 2 clocks of the 2-stage input
- The reading times are 3–6 µs later than the middle, because finding the 0 is up to 1 tick (13 µs) late. In this simulation the first clock came 6.5 µs after the falling edge
- One bit of the receiver (208 µs) is shorter than that of the sender (208.33 µs), so the later the bit, the earlier the reading time moves (6.3 → 3.3 µs). If the difference is large, the last bit is read in its neighbor (7-6)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Protocol | UART, TX = DIO0, Baud = 4800, 8 bits, no parity, 1 stop. Put `A` in the send field and press Send |
| Logic | enable DIO0–DIO10. Make one bus from DIO1–DIO8 (DIO8 as MSB, hexadecimal). Add UART decoding to DIO0 (4800 bps, 8N1). The DIO are 3.3 V. Connect the grounds together (0-4) |
| Time base | 250 µs/div (2.5 ms over 10 divisions. One character, 2.08 ms, fits). Sampling 1 MS/s (13 samples on the 13 µs pulse of `SMP`) |
| Trigger | falling edge of DIO0 (start bit). Show 250 µs before the trigger |

Sending with Protocol while watching the same DIO with Logic is the same use as 7-6 of the Analog Discovery book (UART echo).

## Expected Logic screen

The times of the simulation are copied. The falling edge of the start bit is taken as 0 s.
How the Pico 2 clock lines up with the sending time differs every time, so the position of `SMP` moves back and forth within 1 tick (13 µs).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/logic/02-uart-rx.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Receiving 'A', SMP every 208 µs, DATA 0x41
device: ad3
time: 250us/div
start: -250us
sample: 1MHz
signals:
  RXD: dio0 edges -250us=1 0s=0 208.33us=1 416.67us=0 1458.33us=1 1666.67us=0 1875us=1
  SMP: dio10 edges -250us=0 136.5us=1 149.5us=0 344.5us=1 357.5us=0 552.5us=1 565.5us=0 760.5us=1 773.5us=0 968.5us=1 981.5us=0 1176.5us=1 1189.5us=0 1384.5us=1 1397.5us=0 1592.5us=1 1605.5us=0 1800.5us=1 1813.5us=0 2008.5us=1 2021.5us=0
  VALID: dio9 edges -250us=0 2008.5us=1 2021.5us=0
  D7: dio8 low
  D6: dio7 edges -250us=0 2008.5us=1
  D5: dio6 low
  D4: dio5 low
  D3: dio4 low
  D2: dio3 low
  D1: dio2 low
  D0: dio1 edges -250us=0 2008.5us=1
buses:
  DATA: D7..D0 hex
decode:
  UART: uart RXD baud 4800 8N1 ascii
cursors: [143us, 351us]
trigger: RXD falling at 0s
```

</details>

- `A` = 0x41. It comes from the least significant bit as 1, 0, 0, 0, 0, 0, 1, 0
- There are 10 `SMP` pulses: marks of reading in the middle of start, bit0–bit7 and stop (they appear on the pin 26 µs late)
- X1 (143 µs) and X2 (351 µs) are in the middle of the 1st and 2nd `SMP`. ΔX (Δ is delta) = 208 µs (16 clocks), and 1/ΔX = 4.808 kHz is the baud rate of the receiver's ticks
- At the same time as the last `SMP` (stop), `VALID` comes out for one clock and `DATA` becomes 0x41, the same value as the decoded `A`

## Values to check

Simulation values and calculated values. Not measured with the Pico 2 and AD3. Send a character with Protocol, read with Logic, and add the results to the table.

| What to look at | Simulation / calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| interval of `SMP` | 208 µs (16 clocks) | |
| offset of the reading time from the middle of the start bit | 0 to +13 µs (calculated value. +6.3 µs in this simulation) | |
| time `VALID` comes out | 2008.5 µs from the falling edge (middle of the stop bit + 2-stage input) | |
| `DATA` when `A` is sent | 0x41 | |
| mismatches when 0x00–0xFF are sent in a row | 0 (sender at exactly 4800 bps, 256 characters) | |
| LED on the board (`frame_err`) | stays off | |

If you set the Protocol Baud to 9600 and send, the receiver reads characters whose bits are half as long,
and gets a different character or lights the LED with a framing error (what follows from the calculation. 7-6 looks for the allowed range of the difference).

## Verification by simulation

With Verilator 5.042, `uart_rx.v` and `tb_rx.v` were extracted from the text and run again together with the `uart_tx.v` of 7-1.
They are kept as `sim/02-uart-rx.v` and `sim/02-uart-rx-tb.v` (the transmitter is `sim/01-uart-tx.v`).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `uart_rx.v`) | 0 warnings | 0 | Agrees |
| times of `sample` for `A` | 136.5, 344.5 … 1800.5, 2008.5 µs | the same 10 | Agrees |
| `valid` and `data` | 2008.5 µs, 0x41 | 2008.5 µs, 0x41 | Agrees |
| 256 characters in 3 cases | 256 each, errors 0, PASS | same | Agrees |
| offset of the reading time (from the middle) | +6.3, +6.0, +3.7, +3.3 µs | same, calculated from the times | Agrees |

## Results on hardware

On 2026-12-16 the automatic hardware test ([`tests/fpga-hw/`](../../../tests/fpga-hw/README.md) (in Japanese), `npm run fpga:hw -- 7-2`) was run on a Tang Nano 20K.
The `uart_rx` of the text ran at 27 MHz with 16 clocks per bit. Line waveforms made on the PC were played into it inside the FPGA, and the outputs were recorded on every clock.

| Waveform put in | Expected | Hardware |
| --- | --- | --- |
| characters with exactly 16 clocks per bit (0x55, 0x00) | read | read |
| characters with bits 4 % short (0xA3) and 4 % long (0x0F) | read | read |
| a 0 of only 4 clocks (a short glitch) | not taken as the start of a character | not taken |
| a character with no stop bit | `frame_err` becomes 1 | it did |
| `data`, `valid`, `frame_err`, `sample` (1,024 clocks) | same as the simulation | same on every clock |

The next day (2026-12-17) a test that sends for longer was added (`npm run fpga:hw -- 7-10-long`). Of 256 characters sent by the `uart_tx` of 7-1 at 27 MHz and 9600 bps, 0 were wrong.
All 2,000 characters sent without a pause by a sender with bits 4 % long were received correctly too (as the receiver of the echo in 7-10).

**Reading the right characters does not mean that the moment of reading is right.** A circuit with the line delayed by 1 clock on purpose still read every character correctly, and failed only in the waveform comparison.
Because it reads in the middle of the bit, an error of 1 clock does not show in the characters. Check the moment of reading by looking at `SMP` with Logic.

Not checked: operation on the Pico 2, reception when sending with the AD3's Protocol, and the LED on the board.

## Sources

Original work. Ticking at 16 times and reading the middle is a method widely used in UART receivers;
`examples/03-uart` (`uart_rx.v`) in [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) is another way of writing it, counting the clocks of one bit and reading the middle.
How to use the Protocol of the AD3: Digilent's
[Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer).
