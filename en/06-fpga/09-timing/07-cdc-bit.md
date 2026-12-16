---
book: fpga
chapter: 9
id: 9-7
title: One bit crossing clocks
tier: 200
source: 自作
board: —
device: FPGA
ja: f71fd6a8ccb244d73e1387b8d610b1afefdadb81
---

# 9-7 One bit crossing clocks

> [!WARNING]
> **The numbers in this exercise come from simulation and from place-and-route (nextpnr) on a PC. Nothing was run on hardware.**
> Synthesis, place-and-route and bitstream generation were run on a local PC. Nothing was programmed.

In 9-2 you received an **outside** signal unrelated to the clock with 2 FF stages. **Inside** an FPGA, too, there can be 2 or more clocks
(another frequency made by a PLL, a clock coming from outside, 8-10). When an FF on one clock (B) receives the output of an FF running on the other clock (A),
that signal is, as seen from B, "a signal that changes unrelated to the clock". This is called **crossing clocks** (clock domain crossing, CDC).

How to cross with 1 bit splits into 2 cases by the shape of the signal.

- **Level** (a signal that holds the same value for a while: a switch, a "busy" flag): as in 9-2, receive it with 2 stages on the B side
- **Pulse** (a signal that is 1 for just 1 clock of A: a notice that "one has arrived"): received as it is with 2 stages, **it vanishes unless a B rising edge falls inside the pulse**

In this exercise you build the **toggle method**, which passes pulses reliably, and compare the number that arrive with receiving the pulse as it is.
This exercise builds nothing (it reads simulation and synthesis reports), so it has no wiring diagram, no Analog Discovery 3 figure and no AD3 `logic` figure.

## Overview

- A is 27 MHz (period 37.04 ns), and B is 10.125 MHz (period 98.77 ns), made by the PLL of 8-10. B is slower
- A 1-clock pulse of A (37 ns wide) is shorter than the period of B (98.8 ns). The fraction of B rising edges that fall inside the pulse is 37.04 ÷ 98.77 ≈ 38 % (rough guide)
- **Toggle method**: on the A side, one bit (`tog_a`) is inverted each time a pulse arrives. The inverted value is a **level** that lasts until the next pulse,
  so it does not vanish when received with 2 stages on the B side. The B side compares stages 2 and 3, and if they differ it decides "one has arrived"
- The toggle method also has a limit. **Before the next pulse, B needs time to see the inversion through**. If the interval is shorter than one period of B, 2 inversions fit into a single
  capture by B, cancel each other and vanish. The rough guide is 2 periods of B or more (checked in the simulation below)
- To send pulses closer together, or to send values with them, use a procedure that waits for an acknowledgment (handshake) or an asynchronous FIFO (9-8)

## Logic diagram

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/circuit/07-cdc-bit.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Toggle method, flip on A, sync the level on B
parts:
  PA: port 1,4.25 in
  X1: xor 4,4
  U1:
    type: ic3
    at: 7,4
    label: tog_a
    pins: [D, CLK, Q]
  U2:
    type: ic3
    at: 12,4
    label: s_b0
    pins: [D, CLK, Q]
  U3:
    type: ic3
    at: 16,4
    label: s_b1
    pins: [D, CLK, Q]
  U4:
    type: ic3
    at: 20,4
    label: s_b2
    pins: [D, CLK, Q]
  X2: xor 24,5
  PB: port 26,5 out
  CLKA: port 1,7 in
  CLKB: port 1,8 in
wires:
  - X1.b -| 1,4.25
  - X1.out -- U1.D
  - U1.Q -- 9,4
  - 9,4 -- 9,2 -- 2.5,2
  - 2.5,2 |- X1.a
  - 9,4 -- U2.D
  - U2.Q -- U3.D
  - U3.Q -- 18,4
  - 18,4 -- U4.D
  - 18,4 -- 18,2.5 -- 22.5,2.5
  - 22.5,2.5 |- X2.a
  - U4.Q -- 21.6,4
  - 21.6,4 |- X2.b
  - X2.out -- 26,5
  - 1,7 -- 7,7 -- U1.CLK
  - 1,8 -- 20,8 -- U4.CLK
  - 12,8 -- U2.CLK
  - 16,8 -- U3.CLK
notes:
  - text 5,9 center: clock A (27 MHz) side
  - text 16,9 center: clock B (10.125 MHz) side
style:
  pitch: 1.2
```

</details>

The `tog_a` FF and the XOR (X1) run on clock A, and `s_b0`–`s_b2` run on clock B. Only one line crosses: from `tog_a` to `s_b0`.
`s_b0` is the first stage of 9-2 and may hesitate. The internal logic uses `s_b1` and later.

## Verilog

```verilog
// pulse_sync.v  Passes a 1-clock pulse of clock A as a 1-clock pulse of clock B (toggle method)
module pulse_sync (
    input  wire clk_a,
    input  wire pulse_a,      // 1-clock pulse of A
    input  wire clk_b,
    output wire pulse_b       // 1-clock pulse of B
);
    reg       tog_a;          // A side: inverted on each pulse
    reg [2:0] s_b;            // B side: received with 2 stages, the 3rd stage remembers the previous value

    initial begin
        tog_a = 1'b0;
        s_b   = 3'b000;
    end

    always @(posedge clk_a)
        if (pulse_a) tog_a <= ~tog_a;

    always @(posedge clk_b)
        s_b <= {s_b[1:0], tog_a};

    assign pulse_b = s_b[2] ^ s_b[1];
endmodule
```

The bad example for comparison, `naive_sync`, receives `pulse_a` as it is with 3 FF stages and outputs a pulse when stage 2 is 1 and stage 3 is 0
(the rising-edge detection of 2-10). The full text is in `sim/07-cdc-bit.v`.

## Testbench

`sim/07-cdc-bit-tb.v`. It sets `pulse_a` to 1 for just 1 clock, 1 ns after a rising edge of A. With 3 intervals, 10, 6 and 2 clocks, it sends 20 pulses each
and counts how many times `pulse_b` was 1 at a rising edge of B. The phase of B is offset 5 ns from A (an assumed value).

```bash
# bash on WSL2
iverilog -g2012 -Wall -o cdc1.out pulse_sync.v tb_cdc1.v
vvp -n cdc1.out
```

```text
20 pulses every 10 clocks: toggle 20, as is 10
20 pulses every  6 clocks: toggle 20, as is 10
20 pulses every  2 clocks: toggle 10, as is 6
```

## Simulated waveforms

Drawn from the VCD (simulation values). The first 4 pulses sent every 10 clocks.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/logic/07-cdc-bit.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 P_TOG gets 4 of 4, P_NAIVE only 1st, 4th
device: generic
time: 140ns/div
signals:
  CLK_A:   pattern 01 bit 18.5185ns repeat
  CLK_B:   pattern 01 bit 49.3827ns from 5ns repeat
  PULSE_A: edges 0s=0 19.519ns=1 56.557ns=0 389.899ns=1 426.937ns=0 760.279ns=1 797.317ns=0 1130.659ns=1 1167.697ns=0
  TOG_A:   edges 0s=0 55.557ns=1 425.937ns=0 796.317ns=1 1166.697ns=0
  P_TOG:   edges 0s=0 251.915ns=1 350.681ns=0 548.213ns=1 646.979ns=0 943.277ns=1 1042.043ns=0 1338.341ns=1
  P_NAIVE: edges 0s=0 153.149ns=1 251.915ns=0 1239.575ns=1 1338.341ns=0
cursors: [620ns, 1020ns]
```

</details>

## Values to check (values obtained by running the simulation)

| Pulse interval | Arrived with the toggle method | Arrived when received as is | What happened |
| --- | --- | --- | --- |
| 10 clocks (370 ns, 3.75 periods of B) | 20 / 20 | 10 / 20 | received as is, the half where no B rising edge fell inside the pulse vanished |
| 6 clocks (222 ns, 2.25 periods of B) | 20 / 20 | 10 / 20 | (same) |
| 2 clocks (74 ns, 0.75 periods of B) | **10 / 20** | 6 / 20 | even with the toggle method, 2 inversions fell within one period of B and cancelled each other |

- In Fig. 2, pulse 1 (19.5–56.6 ns) contains the B rising edge at 54.4 ns and pulse 4 (1130.7–1167.7 ns) contains 1140.8 ns, so they arrived even when received as is.
  Pulses 2 (389.9–426.9 ns) and 3 (760.3–797.3 ns) fell between B rising edges and vanished
- At cursor X1 = 620 ns, P_TOG = 1 (pulse 2) and P_NAIVE = 0; at X2 = 1020 ns, P_TOG = 1 (pulse 3) and P_NAIVE = 0
- The delay of the toggle method for pulse 1 is from 19.5 ns of `pulse_a` to 251.9 ns of `P_TOG`, 232.4 ns (2.35 periods of B). It takes 2–3 periods of B
- The fraction that arrived when received as is (10 / 20 = 50 %) differs from the rough guide of 38 %. 20 pulses are few, and the ratio of the sending interval to the period of B (370 ÷ 98.77) biases which pulses are hit.
  Do not read it as a probability

## Synthesis and place-and-route

The top level `top_cdc1` (`sim/07-cdc-bit-top.v`) makes a pulse every 10 clocks at 27 MHz and receives and counts it in the 2 ways on the 10.125 MHz of the PLL (`sim/07-cdc-bit-pll10.v`,
the output of `gowin_pll -d "GW1NR-9 C6/I5" -i 27 -o 10` as it is).
It went through Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29) from the OSS CAD Suite (`--freq 27`, constraints in `sim/07-cdc-bit.cst`).

```text
(estimate right after placement)
Info: Estimated post-place max frequency for clock        'clk_b': 311.92 MHz (PASS at 27.00 MHz)
Info: Estimated post-place max frequency for clock 'pll.clock_in': 375.38 MHz (PASS at 27.00 MHz)
Info: Estimated post-place max delay posedge pll.clock_in -> posedge clk_b: 0.86 ns
(final estimate, after routing)
Info: Max frequency for clock        'clk_b': 266.45 MHz (PASS at 27.00 MHz)
Info: Max frequency for clock 'pll.clock_in': 248.69 MHz (PASS at 27.00 MHz)
Info: Max delay posedge pll.clock_in -> posedge clk_b: 1.92 ns
```

- Both clocks were estimated. However, **`clk_b` was also judged at 27 MHz** (PASS at 27.00 MHz). nextpnr took the frequency of the PLL output
  to be the `--freq` value. How to write a target per clock is in 9-9
- For the path crossing from A to B, the report shows **only a delay, `Max delay ... -> posedge clk_b: 1.92 ns`, with no pass or fail**.
  A crossing path cannot always keep the window (it is received with 2 stages even when it does not), so the tool makes no verdict
- After place-and-route: LUT4 33, ALU 26, DFF 28, rPLL 1. `gowin_pack` produced a bitstream (programming not done)

## Verification by simulation

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (Verilator 5.042, `-Wall`, `sim/07-cdc-bit.v`) | 0 warnings | 0 (in `sim/` the file name differs, so `-Wno-DECLFILENAME -Wno-MULTITOP` was added) | Agrees |
| testbench (Icarus Verilog 12.0) | the 3 lines of the `text` block in the text | the same | Agrees |
| times in Fig. 2 | transitions of PULSE_A, TOG_A, P_TOG, P_NAIVE | VCD values (1 ps steps) | Agrees |
| synthesis and place-and-route | the 6 lines in the text, LUT4 33, ALU 26, DFF 28, rPLL 1 | the same | Agrees |
| `gowin_pack` | a bitstream is produced | the `.fs` was produced | Agrees |

What has not been checked: operation on hardware. Other phases of B (the testbench uses only one, 5 ns).

## Sources

Original work. Passing pulses with the toggle method is a standard construction found in explanations of clock domain crossing.

See also: [Clock domain crossing (Wikipedia)](https://en.wikipedia.org/wiki/Clock_domain_crossing), [Icarus Verilog](https://steveicarus.github.io/iverilog/), [Apicula](https://github.com/YosysHQ/apicula) (`gowin_pll`)
