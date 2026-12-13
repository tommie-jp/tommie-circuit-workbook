---
book: fpga
chapter: 8
id: 8-20
title: Connecting to 5 V circuits — level shifting
tier: 200
source: 自作
board: BB
device: FPGA
ja: 8eca126ad4a13259abe35436ff1d4307946b03d5
---

# 8-20 Connecting to 5 V circuits — level shifting

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog was run in Verilator and Icarus Verilog, and synthesis, place-and-route and bitstream generation were run on a PC.
> The transistor and divider voltages and times are values calculated in LTspice, and the transistor is a **provisional rough-guide model**. Programming and the measurement with the AD3 have not been run.

FPGA pins are 3.3 V, and 5 V destroys them (0-3). Yet many things you have run on 5 V, such as circuits with 74HC at 5 V and 5 V sensors.
This exercise builds both directions, **raising a 3.3 V output to 5 V** and **lowering a 5 V signal to 3.3 V to receive it**,
with one transistor and four resistors, and looks at the voltage levels with the Scope of the AD3.
This book usually uses Logic (`logic` figures), but here the **voltage itself** is the subject, not the sequence of 0 and 1, so it uses an oscilloscope figure (`scope`).

## What voltage reads as H

| Reader | Voltage read as H (minimum) | Voltage read as L (maximum) | Allowed input voltage | Source |
| --- | --- | --- | --- | --- |
| FPGA (LVCMOS33) | 2.0 V | 0.8 V | up to 3.6 V | Table 3-12 of Gowin's DS117 |
| 74HC (V<sub>CC</sub> = 4.5 V) | 3.15 V | 1.35 V | up to V<sub>CC</sub> | TI's SN74HC04 document |
| 74HC (V<sub>CC</sub> = 6 V) | 4.2 V | 1.8 V | up to V<sub>CC</sub> | same |

- **3.3 V put straight into a 5 V 74HC is not guaranteed to read as H.** The lower limit of H at 5 V lies between the 4.5 V and 6 V values, roughly 3.5 V. 3.3 V is lower than that
- **5 V put straight into the FPGA exceeds 3.6 V and destroys it.** Lower it before putting it in

## How to build the two directions

| Direction | Parts | How it works |
| --- | --- | --- |
| 3.3 V → 5 V | one 2SC1815, R<sub>B</sub> 10 kΩ, R<sub>C</sub> 1 kΩ | when the FPGA outputs 1, the transistor turns on and the collector goes near 0 V. When it outputs 0, the transistor turns off and R<sub>C</sub> pulls the collector up to 5 V. **The sense is inverted**, so invert first inside the FPGA |
| 5 V → 3.3 V | R<sub>1</sub> 10 kΩ, R<sub>2</sub> 15 kΩ | divides to 5 V × 15 ÷ (10 + 15) = 3.0 V. Higher than the FPGA's lower limit of H, 2.0 V, and lower than its upper limit, 3.6 V |

- R<sub>B</sub> sets the base current. (3.3 − 0.7) V ÷ 10 kΩ ≈ 0.26 mA, 1/19 of the collector's approximately 5 mA. This is a rough-guide amount that surely saturates the transistor
- R<sub>C</sub> is 1 kΩ so that the 5 V side does not drop too far with the 25 kΩ of the divider connected. 5 V × 25 ÷ (1 + 25) = 4.81 V (calculated value). With R<sub>C</sub> at 10 kΩ it drops to 3.57 V, and the divided side is 2.14 V, just barely above the 2.0 V lower limit of H (calculated value)
- The 5 V is taken from the **`5V` pin (pin 31)** of the Tang Nano 9K. That pin carries the USB 5 V as it is. It is not an FPGA pin. **Do not connect this pin to an FPGA IO**

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/20-level-shift.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 2SC1815 lifts 3.3 V to 5 V, a divider brings 5 V back
parts:
  U1: tang-nano-9k 16,7.5
  RB: resistor 13,10 11,10 10k
  Q1: npn 9.5,10 mirror 2SC1815
  RC: resistor 9,4.5 9,6.25 1k
  R1: resistor 6,7 6,9 10k
  R2: resistor 6,9.5 6,11.5 15k
  AD:
    type: device
    at: 1,7.25
    label: AD3
    pins: [1+, 2+, 1-, 2-]
    turn: mirror
  G1: ground 9,11.5
  G2: ground 6,11.5
  G3: ground 3,11.5
  G4: ground 18.5,10.8
wires:
  - U1.IO57 -- 13,10
  - 11,10 -- Q1.B
  - Q1.E |- 9,11.5
  - Q1.C |- 9,7
  - 9,7 -- 9,6.25
  - 9,4.5 -- 9,3.75 -- 19.5,3.75
  - 19.5,3.75 |- U1.5V
  - AD.1+ -- 6,7
  - 6,7 -- 9,7
  - AD.2+ -- 4,7.25 -- 4,9 -- 6,9
  - 6,9 -- 6,9.5
  - 6,9.5 -- 7,9.5 -- 7,9.25 -- 14,9.25 -- 14,9.75 -- U1.IO56
  - AD.1- -| 3,11.5
  - AD.2- -| 3,11.5
  - U1.GND |- 18.5,10.25 -- 18.5,10.8
```

</details>

- In this exercise there is no "other circuit" on the 5 V side. 1+ of the AD3 watches the 5 V side. To connect a 74HC or similar, feed it from the collector of Q<sub>1</sub> (where 1+ of the AD3 is)
- IO56 receives the divided signal of around 3.0 V, and inside the FPGA it goes through 2 FF stages (9-2). The received value is sent out again on IO38 (`echo`), but this figure does not connect IO38 (to watch it with Logic, use DIO0)

## Verilog

`sim/20-level-shift.v`. It makes a 10 kHz square wave `sq`, inverts it and sends it to IO57.

```verilog
// To and from a 5 V circuit. Lifts a 10 kHz square wave to 5 V with a 2SC1815, brings the 5 V signal back through a divider, takes it in 2 stages and sends it out again on a 3.3 V pin
module top_level (
    input  clk,        // pin 52. The board's 27 MHz
    input  rst_n,      // pin 4. Board push button (0 when pressed)
    output drv_n,      // IO57 (pin 22). To the base of the 2SC1815. The transistor inverts, so invert here first
    input  in5,        // IO56 (pin 21). The 5 V signal divided by 10 kΩ and 15 kΩ (H is about 2.9 V)
    output echo        // IO38 (pin 1). Sends the received value out again at 3.3 V (DIO0 to watch it with Logic)
);
    localparam [11:0] HALF = 12'd1350;   // invert every 1350 clocks → 27 MHz ÷ 2700 = 10 kHz

    reg [11:0] cnt;
    reg        sq;
    always @(posedge clk)
        if (!rst_n) begin
            cnt <= 12'd0;
            sq  <= 1'b0;
        end else if (cnt == HALF - 12'd1) begin
            cnt <= 12'd0;
            sq  <= ~sq;
        end else begin
            cnt <= cnt + 12'd1;
        end

    assign drv_n = ~sq;      // when sq = 1 the 2SC1815 turns off and the 5 V side goes H

    // a signal from outside is taken in 2 stages (9-2)
    reg s1, s2;
    always @(posedge clk) begin
        s1 <= in5;
        s2 <= s1;
    end
    assign echo = s2;
endmodule
```

The constraints file `sim/20-level-shift.cst` puts `drv_n` on pin 57, `in5` on pin 56 and `echo` on pin 38. All are 3.3 V LVCMOS33, with no 5 V setting.

## Run it (simulation)

The testbench `sim/20-level-shift-tb.v` stands in for the outside circuit with a model that "inverts and delays by 56 clocks"
(56 clocks = 2.07 µs, the delay in the LTspice run below from the transistor turning off to the 5 V side rising).

```text
echo: H 2700 clocks, L 2700 clocks (5400 clocks = 2 periods)
from the rise of sq to the rise of echo: 58 clocks
```

- `echo` came back with H and L at 2,700 clocks each, still 10 kHz at 50 %. The two inversions (inside the FPGA and in the 2SC1815) cancel, and `echo` has the same sense as `sq`
- The delay is 58 clocks = 56 outside + 2 for the two FF stages (the same in Verilator and Icarus Verilog)

## Verification with LTspice

`sim/20-level-shift.cir` was run in LTspice (.tran 200 µs). The FPGA output is taken as 3.3 V through 25 Ω, and 30 pF each was placed on the 5 V side and the divider side for the AD3 probe, the breadboard and the pins together (assumption).
The 2SC1815 is not modeled from Toshiba's data but is a **generic NPN model** with an hFE of 200 and a rough-guide storage time (`TR` = 400 ns).

<details><summary>Results table</summary>

| Quantity | LTspice value | Value calculated by hand |
| --- | --- | --- |
| H and L of the 5 V side | 4.81 V, 0.054 V | 5 × 25 ÷ 26 = 4.81 V |
| H and L of the divider side (FPGA input) | 2.88 V, 0.032 V | 4.81 × 15 ÷ 25 = 2.88 V |
| Base current, collector current | 0.259 mA, 4.95 mA | 0.26 mA, (5 − 0.05) ÷ 1 kΩ = 4.95 mA |
| Rise of the 5 V side (10–90 %) | 168 ns | — |
| Rise of the divider side (10–90 %) | 454 ns | 2.2 × (10 kΩ ∥ 15 kΩ = 6 kΩ) × 30 pF = 396 ns (the 1 kΩ above the divider also counts) |
| From the FPGA going 1 → 0 until the 5 V side passes 2.5 V | 2.07 µs | — (the storage time of the transistor. Depends on the model) |
| From the FPGA going 0 → 1 until the 5 V side falls below 2.5 V | 62 ns | — |

</details>

- **The voltage levels** (4.81 V, 2.88 V) are set by the resistor ratios and do not depend on the model
- **The 2.07 µs delay is a value of the provisional model and will differ on real parts.** A saturated transistor stays on after the base current is cut until the stored charge drains. At 10 kHz (half period 50 µs) it does not matter,
  but above 100 kHz it starts to count. For fast signals, use a dedicated level-shifter IC (not in this book's parts table)

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 9K (GW1NR-9) | 1 | The FPGA board. Power and programming from USB-C. 5 V is taken from the `5V` pin |
| Q1 | 2SC1815 (NPN) | 1 | 3.3 V → 5 V. Toshiba's part is discontinued, so use a compatible one |
| RB | 10 kΩ | 1 | Base current |
| RC | 1 kΩ | 1 | Pull-up to 5 V |
| R1, R2 | 10 kΩ, 15 kΩ | 1 each | Divider from 5 V to 3.0 V |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | 13 | 10 for the circuit and 3 for the batteries |
| — | USB-C cable (one that carries data) | 1 | The PC and the board |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC (8-3). Not used for measuring |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries |
| AD | Analog Discovery 3 | 1 | 1+ of Scope on the 5 V side, 2+ on the divider side |

The FPGA pins are 3.3 V, and the 5 V side is the `5V` pin of the Tang Nano 9K (the USB 5 V). 5 V is the subject of this exercise and is not put into an FPGA pin. On batteries the `5V` pin is about 4.2 V (see the notes on Fig. 2).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/20-level-shift-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 2SC1815 below, 1 kΩ, divider above, 5 V from 5V pin
board: full
parts:
  U1: tang-nano-9k @ b2
  RB: resistor i28 i32 10k cap=above
  Q1: transistor h34 h33 h32 2SC1815
  RC: resistor d33 d29 1k
  R1: resistor c33 c35 10k
  R2: resistor d35 d39 15k
  AD:
    type: device
    at: top
    label: AD3 Scope
    pins: [1-, 1+, 2+, 2-]
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky c41 c45 1N5819 cap=below:1,0
wires:
  - BAT.+ -- a41 red
  - BAT.- -- -t43 black
  - a45 -- +t45 red
  - a24 -- -t24 black
  - a19 -- +t19 red
  - j23 -- j28 yellow
  - f33 -- e33 orange
  - f34 -- e34 black
  - a34 -- -t34 black
  - a29 -- +t29 red
  - a39 -- -t39 black
  - f35 -- e35 blue
  - j22 -- j35 blue [v12]
  - AD.1+ -- b33 orange
  - AD.1- -- -t32 black
  - AD.2+ -- b35 blue
  - AD.2- -- -t37 black
notes:
  - text: Power via USB-C or D1. + rail is 5V pin 31, not to FPGA pins
```

</details>

- The Tang Nano 9K is moved to the left (`@ b2`), and the circuit is built in the free columns on the right. Row j carries IO57 (pin 22, column 23) to column 28, and R<sub>B</sub> goes to the base (column 32)
- The 2SC1815 is in the lower half (h32–h34, B, C, E from the left). Short wires across the gap bring the collector and emitter up to the upper half, where R<sub>C</sub>, R<sub>1</sub>, R<sub>2</sub> and the power rails are grouped
- The `5V` pin (column 19 of the upper row) goes to the upper + rail, and GND (column 24) to the upper − rail. **The + rail is 5 V** and is not connected to any FPGA pin
- The divided 3.0 V returns from column 35 to IO56 (pin 21, column 22) by the blue wire running below row j
- The AD3 is placed above, with 1+ in column 33 (the collector) and 2+ in column 35 (the divider)
- The batteries go in the free columns 41–45 on the right. The idea of the wiring is the same as in 8-3 (D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time. Whether it runs on power fed into `5V` is not verified).
  The cathode of D<sub>1</sub> (column 45) goes to the upper + rail. **The + rail in this figure is already the line of the `5V` pin, so the battery power reaches the `5V` pin directly**
- **On batteries, the + rail is about 4.2 V, not 5 V** (4.5 V minus 0.3 V for D<sub>1</sub>, calculated value).
  H of the 5 V side is 4.2 × 25 ÷ 26 = 4.04 V, and the divided side is 4.04 × 0.6 = 2.42 V (calculated value), still above the FPGA's lower limit of H, 2.0 V.
  The 4.81 V and 2.88 V in the "Values to check" are for the USB 5 V, so **power it from USB-C when measuring**

### Building it with the Tang Nano 20K

The 20K is inserted from column 10 (Fig. 3 of 8-3), and the circuit is shifted 4 columns right of the 9K figure, to columns 32–43. The batteries and D<sub>1</sub> are in columns 1–5 on the left.
The 20K's `5V` (pin 40) is in column 10, and connects to the upper + rail, the same as the battery +.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/20-level-shift-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 With the 20K, pin 3 to the 2SC1815, divider to pin 2
board: full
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
  RB: resistor i32 i36 10k cap=above
  Q1: transistor h38 h37 h36 2SC1815
  RC: resistor d37 d33 1k
  R1: resistor c37 c39 10k
  R2: resistor d39 d43 15k
  AD:
    type: device
    at: top
    label: AD3 Scope
    pins: [1-, 1+, 2+, 2-]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - j12 -- j32 yellow
  - f37 -- e37 orange
  - f38 -- e38 black
  - a38 -- -t38 black
  - a33 -- +t33 red
  - a43 -- -t43 black
  - f39 -- e39 blue
  - j11 -- j39 blue [v12]
  - AD.1+ -- b37 orange
  - AD.1- -- -t36 black
  - AD.2+ -- b39 blue
  - AD.2- -- -t41 black
```

</details>

| Signal | 9K | 20K |
| --- | --- | --- |
| Clock `clk` (27 MHz) | pin 52 | pin 4 |
| Button (S1) | pin 4 (`rst_n`, 0 when pressed) | pin 88 (`btn`, 1 when pressed. Inverted by the wrapper and passed to `rst_n`) |
| `echo` | IO38 (header pin 1) | IO73 (header pin 1) |
| `drv_n` (to the base of the 2SC1815) | IO57 (header pin 22) | IO75 (header pin 3) |
| `in5` (the divided 5 V signal) | IO56 (header pin 21) | IO74 (header pin 2) |
| `5V`, `GND` | pin 31, pin 26 | pin 40, pin 39 |

The lines that change in the 20K constraints file `sim/20-level-shift-20k.cst`. `top_level` is unchanged, and is wrapped in `sim/20-level-shift-20k.v` (`top20k`), which inverts the button.

```text
IO_LOC "clk" 4;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "drv_n" 75;
IO_LOC "in5" 74;
IO_LOC "echo" 73;
```

- A yellow wire runs from IO75 (pin 3, column 12) to R<sub>B</sub> at column 32, and the divided 3.0 V returns from column 39 to IO74 (pin 2, column 11) by a blue wire. As on the 9K, the divider side has the lower number, and the blue wire goes round outside the yellow one
- All header pins of the 20K are 3.3 V (8-25). As on the 9K, 5 V must not go into them
- Synthesis, place-and-route and bitstream generation passed on the 20K side of the 4 steps of 8-25 (programming not run). LUT4 21, ALU 14, DFF 15, IOB 5, estimated maximum frequency 430.66 MHz

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Scope | the collector (5 V side) on 1+, the divider side on 2+. 1− and 2− to GND |
| Vertical | both 1 V/div, 0 V 3 divisions below the center |
| Time base | 20 µs/div. 2 periods of 10 kHz |
| Trigger | rising edge of 1+, 2.5 V |
| Measurements | Maximum, Minimum, Frequency |

## Expected Scope screen

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/scope/20-level-shift.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 The 5 V side (CH1) and the divided FPGA input (CH2)
time: 20us/div
trigger: ch1 rising 2.5V at -4div
ch1: {wave: square 10kHz 2.38V offset 2.43V, range: 1V/div, position: -3div}
ch2: {wave: ch1 | gain 0.6, range: 1V/div, position: -3div}
measure: [vmax, vmin, freq]
```

</details>

- The figure draws the H and L values from LTspice (4.81 V, 0.05 V and 2.88 V, 0.03 V) as square waves. At 20 µs/div the rises of a few hundred ns and the 2 µs delay are about the width of the line, so their shape is not visible
- H of CH2, 2.88 V, is 0.88 V above the FPGA's lower limit of H (2.0 V) and 0.72 V below its upper limit (3.6 V). **Read from these two differences whether there is margin on both sides**
- To see the delay, set the time base to 1 µs/div and put IO57 (the FPGA output) next to 1+. When measured, write it in the "Values to check"

## Values to check

Calculated values and simulation values. Not measured on hardware.

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| H and L of the 5 V side | 4.81 V, 0.05 V (rough guide). Measured value is "measure and write" | LTspice, calculation |
| H and L of the FPGA input | 2.88 V, 0.03 V (rough guide). Measured value is "measure and write" | same |
| Frequency | 10.00 kHz | 27 MHz ÷ 2700 (calculated). H and L 2,700 clocks each in simulation |
| Delay until the 5 V side rises | 2.07 µs (rough guide from the provisional model). Measured value is "measure and write" | LTspice |
| Does `echo` come back with the same sense as `sq`? | yes (delay 58 clocks, with the outside delay set to 56 clocks) | Verilator, Icarus Verilog |
| Amount used | LUT4 22, ALU 14, DFF 15, IOB 5, 226.65 MHz (estimate) | nextpnr |

## Verification by simulation

`sim/20-level-shift.v` `sim/20-level-shift-tb.v` `sim/20-level-shift.cst` `sim/20-level-shift.cir` were run again with Verilator 5.042, Icarus Verilog 12.0, LTspice, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63
and gowin_pack (Apicula 0.35.dev3. The last three all from OSS CAD Suite 2026-10-14).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`) | 0 warnings | 0 | Agrees |
| Test (Verilator, Icarus Verilog) | H and L 2700 each, delay 58 clocks | same in both | Agrees |
| Place-and-route (`json` of 0.70+16) | LUT4 22, ALU 14, DFF 15, IOB 5, 226.65 MHz | same | Agrees |
| Bitstream | `gowin_pack` passes | passed (2,069,320 bytes) | Agrees |
| LTspice voltages and currents | 4.81, 0.054, 2.88, 0.032 V, 0.259, 4.95 mA | same | Agrees |
| LTspice times | 168 ns, 454 ns, 2.07 µs, 62 ns | same | Agrees |
| Readings of Fig. 4 | 4.81 V, 50.0 mV, 2.89 V, 30.0 mV, 10.00 kHz | same in the `check` of the scope fence | Agrees |
| 20K (`top20k`, `sim/20-level-shift-20k.v`, `sim/20-level-shift-20k.cst`) | LUT4 21, ALU 14, DFF 15, IOB 5, 430.66 MHz | same. Lint 0, 4,618,782 bytes with `gowin_pack -d GW2A-18C` | Agrees |

CH2 of Fig. 4 is CH1 multiplied by 0.6, and 2.886 V is shown rounded to 2.89 V. It is the same quantity as the LTspice value of 2.885 V.
The transistor delay depends on the model (no official SPICE model of the 2SC1815 was used).

## Sources

Original work.

- FPGA input voltages: Table 3-12 of Gowin's [GW1NR series of FPGA Products Data Sheet (DS117)](https://cdn.gowinsemi.com.cn/DS117E.pdf) (the same as 8-17)
- 74HC input voltages: TI's [SN74HC04 document](https://www.ti.com/lit/ds/symlink/sn74hc04.pdf) (Recommended Operating Conditions)
- Pin order of the 2SC1815 (E, C, B): this book's parts table (`datasheets.md`)

See also: [Logic level (Wikipedia)](https://en.wikipedia.org/wiki/Logic_level)
