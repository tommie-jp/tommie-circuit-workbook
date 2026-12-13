---
book: fpga
chapter: 10
id: 10-10
title: A PWM DAC and its distortion
tier: 200
source: 自作
board: BB
device: FPGA
ja: 74577aba5408d409e054b06512a463f24db4965c
---

# 10-10 A PWM DAC and its distortion

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog was run for 0.2 seconds in Verilator, and the resulting bit stream was passed through an RC and an FFT in Python.
> Synthesis, place-and-route and bitstream generation were run on a local PC. Programming the board and measuring with the AD3 were not done.
> The "Values to check" are simulation and calculated values, not measured values.

Instead of the 1-bit ΔΣ of 10-9, a 1 kHz sine is produced with **PWM** (pulse width modulation, 2-11).
The length of the 1 within each period is varied in proportion to the sine value. The average voltage follows the same formula as ΔΣ (3.3 V × the fraction of ones),
yet after the same RC, much larger **distortion** (harmonics at 2 kHz and 3 kHz) and **ripple** at the PWM period remain.
In this exercise only the Verilog is changed to PWM, with the circuit of 10-9 unchanged, and 8-bit and 6-bit PWM are compared with ΔΣ in numbers.

The wiring diagram, the schematic and the AD3 connections are the same as in 10-9 (this exercise reuses the board of the previous exercise and changes only the Verilog). See Fig. 2 and Fig. 3 of 10-9.
The pins are also the same: `out_rc` (IO69) goes to R<sub>1</sub> = 10 kΩ and C<sub>1</sub> = 10 nF, and the same bit goes from `out_la` (IO68) to DIO0 of Logic.

## Overview

- **PWM DAC**: a counter `cnt` (BITS bits) counts in 3 MHz ticks, and the output is 1 only while `cnt` is less than `duty`.
  At the end of each period (2<sup>BITS</sup> ticks), `duty` is set again from the upper BITS bits of the sine table value
- **Trade between period and resolution**: the tick is fixed at 3 MHz (the 3 MHz rule of the breadboard, 8-13), so more bits make the period longer

| BITS | Steps | PWM period | PWM frequency (ripple frequency) | Updates per period of 1 kHz |
| --- | --- | --- | --- | --- |
| 8 | 256 | 85.33 µs | 11.72 kHz | 11.7 |
| 6 | 64 | 21.33 µs | 46.88 kHz | 46.9 |
| (ΔΣ, 10-9) | 256 | — | the noise spreads up to 1.5 MHz | every tick |

- **Ripple**: the RC (f<sub>c</sub> = 1.59 kHz) reduces 11.72 kHz only to 1/7.4 (−17.4 dB). A first-order RC reduces by only 1/10 at ten times the frequency, so
  either keep the PWM frequency well away from the signal or stack RC stages. ΔΣ mixes ones and zeros finely, so most of the switching energy lies above 100 kHz and the same RC reduces it enough
- **Distortion**: this PWM sets `duty` at the start of the period and outputs 1 from the start. As the width grows, the middle of the 1 (the centroid of the pulse) moves later.
  How far it moves in time depends on the sine value, so components at twice and three times the frequency (harmonics) appear. The shift is proportional to the PWM period, so **making the PWM frequency 4 times higher brings the second harmonic down to about 1/4 (−12 dB)** (the difference between 8 bits and 6 bits in the table below)
- **Quantization**: 6 bits give only 64 steps, so the sine cannot be produced finely. The lower 2 bits of the table value are discarded (truncation), so the average voltage also drops by 3.3 V × 1.5 ÷ 256 = 19 mV

## Verilog

```verilog
// pwmdac.v  PWM DAC. Same pins, same 3 MHz tick and same 1 kHz sine as dsdac of 10-9,
//   but outputs PWM instead of delta-sigma. One period of BITS-bit PWM is 2^BITS ticks (11.72 kHz at 8 bits, 46.88 kHz at 6 bits)
module pwmdac #(
    parameter        BITS = 8,          // PWM resolution (1-8)
    parameter [23:0] FTW  = 24'd5592    // 999.93 Hz (same as 10-9)
) (
    input      clk,                     // pin 52. 27 MHz
    input      rst_n,                   // pin 4
    output reg out_rc,                  // IO69. To the RC
    output reg out_la,                  // IO68. The same bit to Logic
    output     sync                     // IO57
);
    reg [3:0]      div;
    wire           ce = (div == 4'd0);  // 3 MHz tick
    reg [23:0]     phase;
    reg [7:0]      sine [0:255];
    reg [BITS-1:0] cnt;                 // counts the PWM period
    reg [BITS-1:0] duty;                // number of ticks of 1 in this period

    initial $readmemh("sine256.hex", sine);

    always @(posedge clk)
        if (!rst_n) begin
            div <= 4'd0; phase <= 24'd0; cnt <= {BITS{1'b0}}; duty <= {BITS{1'b0}};
            out_rc <= 1'b0; out_la <= 1'b0;
        end else begin
            div <= (div == 4'd8) ? 4'd0 : div + 4'd1;
            if (ce) begin
                phase <= phase + FTW;
                cnt   <= cnt + 1'b1;
                if (cnt == {BITS{1'b1}})                        // at the end of the period, set the width of the next one
                    duty <= sine[phase[23:16]][7 -: BITS];      // upper BITS bits of the table value
                out_rc <= (cnt < duty);                         // 1 for duty ticks from the start of the period
                out_la <= (cnt < duty);
            end
        end

    assign sync = ~phase[23];
endmodule
```

- The port names, pins, constraints file (sim/09-delta-sigma.cst) and table (sim/09-delta-sigma-sine.hex) are the same as `dsdac` of 10-9. Only the bitstream programmed into the board changes
- When `duty` is 255, the 1 lasts 255 ticks and a 0 of one tick (333 ns) remains. As long as `duty` is held in 8 bits, the output is never 1 all the time
- In the first period after reset, `duty` = 0, so the output stays 0 (Fig. 1)

## Run it (simulation)

The testbench (sim/10-pwm-dac-tb.v) has the same form as `tb_ds` of 10-9 and writes the bit of each tick to `pwm_bits.txt`. BITS is changed with `-GBITS=6`.
The FFT used sim/09-delta-sigma-fft.py of 10-9 with the same RC (10 kΩ, 10 nF).

```bash
# bash on WSL2
verilator --lint-only -Wall pwmdac.v
verilator --lint-only -Wall -GBITS=6 pwmdac.v
verilator --binary --timing --top-module tb_pwm -GBITS=8 pwmdac.v tb_pwm.v
./obj_dir/Vtb_pwm && python3 ds_rc_fft.py pwm_bits.txt
```

Both lints gave 0 warnings (Verilator 5.042). The 8-bit result is as follows.

```text
of 600000 bits, 298744 are 1 (mean 0.4979)
fo 999.93 Hz amp 1.3792 Vp = 12.79 dBm, mean 1.6437 V
 h2 133.5842 mV -20.3 dBc -7.5 dBm
 h3 19.2639 mV -37.1 dBc -24.3 dBm
 h4 3.5556 mV -51.8 dBc -39.0 dBm
 h5 0.5591 mV -67.8 dBc -55.1 dBm
 other max 0-20000: 11720 Hz -23.0 dBc -10.2 dBm
 other max 20000-100000: 23440 Hz -34.2 dBc -21.4 dBm
 other max 100000-1.5e+06: 105470 Hz -59.0 dBc -46.2 dBm
 fit amp 1.3793 V, resid rms 160.02 mV, resid pp 889.8 mV, SNR 15.7 dB
```

With 6 bits (`-GBITS=6`), the fraction of ones was 0.4922, the second harmonic −32.2 dBc, the third −58.3 dBc, −36.3 dBc at 46.87 kHz, and the SNR 27.9 dB.

## Comparing the three

Values compared with the same RC (10 kΩ, 10 nF), the same 1 kHz sine and the same 3 MHz tick (simulation + RC calculation).

| Method | 1 kHz amplitude | 2nd | 3rd | Largest ripple line | Residual after subtracting the sine | SNR |
| --- | --- | --- | --- | --- | --- | --- |
| PWM 8 bits | 1.379 V<sub>p</sub> | **−20.3 dBc** | −37.1 dBc | −23.0 dBc at 11.72 kHz | 160 mV<sub>rms</sub>, 890 mVpp | 15.7 dB |
| PWM 6 bits | 1.390 V<sub>p</sub> | −32.2 dBc | −58.3 dBc | −36.3 dBc at 46.87 kHz | 39.8 mV<sub>rms</sub>, 217 mVpp | 27.9 dB |
| ΔΣ (10-9) | 1.392 V<sub>p</sub> | −86.8 dBc | −68.0 dBc | −77.7 dBc at 8.29 kHz | 3.20 mV<sub>rms</sub>, 14.1 mVpp | 49.8 dB |

- With 8-bit PWM the second harmonic is as large as 1/10 (−20 dB) of the fundamental. Even with the same average, the waveform departs far from a sine
- Going to 6 bits and making the PWM frequency 4 times higher reduced the second harmonic by 12 dB (as expected under "Distortion" above). The ripple also fell, but the steps became coarser, 64 of them
- ΔΣ has small distortion and small ripple. Its SNR is close to the limit set by the 8-bit quantization of the table (49.9 dB)
- There are other ways to improve PWM: two RC stages, putting the pulse in the middle of the period (moving both edges), a faster tick (off the breadboard). They are not tried in this exercise

## Expected Logic screen

The transitions that the testbench printed as clock numbers were converted to time at 1 clock = 1/27 µs and drawn (8 bits; not measured values).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/logic/10-pwm-dac.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 0 for the first period, then 190, 238, 255 ticks wide
device: ad3
time: 33us/div
sample: 20MHz
signals:
  PWM: dio0 edges 0s=0 85.37us=1 148.704us=0 170.704us=1 250.037us=0 256.037us=1
  SYNC: dio1 high
cursors: [85.37us, 148.704us]
```

</details>

- From X1 = 85.37 µs (start of the second period) to X2 = 148.70 µs (end of the width), ΔX = 63.33 µs, which is 190 ticks (× 333 ns).
  The value 190 at table address 21, looked up with the phase at the end of the first period (tick 255), became the width as it is
- The third period is 238 ticks and the fourth 255 ticks (0 for only 333 ns at the end). The nearer the top of the sine, the wider the pulse

## Expected Spectrum screen

The five largest lines of the FFT of the 8-bit PWM are drawn (calculated values). DC (1.64 V) and small lines are not drawn.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/spectrum/10-pwm-dac.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 2 8-bit PWM. 2 kHz 20 dB down, ripple at 11.72 kHz
device: ad3
sweep: 0-20kHz
samples: 8192
window: flattop
unit: dBm
signal:
  - sine 999.93Hz 1.3792V
  - sine 1999.9Hz 133.58mV
  - sine 2999.8Hz 19.264mV
  - sine 3999.7Hz 3.5556mV
  - sine 11720Hz -10.2dBm
markers: [1kHz, 2kHz, 3kHz, 11.72kHz]
```

</details>

## Values to check

Simulation and calculated values. Not measured on hardware.

| Item | Value to check (8 bits) | 6 bits | Measured value |
| --- | --- | --- | --- |
| 1 kHz amplitude | 1.379 V<sub>p</sub> (12.79 dBm) | 1.390 V<sub>p</sub> (12.86 dBm) | measure and write it in |
| 2 kHz (2nd) | −20.3 dBc (−7.5 dBm) | −32.2 dBc (−19.4 dBm) | measure and write it in |
| 3 kHz (3rd) | −37.1 dBc (−24.3 dBm) | −58.3 dBc (−45.5 dBm) | measure and write it in |
| ripple line | −10.2 dBm at 11.72 kHz | −23.5 dBm at 46.87 kHz | measure and write it in |
| average of the RC output | 1.644 V | 1.625 V | measure and write it in |
| PWM period (Logic) | 85.33 µs | 21.33 µs | measure and write it in |

To see the 46.87 kHz line with Spectrum on the AD3, widen the range to 0–100 kHz. With Scope at 200 µs/div, the 8-bit ripple (about 0.9 Vpp) should be clearly visible on top of the sine.

## Synthesis and place-and-route

With the same constraints file as 10-9, the same three steps as in 8-4 were run (`BITS` = 8; programming the board was not done).

| What to look at | yosys 0.33 | yosys 0.70+16 |
| --- | --- | --- |
| nextpnr LUT4, ALU, DFF | 197, 48, 42 | 174, 48, 42 |
| nextpnr maximum frequency estimate | 166.97 MHz (PASS at 27 MHz) | 229.78 MHz (PASS at 27 MHz) |

BSRAM and multipliers (DSP) are 0 in both versions. `gowin_pack` wrote the `.fs` without errors.

## Verification by simulation

sim/10-pwm-dac.v (`pwmdac`) and sim/10-pwm-dac-tb.v (`tb_pwm`), together with sim/09-delta-sigma-sine.hex, sim/09-delta-sigma.cst and sim/09-delta-sigma-fft.py of 10-9,
were run with Verilator 5.042, Python 3 (NumPy), Yosys 0.33, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, BITS = 8 and 6) | 0 warnings | 0 | Agrees |
| fraction of ones | 0.4979 (8 bits), 0.4922 (6 bits) | same | Agrees |
| amplitude, harmonics, ripple and SNR after the RC | the table in "Comparing the three" above | same as the output of `09-delta-sigma-fft.py` | Agrees |
| widths in Fig. 1 | 190, 238, 255 ticks | same as the clock-number differences ÷ 9 (1 710, 2 142, 2 295 clocks) | Agrees |
| synthesis and place-and-route | the table above | same | Agrees |

"Making the PWM frequency 4 times higher brings the second harmonic down to about 1/4" was checked only at two points, 8 bits and 6 bits (−20.3 dBc and −32.2 dBc, a difference of 11.9 dB), and was not derived from a formula.
The RC is an ideal first-order model; the output resistance of the pin and the difference between the H and L voltages are not included. There is no hardware, so numbers that would come from hardware are not verified.

## Sources

Original work. The form that outputs the width from the start of the PWM period (moving only one edge) is the same as the PWM of 2-11.

See also: [Pulse-width modulation (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/パルス幅変調), [Pulse-width modulation (Wikipedia)](https://en.wikipedia.org/wiki/Pulse-width_modulation)
