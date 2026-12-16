---
book: fpga
chapter: 10
id: 10-9
title: A 1-bit ΔΣ DAC — smooth it with an RC and view the spectrum on the AD3
tier: 200
source: 自作
board: BB
device: FPGA
ja: ab844a4d3cbdefbced95b7f344592914a147251d
---

# 10-9 A 1-bit ΔΣ DAC — smooth it with an RC and view the spectrum on the AD3

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog ran for 0.2 s in Verilator, and Python passed the resulting 600 000 bits through an RC and took an FFT.
> Synthesis, place-and-route and bitstream generation went through on a local PC (for the Tang Nano 20K and the 9K). Programming the board, the RC output and the AD3 measurement have not been done.
> The "Values to check" are values from simulation and calculation, not measured values.

An FPGA pin can output only 0 or 3.3 V. Still, if you vary the **fraction of ones** finely and smooth it with a resistor and a capacitor (RC), you get the voltages in between.
One way to set that fraction is **ΔΣ (delta-sigma) modulation**: one pin, one resistor and one capacitor make a DAC.

In this exercise, the 1 kHz sine (8 bits) made by the DDS of 10-8 becomes a 1-bit stream through a first-order ΔΣ, goes out of IO71 of the Tang Nano 20K,
and is smoothed by an RC of 10 kΩ and 10 nF. Logic on the AD3 shows the bit pattern, and Spectrum (FFT) of Scope shows the spectrum of the smoothed voltage.
10-10 compares what happens when the same RC smooths a PWM signal.
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" after the wiring diagram (8-2).

## Overview

- **First-order ΔΣ**: at each step, add the 8-bit input x (0–255) to the integrator `acc` (8 bits). **When the sum exceeds 256, output 1 and keep only the excess**. Otherwise output 0.
  With x = 192, three out of four steps give 1; with x = 128, ones and zeros alternate. The fraction of ones approaches x ÷ 256
- The fraction of ones is the average voltage: V = 3.3 V × x ÷ 256. The remainder that could not be output stays in `acc` and carries over to the next step, so the long-run average matches x.
  This has the same form as the phase accumulator of 10-8: **the overflow (carry) is the output**
- **Step**: one bit every **3 MHz**, 27 MHz divided by 9 (a clock enable, 2-5). This follows the rule that signals sent onto a breadboard stay at 3 MHz or below (8-13).
  The bit changes every 333 ns, and when ones and zeros alternate the pin carries a 1.5 MHz square wave
- **Pushing the noise up**: the error of outputting only 0 or 1 (quantization noise) is carried over by the integrator, so it cancels at low frequencies and moves to high frequencies (noise shaping).
  The RC low-pass removes the high part, so little noise remains in the signal band
- **RC**: R<sub>1</sub> = 10 kΩ, C<sub>1</sub> = 10 nF, so the cutoff frequency is f<sub>c</sub> = 1 ÷ (2π R C) = 1.59 kHz.
  The 1 kHz signal also drops to 0.847 times (−1.44 dB). To remove only the noise without reducing the signal, raise f<sub>c</sub> and use two RC stages (10-10)
- **The 1 kHz input**: the same DDS as 10-8. The 24-bit phase advances by FTW = 5 592 at each 3 MHz step, and the top 8 bits look up a sine table of 256 words × 8 bits.
  The frequency is 5 592 × 3 MHz ÷ 2<sup>24</sup> = 999.93 Hz

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/plantuml/09-delta-sigma.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Every 3 MHz the sine value x is added to acc, and a 1 is output when the sum exceeds 256. Smoothed by the RC, it becomes a voltage proportional to x

rectangle "clk 27 MHz\n÷ 9 → ce (3 MHz)" as CE
rectangle "DDS\nphase + 5592\n256-word table" as DDS #E8F0FE
rectangle "acc + x\n9 bits" as SUM #FFF8E1
rectangle "acc\n(lower 8 bits)" as ACC #FFF8E1
rectangle "out\n(9th bit)\nIO71, IO73" as OUT #F3E5F5
rectangle "R1 10 kΩ\nC1 10 nF" as RC #E6F4EA
rectangle "AD3 1+" as AD

CE --> DDS
DDS --> SUM : x
ACC --> SUM
SUM --> ACC : remainder
SUM --> OUT : overflow
OUT --> RC
RC --> AD
@enduml
```

</details>

## Verilog

```verilog
// dsdac.v  1-bit ΔΣ (delta-sigma) DAC. Outputs one bit every 3 MHz (27 MHz divided by 9)
//   The input is the 256-word sine table of the DDS (10-8) (1 kHz). Smoothing out_rc with an RC gives table value ÷ 256 × 3.3 V
module dsdac #(
    parameter [23:0] FTW = 24'd5592     // one turn of 2^24 at 3 MHz: 5592 × 3 MHz ÷ 2^24 = 999.93 Hz
) (
    input      clk,                     // pin 52. 27 MHz
    input      rst_n,                   // pin 4. Push button (0 when pressed)
    output reg out_rc,                  // IO69. The ΔΣ bit. To the RC
    output reg out_la,                  // IO68. The same bit, to Logic
    output     sync                     // IO57. 1 only in the first half of the sine phase
);
    reg [3:0]  div;                     // counts 0–8 and steps on the clock where it is 0 (3 MHz clock enable, 2-5)
    wire       ce = (div == 4'd0);
    reg [23:0] phase;
    reg [7:0]  sine [0:255];
    reg [7:0]  x;                       // current input (0–255)
    reg [7:0]  acc;                     // ΔΣ integrator (what is left over)
    wire [8:0] sum = {1'b0, acc} + {1'b0, x};

    initial $readmemh("sine256.hex", sine);

    // Values right after programming. The circuit starts here even if the reset (S1) is never pressed (2-18)
    initial begin
        div = 4'd0; phase = 24'd0; x = 8'd128; acc = 8'd0;
        out_rc = 1'b0; out_la = 1'b0;
    end

    always @(posedge clk)
        if (!rst_n) begin
            div <= 4'd0; phase <= 24'd0; x <= 8'd128; acc <= 8'd0;
            out_rc <= 1'b0; out_la <= 1'b0;
        end else begin
            div <= (div == 4'd8) ? 4'd0 : div + 4'd1;
            if (ce) begin
                phase  <= phase + FTW;
                x      <= sine[phase[23:16]];   // look up the table with the top 8 bits
                acc    <= sum[7:0];             // output the part over 256 and carry the rest over
                out_rc <= sum[8];               // 1 when it exceeds
                out_la <= sum[8];
            end
        end

    assign sync = ~phase[23];
endmodule
```

- The ΔΣ itself is just the one `sum` line and the two lines `acc <= sum[7:0]` and `out_rc <= sum[8]`
- The table `sine256.hex` (`sim/09-delta-sigma-sine.hex`) holds 256 words of floor(127.5 + 127.5 × sin(2π i ÷ 256) + 0.5). It is the same formula as the 16-word table of 10-8, with more words
- The same bit goes out on two pins, `out_rc` and `out_la`. With separate pins for the RC (IO71) and for Logic (IO73), you do not have to push two wires into one breadboard hole
- Only flip-flop outputs go to pins (8-13). `out_rc` and `out_la` are separate FFs with the same value, and synthesis may merge them

The port comments of `dsdac` keep the 9K pin numbers. On the 20K the button gives 1 when pressed, so one top level is added that inverts it into `rst_n` of `dsdac` (`sim/09-delta-sigma-20k.v`, the same idea as 8-25). The inside of `dsdac` is unchanged.

```verilog
// top_ds20k.v  top level for the Tang Nano 20K. S1 gives 1 when pressed, so invert it into rst_n
module top_ds20k (
    input  clk,       // pin 4. The board's 27 MHz
    input  rst,       // pin 88. The board's push button S1 (1 when pressed)
    output out_rc,    // IO71 (position 23). To the RC
    output out_la,    // IO73 (position 01). To Logic DIO0
    output sync       // IO74 (position 02). To Logic DIO1
);
    dsdac u (.clk(clk), .rst_n(~rst), .out_rc(out_rc), .out_la(out_la), .sync(sync));
endmodule
```

The constraint file (`sim/09-delta-sigma-20k.cst`) uses the same clock (pin 4) and reset (pin 88, `PULL_MODE=DOWN`) as 8-25 and assigns `out_rc` to pin 71, `out_la` to pin 73 and `sync` to pin 74 (all 20K header pins are 3.3 V).

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "out_rc" 71;
IO_PORT "out_rc" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out_la" 73;
IO_PORT "out_la" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "sync" 74;
IO_PORT "sync" IO_TYPE=LVCMOS33 DRIVE=8;
```

## Run it (simulation)

The testbench (`sim/09-delta-sigma-tb.v`) runs 5 400 000 clocks at 27 MHz (0.2 s) and writes `out_rc` at each 3 MHz step to `ds_bits.txt`, one bit per line.
For the first 600 µs it also prints the number of each clock at which `out_la` changed.

```bash
# bash on WSL2
verilator --lint-only -Wall dsdac.v
verilator --binary --timing --top-module tb_ds dsdac.v tb_ds.v
./obj_dir/Vtb_ds
python3 ds_rc_fft.py ds_bits.txt        # pass through the RC (10 kΩ, 10 nF) and FFT (second 0.1 s)
```

The lint gave 0 warnings (Verilator 5.042). The testbench printed the following.

```text
of 600000 bits, 298838 are 1 (mean 0.4981, 1.6436 V at 3.3 V)
```

The table average is 127.5 ÷ 256 = 0.4980, which matches the fraction of ones. The Python script (`ds_rc_fft.py`, `sim/09-delta-sigma-fft.py`) turns the bits into 0 V and 3.3 V,
passes them through the first-order RC response (approaching by e<sup>−Δt/RC</sup> at each step), and takes a Hann-windowed FFT of the settled second half, 300 000 points. It printed these values.

```text
fo 999.93 Hz amp 1.3916 Vp = 12.87 dBm, mean 1.6437 V
 h2 0.0636 mV -86.8 dBc -73.9 dBm
 h3 0.5510 mV -68.0 dBc -55.2 dBm
 h4 0.0382 mV -91.2 dBc -78.4 dBm
 h5 0.1828 mV -77.6 dBc -64.8 dBm
 other max 0-20000: 8290 Hz -77.7 dBc -64.8 dBm
 other max 20000-100000: 43290 Hz -79.1 dBc -66.2 dBm
 other max 100000-1.5e+06: 218280 Hz -82.2 dBc -69.3 dBm
 fit amp 1.3917 V, resid rms 3.20 mV, resid pp 14.1 mV, SNR 49.8 dB
```

- The 1 kHz amplitude is 1.3916 V<sub>p</sub>. It agrees with the table amplitude 3.3 V × 127.5 ÷ 256 = 1.6436 V times the RC's 0.847, which is 1.392 V
- What remains after fitting a sine (noise and distortion) is 3.20 mV<sub>rms</sub>, an SNR of 49.8 dB. That is almost the theoretical value for 8-bit quantization (6.02 × 8 + 1.76 = 49.9 dB): **it is set by the 8-bit coarseness of the table**
- The largest harmonic is the third, at −68 dBc. The ΔΣ noise (including thin lines at 8.29 kHz and 43.3 kHz) is all below −77 dBc

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/circuit/09-delta-sigma-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 R1 and C1 smooth the IO71 bit into 1+ of the AD3
parts:
  LA:
    type: device
    at: 4,2
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-20k 8,4
  G0: ground 5.5,3
  G1: ground 6.5,7.25
  R1: resistor 10,6 12,6 10k
  C1: capacitor 13,6 13,7.25 10n
  G2: ground 13,7.25
  SC:
    type: device
    at: 15.5,6
    label: AD3 Scope
    pins: [1+, 1-]
  G3: ground 14,7.25
wires:
  - LA.DIO0 -- U1.IO73
  - LA.DIO1 -- U1.IO74
  - LA.GND -| 5.5,3
  - U1.GND20 -| 6.5,7.25
  - U1.IO71 -- 10,6
  - 12,6 -- 13,6
  - 13,6 -- SC.1+
  - SC.1- -| 14,7.25
```

</details>

- R<sub>1</sub> and C<sub>1</sub> form a first-order low-pass. The AD3 input (1 MΩ ‖ 24 pF, from the AD3 specification) is small next to 10 nF and has almost no effect
- There is one AD3; its Logic (DIO0, DIO1) and Scope (1+, 1−) connectors are drawn as separate boxes. `out_la` (IO73) goes to DIO0 and `sync` (IO74) to DIO1
- Pins not in the figure: the 27 MHz clock (pin 4) and the push button (S1, pin 88, 1 when pressed) are connected to the FPGA on the board (8-25)
- The current out of the pin is at most 3.3 V ÷ 10 kΩ = 0.33 mA

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Power and programming over USB-C |
| R1 | 10 kΩ (E24), 1/4 W | 1 | R of the RC |
| C1 | 10 nF (103, E12), multilayer ceramic or film | 1 | C of the RC |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | about 11 | including the two for the battery + |
| BAT | Three AA batteries and a battery box (4.5 V) | 1 | Power for running it away from the PC (8-3) |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries |
| AD | Analog Discovery 3 | 1 | Scope channel 1 for the RC output, Logic DIO0 for the bit stream, DIO1 for `sync` |

The supply is **3.3 V** (the FPGA pin), not the book's default 5 V, because 5 V into an FPGA pin destroys it (0-3). The board runs from the 5 V of USB-C (or from the battery's about 4.2 V into the `5V` pin). Only the battery voltage reaches the + rail of the breadboard.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/breadboard/09-delta-sigma-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 RC from IO71 (position 23), Logic on 01, 02
board: full
parts:
  U1: tang-nano-20k @ b10
  R1: resistor c31 c35 10k
  C1: capacitor e35 e38 10n
  SC:
    type: device
    at: top
    label: AD3 Scope
    pins: [1+, 1-]
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  LA:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t45 -- -b45 black
  - a27 -- a31 blue
  - a38 -- -t38 black
  - SC.1+ -- a35 green
  - SC.1- -- -t36 black
  - LA.GND -- -b15 black
  - LA.DIO1 -- j11 pink
  - LA.DIO0 -- j10 yellow
```

</details>

- The Tang Nano 20K sits as in 8-3 (`@ b10`), leaving columns 1–9 on the left for the battery and the diode. The board reaches column 29, so the RC is placed to the right from position 23 of the upper row (IO71, column 27). Positions 21 and 22 at the right end (IO52, IO53) are the HDMI EDID lines, pulled up on the board, so they are not used (8-2)
- The only free hole in the pin-23 node is `a27` (b27 is the pin, rows c–e are under the board), so a short blue wire carries it to column 31; R<sub>1</sub> goes from `c31` to `c35` and C<sub>1</sub> from `e35` to `e38`.
  The upper group of column 35 is the RC node, and Scope 1+ is taken at `a35`. Column 38 of C<sub>1</sub> drops to the upper − rail
- The two lines Logic reads come from positions 01 and 02 of the lower row (IO73, IO74, at j10 and j11). Pins 15–18 of the lower row (IO17–IO20) also connect to the board's LEDs (8-25), and pins 19 and 20 are 3V3 and GND, so they are not used
- Wire colors: black is GND only. Red is only the + from the battery to the board's `5V` (position 40, column 10). The signals are 3 MHz or below, within the breadboard's range
- The battery wiring follows 8-3 (D<sub>1</sub> stops reverse current when USB and the battery are connected at the same time; `b1` is the anode, `b5` the cathode). **Whether the board runs when powered through the `5V` pin has not been checked** (8-3)
- **When running on batteries, noise from the battery wiring may appear on the Scope and Spectrum floor** (measure how much and write it down)

### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram, pin mapping, constraint file and synthesis results for the 9K (Fig. 6, Fig. 7)</summary>

The 9K (8-2) also goes in from column 10 (`@ b10`). On the 9K, positions 22, 23 and 24 at the right end of the lower row (IO57, IO68, IO69) come out at j31, j32 and j33, so both the RC and Logic are taken from there.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/circuit/09-delta-sigma-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 6 R1, C1 smooth the 9K IO69 bit into AD3 1+
parts:
  U1: tang-nano-9k 3,6 mirror
  G0: ground 1.5,9.5
  R1: resistor 7,9.75 9,9.75 10k
  C1: capacitor 10,9.75 10,11 10n
  G1: ground 10,11
  AD:
    type: device
    at: 13,9
    label: AD3
    pins: [DIO1, DIO0, 1+, 1-, GND]
  G2: ground 12,11
wires:
  - U1.IO57 -- AD.DIO1
  - U1.IO68 -- AD.DIO0
  - U1.IO69 -- 5.5,9 -- 5.5,9.75 -- 7,9.75
  - 9,9.75 -- 10,9.75
  - 10,9.75 -- 11,9.75 -- 11,9 -- AD.1+
  - AD.1- -- 12,9.25
  - AD.GND -- 12,9.5
  - 12,9.25 -- 12,9.5 -- 12,11
  - U1.GND -| 1.5,9.5
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/breadboard/09-delta-sigma-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 7 On the 9K, R1, C1 in cols 33–40, 1+ from col 37
board: full
parts:
  U1: tang-nano-9k @ b10
  R1: resistor j33 j37 10k
  C1: capacitor i37 i40 10n
  SC:
    type: device
    at: top
    label: AD3 Scope
    pins: [1+, 1-]
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  LA:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [GND, DIO1, DIO0]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t44 -- -b44 black
  - j40 -- -b40 black
  - f37 -- e37 green
  - SC.1+ -- a37 green
  - SC.1- -- -t39 black
  - LA.GND -- -b29 black
  - LA.DIO1 -- j31 pink
  - LA.DIO0 -- j32 yellow
```

</details>

| Signal | 20K pin | 9K pin |
| --- | --- | --- |
| `clk` (the board's 27 MHz) | 4 (8-25) | 52 |
| Reset (the board's push button S1) | 88 (`rst`, 1 when pressed, 8-25) | 4 (`rst_n`, **0 when pressed**) |
| `out_rc` (to R<sub>1</sub>) | IO71 (position 23) | IO69 (position 24) |
| `out_la` (DIO0) | IO73 (position 01) | IO68 (position 23) |
| `sync` (DIO1) | IO74 (position 02) | IO57 (position 22) |

- The 9K button gives 0 when pressed, so `dsdac` itself is the top level (`top_ds20k` is not needed). The constraint file is `sim/09-delta-sigma.cst`; it uses the same clock and reset as 8-13 and assigns `out_rc` to pin 69, `out_la` to pin 68 and `sync` to pin 57 (all in the 3.3 V bank). **On the 9K, `IO79`–`IO86` (BANK3) in the right-hand row are 1.8 V**, so they are not used (0-3)
- R<sub>1</sub> runs from j33 to j37. The lower group of column 37 is the RC node: C<sub>1</sub> goes from i37 to i40, and column 40 drops to the lower − rail
- The AD3 Scope wires come in from the top of the breadboard (#26 of breadboard-wiring), so a short green wire (f37 → e37) carries the column-37 node across the gap to the upper group, and 1+ is taken at a37
- The Logic wires come in from the bottom of the breadboard to j31 and j32. A black wire at column 44 joins the upper and lower − rails
- The battery wiring is the same as Fig. 4 of 8-3. D<sub>1</sub> sits on columns 1–5 on the left (`c1` is the anode, `c5` the cathode), and the upper + rail goes down to `5V` (position 31, `a27`)
- Synthesis and place-and-route went through without `-family gw2a`, with `--device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C` and `gowin_pack -d GW1N-9C`. The board name for programming is `tangnano9k` (not run)

| What to look at | yosys 0.33 | yosys 0.70+16 |
| --- | --- | --- |
| nextpnr LUT4, ALU, DFF | 245, 38, 42 | 159, 38, 42 |
| BSRAM, multipliers (DSP) | 0 / 26, 0 | 0 / 26, 0 |
| nextpnr estimate of the maximum frequency | 161.32 MHz (PASS at 27 MHz) | 229.78 MHz (PASS at 27 MHz) |

- `gowin_pack` wrote the `.fs` without errors
- Whether the 20K pin's high voltage and output resistance match the 9K has not been checked. The RC values and the expected Scope and Spectrum screens (Fig. 5) are the same

</details>

## Instrument settings

| Instrument | Settings |
| --- | --- |
| Logic | Enable DIO0 (bit stream) and DIO1 (`sync`). 6 µs/div, 20 MS/s (about 7 samples per 333 ns bit) |
| Scope | CH1 DC coupled, 500 mV/div, offset −1.64 V. Time base 200 µs/div |
| Spectrum | CH1. 0–20 kHz, 8 192 points, Flat Top window, vertical axis in dBm |

## Expected Logic screen

The transitions the testbench printed as clock numbers are converted to time at 1 clock = 1/27 µs and drawn (not measured values). t = 0 is the rising edge at which reset is released.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/logic/09-delta-sigma.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Ones and zeros alternate, more ones as sine rises
device: ad3
time: 6us/div
sample: 20MHz
signals:
  OUT: dio0 edges 0s=0 0.37us=1 0.704us=0 1.037us=1 1.37us=0 1.704us=1 2.037us=0 2.37us=1 2.704us=0 3.037us=1 3.37us=0 3.704us=1 4.037us=0 4.37us=1 4.704us=0 5.037us=1 5.37us=0 5.704us=1 6.037us=0 6.37us=1 6.704us=0 7.037us=1 7.37us=0 7.704us=1 8.037us=0 8.37us=1 8.704us=0 9.037us=1 9.37us=0 9.704us=1 10.037us=0 10.37us=1 10.704us=0 11.037us=1 11.37us=0 11.704us=1 12.037us=0 12.37us=1 12.704us=0 13.037us=1 13.704us=0 14.037us=1 14.37us=0 14.704us=1 15.037us=0 15.37us=1 15.704us=0 16.037us=1 16.37us=0 16.704us=1 17.037us=0 17.37us=1 18.037us=0 18.37us=1 18.704us=0 19.037us=1 19.37us=0 19.704us=1 20.037us=0 20.37us=1 21.037us=0 21.37us=1 21.704us=0 22.037us=1 22.37us=0 22.704us=1 23.037us=0 23.37us=1 24.037us=0 24.37us=1 24.704us=0 25.037us=1 25.37us=0 25.704us=1 26.37us=0 26.704us=1 27.037us=0 27.37us=1 27.704us=0 28.037us=1 28.704us=0 29.037us=1 29.37us=0 29.704us=1 30.037us=0 30.37us=1 31.037us=0 31.37us=1 31.704us=0 32.037us=1 32.704us=0 33.037us=1 33.37us=0 33.704us=1 34.37us=0 34.704us=1 35.037us=0 35.37us=1 36.037us=0 36.37us=1 36.704us=0 37.037us=1 37.704us=0 38.037us=1 38.37us=0 38.704us=1 39.37us=0 39.704us=1 40.037us=0 40.37us=1 41.037us=0 41.37us=1 42.037us=0 42.37us=1 42.704us=0 43.037us=1 43.704us=0 44.037us=1 44.704us=0 45.037us=1 45.37us=0 45.704us=1 46.37us=0 46.704us=1 47.37us=0 47.704us=1 48.37us=0 48.704us=1 49.037us=0 49.37us=1 50.037us=0 50.37us=1 51.037us=0 51.37us=1 52.037us=0 52.37us=1 53.037us=0 53.37us=1 54.037us=0 54.37us=1 55.037us=0 55.37us=1 55.704us=0 56.037us=1 56.704us=0 57.037us=1 57.704us=0 58.037us=1 58.704us=0 59.037us=1 59.704us=0
  SYNC: dio1 high
cursors: [0.37us, 30.37us]
```

</details>

| Time | Input x (table value) | Fraction of ones (60 bits) | x ÷ 256 |
| --- | --- | --- | --- |
| 0–20 µs | 128–143 | 0.517 | 0.50–0.56 |
| 20–40 µs | 143–158 | 0.583 | 0.56–0.62 |
| 40–60 µs | 158–173 | 0.633 | 0.62–0.68 |

The fraction of ones is the average of each 60 bits of `ds_bits.txt`; x is computed from the table and the phase. x changes within the window, so the fraction falls in the middle of the range.
Cursor X1 = 0.37 µs is the start of the first 1 (10 clocks after reset is released), and X2 = 30.37 µs is 90 steps later; both are 1. In the 60 µs window, OUT rises 75 times (a run of ones starts 75 times).

## Expected Spectrum screen

The four largest lines from the Python FFT are drawn (calculated values). DC (1.64 V) and the fine noise floor are not drawn.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/spectrum/09-delta-sigma.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 5 A line at 1 kHz, the 3 kHz harmonic about 68 dB below
device: ad3
sweep: 0-20kHz
samples: 8192
window: flattop
unit: dBm
signal:
  - sine 999.93Hz 1.3916V
  - sine 2999.8Hz 0.551mV
  - sine 4999.6Hz 0.183mV
  - sine 8290Hz -64.8dBm
markers: [1kHz, 3kHz, 5kHz, 8.29kHz]
```

</details>

## Values to check

Values from simulation and calculation. Not measured on hardware.

| Item | Value to check | Where it came from | Measured value |
| --- | --- | --- | --- |
| Average of the RC output | 1.644 V | simulation (fraction of ones 0.4981 × 3.3 V) | measure and write |
| 1 kHz amplitude | 1.392 V<sub>p</sub> (12.87 dBm) | simulation + RC calculation | measure and write |
| Third harmonic | −68.0 dBc (−55.2 dBm) | same | measure and write |
| Fifth harmonic | −77.6 dBc (−64.8 dBm) | same | measure and write |
| Largest other line (up to 20 kHz) | −77.7 dBc at 8.29 kHz | same | measure and write |
| Residual swing (after subtracting the sine) | 3.20 mV<sub>rms</sub>, 14.1 mVpp (SNR 49.8 dB) | same | measure and write (on Scope, zoom in to 2 mV/div) |
| Bit step | 333 ns (3 MHz) | simulation | measure and write |

- On hardware, the average and the harmonics move away from these values because the pin's high level is not exactly 3.3 V, the output resistance differs between high and low, and the supply is noisy (measure how much and write it down)
- The AD3 spectrum floor may be higher than the 8.29 kHz line above. If it is not visible, write "below the floor"

## Synthesis and place-and-route

The three 20K steps of 8-25 went through (programming has not been done). The tools are Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack (Apicula 0.35.dev3) from the OSS CAD Suite. Put the table `sine256.hex` in the directory where you synthesize.

```bash
# bash on WSL2
yosys -p "read_verilog top_ds20k.v dsdac.v; synth_gowin -family gw2a -top top_ds20k -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=09-delta-sigma-20k.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
```

| What to look at | yosys 0.70+16 |
| --- | --- |
| nextpnr LUT4, ALU, DFF | 158, 38, 42 |
| nextpnr IOB | 5 / 384 |
| BSRAM, multipliers (DSP) | 0 / 46, 0 |
| nextpnr estimate of the maximum frequency | 415.28 MHz (PASS at 27 MHz) |

- The 256-word table became LUTs, not block RAM (because the read address is looked up directly from `phase` after the addition, 8-24). How to write it so it goes into block RAM is in 12-5
- `gowin_pack` wrote the `.fs` (4 618 782 characters) without errors. Programming is `openFPGALoader -b tangnano20k top.fs` (not run)
- `synth_gowin` of the local Yosys 0.33 does not know `-family`, so it cannot synthesize for the 20K. For the 9K it was compared with 0.33 ("Building it with the Tang Nano 9K")

## Verification by simulation

With Verilator 5.042 and Python 3 (NumPy), `sim/09-delta-sigma.v` (`dsdac`), `sim/09-delta-sigma-tb.v` (`tb_ds`), `sim/09-delta-sigma-sine.hex` and `sim/09-delta-sigma-fft.py` were run.
For the 20K, `sim/09-delta-sigma-20k.v`, `sim/09-delta-sigma.v` and `sim/09-delta-sigma-20k.cst` went through Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack (Apicula 0.35.dev3). For the 9K, `sim/09-delta-sigma.v` and `sim/09-delta-sigma.cst` went through Yosys 0.33 and 0.70+16.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| Fraction of ones | 0.4981 (298 838 of 600 000 bits) | same | Agrees |
| Amplitude, harmonics and SNR after the RC | table above | same as the output of `sim/09-delta-sigma-fft.py` | Agrees |
| Transitions in Fig. 4 | from 0.37 µs in 333 ns steps | same as the testbench clock numbers (10, 19, 28 …) ÷ 27 | Agrees |
| Fraction of ones per 60 bits | 0.517, 0.583, 0.633 | same | Agrees |
| 20K synthesis and place-and-route (0.70+16) | LUT4 158, ALU 38, DFF 42, IOB 5, BSRAM 0, 415.28 MHz | same (run again after moving `out_rc` from IO52 (position 21) to IO71 (position 23); 468.16 MHz before) | Agrees |
| 20K bitstream | `.fs` is produced | 4 618 782 characters | Agrees |
| 9K synthesis and place-and-route (0.33 / 0.70+16) | the table in "Building it with the Tang Nano 9K" | same | Agrees |

The RC is an ideal first-order model: part tolerances, the AD3 input capacitance and the pin's output resistance are not included. The nextpnr `Max frequency` is from one run, without varying `--seed`.
There is no hardware, so the numbers hardware would give have not been checked.

## Sources

Original work. Writing a first-order ΔΣ as "output the integrator's overflow" is a common way to build a 1-bit DAC on an FPGA.
The AD3 input (1 MΩ ‖ 24 pF) is the same value as in 12-5. The clock and button pins of the Tang Nano 20K (1 when pressed, `PULL_MODE=DOWN`) are from the constraint files of Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) (8-25). The clock and reset pins of the Tang Nano 9K are from the constraint file of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example).

See also: [Delta-sigma modulation (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ΔΣ変調), [Delta-sigma modulation (Wikipedia)](https://en.wikipedia.org/wiki/Delta-sigma_modulation)
