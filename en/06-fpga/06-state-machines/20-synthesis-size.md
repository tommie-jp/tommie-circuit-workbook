---
book: fpga
chapter: 6
id: 6-20
title: Counting the circuit size after synthesis — state encoding, and splitting into controller and datapath
tier: 100
source: 自作
board: —
device: SIM
ja: 5af7c337ab8b09e8bed3971c615646accb0a57a8
---

# 6-20 Counting the circuit size after synthesis — state encoding, and splitting into controller and datapath

This exercise has no wiring diagram, Analog Discovery 3 figure or logic analyzer figure. It only synthesizes and counts with yosys on a PC, so there is nothing to build.

The Verilog of 6-5 (state encoding) and 6-8 (splitting into controller and datapath) goes through `synth_gowin` of yosys (synthesis into the parts of the FPGA on the Tang Nano 9K), and the FFs and LUTs are counted.
Placement and routing were not done (the results of one run with a different version are in the verification section).
The Verilog is the one in the text of 6-5 and 6-8, used as it is, and is not repeated here.

## State encoding (6-5)

Synthesize `seq_enc.v` of 6-5 (`ENC` selects binary, one-hot or Gray) and `seq_onehot.v` (written in a one-hot style).

```bash
# bash on WSL2
yosys -p "read_verilog -sv seq_enc.v; hierarchy -top seq_enc; chparam -set ENC 1 seq_enc; synth_gowin -top seq_enc; stat"
```

| Style | FF | LUT | Other |
| --- | --- | --- | --- |
| Binary (`seq_enc`, `ENC = 0`) | 3 | 4 | |
| Gray (`seq_enc`, `ENC = 2`) | 3 | 4 | |
| One-hot (`seq_enc`, `ENC = 1`) | 5 | 22 | 16 MUX2 |
| Written in one-hot style (`seq_onehot`) | 5 | 5 | |

(yosys 0.33, `synth_gowin`. The counts are the sums of LUT1 to LUT4 and of DFF in the `stat` of yosys.)

- Binary and Gray are the same size. In this circuit, changing the encoding hardly changes how complex the equations are
- Switching to one-hot while keeping the style that compares all 5 bits raised the FFs from 3 to 5 and the LUTs from 4 to 22. It does not use the advantage of one-hot
- Written in a one-hot style, the LUTs stay at 5 (FFs 5). **Rewriting the equations to suit the encoding** is part of the same step
- yosys has an `fsm` pass that re-chooses the encoding of a state register automatically, but in this circuit it judged there was "no benefit to expect" and did nothing (the log says `Not marking seq_enc.st as FSM state register`), so the circuit was synthesized with the encoding as written

## Controller and datapath (6-8)

Synthesize the split version of 6-8 (`mul_top`, `mul_ctl`, `mul_dp`) and the unsplit version (`mul_flat`).

```bash
# bash on WSL2
yosys -p "read_verilog -sv mul_top.v mul_ctl.v mul_dp.v; hierarchy -top mul_top; synth_gowin -top mul_top; stat"
```

| Style | ALU | FF | LUT |
| --- | --- | --- | --- |
| Split (`mul_top`, `W = 8`) | 24 | 37 | 17 |
| Unsplit (`mul_flat`, `W = 8`) | 24 | 37 | 32 |
| Split, `W = 4` | 12 | 21 | 17 |
| Split, `W = 16` | 48 | 69 | 30 |
| Controller only (`mul_ctl`) | 0 | 5 | 5 |

(yosys 0.33, `synth_gowin`. FF is the sum of DFF and DFFRE, LUT the sum of LUT1 to LUT4.)

- There are 3 × `W` ALUs (`W` for subtracting the remaining count, `2 * W` for adding up the product) and 5 + 4 × `W` FFs. Changing the width grows only the datapath; the 5 FFs of the controller stay the same
- The unsplit version has 15 more LUTs. The cause of the difference was not investigated. **It cannot be said that splitting makes the circuit smaller**. What this exercise gains is not a smaller circuit but separate places to fix

## Values to check

Values obtained by actually synthesizing with yosys (0.33) on a PC. There is no hardware in this exercise.

| Measure | Value |
| --- | --- |
| State encoding (FF / LUT) | binary 3 / 4, Gray 3 / 4, one-hot (same style) 5 / 22, one-hot style 5 / 5 |
| Multiplier (ALU / FF / LUT) | split 24 / 37 / 17, unsplit 24 / 37 / 32 |

## Verification by simulation

The Verilog of the text of 6-5 and 6-8 was synthesized again with yosys 0.33 using the commands of the text as they are (`synth_gowin`). The originals are `sim/05-state-encoding.v`, `sim/05-state-encoding-onehot.v` and `sim/08-datapath-multiplier.v` (`mul_top`), `-dp.v`, `-ctl.v`, `-flat.v`.
`seq_onehot` was counted with `read_verilog -sv seq_onehot.v; synth_gowin -top seq_onehot`. The syntheses with a different `W` were counted with `hierarchy -top mul_top -chparam W 4` (16) added.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Synthesis FF / LUT (binary) | 3 / 4 | DFFR 3, LUT3 1 + LUT4 3 | Agrees |
| Synthesis FF / LUT (Gray) | 3 / 4 | same as binary | Agrees |
| Synthesis FF / LUT (one-hot, same style) | 5 / 22, 16 MUX2 | DFFR 4 + DFFS 1, LUT1 11 + LUT3 1 + LUT4 10, MUX2_LUT5 11 + MUX2_LUT6 5 | Agrees |
| Synthesis FF / LUT (`seq_onehot`) | 5 / 5 | DFFR 4 + DFFS 1, LUT2 2 + LUT3 1 + LUT4 2 | Agrees |
| yosys `fsm` pass | `Not marking seq_enc.st as FSM state register` | the same line appeared | Agrees |
| Synthesis FF / LUT (binary, Gray, Yosys 0.70+16) | 3 / 4 | DFFR 3, LUT3 1 + LUT4 4 = LUT 5 | Close (version difference; one more LUT) |
| Synthesis FF / LUT (one-hot, same style, Yosys 0.70+16) | 5 / 22, 16 MUX2 | DFFR 4 + DFFS 1, LUT1 17 + LUT4 9 = LUT 26, MUX2_LUT5 13 + MUX2_LUT6 6 = 19 MUX2 | Close (version difference; larger in the same direction) |
| Synthesis FF / LUT (`seq_onehot`, Yosys 0.70+16) | 5 / 5 | DFFR 4 + DFFS 1, LUT2 2 + LUT3 1 + LUT4 2 | Agrees |
| Place-and-route `Max frequency` (binary, Gray) | (not in the text) | 366.30 MHz (PASS at 27.00 MHz). After place-and-route LUT4 5, DFF 3 | Supplement |
| Place-and-route `Max frequency` (one-hot, same style) | (not in the text) | 213.68 MHz. LUT4 26, MUX2_LUT5 13, MUX2_LUT6 6, DFF 5 | Supplement |
| Place-and-route `Max frequency` (`seq_onehot`) | (not in the text) | 422.48 MHz. LUT4 5, DFF 5 | Supplement |
| Synthesis (split, `W` = 8) | 24 / 37 / 17 | ALU 24, DFF 5 + DFFRE 32, LUT2 3 + LUT3 9 + LUT4 5 | Agrees |
| Synthesis (unsplit, `W` = 8) | 24 / 37 / 32 | ALU 24, FF 37, LUT2 18 + LUT3 9 + LUT4 5 | Agrees |
| Synthesis (split, `W` = 4) | 12 / 21 / 17 | ALU 12, FF 21, LUT 17 (LUT1 6, LUT2 2, LUT3 6, LUT4 3) | Agrees |
| Synthesis (split, `W` = 16) | 48 / 69 / 30 | ALU 48, FF 69, LUT 30 (LUT1 2, LUT2 4, LUT3 17, LUT4 7) | Agrees |
| Synthesis (`mul_ctl` only) | 0 / 5 / 5 | ALU 0, DFF 5, LUT3 4 + LUT4 1 | Agrees |
| Synthesis (split, `W` = 8, Yosys 0.70+16) | 24 / 37 / 17 | ALU 24, DFF 5 + DFFRE 32, LUT2 3 + LUT3 9 + LUT4 5 = 17 | Agrees |
| Synthesis (unsplit, `W` = 8, Yosys 0.70+16) | 24 / 37 / 32 | ALU 24, FF 37, LUT1 1 + LUT2 18 + LUT3 11 + LUT4 3 = 33 (plus 1 MUX2_LUT5) | Close (version difference; one more) |
| Synthesis (split, `W` = 4, Yosys 0.70+16) | 12 / 21 / 17 | ALU 12, FF 21, LUT2 3 + LUT3 7 + LUT4 2 = 12 | Close (version difference; 5 fewer LUTs) |
| Synthesis (split, `W` = 16, Yosys 0.70+16) | 48 / 69 / 30 | ALU 48, FF 69, LUT1 2 + LUT2 4 + LUT3 17 + LUT4 7 = 30 (plus 2 MUX2_LUT5) | Agrees |
| Synthesis (`mul_ctl` only, Yosys 0.70+16) | 0 / 5 / 5 | ALU 0, DFF 5, LUT3 4 + LUT4 1 | Agrees |
| Place-and-route `Max frequency` (split, `W` = 8, `--freq 27`) | (not in the text) | 233.54 MHz (PASS at 27.00 MHz). LUT4 45, ALU 28, DFF 37 | Supplement |
| Place-and-route `Max frequency` (unsplit, `W` = 8) | (not in the text) | 422.48 MHz. LUT4 61, MUX2_LUT5 1, ALU 28, DFF 37 | Supplement |
| Place-and-route `Max frequency` (split, `W` = 4) | (not in the text) | 295.60 MHz. LUT4 28, ALU 16, DFF 21 | Supplement |

Place-and-route was run with Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-63 of the OSS CAD Suite. For the circuits of 6-5 only `--freq 27` was passed as a constraint.
The pins are provisional numbers and `--seed` was not varied. The `Max frequency` values come from a single run and move by a few percent, as 9-3 shows.
The split version came out with a lower `Max frequency`. The reason was not confirmed, because the path report was not read.
`W` = 16 was not run, because there were not enough pins to assign provisionally.

## Sources

Original work. The synthesized Verilog is from 6-5 and 6-8.
`synth_gowin` of yosys is described in the [Yosys manual](https://yosyshq.readthedocs.io/projects/yosys/en/latest/cmd/index_techlibs_gowin.html).
