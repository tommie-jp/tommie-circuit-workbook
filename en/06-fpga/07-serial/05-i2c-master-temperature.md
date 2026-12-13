---
book: fpga
chapter: 7
id: 7-5
title: I2C Master — Reading a Temperature Sensor
tier: 100
source: 自作
board: —
device: SIM
ja: 9b1985613ecf43d5583c741455ac843c7edbf634
---

# 7-5 I2C Master — Reading a Temperature Sensor

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint, and a PC simulation
> (with a model that imitates the behavior of the LM75) checked 5 reads. The "Values to check" are simulation values and calculated values.

I2C is a communication that **connects many devices to 2 lines (SDA and SCL)**. Unlike SPI (7-4), it does not run a CS line per partner;
it selects the partner by **address**. In this exercise the Soft-FPGA on the Pico 2 is the master and reads the temperature of an LM75 temperature sensor (address 0x48) every 0.5 seconds.
The value read is output as hexadecimal characters by the UART of 7-1.

This exercise goes as far as writing the Verilog and checking it on a PC, and is not built (`device: SIM`). It has no wiring diagram, Analog Discovery 3 or Logic figures.
The pull-up resistors, the circuit built on the Pico 2 and the screens seen with the AD3 are in 7-19.

## Rules of I2C

| Rule | Content |
| --- | --- |
| Lines | SDA (data) and SCL (clock). Both are **open drain**, with only 2 choices: drive 0 or release. The 1 is made by an external pull-up resistor |
| START | SDA goes 1 → 0 while SCL is 1. Start of a communication |
| STOP | SDA goes 0 → 1 while SCL is 1. End of a communication |
| Data | SDA changes while SCL is 0 and does not move while SCL is 1. 1 byte = 8 bits (MSB first). Read on the rising edge of SCL |
| ACK | on the 9th clock after one byte, the receiving side pulls SDA to 0. If it stays 1, it is a NACK (no reply, or "no more needed") |
| Address | the first byte after START = 7-bit address + 1 read/write bit (0 = write, 1 = read) |

## Rules of the LM75 temperature sensor

The temperature sensor is the Texas Instruments **LM75B** (datasheet SNIS153D, 2015-10).

| Item | Value | Place in the datasheet |
| --- | --- | --- |
| supply voltage | 3 V to 5.5 V | 1 Features, 6.3 |
| slave address (7 bits) | 1001 A2 A1 A0. With A2, A1 and A0 tied to GND it is **0x48** | 7.5.1 |
| pointer register | 0 = temperature (read only), 1 = configuration, 2 = THYST, 3 = TOS. **0 right after power-up** | 7.5.8, 7.4 |
| temperature format | 9 bits, two's complement, **1 bit = 0.5 °C**. Returned in 2 bytes, the first byte is the upper one. The data is the upper 9 bits of 16 (the MSB of the lower byte is 0.5 °C) | 7.5.2, 7.5.8 |
| accuracy | ±2 °C (max) from −25 °C to 100 °C | 6.5 |
| conversion interval | 100 ms typical, 300 ms max. **Do not read repeatedly at intervals shorter than 300 ms** | note (5) of 6.5 |
| SCL | up to 400 kHz (period of 2.5 µs (microseconds) or more) | 3 Description, 6.7 (t1) |
| SDA low | 0.4 V or less at 3 mA | 6.6 |
| pull-up | **10 kΩ** on SDA and SCL (stated as a design assumption) | 8.2.1.1 |
| bypass capacitor | 100 nF (and 10 µF) | 8.2.1.1 |

The temperatures in the table of datasheet 7.5.2, turned into the 2 bytes that are read, are as follows.
From the 9-bit value V: upper byte = the upper 8 bits of V, lower byte = the LSB of V made into 0x80 (0x00 if it is 0).

| Temperature | 9-bit value | Upper byte | Lower byte |
| --- | --- | --- | --- |
| +125 °C | 0 1111 1010 (0x0FA) | 0x7D | 0x00 |
| +25 °C | 0 0011 0010 (0x032) | 0x19 | 0x00 |
| +0.5 °C | 0 0000 0001 (0x001) | 0x00 | 0x80 |
| 0 °C | 0 0000 0000 (0x000) | 0x00 | 0x00 |
| −0.5 °C | 1 1111 1111 (0x1FF) | 0xFF | 0x80 |
| −25 °C | 1 1100 1110 (0x1CE) | 0xE7 | 0x00 |
| −55 °C | 1 1001 0010 (0x192) | 0xC9 | 0x00 |

**Conversion formula**: temperature [°C] = (upper byte read as a signed 8-bit value × 2 + MSB of the lower byte) × 0.5.
Example: 0x19 0x80 → (25 × 2 + 1) × 0.5 = 25.5 °C. 0xE7 0x00 → (−25 × 2 + 0) × 0.5 = −25.0 °C.

**What was checked, and what was not.**

- Checked: the values in the table above, read from just one document, the TI datasheet of the LM75B
- Note: the text (7.3.1, 8.2.1.1) also says the operating voltage is 2.7 V, but the specification table (6.3) starts at 3 V. A 3.3 V supply is within either
- Not checked: LM75 parts from other makers and compatible parts (some LM75B parts, such as NXP's, have 11-bit temperature = 0.125 °C). Review the address and format in the datasheet of the part you buy
- In the datasheet, the 3.3 V parts end their part number in `-3` (such as LM75BIM-3) and are specified at 3.3 V. Check the part number on sale before buying

## SCL speed

The clock is **13 µs (76.923 kHz)**, the same as 7-1 to 7-3. One period of SCL is divided into 4 quarter periods, each one clock.
**The period of SCL is 4 clocks = 52 µs (19.23 kHz)** (calculated value), far slower than the 400 kHz limit of the LM75B.

## Order of the communication

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/plantuml/05-i2c-master-temperature.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
participant "Master\n(Pico 2)" as M
participant "LM75\n(0x48)" as S

M -> S : START and 0x90 (address 0x48 + write)
S --> M : ACK
M -> S : 0x00 (pointer = temperature register)
S --> M : ACK
M -> S : repeated START and 0x91 (address 0x48 + read)
S --> M : ACK
S -> M : upper byte
M --> S : ACK
S -> M : lower byte
M --> S : NACK and STOP
@enduml
```

</details>

- First set the pointer to 0, then read. It is 0 right after power-up, so the write could be left out, but it is written every time so that reading still works after the configuration has been changed
- A repeated START (a START with no STOP before it) changes from writing to reading
- After returning NACK ("no more needed") to the last byte, STOP

## Verilog

### i2c_read.v — master

```verilog
// I2C master (standard mode, 100 kHz or below, 7-bit address).
// Performs only the fixed sequence for reading one register of the LM75:
//   START - (ADDR<<1|0) - ACK - PTR - ACK - repeated START - (ADDR<<1|1) - ACK - upper byte - ACK - lower byte - NACK - STOP
// SDA and SCL are only "pull to 0" or "release". The 1 is made by the external pull-up (open drain)
module i2c_read #(
    parameter [6:0] ADDR = 7'h48,   // the LM75 is 0x48 with A2, A1 and A0 tied to GND
    parameter [7:0] PTR  = 8'h00,   // the register to read. 0 is temperature
    parameter integer QTR = 1       // clocks in a quarter period of SCL. 1 gives SCL = clock / 4
) (
    input            clk,
    input            rst,
    input            start,         // 1 for one clock starts the read
    input            sda_in,        // current value of the SDA line (GPIO input)
    output reg       sda_low,       // when 1, pull SDA to GND. When 0, release
    output reg       scl_low,       // when 1, pull SCL to GND. When 0, release
    output           busy,
    output reg       done,          // 1 only on the clock where the read finishes
    output reg       nack,          // if 1 at done, no ACK came back for the address or register number
    output reg [7:0] data_hi,       // upper byte of the temperature
    output reg [7:0] data_lo        // lower byte of the temperature
);
    localparam integer QW = (QTR > 1) ? $clog2(QTR) : 1;

    reg            active;
    reg [5:0]      slot;            // 0-47
    reg [1:0]      ph;              // quarter period within the slot, 0-3
    reg [QW-1:0]   qcnt;
    reg            nack_acc;
    reg [7:0]      sh_in;

    assign busy = active;

    // kind of each slot.
    //  0: START  1-8: address (write)  9: ACK  10-17: register number  18: ACK  19: repeated START
    //  20-27: address (read)  28: ACK  29-36: receive upper byte  37: return ACK
    //  38-45: receive lower byte  46: return NACK  47: STOP
    wire [7:0] addr_w = {ADDR, 1'b0};
    wire [7:0] addr_r = {ADDR, 1'b1};

    // from the slot number, which of the 8 bits (7 first) to output. 3 bits are enough, so only the low bits are used
    wire [2:0] bit_a = 3'd0 - slot[2:0];   // slots 1-8   -> 7-0
    wire [2:0] bit_p = 3'd1 - slot[2:0];   // slots 10-17 -> 7-0
    wire [2:0] bit_r = 3'd3 - slot[2:0];   // slots 20-27 -> 7-0

    // the bit the slot outputs (meaningful only for master -> slave slots).
    reg out_bit;
    always @(*) begin
        out_bit = 1'b1;
        if (slot >= 6'd1  && slot <= 6'd8)  out_bit = addr_w[bit_a];
        if (slot >= 6'd10 && slot <= 6'd17) out_bit = PTR[bit_p];
        if (slot >= 6'd20 && slot <= 6'd27) out_bit = addr_r[bit_r];
        if (slot == 6'd37)                  out_bit = 1'b0;     // return ACK to the upper byte (pull 0)
        if (slot == 6'd46)                  out_bit = 1'b1;     // return NACK to the lower byte (release)
    end

    wire is_start = (slot == 6'd0)  || (slot == 6'd19);
    wire is_stop  = (slot == 6'd47);
    wire is_ackin = (slot == 6'd9)  || (slot == 6'd18) || (slot == 6'd28);
    wire is_din   = (slot >= 6'd29 && slot <= 6'd36) || (slot >= 6'd38 && slot <= 6'd45);
    wire q_last   = (qcnt == QTR[QW-1:0] - 1'b1);

    always @(posedge clk)
        if (rst) begin
            active   <= 1'b0;
            slot     <= 6'd0;
            ph       <= 2'd0;
            qcnt     <= {QW{1'b0}};
            sda_low  <= 1'b0;
            scl_low  <= 1'b0;
            done     <= 1'b0;
            nack     <= 1'b0;
            nack_acc <= 1'b0;
            sh_in    <= 8'h00;
            data_hi  <= 8'h00;
            data_lo  <= 8'h00;
        end else begin
            done <= 1'b0;
            if (!active) begin
                if (start) begin
                    active   <= 1'b1;
                    slot     <= 6'd0;
                    ph       <= 2'd0;
                    qcnt     <= {QW{1'b0}};
                    nack_acc <= 1'b0;
                    sda_low  <= 1'b0;     // start with both bus lines released
                    scl_low  <= 1'b0;
                end
            end else begin
                // ---- move the lines every quarter period (SDA at the head of the slot ph == 0, raise SCL at ph == 1, ...)
                if (qcnt == {QW{1'b0}}) begin
                    case (ph)
                        2'd0: begin
                            // set SDA while keeping SCL low
                            if (is_stop) begin scl_low <= 1'b1; sda_low <= 1'b1; end
                            else begin
                                scl_low <= 1'b1;
                                if (is_start)      sda_low <= 1'b0;          // release (1)
                                else if (is_ackin || is_din) sda_low <= 1'b0;  // leave it to the partner
                                else               sda_low <= ~out_bit;
                            end
                        end
                        2'd1: scl_low <= 1'b0;                                // release SCL to raise it
                        2'd2: begin
                            if (is_start) sda_low <= 1'b1;                    // lower SDA while SCL is high = START
                            if (is_ackin && sda_in) nack_acc <= 1'b1;         // 1 in an ACK slot means no reply
                            if (is_din) sh_in <= {sh_in[6:0], sda_in};        // read in the middle of SCL high
                        end
                        default: begin
                            if (is_stop) sda_low <= 1'b0;                     // release SDA while SCL is high = STOP
                            else scl_low <= 1'b1;                             // lower SCL
                        end
                    endcase
                end
                // ---- advance time
                if (!q_last) qcnt <= qcnt + 1'b1;
                else begin
                    qcnt <= {QW{1'b0}};
                    if (ph != 2'd3) ph <= ph + 2'd1;
                    else begin
                        ph <= 2'd0;
                        // at the end of a slot, store the byte read
                        if (slot == 6'd36) data_hi <= sh_in;
                        if (slot == 6'd45) data_lo <= sh_in;
                        if (slot == 6'd47) begin
                            active <= 1'b0;
                            done   <= 1'b1;
                            nack   <= nack_acc;
                        end else
                            slot <= slot + 6'd1;
                    end
                end
            end
        end
endmodule
```

- The time of one bit is counted as a **slot**; 48 slots are lined up and output START to STOP in a fixed order. Each slot has 4 quarter periods (ph)
- Within a slot, ph 0 sets SDA with SCL kept at 0, ph 1 releases SCL to 1, ph 2 (the middle of SCL = 1) reads SDA, and ph 3 returns SCL to 0
- `sda_low` and `scl_low` are 1 only when "pulling to 0". A 1 is not driven but **released** (open drain)
- In the ACK slots (9, 18, 28) SDA is released, and if 1 is seen at ph 2, `nack_acc` is set. The NACK goes out as `nack`
- It cannot be used with partners that stretch SCL (clock stretching). No mention of stretching was found in the LM75B datasheet

### i2c_temp_top.v — reads every 0.5 s and outputs on UART

```verilog
// Reads the temperature register of the LM75 every 0.5 s and outputs the 2 bytes in hex on UART. The top level to put on the Pico 2
//   when read      "19 80\r\n"   (upper byte, lower byte)
//   when no reply  "ERR\r\n"
module i2c_temp_top #(
    parameter CLK_HZ = 76_923,
    parameter BAUD   = 4800
) (
    input  clk,
    input  rst,
    input  sda_in,      // GP4  value of the SDA line
    output sda_low,     // GP4  when 1, output 0; when 0, make it an input (the external pull-up makes the 1)
    output scl_low,     // GP5  same as above
    output txd          // GP15 UART TXD
);
    localparam integer HALF = CLK_HZ / 2;
    localparam integer W    = $clog2(HALF);

    reg [W-1:0] tcnt;
    reg         rd_start;
    wire        rd_busy, rd_done, rd_nack;
    wire [7:0]  t_hi, t_lo;

    i2c_read #(.ADDR(7'h48), .PTR(8'h00), .QTR(1)) u_rd (
        .clk(clk), .rst(rst), .start(rd_start), .sda_in(sda_in),
        .sda_low(sda_low), .scl_low(scl_low), .busy(rd_busy), .done(rd_done),
        .nack(rd_nack), .data_hi(t_hi), .data_lo(t_lo));

    // ---- make the result into one line and send it to the UART
    reg [7:0] hi, lo;
    reg       err;
    reg [2:0] idx;       // number of the next character to send
    reg [2:0] len;       // characters per line. 7 (2 hex digits + space + 2 digits + CR LF) or 5 (ERR + CR LF)
    reg       sending;
    reg       tx_start;
    reg [7:0] tx_data;
    wire      tx_busy;

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(tx_data), .start(tx_start), .txd(txd), .busy(tx_busy));

    function [7:0] hex(input [3:0] n);
        hex = (n < 4'd10) ? (8'h30 + {4'd0, n}) : (8'h37 + {4'd0, n});   // 0-9 from 0x30, A-F from 0x41
    endfunction

    function [7:0] ch(input [2:0] i, input [7:0] h, input [7:0] l, input e);
        if (e)
            case (i)
                3'd0:    ch = "E";
                3'd1:    ch = "R";
                3'd2:    ch = "R";
                3'd3:    ch = 8'h0D;
                default: ch = 8'h0A;
            endcase
        else
            case (i)
                3'd0:    ch = hex(h[7:4]);
                3'd1:    ch = hex(h[3:0]);
                3'd2:    ch = " ";
                3'd3:    ch = hex(l[7:4]);
                3'd4:    ch = hex(l[3:0]);
                3'd5:    ch = 8'h0D;
                default: ch = 8'h0A;
            endcase
    endfunction

    always @(posedge clk)
        if (rst) begin
            tcnt     <= {W{1'b0}};
            rd_start <= 1'b0;
            hi       <= 8'h00;
            lo       <= 8'h00;
            err      <= 1'b0;
            idx      <= 3'd0;
            len      <= 3'd0;
            sending  <= 1'b0;
            tx_start <= 1'b0;
            tx_data  <= 8'h00;
        end else begin
            rd_start <= 1'b0;
            tx_start <= 1'b0;

            // start a read every 0.5 s (LM75 conversion takes about 100 ms. Do not read again within 300 ms)
            if (tcnt == HALF[W-1:0] - 1'b1) begin
                tcnt <= {W{1'b0}};
                if (!rd_busy && !sending) rd_start <= 1'b1;
            end else
                tcnt <= tcnt + 1'b1;

            // when read, make it into one line
            if (rd_done) begin
                hi      <= t_hi;
                lo      <= t_lo;
                err     <= rd_nack;
                len     <= rd_nack ? 3'd5 : 3'd7;
                idx     <= 3'd0;
                sending <= 1'b1;
            end

            // send one character at a time
            if (sending && !tx_busy && !tx_start) begin
                if (idx == len)
                    sending <= 1'b0;
                else begin
                    tx_data  <= ch(idx, hi, lo, err);
                    tx_start <= 1'b1;
                    idx      <= idx + 3'd1;
                end
            end
        end
endmodule
```

- The read interval is 0.5 s (38 461 clocks), longer than the 300 ms maximum conversion time of the LM75B
- The line output is `19 80` and CR LF (7 characters). With no reply it is `ERR` and CR LF (5 characters). The `uart_tx.v` of 7-1 is used as it is
- Hex digits 0–9 start from 0x30 and A–F from 0x41 (the `hex` function). 0x0A is 0x37 + 10 = 0x41, 'A'

The Verilator lint passes with no warnings (`verilator --lint-only -Wall --top-module i2c_temp_top i2c_temp_top.v i2c_read.v uart_tx.v`, checked).

### Pico 2 pin assignment

How to build it is in 5-3 and 5-7 (the model is `verilator-TD4/main.cpp` in [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4)).

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | changed 0 → 1 and evaluated by a timer interrupt **every 13 µs** (5-7) |
| `rst` | (no pin) | — | 1 for the first clock after start-up only |
| `sda_in` | GP4 | input | value of the SDA line. The internal pull-up is not used (left to the external 10 kΩ) |
| `sda_low` | GP4 | output (drives 0) / input | when 1, **make it an output and drive 0**. When 0, **return it to input** (never drives 1) |
| `scl_low` | GP5 | output (drives 0) / input | same as above |
| `txd` | GP15 | output | outputs 1 (idle) right after start-up |

Switching the GPIO direction every clock with `sda_low` and `scl_low` (an application of 5-3: the output value is always 0 and only the direction is switched)
has not been checked by running it.

## Run it — simulation on a PC

`i2c_temp_top` is connected to a testbench model that imitates the behavior of the LM75 (returns ACK on an address match, takes the pointer, and returns 2 bytes, upper then lower)
and to a receiver that reads the UART output at 4800 bps. SDA and SCL are 0 if either side pulls 0,
and 1 if both release (the external pull-up). The temperature value is changed partway, and the line output for each read is observed.

```verilog
`timescale 1ns / 1ps
// Connects i2c_temp_top to a model imitating the LM75 (address ADDR, selects the temperature register by the pointer, returns 2 bytes upper then lower)
// and reads and prints the UART output (4800 bps). SDA and SCL are open drain (0 if either side pulls 0)
module tb_i2c;
    parameter [6:0] MODEL_ADDR = 7'h48;

    reg clk;
    initial begin
        clk = 1'b0;
        forever #6500 clk = ~clk;          // 13 us
    end
    reg rst;

    wire sda_low, scl_low, txd;
    reg  slv_low;                           // the model pulls SDA to 0
    wire sda = ~(sda_low | slv_low);        // the external pull-up makes the 1
    wire scl = ~scl_low;

    i2c_temp_top dut (.clk(clk), .rst(rst), .sda_in(sda),
                      .sda_low(sda_low), .scl_low(scl_low), .txd(txd));

    // ---- LM75 model
    reg [7:0] t_hi, t_lo, ptr_reg;
    integer   n_read;
    task automatic recv_byte(output [7:0] b);
        integer i;
        begin
            b = 8'h00;
            for (i = 0; i < 8; i = i + 1) begin
                @(posedge scl);
                b = {b[6:0], sda};
            end
        end
    endtask
    task automatic send_ack;
        begin
            @(negedge scl); slv_low = 1'b1;     // pull 0 during the SCL after the 8th bit
            @(negedge scl); slv_low = 1'b0;
        end
    endtask
    task automatic send_byte(input [7:0] v, output ack);
        integer i;
        begin
            slv_low = ~v[7];                    // right after the previous negedge, so put out the MSB here
            for (i = 6; i >= 0; i = i - 1) begin
                @(negedge scl);
                slv_low = ~v[i];
            end
            @(negedge scl);
            slv_low = 1'b0;                     // release on the 9th clock. The master returns ACK or NACK
            @(posedge scl);
            ack = ~sda;
            @(negedge scl);                     // put out the MSB of the next byte right after this negedge
        end
    endtask

    reg [7:0] rb;
    reg       a;
    initial begin
        slv_low = 1'b0; t_hi = 8'h19; t_lo = 8'h80; ptr_reg = 8'h00; n_read = 0;
        forever begin
            @(negedge sda);
            if (scl) begin                          // START
                recv_byte(rb);
                if (rb[7:1] == MODEL_ADDR && !rb[0]) begin
                    send_ack;
                    recv_byte(rb);                  // pointer
                    ptr_reg = rb;
                    send_ack;
                    @(negedge sda);                 // repeated START
                    recv_byte(rb);
                    if (rb[7:1] == MODEL_ADDR && rb[0]) begin
                        send_ack;
                        send_byte(t_hi, a);
                        send_byte(t_lo, a);         // nothing after the master's NACK
                        slv_low = 1'b0;
                        n_read = n_read + 1;
                    end
                end else begin
                    // if it is not our address, return no ACK (SDA stays 1)
                end
            end
        end
    end

    // ---- UART reception (exactly 4800 bps)
    localparam real BIT_NS = 1.0e9 / 4800.0;
    reg [7:0] rx;
    integer   b;
    integer   nchar = 0;
    reg [8*8-1:0] line;
    integer   ll = 0;
    initial begin
        #1000;
        forever begin
            @(negedge txd);
            #(BIT_NS * 1.5);
            for (b = 0; b < 8; b = b + 1) begin
                rx[b] = txd;
                #(BIT_NS);
            end
            nchar = nchar + 1;
            if (rx == 8'h0A) begin
                $display("  uart line (%0d reads): %0s", n_read, line);
                line = 0; ll = 0;
            end else if (rx != 8'h0D) begin
                line = {line[8*7-1:0], rx};
                ll = ll + 1;
            end
        end
    end

    // ---- logging of edges (the first read. Source of the logic figure)
    realtime t0, tlast;
    integer  go = 0;
    always @(sda or scl) begin
        if (!rst && n_read < 2 && (go == 0 || $realtime - t0 < 2700000.0)) begin
            if (go == 0) t0 = $realtime;
            $display("EDGE %9.1f scl=%b sda=%b", ($realtime - t0) / 1000.0, scl, sda);
            go = go + 1;
        end
    end

    // ---- edges of the UART TXD (the first line. Times from the first START)
    realtime tstart_i2c;
    reg got_start = 0;
    always @(negedge sda) if (scl && !got_start && !rst) begin tstart_i2c = $realtime; got_start = 1; end
    always @(txd)
        if (got_start && n_read < 2 && $realtime - tstart_i2c < 22000000.0)
            $display("TXD %9.1f %b", ($realtime - tstart_i2c) / 1000.0, txd);

    initial begin
        #4000000000 $finish;               // cutoff for the no-reply test (4 s)
    end

    initial begin
        rst = 1'b1;
        #26000 rst = 1'b0;
        wait (n_read == 1);
        #(12 * BIT_NS * 7);
        $display("--- change the temperature to -25.0 C (0xE7 0x00)");
        t_hi = 8'hE7; t_lo = 8'h00;
        wait (n_read == 2); wait (n_read == 3);
        #(12 * BIT_NS * 7);
        $display("--- 0x7D 0x00 (+125 C)");
        t_hi = 8'h7D; t_lo = 8'h00;
        wait (n_read == 5);
        #(12 * BIT_NS * 7);
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_i2c tb_i2c.v i2c_temp_top.v i2c_read.v uart_tx.v
./obj_dir/Vtb_i2c
```

```text
  uart line (1 reads): 19 80
--- change the temperature to -25.0 C (0xE7 0x00)
  uart line (2 reads): E7 00
  uart line (3 reads): E7 00
--- 0x7D 0x00 (+125 C)
  uart line (4 reads): 7D 00
  uart line (5 reads): 7D 00
```

(Run with Verilator 5.042. The `EDGE` and `TXD` lines (the edge times that are the source of the figures in 7-19) are left out. A read happens every 0.5 s, so each line after a temperature change appears twice.)

## Values to check (values obtained by running the simulation)

| Temperature register of the model | Characters on one line | Temperature by the formula |
| --- | --- | --- |
| 0x19 0x80 | `19 80` | 25.5 °C |
| 0xE7 0x00 | `E7 00` | −25.0 °C |
| 0x7D 0x00 | `7D 00` | +125.0 °C |
| (model address set to 0x49) | `ERR` | no reply |

- One communication takes 2.457 ms from START to STOP (48 slots × 52 µs minus half a slot at each end)
- With a different address, SDA stays 1 at the address ACK, so the result is `ERR` (reproduced with `-GMODEL_ADDR=7'h49`)

## Verification by simulation

With Verilator 5.042, `i2c_read.v`, `i2c_temp_top.v` and `tb_i2c.v` were extracted from the text and run again together with the `uart_tx.v` of 7-1.
They are kept as `sim/05-i2c-master-temperature.v` `sim/05-i2c-master-temperature-top.v` `sim/05-i2c-master-temperature-tb.v`
(the transmitter is `sim/01-uart-tx.v`).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `i2c_temp_top` as top) | 0 warnings | 0 | Agrees |
| UART lines | `19 80`, `E7 00` twice, `7D 00` twice | same | Agrees |
| model address set to 0x49 | `ERR` | `ERR` every time | Agrees |
| length of one communication | 2.457 ms | STOP at 2457 µs | Agrees |

The response of a real LM75, the SDA direction switching (GPIO) and the voltage values need hardware and have not been checked (7-19).

## Sources

Original work. The address, registers, temperature format, voltages, conversion time and pull-up value of the LM75B were read from the tables and text of the Texas Instruments
[LM75B, LM75C datasheet (SNIS153D, 2015-10)](https://www.ti.com/lit/ds/symlink/lm75b.pdf).
The definitions of I2C START, STOP and ACK: [SLVA704 Understanding the I2C Bus](https://www.ti.com/lit/an/slva704/slva704.pdf).
The exercise that drives the LM75 from the AD3 is en/02-analog-discovery/07-logic/04-i2c-temperature.md (5 V, AD3 as master).
