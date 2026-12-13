---
book: fpga
chapter: 11
id: 11-6
title: Writing an assembler
tier: 200
source: 自作
board: —
device: SIM
ja: 1f27105eef5781206759ca1cfc88f423c6d53df7
---

# 11-6 Writing an assembler

This exercise runs only with Python, Verilator (and iverilog) on a PC. Nothing is built, so there is no wiring diagram and no Analog Discovery 3.
In place of the oscilloscope, the waveform of the assembled program running is drawn in the form of a logic analyzer screen.

In 11-5 the hex was written by hand from the instruction table. Even with 8 instructions, counting the jump addresses again is tedious, and when one is off, everything after it is off.
An **assembler** is a tool that turns instructions written as text, such as `JZ done`, into machine code. The assembler also counts the address of a label (`done:`).

In this exercise you write a small assembler, `asm.py`, in Python.

- It is built so that **the instruction table can be swapped**, and it handles four: TD4 (5-8), TD4X (11-5), the 8-bit CPU of 11-11 (`cpu8`) and the one with interrupts of 11-10 (`cpu8i`)
- The output is hex that Verilog's `$readmemh` reads as it is (one word per line)
- Unit tests (Python's `unittest`) are included, and the output is fed to `td4x_rom` of 11-5 and run on Verilator and iverilog to check it

## How to write a program

```text
label:  instruction operand, operand      ; comment
        .org  address        place from here
        .db   value, value, ...    place one word each
        .equ  name, value       give a name to a value
```

- A value is decimal (`12`), hex (`0x0C`), binary (`0b1100`), a label, a `.equ` name, or these joined with `+` and `-`
- Instructions and operands may be upper or lower case. Register names (`A` `B`) cannot be labels
- A negative number becomes two's complement. TD4's `ADD B,-1` gives the same word as `ADD B,15`

## Reading twice

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/plantuml/06-assembler.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Pass 1 fixes the label addresses, pass 2 makes the words. The output goes into the ROM by $readmemh

rectangle "sum.s\n(program as text)" as SRC #E8F0FE
rectangle "Pass 1\nadd up the size of each line\nand fix the label addresses" as P1 #FFF8E1
rectangle "Pass 2\nlook up the instruction table,\ncompute values, make words" as P2 #FFF8E1
rectangle "sum.hex\none word per line" as HEX #E6F4EA
rectangle "$readmemh\nROM of td4x_rom" as ROM #F3E5F5

SRC --> P1
P1 --> P2 : symbol table
SRC --> P2
P2 --> HEX
HEX --> ROM
@enduml
```

</details>

A jump target label is often written further down (for `JZ done`, `done:` has not been read yet).
So pass 1 makes no words; it only adds up how many words each line becomes and fixes the label addresses. Pass 2 looks up the instruction table and makes the words.

## Instruction table

An instruction table is a list of "name, operand form, code". In the operand form, `imm` is a value (an immediate or an address), and `A` `B` stand for those letters themselves.
`MOV A,B` and `MOV A,5` have the same name and the same number of operands, but they are different instructions depending on whether the second is `B` (a register name) or a value.

| Instruction table | 1 word | Instruction size | Memory | Exercise |
| --- | --- | --- | --- | --- |
| `td4` | 8 bits (upper 4 the instruction, lower 4 the immediate) | 1 word | 16 words | 5-8 |
| `td4x` | (same) | 1 word | 16 words | 11-5 |
| `cpu8` | 8 bits | 2 words (1 instruction word + 1 operand word) | 256 words | 11-11 |
| `cpu8i` | (same) | 2 words | 256 words | 11-10 |

## Python

`asm.py`:

```python
#!/usr/bin/env python3
"""asm.py  Assembler for small CPUs (11-6).

Swap the instruction table to handle four: TD4 (5-8), TD4X (11-5), cpu8 (11-11), cpu8i (11-10).
The output is hex readable by Verilog's $readmemh (one word per line).

    python3 asm.py --isa td4x sum.s -o sum.hex
    python3 asm.py --isa cpu8 mul.s --list

Syntax (one per line):
    label:  MNEMONIC operand, operand   ; comment
    .org  address       place from here
    .db   value, value, ...   place one word each
    .equ  name, value   give a name to a value
A value is decimal, 0x (hex), 0b (binary), a label, a .equ name, and + and - of these.
"""
from __future__ import annotations

import argparse
import re
import sys
from dataclasses import dataclass

IMM = "imm"  # operand type: a value (immediate or address). Others are the letters themselves, like "A" "B"


@dataclass(frozen=True)
class Isa:
    """Instruction table. layout "nibble": 1 word = upper 4 bits instruction + lower 4 bits immediate (TD4).
    "byte2": 2 words, 1 instruction word + 1 operand word (cpu8)."""

    name: str
    mem_words: int
    layout: str
    table: tuple[tuple[str, tuple[str, ...], int], ...]

    @property
    def imm_bits(self) -> int:
        return 4 if self.layout == "nibble" else 8

    @property
    def size(self) -> int:
        return 1 if self.layout == "nibble" else 2

    def registers(self) -> set[str]:
        return {o for _, ops, _ in self.table for o in ops if o != IMM}


TD4_TABLE = (
    ("ADD", ("A", IMM), 0x0),
    ("MOV", ("A", "B"), 0x1),
    ("IN", ("A",), 0x2),
    ("MOV", ("A", IMM), 0x3),
    ("MOV", ("B", "A"), 0x4),
    ("ADD", ("B", IMM), 0x5),
    ("IN", ("B",), 0x6),
    ("MOV", ("B", IMM), 0x7),
    ("OUT", ("B",), 0x9),
    ("OUT", (IMM,), 0xB),
    ("JNC", (IMM,), 0xE),
    ("JMP", (IMM,), 0xF),
)
TD4X_EXTRA = (
    ("OUT", ("A",), 0x8),
    ("ADD", ("A", "B"), 0xA),
    ("JZ", (IMM,), 0xC),
    ("SUB", ("A", "B"), 0xD),
)
CPU8_TABLE = (
    ("NOP", (), 0x00),
    ("LDI", (IMM,), 0x01),
    ("LD", (IMM,), 0x02),
    ("ST", (IMM,), 0x03),
    ("ADD", (IMM,), 0x04),
    ("SUB", (IMM,), 0x05),
    ("ADDI", (IMM,), 0x06),
    ("SUBI", (IMM,), 0x07),
    ("AND", (IMM,), 0x08),
    ("OR", (IMM,), 0x09),
    ("XOR", (IMM,), 0x0A),
    ("SHL", (), 0x0B),
    ("SHR", (), 0x0C),
    ("JMP", (IMM,), 0x10),
    ("JZ", (IMM,), 0x11),
    ("JNZ", (IMM,), 0x12),
    ("JC", (IMM,), 0x13),
    ("JNC", (IMM,), 0x14),
    ("IN", (), 0x18),
    ("OUT", (), 0x19),
    ("HLT", (), 0x1F),
)
CPU8I_EXTRA = (
    ("EI", (), 0x20),
    ("DI", (), 0x21),
    ("RETI", (), 0x22),
)

ISAS = {
    "td4": Isa("td4", 16, "nibble", TD4_TABLE),
    "td4x": Isa("td4x", 16, "nibble", TD4_TABLE + TD4X_EXTRA),
    "cpu8": Isa("cpu8", 256, "byte2", CPU8_TABLE),
    "cpu8i": Isa("cpu8i", 256, "byte2", CPU8_TABLE + CPU8I_EXTRA),
}


class AsmError(Exception):
    """An error with its line number."""

    def __init__(self, line_no: int, message: str):
        super().__init__(f"{line_no}: {message}")
        self.line_no = line_no
        self.message = message


@dataclass(frozen=True)
class Line:
    no: int          # number of the source line (from 1)
    text: str        # the source line with the comment (from ; on) removed
    label: str | None
    op: str | None   # instruction or directive (upper case)
    args: tuple[str, ...]


@dataclass(frozen=True)
class Word:
    addr: int
    value: int
    line: Line


NAME_RE = re.compile(r"[A-Za-z_][A-Za-z0-9_]*$")
TOKEN_RE = re.compile(r"\s*([+-])?\s*([^+\-\s]+)")


def parse_line(no: int, raw: str) -> Line:
    code = raw.split(";", 1)[0].rstrip()
    text = code.strip()
    label = None
    if ":" in text:
        head, text = text.split(":", 1)
        head = head.strip()
        if not NAME_RE.match(head):
            raise AsmError(no, f"not a valid label name: {head!r}")
        label = head
        text = text.strip()
    if not text:
        return Line(no, code, label, None, ())
    parts = text.split(None, 1)
    op = parts[0].upper()
    args = tuple(a.strip() for a in parts[1].split(",")) if len(parts) > 1 else ()
    if any(a == "" for a in args):
        raise AsmError(no, "empty operand")
    return Line(no, code, label, op, args)


def parse_number(tok: str) -> int | None:
    t = tok.lower()
    try:
        if t.startswith("0x"):
            return int(t[2:], 16)
        if t.startswith("0b"):
            return int(t[2:], 2)
        if t.isdigit():
            return int(t, 10)
    except ValueError:
        return None
    return None


def evaluate(expr: str, symbols: dict[str, int], no: int) -> int:
    """Compute a value expression (terms joined with + and -)."""
    pos, total, first = 0, 0, True
    expr = expr.strip()
    while pos < len(expr):
        m = TOKEN_RE.match(expr, pos)
        if not m or (m.group(1) is None and not first):
            raise AsmError(no, f"cannot read expression: {expr!r}")
        sign = -1 if m.group(1) == "-" else 1
        tok = m.group(2)
        val = parse_number(tok)
        if val is None:
            if not NAME_RE.match(tok):
                raise AsmError(no, f"neither a number nor a name: {tok!r}")
            if tok not in symbols:
                raise AsmError(no, f"undefined name: {tok}")
            val = symbols[tok]
        total += sign * val
        pos, first = m.end(), False
    if first:
        raise AsmError(no, "no value")
    return total


def fit(value: int, bits: int, no: int) -> int:
    """Fit into bits bits. A negative number becomes two's complement (-1 -> all ones)."""
    lo, hi = -(1 << (bits - 1)), (1 << bits) - 1
    if not lo <= value <= hi:
        raise AsmError(no, f"value {value} does not fit in {bits} bits ({lo} to {hi})")
    return value & ((1 << bits) - 1)


def match(isa: Isa, line: Line) -> tuple[int, tuple[str, ...]]:
    """Find the row of the instruction table whose name and operand form match. Return (code, value operands)."""
    regs = isa.registers()
    names = {m for m, _, _ in isa.table}
    if line.op not in names:
        raise AsmError(line.no, f"unknown instruction: {line.op}")
    for mnem, pattern, code in isa.table:
        if mnem != line.op or len(pattern) != len(line.args):
            continue
        values = []
        for want, got in zip(pattern, line.args):
            if want == IMM:
                if got.upper() in regs:
                    break
                values.append(got)
            elif got.upper() != want:
                break
        else:
            return code, tuple(values)
    forms = [f"{m} {','.join(p)}".strip() for m, p, _ in isa.table if m == line.op]
    raise AsmError(line.no, f"operand form of {line.op} does not match. Allowed forms: {' / '.join(forms)}")


def assemble(source: str, isa: Isa) -> tuple[list[Word], dict[str, int]]:
    """Read twice. Pass 1 fixes the label addresses, pass 2 makes the words."""
    lines = [parse_line(i + 1, raw) for i, raw in enumerate(source.splitlines())]
    regs = isa.registers()

    symbols: dict[str, int] = {}
    addr = 0
    for ln in lines:
        if ln.label is not None:
            if ln.label.upper() in regs:
                raise AsmError(ln.no, f"a register name cannot be a label: {ln.label}")
            if ln.label in symbols:
                raise AsmError(ln.no, f"label defined twice: {ln.label}")
            symbols[ln.label] = addr
        if ln.op is None:
            continue
        if ln.op == ".ORG":
            if len(ln.args) != 1:
                raise AsmError(ln.no, ".org takes one value")
            new = evaluate(ln.args[0], symbols, ln.no)
            if new < addr:
                raise AsmError(ln.no, f".org {new} is before the current address {addr}")
            addr = new
        elif ln.op == ".EQU":
            if len(ln.args) != 2 or not NAME_RE.match(ln.args[0]):
                raise AsmError(ln.no, ".equ is written as name, value")
            if ln.args[0].upper() in regs:
                raise AsmError(ln.no, f"a register name cannot be a .equ name: {ln.args[0]}")
            if ln.args[0] in symbols:
                raise AsmError(ln.no, f"name defined twice: {ln.args[0]}")
            symbols[ln.args[0]] = evaluate(ln.args[1], symbols, ln.no)
        elif ln.op == ".DB":
            if not ln.args:
                raise AsmError(ln.no, ".db takes one or more values")
            addr += len(ln.args)
        else:
            match(isa, ln)          # stop on an unknown instruction already in pass 1
            addr += isa.size

    words: list[Word] = []
    addr = 0
    for ln in lines:
        if ln.op is None or ln.op == ".EQU":
            continue
        if ln.op == ".ORG":
            addr = evaluate(ln.args[0], symbols, ln.no)
            continue
        if ln.op == ".DB":
            for a in ln.args:
                words.append(Word(addr, fit(evaluate(a, symbols, ln.no), 8, ln.no), ln))
                addr += 1
            continue
        code, values = match(isa, ln)
        imm = fit(evaluate(values[0], symbols, ln.no), isa.imm_bits, ln.no) if values else 0
        if isa.layout == "nibble":
            words.append(Word(addr, (code << 4) | imm, ln))
        else:
            words.append(Word(addr, code, ln))
            words.append(Word(addr + 1, imm, ln))
        addr += isa.size

    for w in words:
        if w.addr >= isa.mem_words:
            raise AsmError(w.line.no, f"address {w.addr} is outside the memory ({isa.mem_words} words)")
    return words, symbols


def to_image(words: list[Word], isa: Isa) -> list[int]:
    image = [0] * isa.mem_words
    for w in words:
        image[w.addr] = w.value
    return image


def to_readmemh(words: list[Word], isa: Isa, title: str) -> str:
    """$readmemh form. Write every word of the memory, one per line, and add the source line as a comment to the first word of each line."""
    head: dict[int, Word] = {}
    seen: set[int] = set()
    for w in words:
        if w.line.no not in seen:
            seen.add(w.line.no)
            head[w.addr] = w
    out = [f"// {title}"]
    for addr, value in enumerate(to_image(words, isa)):
        w = head.get(addr)
        note = f" // {addr:02X}: {w.line.text.strip()}" if w else ""
        out.append(f"{value:02X}{note}")
    return "\n".join(out) + "\n"


def listing(words: list[Word]) -> str:
    """Table of address, word and source line. A 2-word instruction (cpu8) goes on one line."""
    rows, i = [], 0
    while i < len(words):
        w = words[i]
        if w.line.op != ".DB" and i + 1 < len(words) and words[i + 1].line is w.line:
            rows.append(f"{w.addr:02X}  {w.value:02X} {words[i + 1].value:02X}  {w.line.text}")
            i += 2
        else:
            rows.append(f"{w.addr:02X}  {w.value:02X}     {w.line.text}")
            i += 1
    return "\n".join(rows) + "\n"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Assembler for small CPUs (11-6)")
    ap.add_argument("source")
    ap.add_argument("--isa", choices=sorted(ISAS), required=True)
    ap.add_argument("-o", "--output", help="file to write the $readmemh hex to (screen if omitted)")
    ap.add_argument("--list", action="store_true", help="print a table of address, word and source line")
    args = ap.parse_args(argv)
    isa = ISAS[args.isa]
    try:
        with open(args.source, encoding="utf-8") as f:
            source = f.read()
        words, _ = assemble(source, isa)
    except AsmError as e:
        print(f"{args.source}:{e.line_no}: {e.message}", file=sys.stderr)
        return 1
    except OSError as e:
        print(f"{args.source}: cannot read: {e.strerror}", file=sys.stderr)
        return 1
    text = to_readmemh(words, isa, f"asm.py --isa {isa.name} {args.source}")
    if args.list:
        sys.stdout.write(listing(words))
    if args.output:
        with open(args.output, "w", encoding="utf-8") as f:
            f.write(text)
    elif not args.list:
        sys.stdout.write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
```

- Errors are gathered in `AsmError`, which stops with the line number. The screen shows `file:line: what is wrong` (the same form as a compiler, so an editor can jump to the line)
- Because the instruction size is in `Isa.size`, the label counting of pass 1 is the same code for TD4 and cpu8
- The `$readmemh` file holds every word of the memory. Filling the missing words with `00` keeps the simulator from saying "too few words"

## Unit tests

`test_asm.py` has 30 tests. They check every instruction of the tables, programs A and B of 5-8, agreement with the hand-written hex of 11-5, labels and directives,
9 kinds of error, and the output format. Here are the error tests.

```python
class TestErrors(unittest.TestCase):
    def assert_error(self, src: str, isa, line_no: int, fragment: str):
        with self.assertRaises(asm.AsmError) as cm:
            asm.assemble(src, isa)
        self.assertEqual(cm.exception.line_no, line_no)
        self.assertIn(fragment, cm.exception.message)

    def test_unknown_mnemonic(self):
        self.assert_error("JMP 0\nFOO 1\n", TD4, 2, "unknown instruction")

    def test_wrong_operand_form(self):
        self.assert_error("MOV B, B\n", TD4, 1, "operand form")

    def test_immediate_out_of_range(self):
        self.assert_error("MOV A, 16\n", TD4, 1, "does not fit in 4 bits")
        self.assert_error("LDI 256\n", CPU8, 1, "does not fit in 8 bits")

    def test_undefined_label(self):
        self.assert_error("JMP nowhere\n", TD4, 1, "undefined")

    def test_duplicate_label(self):
        self.assert_error("x: JMP x\nx: JMP x\n", TD4, 2, "twice")

    def test_register_name_as_label(self):
        # operands are not case sensitive, so a is treated the same as A
        self.assert_error("a: JMP 0\n", TD4, 1, "register name")
        self.assert_error(".equ B, 3\n", TD4, 1, "register name")

    def test_program_too_big(self):
        self.assert_error("JMP 0\n" * 17, TD4, 17, "outside the memory (16 words)")

    def test_org_backwards(self):
        self.assert_error(".org 4\nJMP 0\n.org 2\n", TD4, 3, "before")

    def test_bad_expression(self):
        self.assert_error("MOV A, 1 2\n", TD4, 1, "cannot read expression")

```

| Test group | Count | What it checks |
| --- | --- | --- |
| `TestTd4` | 6 | the words of the 12 instructions follow the instruction table of 5-8. The same words as programs A and B of 5-8. Lower case, spaces, negative numbers. TD4X instructions are errors with `td4` |
| `TestTd4x` | 4 | the words of the 4 added instructions. `sum.s` `cmp.s` give all 16 words the same as the hand-written `sum.hex` `cmp.hex` of 11-5 |
| `TestLabelsAndDirectives` | 5 | labels before and after, `.equ` and expressions, `.org` and `.db`, lines with only a label, the symbol table |
| `TestErrors` | 9 | the excerpt above |
| `TestCpu8` | 4 | 2-word instructions, the codes of all 21 instructions, `EI` `DI` `RETI` only in `cpu8i`, negative operands |
| `TestOutput` | 2 | the number of lines and the comments of `$readmemh`, the screen output and return value on an error |

## Programs to assemble

`sum.s` and `cmp.s` are the two programs of 11-5 rewritten as text.

```text
; sum.s  add 5+4+3+2+1 into A and put it on OUT (same machine code as 05-td4x-sum.hex of 11-5)
        MOV A, 0
        MOV B, 5
loop:   ADD A, B        ; A ← A + B
        ADD B, -1       ; B ← B - 1 (same as adding 15). Zero flag when it reaches 0
        JZ  done
        JMP loop
done:   OUT A
halt:   JMP halt
```

```text
; cmp.s  OUT 1 if IN is LIMIT or more, 0 if less (same as 05-td4x-cmp.hex of 11-5)
        .equ LIMIT, 5
start:  IN  A
        MOV B, LIMIT
        SUB A, B        ; no borrow (A >= LIMIT) sets the carry
        JNC less
        OUT 1
        JMP start
less:   OUT 0
        JMP start
```

Two programs written with only the 12 TD4 instructions. `led.s` is program A of 5-8 written as text; `timer.s` counts B from 0 to 15 on OUT
and stops on the carry.

```text
; led.s  program A of 5-8 (puts out 9 LED patterns and returns to the start). Only the 12 TD4 instructions
start:  OUT 0b0011
        OUT 0b0110
        OUT 0b1100
        OUT 0b1000
        OUT 0b1000
        OUT 0b1100
        OUT 0b0110
        OUT 0b0011
        OUT 0b0001
        JMP start
```

```text
; timer.s  increase OUT by one, and tell with JNC when the carry after 15 returns it to 0 (12 TD4 instructions)
;          put B on OUT, add 1 to B. No carry: back to the start; carry: set OUT to 0b1111 and stop
start:  OUT B
        ADD B, 1
        JNC start
        OUT 0b1111
halt:   JMP halt
```

Look at the addresses and words with `--list`.

```bash
# bash on WSL2
python3 asm.py --isa td4x sum.s --list
python3 asm.py --isa td4x sum.s -o sum.hex
```

```text
00  30             MOV A, 0
01  75             MOV B, 5
02  A0     loop:   ADD A, B
03  5F             ADD B, -1
04  C6             JZ  done
05  F2             JMP loop
06  80     done:   OUT A
07  F7     halt:   JMP halt
```

The words are the same as `30 75 A0 5F C6 F2 80 F7` written by hand in 11-5. The start of `sum.hex` is as follows.

```text
// asm.py --isa td4x sum.s
30 // 00: MOV A, 0
75 // 01: MOV B, 5
A0 // 02: loop:   ADD A, B
5F // 03: ADD B, -1
```

A program with an error stops with the line number and the reason (return value 1).

```text
bad.s:1: value 16 does not fit in 4 bits (-8 to 15)
bad.s:2: undefined name: strat
bad.s:1: operand form of ADD does not match. Allowed forms: ADD A,imm / ADD B,imm
```

The third line is what you get when TD4X's `ADD A,B` is assembled with `--isa td4`.

## Running it from the ROM

The testbench `tb_asm.v` makes `td4x_rom` of 11-5 read a file given by `+rom=`, runs it for a set number of clocks and checks OUT.
TD4X contains the 12 TD4 instructions as they are, so `led.s` `timer.s` assembled with `td4` also run on the same circuit.

```verilog
// tb_asm.v  feed the assembler output (.hex) to td4x_rom (11-5) and run it (11-6)
//   +rom=<.hex>  file to read            +in=<0-15>      input port
//   +cycles=<N>  clocks to run           +expect=<0-15>  last OUT
//   +seq=<string of hex digits>  OUT for each clock (from the first; compared if given)
//   +vcd         keep the waveform in asm.vcd
`timescale 1us/1ns
module tb_asm;
    reg        clock = 0;
    reg        reset_n = 1;
    reg  [3:0] in_port = 0;
    wire [3:0] pc, out_port;
    wire [7:0] op;
    wire       fc, fz;
    td4x_rom #(.ROMFILE("none.hex")) dut (.clock(clock), .reset_n(reset_n), .in_port(in_port),
        .pc_out(pc), .op(op), .out_port(out_port), .flag_c(fc), .flag_z(fz));

    integer        cycles, expect_out, in_val, i, nseq, ng;
    reg [8*64-1:0] seq;
    reg [7:0]      ch;
    reg [3:0]      want;

    initial begin
        ng = 0;
        if (!$value$plusargs("cycles=%d", cycles)) cycles = 32;
        if (!$value$plusargs("in=%d", in_val)) in_val = 0;
        if (!$value$plusargs("expect=%d", expect_out)) expect_out = -1;
        seq = 0;
        nseq = 0;
        if ($value$plusargs("seq=%s", seq))
            for (i = 0; i < 64; i = i + 1) if (seq[8*i +: 8] != 8'd0) nseq = i + 1;
        in_port = in_val[3:0];
        if ($test$plusargs("vcd")) begin
            $dumpfile("asm.vcd");
            $dumpvars(0, tb_asm);
        end
        #1 reset_n = 0;
        #4 reset_n = 1;
        #5;
        for (i = 0; i < cycles; i = i + 1) begin
            clock = 1; #5; clock = 0; #5;
            if (i < nseq) begin
                ch = seq[8*(nseq-1-i) +: 8];             // the leftmost character is clock 1
                want = (ch >= "a") ? ch - "a" + 10 : (ch >= "A") ? ch - "A" + 10 : ch - "0";
                if (out_port !== want) begin
                    $display("  OUT at clock %0d = %h (expected %h)", i + 1, out_port, want);
                    ng = ng + 1;
                end
            end
        end
        if (expect_out >= 0 && out_port !== expect_out[3:0]) ng = ng + 1;
        $display("after %0d clocks: PC = %0d, OUT = %0d%s", cycles, pc, out_port,
                 (ng == 0) ? "  PASS" : "  FAIL");
        $finish;
    end
endmodule
```

## Run it

```bash
# bash on WSL2
cd 06-fpga/11-cpu/sim
sh 06-asm-run.sh
```

`06-asm-run.sh` runs, in order: the unit tests, assembling the 4 programs, building the testbench with Verilator and iverilog, and running 6 cases on both.
In the sim folder, `asm.py` `test_asm.py` `tb_asm.v` and the 4 `.s` files of the text are stored with `06-` in front of their names.

```text
Ran 30 tests in 0.003s

OK
sum.s            (verilator): after 30 clocks: PC = 7, OUT = 15  PASS
sum.s            (iverilog): after 30 clocks: PC = 7, OUT = 15  PASS
cmp.s  IN=3      (verilator): after 6 clocks: PC = 0, OUT = 0  PASS
cmp.s  IN=3      (iverilog): after 6 clocks: PC = 0, OUT = 0  PASS
cmp.s  IN=5      (verilator): after 6 clocks: PC = 0, OUT = 1  PASS
cmp.s  IN=5      (iverilog): after 6 clocks: PC = 0, OUT = 1  PASS
cmp.s  IN=12     (verilator): after 6 clocks: PC = 0, OUT = 1  PASS
cmp.s  IN=12     (iverilog): after 6 clocks: PC = 0, OUT = 1  PASS
led.s  (A of 5-8) (verilator): after 20 clocks: PC = 0, OUT = 1  PASS
led.s  (A of 5-8) (iverilog): after 20 clocks: PC = 0, OUT = 1  PASS
timer.s          (verilator): after 52 clocks: PC = 4, OUT = 15  PASS
timer.s          (iverilog): after 52 clocks: PC = 4, OUT = 15  PASS
PASS (all)
```

- For `led.s`, the OUT sequence of 20 clocks was compared with `+seq=36C88C631136C88C6311`. It is two rounds of the 3, 6, C, 8, 8, C, 6, 3, 1, 1 seen in 5-8
- For `timer.s`, OUT at each clock was compared with `+seq=000111…FFFFF` (50 characters). Deliberately wrong `+seq` or `+expect` was also checked to give `FAIL`

## Simulated waveforms

`timer.s` was run with `+vcd`, and the VCD was read and drawn in the same form as a logic analyzer screen (simulated values).
The clock of 10 µs is a value set in the testbench.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/06-assembler.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 timer.s adds 1 to OUT every 3 clocks, stops on carry
device: generic
time: 60us/div
signals:
  CLK: edges 0s=0 10us=1 15us=0 20us=1 25us=0 30us=1 35us=0 40us=1 45us=0 50us=1 55us=0 60us=1 65us=0 70us=1 75us=0 80us=1 85us=0 90us=1 95us=0 100us=1 105us=0 110us=1 115us=0 120us=1 125us=0 130us=1 135us=0 140us=1 145us=0 150us=1 155us=0 160us=1 165us=0 170us=1 175us=0 180us=1 185us=0 190us=1 195us=0 200us=1 205us=0 210us=1 215us=0 220us=1 225us=0 230us=1 235us=0 240us=1 245us=0 250us=1 255us=0 260us=1 265us=0 270us=1 275us=0 280us=1 285us=0 290us=1 295us=0 300us=1 305us=0 310us=1 315us=0 320us=1 325us=0 330us=1 335us=0 340us=1 345us=0 350us=1 355us=0 360us=1 365us=0 370us=1 375us=0 380us=1 385us=0 390us=1 395us=0 400us=1 405us=0 410us=1 415us=0 420us=1 425us=0 430us=1 435us=0 440us=1 445us=0 450us=1 455us=0 460us=1 465us=0 470us=1 475us=0 480us=1 485us=0 490us=1 495us=0 500us=1 505us=0 510us=1 515us=0 520us=1 525us=0
  RST_N: edges 0s=1 1us=0 5us=1
  PC2: edges 0s=0 490us=1
  PC1: edges 0s=0 20us=1 30us=0 50us=1 60us=0 80us=1 90us=0 110us=1 120us=0 140us=1 150us=0 170us=1 180us=0 200us=1 210us=0 230us=1 240us=0 260us=1 270us=0 290us=1 300us=0 320us=1 330us=0 350us=1 360us=0 380us=1 390us=0 410us=1 420us=0 440us=1 450us=0 470us=1 490us=0
  PC0: edges 0s=0 10us=1 20us=0 40us=1 50us=0 70us=1 80us=0 100us=1 110us=0 130us=1 140us=0 160us=1 170us=0 190us=1 200us=0 220us=1 230us=0 250us=1 260us=0 280us=1 290us=0 310us=1 320us=0 340us=1 350us=0 370us=1 380us=0 400us=1 410us=0 430us=1 440us=0 460us=1 470us=0 480us=1 490us=0
  C: edges 0s=0 470us=1 480us=0
  OUT3: edges 0s=0 250us=1
  OUT2: edges 0s=0 130us=1 250us=0 370us=1
  OUT1: edges 0s=0 70us=1 130us=0 190us=1 250us=0 310us=1 370us=0 430us=1
  OUT0: edges 0s=0 40us=1 70us=0 100us=1 130us=0 160us=1 190us=0 220us=1 250us=0 280us=1 310us=0 340us=1 370us=0 400us=1 430us=0 460us=1
buses:
  PC: PC2..PC0 hex
  OUT: OUT3..OUT0 hex
cursors: [45us, 465us]
```

</details>

## Values to check (values obtained by running the simulation)

| Measure | Expected value | What it shows |
| --- | --- | --- |
| words of `sum.s` | `30 75 A0 5F C6 F2 80 F7` | the same as the hand-written words of 11-5. The assembler counted the label addresses |
| words of `cmp.s` | `20 75 D0 E6 B1 F0 B0 F0` | `.equ LIMIT, 5` went into the immediate |
| X1 of Fig. 2 (45 µs) | OUT = 1, PC = 1 | `OUT B` at the 4th clock put out 1 |
| X2 of Fig. 2 (465 µs) | OUT = 0xF, ΔX (delta X) = 420 µs = 42 clocks | 3 instructions (`OUT B` `ADD B,1` `JNC`) per increment × 14 |
| C in Fig. 2 | 1 only for 470–480 µs | 15 + 1 gave a carry, and `JNC` fell through without jumping |
| PC in Fig. 2 | stays 4 from 490 µs | stopped at `JMP halt` |

## Verification by simulation

`sim/06-asm-run.sh` was run with Python 3.12, Verilator 5.042 and iverilog 12.
The files are `sim/06-asm.py` `sim/06-asm-test.py` `sim/06-asm-tb.v` and `sim/06-td4x-sum.s` `sim/06-td4x-cmp.s` `sim/06-td4-led.s` `sim/06-td4-timer.s`
(the circuit that runs them is `sim/05-td4x.v`).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| unit tests | 30 | `Ran 30 tests` `OK` | Agrees |
| `sum.s` `cmp.s` and the hand-written hex of 11-5 | all 16 words the same | the 2 unit tests passed | Agrees |
| error output | line number and reason | the 3 lines in the text | Agrees |
| 6 cases on Verilator / iverilog | all PASS | all PASS (12 runs) | Agrees |
| deliberately wrong `+seq` `+expect` | give FAIL | prints `OUT at clock 5 = 8 (expected 9)` and FAIL | Agrees |
| waveform of Fig. 2 | OUT goes up by 1 every 30 µs from 40 µs, F at 460 µs, C at 470–480 µs | the same | Agrees |

The assembler is a tool that runs in Python on a PC, so there is no hardware check.

## Sources

Original work. An assembler that reads twice to resolve labels is the standard way to build an assembler.
The `$readmemh` format (hex separated by spaces or newlines, `//` and after is a comment) follows the IEEE 1364 Verilog standard.

See also: [Assembler (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/アセンブラ)
