---
book: fpga
chapter: 11
id: 11-17
title: Putting PicoRV32 on a real FPGA — comparing the same machine code with the Soft-FPGA
tier: 300
source: 自作 (CPU は YosysHQ の PicoRV32、ISC ライセンス。picorv32.v はこのリポジトリに置かない。枠と uart_tx は 11-13・7-1、最上位のリセットの作りは 11-12)
board: BB
device: FPGA
ja: a2d9ba5f53d8ee7ad7d88e756c047cb831301451
---

# 11-17 Putting PicoRV32 on a real FPGA — comparing the same machine code with the Soft-FPGA

> [!WARNING]
> **This has not been built on a breadboard and connected with a USB serial adapter and the AD3.** An automated test that programs a Tang Nano 20K and watches
> the CPU's UART characters and the interval between `pin0` toggles inside the FPGA has passed (2026-12-19, "Automated test on hardware").
> The terminal display and measurement with the AD3 were not done. The times in the "Values to check" are simulation values and calculated values, not values measured with the AD3.

In 11-16, PicoRV32 ran on the Pico 2 Soft-FPGA, and we built a way to measure "instructions per second" from the period of an output pin.
In this exercise **the same Verilog and the same machine code** (`blink.hex`) go onto a real FPGA (Tang Nano 20K).
On the FPGA one clock is set by the 27 MHz crystal. The output pin toggles every 15 019 clocks, as in 11-16, so the period follows by calculation.
Measure it with the AD3 and put it beside the Soft-FPGA value. `Hello, RISC-V!` appears on the PC terminal.
To build it on a Tang Nano 9K, open "Building it on the Tang Nano 9K" after the synthesis and place and route results (8-2).

The circuit uses the same breadboard as 11-12 (Tang Nano 20K, USB-serial adapter, AD3). See [Fig. 2 and Fig. 3 of 11-12](12-6502-fpga.md)
(this exercise only changes the circuit loaded onto the board of an earlier exercise, so the schematic and wiring diagram are not repeated). Only the roles of the pins change.

| Header pin (role in 11-12) | Role in this exercise | AD3 |
| --- | --- | --- |
| IO77 (position 05, `TXD`) | `uart_tx`. To the RXD of the USB serial | DIO0 |
| IO73 (position 01, `KBD`) | `pin0`. Output pin 0 | DIO2 |
| IO74 (position 02, `DSP`) | `dbg_trap`. 1 when the CPU stops | DIO3 |
| IO27 (position 08, `RXD`) | not used. **Remove the wire from the TXD of the USB serial** | (DIO1 not used) |

All header pins of the 20K are 3.3 V (8-25). Use a USB-serial adapter with 3.3 V signals (11-12).
IO75 (position 03) is wired on the board to the BL616's boot strap (BOOT), so it is not used (8-2). IO85 (position 04) also goes to the board's TF card slot, so it is not used from 11-12 on (8-2).
Header positions 06, 07 and 15-18 (IO15-IO20) are also connected to the board's LEDs (8-25), so they are not used for signals brought out.
IO27's wire is removed because this circuit does not use IO27, and how unused pins are handled is decided by the tools. With the wire removed there is no risk of fighting the USB serial output.
In 15-8 the same design was assigned to the 20K board's USB serial (pin 69) and LEDs (pins 15 and 16). In this exercise the period of `pin0` is measured with the AD3, so it goes to the header.
The wiring for running on batteries is also as in Fig. 3 of 11-12 (from battery + through D<sub>1</sub> to the board's `5V` (position 40). As in 8-3, whether it runs when fed from `5V` has not been checked).

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Circuit | `rv_frame.v` and `rv_cpu.v` (PicoRV32) of 11-13 as they are. Only the top level `top.v` is added | load the same `.v` as the Soft-FPGA (11-16) |
| Clock | the board's 27 MHz as it is | the 20K place and route estimate gives a maximum of 118.2-122.6 MHz (57.1-62.8 MHz on the 9K). There is margin. No PLL or divider needed |
| RAM | 4 KB (1024 words). Contents by `$readmemh("blink.hex")` | the synthesis tool reads `$readmemh` and makes it the initial value of block RAM (8-24). The `initial` list of 11-16 is not needed |
| UART | 115 200 bps, 8N1 (27 MHz ÷ 234 = 115 385 bps) | same as the testbench of 11-13 |
| Reset | the first 15 clocks after power-on, and while S1 is held | the same design as `top.v` of 11-12. The 20K S1 is 1 when pressed, so a wrapper (`top20k`) inverts it |
| Signals brought out to the breadboard | TXD (115 200 bps) and `pin0` (899 Hz) | both 3 MHz or lower (8-13). The 27 MHz clock is not brought out |

## Verilog

`top.v`:

```verilog
// top.v  top level that carries the frame of 11-13 (rv_frame) and PicoRV32 (11-17). Runs at 27 MHz as is
// Reset: the first 15 clocks after power-on, and while rst_n is 0. On the Tang Nano 20K, top20k inverts S1 (1 when pressed) into it
module top (
    input  wire clk,        // the board's 27 MHz (pin 4 on the 20K, pin 52 on the 9K)
    input  wire rst_n,      // 0 resets. 20K: S1 inverted by top20k; 9K: S1 (pin 4, 0 when pressed)
    output wire uart_tx,    // to the RXD of the USB serial (115 200 bps)
    output wire pin0,       // output pin 0. blink toggles it every 3004 instructions
    output wire dbg_trap    // 1 when the CPU stops on an instruction it cannot execute
);
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk)
        if (por != 4'hf) por <= por + 4'd1;

    reg [1:0] rst_sync;                    // the button goes through 2 stages (9-2)
    reg       rst;                         // reset comes from a flip-flop (11-12)
    initial rst = 1'b1;
    always @(posedge clk) begin
        rst_sync <= {rst_sync[0], rst_n};
        rst      <= (por != 4'hf) || !rst_sync[1];
    end

    wire [7:0] pin;
    /* verilator lint_off PINCONNECTEMPTY */
    rv_frame #(.MEM_WORDS(1024), .HEX("blink.hex"), .CLK_HZ(27_000_000), .BAUD(115_200)) u (
        .clk(clk), .rst(rst), .txd(uart_tx), .pin(pin), .halt(), .exit_code(),
        .trap(dbg_trap), .bad_addr());
    /* verilator lint_on PINCONNECTEMPTY */
    assign pin0 = pin[0];

    /* verilator lint_off UNUSEDSIGNAL */
    wire [6:0] unused = pin[7:1];
    /* verilator lint_on UNUSEDSIGNAL */
endmodule
```

- As in `top.v` of 11-12, reset comes from a flip-flop. The button goes through 2 stages (9-2)
- The frame's `halt`, `exit_code` and `bad_addr` are not used, so they are left open. `blink` is a program that never stops
- `rv_frame.v` is not changed by a single character. The RAM is written in the form "readable on the clock after the address is given", so it becomes block RAM (synthesis results below)

`top.v` takes the button as "0 when pressed". The 20K S1 is 1 when pressed, so a wrapper that inverts it (`top20k.v`, `sim/17-rv-top-20k.v`) is the top level (the same form as `top20k` of 11-12).

```verilog
// wrapper that puts the top of 11-17 on the Tang Nano 20K. The 20K S1 is 1 when pressed, so invert it into rst_n
module top20k (
    input  clk,        // pin 4. 27 MHz
    input  btn,        // pin 88. S1 (1 when pressed)
    output uart_tx,    // header position 05. FPGA pin 77
    output pin0,       // header position 01. FPGA pin 73
    output dbg_trap    // header position 02. FPGA pin 74
);
    top u (.clk(clk), .rst_n(~btn), .uart_tx(uart_tx), .pin0(pin0), .dbg_trap(dbg_trap));
endmodule
```

Pin assignment (`rv-20k.cst`, `sim/17-rv-top-20k.cst`):

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "uart_tx" 77;
IO_PORT "uart_tx" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "pin0" 73;
IO_PORT "pin0" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dbg_trap" 74;
IO_PORT "dbg_trap" IO_TYPE=LVCMOS33 DRIVE=8;
```

Pin 4 (27 MHz) and pin 88 (S1) are the same as the 20K version of 11-12. The button is `PULL_MODE=DOWN` (so it reads 0 while not pressed; 8-25).

## Run it (checking on a PC and synthesis)

```bash
# bash on WSL2
cd 06-fpga/11-cpu/sim
PICORV32=<where you cloned it>/picorv32/picorv32.v sh 17-rv-top-run.sh
```

`17-rv-top-run.sh` lays out the files under the names in the text in a working folder, runs lint and the testbench, then runs synthesis, place and route and bitstream generation for the 20K and the 9K. The 3 lines it types for the 20K are these.

```bash
# bash on WSL2 (the 3 lines 17-rv-top-run.sh types for the 20K)
yosys -p "read_verilog -defer top20k.v top.v rv_frame.v rv_cpu.v uart_tx.v picorv32.v; synth_gowin -family gw2a -top top20k -json rv20k.json; stat"
nextpnr-himbaechel --json rv20k.json --write rv20k_pnr.json --device GW2AR-LV18QN88C8/I7 \
  --vopt family=GW2A-18C --vopt cst=rv-20k.cst --freq 27
gowin_pack -d GW2A-18C -o rv20k.fs rv20k_pnr.json
```

- `-family gw2a` makes synthesis use the cell table of the 20K's family (GW2A). How to change the device names is in 8-25
- Without `-defer`, yosys also tries once to elaborate `rv_frame` with the default parameter (`HEX = "hello.hex"`) and stops with "cannot open `hello.hex`".
  `-defer` makes it wait until it elaborates with the parameter that `top` passes (`blink.hex`)
- Put `blink.hex` where yosys is run

```text
lint top (-Wall, the inside of PicoRV32 excluded by lint.vlt): 0 warnings
UART: "Hello, RISC-V!\n" (15 characters)
56 clocks from releasing rst_n to the first start bit, 32844 clocks to the start bit of the last character
2nd toggle of pin0: 15019 clocks since the previous toggle
3rd toggle of pin0: 15019 clocks since the previous toggle
4th toggle of pin0: 15019 clocks since the previous toggle
5th toggle of pin0: 15019 clocks since the previous toggle
47878 clocks from releasing rst_n to the first toggle of pin0
pin0 period 30038 clocks = 1112.519 us, 898.86 Hz. trap = 0
PASS
same in Verilator and iverilog
== Yosys 0.70+16 synth_gowin -family gw2a top20k
ALU 368  DFF 93  DFFE 221  DFFR 69  DFFRE 231  DFFS 1  DFFSE 12  IBUF 2  LUT1 98  LUT2 174  LUT3 475  LUT4 710  MUX2_LUT5 243  MUX2_LUT6 22  MUX2_LUT7 6  MUX2_LUT8 1  OBUF 3  RAM16SDP4 32  SPX9 2
20K nextpnr no --seed: 119.89 MHz (PASS at 27.00 MHz)
20K nextpnr --seed 1: 122.55 MHz (PASS at 27.00 MHz)
20K nextpnr --seed 2: 121.94 MHz (PASS at 27.00 MHz)
20K nextpnr --seed 3: 118.19 MHz (PASS at 27.00 MHz)
== Device utilisation of the 20K (no --seed)
                   IOB:       5/     66     7%
                  LUT4:    2111/  20736    10%
             MUX2_LUT5:     243/  10368     2%
             MUX2_LUT6:      22/   5184     0%
             MUX2_LUT7:       6/   2592     0%
             MUX2_LUT8:       1/   2592     0%
                   ALU:     398/  15552     2%
                   DFF:     819/  15552     5%
             RAM16SDP4:      32/    648     4%
                 BSRAM:       2/     46     4%
rv20k.fs: 7261512 bytes
```

The output of the 9K synthesis, place and route and bitstream generation follows, and `PASS (all)` comes last. The 9K part of the output is in "Building it on the Tang Nano 9K" below.

The testbench (`sim/17-rv-top-tb.v`) runs `top` at 27 MHz, reads the characters back from the `uart_tx` pin and counts the toggles of `pin0` in clocks (read the same way as the testbench of 11-13).

### Synthesis and place and route results

Counted for the 20K (GW2AR-18) with Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-179 of the OSS CAD Suite (no `--seed` given).

| Kind | Count | Share of the GW2AR-18 |
| --- | --- | --- |
| LUT (nextpnr LUT4) | 2 111 | 10 % of 20 736 |
| Flip-flops (DFF) | 819 | 5 % of 15 552 |
| Carry logic (ALU) | 398 | 2 % |
| Block RAM (BSRAM) | 2 (the 4 KB RAM) | 4 % of 46 |
| Distributed RAM (RAM16SDP4) | 32 (PicoRV32 registers x0-x31) | 4 % of 648 |
| I/O (IOB) | 5 | 7 % |

| `--seed` | Maximum frequency (after place and route) | At 27 MHz |
| --- | --- | --- |
| not given | 119.89 MHz | PASS |
| 1 | 122.55 MHz | PASS |
| 2 | 121.94 MHz | PASS |
| 3 | 118.19 MHz | PASS |

- Counted by yosys it is LUT 1 457, flip-flops 627, ALU 368 (output above). nextpnr counts including what it adds during placement, so it is more
- The 4 KB RAM went into 2 block RAMs (`SPX9`). It was recognised as a byte-writable RAM
- The slowest path is from the data read out of the RAM into `reg_out` inside PicoRV32, 8.34 ns
- Compared with the 6502 of 11-12 (LUT 1 410 on the 20K, maximum 46.28 MHz), it has 1.5 times the LUTs and 2.6 times the maximum frequency. PicoRV32 is designed to split one instruction into many clocks, so there is less work within one clock
- It got as far as `rv20k.fs` (7 261 512 bytes). To program it, `openFPGALoader -b tangnano20k rv20k.fs` (8-25). **Programming not done**

### Building it on the Tang Nano 9K

<details><summary>9K pin mapping, constraint file, synthesis and place and route results</summary>

On the 9K, use Fig. 6 and Fig. 7 of 11-12 (the 9K figures) for the breadboard as they are, and follow the 9K pin assignment of 11-12.

| Signal | 20K header (FPGA pin) | 9K header (FPGA pin) | AD3 |
| --- | --- | --- | --- |
| `uart_tx` (TXD of 11-12) | IO77 (position 05) | IO27 (position 07) | DIO0 |
| `pin0` (KBD of 11-12) | IO73 (position 01) | IO25 (position 05) | DIO2 |
| `dbg_trap` (DSP of 11-12) | IO74 (position 02) | IO26 (position 06) | DIO3 |
| not used (RXD of 11-12). Remove the wire from the TXD of the USB serial | IO27 (position 08) | IO28 (position 08) | (DIO1 not used) |
| Clock (27 MHz) | on the board (pin 4) | on the board (pin 52) | — |
| Reset button S1 | on the board (pin 88, 1 when pressed) | on the board (pin 4, **0 when pressed**) | — |

- **`IO79`-`IO86` in the right-hand row of the 9K (BANK3) are 1.8 V**, so they are not used (0-3). IO25-IO28 are in the 3.3 V row
- The wiring for running on batteries is as in Fig. 7 of 11-12 (from battery + through D<sub>1</sub> to the board's `5V`. Whether it runs when fed from `5V` has not been checked, 8-3)
- To connect with a terminal, remove the IO28 wire, then program `rv.fs` into the 9K (`openFPGALoader -b tangnano9k rv.fs`, 8-4. **Not done**). In the instrument settings, read IO77, IO73 and IO74 as IO27, IO25 and IO26
- The 9K button is 0 when pressed, so `top` is the top level as it is (`top20k` is not needed). The constraint file `rv.cst` (`sim/17-rv-top.cst`) is as follows

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "uart_tx" 27;
IO_PORT "uart_tx" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "pin0" 25;
IO_PORT "pin0" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "dbg_trap" 26;
IO_PORT "dbg_trap" IO_TYPE=LVCMOS33 DRIVE=8;
```

The 3 lines `17-rv-top-run.sh` types for the 9K are these.

```bash
# bash on WSL2 (the 3 lines 17-rv-top-run.sh types for the 9K)
yosys -p "read_verilog -defer top.v rv_frame.v rv_cpu.v uart_tx.v picorv32.v; synth_gowin -top top -json rv.json; stat"
nextpnr-himbaechel --json rv.json --write rv_pnr.json --device GW1NR-LV9QN88PC6/I5 \
  --vopt family=GW1N-9C --vopt cst=rv.cst --freq 27
gowin_pack -d GW1N-9C -o rv.fs rv_pnr.json
```

```text
== Yosys 0.70+16 synth_gowin top
ALU 368  DFF 93  DFFE 221  DFFR 69  DFFRE 232  DFFS 1  DFFSE 12  IBUF 2  LUT1 113  LUT2 140  LUT3 419  LUT4 751  MUX2_LUT5 205  MUX2_LUT6 19  MUX2_LUT7 5  MUX2_LUT8 1  OBUF 3  RAM16SDP4 32  SPX9 2
nextpnr no --seed: 62.23 MHz (PASS at 27.00 MHz)
nextpnr --seed 1: 57.08 MHz (PASS at 27.00 MHz)
nextpnr --seed 2: 62.83 MHz (PASS at 27.00 MHz)
nextpnr --seed 3: 62.70 MHz (PASS at 27.00 MHz)
== Device utilisation of nextpnr-0.11.1-179-g2747fb63 (no --seed)
                   IOB:       5/     71     7%
                  LUT4:    2077/   8640    24%
             MUX2_LUT5:     205/   4320     4%
             MUX2_LUT6:      19/   2160     0%
             MUX2_LUT7:       5/   1080     0%
             MUX2_LUT8:       1/   1080     0%
                   ALU:     398/   6480     6%
                   DFF:     820/   6480    12%
             RAM16SDP4:      32/    270    11%
                 BSRAM:       2/     26     7%
rv.fs: 3556722 bytes
PASS (all)
```

| Kind | Count | Share of the GW1NR-9 |
| --- | --- | --- |
| LUT (nextpnr LUT4) | 2 077 | 24 % of 8 640 |
| Flip-flops (DFF) | 820 | 12 % of 6 480 |
| Carry logic (ALU) | 398 | 6 % |
| Block RAM (BSRAM) | 2 (the 4 KB RAM) | 7 % of 26 |
| Distributed RAM (RAM16SDP4) | 32 (PicoRV32 registers x0-x31) | 11 % of 270 |
| I/O (IOB) | 5 | 7 % |

- The maximum frequency is 57.08-62.83 MHz (4 runs: no `--seed`, 1, 2, 3). All PASS at 27 MHz
- Counted by yosys it is LUT 1 423, flip-flops 628, ALU 368. The slowest path is inside PicoRV32 (from the operand `pcpi_rs1` through the comparison to the result `alu_out_q`), 16.07 ns
- Compared with the 6502 of 11-12 on the 9K (counted in 11-20 as LUT 1 443, maximum 22.6-25.3 MHz, short of 27 MHz), it has 1.4 times the LUTs and about 2.5 times the maximum frequency

</details>

## Connecting with a terminal

1. Remove the IO27 (header position 08) wire, then program `rv20k.fs` into the Tang Nano 20K
2. Open the USB serial port on the PC. 115 200 bps, 8 bits, no parity, 1 stop bit (`picocom -b 115200 /dev/ttyUSB0` or similar)
3. Press and release S1. One line `Hello, RISC-V!` appears in the terminal. One line each time it is pressed
4. After that, `pin0` (IO73) keeps putting out an 899 Hz square wave

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | connect DIO0 to `TXD` (IO77), DIO2 to `pin0` (IO73), DIO3 to `dbg_trap` (IO74). The DIO are 3.3 V. Share GND (0-4) |
| Measure `pin0` | sampling 1 MHz, 500 µs/div (5 ms window). Trigger on the rising edge of DIO2. Put the cursors on the next 2 rising edges |
| Read `TXD` | sampling 10 MHz, 20 µs/div. Trigger on the falling edge of DIO0 (Single). Press and release S1. Decode as UART (115 200 bps, 8N1) |

## Expected Logic screen

Times are the simulated clock counts × 37.037 ns (27 MHz), not measured values.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/17-picorv32-fpga-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 pin0 period 30 038 clocks, 1.1125 ms at 27 MHz
device: ad3
time: 500us/div
start: -500us
sample: 1MHz
signals:
  PIN0: dio2 edges -500us=0 0us=1 556.259us=0 1112.519us=1 1668.778us=0 2225.037us=1 2781.296us=0 3337.556us=1 3893.815us=0 4450.074us=1
cursors: [0us, 1112.519us]
trigger: PIN0 rising at 0s
```

</details>

- ΔX (delta X) = 1.1125 ms is 6008 instructions. **Instructions per second = 6008 ÷ ΔX = 5.4 million instructions/s**
- From toggle to toggle is 15 019 clocks = 556.26 µs. **The number of clocks is the same** as on the Soft-FPGA of 11-16; only the length of one clock differs

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/17-picorv32-fpga-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 TXD after S1, H to e is 86.74 µs
device: ad3
time: 20us/div
start: -10us
sample: 10MHz
signals:
  TXD: dio0 edges -10us=1 0us=0 34.667us=1 43.333us=0 60.667us=1 69.333us=0 78us=1 86.741us=0 95.407us=1 104.074us=0 112.741us=1 121.407us=0 138.741us=1 156.074us=0 164.741us=1 173.481us=0
decode:
  UART: uart TXD baud 115385 8N1 ascii
cursors: [0us, 86.741us]
trigger: TXD falling at 0s
```

</details>

- The interval between the start bits of `H` (0x48) and `e` (0x65) is 2342 clocks = 86.74 µs (same as Fig. 3 of 11-13)
- From releasing S1 to the first start bit is about 55 clocks (2.0 µs). That is the 2-stage button input plus the instructions that set up the stack

## Values to check

Simulation values and calculated values (not measured with the AD3). The number of clocks from toggle to toggle was the same on the 20K hardware ("Automated test on hardware"). The Soft-FPGA column is 11-16; its times are to be filled in by measuring.

| Item | Real FPGA (this exercise) | Soft-FPGA (11-16) | What it shows |
| --- | --- | --- | --- |
| Verilog and machine code | `rv_frame.v`, `rv_cpu.v`, `picorv32.v`, `blink.hex` | same | only the top level (`top.v` and `rv116.cpp`) and the way the RAM contents are loaded changed |
| From toggle to toggle | 15 019 clocks, 3004 instructions | 15 019 clocks, 3004 instructions | the circuit behaves the same in units of clocks |
| One clock | 37.037 ns (27 MHz, set by the crystal) | (fill in by measuring) µs. Estimate 8-15 µs | the FPGA runs the circuit directly; the Soft-FPGA computes it |
| `pin0` period | 1.1125 ms (899 Hz, ΔX of Fig. 1) | (fill in by measuring). Estimate 0.23-0.46 s | can be compared by the same method |
| Instructions per second | 5.4 million instructions/s (6008 ÷ 1.1125 ms) | (fill in by measuring). Estimate 13 000 to 26 000 instructions/s | 200 to 400 times, if the estimate is right |
| Interval of one character | 86.74 µs (2342 clocks) | 162 clocks (because one bit was made 16 clocks) | the UART speed is set in numbers of clocks |
| Maximum frequency (place and route estimate) | 118.2-122.6 MHz (4 runs) | — | 4.4 times 27 MHz. Room to raise it with a PLL (8-10) |
| LUTs, flip-flops, block RAM | 2 111, 819, 2 | — (the `.uf2` is 123 392 bytes) | 10 % of the GW2AR-18 |

In Verilator on a PC the same circuit ran 12 to 13 million clocks per second (the reference value of 11-16). A real FPGA at 27 MHz runs about twice as fast as that.

## Automated test on hardware

Without the breadboard, the USB serial adapter and the AD3, the `top` of this exercise was programmed into a Tang Nano 20K
(`PICORV32=<where picorv32.v is> npm run fpga:hw -- 11-17`; how it works is in `tests/fpga-hw/README.md`).
`top.v`, `rv_frame.v`, `rv_cpu.v`, `picorv32.v` and `blink.hex` are used as they are, at 27 MHz. The only reset is the first 15 clocks after programming, inside `top`; S1 is not connected.

`uart_tx` and `pin0` are not taken to pins; a watcher circuit inside the FPGA looks at them.
`uart_tx` is received with the `uart_rx` of 11-12, which keeps the first 16 characters, and `pin0` has the clocks from toggle to toggle counted.
The watcher sends the characters and the counts to the PC over the board's USB serial port, one line a second.

| Watched | Expected (testbench value) | Hardware | Result |
| --- | --- | --- | --- |
| UART characters | `Hello, RISC-V!` and a newline (15 characters) | the same 15 characters, no stop-bit errors | matched |
| Interval between `pin0` toggles (from the second) | 15,019 clocks | 15,019 both minimum and maximum | matched |
| Toggles in 10 s | 27,000,000 × 10 ÷ 15,019 = 17,977.2 | 17,977 | matched |
| `dbg_trap` | 0 (the CPU does not stop) | 0 | matched |

Over 10 s (about 18,000 toggles) the interval did not move by a single clock. On the 27 MHz FPGA the CPU behaves clock for clock as in simulation.
The period of `pin0` is twice this interval, 30,038 clocks = 1.1125 ms (if the 27 MHz crystal is exact). The period including the crystal's error is known only by measuring with the AD3.

It passed three times on a 20K at hand on 2026-12-19. `--broken` (the frame ignores the UART's "wait, still sending") failed with only `H` arriving.
`uart_tx` does not take a character while it is sending, so the remaining 14 characters, which the CPU wrote without waiting, are lost.
The place-and-route estimate for this wrapper is 160.44 MHz (one run without `--seed`).

## Verification by simulation (including items out of scope)

`sim/17-rv-top-run.sh` was run with Verilator 5.042, iverilog 12, Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-179 (OSS CAD Suite).
PicoRV32 is `ef203c2` of YosysHQ/picorv32. The files are `sim/17-rv-top.v` (`top.v`), `sim/17-rv-top-20k.v` (`top20k.v`), `sim/17-rv-top-20k.cst` (`rv-20k.cst`), `sim/17-rv-top.cst` (`rv.cst`), `sim/17-rv-top-tb.v`, `sim/16-blink.hex` (`blink.hex`),
`sim/16-rv-pico.vlt` (`lint.vlt`), and `sim/13-rv-frame.v` and `sim/13-rv-cpu-picorv32.v` of 11-13.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `top` as the top module, the inside of PicoRV32 excluded by `lint.vlt`) | 0 warnings | 0 | Agrees |
| UART characters (from the `uart_tx` pin) | `Hello, RISC-V!` and a new line | same (Verilator, iverilog) | Agrees |
| `pin0` toggle interval | 15 019 clocks | 15 019 for the 2nd to 5th toggles | Agrees |
| `pin0` period | 30 038 clocks = 1.1125 ms, 899 Hz | 1112.519 µs, 898.86 Hz | Agrees |
| Instructions per second | 5.4 million | 27 000 000 × 3004 ÷ 15 019 = 5 400 359 | Agrees (calculation) |
| First start bit | about 55 clocks after releasing S1 | the testbench notices at clock 56 (the falling edge is at 55) | Agrees |
| Synthesis (20K, `-family gw2a`, `top20k` as the top module) | LUT 1 457, flip-flops 627, ALU 368, SPX9 2 | LUT1 98 + LUT2 174 + LUT3 475 + LUT4 710; the sum of the 6 DFF kinds is 627 | Agrees |
| Place and route (20K) | LUT4 2 111, DFF 819, BSRAM 2, maximum 118.19-122.55 MHz | as in the output of "Run it" | Agrees |
| Bitstream (20K) | `rv20k.fs` is produced | 7 261 512 bytes | Agrees |
| Synthesis (9K) | LUT 1 423, flip-flops 628, ALU 368, SPX9 2 | LUT1 113 + LUT2 140 + LUT3 419 + LUT4 751; the sum of the 6 DFF kinds is 628 | Agrees |
| Place and route (9K) | LUT4 2 077, DFF 820, BSRAM 2, maximum 57.08-62.83 MHz | as in the output in "Building it on the Tang Nano 9K" | Agrees |
| Bitstream (9K) | `rv.fs` is produced | 3 556 722 bytes | Agrees |

Not checked: programming the 9K, the terminal display, measuring Fig. 1 and Fig. 2 with the AD3 (programming the 20K, the UART characters and the toggle interval were checked in "Automated test on hardware"). How the unused pin (IO27 on the 20K, IO28 on the 9K) is handled was not checked (the procedure removes the wire instead).

## Sources

- Original work. The CPU is [PicoRV32](https://github.com/YosysHQ/picorv32) (YosysHQ, ISC license). The frame is from 11-13, the program from 11-16, the top-level reset and the breadboard from 11-12
- Tang Nano 20K clock (pin 4) and button (pin 88, 1 when pressed): the constraint files of Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) (8-25)
- Tang Nano 9K clock (pin 52) and button (pin 4): `led/src/9K_LED_project.cst` of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
- Numbers of LUTs, flip-flops and block RAM of the GW2AR-18 and GW1NR-9: nextpnr-himbaechel's `Device utilisation` and Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html) and [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- Synthesis and place and route tools: [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build) (Yosys, nextpnr-himbaechel, gowin_pack)
