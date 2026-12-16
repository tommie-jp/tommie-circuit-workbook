---
book: fpga
chapter: 12
id: 12-6
title: Building a Small Logic Analyzer
tier: 300
source: 自作
board: BB
device: FPGA
ja: 03a7b7ab26800f0936d7e57b07f0a39648198ac9
---

# 12-6 Building a Small Logic Analyzer

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passed self-checking tests run in Verilator and Icarus Verilog, and the test in which Python on the PC turns the bytes returned by the FPGA into a VCD also passed.
> Synthesis with yosys `synth_gowin` for the FPGA of the Tang Nano 20K (GW2AR-18) and for the FPGA of the 9K (GW1NR-9), place-and-route with nextpnr and the `gowin_pack` bitstream all went through. Programming, exchange over the USB serial port and comparison with the AD3 have not been done.
> The "Values to check" are simulated and calculated values, not measured values.

The AD3 Logic used all through this book is a tool that reads the voltage of its pins at a fixed rate, **stores the values in memory**, and stops and shows them on the screen when a condition (the **trigger**) comes.
This exercise builds that mechanism inside a Tang Nano 20K.
To build it with the Tang Nano 9K, open "Building it with the Tang Nano 9K" after the wiring diagram (8-2).

- Read 8 pins at a rate obtained by dividing 27 MHz (from 27 MS/s down)
- Keep writing the values read into the **block RAM** (8-11) of the FPGA as a ring, and when the trigger comes, write a fixed number more and stop. What came before the trigger is kept too (**pre-trigger**)
- Two triggers, "rising edge of one channel" and "pattern of the 8 values", and their combination
- Send the 4096 stored samples over UART to the USB serial port of the board, and write them out as a **VCD** (the waveform format of 0-6) with Python on the PC
- Feed a known pattern with the AD3 **Patterns**, read the same lines with the AD3 **Logic** too, and compare with the homemade analyzer

The exercises of the building blocks used are these.

| Block | Exercise | Role in this exercise |
| --- | --- | --- |
| Two-stage synchronizer | 9-2 | receives inputs that change regardless of the clock |
| Block RAM | 8-11 | stores 4096 samples (a RAM with separate read and write ports, 10-13) |
| UART transmit and receive | 7-1, 7-2 | uses `uart_tx` of 7-1 for transmit and `uart_rx` of 7-2 for receive as they are |
| Baud rate error | 7-6 | whether the error of 115 200 bps made from 27 MHz is acceptable |
| VCD and waveform viewer | 0-6 | view the values received on the PC in GTKWave |

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Channels | 8, header positions 01, 02, 04, 05 and 08–11 (FPGA pins 73, 74, 85, 77, 27, 28, 25, 26). All are 3.3 V inputs | one sample is one byte. Header position 03 reaches the BL616 boot strap (BOOT) (8-2) and positions 06 and 07 also connect to the board's LEDs (8-25), so they are skipped |
| Depth | 4096 samples (4096 words × 8 bits) | 2 block RAMs (DP × 2 in yosys). 2 of the 46 on the 20K (26 on the 9K), so it could be deeper |
| Sample rate | 27 MHz ÷ `div` (`div` = 1–65 535). 27 MS/s, 1 MS/s (27), 100 kS/s (270) and so on | only one divider number to hold. Rates that do not divide 27 MHz (such as 10 MS/s) cannot be chosen |
| Trigger | pattern (channels whose `mask` bit is 1 equal `value`) and, if chosen, the rising edge of one channel. `F` stops without waiting | ANDing the two conditions can express "ch0 is 1 when ch3 rises" |
| Pre-trigger | 0–4095 samples. The trigger sample is number `pre` in the sequence | the memory is a ring, so keeping what came before needs no extra circuit |
| Exchange with the PC | the USB serial port of the board (BL616) at 115 200 bps, 8N1 | 4097 bytes go in 0.36 s. At 9600 bps they take 4.3 s |
| Input voltage | 3.3 V only. Set the AD3 DIO to 3.3 V and connect directly (0-4) | 5 V on an FPGA pin destroys it (0-3) |
| Status | two LEDs of the board (pins 15 and 16). One means waiting for the trigger, the other sending | "the trigger does not come" is seen at once |

### Error of 115 200 bps

The transmitter (`uart_tx` of 7-1) makes one bit from 234 clocks of 27 MHz, so 115 385 bps (+0.16 %).
The receiver (`uart_rx` of 7-2) makes its 16x tick from 15 clocks, so 112 500 bps (−2.34 %). As in the table of 7-6, one side alone exceeds 2 %.
In the simulation of 7-6, the range in which the receiver read every character was −4.35 % to +5.55 %. If the PC side is not off, −2.34 % falls inside.
The PC sends only 8 bytes at a time, so a misread is fixed by setting again. The FPGA → PC direction, which sends a lot, has margin at +0.16 %.

### Exchange with the PC

| Direction | Bytes | Content |
| --- | --- | --- |
| PC → FPGA | `A` and 7 bytes | upper and lower `div`, `mask`, `value`, `edge` (bit7 = 1 watches a rising edge, bit2–0 is the channel), upper and lower `pre` |
| PC → FPGA | `F` | stop without waiting for the trigger (when the trigger does not come) |
| FPGA → PC | `D` and 4096 bytes | in order from `pre` samples before the trigger. Number `pre` is the trigger sample |

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/plantuml/06-logic-analyzer.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Write the 8 lines into the ring memory every div clocks; after writing past the trigger, send to the PC over UART

rectangle "ch[7:0]\n(8 pins)" as CH
rectangle "two-stage synchronizer\ns2" as SYNC #FFF8E1
rectangle "divider\nonce every div clocks" as DIV #FFF8E1
rectangle "trigger\npattern and rising edge" as TRIG #FFF8E1
rectangle "ring memory\n4096 words × 8 bits\n(2 block RAMs)" as MEM #E6F4EA
rectangle "state\nPRE → WAIT → POST → DONE" as FSM #FFF8E1
rectangle "send\nD and 4096 bytes" as DUMP #E6F4EA
rectangle "uart_tx\n115 200 bps" as TX
rectangle "uart_rx\nsettings: A and 7 bytes" as RX
rectangle "PC\nla.py → VCD" as PC

CH --> SYNC
SYNC --> MEM : value to write
SYNC --> TRIG
DIV --> MEM : write rate
TRIG --> FSM : condition met
FSM --> MEM : write address
FSM --> DUMP : storing done
MEM --> DUMP : read
DUMP --> TX
TX --> PC
PC --> RX
RX --> FSM : arm, F
RX --> DIV : div
@enduml
```

</details>

- `arm` starts writing and first stores `pre` samples (PRE). Then it waits for the trigger while going round the ring (WAIT). It remembers the address where the trigger sample was written, writes 4095 − `pre` samples from there and stops (POST → DONE)
- When it stops, the ring holds exactly 4096 samples: "`pre` before the trigger + the trigger + 4095 − `pre` after". It sends 4096 samples from "trigger address − `pre`"
- The write rate is set by `div`, and the trigger is also checked at that rate. The two-stage synchronizer delays every channel by 2 clocks (74 ns). The delay is the same for all 8 lines, so the timing between channels does not shift

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/circuit/06-logic-analyzer-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 AD3 DIO0 to DIO8 straight to 9 pins of the FPGA
parts:
  AD:
    type: device
    at: 4,4.75
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, GND]
    turn: mirror
  U1: tang-nano-20k 9,6
  G1: ground 5.5,9.2
  G2: ground 7,9.2
wires:
  - AD.DIO0 -- U1.IO73
  - AD.DIO1 -- U1.IO74
  - AD.DIO2 -- 7.5,4.25 -- 7.5,4.75 -- U1.IO77
  - AD.DIO3 -- 7.25,4.5 -- 7.25,5.5 -- U1.IO27
  - AD.DIO4 -- 7,4.75 -- 7,5.75 -- U1.IO28
  - AD.DIO5 -- 6.75,5 -- 6.75,6 -- U1.IO25
  - AD.DIO6 -- 6.5,5.25 -- 6.5,6.25 -- U1.IO26
  - AD.DIO7 -- 6.25,5.5 -- 6.25,6.5 -- U1.IO29
  - AD.DIO8 -- 6,5.75 -- 6,6.75 -- U1.IO30
  - AD.GND -| 5.5,9.2
  - U1.GND20 -| 7,9.2
notes:
  - text 8,10.3 small: to the PC via U1 USB-C (UART 115200 bps)
```

</details>

- AD3 DIO0–DIO7 connect directly to the 8 inputs of the FPGA (`ch[0]`–`ch[7]`). The AD3 Patterns puts the pattern here, and the AD3 Logic reads the same lines
- `IO75` (position 03) is wired on the board to the BL616's boot strap (BOOT), so it is not used (8-2). `IO85` (position 04) also goes to the board's TF card slot (8-2) and `IO15`, `IO16` (positions 06 and 07) to the board's LEDs (8-25), so they are skipped. DIO2 is drawn with a step down to position 05, and DIO3–DIO7 to positions 08–12
- DIO8 goes to `IO30` (position 13) and reads a copy of the UART (`txd`) that the homemade analyzer sends to the PC. The real `txd` (pin 69) is connected to the USB serial port on the board and does not come out on the header
- Pins not in the figure: the 27 MHz clock (pin 4), the USB serial port (pins 69 and 70) and the LEDs (pins 15 and 16) are connected to the FPGA on the board (8-25)
- No resistors in between. The 8 FPGA pins are inputs and the AD3 DIO also drives 3.3 V, so the voltages match. If the FPGA side were made an output by mistake it would fight the AD3, so check the constraint file before programming

## Parts

| Part | Value, part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Powered from USB-C, connected to the PC over USB serial |
| — | breadboard (full, 63 columns) | 1 | |
| — | jumper wires | about 15 | including the 3 for the battery + |
| BAT | 3 AA batteries and a battery holder (4.5 V) | 1 | power supply when running away from the PC (8-3) |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | stops the USB 5 V from flowing into the battery |
| AD | Analog Discovery 3 | 1 | outputs the inputs with Patterns, reads the same lines and the `txd` copy with Logic |

The power supply is **3.3 V** (the FPGA pins), not the book's default 5 V, because 5 V on an FPGA pin destroys it (0-3).
The + rail of the breadboard carries only the battery voltage (about 4.2 V) when running on the battery. It is not connected to the IO pins.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/breadboard/06-logic-analyzer-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 10 AD3 wires go straight into the 20K pin rows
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
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t30 -- -b30 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 green
  - AD.DIO2 -- j14 green
  - AD.DIO3 -- j17 green
  - AD.DIO4 -- j18 purple
  - AD.DIO5 -- j19 purple
  - AD.DIO6 -- j20 purple
  - AD.DIO7 -- j21 purple
  - AD.DIO8 -- j22 yellow
  - AD.GND -- -b26 black
```

</details>

- The Tang Nano 20K straddles the gap in rows b and h, from column 10, leaving columns 1–9 on the left free for the battery and the diode (`@ b10`, the same as 8-3). Positions 01–20 are the lower row (row h), leaving 2 holes, rows i and j, outside. Positions 01–05 are j10–j14 and positions 08–13 are j17–j22
- The AD3 wires go into j10, j11, j14 and j17–j22. Position 03 (j12) reaches the BL616 BOOT and position 04 (j13) the TF card (8-2), and pins 6 and 7 (j15, j16) also connect to the board's LEDs (8-25), so they are left empty. DIO0–DIO3 are green, DIO4–DIO7 purple, and DIO8 for the `txd` copy yellow. Black is only GND. Red is only the + from the battery to `5V` of the board
- Connect the FPGA GND (position 39, a11) to the upper GND rail and the AD3 GND to the lower rail, and join the two rails at column 30
- The current is only the very small current into the FPGA inputs (some tens of µA through the pull-downs, estimate). Keep the signals at 3 MHz or below, within the range of the breadboard
- The battery wiring is the same as 8-3 (from the battery + through D<sub>1</sub> (`b1` is the anode, `b5` the cathode) to the upper + rail, and from the + rail to `5V` of the board (position 40, column 10)). D<sub>1</sub> stops reverse current when USB and the battery are connected at the same time. Whether the board runs when fed from the `5V` pin has not been checked (8-3).
  This exercise, however, receives its settings and sends what it stored over the USB serial port of the USB-C, so it is normally used with USB-C connected. The battery wiring is drawn to match the figures from Chapter 8 on

### Building it with the Tang Nano 9K

<details><summary>9K schematic, wiring diagram, pin mapping and constraint file (Fig. 6, Fig. 7)</summary>

The 9K (8-2) straddles the gap in rows b and i (`@ b10`, the same as Fig. 4 of 8-3). The battery and the diode go on the left, in columns 1–9.
On the 9K the 9 AD3 wires go into header positions 13–21 in a row.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/circuit/06-logic-analyzer-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 6 On Tang Nano 9K, AD3 DIO0 to DIO8 straight to 9 pins
parts:
  AD:
    type: device
    at: 4,7.25
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, GND]
    turn: mirror
  U1: tang-nano-9k 9,6
  G1: ground 5.5,9.2
  G2: ground 10.5,9.3
wires:
  - AD.DIO0 -- U1.IO40
  - AD.DIO1 -- U1.IO35
  - AD.DIO2 -- U1.IO41
  - AD.DIO3 -- U1.IO42
  - AD.DIO4 -- U1.IO51
  - AD.DIO5 -- U1.IO53
  - AD.DIO6 -- U1.IO54
  - AD.DIO7 -- U1.IO55
  - AD.DIO8 -- U1.IO56
  - AD.GND -| 5.5,9.2
  - U1.GND -| 10.5,9.3
notes:
  - text 8,10.3 small: to the PC via U1 USB-C (UART 115200 bps)
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/breadboard/06-logic-analyzer-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 7 With Tang Nano 9K, 10 AD3 wires into the 9K pin rows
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
  AD:
    type: device
    at: bottom
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t41 -- -b41 black
  - AD.DIO0 -- j22 green
  - AD.DIO1 -- j23 green
  - AD.DIO2 -- j24 green
  - AD.DIO3 -- j25 green
  - AD.DIO4 -- j26 purple
  - AD.DIO5 -- j27 purple
  - AD.DIO6 -- j28 purple
  - AD.DIO7 -- j29 purple
  - AD.DIO8 -- j30 yellow
  - AD.GND -- -b37 black
```

</details>

| Signal | 20K header (FPGA pin) | 9K header (FPGA pin) |
| --- | --- | --- |
| `ch[0]` to `ch[3]` | IO73, IO74, IO77, IO27 (positions 01, 02, 05, 08) | IO40, IO35, IO41, IO42 (positions 13–16) |
| `ch[4]` | IO28 (position 09) | IO51 (position 17) |
| `ch[5]` to `ch[7]` | IO25, IO26, IO29 (positions 10–12) | IO53, IO54, IO55 (positions 18–20) |
| `txd_mon` | IO30 (position 13) | IO56 (position 21) |
| `txd`, `rxd` (USB serial) | on the board (pins 69 and 70) | on the board (pins 17 and 18) |
| `led_n[0]`, `led_n[1]` (LEDs) | on the board (pins 15 and 16) | on the board (pins 10 and 11) |
| Clock (27 MHz) | on the board (pin 4) | on the board (pin 52) |

- On the 9K, positions 01–24 are the lower row, and each wire is taken from the one hole in row j. Positions 13–21 are j22–j30
- The AD3 wires go into j22–j30. DIO0–DIO3 are green, DIO4–DIO7 purple, and DIO8 for the `txd` copy yellow. Black is only GND. Red is only the + from the battery to `5V` of the board
- Connect the FPGA GND (position 26, a32) to the upper GND rail and the AD3 GND to the lower rail, and join the two rails at column 41
- The battery wiring is the same as 8-3 (from the battery + through D<sub>1</sub> to the upper + rail, and from the + rail to `5V` of the board (column 27)). D<sub>1</sub> stops reverse current when USB and the battery are connected at the same time. Whether the board runs when fed from the `5V` pin has not been checked (8-3)
- **`IO79`–`IO86` (BANK3) in the right row of the 9K are 1.8 V**, so they are not used (0-3). All the pins used are in 3.3 V banks
- `top.v` is used as it is on the 9K too. The constraint file `la.cst` (`sim/06-la.cst`) is as follows

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "ch[0]" 40;
IO_PORT "ch[0]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "ch[1]" 35;
IO_PORT "ch[1]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "ch[2]" 41;
IO_PORT "ch[2]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "ch[3]" 42;
IO_PORT "ch[3]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "ch[4]" 51;
IO_PORT "ch[4]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "ch[5]" 53;
IO_PORT "ch[5]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "ch[6]" 54;
IO_PORT "ch[6]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "ch[7]" 55;
IO_PORT "ch[7]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "rxd" 18;
IO_PORT "rxd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "txd" 17;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "led_n[0]" 10;
IO_PORT "led_n[0]" PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[1]" 11;
IO_PORT "led_n[1]" PULL_MODE=UP DRIVE=8;
IO_LOC "txd_mon" 56;
IO_PORT "txd_mon" IO_TYPE=LVCMOS33 DRIVE=8;
```

- Pins 17 and 18 are the USB serial port of the board (BL702), and pins 10 and 11 the LEDs of the board (lit at 0). The numbers are the same as in the Sipeed examples (`uart` and `led` of TangNano-9K-example)
- The results of synthesis (Yosys 0.70+16), place-and-route and the bitstream for the 9K are in "Verification by simulation" below. Programming is `openFPGALoader -b tangnano9k` (not run)

</details>

## Verilog

`uart_tx.v` of 7-1 and `uart_rx.v` of 7-2 are used as they are. Three files are new.

### capture.v — ring memory and trigger

```verilog
// Keep storing 8 channels in one ring memory (2^AW words); after the trigger, store a fixed number more and stop.
// When it stops, the ring holds "pre samples before the trigger + 1 trigger sample + 2^AW − 1 − pre after it"
module capture #(
    parameter AW = 12                  // 2^12 = 4096 words
) (
    input               clk,
    input               rst,
    input         [7:0] din,           // from the pins. Changes regardless of the clock
    input               arm,           // 1 for one clock starts storing
    input               force_trig,    // 1 for one clock moves on to stopping without waiting for the trigger
    input        [15:0] div,           // read once every div clocks (1 gives 27 MS/s)
    input         [7:0] mask,          // pattern: compare only the channels that are 1
    input         [7:0] value,         //          value to compare with
    input               edge_en,       // whether a rising edge is also a condition
    input         [2:0] edge_ch,       //          rising edge of which channel
    input      [AW-1:0] pre,           // number kept before the trigger
    output              waiting,       // waiting for the trigger (to an LED)
    output              done,          // storing done
    output reg [AW-1:0] start,         // address of the head of the stored sequence (= trigger address − pre)
    input      [AW-1:0] ra,            // read address
    output reg    [7:0] rd             // value read (1 clock late)
);
    localparam [2:0] S_IDLE = 3'd0, S_PRE = 3'd1, S_WAIT = 3'd2, S_POST = 3'd3, S_DONE = 3'd4;

    reg [7:0] mem [0:(1 << AW) - 1];

    // two-stage synchronizer (9-2)
    reg [7:0] s1, s2;
    always @(posedge clk) begin
        s1 <= din;
        s2 <= s1;
    end

    // make tick 1 only once every div clocks
    reg  [15:0] dcnt;
    wire        tick = (dcnt == 16'd0);
    always @(posedge clk)
        if (rst || arm || tick) dcnt <= (div == 16'd0) ? 16'd0 : div - 16'd1;
        else                    dcnt <= dcnt - 16'd1;

    reg [2:0]    state;
    reg [AW-1:0] wa;        // next address to write
    reg [AW-1:0] n;         // number stored in PRE, number left in POST
    reg [7:0]    prev;      // value read one sample before (to see a rising edge)
    reg          have_prev;
    reg          forced;    // force_trig received (remembered until the next tick)

    wire hit_pat  = ((s2 ^ value) & mask) == 8'd0;
    wire hit_edge = !edge_en || (have_prev && !prev[edge_ch] && s2[edge_ch]);
    wire hit      = hit_pat && hit_edge;

    assign waiting = (state == S_PRE) || (state == S_WAIT);
    assign done    = (state == S_DONE);

    always @(posedge clk) begin
        if (tick && (state == S_PRE || state == S_WAIT || state == S_POST))
            mem[wa] <= s2;
        rd <= mem[ra];
    end

    always @(posedge clk)
        if (rst) begin
            state     <= S_IDLE;
            wa        <= {AW{1'b0}};
            n         <= {AW{1'b0}};
            prev      <= 8'd0;
            have_prev <= 1'b0;
            start     <= {AW{1'b0}};
            forced    <= 1'b0;
        end else if (arm) begin
            state     <= (pre == {AW{1'b0}}) ? S_WAIT : S_PRE;
            wa        <= {AW{1'b0}};
            n         <= {AW{1'b0}};
            have_prev <= 1'b0;
            forced    <= 1'b0;
        end else if (force_trig && waiting && !tick) begin
            forced    <= 1'b1;
        end else if (tick) begin
            if (force_trig && waiting) forced <= 1'b1;    // even on a tick, this sample is still stored
            case (state)
                S_PRE: begin                              // store the pre samples before the trigger first
                    wa <= wa + 1'b1;
                    n  <= n + 1'b1;
                    if (n + 1'b1 == pre) state <= S_WAIT;
                end
                S_WAIT: begin                             // wait for the trigger while going round the ring
                    wa <= wa + 1'b1;
                    if (hit || forced) begin
                        start <= wa - pre;
                        n     <= ~pre;                    // 2^AW − 1 − pre left
                        state <= (pre == {AW{1'b1}}) ? S_DONE : S_POST;
                        forced <= 1'b0;
                    end
                end
                S_POST: begin
                    wa <= wa + 1'b1;
                    n  <= n - 1'b1;
                    if (n == {{(AW-1){1'b0}}, 1'b1}) state <= S_DONE;
                end
                default: ;
            endcase
            prev      <= s2;
            have_prev <= 1'b1;
        end
endmodule
```

- The write (`mem[wa] <= s2`) and the read (`rd <= mem[ra]`) of `mem` use different addresses, so it becomes a RAM with two ports (DP in yosys). Nothing is written while sending, so the same address is never touched by both at once
- `tick` is 1 only once every `div` clocks. With `div` = 1 it is every clock (27 MS/s)
- `hit_pat` means "comparing only the bits whose `mask` is 1 with `value`, all are equal". With `mask` = 0 it always holds
- `hit_edge` holds when the previous sample `prev` is 0 and the present one is 1. The first sample after `arm` has no `prev`, so it is not taken as a rising edge
- The number written after the trigger is 4095 − `pre`, which equals the 12-bit bitwise inversion `~pre`
- `force_trig` comes for only one clock, so it is remembered in `forced` and used at the next `tick` (with a large `div` it does not necessarily come in the same clock as `tick`)
- Even when `force_trig` comes on the same clock as `tick`, that sample is stored. The first version only set `forced` without advancing the address, and one sample was lost
  (every time at 27 MS/s; found on 2026-12-16 by the hardware test of 8-16)

### la.v — receive the settings, send what was stored

```verilog
// Body of the logic analyzer. Receives settings from the PC, runs capture, and when storing is done sends to the PC over UART.
//   PC → FPGA: 'A' and 7 bytes = div (upper, lower), mask, value, edge (bit7 enables, bit2–0 is the channel), pre (upper, lower)
//              'F' = stop without waiting for the trigger
//   FPGA → PC: 'D' and 2^AW bytes (in order from pre samples before the trigger)
module la #(
    parameter CLK_HZ = 27_000_000,
    parameter BAUD   = 115_200,
    parameter AW     = 12
) (
    input        clk,
    input        rst,
    input  [7:0] din,
    input        rxd,
    output       txd,
    output       waiting,     // waiting for the trigger
    output       sending      // sending to the PC
);
    // ---- receive, and line up the setting bytes
    wire [7:0] rx_data;
    wire       rx_valid;
    /* verilator lint_off PINCONNECTEMPTY */    // frame_err and sample are not used
    uart_rx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_rx (
        .clk(clk), .rst(rst), .rxd(rxd), .data(rx_data), .valid(rx_valid),
        .frame_err(), .sample());
    /* verilator lint_on PINCONNECTEMPTY */

    reg [55:0] cfg;           // the 7 bytes received. The first byte is the upper
    reg [2:0]  ncfg;          // how many bytes are still to come
    reg        arm;
    reg        force_trig;

    always @(posedge clk)
        if (rst) begin
            cfg        <= 56'd0;
            ncfg       <= 3'd0;
            arm        <= 1'b0;
            force_trig <= 1'b0;
        end else begin
            arm        <= 1'b0;
            force_trig <= 1'b0;
            if (rx_valid) begin
                if (ncfg != 3'd0) begin
                    cfg  <= {cfg[47:0], rx_data};
                    ncfg <= ncfg - 3'd1;
                    if (ncfg == 3'd1) arm <= 1'b1;   // start on the clock after all 7 bytes are in
                end else if (rx_data == "A")
                    ncfg <= 3'd7;
                else if (rx_data == "F")
                    force_trig <= 1'b1;
            end
        end

    wire [15:0] div     = cfg[55:40];
    wire [7:0]  mask    = cfg[39:32];
    wire [7:0]  value   = cfg[31:24];
    wire        edge_en = cfg[23];
    wire [2:0]  edge_ch = cfg[18:16];
    wire [AW-1:0] pre   = cfg[AW-1:0];   // the upper 16 − AW bits are not used

    // ---- store
    wire          done;
    wire [AW-1:0] start;
    reg  [AW-1:0] ra;
    wire [7:0]    rd;

    capture #(.AW(AW)) u_cap (
        .clk(clk), .rst(rst), .din(din), .arm(arm), .force_trig(force_trig),
        .div(div), .mask(mask), .value(value), .edge_en(edge_en), .edge_ch(edge_ch),
        .pre(pre), .waiting(waiting), .done(done), .start(start), .ra(ra), .rd(rd));

    // ---- send: after 'D', 2^AW bytes from start
    localparam [2:0] D_IDLE = 3'd0, D_HDR = 3'd1, D_RD = 3'd2, D_WAIT = 3'd3, D_SEND = 3'd4;

    reg  [2:0]  dstate;
    reg  [AW:0] left;         // bytes left
    reg  [7:0]  tx_data;
    reg         tx_start;
    wire        tx_busy;
    reg         done_d;

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(tx_data), .start(tx_start), .txd(txd), .busy(tx_busy));

    assign sending = (dstate != D_IDLE);

    always @(posedge clk)
        if (rst) begin
            dstate   <= D_IDLE;
            left     <= {(AW+1){1'b0}};
            ra       <= {AW{1'b0}};
            tx_data  <= 8'd0;
            tx_start <= 1'b0;
            done_d   <= 1'b0;
        end else begin
            done_d   <= done;
            tx_start <= 1'b0;
            case (dstate)
                D_IDLE:
                    if (done && !done_d) dstate <= D_HDR;     // send once, at the moment storing is done
                D_HDR:
                    if (!tx_busy && !tx_start) begin
                        tx_data  <= "D";
                        tx_start <= 1'b1;
                        ra       <= start;
                        left     <= {1'b1, {AW{1'b0}}};
                        dstate   <= D_RD;
                    end
                D_RD:                                       // ra is out. It appears on rd on the next clock
                    dstate <= D_WAIT;
                D_WAIT:
                    dstate <= D_SEND;
                default:                                    // D_SEND
                    if (!tx_busy && !tx_start) begin
                        tx_data  <= rd;
                        tx_start <= 1'b1;
                        ra       <= ra + 1'b1;
                        left     <= left - 1'b1;
                        dstate   <= (left == {{AW{1'b0}}, 1'b1}) ? D_IDLE : D_RD;
                    end
            endcase
        end
endmodule
```

- The 7 bytes after `A` are shifted into `cfg` from the left. On the clock after all 7 bytes are in, `arm` becomes 1
- It sends only once, at the moment `done` becomes 1. After sending `D` it reads and sends 4096 times from the address `start`. The RAM read is 1 clock late, so it waits 2 clocks after putting out the address (`D_RD` `D_WAIT`)
- As in 7-1, `tx_start` is 1 for only one clock, and the circuit waits for `uart_tx` to take it and `busy` to become 1

### top.v — the top level

`top` does not use the button, so not a single line changes on either the 20K or the 9K. The pin numbers in the comments are left as those of the 9K. On the 20K only the constraint file changes (`la-20k.cst` below).

```verilog
// Top level for the Tang Nano 9K. Reads 8 pins at a division of 27 MHz and sends to the PC over the USB serial port of the board
module top (
    input        clk,        // pin 52. The 27 MHz of the board
    input  [7:0] ch,         // pins 40, 35, 41, 42, 51, 53, 54, 55. 3.3 V inputs
    input        rxd,        // pin 18. PC → FPGA (BL702 of the board)
    output       txd,        // pin 17. FPGA → PC
    output       txd_mon,    // pin 21. Same as txd (pin 17 is not on the header, so this is for viewing on the AD3)
    output [1:0] led_n       // pins 10, 11. LEDs of the board (lit at 0)
);
    reg [3:0] por;
    initial por = 4'd0;      // reset for the first 15 clocks after power-on (12-4)
    always @(posedge clk)
        if (por != 4'hf) por <= por + 4'd1;
    wire rst = (por != 4'hf);

    wire waiting, sending;
    la u_la (.clk(clk), .rst(rst), .din(ch), .rxd(rxd), .txd(txd), .waiting(waiting), .sending(sending));

    assign led_n   = ~{sending, waiting};
    assign txd_mon = txd;
endmodule
```

### Pin assignment (`la-20k.cst`)

The whole file is `sim/06-la-20k.cst`.

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "ch[0]" 73;
IO_PORT "ch[0]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "ch[1]" 74;
IO_PORT "ch[1]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "ch[2]" 77;
IO_PORT "ch[2]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "ch[3]" 27;
IO_PORT "ch[3]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "ch[4]" 28;
IO_PORT "ch[4]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "ch[5]" 25;
IO_PORT "ch[5]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "ch[6]" 26;
IO_PORT "ch[6]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "ch[7]" 29;
IO_PORT "ch[7]" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "rxd" 70;
IO_PORT "rxd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "txd" 69;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "led_n[0]" 15;
IO_PORT "led_n[0]" PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[1]" 16;
IO_PORT "led_n[1]" PULL_MODE=UP DRIVE=8;
IO_LOC "txd_mon" 30;
IO_PORT "txd_mon" IO_TYPE=LVCMOS33 DRIVE=8;
```

- Pins 69 (FPGA → PC) and 70 (PC → FPGA) are the USB serial port of the board (BL616), and pins 15 and 16 the LEDs of the board (lit by 0, as on the 9K; table in 8-2). The numbers are the same as in the Sipeed examples (TangNano-20K-example) (8-25)
- The 8 inputs are `PULL_MODE=DOWN`. A channel with no wire reads 0
- Only ch6 (`IO26`, position 11) also goes to GND through 5.1 kΩ on the board (8-2). A pin driving 3.3 V into it supplies 0.65 mA (calculated value). An ordinary logic output can be read, but a line that is 1 only through a pull-up resistor (I2C, for example) loses H level, so watch it on another channel
- Synthesis is `synth_gowin -family gw2a -top top`; how to change the device names is in 8-25. `-family` went through with Yosys 0.70+16 (OSS CAD Suite).
  Synthesis, place-and-route and the bitstream went through with the 3 steps for the 20K (8-25) (see "Verification by simulation" below). Programming the 20K and its operation have not been checked

## Run it

### FPGA test

`tb_la` runs `top` at 27 MHz, sends the settings over UART in place of the PC, and reads the 4097 bytes that come back at the middle of each bit. It has four input models.

| Test | Input | Settings | What it checks |
| --- | --- | --- | --- |
| 1 | a counter that advances by one every 1 µs (the same as the AD3 Patterns) | 1 MS/s, pattern `0x80`, `pre` 1024 | sample 1024 is 0x80, and the 4096 samples increase by 1 |
| 2 | H for 50 clocks every 300 clocks on ch3, 2.7 MHz on ch0 | 27 MS/s, rising edge of ch3, `pre` 100 | ch3 goes 0 → 1 at sample 100, and then every 300 samples |
| 3 | stays 0x55 | pattern `0xAA` (never comes), `pre` 2000 | keeps waiting. `F` stops it, and all 4096 samples are 0x55 |
| 4 | 10 kHz square wave on ch0 | 100 kS/s, no trigger, `pre` 0 | a transition every 5 samples |

```verilog
// Run top at 27 MHz, send the settings in place of the PC, and check the 4097 bytes that come back.
// The bytes that come back are written in hex to la_dump<N>.txt (test_la.py turns them into a VCD and checks it)
module tb_la;
    reg        clk = 0;
    reg  [7:0] ch = 8'd0;
    reg        rxd = 1;
    wire       txd, txd_mon;
    wire [1:0] led_n;
    integer    errors = 0;

    top dut (.clk(clk), .ch(ch), .rxd(rxd), .txd(txd), .txd_mon(txd_mon), .led_n(led_n));

    always #1 clk = ~clk;

    localparam integer BIT = 234;             // 27 MHz ÷ 115 200 bps
    localparam integer N   = 4096;

    task clocks(input integer n);
        repeat (n) @(posedge clk);
    endtask

    // ---- sending from the PC
    task pc_send(input [7:0] c);
        integer i;
        begin
            rxd = 0; clocks(BIT);
            for (i = 0; i < 8; i = i + 1) begin rxd = c[i]; clocks(BIT); end
            rxd = 1; clocks(BIT);
        end
    endtask

    task arm(input [15:0] div, input [7:0] mask, input [7:0] value, input [7:0] edge_cfg, input [15:0] pre);
        begin
            pc_send("A");
            pc_send(div[15:8]);  pc_send(div[7:0]);
            pc_send(mask);       pc_send(value);    pc_send(edge_cfg);
            pc_send(pre[15:8]);  pc_send(pre[7:0]);
        end
    endtask

    // ---- receiving on the PC (read at the middle of each bit)
    reg [7:0] got [0:N];
    integer   ngot = 0;
    always begin : rx_pc
        integer b;
        reg [7:0] c;
        @(negedge txd);
        clocks(BIT / 2);
        if (!txd) begin
            for (b = 0; b < 8; b = b + 1) begin clocks(BIT); c[b] = txd; end
            clocks(BIT);
            if (ngot <= N) got[ngot] = c;
            ngot = ngot + 1;
        end
    end

    task wait_dump(input integer timeout_clocks);
        integer t;
        begin
            t = 0;
            while (ngot < N + 1 && t < timeout_clocks) begin clocks(1000); t = t + 1000; end
            clocks(BIT * 2);
        end
    endtask

    task save(input [8*16-1:0] name);
        integer i, fd;
        begin
            fd = $fopen(name, "w");
            for (i = 0; i <= N; i = i + 1) $fdisplay(fd, "%02x", got[i]);
            $fclose(fd);
        end
    endtask

    task check(input cond, input [8*48-1:0] what);
        if (!cond) begin $display("NG %0s", what); errors = errors + 1; end
        else             $display("ok %0s", what);
    endtask

    // ---- input models
    integer mode = 0;                         // 1: counter  2: pulse train  3: constant  4: 10 kHz
    integer t_in = 0;
    always @(posedge clk) begin
        t_in <= t_in + 1;
        case (mode)
            1: if (t_in % 27 == 0) ch <= ch + 8'd1;                 // counter that advances by one every 1 µs
            2: ch <= {4'b0000, (t_in % 300) < 50, 2'b00, (t_in % 10) < 5};   // ch3 is H for 50 of every 300 clocks, ch0 is 2.7 MHz
            3: ch <= 8'h55;
            4: ch <= {7'd0, (t_in % 2700) < 1350};                  // 10 kHz square wave on ch0
            default: ch <= 8'd0;
        endcase
    end

    integer i, k, bad, rises, last, gap_bad;
    initial begin
        clocks(20);

        // 1. Read the counter at 1 MS/s (div 27) and trigger where it becomes 0x80. Keep 1024 before
        mode = 1;
        ngot = 0; arm(16'd27, 8'hFF, 8'h80, 8'h00, 16'd1024);
        check(led_n[0] == 1'b0, "1: waiting LED on");
        wait_dump(40_000_000);
        save("la_dump1.txt");
        check(ngot == N + 1 && got[0] == "D", "1: header D + 4096 bytes");
        check(txd_mon === txd, "1: txd_mon = txd");
        check(got[1 + 1024] == 8'h80, "1: sample[1024] = 0x80 (trigger)");
        bad = 0;
        for (i = 0; i < N; i = i + 1) if (got[1 + i] !== 8'h80 + i[7:0]) bad = bad + 1;
        check(bad == 0, "1: 4096 samples count up by 1");
        $display("   sample[1020..1028] = %h %h %h %h %h %h %h %h %h", got[1021], got[1022], got[1023], got[1024],
                 got[1025], got[1026], got[1027], got[1028], got[1029]);

        // 2. Trigger on the rising edge of ch3 at 27 MS/s (div 1). 100 before
        mode = 2;
        ngot = 0; arm(16'd1, 8'h00, 8'h00, 8'h83, 16'd100);
        wait_dump(40_000_000);
        save("la_dump2.txt");
        check(ngot == N + 1, "2: 4097 bytes");
        check(got[1 + 99][3] == 1'b0 && got[1 + 100][3] == 1'b1, "2: ch3 rises at sample[100]");
        rises = 0; last = -1; gap_bad = 0;
        for (i = 1; i < N; i = i + 1)
            if (!got[i][3] && got[1 + i][3]) begin
                if (last >= 0 && i - last != 300) gap_bad = gap_bad + 1;
                last = i; rises = rises + 1;
            end
        $display("   ch3 rises: %0d (every 300 samples = 90 kHz)", rises);
        check(gap_bad == 0 && rises == 14, "2: ch3 rises every 300 samples, 14 times");

        // 3. Make it wait for a pattern that never comes (0xAA), and stop it with 'F'
        mode = 3;
        ngot = 0; arm(16'd1, 8'hFF, 8'hAA, 8'h00, 16'd2000);
        clocks(200_000);
        check(led_n[0] == 1'b0 && ngot == 0, "3: still waiting (0xAA never comes)");
        pc_send("F");
        wait_dump(40_000_000);
        bad = 0;
        for (i = 0; i < N; i = i + 1) if (got[1 + i] !== 8'h55) bad = bad + 1;
        check(ngot == N + 1 && bad == 0, "3: forced, 4096 x 0x55");

        // 4. 10 kHz square wave at 100 kS/s (div 270). A transition every 5 samples
        mode = 4;
        ngot = 0; arm(16'd270, 8'h00, 8'h00, 8'h80, 16'd0);
        wait_dump(40_000_000);
        save("la_dump4.txt");
        k = 0; last = -1; gap_bad = 0;
        for (i = 1; i < N; i = i + 1)
            if (got[i][0] != got[1 + i][0]) begin
                if (last >= 0 && i - last != 5) gap_bad = gap_bad + 1;
                last = i; k = k + 1;
            end
        $display("   ch0 changes: %0d", k);
        check(got[1][0] == 1'b1 && gap_bad == 0 && k == 819, "4: 10 kHz at 100 kS/s = change every 5 samples");
        check(led_n == 2'b11, "4: LEDs off after sending");

        if (errors == 0) $display("PASS");
        else             $display("FAIL: %0d", errors);
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall capture.v
verilator --lint-only -Wall --top-module la la.v capture.v uart_tx.v uart_rx.v
verilator --lint-only -Wall --top-module top top.v la.v capture.v uart_tx.v uart_rx.v
verilator --binary --timing --top-module tb_la tb_la.v top.v la.v capture.v uart_tx.v uart_rx.v
./obj_dir/Vtb_la
```

```text
ok 1: waiting LED on
ok 1: header D + 4096 bytes
ok 1: txd_mon = txd
ok 1: sample[1024] = 0x80 (trigger)
ok 1: 4096 samples count up by 1
   sample[1020..1028] = 7c 7d 7e 7f 80 81 82 83 84
ok 2: 4097 bytes
ok 2: ch3 rises at sample[100]
   ch3 rises: 14 (every 300 samples = 90 kHz)
ok 2: ch3 rises every 300 samples, 14 times
ok 3: still waiting (0xAA never comes)
ok 3: forced, 4096 x 0x55
   ch0 changes: 819
ok 4: 10 kHz at 100 kS/s = change every 5 samples
ok 4: LEDs off after sending
PASS
```

All three lint runs give 0 warnings. The test gives ok on all 12 lines and `PASS` (about 8 seconds on the PC at hand). Icarus Verilog (`iverilog -g2012`) also gives ok on the same 12 lines and `PASS` (about a minute and a half).

- In test 1, `sample[1020..1028]` is 7c 7d 7e 7f 80 81 …, and the trigger value 0x80 came at sample 1024. The 1024 pre-trigger samples were stored before the trigger came
- In test 2, ch3 rises every 300 samples (11.1 µs, 90 kHz) at 27 MS/s, 14 times within the 4096 samples
- In test 4, 10 kHz at 100 kS/s is 10 samples per period, and there are 819 transitions (4095 ÷ 5)

### The PC side — la.py

```python
#!/usr/bin/env python3
"""Run the small logic analyzer of the Tang Nano 9K (12-6) from the PC and write a VCD.

    python3 la.py --port /dev/ttyUSB1 --rate 1M --trigger rise:3 --pre 1024 -o out.vcd
    python3 la.py --port COM5 --rate 27M --trigger pattern:xxxx1xx0 -o out.vcd

--rate is a rate that divides 27 MHz exactly (27M, 13.5M, 9M, ..., 1M, 100k and so on).
--trigger is one of rise:<ch> (rising edge), pattern:<8 chars> (leftmost is ch7; 0, 1, x),
both joined with + (rise:3+pattern:xxxxxxx1), or none (stop at once).
"""
from __future__ import annotations

import argparse
import sys
from dataclasses import dataclass
from typing import IO, Sequence

CLK_HZ = 27_000_000
BAUD = 115_200
DEPTH = 4096
CHANNELS = 8


@dataclass(frozen=True)
class Trigger:
    mask: int = 0          # compare only the channels that are 1
    value: int = 0         # value to compare with
    edge_ch: int | None = None   # channel whose rising edge is watched (None if none)


def parse_rate(text: str) -> int:
    """Turn '1M' '100k' '27000000' into the divider div. ValueError if it does not divide 27 MHz."""
    scale = {"k": 1e3, "K": 1e3, "M": 1e6}
    hz = float(text[:-1]) * scale[text[-1]] if text[-1] in scale else float(text)
    div = round(CLK_HZ / hz)
    if div < 1 or div > 0xFFFF or abs(CLK_HZ / div - hz) > hz * 1e-6:
        raise ValueError(f"{text}: use 27 MHz divided by 1 to 65535 (nearest is {CLK_HZ / max(div, 1):.0f} Hz)")
    return div


def parse_trigger(text: str) -> Trigger:
    """Turn rise:3 / pattern:xxxx1xx0 / rise:3+pattern:... / none into a Trigger."""
    mask = value = 0
    edge_ch = None
    if text == "none":
        return Trigger()
    for part in text.split("+"):
        kind, _, arg = part.partition(":")
        if kind == "rise":
            edge_ch = int(arg)
            if not 0 <= edge_ch < CHANNELS:
                raise ValueError(f"{part}: channel is 0 to 7")
        elif kind == "pattern":
            if len(arg) != CHANNELS or any(c not in "01xX" for c in arg):
                raise ValueError(f"{part}: 8 chars of 0, 1, x (leftmost is ch7)")
            for i, c in enumerate(reversed(arg)):
                if c in "01":
                    mask |= 1 << i
                    value |= int(c) << i
        else:
            raise ValueError(f"{part}: rise:<ch> or pattern:<8 chars>")
    return Trigger(mask, value, edge_ch)


def build_command(div: int, trig: Trigger, pre: int) -> bytes:
    """Make 'A' and 7 bytes (div upper/lower, mask, value, edge, pre upper/lower)."""
    if not 0 <= pre < DEPTH:
        raise ValueError(f"pre is 0 to {DEPTH - 1}")
    edge = 0 if trig.edge_ch is None else 0x80 | trig.edge_ch
    return bytes([ord("A"), div >> 8, div & 0xFF, trig.mask, trig.value, edge, pre >> 8, pre & 0xFF])


def parse_dump(raw: bytes) -> list[int]:
    """Turn the 'D' and 4096 bytes from the FPGA into the sequence of samples."""
    if len(raw) != DEPTH + 1 or raw[0] != ord("D"):
        raise ValueError(f"expected 'D' and {DEPTH} bytes, got {len(raw)} bytes (first {raw[:1]!r})")
    return list(raw[1:])


def write_vcd(out: IO[str], samples: Sequence[int], div: int, pre: int) -> None:
    """Write the samples as a VCD. Time unit is ps, 0 is the first sample. trig is 1 at the trigger sample."""
    ids = [chr(ord("!") + i) for i in range(CHANNELS)]
    trig_id = chr(ord("!") + CHANNELS)
    out.write("$date tommie-circuit-workbook 12-6 $end\n")
    out.write(f"$comment rate {CLK_HZ / div:.0f} Hz (27 MHz / {div}), trigger at sample {pre} $end\n")
    out.write("$timescale 1ps $end\n$scope module la $end\n")
    for i, ident in enumerate(ids):
        out.write(f"$var wire 1 {ident} ch{i} $end\n")
    out.write(f"$var wire 1 {trig_id} trig $end\n$upscope $end\n$enddefinitions $end\n")
    prev: int | None = None
    for n, s in enumerate(samples):
        t_ps = round(n * div * 1e12 / CLK_HZ)
        lines = [f"{(s >> i) & 1}{ident}" for i, ident in enumerate(ids)
                 if prev is None or ((s ^ prev) >> i) & 1]
        if n in (0, pre, pre + 1):
            lines.append(f"{int(n == pre)}{trig_id}")
        if lines:
            out.write(f"#{t_ps}\n" + "\n".join(lines) + "\n")
        prev = s
    out.write(f"#{round(len(samples) * div * 1e12 / CLK_HZ)}\n")


def capture(port: str, div: int, trig: Trigger, pre: int, timeout: float) -> list[int]:
    """Send the settings and receive the 4097 bytes that come back when storing is done."""
    import serial  # pyserial. Not used in the test (test_la.py)

    with serial.Serial(port, BAUD, timeout=timeout) as ser:
        ser.reset_input_buffer()
        ser.write(build_command(div, trig, pre))
        raw = ser.read(DEPTH + 1)
        if len(raw) == 0:
            ser.write(b"F")                       # the trigger does not come, so make it stop
            raw = ser.read(DEPTH + 1)
        elif len(raw) < DEPTH + 1:                # it started sending at the end of the wait
            raw += ser.read(DEPTH + 1 - len(raw))
    return parse_dump(raw)


def main(argv: Sequence[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Small logic analyzer of the Tang Nano 9K")
    ap.add_argument("--port", required=True)
    ap.add_argument("--rate", default="1M")
    ap.add_argument("--trigger", default="none")
    ap.add_argument("--pre", type=int, default=DEPTH // 4)
    ap.add_argument("--timeout", type=float, default=10.0, help="seconds to wait for the trigger, then stop with F")
    ap.add_argument("-o", "--out", default="la.vcd")
    args = ap.parse_args(argv)
    try:
        div = parse_rate(args.rate)
        trig = parse_trigger(args.trigger)
        samples = capture(args.port, div, trig, args.pre, args.timeout)
    except (ValueError, OSError, ImportError) as e:
        print(f"la.py: {e}", file=sys.stderr)
        return 1
    with open(args.out, "w", encoding="ascii") as f:
        write_vcd(f, samples, div, args.pre)
    print(f"{args.out}: {len(samples)} samples at {CLK_HZ / div:.0f} Hz, trigger at {args.pre}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
```

- `--rate` accepts only rates that divide 27 MHz exactly (`10M` is refused, since 27 MHz ÷ 2.7)
- `--trigger pattern:10000000` means "only ch7 is 1, the others 0". The leftmost character is ch7, the same order as the bus display of the AD3 Logic
- The VCD time is in ps (picoseconds). One sample at 1 MS/s is 1 000 000 ps, one sample at 27 MS/s is 37 037.037 ps, and the rounding error is 0.5 ps or less
- A VCD cannot hold negative times, so the first sample is 0, and a `trig` line that is 1 at the trigger sample is added
- If the trigger does not come within `--timeout` seconds (default 10 seconds), la.py sends `F` to stop

### Test of the PC side — test_la.py

The test turns `la_dump1.txt`, `la_dump2.txt` and `la_dump4.txt` written by `tb_la` (the 4097 bytes the FPGA returned) into VCDs with `la.py`, reads them back and checks the times.
The serial line is not in the path, but the flow from the FPGA Verilog to the VCD is checked in one run.

```python
#!/usr/bin/env python3
"""Test of la.py. Tests that run on the PC side alone, and tests that turn la_dump<N>.txt written by tb_la into a VCD and read it back.

    python3 test_la.py           # without la_dump*.txt the last 3 are skipped
"""
import importlib.util
import io
import os
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))


def load_la():
    for name in ("la.py", "06-la.py"):          # the name in the exercise, and the name in sim/
        path = os.path.join(HERE, name)
        if os.path.exists(path):
            spec = importlib.util.spec_from_file_location("la", path)
            mod = importlib.util.module_from_spec(spec)
            sys.modules["la"] = mod                # dataclass looks up its own module, so register first
            spec.loader.exec_module(mod)
            return mod
    raise FileNotFoundError("la.py")


la = load_la()


def read_vcd(text):
    """Turn a VCD into {name: [(time ps, value), ...]} (reads only the form this test writes)."""
    names, changes, t = {}, {}, 0
    for line in text.splitlines():
        if line.startswith("$var"):
            f = line.split()
            names[f[3]] = f[4]
            changes[f[4]] = []
        elif line.startswith("#"):
            t = int(line[1:])
        elif line and line[0] in "01" and line[1:] in names:
            changes[names[line[1:]]].append((t, int(line[0])))
    return changes


def load_dump(n):
    path = os.path.join(HERE, f"la_dump{n}.txt")
    if not os.path.exists(path):
        return None
    with open(path, encoding="ascii") as f:
        return bytes(int(x, 16) for x in f.read().split())


class TestParse(unittest.TestCase):
    def test_rate(self):
        self.assertEqual(la.parse_rate("27M"), 1)
        self.assertEqual(la.parse_rate("1M"), 27)
        self.assertEqual(la.parse_rate("100k"), 270)
        with self.assertRaises(ValueError):
            la.parse_rate("10M")               # 27 MHz ÷ 2.7 does not divide exactly

    def test_trigger(self):
        self.assertEqual(la.parse_trigger("rise:3"), la.Trigger(0, 0, 3))
        self.assertEqual(la.parse_trigger("pattern:1xxxxxx0"), la.Trigger(0x81, 0x80, None))
        self.assertEqual(la.parse_trigger("rise:0+pattern:xxxx1xxx"), la.Trigger(0x08, 0x08, 0))
        for bad in ("rise:8", "pattern:10", "fall:1"):
            with self.assertRaises(ValueError):
                la.parse_trigger(bad)

    def test_command(self):
        cmd = la.build_command(270, la.Trigger(0x81, 0x80, 3), 1024)
        self.assertEqual(cmd, bytes([0x41, 0x01, 0x0E, 0x81, 0x80, 0x83, 0x04, 0x00]))


class TestVcd(unittest.TestCase):
    def test_changes_only(self):
        out = io.StringIO()
        la.write_vcd(out, [0x00, 0x01, 0x01, 0x03], div=27, pre=1)
        ch = read_vcd(out.getvalue())
        self.assertEqual(ch["ch0"], [(0, 0), (1_000_000, 1)])          # every 1 µs
        self.assertEqual(ch["ch1"], [(0, 0), (3_000_000, 1)])
        self.assertEqual(ch["trig"], [(0, 0), (1_000_000, 1), (2_000_000, 0)])


@unittest.skipIf(load_dump(1) is None, "no la_dump*.txt (run tb_la first)")
class TestFromSimulation(unittest.TestCase):
    def vcd(self, n, div, pre):
        out = io.StringIO()
        la.write_vcd(out, la.parse_dump(load_dump(n)), div, pre)
        return read_vcd(out.getvalue())

    def test_counter_1msps(self):
        # 1. The counter (+1 every 1 µs) at 1 MS/s. ch0 changes every sample, ch7 every 128 samples
        ch = self.vcd(1, div=27, pre=1024)
        self.assertEqual(len(ch["ch0"]), 4096)
        self.assertEqual(ch["ch7"][:3], [(0, 1), (128_000_000, 0), (256_000_000, 1)])
        self.assertEqual(ch["trig"][1], (1_024_000_000, 1))

    def test_edge_27msps(self):
        # 2. ch3 rises at sample 100 (3.704 µs), then every 300 samples (11.111 µs)
        ch = self.vcd(2, div=1, pre=100)
        rises = [t for t, v in ch["ch3"][1:] if v == 1]
        self.assertEqual(rises[0], round(100 * 1e12 / 27e6))
        self.assertEqual(rises[1] - rises[0], round(400 * 1e12 / 27e6) - round(100 * 1e12 / 27e6))
        self.assertEqual(len(rises), 14)

    def test_square_100ksps(self):
        # 4. 10 kHz square wave at 100 kS/s. A transition every 50 µs
        ch = self.vcd(4, div=270, pre=0)
        times = [t for t, _ in ch["ch0"]]
        gaps = {b - a for a, b in zip(times[1:], times[2:])}
        self.assertEqual(gaps, {50_000_000})


if __name__ == "__main__":
    unittest.main(verbosity=2)
```

```bash
# bash on WSL2
./obj_dir/Vtb_la          # writes la_dump*.txt
python3 test_la.py
```

```text
test_counter_1msps (__main__.TestFromSimulation.test_counter_1msps) ... ok
test_edge_27msps (__main__.TestFromSimulation.test_edge_27msps) ... ok
test_square_100ksps (__main__.TestFromSimulation.test_square_100ksps) ... ok
test_command (__main__.TestParse.test_command) ... ok
test_rate (__main__.TestParse.test_rate) ... ok
test_trigger (__main__.TestParse.test_trigger) ... ok
test_changes_only (__main__.TestVcd.test_changes_only) ... ok

----------------------------------------------------------------------
Ran 7 tests in 0.011s

OK
```

All 7 are ok. Run where there is no `la_dump*.txt`, the last 3 are skipped and 4 are ok.

## Instrument settings

| Instrument | Settings |
| --- | --- |
| Patterns | set DIO0–DIO7 to Clock, with frequencies halving: DIO0 500 kHz, DIO1 250 kHz, … (DIO7 3.906 25 kHz). With the phases of the 8 lines aligned, this is an 8-bit counter that advances by one every 1 µs. Voltage 3.3 V (0-4) |
| Logic | read DIO0–DIO8. Sampling 10 MS/s, time base 2 µs/div. Trigger on the rising edge of DIO7 (= where the counter becomes 0x80). Make DIO0–DIO7 a bus (DIO7 is the MSB) shown in hex |
| Homemade analyzer | `python3 la.py --port /dev/ttyUSB1 --rate 1M --trigger pattern:10000000 --pre 1024 -o counter.vcd` (the port name differs between PCs; not verified) |
| `txd` copy | DIO8 of Logic. Time base 30 µs/div, decoded with the UART of Protocol (115 200 bps) |

The 10 MS/s of the AD3 Logic is 10 times the fastest change to be seen (1 µs of DIO0). The 1 MS/s of the homemade analyzer gives exactly one sample per transition of DIO0.
As a rough guide, **make the homemade analyzer's rate at least 4 times the fastest change to be seen** (the instrument-screen conventions). Reading each counter value once at 1 MS/s works only when the phases of Patterns and the FPGA clock happen to line up; on hardware some values can be missed.
To check, set the homemade analyzer to 27 MS/s too (`--rate 27M`) and see each value last 27 samples.

## Expected Logic screen

### The Patterns counter on the AD3 Logic

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/logic/06-logic-analyzer-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 1 MHz count from AD3 Patterns, 0x80 at D7 rise
device: ad3
time: 2us/div
start: -10us
sample: 10MHz
signals:
  D0: dio0 pattern 01010101010101010101 bit 1us from -10us
  D1: dio1 pattern 11001100110011001100 bit 1us from -10us
  D2: dio2 pattern 11000011110000111100 bit 1us from -10us
  D3: dio3 pattern 00111111110000000011 bit 1us from -10us
  D4: dio4 pattern 11111111110000000000 bit 1us from -10us
  D5: dio5 pattern 11111111110000000000 bit 1us from -10us
  D6: dio6 pattern 11111111110000000000 bit 1us from -10us
  D7: dio7 pattern 00000000001111111111 bit 1us from -10us
buses:
  Count: D7..D0 hex
cursors: [-0.5us, 0.5us]
trigger: D7 rising at 0s
```

</details>

At cursor X1 (−0.5 µs) the bus reads 0x7F, at X2 (0.5 µs) 0x80. At the trigger (rising edge of D7) the counter becomes 0x80.
Reading the same pattern with the homemade analyzer with a `pattern:10000000` trigger and a pre-trigger of 1024, the VCD shows 0x80 at 1024 µs (sample 1024), increasing by 1 before and after it as well (the same as test 1).
Showing `ch7`–`ch0` together in hex in GTKWave should give the same sequence as Fig. 4.

### Bytes the homemade analyzer sends to the PC

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/logic/06-logic-analyzer-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 5 First 3 bytes to the PC (D, 0x80, 0x81) on DIO8
device: ad3
time: 30us/div
sample: 10MHz
signals:
  TXD: dio8 pattern 110001000101000000001101000000111111 bit 8.667us
decode:
  Serial: uart TXD baud 115385 8N1 hex
cursors: [21.667us, 30.333us]
trigger: TXD falling at 17.333us
```

</details>

- After the leading `D` (0x44) come sample 0 (lower 8 bits of 0x80 − 1024 = 0x80) and sample 1 (0x81)
- One bit is 8.667 µs (234 clocks of 27 MHz, 115 385 bps). The cursors are at the middle of the start bit and of bit 0. ΔX (Δ is delta) is the length of one bit
- There is almost no gap between characters (2 clocks to read the RAM and 1 clock for `start`, 0.11 µs in total). 4097 bytes take 4097 × 10 × 8.667 µs = 0.355 s

## Values to check

Simulated and calculated values. Not measured on hardware.

| Item | Value | Where it comes from |
| --- | --- | --- |
| Depth | 4096 samples (2 block RAMs) | synthesis (DP × 2), place-and-route (BSRAM 2 / 46 on the 20K, 2 / 26 on the 9K) |
| Fastest sampling | 27 MS/s (every 37.04 ns) | test 2 |
| Counter at 1 MS/s, trigger 0x80, `pre` 1024 | sample 1024 is 0x80, and the 4096 samples increase by 1 | test 1, Fig. 4 |
| Trigger on the rising edge of ch3 (27 MS/s, `pre` 100) | 0 → 1 at sample 100, 14 times every 300 samples | test 2 |
| Stop with `F` | all 4096 samples are 0x55 | test 3 |
| 10 kHz at 100 kS/s | a transition every 5 samples, 819 times | test 4 |
| Time to send to the PC | 0.355 s (4097 bytes, 115 385 bps) | calculation, Fig. 5 |
| Transmit and receive error | +0.16 %, −2.34 % (inside the range of 7-6, −4.35 to +5.55 %) | calculation |
| VCD times | every 1 µs at 1 MS/s, trigger at 1 024 000 000 ps | `test_la.py` |
| Place-and-route speed | 74.8–78.0 MHz, margin over 27 MHz | nextpnr |

Values to check on hardware: whether the VCDs of the homemade analyzer and the AD3 Logic give the same sequence, whether 115 200 bps goes through the USB serial port, and whether the transitions fall within ±1 sample at 27 MS/s.

## Verification by simulation (including items out of scope)

The Verilog and Python of the text were extracted and run with Verilator 5.042, Icarus Verilog 12.0, Python 3.12, Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-179.
The files are `sim/06-la-capture.v` (`capture.v`), `sim/06-la.v` (`la.v`), `sim/06-la-top.v` (`top.v`), `sim/06-la-tb.v` (`tb_la.v`), `sim/06-la.cst` (`la.cst`),
`sim/06-la.py` (`la.py`) and `sim/06-la-test.py` (`test_la.py`). Copies of `uart_tx.v` of 7-1 and `uart_rx.v` of 7-2 are in `sim/06-la-uart-tx.v` and `sim/06-la-uart-rx.v` (same content as the originals).
`test_la.py` reads `06-la.py` when there is no `la.py` beside it, so it also runs with the `sim/` names.

<details><summary>Results table</summary>

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `capture.v`, `la` as top, `top` as top) | 0 warnings | 0 / 0 / 0 | Agrees |
| Test (`tb_la`, Verilator) | ok on all 12 lines, PASS | ok on all 12 lines, PASS (7.5 seconds) | Agrees |
| Test (`tb_la`, Icarus Verilog) | ok on all 12 lines, PASS | ok on all 12 lines, PASS (1 minute 28 seconds) | Agrees |
| Samples lost when stopped with `F` (`sim/06-la-force-tb.v`, Icarus Verilog) | none | None with `div` 1, 4 and 27. The `capture` before the fix lost 1 sample every time with `div` 1, and in 1 case out of 4 with `div` 4. Test 3 above keeps the input at 0x55, so the loss could not be seen | Agrees |
| `test_la.py` | all 7 ok | all 7 ok (without `la_dump*.txt`, 4 ok and 3 skipped) | Agrees |
| 9K synthesis | (not in the text) | LUT 382 (102 + 67 + 61 + 152), MUX2_LUT 162, FF 270 (DFF 70 + DFFE 4 + DFFR 9 + DFFRE 176 + DFFS 2 + DFFSE 9), ALU 135, DPB 2, IBUF 10, OBUF 4 | Supplement |
| 9K place-and-route (`--freq 27`) | 74.8–78.0 MHz | `Max frequency` 74.81–78.02 MHz (4 runs: `--seed` 1, 2, 3 and none; 77.98 MHz with none), all PASS at 27.00 MHz. LUT4 544, ALU 162, DFF 270, BSRAM 2 / 26, IOB 14 | Agrees |
| 9K `gowin_pack` | the bitstream is made (programming not done) | the `.fs` was made | Agrees |
| 20K synthesis, place-and-route, `.fs` (`top.v` unchanged, `sim/06-la-20k.cst`, Yosys 0.70+16) | goes through | LUT4 544, DFF 270, BSRAM 2 / 46, IOB 14, max frequency 166.69 MHz (PASS at 27 MHz, one run without `--seed`; run again on 2026-12-16 after fixing `capture`). nextpnr gave 1 warning that it could not route the `ch[2]` (pin 77) line on the dedicated path, and routed it with ordinary routing | Agrees |
| Readings of Fig. 4 and Fig. 5 | X1 0x7F, X2 0x80, decoded 0x44, 0x80, 0x81 | same as the readings of `logic-fence check` | Agrees |

</details>

The GW1NR-9 has 8640 LUTs and 6480 flip-flops, so the usage is about 6 % of the LUTs and 4 % of the flip-flops. On the 20K (GW2AR-18) it is LUT4 544 / 20 736 and DFF 270 / 15 552, both under 3 %.
Not verified: the USB serial port on hardware (whether the BL616 of the 20K and the BL702 of the 9K pass 115 200 bps), the current of the input pull-downs, comparison with the AD3 Logic, and programming and operation on the 20K.

## Sources

Original work.

- Clock of the Tang Nano 20K (pin 4), USB serial port (pin 69 is FPGA → PC, pin 70 is PC → FPGA), LEDs (pins 15 and 16): the constraint files of Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) (8-25)
- Clock of the Tang Nano 9K (pin 52), USB serial port (pin 17 is FPGA → PC, pin 18 is PC → FPGA), LEDs (pins 10 and 11): `uart/src/top.cst` and `led/src/9K_LED_project.cst` of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
- VCD format: IEEE 1364-2005, Clause 18 (Value change dump (VCD) files)
- Number of LUTs and flip-flops of the GW1NR-9: Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
