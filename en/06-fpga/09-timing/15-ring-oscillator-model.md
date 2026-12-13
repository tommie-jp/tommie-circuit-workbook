---
book: fpga
chapter: 9
id: 9-15
title: A ring oscillator model — it does not oscillate in a simulation without delays
tier: 100
source: 自作
board: —
device: SIM
ja: 0c29f6b44306d05eb57ccfb17c21e0b5eb4492c8
---

# 9-15 A ring oscillator model — it does not oscillate in a simulation without delays

This exercise has no wiring diagram and no Analog Discovery 3 figure. It is a PC simulation only, so there is nothing to build.

In 9-4 you measured the delay of one inverter stage inside the FPGA with a ring oscillator, an odd number of inverters in a ring.
In this exercise the same ring goes into a PC simulation. In Verilator, which has no delays, the ring does not oscillate;
as a **model** with a delay added to each stage with `#`, it oscillates, and the period follows the formula (period = 2 × N × t<sub>pd</sub>).
The model's delay is an assumed value chosen by you, and **it says nothing about the delays of a real FPGA.**

## It does not oscillate in a simulation without delays

Run the ring of 9-4 (`top_ring`) in Verilator, which has no delays, and it stops with the following error.

```text
%Error: tb_ring_nodelay.v:1: Active region did not converge after 100 tries
Aborting...
```

The moment `en` becomes 1, the ring's values keep inverting without time advancing. Verilator gives up after 100 tries.
**Signals in the simulation have zero delay, so the ring cannot be said to have "run".**
The ring frequency is set by the delays of the real LUTs and routing.

## A model with delays

As a **model** with a delay added to each stage with `#`, the ring runs. But this is a delay you chose yourself, not the FPGA's delay.
Here one stage is set to 0.5 ns. This 0.5 ns is a number put in to make the model run and has nothing to do with the real value.

```verilog
// ring_model.v  A "model" of a ring oscillator. Each inverter stage is given a delay of tpd with # (not the real delay)
module ring_model #(
    parameter N = 5,
    parameter real TPD = 0.5     // delay of one stage (ns). A value chosen for the model
) (
    input  wire en,
    output wire y
);
    wire [N-1:0] w;

    assign #(TPD) w[0] = ~(w[N-1] & en);

    genvar i;
    generate
        for (i = 1; i < N; i = i + 1) begin : stage
            assign #(TPD) w[i] = ~w[i-1];
        end
    endgenerate

    assign y = w[N-1];
endmodule
```

```verilog
// tb_ring_model.v  A model with delays added with #. With 3, 5, 7, 9 stages, check whether the period is 2 x stages x delay
module tb_ring_model;
    localparam real TPD = 0.5;    // delay of one stage (ns). A value chosen for the model, not the real value

    reg  en = 0;
    wire y3, y5, y7, y9;
    real t_prev3 = 0, t_last3 = 0, t_prev5 = 0, t_last5 = 0;
    real t_prev7 = 0, t_last7 = 0, t_prev9 = 0, t_last9 = 0;

    ring_model #(.N(3), .TPD(TPD)) u3 (.en(en), .y(y3));
    ring_model #(.N(5), .TPD(TPD)) u5 (.en(en), .y(y5));
    ring_model #(.N(7), .TPD(TPD)) u7 (.en(en), .y(y7));
    ring_model #(.N(9), .TPD(TPD)) u9 (.en(en), .y(y9));

    always @(posedge y3) begin t_prev3 = t_last3; t_last3 = $realtime; end
    always @(posedge y5) begin t_prev5 = t_last5; t_last5 = $realtime; end
    always @(posedge y7) begin t_prev7 = t_last7; t_last7 = $realtime; end
    always @(posedge y9) begin t_prev9 = t_last9; t_last9 = $realtime; end

    initial begin
        $dumpfile("ring_model.vcd");
        $dumpvars(0, tb_ring_model.u5);
        #10 en = 1;               // allow oscillation at 10 ns
        #200;
        $display("N = 3: period %0.3f ns (2 x N x TPD = %0.3f ns)", t_last3 - t_prev3, 2.0 * 3 * TPD);
        $display("N = 5: period %0.3f ns (2 x N x TPD = %0.3f ns)", t_last5 - t_prev5, 2.0 * 5 * TPD);
        $display("N = 7: period %0.3f ns (2 x N x TPD = %0.3f ns)", t_last7 - t_prev7, 2.0 * 7 * TPD);
        $display("N = 9: period %0.3f ns (2 x N x TPD = %0.3f ns)", t_last9 - t_prev9, 2.0 * 9 * TPD);
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --lint-only --timing -Wall ring_model.v
verilator --timescale 1ns/1ps --binary --timing --trace --top-module tb_ring_model ring_model.v tb_ring_model.v
./obj_dir/Vtb_ring_model
```

Lint of `ring_model.v` passed with 0 warnings. The result of running it is as follows.

```text
N = 3: period 3.000 ns (2 x N x TPD = 3.000 ns)
N = 5: period 5.000 ns (2 x N x TPD = 5.000 ns)
N = 7: period 7.000 ns (2 x N x TPD = 7.000 ns)
N = 9: period 9.000 ns (2 x N x TPD = 9.000 ns)
```

The model's period agreed with `2 × N × TPD`. The model only checked the formula; it says nothing about the real delays.
Fig. 1 shows the output of each stage of the N = 5 model. After `en` becomes 1 at 10 ns of model time, the change travels around the ring, shifted 0.5 ns per stage.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/logic/15-ring-oscillator-model.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 Model (TPD 0.5 ns, N = 5), period 5 ns
device: generic
time: 4ns/div
start: 10ns
signals:
  EN: edges 0s=1
  W0: edges 0s=1 10.5ns=0 13ns=1 15.5ns=0 18ns=1 20.5ns=0 23ns=1 25.5ns=0 28ns=1 30.5ns=0 33ns=1 35.5ns=0 38ns=1 40.5ns=0 43ns=1 45.5ns=0 48ns=1
  W1: edges 0s=0 11ns=1 13.5ns=0 16ns=1 18.5ns=0 21ns=1 23.5ns=0 26ns=1 28.5ns=0 31ns=1 33.5ns=0 36ns=1 38.5ns=0 41ns=1 43.5ns=0 46ns=1 48.5ns=0
  W2: edges 0s=1 11.5ns=0 14ns=1 16.5ns=0 19ns=1 21.5ns=0 24ns=1 26.5ns=0 29ns=1 31.5ns=0 34ns=1 36.5ns=0 39ns=1 41.5ns=0 44ns=1 46.5ns=0 49ns=1
  W3: edges 0s=0 12ns=1 14.5ns=0 17ns=1 19.5ns=0 22ns=1 24.5ns=0 27ns=1 29.5ns=0 32ns=1 34.5ns=0 37ns=1 39.5ns=0 42ns=1 44.5ns=0 47ns=1 49.5ns=0
  W4: edges 0s=1 12.5ns=0 15ns=1 17.5ns=0 20ns=1 22.5ns=0 25ns=1 27.5ns=0 30ns=1 32.5ns=0 35ns=1 37.5ns=0 40ns=1 42.5ns=0 45ns=1 47.5ns=0 50ns=1
cursors: [12.6ns, 17.6ns]
```

</details>

W0–W4 are the outputs of the stages (W0 is the NAND, W4 the last inverter). Cursors X1 = 12.6 ns and X2 = 17.6 ns are 2 falling edges of W4;
ΔX (Δ, delta) = 5.00 ns and 1/ΔX = 200 MHz. This agrees with `2 × 5 × 0.5 ns = 5 ns`. **These are model values, not FPGA values.**

## Values to check

Simulation values. The real delay is measured in 9-4.

| Item | Value | Where it came from |
| --- | --- | --- |
| Ring without delays (`top_ring`) | stops with `Active region did not converge after 100 tries` | Verilator 5.042 |
| Model period (0.5 ns per stage, N = 3, 5, 7, 9) | 3.000, 5.000, 7.000, 9.000 ns | simulation values |
| ΔX of Fig. 1 (N = 5) | 5.00 ns (1/ΔX = 200 MHz) | simulation value |
| Period by the formula 2 × N × TPD | 3, 5, 7, 9 ns | calculated values |

## Verification by simulation

`ring_model.v` and `tb_ring_model.v` of the text were extracted and run again with Verilator 5.042.
The files are `sim/04-ring-oscillator-model.v` `sim/04-ring-oscillator-model-tb.v`.
For the run where the ring without delays stops, `sim/04-ring-oscillator-nodelay-tb.v` was written; it only gives `en` to the top level `top_ring` of 9-4.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`ring_model.v`, `--timing -Wall`) | 0 warnings | 0 | Agrees |
| run of the ring without delays | Active region did not converge after 100 tries | stopped with the same error | Agrees |
| model period N = 3, 5, 7, 9 | 3.000, 5.000, 7.000, 9.000 ns | the same | Agrees |
| waveform of the N = 5 model (Fig. 1) | en = 1 at 10 ns. W4 falls at 12.5 ns, period 5 ns | the same (W0 goes to 0 at 10.5 ns, W4 to 0 at 12.5 ns and to 1 at 15 ns) | Agrees |

Numbers not checked: the real delay of one stage (needs hardware; measured in 9-4).

## Sources

Original work.

- Measuring delay with a ring oscillator is the standard method for CMOS circuits. This exercise checks the formula (period = 2 × N × t<sub>pd</sub>)
  with a simulation model
- Verilator's `--timing` and `#` delays: [the Verilator manual](https://www.verilator.org/guide/latest/)
