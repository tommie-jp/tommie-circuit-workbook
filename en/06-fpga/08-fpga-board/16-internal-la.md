---
book: fpga
chapter: 8
id: 8-16
title: Putting a logic analyzer inside the FPGA
tier: 200
source: 自作
board: BB
device: FPGA
ja: a3da62c1a0eada1495fee8f486637f03864e6259
---

# 8-16 Putting a logic analyzer inside the FPGA

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passed a self-checking test in Verilator, and yosys synthesis, nextpnr place-and-route and
> `gowin_pack` bitstream generation were run on a PC. Programming, the exchange over USB serial and the vendor tool (GAO) have not been run.
> The "Values to check" are simulation and synthesis values, not measured values.

The Logic of the AD3 can only see **signals taken out to pins**. Inside the FPGA there are many signals not taken out to pins:
middle bits of a counter, the state of a state machine, a pulse that rises for one clock. Adding pins to see them means rewriting the constraints file,
adding wires, and being bound by the 3 MHz rule (8-13).

So **put the logic analyzer itself inside the FPGA**. It reads the inside signals with the FPGA clock, stores them in block RAM,
and later sends them to the PC. In this exercise the logic analyzer made in 12-6 (`la`) is connected to inside signals instead of pins. The circuit being watched is the divider of 8-13.

There is no Analog Discovery 3 (the inside signals go to the PC over the board's USB, so the AD3 is not needed). The wiring diagram shows only the board inserted with the battery wiring added (Fig. 3, Fig. 4).
The screen figure is not the AD3 but the values returned by this inside logic analyzer drawn as waveforms (Fig. 2).

## Two ways

| Way | Tools | Contents | Path to the PC |
| --- | --- | --- | --- |
| Write it yourself (this exercise) | `la` (Verilog) and `la.py` of 12-6 | a ring memory, a trigger and a UART transmitter | the board's USB serial (pins 17 and 18) |
| Vendor tool | **GAO** (Gowin Analyzer Oscilloscope) of Gowin EDA | the tool builds and adds the circuit. Signals are chosen on screen | JTAG (the same path as programming) |

Gowin's GAO guide (SUG114) describes GAO as something where "the FPGA stores signals in memory according to conditions, and they are read out over JTAG and shown on screen".
The mechanism is the same as in this exercise. What differs is who writes the circuit and the path to the PC. GAO needs Gowin EDA, and
**it is not installed here, so this exercise has not tried it** (whether GAO works with the programmer on the Tang Nano 9K board has not been checked either. 8-18).
The one you write yourself can be made with only open tools (yosys, nextpnr), and you can read all of it.

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/16-internal-la.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Signals of the watched circuit (8-13) go to the inputs of la instead of pins. la sends the stored values to the PC over USB serial

rectangle "Pin 52\n27 MHz" as CLK
rectangle "Divider of 8-13\nclkdiv × 3" as DIV #FFF8E1
rectangle "p3 and tick\n(added in this exercise)" as EXTRA #FFF8E1
rectangle "IO38, IO37, IO36\n(as in 8-13)" as PINS
rectangle "la (12-6)\n2-stage input → ring memory\n(2 block RAMs)\n→ UART 115 200 bps" as LA #E6F4EA
rectangle "Pins 17, 18\nUSB serial → PC\nla.py → VCD" as PC

CLK --> DIV
DIV --> PINS
DIV --> LA : out_3m, out_1m, out_100k\n(ch0–ch2)
DIV --> EXTRA
EXTRA --> LA : p3 (ch3), tick (ch4–ch7)
LA --> PC
@enduml
```

</details>

The 8 inputs (ch0–ch7) are connected to the following.

| ch | Signal | On a pin? |
| --- | --- | --- |
| 0–2 | `out_3m`, `out_1m`, `out_100k` (the 3 lines of 8-13) | yes (IO38, IO37, IO36) |
| 3 | `p3`: a pulse that is 1 only on the clock where `out_3m` rose (1 clock wide = 37 ns) | no |
| 4–7 | `tick`: a 4-bit counter that advances one per clock. A ruler for how many clocks apart the read values are | no |

## Verilog

Only the top level `top_ila` is new. `clkdiv` is from 8-13, and `la` with its `capture`, `uart_tx` and `uart_rx` are from 12-6, used unchanged.
The whole file is `sim/16-internal-la-top.v`.

```verilog
    // ---- the watched circuit (as in 8-13)
    wire rst = ~rst_n;
    clkdiv #(.N(9))   d3m   (.clk(clk), .rst(rst), .out(out_3m));
    clkdiv #(.N(27))  d1m   (.clk(clk), .rst(rst), .out(out_1m));
    clkdiv #(.N(270)) d100k (.clk(clk), .rst(rst), .out(out_100k));

    // ---- make and watch 2 signals that are not on pins
    always @(posedge clk)
        if (la_rst) begin
            out_3m_d <= 1'b0;
            tick     <= 4'd0;
        end else begin
            out_3m_d <= out_3m;
            tick     <= tick + 4'd1;
        end
    wire p3 = out_3m & ~out_3m_d;     // 1 for just one clock after the rise of out_3m (37 ns wide)

    // ---- logic analyzer (uses la of 12-6 as is)
    wire [7:0] probe = {tick, p3, out_100k, out_1m, out_3m};   // ch7..ch0
    la u_la (.clk(clk), .rst(la_rst), .din(probe), .rxd(rxd), .txd(txd),
             .waiting(waiting), .sending(sending));
```

- **The watched circuit does not change by a single line.** Putting in the logic analyzer only added wires to the signals to watch
- `capture` inside `la` takes its inputs through 2 FF stages (9-2). That is meant for signals from pins, but does no harm for inside signals: every ch is stored with the same 2-clock delay
- `la_rst` is the same as in 12-6: the 15 clocks right after power-on. `tick` and `out_3m_d` are also cleared by it

The constraints file `sim/16-internal-la.cst` has the 5 lines of 8-13, plus `rxd` (pin 18), `txd` (pin 17) and 2 LEDs (pins 10, 11) of 12-6.
The 8 inputs of `la` are not connected to pins, so they are not in the constraints file.

```bash
# bash on WSL2
verilator --lint-only -Wall -Wno-DECLFILENAME --top-module top_ila \
    16-internal-la-top.v clkdiv.v la.v capture.v uart_tx.v uart_rx.v
```

The lint gives 0 warnings apart from the file-name warning `DECLFILENAME`.

## Run it (simulation)

The testbench `sim/16-internal-la-tb.v`, like the test of 12-6, sends the setting bytes over UART in place of the PC and checks the returned `'D'` and 4,096 bytes.

| Run | Rate (`div`) | Trigger | Samples kept before |
| --- | --- | --- | --- |
| 1 | 27 MS/s (1) | rising edge of ch2 (`out_100k`) | 16 |
| 2 | 1 MS/s (27) | same | 16 |

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_ila 16-internal-la-tb.v 16-internal-la-top.v \
    clkdiv.v la.v capture.v uart_tx.v uart_rx.v
./obj_dir/Vtb_ila
```

```text
ok 1: 'D' + 4096 bytes
ok 1: ch2 (out_100k) rises at sample[16]
ok 1: out_3m and out_1m rise together with out_100k
ok 1: tick +1 per sample (27 MS/s = every clock)
   out_3m  : rises 455, every 9 samples bad 0
ok 1: out_3m period 9 samples
   out_1m  : rises 152, every 27 samples bad 0
ok 1: out_1m period 27 samples
   out_100k: rises 16, every 270 samples bad 0
ok 1: out_100k period 270 samples
   p3      : 455 pulses, each 1 sample wide right at out_3m rise (bad 0)
ok 1: p3 = 1 sample after each out_3m rise
   sample[14..20] (hex) = 60 70 8f 97 a7 b7 c6
   1 MS/s: out_3m changes 0 times in 4096 samples
ok 2: out_3m looks constant at 1 MS/s
   1 MS/s: out_100k rises 409, every 10 samples bad 0
ok 2: out_100k period 10 samples
PASS
```

- **At 27 MS/s, one sample is read per clock.** `tick` rose by 1 per sample. 3 MHz rises once every 9 samples, and 1 MHz once every 27
- **`p3`, which is not on a pin, is visible too.** It is 1 sample (37 ns) wide, 455 times, at the same place as the rise of `out_3m`. Taken to a pin and watched with the AD3,
  a 37 ns pulse would be outside the 3 MHz rule of the breadboard. Read inside, it can be read regardless of the rule
- `sample[16]` = 0x8F is `tick` 8 with the lower 4 bits 1111 (`p3`, `out_100k`, `out_1m` and `out_3m` all 1). The place where the three rise together (8-13) is the trigger point
- **At 1 MS/s, 3 MHz appears to stand still.** Reading every 27 clocks reads the same point every exactly 3 periods of 3 MHz (a period of 9 clocks), so all 4,096 values were the same.
  When the reading rate is slower than twice the signal, it looks like a different shape from the real one (aliasing). Inside signals are most reliably **read with the FPGA clock itself**

## The screen returned by the inside logic analyzer

Turning the values of run 1 into a VCD with `la.py` of 12-6 and opening it in a waveform viewer (0-6) should give this shape around the trigger (drawn from the simulation values).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/logic/16-internal-la.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 4 lines read at 27 MS/s inside, p3 is a 37 ns pulse
device: generic
time: 100ns/div
start: -200ns
sample: 27MHz
signals:
  out_3m:   clock 3MHz duty 44.4%
  out_1m:   clock 1MHz duty 48.1%
  out_100k: clock 100kHz
  p3:       clock 3MHz duty 11.1%
cursors: [18.5ns, 351.9ns]
trigger: out_100k rising at 0s
expect:
  - match: 37.04 ns
    why: p3 is a 1-clock pulse made with the same clock as the reader, and always falls in exactly 1 sample
```

</details>

- `device: generic` in the figure means this is the screen of the inside logic analyzer of this exercise, not the AD3
- The cursors are in the middle of two pulses of `p3` (18.5 ns and 351.9 ns). ΔX (delta X) is 333.4 ns and 1/ΔX is 2.999 MHz, the period of 3 MHz
- H of `out_3m` is 4 samples (148 ns) and H of `out_1m` is 13 samples (481 ns), the same numbers as in the table of 8-13
- The figure's notice "shorter than 2 samples" is a caution for reading a pin signal from outside. It does not apply to this exercise, which reads inside a pulse made with the same clock (marked as known with `expect:`)

## What putting it in uses

The circuit of 8-13 alone and with `la` put in were compared with yosys 0.70+16 and nextpnr-himbaechel 0.11.1-63 (`--freq 27`).

| Where to look | 8-13 alone | With `la` | Increase |
| --- | --- | --- | --- |
| LUT4 (nextpnr) | 75 / 8,640 | 574 / 8,640 | 499 |
| ALU | 42 | 210 | 168 |
| DFF | 21 | 296 | 275 |
| Block RAM (BSRAM) | 0 / 26 | 2 / 26 | 2 |
| IOB | 5 | 9 | 4 (rxd, txd, 2 LEDs) |

- The ring memory of 4,096 × 8 bits went into 2 block RAMs (2 `DPB` in the `stat` of yosys). **The depth of an inside logic analyzer is set by the free block RAM**
- The estimated maximum frequency is 146.65 MHz (PASS at 27 MHz). It runs on the same clock as the watched circuit, so a slow logic analyzer lowers the limit of the whole circuit
- The LUT4 increase is 499, more than 6 times the circuit of 8-13. Put into a small circuit, the watching tool is larger. Together they are about 6 % of the Tang Nano 9K

### It does not fit with yosys 0.33

Synthesized with the yosys 0.33 used in 8-4 and 8-8 and with `-json`, the ring memory became not block RAM but 512 small RAMs made of LUTs (`RAM16SDP4`).
LUT4 reached 8,772 / 8,640 (101 %), and nextpnr stopped with `Unable to place cell … RAM16SDP4`.
The same 0.33 without `-json` puts it into 2 `DP`. The `synth_gowin -h` of 0.33 explains `-json` as "disables features not yet supported by nextpnr-gowin".
**Synthesize circuits with large memories with the newer yosys of OSS CAD Suite (0.70+16 in this exercise).** The same goes for the circuit of 12-6.

## Wiring diagram

Just insert the board into the breadboard and connect the USB-C cable and the batteries. No signal wires are added to the breadboard.

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 9K (GW1NR-9) | 1 | The FPGA board. Power, programming and USB serial from USB-C |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | 4 | 1 for GND, 3 for the battery + |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC (8-3). Insert its leads into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries (8-3) |

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/16-internal-la-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Tang Nano 9K, USB-C and batteries, no signal wires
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
wires:
  - BAT.+ -- a28 red
  - BAT.- -- -t29 black
  - a31 -- +t31 red
  - +t18 -- a18 red
  - a23 -- -t23 black
```

</details>

- The placement and the battery wiring are the same as in 8-3. D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time. Whether it runs on power fed into the `5V` pin has not been checked
- **This exercise sends the stored values to the PC over USB serial, so keep the USB-C cable connected.** The batteries only help when you take the board away from the PC after programming and keep `out_3m` and the others running
- To compare IO38, IO37 and IO36 on the pins with the AD3 (step 4 below), connect j1–j3 to DIO0–DIO2 and GND to the − rail, as in Fig. 3 of 8-13

### Building it with the Tang Nano 20K

The placement and the battery wiring are the same as Fig. 3 of 8-3 (`@ b10`, the batteries and the diode in columns 1–9 on the left).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/16-internal-la-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 With the Tang Nano 20K, only USB-C and batteries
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
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
```

</details>

| Signal | 9K pin | 20K pin |
| --- | --- | --- |
| `out_3m`, `out_1m`, `out_100k` | IO38, IO37, IO36 (header pins 1–3) | IO73, IO74, IO75 (header pins 1–3) |
| `clk` (the board's 27 MHz) | 52 | 4 |
| Reset push button | 4 (`rst_n`, 0 when pressed) | 88 (`rst`, 1 when pressed) |
| `rxd` (PC → FPGA) | 18 | 70 |
| `txd` (FPGA → PC) | 17 | 69 |
| `led_n[0]`, `led_n[1]` (board LEDs) | 10, 11 | 15, 16 |

The lines that change in the 20K constraints file are these (the whole file is `sim/16-internal-la-20k.cst`).

```text
IO_LOC "clk" 4;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "out_3m" 73;
IO_LOC "out_1m" 74;
IO_LOC "out_100k" 75;
IO_LOC "rxd" 70;
IO_LOC "txd" 69;
IO_LOC "led_n[0]" 15;
IO_LOC "led_n[1]" 16;
```

- The 20K button gives 1 when pressed, so the top level names the reset input `rst` and drops the line `wire rst = ~rst_n;` (8-25). `la` and `clkdiv` do not change. The top level is `sim/16-internal-la-20k.v` (`top_ila_20k`)
- The USB serial of the 20K is pins 69 and 70 (8-25). Pass the name of the 20K's USB serial to `--port` of `la.py`
- Programming is `openFPGALoader -b tangnano20k` (8-25). Programming the 20K and the exchange with `la.py` have not been run

## Steps for checking on hardware

1. Make `top_ila.fs` with `yosys` (0.70+16), `nextpnr-himbaechel` and `gowin_pack`, and program it with `openFPGALoader -b tangnano9k` (8-4)
2. `python3 la.py --port <the board's USB serial> --rate 27M --trigger rise:2 --pre 16 -o in.vcd` (12-6)
3. Open `in.vcd` in a waveform viewer and see whether it has the same layout as Fig. 2 (`p3` is 1 sample at the rise of `out_3m`). The result is "measure and write"
4. At the same time, read IO38 (`out_3m`) with the Logic of the AD3 (the wiring of 8-13) and compare whether its period matches the 3 MHz read inside. The result is "measure and write"

## Values to check

Simulation and synthesis/place-and-route values. Not measured on hardware.

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| Periods of `out_3m`, `out_1m`, `out_100k` at 27 MS/s | 9, 27, 270 samples | Verilator test |
| Width and number of `p3` | 1 sample (37 ns), 455 times in 4,096 samples | same |
| Value at the trigger point | `sample[16]` = 0x8F | same |
| `out_3m` at 1 MS/s | all 4,096 samples the same (appears to stand still) | same |
| Increase | LUT4 499, ALU 168, DFF 275, BSRAM 2 | nextpnr (yosys 0.70+16) |
| Estimated maximum frequency | 146.65 MHz | nextpnr 0.11.1-63 |
| VCD returned on hardware | "measure and write" | the steps above |

## Verification by simulation

`sim/16-internal-la-top.v` `sim/16-internal-la-tb.v` `sim/16-internal-la.cst`, with `sim/13-divide-for-breadboard-clkdiv.v` of 8-13 and `sim/06-la.v` `sim/06-la-capture.v` `sim/06-la-uart-tx.v` `sim/06-la-uart-rx.v` of 12-6,
were run again with Verilator 5.042, Yosys 0.33, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack (Apicula 0.35.dev3).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`) | 0 | 0 | Agrees |
| Test (`tb_ila`) | the output above | same (`PASS`) | Agrees |
| Synthesis (0.70+16) | `DPB` 2, ALU 171 | same (LUT 364, FF 296) | Agrees |
| Place-and-route (`json` of 0.70+16) | LUT4 574, ALU 210, DFF 296, BSRAM 2, IOB 9, 146.65 MHz | same | Agrees |
| 8-13 alone (0.70+16) | LUT4 75, ALU 42, DFF 21 | same | Agrees |
| 0.33 (with `-json`) | `RAM16SDP4` 512, LUT4 101 %, place-and-route stops | same | Agrees |
| 0.33 (without `-json`) | `DP` 2 | same | Agrees |
| Bitstream | `gowin_pack` passes | passed (3,556,680 bytes) | Agrees |
| Synthesis and place-and-route for the 20K (`sim/16-internal-la-20k.v`, `-20k.cst`, `synth_gowin -family gw2a`, `GW2AR-LV18QN88C8/I7`, `gowin_pack -d GW2A-18C`) | passes | passed (0.70+16. Lint 0 apart from `DECLFILENAME`. LUT4 573, ALU 210, DFF 296, BSRAM 2 / 46, IOB 9, 257.93 MHz, PASS at 27 MHz, `.fs` 7,261,470 bytes) | Agrees |

Fig. 2 is drawn from the numbers of the test (periods of 9, 27 and 270 samples, `p3` 1 sample wide). Turning it into a VCD with `la.py` was checked in the test of 12-6 (`test_la.py`) and was not run in this exercise.

## Sources

Original work.

- The watched circuit: 8-13. The logic analyzer (`la`, `capture`, `uart_tx`, `uart_rx`, `la.py`): 12-6
- GAO: the Introduction of Gowin's [Gowin Analyzer Oscilloscope User Guide (SUG114)](https://cdn.gowinsemi.com.cn/SUG114E.pdf)
- Synthesis and place-and-route: [Yosys](https://github.com/YosysHQ/yosys), [nextpnr](https://github.com/YosysHQ/nextpnr), [Apicula](https://github.com/YosysHQ/apicula)
- Pins 17 and 18 as the board's USB serial: the constraints files of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) (the same as 12-6)
