---
book: fpga
chapter: 9
id: 9-11
title: Releasing reset in step with the clock
tier: 200
source: 自作
board: —
device: FPGA
ja: c91fc88d00a67495590224f03e72e78edef33190
---

# 9-11 Releasing reset in step with the clock

> [!WARNING]
> **This exercise has not been built on hardware.** The 1 ns delay of the reset wire is **a model with an assumed value**, run in Icarus Verilog.
> Synthesis, place-and-route and bitstream generation were run on a local PC; nothing was programmed.

In 2-3 you saw that an asynchronous reset takes effect without waiting for the clock. A push-button reset is unrelated to the clock,
so the moment it is **released** is unrelated to the clock too. On the rising edge right after release, one FF may already be out of reset and running
while another is still held in reset.

- The reset wire is a long wire distributed to every FF in the circuit, and it arrives at each FF at a slightly different time
- An FF cannot act on a rising edge unless its reset was released a little before that edge (a window for reset, the same idea as the window of 9-1,
  called recovery time and removal time)

In this exercise you build a model of a ring in which a single 1 circulates (one-hot, 6-5), with reset arriving at its 4 FFs 1 ns apart,
move the release time around the rising edge, and watch the ring break. Then you fix it with a circuit that **asserts at once and releases in step with the clock**
(reset synchronization). This exercise builds nothing (it reads simulation and synthesis reports), so it has no wiring diagram, no Analog Discovery 3 figure and no AD3 `logic` figure.

## Overview

- Reset synchronization clears 2 FF stages (`r1`, `r2`) directly with the outside reset, and once released, feeds a 1 through the 2 stages.
  Asserting: the moment `arst_n` becomes 0, `r2` becomes 0 too (no waiting for the clock). Releasing: `r2` becomes 1 right after the second rising edge
- `r2` changes only **right after a rising edge** (after clk-to-q), so there is almost one period (37 ns) until the next rising edge.
  If the wire delay is well below one period, all the FFs start from the same rising edge
- There are 2 stages because, as in 9-2, the first stage may go metastable (the outside reset can be released inside the window)
- The wire that distributes this circuit's output `rst_n` is, like an ordinary FF-to-FF path, a path whose window the tool ought to check ("Synthesis and place-and-route" below)

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/plantuml/11-reset-sync.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The outside reset clears r1 and r2 directly. Release only after a 1 passes 2 stages

rectangle "push button\narst_n\n(unrelated to the clock)" as B #E8F0FE
rectangle "r1\n(D = 1)" as R1 #FFF8E1
rectangle "r2" as R2 #FFF8E1
rectangle "4 FFs of the ring\n(0001 on rst_n)" as RG #E6F4EA

B --> R1 : clears at 0
B --> R2 : clears at 0
R1 --> R2 : clk
R2 --> RG : rst_n
@enduml
```

</details>

## Verilog

The full text is `sim/11-reset-sync.v`.

```verilog
// rst_sync.v (excerpt)  asynchronous reset: assert at once, release in step with the clock
    always @(posedge clk or negedge arst_n)
        if (!arst_n) begin
            r1 <= 1'b0;       // asserting is immediate (no waiting for the clock)
            r2 <= 1'b0;
        end else begin
            r1 <= 1'b1;       // releasing goes through 2 stages, right after a rising edge
            r2 <= r1;
        end

    assign rst_n = r2;
```

`ring4` is a ring of 4 FFs. Reset makes it 0001, and on each clock with `en` at 1 it moves the 1 up one place.
To put skew in the testbench, the resets of the 4 FFs are separate wires (`rst_n[3:0]`). The top level `top_rst` (`sim/11-reset-sync-top.v`)
connects the 4 wires to the same `rst_n`, uses the board's push button (pin 4) as `arst_n`, advances the ring every 0.62 seconds and shows it on the LEDs (pins 10, 11, 13, 14).

## Testbench

`sim/11-reset-sync-tb.v`. It places the same ring twice: one gets the outside reset directly, the other through `rst_sync`.
In both, reset reaches `q[0]` at once and `q[1]`–`q[3]` 1 ns later (`assign #(SKEW)`, an assumed value). The release time is moved from 1.7 ns before the rising edge
to 1.5 ns after it in steps of 0.4 ns, and the 4 bits are read after running 6 clocks.

```bash
# bash on WSL2
iverilog -g2012 -Wall -o rst.out rst_sync.v tb_rst.v
vvp -n rst.out
```

```text
released at -1.7 ns from the rising edge: unsynced 0100, synced 0001
released at -1.3 ns from the rising edge: unsynced 0100, synced 0001
released at -0.9 ns from the rising edge: unsynced 0000, synced 0001
released at -0.5 ns from the rising edge: unsynced 0000, synced 0001
released at -0.1 ns from the rising edge: unsynced 0000, synced 0001
released at  0.3 ns from the rising edge: unsynced 0100, synced 0001
released at  0.7 ns from the rising edge: unsynced 0100, synced 0001
released at  1.1 ns from the rising edge: unsynced 0100, synced 0001
released at  1.5 ns from the rising edge: unsynced 0100, synced 0001
times the single 1 was lost: unsynced 3 / 9, synced 0 / 9
```

## Simulated waveforms

Drawn from the VCD (simulation values). The run released 0.5 ns before the rising edge (1055.6 ns). RST1 is the reset reaching `q[1]`,
QR the unsynced ring, RSTS the output of `rst_sync`, and QS the synced ring.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/logic/11-reset-sync.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Release 0.5 ns before, QR = 0x0, QS runs
device: generic
time: 24ns/div
start: 1020ns
signals:
  CLK:    pattern 01 bit 18.5185ns repeat
  ARST_N: edges 0s=0 1055.054ns=1
  RST1:   edges 0s=0 1056.054ns=1
  QR3:    low
  QR2:    low
  QR1:    low
  QR0:    edges 0s=1 1055.583ns=0
  RSTS:   edges 0s=0 1092.621ns=1
  QS3:    edges 0s=0 1203.735ns=1 1240.773ns=0
  QS2:    edges 0s=0 1166.697ns=1 1203.735ns=0
  QS1:    edges 0s=0 1129.659ns=1 1166.697ns=0
  QS0:    edges 0s=1 1129.659ns=0 1240.773ns=1
buses:
  QR: QR3..QR0 hex
  QS: QS3..QS0 hex
cursors: [1080ns, 1150ns]
```

</details>

## Values to check (values obtained by running the simulation)

| Release time (from the rising edge) | Unsynced | Synced | Why |
| --- | --- | --- | --- |
| −1.7, −1.3 ns | 0100 (ran correctly) | 0001 | all 4 were released before the rising edge |
| −0.9, −0.5, −0.1 ns | **0000 (the 1 was lost)** | 0001 | only `q[0]` was released before the rising edge and took in the 0 of `q[3]`. `q[1]` was still in reset and stayed 0 |
| 0.3–1.5 ns | 0100 (ran correctly) | 0001 | all 4 were released after the rising edge and moved together from the next rising edge |

- It broke in the 3 runs where the rising edge fell between the 2 arrival times of the reset (1 ns wide). The width is set by the size of the skew. With a window (recovery time) it widens further
- In the runs that did not break, the unsynced side (0100) is 2 steps ahead of the synced side (0001), because the synced side's release is delayed by the 2 stages (2 clocks).
  This 2-clock delay is the price paid for synchronization
- At cursor X1 = 1080 ns in Fig. 2, QR = 0x0 (lost), QS = 0x1, RSTS = 0. At X2 = 1150 ns, QR is still 0x0 and QS = 0x2.
  RSTS becomes 1 on the second rising edge after the outside reset is released (1092.6 ns). QS started running at 1129.7 ns

## Synthesis and place-and-route

It went through Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29) from the OSS CAD Suite (`--freq 27`, constraints in `sim/11-reset-sync.cst`).

- After synthesis, the FFs with reset became Gowin `DFFC` (clear to 0), `DFFCE`, and `DFFPE` (preset to 1, the `q[0]` of the ring)
- After place-and-route: LUT4 42, ALU 26, DFF 30. `Max frequency` is 95.11 MHz (PASS at 27.00 MHz). `gowin_pack` produced a bitstream (programming not done)
- **The wires from `rst_n` to the clear inputs (CLEAR) of the FFs did not appear in the report.** In the table of 15 nets written out with `--report` and `--detailed-timing-report`,
  there was not a single reset wire. This tool does not check the window for reset (as far as this report shows).
  If `rst_sync` aligns the release to just after a rising edge, there is one period of margin

## Verification by simulation

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (Verilator 5.042, `-Wall`, `top_rst`) | 0 warnings | 0 (`-Wno-DECLFILENAME` added) | Agrees |
| testbench (Icarus Verilog 12.0, `-Wall`) | the 10 lines of the `text` block in the text | the same | Agrees |
| times in Fig. 2 | transitions of ARST_N, RST1, QR, RSTS, QS | VCD values (1 ps steps) | Agrees |
| synthesis and place-and-route | DFFC, DFFCE, DFFPE; LUT4 42, ALU 26, DFF 30; 95.11 MHz | the same | Agrees |
| report of the reset wires | not in the table | none of the 15 in `detailed_net_timings` has a name containing `rst` | Agrees |
| `gowin_pack` | a bitstream is produced | the `.fs` was produced | Agrees |

What has not been checked: the values of the reset window of the GW1NR-9 FFs (the data sheet numbers were not read). How often it breaks at the moment a push button is released on hardware (measure and write it in).

## Sources

Original work. Reset synchronization, "assert asynchronously, release synchronously", is a standard construction in FPGA design.

See also: [Reset (computing) (Wikipedia)](https://en.wikipedia.org/wiki/Reset_(computing)), [Icarus Verilog](https://steveicarus.github.io/iverilog/), [nextpnr](https://github.com/YosysHQ/nextpnr)
