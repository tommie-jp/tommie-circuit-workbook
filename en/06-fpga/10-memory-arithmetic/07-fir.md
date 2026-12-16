---
book: fpga
chapter: 10
id: 10-7
title: FIR filter
tier: 200
source: 自作
board: BB
device: FPGA
ja: 7a6319ae90905f0a29bd39b0e13a2734a71a40f5
---

# 10-7 FIR filter

An **FIR filter** (finite impulse response filter) only **multiplies the current sample and a few earlier samples by fixed weights and adds them**.
Depending on the weights (coefficients), it becomes a filter that passes slow changes and removes fast ones (low-pass), or the opposite.
You can think of it as an analog RC filter (1-5 of the circuits book) done on a sequence of numbers.

This exercise writes a 5-tap **low-pass filter (LPF)** with the coefficients 1, 4, 6, 4, 1.
It passes DC and slow changes unchanged, and the closer a fast change is to half the sampling frequency f<sub>s</sub>, the smaller it makes it.
Run at f<sub>s</sub> = 40 kHz, the gain drops to −3 dB at about 5 kHz and reaches 0 at f<sub>s</sub> ÷ 2 = 20 kHz.
Why 1, 4, 6, 4, 1 gives a low-pass filter is explained under "Why it is low-pass" in the overview.

The first half checks the circuit in Verilator on a PC.
The waveforms show that an impulse (a value in one sample only) brings out the coefficients as they are, that the edge of a step becomes gentle,
and that the fastest oscillation (255 and 0 alternating) disappears. Then 10 000 random samples are compared with a reference model.

The second half puts it on the Tang Nano 20K. The voltage read by the A/D converter MCP3008 goes through `fir5`, an R-2R resistor network turns it back into a voltage,
and the Network Analyzer of the Analog Discovery 3 (AD3) draws the frequency response of the gain (frequency on the horizontal axis, gain on the vertical axis).
`fir5` uses no multipliers (ALU 22, DFF 48), so it also fits the Tang Nano 9K. To build it on the 9K, open "Building on the Tang Nano 9K" in the second half (8-2).
**It has not been built on hardware yet.** The numbers in the figures are calculations and values from a simulation with an ADC model attached.

## Overview

The output y is the weighted sum of the current sample x<sub>0</sub> to the sample four back, x<sub>4</sub>.

y = (1·x<sub>0</sub> + 4·x<sub>1</sub> + 6·x<sub>2</sub> + 4·x<sub>3</sub> + 1·x<sub>4</sub>) ÷ 16

- **Taps**: the number of samples multiplied and added. This exercise has 5 taps, and the 5 samples sit in a row of registers (a delay line). Each clock moves them one step further back (the same form as the shift register of 2-6)
- **Divide by the sum of the coefficients**: the coefficients add up to 16. Dividing by 16 makes a constant input (DC) come out unchanged (keep putting in 160 and you get 160). 16 is a power of 2, so the division is a 4-bit shift (the divider circuit of 10-6 is not needed)
- **The coefficient multiplications are shifts and additions too**: 4x is just a shift 2 bits left, and 6x is 4x + 2x. A multiplication by a constant can be written without a multiplier
- **Impulse response**: put in 160 for one sample only and 0 after that, and the output is 160 × (1, 4, 6, 4, 1) ÷ 16 = 10, 40, 60, 40, 10, the shape of the coefficients, and returns to 0 after 5 samples.
  The response ends after a finite length, hence "finite impulse response"
- **Frequency response**: these coefficients are the binomial coefficients of (1 + z<sup>−1</sup>)<sup>4</sup> expanded, and the fraction passed (the gain) is |H| = cos<sup>4</sup>(π f ÷ f<sub>s</sub>) (f<sub>s</sub> is the sampling frequency)

| Input frequency | 0 (DC) | f<sub>s</sub> ÷ 8 | f<sub>s</sub> ÷ 4 | 3 f<sub>s</sub> ÷ 8 | f<sub>s</sub> ÷ 2 |
| --- | --- | --- | --- | --- | --- |
| Gain \|H\| (calculated value) | 1 | 0.729 | 0.25 | 0.021 | 0 |

f<sub>s</sub> ÷ 2 is the fastest oscillation, going up and down every sample, and its gain is 0. Put in 255 and 0 alternately and the output does not swing: it sits at the middle, 127.5 (128 after rounding).

### Why it is low-pass

The coefficients 1, 4, 6, 4, 1 are **the average of neighbors, applied four times over**. It is easier to see one step at a time.

1. **Average of neighbors (1, 1) ÷ 2**: add the current sample and the one before and divide by 2.
   A constant input (DC) does not change when averaged. With 255 and 0 alternating, a sample plus its neighbor is always 255, so the average is 127.5 and the swing disappears.
   For frequencies in between, the two samples differ in phase by 2π f ÷ f<sub>s</sub>, so adding them cancels part of the signal and the amplitude becomes cos(π f ÷ f<sub>s</sub>) times
   (sin θ + sin(θ − φ) = 2 cos(φ ÷ 2) sin(θ − φ ÷ 2), with φ = 2π f ÷ f<sub>s</sub>).
   Slow changes, with a small phase difference, are hardly canceled, and fast changes, with a difference close to half a period, are canceled more. This is where the low-pass comes from
2. **Repeated averages make the coefficients binomial**: apply the (1, 1) average once more to the output of a (1, 1) average and the coefficients become (1, 2, 1).
   Three times gives (1, 3, 3, 1), and four times (1, 4, 6, 4, 1). It is the same as going down Pascal's triangle one row at a time
3. **Four times over, so the gain is cos to the fourth power**: once gives cos(π f ÷ f<sub>s</sub>) times, so four times gives cos<sup>4</sup>(π f ÷ f<sub>s</sub>) times.
   At f<sub>s</sub> ÷ 4 that is 0.707 times for one and 0.25 times for four. Near DC the gain stays almost 1 even after four, and only fast changes shrink quickly

| Times applied | Coefficients | Sum | Gain at f<sub>s</sub> ÷ 4 |
| --- | --- | --- | --- |
| 1 | 1 1 | 2 | 0.707 |
| 2 | 1 2 1 | 4 | 0.5 |
| 3 | 1 3 3 1 | 8 | 0.354 |
| 4 (this exercise) | 1 4 6 4 1 | 16 | 0.25 |

A way to remember it: **if the coefficients are all positive and shaped like a hill, it is a weighted average, so it is low-pass**.
Taking the difference with a neighbor (1, −1) instead makes DC 0 and brings out faster oscillations more strongly (high-pass).

- **Rounding**: add 8 (half of 16) to the sum before dividing by 16. Truncating would bias the output 0.5 low on average (10-5)
- **Bit width**: the largest sum is 255 × 16 = 4 080, which fits in 12 bits. Dividing by 16 brings it back to 8 bits. When you change the coefficients, choose the width from the largest sum

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/plantuml/07-fir.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Multiply the samples of the delay line d0 to d4 by 1 4 6 4 1, add them, add 8 and shift 4 bits right

rectangle "x (8 bits)" as X #E8F0FE
rectangle "d0" as D0 #FFF8E1
rectangle "d1" as D1 #FFF8E1
rectangle "d2" as D2 #FFF8E1
rectangle "d3" as D3 #FFF8E1
rectangle "d4" as D4 #FFF8E1
rectangle "× 1, × 4, × 6, × 4, × 1\n(shifts and additions)\n+ 8" as SUM #E6F4EA
rectangle "÷ 16\n(4 bits right)" as DIV #E6F4EA
rectangle "y (8 bits)" as Y #F3E5F5

X --> D0
D0 --> D1
D1 --> D2
D2 --> D3
D3 --> D4
D0 --> SUM
D1 --> SUM
D2 --> SUM
D3 --> SUM
D4 --> SUM
SUM --> DIV
DIV --> Y
@enduml
```

</details>

## Verilog

```verilog
// fir5.v  5-tap FIR filter. Coefficients 1 4 6 4 1 (sum 16). 8-bit unsigned input, one sample per clock with ce at 1
//   y = (x0 + 4 x1 + 6 x2 + 4 x3 + x4 + 8) / 16   (x0 is the current sample, x4 four samples back. +8 rounds)
module fir5 (
    input  wire       clk,
    input  wire       rst,
    input  wire       ce,       // a rising edge with 1 advances one sample (tie to 1 for every clock)
    input  wire [7:0] x,        // input sample. Taken in on a rising edge with ce at 1
    output reg  [7:0] y         // output. The sum including the sample taken in comes out on the next rising edge with ce
);
    reg  [7:0]  d0, d1, d2, d3, d4;          // delay line (d0 is the current sample)

    // Values right after programming. The circuit starts here even if the reset (S1) is never pressed (2-18)
    initial begin {d0, d1, d2, d3, d4} = 40'd0; y = 8'd0; end

    // the coefficient multiplications are shifts and additions: 4x = x << 2, 6x = (x << 2) + (x << 1)
    wire [11:0] e0 = {4'd0, d0};
    wire [11:0] e1 = {2'd0, d1, 2'd0};
    wire [11:0] e2 = {2'd0, d2, 2'd0} + {3'd0, d2, 1'd0};
    wire [11:0] e3 = {2'd0, d3, 2'd0};
    wire [11:0] e4 = {4'd0, d4};
    /* verilator lint_off UNUSEDSIGNAL */
    wire [11:0] sum = e0 + e1 + e2 + e3 + e4 + 12'd8;   // at most 255 x 16 + 8 = 4088. The bottom 4 bits are dropped by dividing by 16
    /* verilator lint_on UNUSEDSIGNAL */

    always @(posedge clk) begin
        if (rst) begin
            {d0, d1, d2, d3, d4} <= 40'd0;
            y <= 8'd0;
        end else if (ce) begin
            {d0, d1, d2, d3, d4} <= {x, d0, d1, d2, d3};   // move each one step back
            y <= sum[11:4];                                // divide by 16 (rounds, since 8 was added)
        end
    end
endmodule
```

- The one line `{d0, d1, d2, d3, d4} <= {x, d0, d1, d2, d3};` moves the 5 registers one step back. Because it is `<=`, the right side is all values from before the rising edge (2-2)
- `{2'd0, d1, 2'd0}` is d1 with two zeros attached below, the same as 4 × d1. No multiplication sign is needed
- The bottom 4 bits of `sum` are not used. lint (`-Wall`) reports them as "unused bits", so that line alone is silenced
- `y` is a register too. On the rising edge (with ce at 1) after the one that took in x, the sum including that sample appears on y (**a delay of one sample**)
- Samples advance only on clocks where `ce` (clock enable) is 1. The testbench run on the PC ties `ce` to 1 for one sample per clock. On the 20K the clock stays at 27 MHz and `ce` is 1 for one clock every 40 kHz period (see "Building it on the Tang Nano 20K" below). Slowing down with an enable instead of dividing the clock is the same idea as 2-5 (why a divided clock is not used is in 2-17)

## Testbench

Put in an impulse (160 for one sample), a step (from 0 to 160) and 255 and 0 alternating, one after another, and keep the waveform.
Then put in 10 000 random samples and compare them, one clock later, with (x<sub>0</sub> + 4x<sub>1</sub> + 6x<sub>2</sub> + 4x<sub>3</sub> + x<sub>4</sub> + 8) ÷ 16 computed in integers inside the testbench. The whole of it is in `sim/07-fir-tb.v`. `ce` of `fir5` is tied to 1 (`.ce(1'b1)`).

```verilog
put(8'd160);                                  // impulse (160 for one sample only)
for (k = 0; k < 5; k = k + 1) put(8'd0);
for (k = 0; k < 6; k = k + 1) put(8'd160);    // step (from 0 to 160)
for (k = 0; k < 8; k = k + 1) put(k[0] ? 8'd0 : 8'd255);   // 255 and 0 alternating
...
h[4] = h[3]; h[3] = h[2]; h[2] = h[1]; h[1] = h[0]; h[0] = {24'd0, x};
@(posedge clk); #1;
if (k > 0 && y !== want[7:0]) ng = ng + 1;      // y is the sum up to the previous sample (one clock late)
want = (h[0] + 4 * h[1] + 6 * h[2] + 4 * h[3] + h[4] + 8) / 16;
```

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall fir5.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_fir fir5.v tb_fir.v
./obj_dir/Vtb_fir
```

lint passed with 0 warnings (Verilator 5.042). The run printed the following (only the last line of the random part).

```text
  after the rising edge at  15 us  x=160  y=  0
  after the rising edge at  25 us  x=  0  y= 10
  after the rising edge at  35 us  x=  0  y= 40
  after the rising edge at  45 us  x=  0  y= 60
  after the rising edge at  55 us  x=  0  y= 40
  after the rising edge at  65 us  x=  0  y= 10
  after the rising edge at  75 us  x=160  y=  0
  after the rising edge at  85 us  x=160  y= 10
  after the rising edge at  95 us  x=160  y= 50
  after the rising edge at 105 us  x=160  y=110
  after the rising edge at 115 us  x=160  y=150
  after the rising edge at 125 us  x=160  y=160
  after the rising edge at 135 us  x=255  y=160
  after the rising edge at 145 us  x=  0  y=166
  after the rising edge at 155 us  x=255  y=174
  after the rising edge at 165 us  x=  0  y=162
  after the rising edge at 175 us  x=255  y=138
  after the rising edge at 185 us  x=  0  y=128
  after the rising edge at 195 us  x=255  y=128
  after the rising edge at 205 us  x=  0  y=128
PASS: all 10000 random samples match the reference model
```

On each line, x is the sample taken in on that rising edge. y is the output after that rising edge (the sum of the samples up to the previous rising edge).

## Simulated waveforms

The VCD was read and drawn in the same form as a logic analyzer screen. These are simulated values, not a waveform measured on hardware.
One clock is one sample, with a rising edge every 10 µs.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/logic/07-fir.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Impulse gives 10 40 60 40 10, 255/0 gives 128
device: generic
window: 210us
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0 135us=1 140us=0 145us=1 150us=0 155us=1 160us=0 165us=1 170us=0 175us=1 180us=0 185us=1 190us=0 195us=1 200us=0 205us=1 210us=0
  X7: edges 0s=0 6us=1 16us=0 66us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  X6: edges 0s=0 126us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  X5: edges 0s=0 6us=1 16us=0 66us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  X4: edges 0s=0 126us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  X3: edges 0s=0 126us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  X2: edges 0s=0 126us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  X1: edges 0s=0 126us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  X0: edges 0s=0 126us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  Y7: edges 0s=0 115us=1
  Y6: edges 0s=0 105us=1 115us=0
  Y5: edges 0s=0 35us=1 65us=0 95us=1 115us=0 125us=1 175us=0
  Y4: edges 0s=0 45us=1 55us=0 95us=1 105us=0 115us=1 125us=0
  Y3: edges 0s=0 25us=1 75us=0 85us=1 95us=0 105us=1 115us=0 155us=1 165us=0 175us=1 185us=0
  Y2: edges 0s=0 45us=1 55us=0 105us=1 125us=0 145us=1 165us=0
  Y1: edges 0s=0 25us=1 35us=0 65us=1 75us=0 85us=1 125us=0 145us=1 185us=0
  Y0: edges 0s=0
buses:
  X: X7..X0 dec
  Y: Y7..Y0 dec
cursors: [50us, 190us]
```

</details>

## Values to check (values obtained by running the simulation)

| Input | Rising edges | Y | Calculation |
| --- | --- | --- | --- |
| impulse (160 for one sample at 15 µs) | 25, 35, 45, 55, 65 µs | 10, 40, 60, 40, 10 | 160 × (1, 4, 6, 4, 1) ÷ 16 |
| step (160 from 75 µs on) | 85, 95, 105, 115, 125 µs | 10, 50, 110, 150, 160 | 160 × (1, 5, 11, 15, 16) ÷ 16 |
| 255 and 0 alternating (from 135 µs) | 145–175 µs | 166, 174, 162, 138 | the 160 of the step is still leaving |
| (same) | from 185 µs | constant 128 | (255 × 8 + 8) ÷ 16 = 128.0 |

- At cursor X1 = 50 µs in Fig. 2, Y = 60 (the middle of the impulse, coefficient 6). At X2 = 190 µs, X swings between 0 and 255 but Y stays at 128
- From input to output: the impulse taken in at 15 µs starts coming out at 25 µs with the coefficient-1 part (10) and has finished at 65 µs (the fifth sample)
- The step output rises from 0 to 160 over 4 samples. A sharp step is turned into a gentle one shaped by the sums of the coefficients
- 255 and 0 alternating settles at 128 from 185 µs, when 5 samples of it fill the delay line. The frequency with gain 0 (f<sub>s</sub> ÷ 2) has disappeared
- The numbers in this exercise take one clock as one sample, and the 10 µs time scale was simply chosen. In the real thing, the sampling frequency sets all the frequencies in proportion

## Putting it on the FPGA

```bash
# bash on WSL2
yosys -p "read_verilog fir5.v; synth_gowin -top fir5 -json f.json; stat"
```

| Part | yosys 0.33 (`/usr/bin/yosys`) | yosys 0.70+16 (OSS CAD Suite) |
| --- | --- | --- |
| DFF (DFFRE) | 48 | 48 |
| ALU | 12 | 12 |
| LUT (LUT1–LUT4) | 133 | 205 |
| MUX2_LUT | 67 | 134 |
| Multiplier (MULT9X9 and others) | 0 | 0 |

- The 48 DFFs are the delay line, 8 bits × 5, and the 8 bits of y. `ce` goes into the enable input (CE) of the DFFs, so they become DFFRE, and the LUT and MUX counts were the same as for the form without `ce`
- The coefficients were written as shifts and additions, so no multiplier is used. Written as constant multiplications (`12'd6 * d2`) it also used 0 multipliers (in both versions; see the verification below)
- The sum of 5 numbers was built mostly from LUTs, not from a row of ALUs (two-input adders). The LUT count differs by about 1.5 times between the versions
- More taps means more numbers to multiply and add. If a coefficient cannot be written as a sum of powers of 2, use a multiplier or the iterative multiplication of 10-4
- The numbers are synthesis results, not something run on hardware

## Building it on the Tang Nano 20K — measuring the gain with the AD3

From here on, `fir5` goes onto a real FPGA: a voltage goes in, a voltage comes out, and the frequency response of the gain is measured.

- **The instrument is the AD3 Network Analyzer**. The NanoVNA (LiteVNA64, NanoVNA-H4) cannot sweep below 50 kHz.
  This circuit samples at 40 kHz, so the range of interest is 0–20 kHz, outside the NanoVNA's range.
  The AD3 Network Analyzer can sweep from low frequencies: W1 puts out a sine and it draws the amplitude ratio of 1+ (input) and 2+ (output) in dB.
  To see it on a NanoVNA, the sampling would have to go up to several MHz with a fast ADC and DAC (not covered in this exercise)
- **Sampling at 40 kHz**: 27 MHz divided by 27, 1 MHz, is the SPI CLK. One sample is read in 24 clocks, followed by one clock of rest.
  25 clocks × 1 µs = every 25 µs, that is 40 kHz. The MCP3008 runs at up to CLK 1.35 MHz and 75 ksps even at 2.7 V (datasheet), so 1 MHz and 40 ksps at 3.3 V are within range
- **Match the steps of the ADC and DAC**: the MCP3008 is 10 bits with VREF = 3.3 V. Using the upper 8 bits (B9 to B2), 1 LSB = 3.3 V ÷ 256 = 12.9 mV.
  The output of the R-2R (10 kΩ / 20 kΩ, as in 12-5) is also 3.3 V × `dac` ÷ 256, so the gain in the passband is 1 (0 dB)
- **The input is centered on 1.65 V with an amplitude of 1 V** (0.65–2.65 V). The MCP3008 input is 0 to VREF, so a DC offset (Offset) is added to W1 of the AD3 to put it in the middle

### Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/circuit/07-fir-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 MCP3008 in, fir5 on the 20K, R-2R back to a voltage
parts:
  IN: port 2.25,9
  U2: dip16 4,8 MCP3008
  VCC: vcc 6,6.5 3.3V
  C1: capacitor 7.25,6.75 7.25,7.75 0.1u
  G1: ground 7.25,9.5
  CLK: port 5.5,8
  DOUT: port 5.5,8.25
  DIN: port 5.5,8.5
  CS: port 5.5,8.75
  U1: tang-nano-20k 12,8.5 mirror
  VCC: vcc 9.25,9.5 3.3V
  G2: ground 10.75,9.75 r90
  CS: port 10.5,8.5
  DIN: port 10.5,9
  DOUT: port 10.5,10.25
  CLK: port 10.5,10.5
  RT: resistor 14,4 14,6 20k
  GT: ground 14,6
  R0: resistor 16,4 16,6 20k
  R1: resistor 18,4 18,6 20k
  R2: resistor 20,4 20,6 20k
  R3: resistor 22,4 22,6 20k
  R4: resistor 24,4 24,6 20k
  R5: resistor 26,4 26,6 20k
  R6: resistor 28,4 28,6 20k
  R7: resistor 30,4 30,6 20k
  R8: resistor 16,4 18,4 10k
  R9: resistor 18,4 20,4 10k
  R10: resistor 20,4 22,4 10k
  R11: resistor 22,4 24,4 10k
  R12: resistor 24,4 26,4 10k
  R13: resistor 26,4 28,4 10k
  R14: resistor 28,4 30,4 10k
  AD:
    type: device
    at: 33,4.5
    label: AD3
    pins: [2+, W1, 1+, 1-, 2-, GND]
  IN: port 31,6
  G3: ground 32.25,5.5
wires:
  - U2.CH7 -- 2.25,9
  - U2.VDD -- 6,7.25
  - U2.VREF -- 6,7.5
  - 6,7.5 -- 6,7.25 -- 6,6.75 -- 6,6.5
  - 6,6.75 -- 7.25,6.75
  - U2.AGND -- 7.25,7.75
  - U2.DGND -- 7.25,9
  - 7.25,7.75 -- 7.25,9 -- 7.25,9.5
  - U2.CLK -- 5.5,8
  - U2.DOUT -- 5.5,8.25
  - U2.DIN -- 5.5,8.5
  - U2.CS/SHDN -- 5.5,8.75
  - U1.3V3_25 -| 9.25,9.5
  - U1.GND26 -- 10.75,9.75
  - U1.IO48 -- 10.5,8.5
  - U1.IO49 -- 10.5,9
  - U1.IO72 -- 10.5,10.25
  - U1.IO71 -- 10.5,10.5
  - 14,4 -- 16,4
  - U1.IO77 -| 16,6
  - U1.IO27 -| 18,6
  - U1.IO28 -| 20,6
  - U1.IO25 -| 22,6
  - U1.IO26 -| 24,6
  - U1.IO29 -| 26,6
  - U1.IO30 -| 28,6
  - U1.IO31 -| 30,6
  - 30,4 -- AD.2+
  - AD.W1 -- 31.75,4.25
  - AD.1+ -- 31.75,4.5
  - 31.75,4.25 -- 31.75,6 -- 31,6
  - AD.1- -- 32.25,4.75
  - AD.2- -- 32.25,5
  - AD.GND -- 32.25,5.25
  - 32.25,4.75 -- 32.25,5.5
```

</details>

- The signal goes from left to right: W1 of the AD3 (`IN` at the lower left) → CH7 of the MCP3008 → SPI → `fir5` on the 20K → 8 pins → R-2R → 2+ of the AD3. W1 and 1+ connect through the same `IN` label
- The 4 SPI lines between the MCP3008 and the 20K (`CLK` `DOUT` `DIN` `CS`) are connected by labels with the same names.
  On the 20K side they are IO71, IO72, IO49, IO48 (positions 23, 24, 29 and 31), CLK, DOUT, DIN, CS from the bottom, upside down relative to the MCP3008.
  Wired directly they would cross, so labels are used (the wiring diagram connects them directly)
- VDD and VREF go to 3.3 V, AGND and DGND to GND. C<sub>1</sub> (0.1 µF) is the bypass capacitor near VDD
- The R-2R has the same values and form as 12-5, and the voltage at the rightmost node is V<sub>out</sub> = 3.3 V × `dac` ÷ 256. The error from the output resistance of the pins is as in the table of 12-5 (DNL 0.1–0.2 LSB)
- The resistance at the R-2R output is 10 kΩ. The first-order cutoff set by the AD3's 2+ (1 MΩ ‖ 24 pF) and the wire capacitance (about 30 pF) is the 531 kHz of 12-5 and has no effect on measurements up to 20 kHz (−0.006 dB at 20 kHz; calculated value)

#### Choosing the pins

Some pins of the 20K header are connected to parts on the board. They were checked in Sipeed's example constraint files, and the following were avoided.

| Pins | Connected to |
| --- | --- |
| 15–20 | LEDs on the board |
| 51, 54, 55, 56 | PA_EN, DIN, WS, BCK of the I2S amplifier (MAX98357A) (15-10) |
| 79 | WS2812 (15-1) |
| 80, 85 | TF card |
| 52, 53 | HDMI EDID lines (pulled up on the board) |
| 75, 76, 86 | The BL616 on the board (the programmer and USB serial chip). 75 is its boot strap (BOOT) |

- SPI uses 71, 72, 49 and 48 (header positions 23, 24, 29, 31). Sipeed's NES example uses 52, 53, 71, 72 (positions 21 to 24) for an external joystick (SPI), but 52 and 53 also reach the HDMI EDID lines (8-2), so they were avoided
- The 8 R-2R pins (25 to 31 and 77) are shared with the LCD terminals (40-pin FPC). This exercise does not connect an LCD, so they can be used
- IO75 (position 03) is wired on the board to the BL616's boot strap (BOOT), so it is not used (8-2). IO86 (position 28) and 38 (IO76) also reach the BL616
- All header pins are 3.3 V (8-25)

### Parts

| Part | Value, part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Powered from USB-C; its 3V3 pin feeds the MCP3008 |
| U2 | MCP3008-I/P (DIP16) | 1 | 10-bit 8-channel A/D converter (SPI). Only CH7 is used |
| C1 | 0.1 µF, multilayer ceramic | 1 | bypass capacitor for the MCP3008 |
| R0–R7, RT | 20 kΩ (E24), 1 %, 1/4 W | 9 | the 2R of the R-2R |
| R8–R14 | 10 kΩ (E24), 1 %, 1/4 W | 7 | the R of the R-2R |
| — | breadboard (full, 63 columns) | 1 | |
| — | jumper wires | about 25 | |
| AD | Analog Discovery 3 | 1 | Network Analyzer. W1 drives the input, 1+ reads the input, 2+ reads the output |

The power supply is **3.3 V** (the 3V3 pin of the 20K), not the book's default 5 V. 5 V into an FPGA pin destroys it (0-3).
Running the MCP3008 at 3.3 V too makes the H level of DOUT 3.3 V, so it can go straight into an FPGA pin.

### Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/breadboard/07-fir-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 Tang Nano 20K, MCP3008 and R-2R on one breadboard
board: full
parts:
  U1: tang-nano-20k @ b5
  U2: dip16 @ e26 MCP3008
  C1: capacitor b26 b28 0.1u
  R7: resistor e36 f36 20k
  R6: resistor e39 f39 20k
  R5: resistor e42 f42 20k
  R4: resistor e45 f45 20k
  R3: resistor e48 f48 20k
  R2: resistor e51 f51 20k
  R1: resistor e54 f54 20k
  R0: resistor e57 f57 20k
  RT: resistor d57 d60 20k
  R14: resistor c36 c39 10k
  R13: resistor b39 b42 10k
  R12: resistor c42 c45 10k
  R11: resistor b45 b48 10k
  R10: resistor c48 c51 10k
  R9: resistor b51 b54 10k
  R8: resistor c54 c57 10k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W1, 1+, 2+, 1-, 2-, GND]
wires:
  - a20 -- +t20 red
  - a19 -- -t19 black
  - +t26 -- a26 red
  - +t27 -- a27 red
  - -t28 -- a28 black
  - -t33 -- a33 black
  - a22 -- a29 yellow [h10, v-110, h140]
  - a21 -- a30 green [h10, v-120, h180]
  - a16 -- a31 blue [h10, v-130, h300]
  - a14 -- a32 orange [h10, v-140, h360]
  - j18 -- j36 purple [h10, v12, h350]
  - j17 -- j39 blue [h10, v19, h430]
  - j16 -- j42 green [h10, v26, h510]
  - j15 -- j45 yellow [h10, v33, h590]
  - j14 -- j48 orange [h10, v40, h670]
  - j13 -- j51 brown [h10, v47, h750]
  - j12 -- j54 gray [h10, v54, h830]
  - j9 -- j57 white [h10, v61, h950]
  - a60 -- -t60 black
  - AD.W1 -- i33 pink
  - AD.1+ -- j33 pink
  - AD.2+ -- a36 green
  - AD.1- -- -t43 black
  - AD.2- -- -t44 black
  - AD.GND -- -t45 black
```

</details>

- The 20K straddles the gap in rows b and h (`@ b5`). The upper row (b) is positions 40 to 21 from the left, and the lower row (h) is positions 01 to 20 from the left. Wires are taken from row a above b and from rows i and j below h
- The MCP3008 goes in columns 26 to 33 with its notch to the left (column 25 has to stay empty, or its body hits the 20K board). The upper row (e26 to e33) is 16 VDD, 15 VREF, 14 AGND, 13 CLK, 12 DOUT, 11 DIN, 10 CS, 9 DGND, and the lower row (f26 to f33) is CH0 to CH7
- The 4 SPI wires go from a22, a21, a16 and a14 of the 20K (positions 23, 24, 29, 31), around the outside above the board, into a29 to a32 of the MCP3008. The inner one (yellow) runs lowest and the outer one (orange) highest, so they cross neither each other nor the short power wires (columns 26 to 28 and 33)
- The input is CH7 (f33). With CH0 (f26), the AD3 wires coming from above would cross the SPI wires. W1 goes in i33 and 1+ in j33, in the CH7 column
- The R-2R is built as in 12-5, in columns 36 to 60. `dac[7]` (pin 31, h18) goes to R<sub>7</sub> in column 36, and `dac[0]` (pin 77, h9) to R<sub>0</sub> in column 57. The 8 wires are nested: the inner one (purple) runs shallowest and the outer one (white) deepest, around the lower edge of the board
- The output goes from a36 at the node of column 36 (the `dac[7]` node) to 2+ of the AD3. R<sub>T</sub> runs from the node of column 57 to column 60, and column 60 goes down to the GND rail
- Power: 3V3 of the 20K (position 25, a20) goes to the top + rail, GND (position 26, a19) to the − rail. VDD and VREF of the MCP3008 (a26, a27) come from the + rail, AGND and DGND (a28, a33) from the − rail
- Wire colors: red only for 3.3 V, black only for GND. The 8 wires to the R-2R are white, gray, brown, orange, yellow, green, blue, purple from `dac[0]` up (as in 12-5)
- The signals are at 1 MHz (the SPI CLK) or below, within the range of a breadboard (3 MHz or below)

### Verilog (the circuit on the 20K)

```verilog
// fir_top.v  Runs fir5 on the Tang Nano 20K. Reads CH7 of the MCP3008 (10-bit ADC) every 40 kHz period,
//   puts the upper 8 bits into fir5, and sends the output from 8 pins to the R-2R resistor network
//   27 MHz divided by 27, 1 MHz, is the SPI clock. One sample is 25 clocks (read in 24 clocks, 1 clock with CS high to rest)
//   = 675 clocks = 25 us = 40 kHz
module fir_top (
    input  wire       clk,         // pin 4. The board's 27 MHz
    input  wire       rst,         // pin 88. The board's push button S1 (1 when pressed)
    output reg        adc_cs_n,    // CS/SHDN of the MCP3008 (pin 10)
    output reg        adc_sclk,    // CLK of the MCP3008 (pin 13)
    output reg        adc_din,     // DIN of the MCP3008 (pin 11). From the FPGA to the ADC
    input  wire       adc_dout,    // DOUT of the MCP3008 (pin 12). From the ADC to the FPGA
    output wire [7:0] dac          // to the R-2R. dac[7] is the most significant
);
    // the 24 bits sent: 0x01 (start bit), 0xF0 (SGL/DIFF = 1, D2 D1 D0 = 111 for CH7), 0x00. Sent one at a time from the top
    localparam [23:0] CMD = 24'h01_F0_00;

    reg  [4:0] ph;       // position 0-26 within one SPI clock (CLK is 0 for 0-12, 1 for 13-26)
    reg  [4:0] slot;     // which clock 0-24 (read in 0-23, rest at 24)
    reg  [7:0] got;      // B9-B2 read (the upper 8 of the 10 bits)
    reg  [7:0] x;        // sample put into fir5
    reg        ce;       // 1 for one clock per sample

    // Values right after programming. The circuit starts here even if the reset (S1) is never pressed (2-18)
    initial begin
        ph = 5'd0; slot = 5'd0;
        adc_cs_n = 1'b1; adc_sclk = 1'b0; adc_din = 1'b0;
        got = 8'd0; x = 8'd0; ce = 1'b0;
    end

    always @(posedge clk) begin
        if (rst) begin
            ph <= 5'd0; slot <= 5'd0;
            adc_cs_n <= 1'b1; adc_sclk <= 1'b0; adc_din <= 1'b0;
            got <= 8'd0; x <= 8'd0; ce <= 1'b0;
        end else begin
            ce <= 1'b0;
            ph <= (ph == 5'd26) ? 5'd0 : ph + 5'd1;
            if (ph == 5'd26) slot <= (slot == 5'd24) ? 5'd0 : slot + 5'd1;

            if (ph == 5'd0) begin                        // lower CLK and put the next bit on DIN
                adc_sclk <= 1'b0;
                adc_cs_n <= (slot == 5'd24);             // at slot 24, raise CS and rest
                adc_din  <= (slot < 5'd24) ? CMD[5'd23 - slot] : 1'b0;
                if (slot == 5'd24) begin                 // hand the sample just read to fir5
                    x  <= got;
                    ce <= 1'b1;
                end
            end
            if (ph == 5'd13 && slot < 5'd24) begin       // raise CLK. The ADC put out DOUT on the previous falling edge
                adc_sclk <= 1'b1;
                if (slot >= 5'd14 && slot <= 5'd21)      // slots 14-21 (clocks 15-22) are B9-B2
                    got <= {got[6:0], adc_dout};
            end
        end
    end

    fir5 u_fir (.clk(clk), .rst(rst), .ce(ce), .x(x), .y(dac));
endmodule
```

- `ph` counts around 0 to 26 to make one SPI clock (1 µs). At 0 it lowers CLK and puts the next bit on DIN, and at 13 it raises CLK. The MCP3008 takes in DIN on the rising edge of CLK and puts out DOUT on the falling edge, so the FPGA reads DOUT at the rising edge (481 ns after the falling edge; t<sub>DO</sub> in the datasheet is within 200 ns even at 2.7 V)
- The order of the 24 bits is the same as [7-5](../../02-analog-discovery/07-logic/05-spi.md) of the Analog Discovery book (reading the MCP3008 with the AD3 Protocol tool; there CH0 makes the second byte 0x80, here CH7 makes it 0xF0): clock 8 is the start bit, clock 9 is SGL/DIFF, clocks 10 to 12 are the channel, clock 14 is the null bit, and clocks 15 to 24 are B9 to B0. B1 and B0 are read and dropped
- The 25th slot (`slot` = 24) raises CS and rests. CS is high for 1 µs, which meets t<sub>CSH</sub> in the datasheet (270 ns or more). At that moment the value read is handed to `x` and `ce` is 1 for one clock
- The constraint file `07-fir-top.cst`:

```text
// 07-fir-top.cst  Constraints for the Tang Nano 20K. The numbers are FPGA pin numbers (the numbers printed on the board)
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
// to the MCP3008. Header positions 23, 24, 29, 31 (52 and 53 at positions 21, 22 are the HDMI EDID lines with pull-ups, so they are avoided)
IO_LOC "adc_sclk" 71;
IO_PORT "adc_sclk" IO_TYPE=LVCMOS33;
IO_LOC "adc_dout" 72;
IO_PORT "adc_dout" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "adc_din" 49;
IO_PORT "adc_din" IO_TYPE=LVCMOS33;
IO_LOC "adc_cs_n" 48;
IO_PORT "adc_cs_n" IO_TYPE=LVCMOS33;
// to the R-2R. Pins 25-31 and 77 are shared with the LCD terminals (no LCD connected). Pin 75 (header position 03) reaches the BL616 BOOT, so it is not used
IO_LOC "dac[7]" 31;
IO_LOC "dac[6]" 30;
IO_LOC "dac[5]" 29;
IO_LOC "dac[4]" 26;
IO_LOC "dac[3]" 25;
IO_LOC "dac[2]" 28;
IO_LOC "dac[1]" 27;
IO_LOC "dac[0]" 77;
IO_PORT "dac[7]" IO_TYPE=LVCMOS33;
IO_PORT "dac[6]" IO_TYPE=LVCMOS33;
IO_PORT "dac[5]" IO_TYPE=LVCMOS33;
IO_PORT "dac[4]" IO_TYPE=LVCMOS33;
IO_PORT "dac[3]" IO_TYPE=LVCMOS33;
IO_PORT "dac[2]" IO_TYPE=LVCMOS33;
IO_PORT "dac[1]" IO_TYPE=LVCMOS33;
IO_PORT "dac[0]" IO_TYPE=LVCMOS33;
```

### Run it

```bash
# bash on WSL2
verilator --lint-only -Wall fir_top.v fir5.v
verilator --binary --timing --top-module tb_fir_sweep fir5.v fir_top.v tb_fir_sweep.v
./obj_dir/Vtb_fir_sweep
yosys -p "read_verilog fir_top.v fir5.v; synth_gowin -family gw2a -top fir_top -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=fir_top.cst --freq 27
gowin_pack -d GW2A-18C -o fir_top.fs pnr.json
openFPGALoader -b tangnano20k fir_top.fs
```

The testbench `tb_fir_sweep` (`sim/07-fir-sweep-tb.v`) connects a model that imitates the behavior of the MCP3008 to `fir_top`.
The model freezes the input voltage as 10 bits on the 13th falling edge of CLK and puts out B9 to B0 from the 14th on.
It changes the frequency of the input sine over 23 points from 100 Hz to 19.5 kHz, treats `dac` as the voltage 3.3 V × `dac` ÷ 256, and takes the component at the input frequency on every 27 MHz clock (the same quantity the Network Analyzer measures).
The results are written to `07-fir-sweep.csv` and overlaid as ○ in Fig. 5. lint gave 0 warnings, and place-and-route passed at 27 MHz (maximum 159.85 MHz; run again after moving the SPI pins off positions 21 and 22 (IO52, IO53) and adding `initial`).

### Building on the Tang Nano 9K

<details><summary>9K schematic, wiring diagram, pin table, top level and constraints, and synthesis results (Fig. 6, Fig. 7)</summary>

The 9K (8-2) is inserted across the gap in rows b and i (`@ b1`). Its board reaches about column 28, so the MCP3008 and the R-2R sit 3 columns to the right of Fig. 4 of the 20K (the MCP3008 in columns 29–36, the R-2R in columns 39–63).
The way of building, the wire colors and the AD3 connections are the same as the 20K; only the wires from the FPGA and the 2 power wires differ.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/circuit/07-fir-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 6 On the Tang Nano 9K, MCP3008 in, fir5, R-2R out
parts:
  IN: port 2.25,9
  U2: dip16 4,8 MCP3008
  VCC: vcc 6,6.5 3.3V
  C1: capacitor 7.25,6.75 7.25,7.75 0.1u
  G1: ground 7.25,9.5
  CLK: port 5.5,8
  DOUT: port 5.5,8.25
  DIN: port 5.5,8.5
  CS: port 5.5,8.75
  U1: tang-nano-9k 12,8.5 mirror
  VCC: vcc 9.25,11.25 3.3V
  G2: ground 10.75,11.24 r90
  CS: port 10.5,10.24
  DIN: port 10.5,10.49
  DOUT: port 10.5,10.74
  CLK: port 10.5,10.99
  RT: resistor 14,4 14,6 20k
  GT: ground 14,6
  R0: resistor 16,4 16,6 20k
  R1: resistor 18,4 18,6 20k
  R2: resistor 20,4 20,6 20k
  R3: resistor 22,4 22,6 20k
  R4: resistor 24,4 24,6 20k
  R5: resistor 26,4 26,6 20k
  R6: resistor 28,4 28,6 20k
  R7: resistor 30,4 30,6 20k
  R8: resistor 16,4 18,4 10k
  R9: resistor 18,4 20,4 10k
  R10: resistor 20,4 22,4 10k
  R11: resistor 22,4 24,4 10k
  R12: resistor 24,4 26,4 10k
  R13: resistor 26,4 28,4 10k
  R14: resistor 28,4 30,4 10k
  AD:
    type: device
    at: 33,4.5
    label: AD3
    pins: [2+, W1, 1+, 1-, 2-, GND]
  IN: port 31,6
  G3: ground 32.25,5.5
wires:
  - U2.CH7 -- 2.25,9
  - U2.VDD -- 6,7.25
  - U2.VREF -- 6,7.5
  - 6,7.5 -- 6,7.25 -- 6,6.75 -- 6,6.5
  - 6,6.75 -- 7.25,6.75
  - U2.AGND -- 7.25,7.75
  - U2.DGND -- 7.25,9
  - 7.25,7.75 -- 7.25,9 -- 7.25,9.5
  - U2.CLK -- 5.5,8
  - U2.DOUT -- 5.5,8.25
  - U2.DIN -- 5.5,8.5
  - U2.CS/SHDN -- 5.5,8.75
  - U1.3V3 -| 9.25,11.25
  - U1.GND |- 10.75,11.24
  - U1.IO48 |- 10.5,10.24
  - U1.IO49 |- 10.5,10.49
  - U1.IO31 |- 10.5,10.74
  - U1.IO32 |- 10.5,10.99
  - 14,4 -- 16,4
  - U1.IO40 -| 16,6
  - U1.IO35 -| 18,6
  - U1.IO41 -| 20,6
  - U1.IO42 -| 22,6
  - U1.IO51 -| 24,6
  - U1.IO53 -| 26,6
  - U1.IO54 -| 28,6
  - U1.IO55 -| 30,6
  - 30,4 -- AD.2+
  - AD.W1 -- 31.75,4.25
  - AD.1+ -- 31.75,4.5
  - 31.75,4.25 -- 31.75,6 -- 31,6
  - AD.1- -- 32.25,4.75
  - AD.2- -- 32.25,5
  - AD.GND -- 32.25,5.25
  - 32.25,4.75 -- 32.25,5.5
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/breadboard/07-fir-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 7 On the Tang Nano 9K, MCP3008 and R-2R on one board
board: full
parts:
  U1: tang-nano-9k @ b1
  U2: dip16 @ e29 MCP3008
  C1: capacitor b29 b31 0.1u
  R7: resistor e39 f39 20k
  R6: resistor e42 f42 20k
  R5: resistor e45 f45 20k
  R4: resistor e48 f48 20k
  R3: resistor e51 f51 20k
  R2: resistor e54 f54 20k
  R1: resistor e57 f57 20k
  R0: resistor e60 f60 20k
  RT: resistor d60 d63 20k
  R14: resistor c39 c42 10k
  R13: resistor b42 b45 10k
  R12: resistor c45 c48 10k
  R11: resistor b48 b51 10k
  R10: resistor c51 c54 10k
  R9: resistor b54 b57 10k
  R8: resistor c57 c60 10k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W1, 1+, 2+, 1-, 2-, GND]
wires:
  - a24 -- +t24 red
  - a23 -- -t23 black
  - +t29 -- a29 red
  - +t30 -- a30 red
  - -t31 -- a31 black
  - -t36 -- a36 black
  - a22 -- a32 yellow [h10, v-110, h190]
  - a21 -- a33 green [h10, v-120, h230]
  - a20 -- a34 blue [h10, v-130, h270]
  - a19 -- a35 orange [h10, v-140, h310]
  - j20 -- j39 purple [h10, v12, h370]
  - j19 -- j42 blue [h10, v19, h450]
  - j18 -- j45 green [h10, v26, h530]
  - j17 -- j48 yellow [h10, v33, h610]
  - j16 -- j51 orange [h10, v40, h690]
  - j15 -- j54 brown [h10, v47, h770]
  - j14 -- j57 gray [h10, v54, h850]
  - j13 -- j60 white [h10, v61, h930]
  - a63 -- -t63 black
  - AD.W1 -- i36 pink
  - AD.1+ -- j36 pink
  - AD.2+ -- a39 green
  - AD.1- -- -t46 black
  - AD.2- -- -t47 black
  - AD.GND -- -t48 black
```

</details>

| Signal | 20K pin | 20K header | 9K pin | 9K header (hole) |
| --- | --- | --- | --- | --- |
| `adc_sclk` (CLK of the MCP3008) | IO71 | position 23 | IO32 | position 27, `a22` |
| `adc_dout` (DOUT) | IO72 | position 24 | IO31 | position 28, `a21` |
| `adc_din` (DIN) | IO49 | position 29 | IO49 | position 29, `a20` |
| `adc_cs_n` (CS/SHDN) | IO48 | position 31 | IO48 | position 30, `a19` |
| `dac[0]` – `dac[3]` | IO77, IO27, IO28, IO25 | positions 05, 08–10 | IO40, IO35, IO41, IO42 | positions 13–16, `j13`–`j16` |
| `dac[4]` – `dac[7]` | IO26, IO29, IO30, IO31 | positions 11–14 | IO51, IO53, IO54, IO55 | positions 17–20, `j17`–`j20` |
| 3.3 V | 3V3 | position 25 | 3V3 | position 25, `a24` |
| GND | GND | position 26 | GND | position 26, `a23` |
| Reset | 88 (S1, 1 when pressed) | on the board | 4 (**0 when pressed**) | on the board |
| Clock (27 MHz) | 4 | on the board | 52 | on the board |

- **`IO79`–`IO86` (BANK3, header positions 40–47) in the right row of the 9K are 1.8 V** (0-3). The 3.3 V DOUT of the MCP3008 could damage them, and the R-2R output would not reach 3.3 V, so they are not used. The 4 SPI wires use positions 27–30 next to 3V3 and GND, and the 8 R-2R wires use positions 13–20; all are in the 3.3 V rows
- Positions 01–04 of the lower row (IO38, IO37, IO36, IO39) also go to the TF card of the board (Sipeed's wiki pinout), so they were avoided. The R-2R pins are the same as the 9K in 12-5
- As on the 20K, the 4 SPI wires go from the board pins (`a19`–`a22`) around above the board, nested, into `a32`–`a35` of the MCP3008. The inner one (yellow, CLK) is lowest and the outer one (orange, CS) highest. 3V3 (`a24`) and GND (`a23`) are to the right of the SPI pins, but they drop straight and short to the rails, so they do not cross the SPI wires running above
- Of the 8 R-2R wires, `dac[7]` (position 20, `j20`) goes to R<sub>7</sub> in column 39 and `dac[0]` (position 13, `j13`) to R<sub>0</sub> in column 60. The inner ones (purple) are shallow and the outer ones (white) run deeper along the lower edge of the breadboard
- R<sub>T</sub> runs from the node of column 60 to column 63 (the right end), and column 63 drops to the GND rail. The input is W1 at `i36` and 1+ at `j36` in the column of CH7 (`f36`); the output goes from `a39` at the node of column 39 to 2+
- The MCP3008 takes VDD and VREF (`a29`, `a30`) from 3V3 (position 25) through the top + rail, and AGND and DGND (`a31`, `a36`) from the − rail

The top level of the 9K wraps `fir_top` and only fixes the direction of the button (`sim/07-fir-top-9k.v`). The button of the 9K reads 0 when pressed, so it is inverted into `rst`.
The `fir_top` of the 20K takes the button (1 when pressed) into `rst` as it is, so the 20K needs no wrapper and the 9K does (the opposite of 12-5 and others).

```verilog
// 07-fir-top-9k.v  Wrapper that puts fir_top of 10-7 on the Tang Nano 9K. The button of the 9K reads 0 when pressed, so it is inverted into rst
module fir_top_9k (
    input  wire       clk,         // pin 52. The 27 MHz of the board
    input  wire       rst_n,       // pin 4. Push button of the board (0 when pressed)
    output wire       adc_cs_n,    // CS/SHDN of the MCP3008 (pin 10). IO48 (position 30)
    output wire       adc_sclk,    // CLK of the MCP3008 (pin 13). IO32 (position 27)
    output wire       adc_din,     // DIN of the MCP3008 (pin 11). IO49 (position 29)
    input  wire       adc_dout,    // DOUT of the MCP3008 (pin 12). IO31 (position 28)
    output wire [7:0] dac          // to the R-2R. Header positions 13–20 (dac[0] at position 13)
);
    fir_top u (.clk(clk), .rst(~rst_n), .adc_cs_n(adc_cs_n), .adc_sclk(adc_sclk),
               .adc_din(adc_din), .adc_dout(adc_dout), .dac(dac));
endmodule
```

Constraint file `07-fir-top-9k.cst`:

```text
// 07-fir-top-9k.cst  Constraints of the Tang Nano 9K. The numbers are FPGA pin numbers (the numbers printed on the board)
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
// To the MCP3008. Header positions 27–30 (3.3 V row)
IO_LOC "adc_sclk" 32;
IO_PORT "adc_sclk" IO_TYPE=LVCMOS33;
IO_LOC "adc_dout" 31;
IO_PORT "adc_dout" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "adc_din" 49;
IO_PORT "adc_din" IO_TYPE=LVCMOS33;
IO_LOC "adc_cs_n" 48;
IO_PORT "adc_cs_n" IO_TYPE=LVCMOS33;
// To the R-2R. Header positions 13–20 (the same pins as the 9K in 12-5)
IO_LOC "dac[7]" 55;
IO_LOC "dac[6]" 54;
IO_LOC "dac[5]" 53;
IO_LOC "dac[4]" 51;
IO_LOC "dac[3]" 42;
IO_LOC "dac[2]" 41;
IO_LOC "dac[1]" 35;
IO_LOC "dac[0]" 40;
IO_PORT "dac[7]" IO_TYPE=LVCMOS33;
IO_PORT "dac[6]" IO_TYPE=LVCMOS33;
IO_PORT "dac[5]" IO_TYPE=LVCMOS33;
IO_PORT "dac[4]" IO_TYPE=LVCMOS33;
IO_PORT "dac[3]" IO_TYPE=LVCMOS33;
IO_PORT "dac[2]" IO_TYPE=LVCMOS33;
IO_PORT "dac[1]" IO_TYPE=LVCMOS33;
IO_PORT "dac[0]" IO_TYPE=LVCMOS33;
```

The steps are the same as for the 9K in 8-4 (programming not done; yosys 0.70+16, nextpnr-himbaechel 0.11.1-63, gowin_pack).

```bash
# bash on WSL2
verilator --lint-only -Wall --top-module fir_top_9k fir_top_9k.v fir_top.v fir5.v
verilator --binary --timing --top-module tb_fir_sweep_9k tb_fir_sweep_9k.v fir_top_9k.v fir_top.v fir5.v
./obj_dir/Vtb_fir_sweep_9k
yosys -p "read_verilog fir_top_9k.v fir_top.v fir5.v; synth_gowin -top fir_top_9k -json top9k.json; stat"
nextpnr-himbaechel --json top9k.json --write pnr9k.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=fir_top_9k.cst --freq 27
gowin_pack -d GW1N-9C -o fir_top_9k.fs pnr9k.json
openFPGALoader -b tangnano9k fir_top_9k.fs
```

| What to look at | yosys 0.33 | yosys 0.70+16 |
| --- | --- | --- |
| LUT (LUT1–LUT4) | 215 (86 + 18 + 15 + 96) | 157 (11 + 23 + 14 + 109) |
| MUX2_LUT | 76 (MUX2_LUT5 53, MUX2_LUT6 18, MUX2_LUT7 5) | 88 (MUX2_LUT5 56, MUX2_LUT6 20, MUX2_LUT7 8, MUX2_LUT8 4) |
| ALU | 45 | 35 |
| FF (DFFR, DFFRE, DFFSE) | 78 (6 + 71 + 1) | 78 (6 + 71 + 1) |
| IBUF, OBUF | 3, 11 | 3, 11 |
| nextpnr LUT4 (LUT + ALU) | — | 199 / 8 640 |
| nextpnr ALU, DFF, IOB | — | 42, 78 / 6 480, 14 / 276 |
| nextpnr maximum frequency estimate | — | 94.82–102.34 MHz (PASS at 27 MHz) |

- lint gives 0 warnings (Verilator 5.053). `tb_fir_sweep_9k` (`sim/07-fir-sweep-9k-tb.v`) is `tb_fir_sweep` with `fir_top` replaced by `fir_top_9k`; it gives PASS (10 483 samples), and the gains of the 23 points are the same values as `07-fir-sweep.csv` (5 kHz −2.94 dB, 10 kHz −12.77 dB, 15 kHz −35.94 dB)
- There are 0 multipliers (MULT9X9 and others) on the 9K too. It uses about 2 % of the 8 640 LUT4s of the GW1NR-9, and fits easily, like the 20K (LUT4 182 / 20 736)
- The maximum frequency is the range over 4 runs, `--seed` 1, 2, 3 and none (98.41 MHz without a seed). `fir_top_9k.fs` is 2 069 320 bytes. Programming has **not been done**

</details>

### Instrument settings

| Instrument | Setting |
| --- | --- |
| Network Analyzer | Start 100 Hz, Stop 20 kHz, Scale **Linear** (linear horizontal axis), Steps 200 |
| (same, Wavegen) | W1, Amplitude 1 V, **Offset 1.65 V** (the middle of the MCP3008 input) |
| (same, Scope) | Reference is Channel 1 (1+ = input); view the Magnitude of Channel 2 (2+ = output) in dB. Range 5 V for both |

- The horizontal axis is linear because the FIR response depends only on f ÷ f<sub>s</sub>, and f<sub>s</sub> ÷ 8, ÷ 4 and ÷ 2 then fall at equal spacing and are easy to read (most other figures in the book use a log axis)
- Near 20 kHz the output is smaller than a few mV and is buried in noise. Increasing the number of periods measured at each point (the Periods setting of the Network Analyzer) makes it easier to read (check the name of this setting in your WaveForms version)

### Expected graph

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/graph/07-fir.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 Gain of fir5 sampled at 40 kHz, linear axis
x: Frequency Hz 100..20k
y: Gain dB -80..5
lines:
  FIR only dB: 20*log10(max(cos(pi*x/40k)^4, 100u))
  FIR and hold dB: 20*log10(max(cos(pi*x/40k)^4 * sin(pi*x/40k)/(pi*x/40k), 100u))
data: 07-fir-sweep.csv simulation
notes:
  - mark 5k
  - mark 10k
  - mark 15k
  - text below: hold = R-2R keeps the value until the next sample (zero-order hold)\n○ = values from Verilator (not measured)
```

</details>

- **FIR only** is cos<sup>4</sup>(π f ÷ f<sub>s</sub>). **FIR and hold** is that line multiplied by sin(π f ÷ f<sub>s</sub>) ÷ (π f ÷ f<sub>s</sub>).
  The R-2R holds the same voltage for 25 µs until the next sample comes (a staircase), so high frequencies drop a little more. The AD3 measures this line
- The output also contains components around 40 kHz made by the corners of the staircase (aliased images). The Network Analyzer takes only the component at the W1 frequency, so they do not appear in the figure. On an oscilloscope, the sine looks like a staircase of 25 µs steps
- The ○ points move off the line by the amount of rounding to 8 bits. Above 17 kHz the ○ points stay above the line (the rounding error makes a floor of −50 to −75 dB). On hardware the errors and noise of the ADC and the R-2R add to this

### Values to check (calculation and simulation)

| Frequency | Calculated (FIR only) | Calculated (FIR and hold) | Simulation | Hardware |
| --- | --- | --- | --- | --- |
| 1 kHz | −0.11 dB | −0.12 dB | −0.13 dB | to be measured |
| 5 kHz (f<sub>s</sub> ÷ 8) | −2.75 dB | −2.98 dB | −2.94 dB | to be measured |
| 10 kHz (f<sub>s</sub> ÷ 4) | −12.0 dB | −13.0 dB | −12.8 dB | to be measured |
| 15 kHz (3 f<sub>s</sub> ÷ 8) | −33.4 dB | −35.5 dB | −35.9 dB | to be measured |
| Frequency where it is −3 dB | 5.22 kHz | 5.03 kHz | — | to be measured |

- The markers at 5 kHz, 10 kHz and 15 kHz in Fig. 5 are three rows of the table above. −3 dB is at about 5 kHz, about 1/8 of f<sub>s</sub>
- The passband (1 kHz and below) is flat at 0 dB. The steps of the ADC and DAC are matched, so 0 dB on the gain scale means "straight through"
- Near 20 kHz the gain should drop without limit, but on hardware it stops at a floor of noise and ADC and R-2R errors. Where it stops is to be measured and written in
- After measuring, export the Network Analyzer results from WaveForms as CSV (Export), put the file next to the exercise file and add it to the `data:` of Fig. 5

## Verification by simulation

`sim/07-fir.v` (`fir5`), `sim/07-fir-tb.v` (`tb_fir`), `sim/07-fir-top.v` (`fir_top`), `sim/07-fir-top.cst` and `sim/07-fir-sweep-tb.v` (`tb_fir_sweep`) were run with Verilator 5.042, Yosys 0.33, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack (Apicula 0.35.dev3).
The wrapper, constraints and sweep of the 9K are `sim/07-fir-top-9k.v` (`fir_top_9k`), `sim/07-fir-top-9k.cst` and `sim/07-fir-sweep-9k-tb.v` (`tb_fir_sweep_9k`), run with Verilator 5.053.
In `sim/` of this exercise the 20K came first, so `07-fir-top` without a mark is the 20K and `-9k` is the 9K (the opposite of `-20k` in the exercises of Chapter 12).
After `ce` was added to `fir5`, all the items of the first half were run again.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| impulse response | 10, 40, 60, 40, 10 | same | Agrees |
| step response | 10, 50, 110, 150, 160 | same | Agrees |
| 255 and 0 alternating | 166, 174, 162, 138, then constant 128 | same | Agrees |
| 10 000 random samples | same as the reference model | PASS | Agrees |
| sequence of Y in Fig. 2 | the three rows above | same as the VCD | Agrees |
| synthesis (0.33 / 0.70+16) | the table above | same | Agrees |
| synthesis of the form written with constant `*` (0.33 / 0.70+16) | 0 multipliers | ALU 22, DFF 48 / ALU 22, DFF 48, 0 multipliers in both (`sim/07-fir-mul.v`) | Agrees |
| lint of the 20K circuit (`-Wall`) | 0 warnings | 0 | Agrees |
| SPI command and CLK count | 0x01 0xF0 0x00 (CH7), 24 CLKs | all 10 483 samples (PASS) | Agrees |
| sampling frequency | 40 kHz | 10 483 samples in 262 ms (40.0 kHz) | Agrees |
| sweep gain (○ in Fig. 5) | calculated (FIR and hold) 5 kHz −2.98 dB, 10 kHz −13.0 dB, 15 kHz −35.5 dB | −2.94, −12.8, −35.9 dB | Agrees (the difference is the rounding to 8 bits) |
| place-and-route (20K, 27 MHz) | passes | maximum 159.85 MHz (after moving the SPI pins and adding `initial`). LUT4 182, ALU 52, DFF 78, IOB 14 | Agrees |
| connections of Fig. 3 and Fig. 4 | the same | same netlist (`npm run parity`) | Agrees |
| lint of the 9K (`-Wall`, `fir_top_9k` as top level) | 0 warnings | 0 | Agrees |
| sweep of the 9K (`tb_fir_sweep_9k`) | PASS, the 23 points the same as `07-fir-sweep.csv` | the same (10 483 samples, no difference with `diff`) | Agrees |
| synthesis of the 9K (0.33 / 0.70+16) | LUT 215 / 157, ALU 45 / 35, FF 78 / 78, 0 multipliers | the same | Agrees |
| place-and-route of the 9K (27 MHz) | 94.82–102.34 MHz. LUT4 199, ALU 42, DFF 78, IOB 14 | the same (`--seed` 1, 2, 3 gave 98.78, 94.82, 102.34 MHz, no seed 98.41 MHz) | Agrees |
| `gowin_pack` of the 9K | 2 069 320 bytes | the same | Agrees |
| connections of Fig. 6 and Fig. 7 | the same | same netlist (`npm run parity`) | Agrees |

The gain table (cos<sup>4</sup>) was worked out by arithmetic, and 23 points were checked by the sweep with the MCP3008 model attached (Fig. 5). The model imitates only the CLK counting and the way B9 to B0 come out; it has no ADC error, noise or input capacitance.
There is no hardware, so programming the board, the pin positions and the numbers hardware would give have not been checked (for both the 20K and the 9K).

## Sources

Original work. The coefficients 1, 4, 6, 4, 1 are binomial coefficients (row 5 of Pascal's triangle) and are a common example of a low-pass FIR built only from integers.

See also: [FIR フィルタ (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/FIRフィルタ), [Finite impulse response (Wikipedia)](https://en.wikipedia.org/wiki/Finite_impulse_response)

- MCP3008 speed (75 ksps and CLK 1.35 MHz at 2.7 V), t<sub>DO</sub>, t<sub>CSH</sub>: Microchip's [MCP3004/3008 datasheet](https://cdn-shop.adafruit.com/datasheets/MCP3008.pdf)
- 20K header pins shared with parts on the board: the constraint files of Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) (the `.cst` of `led/blink_leds`, `audio`, `ws2812`, `rgb_lcd`, `nestang`)
- Pin order and voltage of the 20K: Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- Pin order of the 9K, the 1.8 V BANK3 (IO79–IO86), the reset button (pin 4) and the clock (pin 52): Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html) and the constraint files of [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
