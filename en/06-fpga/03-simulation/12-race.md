---
book: fpga
chapter: 3
id: 3-12
title: Order within one time step, and races
tier: 200
source: 自作
board: —
device: SIM
ja: 37aa8561e0ebad058985b2a274014201675052e4
---

# 3-12 Order within one time step, and races

Real flip-flops take in their inputs **all at once** at the rising clock edge.
A simulator runs on one CPU, so even things that happen at the same time are actually computed one at a time, in some order.
If you write code whose answer depends on that order, the result changes just by switching simulators or versions. This is called a **race**.

In this exercise, a 2-stage shift register written with `=` and with `<=`, and a testbench that changes the input at the same time as the rising edge,
are run in Icarus Verilog and Verilator to see where the answers split.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- With two `always @(posedge clk)` blocks, both run at the same rising edge. **Which one runs first is not defined by the standard (IEEE 1800)**
- `=` (blocking assignment) overwrites the value on the spot. The later `always` may read the new value written by the `always` that ran first
- `<=` (nonblocking assignment) reads the right-hand side on the spot, and the write happens after all computation at that time is done.
  Every `always` reads the old values, so regardless of order the answer is the same as the real "take in all at once" (2-2)
- The same thing happens between the testbench and the circuit. If the testbench changes an input with `=` at the same time as the rising edge,
  whether the circuit reads the old or the new value is not decided
- The rule: **sequential circuits use `<=`, combinational circuits use `=`. The testbench changes inputs at times away from the rising edge (at the falling edge or after `#1`)**

## Logic diagram

Fig. 1 shows the three shift registers placed side by side by the testbench `tb_race`. Each is a 2-stage `d → q1 → q2`; only the way they are written differs.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/plantuml/12-race.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The same d goes into three 2-stage shift registers. Only the way they are written differs

rectangle "testbench\ntb_race\n(the time d changes can be chosen)" as TB #FFF8E1
rectangle "shift_blk\nq1 then q2, with =" as BLK #E6F4EA
rectangle "shift_blk_rev\nq2 then q1, with =" as REV #E6F4EA
rectangle "shift_nb\nwritten with <=" as NB #E6F4EA
rectangle "$display\n1 ns after the rising edge" as OUT

TB --> BLK : clk, d
TB --> REV : clk, d
TB --> NB : clk, d
BLK --> OUT : q1, q2
REV --> OUT : q1, q2
NB --> OUT : q1, q2
@enduml
```

</details>

## Verilog

The whole thing is in `sim/12-race.v`. Only the parts where the three differ are shown.

```verilog
// shift_blk: written with =. The always for q1 comes first
always @(posedge clk) q1 = d;
always @(posedge clk) q2 = q1;

// shift_blk_rev: the same 2 lines, only the order swapped
always @(posedge clk) q2 = q1;
always @(posedge clk) q1 = d;

// shift_nb: written with <=
always @(posedge clk) q1 <= d;
always @(posedge clk) q2 <= q1;
```

Verilator lint (`-Wall`) gave `BLKSEQ` (a blocking assignment in a sequential circuit) at 2 places each for the two `=` versions, and nothing for `shift_nb`.
Lint can find this style.

## Testbench

The whole thing is in `sim/12-race-tb.v`. It feeds 1, 0, 0, 1, 0, 1, 1, 0 into `d` in turn. The time at which `d` changes can be chosen in 3 ways with a run-time argument.

```verilog
// tb_race.v (excerpt)
for (i = 0; i < 8; i = i + 1) begin
    if (tbnb) begin
        @(posedge clk) d <= pat[i];     // +tbnb  : <= at the rising edge
    end else if (tbrace) begin
        @(posedge clk) d = pat[i];      // +tbrace: = at the rising edge (race)
    end else begin
        @(negedge clk) d = pat[i];      // no argument: = at the falling edge (safe)
    end
end

always @(posedge clk) begin             // print 1 ns after the rising edge
    #1;
    $display("%2d ns d=%b  blk q1q2=%b%b  rev q1q2=%b%b  nb q1q2=%b%b",
             $time, d, a1, a2, b1, b2, c1, c2);
end
```

The clock has a 10 ns period and rises at 5 ns, 15 ns, 25 ns, ... The printing is at 6 ns, 16 ns, ..., showing the values after all computation for the rising edge is done.

## Run it

```bash
# bash on WSL2
iverilog -g2012 -Wall -o a.vvp 12-race.v tb_race.v
vvp -n a.vvp ; vvp -n a.vvp +tbrace ; vvp -n a.vvp +tbnb
verilator --binary --timing -Wno-fatal --top-module tb_race 12-race.v tb_race.v
./obj_dir/Vtb_race ; ./obj_dir/Vtb_race +tbrace ; ./obj_dir/Vtb_race +tbnb
```

### A race inside the circuit (no argument)

`d` changes at the falling edge, so there is no race on the testbench side. The first half of the Icarus Verilog 12.0 output is as follows.

```text
 6 ns d=0  blk q1q2=0x  rev q1q2=00  nb q1q2=0x
16 ns d=1  blk q1q2=11  rev q1q2=10  nb q1q2=10
26 ns d=0  blk q1q2=01  rev q1q2=00  nb q1q2=01
36 ns d=0  blk q1q2=00  rev q1q2=00  nb q1q2=00
46 ns d=1  blk q1q2=10  rev q1q2=11  nb q1q2=10
```

- `nb` is a correct 2-stage register. At 16 ns q1 becomes 1, and q2 holds the previous q1 (0). q2 becomes 1 at 26 ns
- `blk` became `11` at 16 ns. q2 read **the q1 just written at the same rising edge**, and the 2 stages collapsed into 1
- `rev`, with the order swapped, is right at 16 ns but collapsed at 26 ns and 46 ns (`00`, `11`).
  **Swapping the order of the lines does not fix it**. The order inside Icarus changed from one rising edge to the next
- Over the 9 prints from 6 ns to 86 ns, `blk` differed from `nb` 2 times (16, 56 ns) and `rev` 4 times (26, 46, 66, 86 ns)

In Verilator 5.042, all three matched `nb` (a correct 2-stage register) in all 9 prints. Verilator reorders the reads and writes of `=` by itself.
**The same Verilog is wrong in Icarus and works correctly in Verilator**. If you test in only one simulator, you miss it in one of them.

### A race between the testbench and the circuit

With `+tbrace` (`=` at the rising edge) and `+tbnb` (`<=` at the rising edge), it was counted whether q1 of the correct `nb` read the new `d` changed at that rising edge.

| Where d changes | Icarus Verilog 12.0 | Verilator 5.042 |
| --- | --- | --- |
| `=` at the falling edge (no argument) | reads d from the previous falling edge (all 9 times) | same |
| `=` at the rising edge (`+tbrace`) | new and old d are mixed. q1 is 1,1,0,0,0,0,1,1,0 (the new d is 1,0,0,1,0,1,1,0,0) | new d all 9 times |
| `<=` at the rising edge (`+tbnb`) | old d all 9 times (same q1q2 as with no argument) | new d all 9 times |

- With `+tbrace`, Icarus read the old value at some rising edges and the new value at others, with the same circuit and the same testbench. This is a testbench race
- When it is changed with `<=`, following the standard's order (nonblocking writes happen after all computation at that time), the circuit reads the old d.
  Icarus did so. Verilator 5.042 read the new d. **As long as inputs change at the time of the rising edge, the answer splits between tools**
- Only the style that changes inputs at the falling edge gave the same answer in both. The `#1` of 3-8 is the same idea

## Instrument settings

Nothing is built, so no instrument is used. From the VCD of the Icarus run with no argument (`d` changes at the falling edge), 15 ns to 85 ns is drawn
in Fig. 2 in the same form as a logic analyzer screen. It is not a waveform measured on hardware. Before 15 ns q2 is X, so that part is omitted.
Cursor X1 (16 ns) is placed where `blk` collapsed, and X2 (26 ns) where `rev` collapsed.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/logic/12-race.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Blocking shift regs collapse in Icarus
device: generic
start: 15ns
window: 70ns
axis: ns
signals:
  clk: edges 15ns=1 20ns=0 25ns=1 30ns=0 35ns=1 40ns=0 45ns=1 50ns=0 55ns=1 60ns=0 65ns=1 70ns=0 75ns=1 80ns=0 85ns=1
  d: edges 15ns=1 20ns=0 40ns=1 50ns=0 60ns=1 80ns=0
  blk_q1: edges 15ns=1 25ns=0 45ns=1 55ns=0 65ns=1 85ns=0
  blk_q2: edges 15ns=1 35ns=0 75ns=1
  rev_q1: edges 15ns=1 25ns=0 45ns=1 55ns=0 65ns=1 85ns=0
  rev_q2: edges 15ns=0 45ns=1 85ns=0
  nb_q1: edges 15ns=1 25ns=0 45ns=1 55ns=0 65ns=1 85ns=0
  nb_q2: edges 15ns=0 25ns=1 35ns=0 55ns=1 65ns=0 75ns=1
cursors: [16ns, 26ns]
```

</details>

Fig. 2 shows the shift registers written with `=` collapsing in Icarus (`blk` at 16 ns, `rev` at 26 ns).

## Values to check

| Where to look | d | blk q1q2 | rev q1q2 | nb q1q2 (correct) |
| --- | --- | --- | --- | --- |
| 16 ns (X1) | 1 | **11** | 10 | 10 |
| 26 ns (X2) | 0 | 01 | **00** | 01 |
| 46 ns | 1 | 10 | **11** | 10 |
| 56 ns | 0 | **00** | 01 | 01 |

- Bold marks where it differs from the correct `nb`. In each case q2 has the same value as q1 (the 2 stages collapsed into 1)
- In Verilator, all 4 rows matched the `nb` column

## Verification by simulation

`sim/12-race.v` and `sim/12-race-tb.v` were run again in Icarus Verilog 12.0 and Verilator 5.042, three ways each: no argument, `+tbrace` and `+tbnb`.
Fig. 2 was read from a VCD written with `+vcd` added to the Icarus run with no argument.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | 2 `BLKSEQ` each for `shift_blk` and `shift_blk_rev`, none for `shift_nb` | same | Agrees |
| Icarus, no argument | `blk` differs from `nb` at 16, 56 ns, `rev` at 26, 46, 66, 86 ns | same | Agrees |
| Verilator, no argument | all three match `nb` 9 times | same | Agrees |
| nb q1 in Icarus with `+tbrace` | 1,1,0,0,0,0,1,1,0 | same | Agrees |
| Icarus with `+tbnb` | same q1q2 as with no argument (only the printed d differs) | same | Agrees |
| Verilator with `+tbrace` and `+tbnb` | nb q1 is 1,0,0,1,0,1,1,0,0 (the new d) | same (the two outputs are identical) | Agrees |
| Fig. 2 | change times in the VCD | agree (the cursor readings of `check` also agree with the table) | Agrees |

## Sources

Original work. The order within one time step (the order of active processing and nonblocking writes) follows Clause 4 (scheduling) of IEEE 1800-2017.

See also: [Icarus Verilog documentation](https://steveicarus.github.io/iverilog/), [Verilator manual](https://www.verilator.org/guide/latest/)
