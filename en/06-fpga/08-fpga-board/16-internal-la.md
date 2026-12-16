---
book: fpga
chapter: 8
id: 8-16
title: Putting a logic analyzer inside the FPGA
tier: 200
source: 自作
board: BB
device: FPGA
ja: bc956f9460322921eb85fa3eeb9eecdb6c835e79
---

# 8-16 Putting a logic analyzer inside the FPGA

> [!WARNING]
> **On a real Tang Nano 20K, only the readings of the inside logic analyzer have been checked** (2026-12-16, "Results on hardware" below).
> The comparison with the AD3, running from batteries, a real Tang Nano 9K and the vendor tool (GAO) have not been checked.
> Fig. 2 and the values that come from Verilator or nextpnr are simulation and synthesis/place-and-route values.

The Logic of the AD3 can only see **signals taken out to pins**. Inside the FPGA there are many signals not taken out to pins:
middle bits of a counter, the state of a state machine, a pulse that rises for one clock. Adding pins to see them means rewriting the constraints file,
adding wires, and being bound by the 3 MHz rule (8-13).

So **put the logic analyzer itself inside the FPGA**. It reads the inside signals with the FPGA clock, stores them in block RAM,
and later sends them to the PC. In this exercise the logic analyzer made in 12-6 (`la`) is connected to inside signals instead of pins. The circuit being watched is the divider of 8-13.
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

There is no Analog Discovery 3 (the inside signals go to the PC over the board's USB, so the AD3 is not needed). The wiring diagram shows only the board inserted with the battery wiring added (Fig. 3).
There is no schematic: only the USB-C cable and the batteries connect to the board, and there are no parts outside the board.
The screen figure is not the AD3 but the values returned by this inside logic analyzer drawn as waveforms (Fig. 2).

## Two ways

| Way | Tools | Contents | Path to the PC |
| --- | --- | --- | --- |
| Write it yourself (this exercise) | `la` (Verilog) and `la.py` of 12-6 | a ring memory, a trigger and a UART transmitter | the board's USB serial (pins 69 and 70) |
| Vendor tool | **GAO** (Gowin Analyzer Oscilloscope) of Gowin EDA | the tool builds and adds the circuit. Signals are chosen on screen | JTAG (the same path as programming) |

Gowin's GAO guide (SUG114) describes GAO as something where "the FPGA stores signals in memory according to conditions, and they are read out over JTAG and shown on screen".
The mechanism is the same as in this exercise. What differs is who writes the circuit and the path to the PC. GAO needs Gowin EDA, and
**it is not installed here, so this exercise has not tried it** (whether GAO works with the programmer on the Tang Nano 20K board has not been checked either. 8-18).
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

rectangle "Pin 4\n27 MHz" as CLK
rectangle "Divider of 8-13\nclkdiv × 3" as DIV #FFF8E1
rectangle "p3 and tick\n(added in this exercise)" as EXTRA #FFF8E1
rectangle "IO73, IO74, IO77\n(as in 8-13)" as PINS
rectangle "la (12-6)\n2-stage input → ring memory\n(2 block RAMs)\n→ UART 115 200 bps" as LA #E6F4EA
rectangle "Pins 69, 70\nUSB serial → PC\nla.py → VCD" as PC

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
| 0–2 | `out_3m`, `out_1m`, `out_100k` (the 3 lines of 8-13) | yes (IO73, IO74, IO77) |
| 3 | `p3`: a pulse that is 1 only on the clock where `out_3m` rose (1 clock wide = 37 ns) | no |
| 4–7 | `tick`: a 4-bit counter that advances one per clock. A ruler for how many clocks apart the read values are | no |

## Verilog

Only the top level `top_ila_20k` is new. `clkdiv` is from 8-13, and `la` with its `capture`, `uart_tx` and `uart_rx` are from 12-6, used unchanged.
The whole file is `sim/16-internal-la-20k.v`.

```verilog
    // ---- the watched circuit (as in 8-13)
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
- The 20K button (pin 88) gives 1 when pressed, so the input `rst` goes straight to the reset of `clkdiv` (8-25)

The constraints file `sim/16-internal-la-20k.cst` has the 5 lines of 8-13, plus `rxd` (pin 70), `txd` (pin 69) and 2 LEDs (pins 15, 16).
The USB serial of the 20K is on pins 69 and 70 (8-25).
The 8 inputs of `la` are not connected to pins, so they are not in the constraints file.

```bash
# bash on WSL2
verilator --lint-only -Wall -Wno-DECLFILENAME --top-module top_ila_20k \
    16-internal-la-20k.v clkdiv.v la.v capture.v uart_tx.v uart_rx.v
```

The lint gives 0 warnings apart from the file-name warning `DECLFILENAME`.

## Run it (simulation)

The testbench `sim/16-internal-la-20k-tb.v`, like the test of 12-6, sends the setting bytes over UART in place of the PC and checks the returned `'D'` and 4,096 bytes.

| Run | Rate (`div`) | Trigger | Samples kept before |
| --- | --- | --- | --- |
| 1 | 27 MS/s (1) | rising edge of ch2 (`out_100k`) | 16 |
| 2 | 1 MS/s (27) | same | 16 |

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_ila_20k 16-internal-la-20k-tb.v 16-internal-la-20k.v \
    clkdiv.v la.v capture.v uart_tx.v uart_rx.v
./obj_dir/Vtb_ila_20k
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
- `sample[16]` = 0x8F is `tick` 8 (the upper 4 bits, different on every capture) with the lower 4 bits 1111 (`p3`, `out_100k`, `out_1m` and `out_3m` all 1). The place where the three rise together (8-13) is the trigger point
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
| LUT4 (nextpnr) | 74 / 20,736 | 581 / 20,736 | 507 |
| ALU | 42 | 210 | 168 |
| DFF | 21 | 296 | 275 |
| Block RAM (BSRAM) | 0 / 46 | 2 / 46 | 2 |
| IOB | 5 | 9 | 4 (rxd, txd, 2 LEDs) |

- The ring memory of 4,096 × 8 bits went into 2 block RAMs (2 `DPB` in the `stat` of yosys). **The depth of an inside logic analyzer is set by the free block RAM**
- The estimated maximum frequency is 228.41 MHz (PASS at 27 MHz). It runs on the same clock as the watched circuit, so a slow logic analyzer lowers the limit of the whole circuit
- The LUT4 increase is 507, more than 6 times the circuit of 8-13. Put into a small circuit, the watching tool is larger. Together they are about 3 % of the Tang Nano 20K
- Synthesize with the yosys of OSS CAD Suite (0.70+16 in this exercise). The OS's yosys 0.33 has no `-family` option for `synth_gowin` (`Unknown option`) and cannot synthesize for the 20K

## Wiring diagram

Just insert the board into the breadboard and connect the USB-C cable and the batteries. No signal wires are added to the breadboard.

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | The FPGA board. Power, programming and USB serial from USB-C |
| — | Breadboard (half, 30 columns) | 1 | |
| — | Jumper wires | 4 | 1 for GND, 3 for the battery + |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC (8-3). Insert its leads into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries (8-3) |

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/16-internal-la-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Tang Nano 20K with USB-C and batteries, no signal wires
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

- Placement and battery wiring are the same as Fig. 2 of 8-3 (`@ b10`, batteries and diode in columns 1–9 on the left). D<sub>1</sub> stops backflow when USB and the batteries are connected at the same time. Whether it runs when fed from the `5V` pin has not been checked
- **This exercise sends the stored values to the PC over USB serial, so keep the USB-C cable connected.** The batteries help only when, after programming, the board is taken away from the PC to keep putting out `out_3m` and the others
- To compare IO73, IO74 and IO77 on the pins with the AD3 (step 4 below), connect i10, i11 and i14 to DIO0–DIO2 and GND to the − rail, as in Fig. 3 of 8-13. IO75 (position 03) is wired on the board to the BL616 boot select (BOOT), so it is not used (8-2)
- Give `--port` of `la.py` the name of the 20K's USB serial. Programming the 20K and the exchange with `la.py` have not been run

### Building it with the Tang Nano 9K

<details><summary>Wiring diagram, pin table, top level, constraints and synthesis results for the 9K (Fig. 4)</summary>

On the 9K (8-2), placement and battery wiring are the same as in "Building it with the Tang Nano 9K" in 8-3 (`@ b10` on a full breadboard, with the batteries and the diode in columns 1–9 on the left).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/16-internal-la-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 With the Tang Nano 9K, only USB-C and batteries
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
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
```

</details>

- The parts are the same as for the 20K, with U1 replaced by a Sipeed Tang Nano 9K (GW1NR-9) and the breadboard by a full one (63 columns)
- To compare IO38, IO37 and IO36 on the pins with the AD3, connect j10–j12 to DIO0–DIO2 and GND to the − rail, as in Fig. 6 of 8-13

| Signal | 20K pin | 9K pin |
| --- | --- | --- |
| `out_3m`, `out_1m`, `out_100k` | IO73, IO74, IO77 (header positions 01, 02, 05) | IO38, IO37, IO36 (header positions 01–03) |
| `clk` (the board's 27 MHz) | 4 | 52 |
| Reset push button | 88 (`rst`, 1 when pressed) | 4 (`rst_n`, 0 when pressed) |
| `rxd` (PC → FPGA) | 70 | 18 |
| `txd` (FPGA → PC) | 69 | 17 |
| `led_n[0]`, `led_n[1]` (board LEDs) | 15, 16 | 10, 11 |

The 9K button gives 0 when pressed, so the top level `top_ila` (`sim/16-internal-la-top.v`) names the reset input `rst_n` and adds the line `wire rst = ~rst_n;`. `la` and `clkdiv` do not change.
The test is `sim/16-internal-la-tb.v` (`tb_ila`), and its output was the same as for the 20K.

The lines that change in the 9K constraints file are these (the whole file is `sim/16-internal-la.cst`).

```text
IO_LOC "clk" 52;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "out_3m" 38;
IO_LOC "out_1m" 37;
IO_LOC "out_100k" 36;
IO_LOC "rxd" 18;
IO_LOC "txd" 17;
IO_LOC "led_n[0]" 10;
IO_LOC "led_n[1]" 11;
```

What it uses on the 9K (yosys 0.70+16, nextpnr-himbaechel 0.11.1-63, `--freq 27`):

| Where to look | 8-13 alone | With `la` | Increase |
| --- | --- | --- | --- |
| LUT4 (nextpnr) | 75 / 8,640 | 582 / 8,640 | 507 |
| ALU | 42 | 210 | 168 |
| DFF | 21 | 296 | 275 |
| Block RAM (BSRAM) | 0 / 26 | 2 / 26 | 2 |
| IOB | 5 | 9 | 4 (rxd, txd, 2 LEDs) |

- The estimated maximum frequency is 110.50 MHz (PASS at 27 MHz). Together they are about 7 % of the Tang Nano 9K
- The bitstream is 3,556,680 bytes. Programming is `openFPGALoader -b tangnano9k` (not run)

**It does not fit with yosys 0.33.** Synthesized for the 9K with the yosys 0.33 used in 8-4 and 8-8 and with `-json`, the ring memory became not block RAM but 512 small RAMs made of LUTs (`RAM16SDP4`).
LUT4 reached 8,774 / 8,640 (101 %), and nextpnr stopped with `Unable to place cell … RAM16SDP4`.
The same 0.33 without `-json` puts it into 2 `DP`. The `synth_gowin -h` of 0.33 explains `-json` as "disables features not yet supported by nextpnr-gowin".
Synthesize circuits with large memories with the newer yosys of OSS CAD Suite. The same goes for the circuit of 12-6.

</details>

## Steps for checking on hardware

1. Make `top_ila_20k.fs` with `yosys` (0.70+16), `nextpnr-himbaechel` and `gowin_pack`, and program it with `openFPGALoader -b tangnano20k` (8-4, 8-25)
2. `python3 la.py --port <the board's USB serial> --rate 27M --trigger rise:2 --pre 16 -o in.vcd` (12-6)
3. Open `in.vcd` in a waveform viewer and see whether it has the same layout as Fig. 2 (`p3` is 1 sample at the rise of `out_3m`). The result is in "Results on hardware" below
4. At the same time, read IO73 (`out_3m`) with the Logic of the AD3 (the wiring of 8-13) and compare whether its period matches the 3 MHz read inside. The result is "measure and write"

## Results on hardware

On 2026-12-16 a Tang Nano 20K was programmed as in step 1 (SRAM), and a capture was taken with `la.py` as in step 2.
Then `capture` of `la.py` was called repeatedly from Python, and the 4,096 values were checked on the PC. They were not viewed in a waveform viewer.

| Where to look | Expected | Hardware |
| --- | --- | --- |
| `tick` | +1 per sample | nothing missing or repeated |
| Periods of `out_3m`, `out_1m`, `out_100k` | 9, 27, 270 samples | same |
| `p3` | 1 sample at each rise of `out_3m` | same (455 times in 4,096 samples) |
| Trigger point | the rise of `out_100k` | same (16, 1,024 and 4,000 samples kept before it) |
| `out_3m` at 1 MS/s | appears to stand still | all 4,096 samples the same (0 in some captures, 1 in others) |

- The check at 27 MS/s was made 48 times, and everything agreed all 48 times
- **A circuit broken on purpose was caught.** With the divider of `out_3m` changed from 9 to 10, the period read as 10 samples and the check failed
- **The value of `tick` differs on every capture.** The trigger sample was 0x5F, 0x3F, 0xDF and so on. `tick` repeats every 16 clocks and `out_100k` every 270,
  so `tick` at the trigger is not fixed. Compare the lower 4 bits (F), and that `tick` goes up by 1
- **Reception was garbled twice.** After the broken circuit was programmed for the first time, the first 2 captures did not start with `'D'`.
  Programming was repeated 10 more times, but it did not happen again. The cause is not known. `la.py` refuses data that does not start with `'D'` and stops, so capture again

**The hardware test found that stopping with `F` loses one sample** (2026-12-16). At 27 MS/s, waiting for a trigger that never happens and then stopping with `F`, everything after sample 1,024 (the trigger point) was shifted, 3 times out of 3.
On the clock that received `F`, `capture` did not advance the address and overwrote one sample. After `capture` of 12-6 was fixed, all 4,096 samples agreed, 4 times out of 4.
Captures stopped by the trigger lost nothing even before the fix. The table above was taken with the circuit before the fix.

With the fixed circuit, 5 values of the samples kept before the trigger (0 to 4,095), 3 rates (27, 5.4 and 1 MS/s), a pattern trigger and `F` were tried one after another, and no sample differed from the expected value.

## Values to check

Simulation and synthesis/place-and-route values, with the hardware readings added.

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| Periods of `out_3m`, `out_1m`, `out_100k` at 27 MS/s | 9, 27, 270 samples | Verilator test |
| Width and number of `p3` | 1 sample (37 ns), 455 times in 4,096 samples | same |
| Value at the trigger point | lower 4 bits of `sample[16]` are F (0x8F in the test) | same |
| `out_3m` at 1 MS/s | all 4,096 samples the same (appears to stand still) | same |
| Increase | LUT4 507, ALU 168, DFF 275, BSRAM 2 | nextpnr (yosys 0.70+16) |
| Estimated maximum frequency | 228.41 MHz | nextpnr 0.11.1-63 |
| VCD returned on hardware | periods of 9, 27 and 270 samples, `p3` 1 sample | hardware ("Results on hardware" above) |
| Period of IO73 read with the AD3 | "measure and write" | step 4 above |

## Verification by simulation

`sim/16-internal-la-20k.v` `sim/16-internal-la-20k-tb.v` `sim/16-internal-la-20k.cst`, with `sim/13-divide-for-breadboard-clkdiv.v` of 8-13 and `sim/06-la.v` `sim/06-la-capture.v` `sim/06-la-uart-tx.v` `sim/06-la-uart-rx.v` of 12-6,
were run again with Verilator 5.042, Yosys 0.33, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack (Apicula 0.35.dev3).
The 9K files `sim/16-internal-la-top.v` `sim/16-internal-la-tb.v` `sim/16-internal-la.cst` were also run.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`, `top_ila_20k`) | 0 | 0 | Agrees |
| Test (`tb_ila_20k`) | the output above | same (`PASS`) | Agrees |
| Synthesis (0.70+16, 20K) | `DPB` 2, ALU 171 | same (LUT 371, FF 296) | Agrees |
| Place-and-route (20K) | LUT4 581, ALU 210, DFF 296, BSRAM 2 / 46, IOB 9, 228.41 MHz | same | Agrees |
| 8-13 alone (20K) | LUT4 74, ALU 42, DFF 21 | same | Agrees |
| 0.33 for the 20K | does not pass, no `-family` | `Unknown option` | Agrees |
| 20K bitstream | `gowin_pack` passes | passed (7,261,470 bytes) | Agrees |
| 9K test (`tb_ila`) | the same output as the 20K | same (`PASS`) | Agrees |
| 9K place-and-route (`json` of 0.70+16) | LUT4 582, ALU 210, DFF 296, BSRAM 2 / 26, IOB 9, 110.50 MHz | same | Agrees |
| 9K, 8-13 alone | LUT4 75, ALU 42, DFF 21 | same | Agrees |
| 9K, 0.33 (with `-json`) | `RAM16SDP4` 512, LUT4 101 %, place-and-route stops | same | Agrees |
| 9K, 0.33 (without `-json`) | `DP` 2 | same | Agrees |
| 9K bitstream | `gowin_pack` passes | passed (3,556,680 bytes) | Agrees |

The 20K place and route was run again after moving `out_100k` from pin 75 to pin 77 (as in 8-13). The estimated maximum frequency changed from 257.93 MHz to 279.80 MHz (the placement changed); the resources used and the bitstream size stayed the same.
On 2026-12-16 it was run again after fixing `capture` of 12-6 (stopping with `F` lost one sample). LUT4 grew from 573 to 581 on the 20K and from 574 to 582 on the 9K, and the estimated maximum frequency changed from 279.80 MHz to 228.41 MHz on the 20K and from 146.65 MHz to 110.50 MHz on the 9K.

Fig. 2 is drawn from the numbers of the test (periods of 9, 27 and 270 samples, `p3` 1 sample wide). Turning it into a VCD with `la.py` was checked in the test of 12-6 (`test_la.py`) and on hardware in this exercise.

## Sources

Original work.

- The watched circuit: 8-13. The logic analyzer (`la`, `capture`, `uart_tx`, `uart_rx`, `la.py`): 12-6
- GAO: the Introduction of Gowin's [Gowin Analyzer Oscilloscope User Guide (SUG114)](https://cdn.gowinsemi.com.cn/SUG114E.pdf)
- Synthesis and place-and-route: [Yosys](https://github.com/YosysHQ/yosys), [nextpnr](https://github.com/YosysHQ/nextpnr), [Apicula](https://github.com/YosysHQ/apicula)
- Pins 69 and 70 as the USB serial of the 20K board: 8-25 (`uart/src/top.cst` of Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example))
- Pins 17 and 18 as the USB serial of the 9K board: the constraints files of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) (the same as 12-6)
