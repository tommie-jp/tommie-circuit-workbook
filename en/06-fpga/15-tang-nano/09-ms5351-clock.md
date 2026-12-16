---
book: fpga
chapter: 15
id: 15-9
title: Change the Frequency with the 20K's Clock Generator IC (MS5351) and Count It inside the FPGA
tier: 200
source: 自作
board: BB
device: FPGA
ja: 56db4f704b025628b96aa89a0d7f21394ac31a6c
---

# 15-9 Change the Frequency with the 20K's Clock Generator IC (MS5351) and Count It inside the FPGA

> [!WARNING]
> **Only the serial readings and how the LEDs blink to the eye have been checked on hardware.** On 2026-12-15 a real Tang Nano 20K (V3923) was programmed, the frequencies were changed from the terminal, and the numbers on the serial port were read. The LEDs were checked by eye on 2026-12-16.
> Timing the LED flashes of `top_mon`, measuring with the AD3 and running on batteries have not been checked yet (those values are calculated).

Besides the 27 MHz crystal, the Tang Nano 20K has 3 **clocks whose frequency can be changed from the PC**.
They come from the clock generator IC MS5351, set by typing at the terminal of the board's programming chip (BL616). **You can change the clock going into the circuit without reprogramming the FPGA.**

In this exercise one of the MS5351 outputs (CLK1, FPGA pin 11) is counted by a **frequency counter** inside the FPGA,
and the result is sent to the PC over the board's USB serial (8-26). The reference is the 27 MHz crystal.
Before that, the divided-down clocks blink the LEDs on the board, so you can see by eye that the settings typed at the terminal take effect.
The same circuit also sends the counted frequencies to the serial port once every 3 s. If you have an Analog Discovery 3 (AD3), view the waves on its oscilloscope ("Checking with the LEDs, the serial port and the AD3").

There are 2 new principles.

1. **How to pass a number between 2 unrelated clocks.** The counting side runs on the MS5351 clock, and the side that times one second runs on the crystal.
   Narrow the crossing signals down to 1 bit, and read the multi-bit number after it has stopped changing (a continuation of 9-7 and 9-8)
2. **The ±1 count error.** The edges of the one-second window and the edges of the wave being counted are not aligned. The count moves by 1

The frequency counter does not use the AD3: it runs with only the wiring on the board, and what you read is the number on the PC terminal.

## Setting the MS5351

The procedure from Sipeed's wiki (the Unbox page of the Tang Nano 20K). All the commands except those with `-s` worked on a real 20K.

1. Open the board's serial port on a PC terminal (115 200 bps; 8-26)
2. Type `Ctrl+x`, `Ctrl+c` and press Enter. When `TangNano20K />` appears, you are in the BL616 terminal.
   In the VS Code Serial Monitor, typing `^x` sends it as plain characters, so send `18`, `03`, `03` in hexadecimal (section 1 of [the side note](09-ms5351-clock/README.md))
3. Type the following commands

| Command | What it does |
| --- | --- |
| `pll_clk O1=50M` | puts out 50 MHz on CLK1 |
| `pll_clk` | shows the current settings (`[EN]` is on, `[DIS]` is stopped) |
| `pll_clk O1` | stops CLK1 |
| `pll` | shows and changes the settings down to the divider ratios (section 2 of [the side note](09-ms5351-clock/README.md)) |
| `pll_clk -s` | saves the settings (can also be written together with a setting, as `pll_clk O2=100M -s`) |
| `choose uart` | goes back from the BL616 terminal to the state connected to the FPGA's UART |

| MS5351 output | Name in the command | FPGA pin |
| --- | --- | --- |
| CLK0 | `O0` | 10 |
| CLK1 | `O1` | 11 |
| CLK2 | `O2` | 13 |

- The pairing of CLK1 and `O1` is certain, because the wiki gives `pll_clk O1=50M` as "put 50 M on CLK1". That `O0` is CLK0 and `O2` is CLK2 was checked by counting on hardware
- `pll_clk` takes integers (such as `25M` and `12345K`). Its help says 4K to 133M, but on hardware 500K to 133M were accepted, and 100K and below and 200M were refused
- A new board comes with a circuit Sipeed wrote (the LiteX terminal). On the 20K at hand, `pll` showed all 3 outputs as `[DIS]` (stopped)

## Crossing between 2 clocks

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/plantuml/09-ms5351-clock.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 What crosses is two 1-bit toggles. The number (32 bits) is read after it has stopped

rectangle "Reference side (clk, 27 MHz crystal)" as REF #E8F0FE {
  rectangle "gate\ninverts gate_tgl\nevery 27 000 000 clocks" as GATE
  rectangle "receive\ncopies xlatch to value\nwhen done_tgl changes" as CAP
  rectangle "turn into decimal\nand send by UART" as DEC
}
rectangle "Measured side (clk_x, CLK1 of the MS5351)" as X #FFF8E1 {
  rectangle "take through 2 stages\nchange = gate boundary" as SYNC
  rectangle "xcnt counts rising edges\nat the boundary keep it in xlatch,\ninvert done_tgl" as CNT
}

GATE -right-> SYNC : gate_tgl (1 bit)
SYNC -down-> CNT : boundary
GATE -[hidden]down-> CAP
CNT -left-> CAP : done_tgl (1 bit)
CNT -left-> CAP : xlatch (32 bits;\nheld until next boundary)
CAP -down-> DEC : value, valid
@enduml
```

</details>

- **The reference side** inverts `gate_tgl` every 27 000 000 clocks (one second). It is an inversion rather than a pulse so that it is not missed even if the measured side's clock is slow (9-7)
- **The measured side** takes `gate_tgl` through 2 stages of flip-flops (9-2) and treats the clock where the value changed as **the gate boundary**. At the boundary it keeps the count so far, `xcnt`, in `xlatch` and sets `xcnt` back to 1. At the same time it inverts `done_tgl` to tell the reference side it has kept the count
- **The reference side** takes `done_tgl` through 2 stages and copies `xlatch` to `value` when it changes. `xlatch` next changes at the boundary one second later,
  so when it is read all 32 wires have stopped. The key point is **never to read a multi-bit number with another clock while it is changing** (if you do, old and new are mixed bit by bit; 9-8)
- The boundary is decided by the measured side's clock. The delay of taking through 2 stages (2 to 3 clocks of the measured side) applies equally to the start and end of the window, so it does not remain in the window length

### The ±1 count error

The window is one second long, but where its edges fall on the measured wave is not fixed. The number of rising edges in the window is,
for a frequency of f [Hz], f rounded down or one more than that. **With a one-second gate, the reading moves by ±1 Hz.**

- When measuring 50 MHz, ±1 Hz is ±0.02 ppm, far smaller than the error of a crystal (usually tens of ppm; this board's value was not checked)
- When measuring 1 kHz, ±1 Hz is ±0.1 %. Low frequencies are coarse with this way of counting. Count the period with the reference clock instead (0-9 of the circuits book)
- Averaging several readings shows the fraction. In the simulation, with a wave equivalent to 12 345 679 Hz, 24 691 and 24 692 appeared 25 and 13 times (mean 24 691.34, true value 24 691.36)
- **The reading is only as right as the 27 MHz reference.** If the crystal is off by +20 ppm, the window is 20 ppm short and the reading comes out 20 ppm low

## Verilog

### fcount.v — the gate and the counter

```verilog
// Frequency counter. Makes a window (gate) of GATE clocks of the reference clock clk, and counts how many times the measured clock clk_x
// rose during it. The 2 clocks are unrelated, so the only signal crossing is a 1-bit "toggle", taken through 2 stages (9-7).
// The counted value (multi-bit) is read well after it changes (a form that avoids the Gray code of 9-8)
module fcount #(
    parameter GATE = 27_000_000        // gate length in clocks (1 second at 27 MHz; the count is then directly in Hz)
) (
    input             clk,             // reference. The board's 27 MHz
    input             rst,
    input             clk_x,           // measured side
    output reg [31:0] value,           // count of the previous gate
    output reg        valid            // 1 only in the clock where value is updated (once per gate)
);
    localparam integer W = $clog2(GATE);

    // --- reference side: invert gate_tgl every GATE clocks ---
    reg [W-1:0] gcnt;
    reg         gate_tgl;
    wire        tick = (gcnt == GATE[W-1:0] - 1'b1);
    always @(posedge clk)
        if (rst) begin
            gcnt <= {W{1'b0}}; gate_tgl <= 1'b0;
        end else if (tick) begin
            gcnt <= {W{1'b0}}; gate_tgl <= ~gate_tgl;
        end else
            gcnt <= gcnt + 1'b1;

    // --- measured side: take gate_tgl through 2 stages; at a change, keep the count and start again ---
    reg [2:0]  gx;                     // gx[1] is the 2nd-stage output, gx[2] the value one clock earlier
    reg [31:0] xcnt, xlatch;
    reg        done_tgl;
    initial begin gx = 3'b000; xcnt = 32'd0; xlatch = 32'd0; done_tgl = 1'b0; end
    always @(posedge clk_x) begin
        gx <= {gx[1:0], gate_tgl};
        if (gx[2] != gx[1]) begin      // gate boundary
            xlatch   <= xcnt;
            xcnt     <= 32'd1;         // count the boundary clock as the 1st of the next gate
            done_tgl <= ~done_tgl;
        end else
            xcnt <= xcnt + 32'd1;
    end

    // --- back to the reference side: take done_tgl through 2 stages. xlatch does not change until the next boundary (1 gate later) ---
    reg [2:0] dx;
    reg       fresh;                   // an answer came from the measured side during this gate
    always @(posedge clk)
        if (rst) begin
            dx <= 3'b000; fresh <= 1'b0; value <= 32'd0; valid <= 1'b0;
        end else begin
            dx    <= {dx[1:0], done_tgl};
            valid <= 1'b0;
            if (dx[2] != dx[1]) begin
                value <= xlatch;
                fresh <= 1'b1;
            end
            // report in the middle of the gate. If no answer came, clk_x has stopped, so report 0
            if (gcnt == GATE[W-1:0] / 2) begin
                if (!fresh) value <= 32'd0;
                valid <= 1'b1;
                fresh <= 1'b0;
            end
        end
endmodule
```

- The measured side has no reset, because a synchronous reset does not work while `clk_x` is stopped. The initial values are given with `initial` (2-18; on a Gowin FPGA they are the values right after programming)
- While `clk_x` is stopped, `done_tgl` never comes. So `fresh` is checked in the middle of the gate, and 0 is reported if nothing came
- The 1st and 2nd lines right after programming or changing the frequency are counts of windows shorter than one second, so throw them away

### dec_tx.v — turn into decimal and send

It turns the 32-bit number into 10 decimal digits and sends `0050000000` and a newline. The conversion repeats "add 3 to each digit that is 5 or more, then shift everything left by 1 bit" 32 times,
using no division. Sending uses `uart_tx` of 7-1 (27 MHz, 115 200 bps; 8-26). The full text is in `sim/09-ms5351-clock-dec.v`.

```verilog
    // add 3 to each digit that is 5 or more (digits that would become 10 or more when shifted left are set up to carry first)
    function [39:0] add3(input [39:0] d);
        integer k;
        begin
            add3 = d;
            for (k = 0; k < 10; k = k + 1)
                if (d[4*k +: 4] >= 4'd5) add3[4*k +: 4] = d[4*k +: 4] + 4'd3;
        end
    endfunction
```

Doubling 5 gives 10, which stays inside the 4-bit digit as 1010 instead of carrying. Add 3 first to make 8, and shifting left gives 1 0000: a 1 carries to the upper digit and the lower digit becomes 0.

### top.v — the top level for the Tang Nano 20K

```verilog
// Top level for the Tang Nano 20K. Counts the frequency of MS5351 output CLK1 (pin 11) every second against the 27 MHz crystal,
// and sends it as 10 decimal digits to the board's USB serial
module top #(
    parameter GATE = 27_000_000
) (
    input  clk,                        // pin 4. The board's 27 MHz (reference)
    input  rst,                        // pin 88. Button S1 (1 when pressed)
    input  clk_x,                      // pin 11. CLK1 of the MS5351 (measured side)
    output txd,                        // pin 69. FPGA → PC (the board's USB serial)
    output led_n                       // pin 15. The board's LED (lit at 0). Toggles at each report
);
    // Reset for the first 8 clocks after programming, without pressing S1 (without this, no line came out on hardware)
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk) if (!por[3]) por <= por + 1'b1;
    wire rst_i = rst || !por[3];

    wire [31:0] value;
    wire        valid, busy;
    reg         led;

    fcount #(.GATE(GATE)) u_cnt (.clk(clk), .rst(rst_i), .clk_x(clk_x), .value(value), .valid(valid));
    dec_tx u_dec (.clk(clk), .rst(rst_i), .value(value), .start(valid), .txd(txd), .busy(busy));

    always @(posedge clk)
        if (rst_i)        led <= 1'b0;
        else if (valid) led <= ~led;
    assign led_n = ~led;

    wire unused = busy;
endmodule
```

The constraint file `top.cst`. To measure CLK0 or CLK2, change the 11 of `clk_x` to 10 or 13.

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "clk_x" 11;
IO_PORT "clk_x" IO_TYPE=LVCMOS33 PULL_MODE=NONE;
IO_LOC "txd" 69;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "led_n" 15;
IO_PORT "led_n" IO_TYPE=LVCMOS33 DRIVE=8;
```

## Run it (simulation)

The testbench (`sim/09-ms5351-clock-tb.v`) shortens the gate to 54 000 clocks (2 ms) and reads `txd` at 115 200 bps back into lines.
The count is the number of rising edges in 2 ms, so the frequency [Hz] is the count × 500. The measured clock is given by its period `XPER_PS` (ps).

```bash
# bash on WSL2
iverilog -g2012 -P tb_fcount.XPER_PS=20000 -s tb_fcount -o tb \
    09-ms5351-clock-tb.v 09-ms5351-clock-top.v 09-ms5351-clock-fcount.v 09-ms5351-clock-dec.v 01-uart-tx.v
vvp tb
```

```text
line 1: 0000000000 (2.038 ms, LED = 1)
line 2: 0000100016 (4.038 ms, LED = 0)
line 3: 0000100000 (6.038 ms, LED = 1)
line 4: 0000100000 (8.038 ms, LED = 0)
line 5: 0000100000 (10.038 ms, LED = 1)
```

| Measured period (frequency) | Expected count in a 2 ms window | Reading from line 3 |
| --- | --- | --- |
| 20 ns (50 MHz) | 100 000.0 | 100 000 |
| 10 ns (100 MHz) | 200 000.0 | 200 000 |
| 5 ns (200 MHz) | 400 000.0 | 400 000 |
| 3.333 ns (300.03 MHz) | 600 060.0 | 600 060 |
| 81 ns (12.345 679 MHz) | 24 691.36 | 24 691 and 24 692 (25 and 13 of 40 lines) |
| 1 µs (microsecond) (1 MHz) | 2 000.0 | 2 000 |
| stopped | 0 | 0 |

- Line 1 is 0 because no answer has come yet, and line 2 is high because the first window is long (counted from right after programming). From line 3 it is right
- At frequencies that divide evenly, the phase relation of the 2 clocks is the same every time, and the reading did not move. The 2 oscillators on hardware are unrelated, so the last digit moves by ±1
- The simulation has no delays. That 300 MHz could be counted is in theory only; the real upper limit is set by the place-and-route estimate below and the input pin

## Synthesis and place-and-route

```bash
# bash on WSL2
yosys -p "read_verilog top.v fcount.v dec_tx.v uart_tx.v; synth_gowin -family gw2a -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

| What to look at | Result (Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179) |
| --- | --- |
| nextpnr LUT4, ALU, DFF, IOB | 530, 216, 248, 5 |
| estimated maximum frequency (`clk`, reference side) | 195.54 MHz (PASS at 27 MHz) |
| estimated maximum frequency (`clk_x`, measured side) | 292.57 MHz |
| size of `top.fs` | 4,618,824 bytes |

- The longest path on the measured side is the carry of the 32-bit `xcnt + 1` (8-15). The estimate is 292 MHz, but **whether the input pin can go that far is another matter** (not verified). On hardware, counting worked up to 133 MHz, the upper limit of `pll_clk`
- `--freq 27` only has both clocks checked at 27 MHz. If you feed 100 MHz into `clk_x`, read for yourself that the estimate exceeds 100 MHz (9-9)
- The tools may check the paths between the 2 clocks (`gate_tgl`, `done_tgl`, `xlatch`) as if they were the same clock. Here they are protected by the 2-stage design, so do not rely on the reported numbers (9-7)

## Running on batteries

Fig. 2 is the wiring that runs the programmed Tang Nano 20K on 3 AA batteries (4.5 V). Setting the MS5351 and reading the count are done from the PC over USB, so keep the USB connected meanwhile (with D<sub>1</sub>, the batteries can stay connected too).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/09-ms5351-clock-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Tang Nano 20K on 3 AA batteries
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

## Checking with the LEDs, the serial port and the AD3

The 3 outputs of the MS5351 are put out in 3 ways. **With the LEDs and the serial port, you need nothing but the board and a USB cable.**

- **LEDs on the board**: divided by 2<sup>25</sup> (33 554 432). 50 MHz lights the LED once every 0.671 s, slow enough to count by eye. For comparison, the 27 MHz crystal is divided by the same ratio and put out on a 4th LED
- **Serial port**: 3 copies of `fcount` count for 1 s each, and a line of the form `CLK0=0025000000 CLK1=0050000000 CLK2=0000000000` is sent once every 3 s. The numbers are in Hz
- **IO73, IO74 and IO75 of the header**: divided by 64 and read with the AD3 oscilloscope. **64 times the reading is the MS5351 frequency**; 50 MHz becomes 781.25 kHz.
  They are divided because the MS5351 outputs do not come out on the headers, and because 50 MHz is too fast to view on a breadboard (up to 3 MHz)

### The divider circuit

The top module `top_mon` in `sim/09-ms5351-clock-mon.v` is just 4 copies of the following `divmon` (the 3 MS5351 outputs and the 27 MHz crystal). The LEDs light on 0, so `slow` is inverted on the way out.
Added to these are 3 copies of `fcount` and `mon_tx`, which turns the numbers into one line of text and sends it (`sim/09-ms5351-clock-mon-tx.v`; the conversion to decimal is the same as in `dec_tx`).

```verilog
// A W-bit counter. Bit 5 divides by 64 and the top bit by 2 to the power W; both are square waves with equal H and L
module divmon #(
    parameter W = 25
) (
    input  clk,
    output q64,
    output slow
);
    reg [W-1:0] cnt;
    initial cnt = {W{1'b0}};
    always @(posedge clk) cnt <= cnt + 1'b1;
    assign q64  = cnt[5];
    assign slow = cnt[W-1];
endmodule
```

| Clock | FPGA input | LED (divided by 2<sup>25</sup>) | Output divided by 64 | Breadboard hole |
| --- | --- | --- | --- | --- |
| MS5351 CLK0 | pin 10 | LED0 (pin 15) | IO73 (header position 01) | i10 |
| MS5351 CLK1 | pin 11 | LED1 (pin 16) | IO74 (header position 02) | i11 |
| MS5351 CLK2 | pin 13 | LED2 (pin 17) | IO75 (header position 03) | i12 |
| 27 MHz crystal | pin 4 | LED3 (pin 18) | none | none |

With the component side up and the USB connector on the left, LED0 to LED5 sit to the right of the S1 button at the lower left, **in number order from the left** (board version V3923; the version is printed on the back).
Each one runs from +3.3 V through 510 Ω to its pin, so it lights when the pin is 0. LED4 (pin 19) and LED5 (pin 20) are not used.

```bash
# WSL2 bash (in 06-fpga/15-tang-nano/sim)
yosys -p "read_verilog 09-ms5351-clock-mon.v 09-ms5351-clock-mon-tx.v 09-ms5351-clock-fcount.v ../../07-serial/sim/01-uart-tx.v; synth_gowin -family gw2a -top top_mon -json mon.json"
nextpnr-himbaechel --json mon.json --write mon-pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=09-ms5351-clock-mon.cst --freq 133
gowin_pack -d GW2A-18C -o mon.fs mon-pnr.json
openFPGALoader -b tangnano20k mon.fs
```

It writes to SRAM, so unplugging and replugging USB brings the original circuit back.

### Type at the terminal and read the serial port and the LEDs

Program `mon.fs` and enter the BL616 terminal. The lines from the FPGA and the BL616 terminal share one serial port, so **after each command type `choose uart` and read the lines from the FPGA**,
then enter the terminal again with `18`, `03`, `03` (hexadecimal) before the next command. If no line appears after programming, the port is on the terminal side; type `choose uart` then too.

For the LEDs, time how long one takes to **light 10 times** with a stopwatch (start on a flash counted as 0, and stop on 10). The one that lights every 1.24 s before you type anything is the 27 MHz crystal (LED3).

Even without timing, you can tell by comparing the 4 LEDs once you have typed up to step 3. **The 2nd from the left (LED1) is the fastest, and only the 3rd (LED2) does not blink.** This is what was seen on hardware on 2026-12-16.

| Step | Command | Serial line (hardware, 2026-12-15) | LED (calculated) | AD3 (calculated) |
| --- | --- | --- | --- | --- |
| 1 | (before typing) | `0000000000` for all 3 | only LED3 blinks, 10 times in 12.4 s | no change |
| 2 | `pll_clk O0=25M` | `CLK0=0024999874` | LED0: 10 times in 13.4 s | IO73 is 390.6 kHz |
| 3 | `pll_clk O1=50M` | `CLK1=0049999748` | LED1: 10 times in 6.7 s | IO74 is 781.3 kHz |
| 4 | `pll D1@P0:32,0,1` | `CLK1=0000000000` | LED1 stops | IO74 stops |
| 5 | `pll O1@D1:0` | `CLK1=0024999874` | LED1: 10 times in 13.4 s | IO74 is 390.6 kHz |
| 6 | `pll O1@D1:2` | `CLK1=0006249968` | LED1: 3 times in 16.1 s | IO74 is 97.7 kHz |
| 7 | `pll_clk O2=100M` | `CLK2=0099999496` | LED2: 10 times in 3.4 s | IO75 is 1.563 MHz |
| 8 | `pll_clk O1` | `CLK1=0000000000` | LED1 stops | IO74 stops |

- The last digit on the serial port moves by ±1. The first line after a command may be an odd number, counted in a window during which the frequency changed
- **Frequency from the LED**: f [MHz] = 33.55 × number of flashes ÷ seconds. Taking the error of a hand-pressed stopwatch as 0.2 s, 10 flashes (6.7 s) give ±3 %.
  A stopped LED may stay on or stay off
- The frequency made with `pll` is **25 MHz × P ÷ D ÷ 2<sup>rdiv</sup>**. The readings of steps 5 and 6 agree with it (25 × 32 ÷ 32 = 25 MHz, and a quarter of it is 6.25 MHz)
- **As step 4 shows, changing D stops the output.** It is easy to miss, because `pll` still shows `[ EN]`. Writing O again restarts it at the new frequency
- Writing as far as `,0`, as in `pll O1@D1:2,0`, prints `invalid value 'num'`, but the setting took effect. Leave it out and the message does not appear
- The settings are not saved unless you add `-s`. To go back, stop the outputs with `pll_clk O0`, `pll_clk O1` and `pll_clk O2`

If you are not using the AD3, you can go on to "Values to check" from here. From here to "Instrument settings" are the figures and settings for connecting the AD3.

### Schematic (for reading with the AD3)

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/circuit/09-ms5351-clock.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 CLK0 and CLK1 divided by 64, on AD3 1+ and 2+
parts:
  AD:
    type: device
    at: 2,4.25
    label: AD3 Scope
    pins: [1+, 2+, 1-, 2-, GND]
    turn: mirror
  U1: tang-nano-20k 8,6
  G1: ground 4,5.5
  G2: ground 5.5,9.5
wires:
  - AD.1+ -- U1.IO73
  - AD.2+ -- U1.IO74
  - AD.1- -| 4,5.5
  - AD.2- -| 4,5.5
  - AD.GND -| 4,5.5
  - U1.GND20 -| 5.5,9.5
```

</details>

### Wiring diagram (for reading with the AD3)

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/09-ms5351-clock-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 20K IO73 and IO74 to the AD3 scope. USB power
board: half
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  AD:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1+, 2+, 1-, 2-, GND]
wires:
  - j29 -- -b29 black
  - AD.1+ -- i10 yellow
  - AD.2+ -- i11 blue
  - AD.1- -- -b15 black
  - AD.2- -- -b17 black
  - AD.GND -- -b19 black
```

</details>

- The board stays connected to the PC while you use the terminal, so the 5 V of USB-C is the only supply needed. The batteries (Fig. 2) are not needed
- The bottom − rail is GND. The board's GND (position 20, column 29) and the AD3's 1−, 2− and GND go into it
- To view CLK2, move the 2+ wire from i11 to i12 (IO75)
- IO73 to IO75 are 3.3 V. Do not connect the AD3's V+

### Instrument settings

| Item | Value |
| --- | --- |
| Scope | 1+ = IO73, 2+ = IO74. Vertical 1 V/div for both |
| Time base | 500 ns/div |
| Trigger | rising edge of 2+, 1.65 V |
| Measurements | Frequency and Maximum of both |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/scope/09-ms5351-clock.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 CLK0 (CH1) and CLK1 (CH2), divided by 64
time: 500ns/div
trigger: ch2 rising 1.65V
ch1: {wave: square 390.625kHz 1.65V offset 1.65V, range: 1V/div, position: 0.5div}
ch2: {wave: square 781.25kHz 1.65V offset 1.65V, range: 1V/div, position: -3.5div}
measure: [freq, vmax]
```

</details>

The figure shows ideal waveforms. The phase relation of CH1 and CH2 is not fixed (it may differ from the figure on hardware).

## Values to check

From here on these are the values of the frequency counter (`top.v`). The hardware values were read on a real 20K on 2026-12-15. One line a second appears on the PC terminal (`python3 -m serial.tools.miniterm <port> 115200`).

| Operation | Line to look for | Hardware |
| --- | --- | --- |
| `pll_clk O1=50M`, then `choose uart` | around `0050000000`. The last digit moves by ±1 | `0049999747` and `0049999748` |
| `pll_clk O1=100M` | around `0100000000` | `0099999491` and `0099999492` |
| `pll_clk O1` (stop) | `0000000000` | `0000000000` |
| the board's LED0 (pin 15) | turns on and off every second (the sign of a report) | turned on and off every second (seen by eye on 2026-12-16) |
| deviation from 50 MHz | the difference between the crystal and MS5351 errors appears (for example, a reading of 50 000 500 is +10 ppm) | −5.1 ppm |

- The MS5351 reference is 25 MHz, separate from the FPGA's 27 MHz crystal (section 3 of [the side note](09-ms5351-clock/README.md)). **What the reading shows is the difference between the errors of the 2 oscillators**;
  it was about −5 ppm at 25, 50, 100 and 133 MHz alike. This measurement cannot tell which one is off by how much

## Verification by simulation

With Verilator 5.042 (lint), Icarus Verilog 12.0 (tests), Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29),
`sim/09-ms5351-clock-top.v`, `-fcount.v`, `-dec.v`, `.cst`, `-tb.v` and `sim/01-uart-tx.v` of 7-1 were run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`, `top`) | 0 warnings | 0 | Agrees |
| 50, 100, 200 MHz (from line 3) | 100 000, 200 000, 400 000 | the same | Agrees |
| 300.03 MHz, 1 MHz | 600 060, 2 000 | the same | Agrees |
| 12.345 679 MHz (40 lines) | 24 691 25 times, 24 692 13 times | the same (plus 0 on line 1 and 24 697 on line 2) | Agrees |
| when stopped | 0 | 0 continues | Agrees |
| form of a line | 10 digits and a newline | 10 digits, CR, LF | Agrees |
| place-and-route | LUT4 530, ALU 216, DFF 248, IOB 5, 195.54 MHz and 292.57 MHz | the same (the frequencies move with each placement) | Agrees |
| changing to pin 10 or 13 | place-and-route passes | passed | Agrees |
| bitstream | 4,618,824 bytes | the same | Agrees |

`sim/09-ms5351-clock-mon.v`, `-mon-tx.v`, `-mon.cst` and `-mon-tb.v` of "Checking with the LEDs, the serial port and the AD3" were run on 2026-12-15 with Verilator 5.053 and Icarus Verilog 14.0 (both development versions) and the same Yosys, nextpnr and gowin_pack as above.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`, `top_mon`) | 0 warnings | 0 | Agrees |
| 25 MHz and 50 MHz divided by 64 | 390.625 kHz, 781.25 kHz | periods 2,560 ns and 1,280 ns, H is half of each | Agrees |
| LED periods (25 MHz, 50 MHz, 27 MHz) | 1.342 s, 0.671 s, 1.243 s | shortened to a division by 1024: 40.960 µs, 20.480 µs, 37.927 µs. Multiplied by 2<sup>15</sup>, the same | Agrees |
| CLK2 left stopped | no change | 0 edges on both IO75 and the LED (the LED stays off) | Agrees |
| serial lines (window shortened to 2 ms, 3 lines) | 50 000, 100 000, 0 for 25 MHz, 50 MHz, stopped | the same | Agrees |
| place-and-route | all 3 MS5351 clocks above their 133 MHz limit | estimates of 277 MHz or more; the reference-side `clk` is 182.55 MHz (PASS with `--freq 133`; LUT4 1295, ALU 444, DFF 717, IOB 12) | Agrees |

The testbench sets `rst` to 1 at the start, so the fault of "never reset until S1 is pressed" did not show in simulation. It was found when no line came out on hardware, and fixed by adding `por` to `top.v`. What had stopped was the `state` of `dec_tx`: yosys had turned it into one-hot form (one FF per state), and it started from all zeros, which is no state at all (8-26).

Not checked: the timing of the LED flashes of `top_mon` (only the order of speeds and the stopped one were seen), measurement with the AD3, running on batteries, `-s` (saving the settings), inputs above 133 MHz.

## Sources

Original work. `uart_tx` is the original of 7-1.

- The MS5351, the `pll_clk` and `choose` commands, CLK0 to CLK2 and pins 10, 11, 13: Sipeed's [Tang Nano 20K Unbox page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html)
- Board specifications (MS5351, BL616, 27 MHz crystal): Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- LED numbers, pins and the 510 Ω: page 6 of Sipeed's [Tang Nano 20K schematic (version 3923)](https://dl.sipeed.com/TANG/Nano_20K/2_Schematic/v3923/Tang_Nano_20K_3923_Schematics.pdf). The order on the board is from the [assembly drawing](https://dl.sipeed.com/TANG/Nano_20K/3_Bit_number_map/v3923/Tang_Nano_20K_3923-Assembly.pdf) of the same version
- UART pins (69, 70): [`uart/src/top.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/uart/src/top.cst) of Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example)
- How to build for the 20K: `examples/Makefile` of [Apicula](https://github.com/YosysHQ/apicula)
