---
book: fpga
chapter: 8
id: 8-23
title: Unused registers disappear in synthesis — why the 17 bits of the TD4 become 12
tier: 100
source: 自作
board: —
device: FPGA
ja: b6cda21d9b6def7677c63ae614ff96246baf1bbb
---

# 8-23 Unused registers disappear in synthesis — why the 17 bits of the TD4 become 12

> [!WARNING]
> **This exercise needs no hardware.** The synthesis (yosys) was actually run on a PC to get the numbers.
> This exercise does not program a board or measure with the AD3. Every number is a synthesis result, not a measured value.

8-8 read the numbers in the synthesis report. This exercise reads, with `top_td4` from 8-22, why those numbers are smaller than the number of `reg` bits in the Verilog.

**This exercise is not built.** There is no wiring diagram, no Analog Discovery 3 and no `logic` figure.
It only reads the output of the tools, so there is no wiring and no signal.

## Flip-flops disappear — why 17 bits become 12

8-22 said that the TD4 registers are 17 bits (A, B, OUT and PC at 4 bits each plus a 1-bit carry),
yet only 12 of the synthesized flip-flops belong to the TD4 (DFFC 4 + DFFCE 8). Read what disappeared from the flip-flop names in `top_td4.json`.

| TD4 register | After synthesis | Reason |
| --- | --- | --- |
| `pc` (4) | **kept** (DFFC) | the address of the next instruction. It affects the output |
| `reg_out` (4) | **kept** (DFFCE) | it is the output port itself |
| `reg_a` (4) | **kept** (DFFCE) | the NOP lines (`A ← A + 0`) read its own value |
| `reg_b` (4) | **removed** | the ROM has no instruction that writes B (`MOV B`, `ADD B`) and none that reads it (`MOV A,B`, `OUT B`) |
| `cflag` (1) | **removed** | the ROM has no `JNC`, which looks at the carry. The only jump is `JMP` |

Adding three lines to the ROM confirmed that the reason is the ROM contents.
Replace addresses 10–12 (NOP) of the ROM in `TD4.v` with instructions that use B and the carry (`TD4_b.v`).

```verilog
    rom[4'b1010] = 8'b0111_0101; // 1010: MOV B,0101
    rom[4'b1011] = 8'b1001_0000; // 1011: OUT B
    rom[4'b1100] = 8'b1110_0000; // 1100: JNC 0000
```

```bash
# bash on WSL2
verilator --lint-only --no-timing TD4_b.v
yosys -p "read_verilog top_td4.v blink.v TD4_b.v; synth_gowin -top top_td4; stat"
```

Lint gives 0 warnings. The synthesis results are as follows.

| Circuit | Flip-flop breakdown (yosys 0.33) | Total flip-flops | LUT (0.33 / 0.69) |
| --- | --- | --- | --- |
| `top_td4` (original ROM) | DFFC 4, DFFCE 8, DFFR 22, DFFRE 1 | 35 | 50 / 28 |
| `top_td4` (three lines added to the ROM) | DFFC 4, DFFCE **12**, DFFP **1**, DFFR 22, DFFRE 1 | **40** | 56 / 44 |

- Five more flip-flops: the 4 of `reg_b` (DFFCE) and the 1 of `cflag` (DFFP. It resets to 1, so it is `P`, asynchronous preset)
- **The three added lines are never executed.** `JMP 0000` at address 9 goes back to the start, so address 10 is never reached.
  The flip-flops stayed anyway. **The synthesis tool does not check whether a line is executed.** If it is written in the ROM, the tool assumes the parts that read it are needed
- Conversely, `reg_a` stays at 0 in practice, yet it was kept. Synthesis does not go as far as following the instruction flow to prove "this is always 0"

When you read a report, compare the total of the flip-flops (`DFF…`) in `stat` with the number of `reg` bits in the Verilog (step 1 of the procedure in 8-8). If it is smaller, unused registers have been removed.

## Values to check

All are synthesis results, not values measured on hardware. The tools are yosys 0.33 and 0.69+274.

| Item | Value to check | Where it came from |
| --- | --- | --- |
| Flip-flops of `top_td4`, and the TD4 share | 35, of which 12 are the TD4 | yosys `stat` and `top_td4.json` |
| Flip-flops with B and `JNC` added to the ROM | +5 (35 → 40) | yosys `stat` |

## Verification by simulation

`top_td4.v` from 8-22 was synthesized again with Yosys 0.33 and Yosys 0.70+16. No new Verilog was written, so nothing is placed in `sim/`.
The modified TD4, `TD4_b.v`, was made by rewriting addresses 10–12 of the ROM in `TD4.v` with `sed` (the three lines in the text).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| `top_td4` (8-22) | 35 flip-flops (DFFC 4, DFFCE 8, DFFR 22, DFFRE 1) | same | Agrees |
| Lint of `TD4_b.v` | 0 warnings | 0 | Agrees |
| `top_td4` + `TD4_b.v` | 40 flip-flops (DFFC 4, DFFCE 12, DFFP 1, DFFR 22, DFFRE 1), LUT 56 | same | Agrees |
| `top_td4` + `TD4_b.v` (0.70+16) | LUT 44 (0.69) | LUT 44, 40 flip-flops | Agrees |

## Sources

Original work.

- Names and meanings of the cells (`DFFC` asynchronous clear, `DFFP` asynchronous preset and others): the models in
  `share/yosys/gowin/cells_sim.v` of the yosys in OSS CAD Suite (2026-10-10), and the comments in it
- `TD4.v`: `verilator-TD4/TD4.v` in [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4). Originally from
  [asfdrwe/simpleTD4](https://github.com/asfdrwe/simpleTD4) (MIT License)
