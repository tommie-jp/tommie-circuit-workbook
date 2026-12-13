---
book: fpga
chapter: 0
id: 0-7
title: Finding mistakes with the Verilator lint
tier: 100
source: 自作
board: —
device: SIM
ja: 95ba4f36557557f586a54d5ce60fe7e8d098fbbd
---

# 0-7 Finding mistakes with the Verilator lint

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

Verilog with a mistake in it can still pass simulation and synthesis.
For example, forget the `else` of an `if` and the circuit becomes a latch (a part that remembers a value). Assign a signal of a different width and the upper bits are silently dropped.
**Lint** is a check that finds such suspicious code before the circuit is run. With `--lint-only`, Verilator does only the lint.

All Verilog in this book has passed `verilator --lint-only -Wall` with no warnings.
In this exercise, a circuit with six deliberate mistakes goes through the lint, and the warnings are fixed one by one.

## Overview

- Type `verilator --lint-only -Wall filename.v`. It does not build the circuit; it only checks it
- `-Wall` also turns on warnings that are silent by default (unused signals, undriven signals, `=` inside a clocked block, and so on).
  This book always adds `-Wall`
- If there is even one warning, Verilator ends with exit code 1 (`%Error: Exiting due to N warning(s)`).
  With no warnings, only the three report lines (`Verilation Report`) appear and the exit code is 0
- A warning line has the form `%Warning-NAME: file:line:column: description`. Look it up by the **name** (`LATCH`, `WIDTHTRUNC`).
  The URL at the end of the description (`verilator.org/warn/NAME`) explains that warning
- Fix warnings as a rule. Only when you keep one on purpose, write the reason in a comment and silence it at that spot only

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/plantuml/07-verilator-lint.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "Write Verilog" as W #E8F0FE
rectangle "lint\n(reports warnings)" as L #FFF8E1
rectangle "Fix" as F #FDECEA
rectangle "No warnings\non to simulation" as OK #E6F4EA

W --> L
L --> F : warnings
F --> L : again
L --> OK : no warnings
@enduml
```

</details>

## Verilog

First, `bad.v` with the mistakes in it. The six mistakes below are marked by numbered comments.

1. Width mismatch (4 bits put into a 3-bit signal)
2. An `if` with no `else` (becomes a latch)
3. An incomplete `case` (`t` is not set when `sel` is 2 or 3)
4. `=` in a clocked `always`
5. An undeclared name on the left-hand side
6. A signal driven from nowhere

```verilog
// bad.v  a circuit with deliberate mistakes
module bad (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [3:0] a,
    input  wire [1:0] sel,
    input  wire       en,
    input  wire       spare,
    output reg  [3:0] y,
    output reg  [3:0] cnt,
    output wire [3:0] z,
    output wire [3:0] w
);
    // 1 width mismatch: 4 bits into 3 bits
    wire [2:0] narrow;
    assign narrow = a;

    // 2 if with no else: becomes a latch
    always @(*) begin
        if (en) y = a;
    end

    // 3 incomplete case: t is not set when sel is 2 or 3
    reg [3:0] t;
    always @(*) begin
        case (sel)
            2'd0: t = 4'd1;
            2'd1: t = 4'd2;
        endcase
    end

    // 4 = in a clocked always
    always @(posedge clk) begin
        if (!rst_n) cnt = 4'd0;
        else        cnt = cnt + 4'd1;
    end

    // 5 undeclared name on the left-hand side
    assign flag = a[0];
    assign z = {3'b000, flag};

    // 6 driven from nowhere
    wire [3:0] floating;
    assign w = floating | t | {1'b0, narrow};
endmodule
```

## Running the lint

```bash
# bash on WSL2
verilator --lint-only -Wall bad.v
```

The following nine warnings appeared and the exit code was 1 (line numbers are those of `bad.v` above).

| Warning name | Line | Meaning | Number above |
| --- | --- | --- | --- |
| `IMPLICIT` | 39 | `flag` is not declared, so a 1-bit wire was created implicitly | 5 |
| `WIDTHTRUNC` | 16 | 4 bits put into 3 bits. The upper bit is dropped | 1 |
| `BLKSEQ` | 34, 35 | `=` used inside a clocked `always` (two lines) | 4 |
| `UNUSEDSIGNAL` | 8 | `spare` is not used | (outside the six) |
| `UNDRIVEN` | 43 | `floating` is driven from nowhere | 6 |
| `CASEINCOMPLETE` | 26 | The `case` does not cover every value (example `2'd2`) | 3 |
| `LATCH` | 19, 25 | `y` and `t` become latches | 2, 3 |

- Mistake 3 is reported twice, by `CASEINCOMPLETE` and `LATCH`, because an incomplete `case` creates a latch
- Without `-Wall`, only five appeared: `IMPLICIT`, `WIDTHTRUNC`, `CASEINCOMPLETE` and the two `LATCH`.
  `BLKSEQ`, `UNUSEDSIGNAL` and `UNDRIVEN` appear only with `-Wall`
- Read the `WIDTHTRUNC` description as "the right-hand side needs 3 bits but got 4". `TRUNC` means truncate

## Fixing it

The following `good.v` fixes the six and removes the unused `spare` input.

```verilog
// good.v  bad.v with its mistakes fixed
module good (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [3:0] a,
    input  wire [1:0] sel,
    input  wire       en,
    output reg  [3:0] y,
    output reg  [3:0] cnt,
    output wire [3:0] z,
    output wire [3:0] w
);
    // 1 match the widths: say that the lower 3 bits are used
    wire [2:0] narrow;
    assign narrow = a[2:0];

    // 2 instead of else, assign a default value first
    always @(*) begin
        y = 4'd0;
        if (en) y = a;
    end

    // 3 write a default
    reg [3:0] t;
    always @(*) begin
        case (sel)
            2'd0:    t = 4'd1;
            2'd1:    t = 4'd2;
            default: t = 4'd0;
        endcase
    end

    // 4 a clocked always uses <=
    always @(posedge clk) begin
        if (!rst_n) cnt <= 4'd0;
        else        cnt <= cnt + 4'd1;
    end

    // 5 declare it
    wire flag;
    assign flag = a[0];
    assign z = {3'b000, flag};

    // 6 drive it (if it is not used, delete it)
    wire [3:0] floating;
    assign floating = 4'd0;
    assign w = floating | t | {1'b0, narrow};
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall good.v
```

No warnings appeared, only the three report lines, and the exit code was 0.

- For the `if` of mistake 2, instead of adding an `else`, a default value `y = 4'd0;` is assigned first. `y` is then set on every path
- Mistake 3 got a `default`. Make a habit of writing `default` even when no value is missed
- Mistake 4 now uses `<=`. A clocked `always` uses `<=`; a combinational `always @(*)` uses `=` (2-2, `06-fpga/02-sequential/02-nonblocking.md`)
- For mistake 6, deleting the signal is better if you do not mean to use it. Here it is driven with `4'd0` to show the warning going away

## Warnings kept on purpose

Sometimes an unused input is kept on purpose. Then wrap only that line in `lint_off` and write the reason.

```verilog
// off.v  silence an unused input, with the reason written
module off (
    input  wire       a,
    /* verilator lint_off UNUSEDSIGNAL */
    input  wire       spare,   // for future extension; not used now
    /* verilator lint_on UNUSEDSIGNAL */
    output wire       y
);
    assign y = a;
endmodule
```

`verilator --lint-only -Wall off.v` gave no warnings and exit code 0.
Keep the `lint_off` range to that one line. Silencing all warnings at the top of the file hides real mistakes too.

## Other common warnings

| Warning name | Code that triggers it | Fix |
| --- | --- | --- |
| `PINMISSING` | A port left unconnected in a module instance (no `.b(…)`) | Connect every port by name |
| `DECLFILENAME` | The file name differs from the module name | One module per file, with matching names |
| `WIDTHEXPAND` | A narrow value put into a wider signal (upper bits filled with 0) | Match the widths. If intended, write `{ 0, x }` |

- `PINMISSING`, `DECLFILENAME` and `WIDTHEXPAND` were confirmed by linting other small circuits with the same Verilator 5.042
- Using an undeclared signal **inside an expression** gives not a warning but `%Error: Can't find definition of variable`, and the lint stops there.
  Only on the left-hand side (`assign flag = …`) does it become the `IMPLICIT` warning

## Instrument settings

This exercise is not built, so no instrument is used. Lint is a check you only type on the PC, and it produces no waveform.

## Values to check

| Command | Exit code | Output |
| --- | --- | --- |
| `verilator --lint-only -Wall bad.v` | 1 | 9 warnings (`IMPLICIT` `WIDTHTRUNC` `BLKSEQ` ×2 `UNUSEDSIGNAL` `UNDRIVEN` `CASEINCOMPLETE` `LATCH` ×2) |
| `verilator --lint-only bad.v` (no `-Wall`) | 1 | 5 warnings |
| `verilator --lint-only -Wall good.v` | 0 | only the three report lines |
| `verilator --lint-only -Wall off.v` | 0 | no warnings |

- When you write your own circuit, always run the lint with `-Wall` before looking at waveforms. Make zero warnings the condition for the next step
- The number of warnings can change with the Verilator version. The numbers in this exercise are from Verilator 5.042

## Verification by simulation

The tool is Verilator 5.042 (the same version as the text). The three files of the text are in `sim/07-verilator-lint-bad.v`, `sim/07-verilator-lint-good.v` and `sim/07-verilator-lint-off.v`.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| `bad.v` with `-Wall` | exit code 1, 9 warnings | exit code 1, 9 (warning names and line numbers as in the table) | Agrees |
| `bad.v` without `-Wall` | 5 warnings | 5 (`IMPLICIT` `WIDTHTRUNC` `CASEINCOMPLETE` `LATCH` ×2) | Agrees |
| `good.v` | no warnings, exit code 0 | no warnings, exit code 0 | Agrees |
| `off.v` | no warnings, exit code 0 | no warnings, exit code 0 | Agrees |
| `PINMISSING` `DECLFILENAME` `WIDTHEXPAND` | appear | each warning appeared with three small circuits | Agrees |
| An undeclared name used inside an expression | `%Error: Can't find definition of variable` | the same error | Agrees |

## Sources

Original work. The warning names and meanings follow "Errors and Warnings" in the [Verilator manual](https://veripool.org/guide/latest/).
