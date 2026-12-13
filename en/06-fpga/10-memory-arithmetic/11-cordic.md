---
book: fpga
chapter: 10
id: 10-11
title: CORDIC
tier: 200
source: 自作
board: —
device: SIM
ja: 57cb14d52e39e551fa02040bde5d8860ff932096
---

# 10-11 CORDIC

**CORDIC** is a way of calculating cos, sin and similar functions **with only shifts and additions**, without multiplication.
A point (x, y) is rotated a little at a time until it reaches the target angle. If the rotation angles are limited to "angles whose tan is the reciprocal of a power of 2 (1, 1/2, 1/4, …)",
the multiplication in the rotation becomes a right shift. It has long been used in small CPUs and calculators that have no multiplier.

In this exercise a circuit is written that rotates one stage per clock, 14 stages, and gives cos and sin from an angle (in radians). The values at each stage are followed for 30°,
and 361 angles from −90° to +90° are checked against the real-valued `$cos` and `$sin`.

This exercise runs only in Verilator on a PC. Nothing is built, so it has no wiring diagram and no Analog Discovery 3.

## Overview

- **Rotation formula**: rotating a point (x, y) by an angle θ (theta) gives x' = cos θ × (x − y tan θ), y' = cos θ × (y + x tan θ).
  If only the angles θ<sub>i</sub> = atan(2<sup>−i</sup>) with tan θ = 2<sup>−i</sup> are used (45°, 26.57°, 14.04°, …), y tan θ is just y shifted i bits to the right
- **Only the direction is chosen**: at stage i, θ<sub>i</sub> is always rotated; only the direction (counterclockwise or clockwise) is chosen. If the angle still to rotate, z, is 0 or more, rotate counterclockwise; if negative, clockwise.
  Subtracting the rotated amount from z (adding it for clockwise) brings z closer to 0
- **Dividing out the growth in advance**: since cos θ is left out of the formula, the length grows by 1/cos θ<sub>i</sub> at each stage. Over 14 stages the growth is 1.6468 in total, a constant that does not depend on the directions.
  So the start point is (0.60725, 0) instead of (1, 0) (0.60725 = 1 ÷ 1.6468). After the rotation, x is the cos and y the sin
- **Number format**: the angle is Q2.14 (16 384 = 1 rad (radian); the fixed point of 10-5), x and y are Q1.14 (16 384 = 1.0). The start x is 0.60725 × 16 384 = 9 949.
  The angle range is ±π/2 (±25 736). The atan table is also Q2.14: 12 868, 7 596, 4 014, 2 037, 1 023, 512, …, 2 (i = 0–13)
- **Accuracy**: each stage can set the angle as finely as θ<sub>i</sub>; θ<sub>13</sub> at the 14th stage is about 0.007°. The remainders dropped by the shifts accumulate, so the last few LSB do not agree (the check below)

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/plantuml/11-cordic.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 At each stage i, the sign of z sets the direction; x and y are shifted i bits and added or subtracted; atan(2^-i) is subtracted from z

rectangle "angle\n(Q2.14)" as A #E8F0FE
rectangle "z\nangle remaining" as Z #FFF8E1
rectangle "x, y\nstart at (9949, 0)" as XY #FFF8E1
rectangle "atan(2^-i) table\n14 words" as T #E6F4EA
rectangle "x ∓ (y >>> i)\ny ± (x >>> i)" as ROT #E6F4EA
rectangle "cos_o, sin_o\n(Q1.14)" as OUT #F3E5F5

A --> Z : loaded at start
Z --> ROT : sign (direction)
XY --> ROT
ROT --> XY
T --> Z
XY --> OUT : 14th stage
@enduml
```

</details>

## Verilog

```verilog
// cordic.v  give cos and sin by CORDIC rotation. One stage per clock, 14 stages.
//   angle is in radians, Q2.14 (16384 = 1.0 rad), range -pi/2 to +pi/2 (-25736 to +25736)
//   outputs cos and sin are Q1.14 (16384 = 1.0)
module cordic (
    input  wire               clk,
    input  wire               rst,
    input  wire               start,     // 1 for one clock only. angle is loaded then
    input  wire signed [15:0] angle,
    output reg  signed [15:0] cos_o,     // valid when done
    output reg  signed [15:0] sin_o,
    output reg                busy,
    output reg                done,
    output wire               dir,       // direction of rotation at the current stage (1 = clockwise, z negative)
    output reg         [3:0]  i          // number of the current stage
);
    localparam signed [16:0] K = 17'sd9949;   // 1 / (growth of 14 stages, 1.6468) = 0.60725, multiplied in advance

    // atan(2^-i) in Q2.14
    function signed [16:0] atan_t(input [3:0] k);
        case (k)
            4'd0: atan_t = 17'sd12868;  4'd1: atan_t = 17'sd7596;  4'd2:  atan_t = 17'sd4014;
            4'd3: atan_t = 17'sd2037;   4'd4: atan_t = 17'sd1023;  4'd5:  atan_t = 17'sd512;
            4'd6: atan_t = 17'sd256;    4'd7: atan_t = 17'sd128;   4'd8:  atan_t = 17'sd64;
            4'd9: atan_t = 17'sd32;     4'd10: atan_t = 17'sd16;   4'd11: atan_t = 17'sd8;
            4'd12: atan_t = 17'sd4;     default: atan_t = 17'sd2;
        endcase
    endfunction

    reg signed [16:0] x, y, z;         // one extra bit to prevent overflow on the way
    assign dir = z[16];
    wire signed [16:0] xs = x >>> i;   // multiply by 2^-i = shift i bits right
    wire signed [16:0] ys = y >>> i;
    wire signed [16:0] xn = dir ? x + ys : x - ys;            // rotate counterclockwise if z >= 0, clockwise if z < 0
    wire signed [16:0] yn = dir ? y - xs : y + xs;
    wire signed [16:0] zn = dir ? z + atan_t(i) : z - atan_t(i);  // subtract the rotated angle from z to get the angle remaining

    always @(posedge clk) begin
        done <= 1'b0;
        if (rst) begin
            x <= 17'sd0; y <= 17'sd0; z <= 17'sd0; i <= 4'd0;
            busy <= 1'b0; cos_o <= 16'sd0; sin_o <= 16'sd0;
        end else if (start && !busy) begin
            x <= K; y <= 17'sd0; z <= {angle[15], angle}; i <= 4'd0; busy <= 1'b1;
        end else if (busy) begin
            x <= xn;  y <= yn;  z <= zn;
            i <= i + 4'd1;
            if (i == 4'd13) begin                  // output the values after the 14th stage
                busy  <= 1'b0;
                done  <= 1'b1;
                cos_o <= xn[15:0];
                sin_o <= yn[15:0];
            end
        end
    end
endmodule
```

- `x`, `y` and `z` are 17 bits. Starting from +π/2 (25 736), z can exceed the 16-bit range (32 767) if the first stage swings it the way that adds 45° (12 868). For x and y the extra bit is spare
- `>>>` is the shift that keeps the sign (10-5). With `>>`, a negative y becomes a large positive number
- There is no multiplication, not even where the start constant K is set. The circuit is 3 adders (x, y, z), 2 selectors that shift by i bits (barrel shifters) and a 14-word table
- It is a sequential circuit with one stage per clock (the same form as the multiplier of 10-4). Laying out the 14 stages as combinational logic would give the result in one clock, but with 42 adders

## Testbench

The testbench calculates 30° (0.5236 rad → 8 579) once, prints x, y and z at each stage, and keeps the waveform. Then it calculates 361 angles from −90° to +90° in 0.5° steps
and prints the largest difference from `$cos` and `$sin` (real) rounded to Q1.14. The whole testbench is in sim/11-cordic-tb.v.

```verilog
a = $itor(k) * 0.5 * 3.14159265358979 / 180.0;      // 0.5 degree steps
ia = $rtoi(a * 16384.0 + (a >= 0 ? 0.5 : -0.5));
run(ia[15:0]);
a = $itor(angle) / 16384.0;                          // compare with the rounded angle
ci = {{16{c[15]}}, c}; si = {{16{s[15]}}, s};   // sign-extend to 32 bits
e = ci - $rtoi($cos(a) * 16384.0 + 0.5); ...
```

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall cordic.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_cordic cordic.v tb_cordic.v
./obj_dir/Vtb_cordic
```

The lint passed with 0 warnings (Verilator 5.042). The run printed the following.

```text
stage  0  dir +  x=  9949 y=     0 z=  8579
stage  1  dir -  x=  9949 y=  9949 z= -4289
stage  2  dir +  x= 14923 y=  4975 z=  3307
stage  3  dir -  x= 13680 y=  8705 z=  -707
stage  4  dir +  x= 14768 y=  6995 z=  1330
stage  5  dir +  x= 14331 y=  7918 z=   307
stage  6  dir -  x= 14084 y=  8365 z=  -205
stage  7  dir +  x= 14214 y=  8145 z=    51
stage  8  dir -  x= 14151 y=  8256 z=   -77
stage  9  dir -  x= 14183 y=  8201 z=   -13
stage 10  dir +  x= 14199 y=  8174 z=    19
stage 11  dir +  x= 14192 y=  8187 z=     3
stage 12  dir -  x= 14189 y=  8193 z=    -5
stage 13  dir -  x= 14191 y=  8190 z=    -1
30 deg: cos=14191 (0.86615) sin=8189 (0.49982), 14 clocks from the rising edge after start to done
-90 to +90 deg in 0.5 deg steps, 361 angles: largest error 7 LSB (at -49.5 deg)
```

Each line is the values before that stage rotates, and the direction that stage rotates (+ is counterclockwise).

## Simulated waveforms

The VCD was read and drawn in the same form as a logic analyzer screen. These are simulation values, not a waveform measured on hardware.
x, y and z are 17 bits and do not fit on the screen, so only the stage number I and the direction DIR are shown (the values are in the table above).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/logic/11-cordic.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 DIR follows sign of z, 14 stages, DONE at 165 us
device: generic
window: 170us
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0 135us=1 140us=0 145us=1 150us=0 155us=1 160us=0 165us=1 170us=0
  START: edges 0s=0 16us=1 26us=0
  BUSY: edges 0s=0 25us=1 165us=0
  DONE: edges 0s=0 165us=1
  DIR: edges 0s=0 35us=1 45us=0 55us=1 65us=0 85us=1 95us=0 105us=1 125us=0 145us=1 165us=0
  I3: edges 0s=0 105us=1
  I2: edges 0s=0 65us=1 105us=0 145us=1
  I1: edges 0s=0 45us=1 65us=0 85us=1 105us=0 125us=1 145us=0 165us=1
  I0: edges 0s=0 35us=1 45us=0 55us=1 65us=0 75us=1 85us=0 95us=1 105us=0 115us=1 125us=0 135us=1 145us=0 155us=1 165us=0
buses:
  I: I3..I0 dec
cursors: [50us, 168us]
```

</details>

## Values to check (values obtained by running the simulation)

| Item | Value | Correct value (real) |
| --- | --- | --- |
| cos of 30° | 14 191 (0.86615) | 14 189 (0.86603) |
| sin of 30° | 8 189 (0.49982) | 8 192 (0.50000) |
| directions for 30° (stages 0–13) | + − + − + + − + − − + + − − | — |
| from after start to done | 14 clocks | — |
| largest error over −90° to +90° (361 angles) | 7 LSB (at −49.5°) | — |

- The correct value is the cos and sin of 8 579 (30.0013°), the angle rounded to Q2.14. It is not exactly 30°
- z goes 8 579 → −4 289 → 3 307 → −707 → … → −1, changing sign as it approaches 0. DIR in Fig. 2 is this sign (1 at stages 1, 3, 6, 8, 9, 12, 13)
- The 7 LSB error is 0.00043, larger than the 14-bit resolution of x and y (0.00006). It is the accumulation of the remainders discarded by the shift at each stage. To reduce it, keep x and y 2–3 bits longer inside
- In Fig. 2, cursor X1 = 50 µs is at stage 2 (I = 2, DIR = 0), and X2 = 168 µs is after the end (DONE = 1, I = 14)

## Putting it on the FPGA

```bash
# bash on WSL2
yosys -p "read_verilog cordic.v; synth_gowin -top cordic -json c.json; stat"
```

| Cell | yosys 0.33 (`/usr/bin/yosys`) | yosys 0.70+16 (OSS CAD Suite) |
| --- | --- | --- |
| ALU | 106 | 106 |
| DFF | 103 | 103 |
| LUT (LUT1 to LUT4) | 312 | 257 |
| MUX2_LUT | 163 | 82 |
| multiplier (MULT9X9 and others) | 0 | 0 |

- No multiplier is used. The 106 ALUs are the three 17-bit adders (x, y, z) plus the output and counting
- Most of the 103 DFFs are the 51 of x, y and z and the 32 of cos_o and sin_o
- Most of the LUTs are the selectors that shift by i bits (17 bits × 14 ways)
- The numbers are synthesis results. Nothing was run on hardware

## Verification by simulation

sim/11-cordic.v (`cordic`) and sim/11-cordic-tb.v (`tb_cordic`) were run with Verilator 5.042, Yosys 0.33 and Yosys 0.70+16.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| x, y, z and direction at each stage for 30° | the table above | same | Agrees |
| cos and sin of 30° | 14 191, 8 189, 14 clocks | same | Agrees |
| largest error over 361 angles | 7 LSB (−49.5°) | same | Agrees |
| DIR and I in Fig. 2 | the directions in the table above | same as the VCD | Agrees |
| synthesis (0.33 / 0.70+16) | the table above | same | Agrees |

The atan table, K = 9 949 and 1.6468 are values calculated with Python's `math`, and so is the column of correct values (14 189, 8 192). There is no hardware, so numbers that would come from hardware are not verified.

## Sources

Original work. CORDIC is a method published by J. E. Volder in 1959, and the rotation mode that gives cos and sin is widely known.

See also: [CORDIC (Wikipedia)](https://en.wikipedia.org/wiki/CORDIC)
