---
book: fpga
chapter: 7
id: 7-4
title: SPI Master
tier: 100
source: 自作
board: —
device: SIM
ja: 6175175f795f7ba6b761d261e024a71c9f358480
---

# 7-4 SPI Master

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint, and a PC simulation
> (with a model that imitates the behavior of the 74HC595) checked 6 transfers. The "Values to check" are simulation values.

SPI is a synchronous communication that **has a clock line**. UART (7-1 to 7-3) has no clock, and both sides agreed on the baud rate.
In SPI the sending side (master) outputs the clock SCK, and the receiving side (slave) reads the line on its rising edge.
There is no need to worry about baud rate errors, but there are more lines.

| Line | Direction (seen from the master) | Role |
| --- | --- | --- |
| SCK | output | clock. Made by the master |
| MOSI | output | data from the master to the slave |
| MISO | input | data from the slave to the master |
| CS | output | the line that selects the slave. The slave works only while it is 0 |

This exercise is written in **mode 0** (SCK waits at 0, data is read on the rising edge), 8 bits, most significant bit first (MSB first).
The partner is a 74HC595 (an 8-bit shift register, the standard IC for adding 8 more LEDs).
The 74HC595 is not an IC made as an SPI slave, but connected as follows it works as an SPI slave.

| 74HC595 pin | Connected to | Role in SPI |
| --- | --- | --- |
| SER (pin 14) | MOSI | data input |
| SRCLK (pin 11) | SCK | shift clock. Takes in SER on the rising edge |
| RCLK (pin 12) | CS | on the rising edge, copies the contents of the shift register to the outputs QA–QH |
| QH' (pin 9) | MISO | the last stage of the shift register. The character sent before comes out one bit at a time |

CS is 0 only while sending and goes back to 1 at the end of sending. This **rising edge is the rising edge of RCLK**, so
the moment the 8 bits have been sent, they go out to the LEDs all at once. Half-sent values do not appear on the LEDs.

This exercise goes as far as writing the Verilog and checking it on a PC, and is not built (`device: SIM`). It has no wiring diagram, Analog Discovery 3 or Logic figures.
Putting it on the Pico 2 and watching it with the LEDs of the 74HC595 and the AD3 is 7-18.

## Clock and SCK speed

The clock is **13 µs (microseconds, 76.923 kHz)**, the same as 7-1 to 7-3. SCK is inverted every 2 clocks, making **one period 4 clocks = 52 µs (19.23 kHz)**.
One character (8 bits) is 8 × 52 = 416 µs. The upper limit of SRCLK of the 74HC595 in the datasheet table is 5 MHz at 2 V
(SN74HC595, −40 to 85 °C), so there is plenty of margin for 19 kHz.

## State diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/plantuml/04-spi-master.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

[*] --> IDLE : reset
IDLE --> LOW : start\n(CS to 0, MSB on MOSI)
LOW --> HIGH : after HALF clocks\n(read MISO, SCK to 1)
HIGH --> LOW : after HALF clocks, fewer than 8 bits\n(SCK to 0, next bit on MOSI)
HIGH --> END : after HALF clocks, 8th bit\n(SCK to 0)
END --> IDLE : CS to 1, done for 1 clock
@enduml
```

</details>

- MOSI changes **while SCK is 0**. The slave reads the moment SCK rises to 1, so before the read it has been stable for HALF clocks (26 µs)
- MISO is read as the value **just before SCK is raised to 1**. QH' of the 74HC595 changes after the rising edge of SRCLK (tpd in the datasheet is 13 ns typical, the value at 5 V), so
  the value just before raising is the previous bit, already settled. MISO changes only right after the master's own SCK, so no 2-stage synchronizer (9-2) is added
- This order of reading just before raising SCK can be used as it is with other SPI partners that read data on the rising edge

## Verilog

### spi_master.v — master

```verilog
// SPI master (mode 0, 8 bits, MSB first). Set start to 1 for one clock to send data.
// Half a period of SCK is HALF clocks. cs_n is 0 only while one character is sent.
// MOSI changes on the falling side of SCK (while SCK = 0), and MISO is read just before SCK rises
module spi_master #(
    parameter HALF = 2                 // half period of SCK (clocks). 2 gives SCK = clock / 4
) (
    input            clk,
    input            rst,
    input            start,
    input      [7:0] tx_data,
    input            miso,
    output reg       sck,
    output reg       mosi,
    output reg       cs_n,
    output           busy,
    output reg       done,             // 1 only on the clock where sending finishes
    output reg [7:0] rx_data           // the 8 bits read, when done
);
    localparam integer W = (HALF > 1) ? $clog2(HALF) : 1;
    localparam [1:0] S_IDLE = 2'd0, S_LOW = 2'd1, S_HIGH = 2'd2, S_END = 2'd3;

    reg [1:0]   state;
    reg [W-1:0] cnt;      // clocks within the half period
    reg [2:0]   nbit;     // bits sent (0-7)
    reg [7:0]   tx_sh;    // bits to send. Out from the top
    reg [7:0]   rx_sh;    // bits read. In at the bottom
    wire        last = (cnt == HALF[W-1:0] - 1'b1);

    assign busy = (state != S_IDLE);

    always @(posedge clk)
        if (rst) begin
            state   <= S_IDLE;
            sck     <= 1'b0;
            mosi    <= 1'b0;
            cs_n    <= 1'b1;
            done    <= 1'b0;
            rx_data <= 8'h00;
            cnt     <= {W{1'b0}};
            nbit    <= 3'd0;
            tx_sh   <= 8'h00;
            rx_sh   <= 8'h00;
        end else begin
            done <= 1'b0;
            case (state)
                S_IDLE:
                    if (start) begin
                        cs_n  <= 1'b0;
                        tx_sh <= {tx_data[6:0], 1'b0};
                        mosi  <= tx_data[7];       // the first bit is put out before SCK rises
                        nbit  <= 3'd0;
                        cnt   <= {W{1'b0}};
                        state <= S_LOW;
                    end
                S_LOW:                              // half period with SCK = 0
                    if (last) begin
                        rx_sh <= {rx_sh[6:0], miso};   // read MISO just before rising
                        sck   <= 1'b1;
                        cnt   <= {W{1'b0}};
                        state <= S_HIGH;
                    end else
                        cnt <= cnt + 1'b1;
                S_HIGH:                             // half period with SCK = 1
                    if (last) begin
                        sck <= 1'b0;
                        cnt <= {W{1'b0}};
                        if (nbit == 3'd7) state <= S_END;
                        else begin
                            mosi  <= tx_sh[7];     // put out the next bit while SCK = 0
                            tx_sh <= {tx_sh[6:0], 1'b0};
                            nbit  <= nbit + 3'd1;
                            state <= S_LOW;
                        end
                    end else
                        cnt <= cnt + 1'b1;
                default: begin                      // S_END: raise CS and finish
                    cs_n    <= 1'b1;
                    rx_data <= rx_sh;
                    done    <= 1'b1;
                    state   <= S_IDLE;
                end
            endcase
        end
endmodule
```

- `HALF` is the number of clocks in half a period of SCK. With `HALF = 2`, SCK is 1/4 of the clock
- `tx_sh` shifts left one bit at a time, and the top bit `tx_sh[7]` goes out on MOSI. `rx_sh` takes the bits read in at the bottom
- While sending (`busy`), `start` is not accepted. After 8 bits, `cs_n` goes back to 1 and `done` is 1 for one clock only

### spi_top.v — sends 0x5A and 0xA5 alternately every 0.5 s

```verilog
// Sends 0x5A and 0xA5 alternately to the 74HC595 every 0.5 s. The top level to put on the Pico 2.
// The previous character comes back from QH' (MISO) of the 74HC595. If it matches, ok is set to 1
module spi_top #(
    parameter CLK_HZ = 76_923
) (
    input  clk,
    input  rst,
    input  miso,       // GP2   QH' of the 74HC595 (pin 9)
    output sck,        // GP3   SRCLK of the 74HC595 (pin 11)
    output mosi,       // GP5   SER of the 74HC595 (pin 14)
    output cs_n,       // GP4   RCLK of the 74HC595 (pin 12). Copied to outputs QA-QH on the rising edge
    output ok          // GP25  1 if the returned character equals the previous one sent (LED on the Pico 2 board)
);
    localparam integer HALF_S = CLK_HZ / 2;               // clocks in 0.5 s
    localparam integer W      = $clog2(HALF_S);

    reg [W-1:0] tcnt;
    reg         start;
    reg [7:0]   data;        // the next character to send
    reg [7:0]   last_sent;   // the previous character sent. It comes back from MISO in the next transfer
    reg [7:0]   expect_rx;   // the character that should come back during the current transfer
    reg         ok_r;
    wire        busy, done;
    wire [7:0]  rx_data;

    spi_master #(.HALF(2)) u_spi (
        .clk(clk), .rst(rst), .start(start), .tx_data(data), .miso(miso),
        .sck(sck), .mosi(mosi), .cs_n(cs_n), .busy(busy), .done(done), .rx_data(rx_data));

    assign ok = ok_r;

    always @(posedge clk)
        if (rst) begin
            tcnt      <= {W{1'b0}};
            start     <= 1'b0;
            data      <= 8'h5A;
            last_sent <= 8'h00;
            expect_rx <= 8'h00;
            ok_r      <= 1'b0;
        end else begin
            start <= 1'b0;
            if (tcnt == HALF_S[W-1:0] - 1'b1) begin
                tcnt  <= {W{1'b0}};
                start <= !busy;                  // spi_master takes data on the next clock (skipped while sending)
            end else
                tcnt <= tcnt + 1'b1;

            if (start) begin
                expect_rx <= last_sent;
                last_sent <= data;
                data      <= ~data;              // 0x5A <-> 0xA5
            end
            if (done) ok_r <= (rx_data == expect_rx);
        end
endmodule
```

- 0x5A (0101 1010) and 0xA5 (1010 0101) are a pair with inverted bits. The LEDs QA–QD are 0, 1, 0, 1 for 0x5A and 1, 0, 1, 0 for 0xA5, and light alternately every 0.5 s
- The 74HC595 returns the previous character from QH'. `expect_rx` remembers the previous character and compares it with the character read at `done`.
  Only the first time, the contents of the 74HC595 are undefined right after power-up, so they do not match (GP25 stays 0)

The Verilator lint passes with no warnings (`verilator --lint-only -Wall --top-module spi_top spi_top.v spi_master.v`, checked).

## Run it — simulation on a PC

`spi_top` is connected to a testbench model that imitates the behavior of the 74HC595 (takes in SER on the rising edge of SRCLK, copies to the outputs on the rising edge of RCLK, QH' is the top stage).
Over 6 transfers, check that the character on the LEDs (QA–QH) and the character returned from MISO are right.

```verilog
`timescale 1ns / 1ps
// Connects spi_top to a model imitating the 74HC595 (takes SER on SRCLK rise, copies to outputs on RCLK rise, QH' is the top stage)
// and checks that the character sent appears on QA-QH and that the previous character returns on MISO in the next transfer
module tb_spi;
    reg clk;
    initial begin
        clk = 1'b0;
        forever #6500 clk = ~clk;                // 13 us
    end
    reg rst;
    wire sck, mosi, cs_n, ok;
    wire qh_p;

    // ---- 74HC595 model
    reg [7:0] sh;      // shift register (sh[7] goes out on QH')
    reg [7:0] q;       // output latch (QA = q[0] … QH = q[7])
    initial begin sh = 8'hC3; q = 8'h00; end    // undefined right after power-up. Set to an arbitrary value
    always @(posedge sck) sh <= {sh[6:0], mosi}; // shift up and put SER into the bottom
    always @(posedge cs_n) q <= sh;              // to the outputs on the rising edge of RCLK = CS
    assign qh_p = sh[7];

    spi_top dut (.clk(clk), .rst(rst), .miso(qh_p), .sck(sck), .mosi(mosi), .cs_n(cs_n), .ok(ok));

    // ---- logging
    realtime tcs;
    integer  nxfer = 0;
    integer  nsck = 0;
    always @(posedge sck) nsck = nsck + 1;
    always @(negedge cs_n) tcs = $realtime;
    real tlow;
    always @(posedge cs_n)
        if (!rst) begin
            nxfer = nxfer + 1;
            tlow = $realtime - tcs;
            #40000;                                 // print after the outputs and ok have been updated
            $display("transfer %0d: CS low %6.1f us, QA-QH = %b (0x%02h)  ok(GP25) = %b",
                     nxfer, tlow / 1000.0, q, q, ok);
        end

    // print the edges of the 2nd transfer (sends 0xA5, the previous 0x5A returns) as times from the falling edge of CS
    always @(sck or mosi or cs_n or qh_p)
        if (!rst && nxfer == 1 && $realtime - tcs < 600000)
            $display("  edge %9.3f us  cs_n=%b sck=%b mosi=%b miso=%b", ($realtime - tcs) / 1000.0, cs_n, sck, mosi, qh_p);

    initial begin
        rst = 1'b1;
        #26000 rst = 1'b0;
        wait (nxfer == 6);
        #60000;
        $display("SCK rising edges: %0d (6 transfers x 8)", nsck);
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_spi tb_spi.v spi_top.v spi_master.v
./obj_dir/Vtb_spi
```

```text
transfer 1: CS low  429.0 us, QA-QH = 01011010 (0x5a)  ok(GP25) = 0
transfer 2: CS low  429.0 us, QA-QH = 10100101 (0xa5)  ok(GP25) = 1
transfer 3: CS low  429.0 us, QA-QH = 01011010 (0x5a)  ok(GP25) = 1
transfer 4: CS low  429.0 us, QA-QH = 10100101 (0xa5)  ok(GP25) = 1
transfer 5: CS low  429.0 us, QA-QH = 01011010 (0x5a)  ok(GP25) = 1
transfer 6: CS low  429.0 us, QA-QH = 10100101 (0xa5)  ok(GP25) = 1
SCK rising edges: 48 (6 transfers x 8)
```

(Run with Verilator 5.042. The `edge` lines print the edges of the 2nd transfer as times from the falling edge of CS (the source of the figure in 7-18). The output above leaves out the `edge` lines.)

## Values to check (values obtained by running the simulation)

- The 2nd transfer sends 0xA5, the previous 0x5A comes back from MISO, and `ok(GP25) = 1`. It stays 1 after that
  (the 1st time, the contents of the model 74HC595 were set to the arbitrary power-up value 0xC3, so the returned value does not match and it is 0)
- QA–QH show the character sent as it is (for 0x5A, QA = 0, QB = 1, QC = 0, QD = 1)
- SCK rises 8 times per transfer, 48 times in 6. CS is 0 for 429 µs (8 periods of SCK = 416 µs plus 13 µs before and after)

## Verification by simulation

With Verilator 5.042, `spi_master.v`, `spi_top.v` and `tb_spi.v` were extracted from the text and run again.
They are kept as `sim/04-spi-master.v` `sim/04-spi-master-top.v` `sim/04-spi-master-tb.v`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `spi_top` as top) | 0 warnings | 0 | Agrees |
| 6 transfers | QA–QH = 0x5A and 0xA5 alternately, CS low for 429.0 µs | same | Agrees |
| `ok` (GP25) | 0 the 1st time, 1 from the 2nd on | same | Agrees |
| SCK rising edges | 48 | 48 | Agrees |
| port table of the top level (GP numbers) | `miso` GP2, `sck` GP3, `cs_n` GP4, `mosi` GP5 | only the Verilog comments had different numbers | **Fixed** |

What was fixed: the port comments of `spi_top.v` said GP4 = miso, GP2 = sck, GP3 = mosi, GP5 = cs_n,
which disagreed with the schematic, wiring diagram and pin assignment table of 7-18 (GP2 = MISO, GP3 = SCK, GP4 = CS, GP5 = MOSI).
The comments were fixed to match the schematic. The behavior of the signals does not change.

The delays of the 74HC595 and the LED currents need hardware and have not been checked (7-18).

## Sources

Original work. The function, pins, voltage range, clock limit and typical delays of the 74HC595 were read from the tables of the Texas Instruments
[SN54HC595, SN74HC595 datasheet (SCLS041J, 2021-10)](https://www.ti.com/lit/ds/symlink/sn74hc595.pdf).
The SPI terms are the ones in general use.
The circuit that connects the 74HC595 to LEDs is en/01-circuits/10-logic/06-shift-register.md.
