---
book: fpga
chapter: 15
id: 15-3
title: Read and Write the SDRAM of the 20K — Initialization, Refresh, CAS Latency
tier: 200
source: 自作
board: BB
device: FPGA
ja: 6e78e8590c327bda933681070e0e4fc337dada5b
---

# 15-3 Read and Write the SDRAM of the 20K — Initialization, Refresh, CAS Latency

> [!WARNING]
> **On a real Tang Nano 20K, it has been checked that every word can be written and read back and that the refresh is effective** (2026-12-16 and 17, "Results on hardware" below).
> The light of the result LEDs, running from batteries, and the margin when the temperature or supply changes have not been looked at.
> Fig. 2 and the times such as the refresh interval are values of a simulation that uses a home-made SDRAM model.

The FPGA of the Tang Nano 20K (GW2AR-18) holds **64 Mbit of SDRAM** inside its package. That is about 80 times the block RAM (828 kbit),
enough for a screen image or the main memory of a CPU. But it is not like SRAM, where putting out an address gives the value: **you use it by sending commands in order**.

In this exercise you make a small controller that issues the commands, write all 2 097 152 words of 32 bits, and read them back.
There are 3 things to learn: **initialization** right after power-on, **refresh**, which keeps the contents from fading if left alone, and **CAS latency**, the delay before read data comes out.

The Analog Discovery 3 is not used (the SDRAM wires are connected inside the package and no pins come out). The wiring diagram shows only the wiring that runs the board on batteries (Fig. 3).
The screen figure is the command sequence drawn with simulation times (Fig. 2).

## Inside the SDRAM

| Item | Value | Source |
| --- | --- | --- |
| capacity | 64 Mbit. 512 K words × 4 banks × 32 bits | Gowin DS226 |
| inside one bank | 2048 rows × 256 columns × 32 bits | (same) |
| address wires | 11 (11 for the row, the lower 8 for the column) and 2 for the bank | (same) |
| refresh | 4096 times in 64 ms | (same) |
| CAS latency | 2 or 3 | (same) |
| power supply | 3.3 V | (same) |

One bit of SDRAM is a small capacitor, and its charge leaks away in a few tens of ms. Send a **refresh** command, and the SDRAM reads one row inside and writes it back.
4096 of them make one round, so keep sending **one every 15.625 µs (microseconds)** (64 ms ÷ 4096).

### Commands

A command is the set of 4 wires `CS#`, `RAS#`, `CAS#` and `WE#`, read at the rising edge of the clock. This exercise uses 7.

| Command | CS# RAS# CAS# WE# | On the address wires | What it does |
| --- | --- | --- | --- |
| NOP | 0 1 1 1 | — | nothing |
| PRECHARGE | 0 0 1 0 | A10 = 1 for all banks | closes the open row |
| REFRESH | 0 0 0 1 | — | rewrites one row |
| MODE | 0 0 0 0 | the setting value | writes the mode register |
| ACTIVE | 0 0 1 1 | bank and row | opens a row |
| READ | 0 1 0 1 | bank and column. A10 = 1 closes it automatically after the read | reads one word |
| WRITE | 0 1 0 0 | (same) | writes one word |

To read one word, open the row with ACTIVE and give the column with READ. The address is sent in two parts, so 11 address wires are enough.

### Waiting times

DS226 has no table of the waiting times between commands. So the values of the slowest grade (-7) of a general part with the same organization (512 K words × 4 banks × 32 bits),
the Winbond W9864G2JH, were borrowed. **Whether the chip inside the GW2AR-18 is this part is not verified**.
One clock at 27 MHz is 37.04 ns, so every wait is covered by 1 or 2 clocks. The controller waits one extra clock each.

| Wait | Datasheet value | Clocks at 27 MHz | Controller value |
| --- | --- | --- | --- |
| power-on to the first command | 200 µs | 5400 | 8192 (303 µs) |
| PRECHARGE → next command (tRP) | 20 ns | 1 | 2 |
| REFRESH → next command (tRC) | 65 ns | 2 | 3 |
| MODE → next command (tRSC) | 2 clocks | 2 | 3 |
| ACTIVE → READ or WRITE (tRCD) | 20 ns | 1 | 2 |
| WRITE → next ACTIVE (tWR + tRP) | 2 clocks + 20 ns | 3 | 5 |
| refresh interval | 15.625 µs or less | 421 or less | 400 (14.8 µs). If in the middle of a read or write, wait until it ends |

## The controller

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/plantuml/03-sdram-20k.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam state {
  BackgroundColor #FFF8E1
}
title Fig. 1 Initialization (top 4) runs once; then it leaves IDLE for read, write or refresh and returns

state "WAIT\nwait 8192 clocks" as W
state "PRE\nclose all banks" as P
state "REF\nrefresh" as R
state "MODE\nmode register" as M
state "IDLE" as I
state "ACT\nopen a row" as A
state "RW\nREAD or WRITE" as RW
state "RDWAIT\ntake the data" as RD

[*] --> W
W --> P
P --> R
R --> R : 8 times in initialization
R --> M : after 8 times
M --> I
I --> R : every 400 clocks
R --> I : after initialization
I --> A : req
A --> RW
RW --> I : written
RW --> RD : read
RD --> I
@enduml
```

</details>

Between states, 1 to 3 clocks of NOP are inserted (`S_GAP`; left out of the figure).

```verilog
// A small SDR SDRAM controller. One read or write is one word (32 bits). CAS latency 2, burst 1.
// Commands are issued at the rising edge of clk. The clock sent to the SDRAM is clk inverted in the top level,
// so the SDRAM reads in the middle of each command (the falling edge of clk)
module sdram_ctrl #(
    parameter integer T_INIT   = 8192,   // wait after power-on (clocks). 303 µs at 27 MHz (200 µs or more)
    parameter integer REF_CLKS = 400,    // refresh interval (clocks). 14.8 µs at 27 MHz (15.625 µs or less)
    parameter integer RD_LAT   = 2       // clocks from issuing READ to taking the data
) (
    input             clk,
    input             rst,
    // user side
    input             req,       // set to 1 and wait. Lower it in the clock where ack is 1
    input             we,        // 1 = write, 0 = read
    input      [20:0] addr,      // {bank 2, row 11, column 8}. 2 097 152 words of 32 bits
    input      [31:0] wdata,
    output reg [31:0] rdata,
    output reg        ack,       // 1 only in the clock where it finished
    output            ready,     // initialization done
    // SDRAM
    output            cke,
    output reg [3:0]  cmd,       // {cs_n, ras_n, cas_n, we_n}
    output reg [1:0]  ba,
    output reg [10:0] a,
    output     [3:0]  dqm,
    output reg [31:0] dq_o,
    output reg        dq_oe,
    input      [31:0] dq_i
);
    localparam [3:0] C_NOP = 4'b0111, C_PRE = 4'b0010, C_REF = 4'b0001, C_MODE = 4'b0000,
                     C_ACT = 4'b0011, C_READ = 4'b0101, C_WRITE = 4'b0100;
    // mode register: burst 1 (A2-A0 = 000), sequential (A3 = 0), CAS latency 2 (A6-A4 = 010)
    localparam [10:0] MODE = 11'b000_0010_0000;

    localparam [3:0] S_WAIT = 4'd0, S_PRE = 4'd1, S_REF = 4'd2, S_MODE = 4'd3, S_IDLE = 4'd4,
                     S_ACT = 4'd5, S_RW = 4'd6, S_RDWAIT = 4'd7, S_GAP = 4'd8;

    localparam integer IW = $clog2(T_INIT);
    localparam integer RW = $clog2(REF_CLKS);

    reg [3:0]    state;
    reg [3:0]    next;       // state to go to after S_GAP
    reg [2:0]    gap;        // clocks of NOP left in S_GAP
    reg [IW-1:0] icnt;       // wait after power-on
    reg [3:0]    nref;       // initialization refreshes left
    reg [RW-1:0] rcnt;       // refresh interval
    reg          ref_due;    // a refresh is due
    reg          init_done;

    assign cke   = 1'b1;
    assign dqm   = 4'b0000;
    assign ready = init_done;

    wire rtick = (rcnt == REF_CLKS[RW-1:0] - 1'b1);

    always @(posedge clk)
        if (rst) begin
            state <= S_WAIT; next <= S_WAIT; gap <= 3'd0;
            icnt <= {IW{1'b0}}; nref <= 4'd8; rcnt <= {RW{1'b0}};
            ref_due <= 1'b0; init_done <= 1'b0;
            cmd <= C_NOP; ba <= 2'b00; a <= 11'd0;
            dq_o <= 32'd0; dq_oe <= 1'b0; rdata <= 32'd0; ack <= 1'b0;
        end else begin
            cmd   <= C_NOP;          // NOP unless told otherwise
            dq_oe <= 1'b0;
            ack   <= 1'b0;

            rcnt <= rtick ? {RW{1'b0}} : rcnt + 1'b1;
            if (rtick) ref_due <= 1'b1;

            case (state)
                S_WAIT:                              // 1. wait 200 µs or more after power-on, with NOP
                    if (icnt == T_INIT[IW-1:0] - 1'b1) state <= S_PRE;
                    else icnt <= icnt + 1'b1;
                S_PRE: begin                         // 2. precharge all banks (A10 = 1)
                    cmd <= C_PRE; a <= 11'b100_0000_0000;
                    gap <= 3'd1; next <= S_REF; state <= S_GAP;
                end
                S_REF: begin                         // 3. refresh. 8 times in initialization, then once each time it is due
                    cmd <= C_REF; ref_due <= 1'b0;
                    rcnt <= {RW{1'b0}};          // count the interval again from here
                    gap <= 3'd2; state <= S_GAP;
                    if (init_done) next <= S_IDLE;
                    else begin
                        nref <= nref - 4'd1;
                        next <= (nref == 4'd1) ? S_MODE : S_REF;
                    end
                end
                S_MODE: begin                        // 4. write the mode register
                    cmd <= C_MODE; ba <= 2'b00; a <= MODE;
                    gap <= 3'd2; next <= S_IDLE; state <= S_GAP;
                    init_done <= 1'b1;
                end
                S_IDLE:
                    if (ref_due) state <= S_REF;
                    else if (req && !ack) state <= S_ACT;
                S_ACT: begin                         // open the row
                    cmd <= C_ACT; ba <= addr[20:19]; a <= addr[18:8];
                    gap <= 3'd1; next <= S_RW; state <= S_GAP;
                end
                S_RW: begin                          // give the column and read or write. A10 = 1 precharges automatically at the end
                    ba <= addr[20:19]; a <= {3'b100, addr[7:0]};
                    if (we) begin
                        cmd <= C_WRITE; dq_o <= wdata; dq_oe <= 1'b1;
                        ack <= 1'b1;
                        gap <= 3'd3; next <= S_IDLE; state <= S_GAP;
                    end else begin
                        cmd <= C_READ;
                        gap <= RD_LAT[2:0] - 3'd1; next <= S_RDWAIT; state <= S_GAP;
                    end
                end
                S_RDWAIT: begin                      // RD_LAT clocks after issuing READ. Take the data here
                    rdata <= dq_i; ack <= 1'b1;
                    gap <= 3'd1; next <= S_IDLE; state <= S_GAP;
                end
                default:                             // S_GAP: issue NOP for gap clocks
                    if (gap == 3'd1) state <= next;
                    else gap <= gap - 3'd1;
            endcase
        end
endmodule
```

- **Initialization** goes: wait → PRECHARGE all banks → REFRESH 8 times → MODE. The `0x020` put on MODE is burst 1, CAS latency 2
- **READ and WRITE are issued with A10 = 1**. After the read or write the SDRAM closes the row by itself, so no PRECHARGE needs to be sent
- **Refresh** raises `ref_due` every 400 clocks and is done first when it returns to `S_IDLE`. A read or write is not cut in the middle
- The FPGA drives the `dq` wires only in the one clock of WRITE (`dq_oe`). Otherwise the SDRAM drives them, or no one does

### Shifting the clock by half

The SDRAM reads commands at the rising edge of its own clock. The FPGA's commands change at the rising edge of `clk`, so sending the same clock would
have them read at the very moment they change. So **the SDRAM gets `clk` inverted** (`O_sdram_clk = ~clk`).
The SDRAM reads in the middle of a command (18.5 ns on either side). Sipeed's example (`nestang/src/sdram.v`) also uses a clock shifted by 180°.

The same shift works when reading. CAS latency 2 means "the data can be read at the clock 2 after the clock that read the READ",
and the data starts to come out 6 ns after the next clock. Seen from the FPGA, it can be taken right at **the rising edge 2 clocks after the clock that issued READ** (Fig. 2).

## Top level

`mem_test` (`sim/03-sdram-20k-test.v`) writes to every address a value made from the address (`{lower 11 bits of the address inverted with 0x5A5, address}`),
and after writing everything reads it back and compares. When finished, it lights an LED and sends `PASS` or `FAIL` every second by UART (the sending is in the second half of `sim/03-sdram-20k-top.v`; left out here).

```verilog
// Top level for the Tang Nano 20K. Writes all of the SDRAM in the package, reads it back, and shows pass/fail on LEDs and UART.
// O_sdram_… and IO_sdram_dq are fixed names; their pin numbers are not written in the constraint file (the tools connect them to the internal wiring by name)
module top #(
    parameter integer CLK_HZ = 27_000_000,
    parameter integer N_LOG2 = 21,
    parameter [20:0]  STEP   = 21'd1,
    parameter integer T_INIT = 8192,
    parameter integer REF_CLKS = 400,
    parameter integer RD_LAT = 2
) (
    input         clk,           // pin 4. The board's 27 MHz
    input         btn,           // pin 88. The board's push button S1 (1 when pressed). Pressing restarts the test
    output        txd,           // pin 69. FPGA → PC (the board's USB serial)
    output [2:0]  led_n,         // pins 15, 16, 17. The board's LEDs (lit at 0). Pass, fail, testing
    output        O_sdram_clk,
    output        O_sdram_cke,
    output        O_sdram_cs_n,
    output        O_sdram_ras_n,
    output        O_sdram_cas_n,
    output        O_sdram_wen_n,
    output [3:0]  O_sdram_dqm,
    output [10:0] O_sdram_addr,
    output [1:0]  O_sdram_ba,
    inout  [31:0] IO_sdram_dq
);
    // reset for the first 15 clocks after power-on and while the button is held (starts from initial values; 2-18)
    reg [3:0] por;
    reg [1:0] btn_s;
    initial begin
        por   = 4'd0;
        btn_s = 2'b00;
    end
    always @(posedge clk) begin
        btn_s <= {btn_s[0], btn};                  // take the button through 2 stages (9-2)
        if (btn_s[1])        por <= 4'd0;
        else if (por != 4'hf) por <= por + 4'd1;
    end
    wire rst = (por != 4'hf);

    wire        req, we, ack, ready, done, fail;
    wire [20:0] addr;
    wire [31:0] wdata, rdata, dq_o;
    wire        dq_oe;
    wire [3:0]  cmd;
    wire [21:0] errors;

    mem_test #(.N_LOG2(N_LOG2), .STEP(STEP)) u_test (
        .clk(clk), .rst(rst), .ready(ready), .req(req), .we(we), .addr(addr),
        .wdata(wdata), .rdata(rdata), .ack(ack), .done(done), .fail(fail), .errors(errors));

    sdram_ctrl #(.T_INIT(T_INIT), .REF_CLKS(REF_CLKS), .RD_LAT(RD_LAT)) u_ctrl (
        .clk(clk), .rst(rst), .req(req), .we(we), .addr(addr), .wdata(wdata), .rdata(rdata),
        .ack(ack), .ready(ready),
        .cke(O_sdram_cke), .cmd(cmd), .ba(O_sdram_ba), .a(O_sdram_addr), .dqm(O_sdram_dqm),
        .dq_o(dq_o), .dq_oe(dq_oe), .dq_i(IO_sdram_dq));

    assign {O_sdram_cs_n, O_sdram_ras_n, O_sdram_cas_n, O_sdram_wen_n} = cmd;
    assign IO_sdram_dq = dq_oe ? dq_o : 32'bz;
    assign O_sdram_clk = ~clk;      // shift by half a clock. The SDRAM reads in the middle of commands and data

    assign led_n = ~{!done, done && fail, done && !fail};
    // (after this, once done, uart_tx (7-1) sends "PASS" or "FAIL" every second)
endmodule
```

The constraint file lists only the pins that come out.

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "txd" 69;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "led_n[0]" 15;
IO_PORT "led_n[0]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[1]" 16;
IO_PORT "led_n[1]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[2]" 17;
IO_PORT "led_n[2]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

- **`O_sdram_clk`, `IO_sdram_dq` and the rest are fixed names**, and no `IO_LOC` is written for them. nextpnr looks at the names of the top-level ports and places them where they connect to the wiring inside the package
  (Apicula holds the table of places). Change a name by even one character, and it is placed at a free spot as an ordinary outside pin
- The 20K's button is **1 when pressed** (the opposite of the 9K; 8-25). The LEDs light at 0. Pins 4, 88, 69 and 15 to 17 are the same numbers as in the constraint files of Sipeed's examples
- Going through every word takes 7 clocks to write and 8 to read per word, plus refresh, 15.1 clocks; for 2 097 152 words that is **about 1.17 s** (calculated value).
  The first word written is read about 0.55 s later, long enough for it to be gone if refresh had stopped

## Run it

```bash
# bash on WSL2
yosys -p "read_verilog top.v sdram_ctrl.v mem_test.v uart_tx.v; synth_gowin -family gw2a -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

The 4th step, programming, has **not been run**. After programming, the "testing" LED (pin 17) lights for about a second, and when it goes out, "pass" (pin 15) or "fail" (pin 16) lights.
The PC terminal (opened as in 8-26, 115 200 bps) shows `PASS` or `FAIL` every second. Pressing S1 restarts.

Place-and-route prints one warning.

```text
Warning: Failed to route net 'u_ctrl.clk' from X0Y27/CLK0 to X54Y10/A1 using dedicated routing.
```

It reports that the clock reaches the LUT that makes `~clk` through ordinary routing, not the dedicated clock routing. The inverted clock arrives at the SDRAM a few ns late (an estimate; not measured).
At 27 MHz there are 18.5 ns of margin on either side, so this exercise leaves it as it is. To raise the clock, make a phase-shifted clock with a PLL (8-10).

## The command sequence you should see

Simulation times, copied. It is one read of one word, with the `clk` rising edge that issued ACTIVE as 0 s.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/logic/03-sdram-20k.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 READ 2 clocks after ACTIVE, data at X2
device: generic
time: 30ns/div
start: -40ns
signals:
  CLK:    pattern 10 bit 18.5185ns from -37.037ns repeat
  SCLK:   pattern 01 bit 18.5185ns from -37.037ns repeat
  RAS_N:  pattern 10111111 bit 37.037ns from -37.037ns
  CAS_N:  pattern 11101111 bit 37.037ns from -37.037ns
  WE_N:   high
  DQ_OUT: edges -40ns=0 135.63ns=1 169.67ns=0
  ACK:    edges -40ns=0 148.15ns=1 185.19ns=0
cursors: [92.59ns, 148.15ns]
```

</details>

- `SCLK` is the clock to the SDRAM (`clk` inverted). The SDRAM reads at the rising edge of `SCLK`, so it reads ACTIVE (`RAS_N` = 0) at 18.5 ns and READ (`CAS_N` = 0) at 92.6 ns (X1)
- `DQ_OUT` is while the SDRAM drives the data (the model's values: it drives 6 ns after the `SCLK` following the one that read READ, and releases 3 ns after the next `SCLK`). X2 is 2 clocks after READ is issued
- X2 (148.15 ns) is the `clk` rising edge where the FPGA takes the data. It is 12.5 ns after `DQ_OUT` becomes 1 and 21.5 ns before it returns to 0, with margin on both sides
- X1 to X2 is 55.56 ns = 1.5 clocks. Half a clock of CAS latency 2 has already passed because of the inverted clock

## Running on batteries

Fig. 3 is the wiring that runs the programmed Tang Nano 20K on 3 AA batteries (4.5 V). The result is seen on the LEDs on the board, so after programming you can unplug the USB.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/03-sdram-20k.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 Tang Nano 20K on 3 AA batteries
board: full
parts:
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  U1: tang-nano-20k @ b10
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

- The battery + goes into column 1 (`a1`), through the Schottky diode D<sub>1</sub> (1N5819; `c1` is the anode, the cathode on the striped side is `c5`) to
  the top + rail (from `a5`). From the + rail a red wire goes down to the board's `5V` (position 40, column 10).
  The battery − goes to the top − rail, and the board's `GND` (position 39, column 11) also goes to the − rail
- **D<sub>1</sub> stops the 5 V of USB from flowing into the batteries when the USB cable and the batteries are connected at the same time** (the same idea as putting one in VSYS of the Pico 2 in 11-11 of the circuits book).
  The 4.5 V of the batteries drops about 0.3 V in D<sub>1</sub>, so about 4.2 V reaches `5V` (calculated value). With USB connected, its 5 V is higher, so the board takes power from USB
- The board is inserted from column 10, leaving columns 1 to 9 on the left for the batteries and D<sub>1</sub>. The USB-C cable is needed only for programming (left of the figure)
- **Whether the board runs on power fed into the `5V` pin, and whether the board's internal supplies (3.3 V and others) come up from 4.2 V, has not been checked** (the board schematic has not been read).
  If it does not run, change to 4 NiMH cells (4.8 V) or power it from USB-C
- Only the board's current (expected around 100 mA; not measured) flows through the breadboard, within the board's limits (200 mA per hole, 500 mA in total)

## Values to check

Simulation and calculated values, with the values that could be read from inside the FPGA on hardware (2026-12-16, "Results on hardware" below). Measure and fill in the empty cells.

| What to look at | Simulation, calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| time the "testing" LED is lit | about 1.17 s (calculated value: 15.1 clocks × 2 097 152 words ÷ 27 MHz) | about 1.18 s (counted as 31 738 515 clocks; the LED was not looked at) |
| result LED | "pass" (pin 15) lights | |
| UART (115 200 bps) | `PASS` every second | `PASS` arrived (the interval was not measured) |
| number of mismatched words | 0 | 0 |
| time for initialization | 305 µs | — |
| maximum refresh interval | 15.11 µs (15.625 µs or less) | — |
| resources used | LUT4 357, ALU 132, DFF 220 (as nextpnr counts) | — |
| maximum clock frequency | 230.68 MHz (nextpnr's estimate; PASS at 27 MHz) | — |

If `FAIL` appears, look at whether the write commands reach the SDRAM and at the number of clocks from READ to taking the data (`RD_LAT`).
On the 20K at hand, taking the data one clock later still gave `PASS` ("Results on hardware" below). **`PASS` alone does not prove that the moment of taking is right.**

## Verification by simulation

Run with Icarus Verilog 12.0 and Verilator 5.042. Synthesis with Yosys 0.70+16, place-and-route with nextpnr-himbaechel 0.11.1-179, bitstream with gowin_pack (Apicula 0.37.dev29).
The files are `sim/03-sdram-20k-ctrl.v`, `-test.v`, `-top.v`, `.cst`, the model `-model.v`, the testbench `-tb.v` and the place checker `-sipcheck.py` (sending uses `sim/01-uart-tx.v` of 7-1).

The model reads the commands and reads and writes an array; it checks by itself the initialization order (200 µs wait, PRECHARGE, 8 REFRESH, MODE), the waiting times in the table above and the refresh interval, and counts violations.
The tests use fewer words and skip addresses so that all 4 banks are hit.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| 4096 words (addresses 2049 apart) | `PASS`, 0 mismatched words, 0 violations | the same. Initialization 305.0 µs, 196 refreshes (8 of them in initialization) | Agrees |
| 65 536 words (addresses 33 apart) | `PASS` | `PASS`. 0 violations, maximum interval 15.112 µs | Agrees |
| clocks per word | 15.1 | 15.1 (7 to write, 8 to read, and refresh) | Agrees |
| moment of taking the data | 1.5 clocks after READ is read | 55.56 ns (read from a dump of the command times) | Agrees |
| deliberate break 1: take one clock later (`RD_LAT` = 3) | becomes `FAIL` | `FAIL`, all 4096 words mismatch | Agrees |
| deliberate break 2: refresh every 430 clocks | the model reports violations | 174 (maximum interval 16.223 µs). 0 at 412 clocks (15.556 µs) | Agrees |
| synthesis and place-and-route | pass | passed. LUT4 357, ALU 132, DFF 220, 230.68 MHz | Agrees |
| places of the 55 SDRAM wires | as in Apicula's table | all 55 at the places in the table (`pnr.json` compared with the table). 0 differ | Agrees |
| `gowin_pack` | a `.fs` is made | 4,618,824 bytes | Agrees |

As far as was searched, no example was found that took the SDRAM all the way through with open tools only (Apicula's `doc/sdram.md` still says "the fixed names cannot be used with the open tools", but current nextpnr places them by name).
**That the tools placed the wires and that the SDRAM works are different things**, and the latter can only be known on hardware.

## Results on hardware

On 2026-12-16 the automatic hardware test ([`tests/fpga-hw/`](../../../tests/fpga-hw/README.md) (in Japanese), `npm run fpga:hw -- 15-3`) was run on a Tang Nano 20K. The bitstream was made with open tools only.
The `top` of the text was made to repeat the test of all the words. The written value depends only on the address, so one bank line was inverted on every run, to keep a run from passing by reading what the run before had written.

| Circuit | Expected | Hardware |
| --- | --- | --- |
| as in the text | all 2 097 152 words match, `PASS` | `PASS`, 0 mismatched words. 31 738 515 clocks per run, the same as the model |
| write commands removed | `FAIL` | `FAIL` on every run |
| data taken one clock later (`RD_LAT` = 3) | `FAIL` (in the model every word mismatches) | **every word was read correctly**. Only the clocks per run grew, to 33 849 648 |
| refresh after initialization removed | the contents fade, `FAIL` | **`PASS`** |

In this test only about 0.6 seconds pass between writing and reading. `PASS` alone does not prove that the refresh and the moment of reading are right, so the following 2 were added.

**Write, wait, then read** (2026-12-17, `npm run fpga:hw -- 15-3-wait`). Every word was written, and after a wait read back, counting the mismatched words. Without refresh, the range of 5 tries is given.

| Wait | With refresh | Without refresh |
| --- | --- | --- |
| 0 to 2 s | 0 (only 0 s was tried) | 0 |
| 4 s | — | 0 to 1 |
| 8 s | — | 13 to 31 |
| 16 s | — | 305 to 576 |
| 32 s | — | 4,209 to 8,107 |
| 64 s | **0** | **45,480 to 79,246** (2 to 4 %) |

- The number of faded words changes on every run. A count outside this range is not a fault. Look at whether it grows with the wait, and whether it stays 0 with refresh
- **The refresh is effective.** When it stops, words start to fade within seconds; when it continues, not one word fades even after 64 seconds
- 64 ms is the interval within which every bit is guaranteed to hold, not the moment at which bits fade. At room temperature most bits remain even after a minute.
  A circuit that breaks the guarantee still works in a short test. The time until bits fade depends on the chip and the temperature

**Change the moment of reading** (same test). The clock after READ on which the lines are read was changed, and every word was compared.

| From READ to reading | 1 clock | 2 (the text) | 3, 4, 5 | 6, 7 |
| --- | --- | --- | --- | --- |
| mismatched words | all | 0 | 0 | all |

- The SDRAM puts out a word for only 1 clock, yet it could be read up to the 5th. This fits **the value staying on the lines for a while after the SDRAM lets go of them** (about 110 ns, 3 clocks).
  The model puts the released lines in the no-value state (Z) at once, hence the difference. How long it stays is not guaranteed, so keep `RD_LAT` = 2 as in the text

Not checked: the delay of the inverted clock, the part number of the chip inside and the true waiting times, the margin when the temperature or supply changes, and the light of the LEDs.

## Sources

Original work. Issuing commands in order with a state machine is the standard form of an SDR SDRAM controller, and shifting the clock by 180° is the same idea as Sipeed's
[TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example/blob/main/nestang/src/sdram.v) (`nestang/src/sdram.v`). No code was copied.

- SDRAM organization, refresh and CAS latency: 2.2.1 of Gowin's [DS226 (GW2AR datasheet)](https://cdn.gowinsemi.com.cn/DS226E.pdf)
- Command table, initialization procedure and waiting times: Winbond's [W9864G2JH datasheet](https://www.winbond.com/resource-files/w9864g2jh_a03.pdf) (a general part with the same organization; whether the chip inside is this part is not verified)
- Fixed names and the table of places: `SDRAM_PARAMS` in `chipdb_builder.py` of [Apicula](https://github.com/YosysHQ/apicula/blob/master/apycula/chipdb_builder.py) and [doc/sdram.md](https://github.com/YosysHQ/apicula/blob/master/doc/sdram.md)
- How placing by name works: `himbaechel/uarch/gowin/cst.cc` of [nextpnr](https://github.com/YosysHQ/nextpnr/blob/master/himbaechel/uarch/gowin/cst.cc) (`add_sip_constraints`)
- Pins for the clock, button, LEDs and UART: the constraint file of Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example/blob/main/uart/src/top.cst) and the [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
