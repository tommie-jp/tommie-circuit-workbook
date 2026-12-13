---
book: fpga
chapter: 14
id: 14-12
title: Making Hello with ed and cc — through the 1975 C compiler
tier: 300
source: 自作 (道具とページは tommie-jp/soft-fpga、MIT。CPU の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権表示だけがある。動かす ed と cc は UNIX V6 (Caldera の 2002 年のライセンス) の物で、cc.c から変数の名前と段の順だけを引いた)
board: —
device: WEB
ja: 51db352b73986eeea6c64b76377658c41ac6c9fb
---

# 14-12 Making Hello with ed and cc — through the 1975 C compiler

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the browser and nothing is built, so there is nothing to wire.

> [!NOTE]
> The steps were run from the start by opening the public page in a browser (Playwright's Chromium 149 on a Linux PC) (2026-11-22).
> The clock counts were taken by running the test Wasm under Node 24, loaded with the public page's disk (`sim/12-cc-hello.mjs`).
> The public page's disk has a free-list bug, and changing the steps garbles files. The steps of this exercise were written after checking an order that does not garble them. How to fix it is at the end.

In 11-8 and 11-9, BASIC and CP/M ran on a home-made 8-bit CPU.
In this exercise you type source with an editor inside the PDP-11 model, turn it into machine code with the compiler inside it, and run it on the spot.
The editor is `ed` and the compiler is Dennis Ritchie's C compiler `cc`; both were in the 1975 distribution.

Passing 4 lines of source takes about 12 seconds in the browser. In that time the CPU RTL runs about 25 million clocks, and the compiler's 4 programs run in turn.

In this exercise you

1. type `hello.c` with `ed`
2. pass it through `cc` and run `a.out`
3. learn the 4 programs `cc` calls and the intermediate files
4. read the contents of the resulting `a.out` in octal
5. see a file garbled by the disk's free-list bug, and fix it with V6 tools

## The programs cc calls

`cc` is not the compiler itself but a small program that calls the stages in turn. The order of the stages and the intermediate files were read from the V6 source (`/usr/source/s1/cc.c`) and drawn as a figure.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/plantuml/12-ed-cc-hello.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The 4 programs cc hello.c calls — intermediate files are made in /tmp and deleted

rectangle "hello.c\n(39 bytes)" as SRC #FFF8E1
rectangle "/lib/c0 (15,352 bytes)\nreads tokens and syntax" as C0 #E6F4EA
rectangle "/lib/c1 (21,814 bytes)\nemits PDP-11 assembly" as C1 #E6F4EA
rectangle "/bin/as (5,748 bytes)\nmakes machine code" as AS #E6F4EA
rectangle "/bin/ld (6,194 bytes)\nlinks /lib/crt0.o and /lib/libc.a\ninto a.out" as LD #E6F4EA
rectangle "a.out\n(1,190 bytes)" as OUT #FFF8E1

SRC --> C0
C0 --> C1 : /tmp/ctm1a, ctm2a\n(intermediate form)
C1 --> AS : /tmp/ctm3a\n(assembly)
AS --> LD : hello.o
LD --> OUT
@enduml
```

</details>

- `cc` itself is 7,186 bytes. It runs the 4 stages one at a time with `fork` and `exec` (14-7) and waits for each to finish
- With `-O`, `/lib/c2` (8,188 bytes) comes in between `c1` and `as` and trims waste from the assembly. Without it, `c2` does not run
- The preprocessor that handles `#include` and `#define` is inside `cc`. It works only when the first character of the source is `#`. `hello.c` starts with `main()`, so it does not go through the preprocessor
- With `-S`, it keeps the assembly `c1` emitted in `hello.s` and finishes without calling `as` and `ld`
- `/lib/crt0.o` (112 bytes) is the few instructions that run first in the program. It calls `main` and does `exit` when it returns. Its first instruction is looked at in 14-11
- There are 5 intermediate files (`/tmp/ctm0a`–`ctm4a`), deleted at the end. Small files are made and deleted within a short time, so the disk's free list moves a lot. This leads to the last topic of "What the results show"

## Procedure

### Type hello.c with ed

1. Open the public page <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/> and log in as `root` (14-1)
2. First make two throwaway files. The reason is at the end of "What the results show"

    ```text
    # cp /etc/passwd junk1
    # cp /etc/passwd junk2
    ```

3. Type `ed`. `ed` waits for commands without printing anything (there is no prompt)
4. Type the following. The `printf` line starts with a Tab

    ```text
    a
    main()
    {
            printf("Hello, World!\n");
    }
    .
    w hello.c
    39
    q
    ```

`a` means "append after the current line", and the text runs up to a line with only `.`. `w hello.c` writes it out, and `ed` answers with the number of bytes written, `39`. `q` returns to `#`.
Mistyped characters can be erased one at a time with `#` (14-1). To fix a line, `3p` (print line 3) and `3s/prntf/printf/` (substitute) can be used inside `ed`.
When it does not understand a command, `ed` answers only `?`.

Do not paste. The characters come in too fast and some may be lost.

### Pass it through cc and run it

```text
# cc hello.c
# a.out
Hello, World!
# cat hello.c
main()
{
        printf("Hello, World!\n");
}
# ls -l a.out hello.c
-rwxrwxrwx  1 root     1190 Aug 15 00:14 a.out
-rw-rw-rw-  1 root       39 Aug 15 00:13 hello.c
# size a.out
624+70+530=1224 (2310)
```

`cc` finishes silently. Errors appear with the line number. Check with `cat hello.c` that the source is still as you typed it.

### Look at the assembly and the machine code

```text
# cc -S hello.c
# cat hello.s
# od a.out
```

`od` prints 16 bytes per line in octal. `a.out` comes to about 75 lines, so look at the first 2 lines when they appear.

### Count the clocks on a PC

```bash
# bash on WSL2
node <workbook>/06-fpga/14-unix-v6/sim/12-cc-hello.mjs soft-fpga unix_v6_rk05.dsk      # 2 throwaway files (the steps above)
node <workbook>/06-fpga/14-unix-v6/sim/12-cc-hello.mjs soft-fpga unix_v6_rk05.dsk 0    # no throwaway files
python3 <workbook>/06-fpga/14-unix-v6/sim/12-freelist.py unix_v6_rk05.dsk
```

How to get `soft-fpga` and the disk image is the same as 14-1.

## What the results show

### How the source is written

`hello.c` has neither `#include` nor a return type. It still goes through.

- In V6 C, a function without a declaration is treated as returning `int`. `printf` can be called without a declaration, and `ld` takes its body from `/lib/libc.a` (22,042 bytes)
- This disk has no `/usr/include`. `stdio.h` came in later editions
- For a function with arguments, only the names go in the parentheses, and the types go on the next line (`main(argc, argv) int argc; char **argv; { … }`). This form was not run in this exercise

### The assembly

The `hello.s` that `cc -S` left is 11 lines.

```text
.globl  _main
.text
_main:
~~main:
jsr     r5,csv
mov     $L2,(sp)
jsr     pc,*$_printf
L1:jmp  cret
.globl
.data
L2:.byte 110,145,154,154,157,54,40,127,157,162,154,144,41,12,0
```

- C's `main` becomes `_main` in assembly. With `_` in front, C names and assembly names do not collide
- `jsr r5,csv` is the fixed entry procedure of a function, which saves the caller's R5 and R2–R4 on the stack. The exit is `jmp cret`, which restores them and returns. This chain of R5 is followed in 14-10
- There is one argument, so it puts the string address `$L2` at the top of the stack and calls `printf`
- The string is a row of bytes in octal. 110 is `H`, 145 is `e`, 12 is a newline, and the final 0 marks the end

### The contents of a.out

```text
0000000 000407 001160 000106 001022 000740 000000 000000 000001
0000020 170011 010600 011046 005720 010066 000002 004767 000010
```

The first 16 bytes (8 words) are the header.

| Word | Value (octal) | Decimal | Meaning |
| --- | --- | --- | --- |
| 1 | 000407 | | marks an executable file |
| 2 | 001160 | 624 | bytes of instructions (text) |
| 3 | 000106 | 70 | bytes of initialized data (data) |
| 4 | 001022 | 530 | bytes of data that starts at 0 (bss) |
| 5 | 000740 | 480 | bytes of the symbol table |
| 8 | 000001 | | there is no relocation information |

- `624+70+530=1224` of `size a.out` is words 2–4 added. The 2310 in parentheses is 1224 in octal
- The file size is header 16 + text 624 + data 70 + symbol table 480 = 1,190 bytes, which agrees with `ls -l`. bss is not in the file
- The source is 4 lines, but text is 624 bytes. Most of it is `printf` from `libc.a` and the function under it that prints characters
- The mark `000407`, read as a PDP-11 instruction, is "branch 7 words ahead" (`br .+16`): a branch that jumps over the 8 words of the header. It is said that this value was chosen so that the program works even if the file is read straight into memory and run from the start. Whether V6's `exec` executes this word as an instruction has not been checked
- The first word at 0000020, `170011`, is the first instruction of this program. It is `SETD`, meant for the floating-point unit, and this model has no such unit, so it becomes a trap. 14-11 looks at that moment

### How long it takes

| Line | Clocks | Browser seconds (measured) | On the V6 clock |
| --- | --- | --- | --- |
| `cc hello.c` | 25.38 million | 11.6 s | 42 s |
| `a.out` | 0.92 million | 0.41 s | 1.5 s |
| `cc -S hello.c` | 9.46 million | 4.3 s | 16 s |
| `od a.out` | 22.04 million | not measured | 37 s |

- `cc -S` is only `c0` and `c1`, so it finishes in 9.46 million clocks. The remaining roughly 15.9 million clocks are for `as` and `ld`
- `a.out` itself is 920,000 clocks, of which 180,000 are idling while the line is typed. It reads the program from the disk, runs it, prints 13 characters and a newline, and finishes
- On the V6 clock, `cc` takes 42 seconds (1 second per 600,000 clocks, 14-1). Running the same disk on SIMH finishes in 0.3 seconds (14-2)

### The disk's free-list bug

What happens if you skip step 2 and make `hello.c` straight away? `cc` goes through, and `a.out` prints `Hello, World!`. But type `cat hello.c` and unreadable characters appear. The source is garbled.

The cause is neither the compiler nor the RTL but the disk image. `sim/12-freelist.py` read the free list in the disk's superblock from the PC.

```text
s_isize 85 blocks, s_fsize 4000 blocks, s_nfree 65
order handed out next (first 12): 134 2979 119 2974 134 2423 2527 3030 3030 2527 105 118
numbers in the free list two or more times: 11
  block   134: 2 times (handed out at [1, 5])
  block  2979: 2 times (handed out at [2, 43])
  block  3030: 2 times (handed out at [8, 9])
  (omitted)
```

The free list is the row of numbers of blocks not used yet. Every time a file wants a new block, the kernel hands out one from here.
On this disk the same number is in it two or more times. Block 134, handed out first, is handed out again fifth.

| Throwaway files made first | Block of `hello.c` | What happened |
| --- | --- | --- |
| 0 | 134 (handed out again fifth) | `a.out` runs. `hello.c` is overwritten by an intermediate file of `cc` and garbled. Typing `cc -S` next gives `1: Unknown character` |
| 1 | 2979 | `hello.c` survives. `a.out` gives `Illegal instruction -- Core dumped` (taken to be the 3030 at 8th and 9th overlapping inside `a.out`) |
| 2 | 119 (no overlap) | both `hello.c` and `a.out` are right. `cc -S` goes through too |
| 3 | 2974 (no overlap) | right the first time. The `a.out` of the second `cc` gives `syntax error` |

- The two throwaway files are made to use up the overlapping numbers 134 and 2979 first. `hello.c` gets 119, which has no overlap
- Even with 2, typing `cc hello.c` once more after `cc -S` made an `a.out` that did not run (it printed `7: not found`). Overlaps remain further down the list
- Running the same disk on SIMH without throwaway files also garbled `hello.c` at the same point (14-2). On a different machine the order of blocks handed out is the same
- Reopening the page restores the disk. If you reopen the page for each experiment, you always start from the same row of the table above

The 1975 file system has no mechanism to recover after a power failure. If the free list goes wrong, the kernel hands the same block to two files without question. That the source was garbled and `a.out` worked was chance in the order of handing out.

### Rebuilding the free list with icheck -s

V6 has `icheck`, which examines the file system. With `-s` it counts again the blocks used by every inode and rewrites the rest as the free list.
`icheck` writes to the disk directly, so when it is done, stop the machine without typing `sync`. A `sync` overwrites it with the old list the kernel holds in memory.

A copy of the public page's disk was fixed with the PC terminal version (14-2).

```bash
# bash on WSL2
sh <workbook>/06-fpga/14-unix-v6/sim/12-repair-disk.sh soft-fpga unix_v6_rk05.dsk fixed.dsk
node <workbook>/06-fpga/14-unix-v6/sim/12-cc-hello.mjs soft-fpga fixed.dsk 0
```

```text
bad lines 269, dup lines 29
[v6-script] PASS (9 directives, t=167076927)
---- original ----
numbers in the free list two or more times: 11
---- fixed copy ----
s_isize 85 blocks, s_fsize 4000 blocks, s_nfree 2
numbers in the free list two or more times: 0
```

- `icheck -s` takes about 150 million clocks. About a minute on the terminal version
- On the fixed copy, `hello.c`, `cc`, `cc -S` and the second `cc` all went through correctly without throwaway files (all 7 checks of `12-cc-hello.mjs` said "Agrees")
- The `bad` and `dup` lines report that 5 files, inodes 10, 396, 401, 467 and 470, point to blocks out of range or overlapping. `icheck -s` does not fix the contents of these 5 files. Which files they are has not been looked into
- How to do the same on the browser page (reboot with the disk kept after `icheck -s`) has not been checked

## Values to check

The public page (deployed 2026-11-22 03:05 UTC) was run through in the browser, and `tests/sim-test.wasm` of 391e29d of the public repository was loaded with the public page's disk (md5 `75669c34…`) to count.

| Item | Value | Kind |
| --- | --- | --- |
| answer to `w hello.c` | 39 | checked by running (browser and Node) |
| `cc hello.c` | 25.38 million clocks. 11.6 s in the browser | checked by running |
| output of `a.out` | `Hello, World!` | checked by running (browser and Node) |
| `hello.c` after `cc` (2 throwaway files) | stays as typed | checked by running (browser and Node) |
| size of `a.out` | 1,190 bytes. `size` gives `624+70+530=1224 (2310)` | checked by running |
| start of `a.out` | `000407 001160 000106 001022 000740 000000 000000 000001` | checked by running |
| first instruction word | `170011` | checked by running |
| `cc -S hello.c` | 9.46 million clocks. 4.3 s in the browser. `hello.s` is 11 lines | checked by running |
| share of `as` and `ld` | about 15.9 million clocks (25.38 million − 9.46 million) | calculated value |
| `cc` on the V6 clock | 42 s (25.38 million ÷ 600,000) | calculated value |
| overlaps in the free list | of 65, 11 numbers appear 2–4 times | checked by running (read from the PC) |
| `hello.c` without throwaway files | garbled after `cc` | checked by running (browser, Node, terminal version, SIMH) |
| results with 1 and 3 throwaway files | as in the table above | checked by running (terminal version) |
| why `a.out` dies with 1 | taken to be the overlap of 3030 | not checked |
| `icheck -s` | about 150 million clocks. Prints 269 `bad` lines and 29 `dup` lines, and the free-list overlaps become 0 | checked by running (terminal version and Node) |
| `cc`, `cc -S`, second `cc` on the fixed copy | all go through | checked by running (Node) |
| `icheck -s` on the browser page | not run | not checked |
| functions with arguments, `-O` | not run | not checked |

## Verification by simulation

`sim/12-cc-hello.mjs` was run on Node 24.14, with 2 and with 0 throwaway files. The disk was read with `sim/12-freelist.py` and fixed with `sim/12-repair-disk.sh`. In the browser, the steps with 2 throwaway files and with 0 were each run once (2026-11-22).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| results of the steps as written | `a.out` runs, `hello.c` survives, `cc -S` goes through | all 5 checks of Node said "Agrees". The browser showed the same characters | Agrees |
| clocks | `cc` 25.38 million, `a.out` 0.92 million, `cc -S` 9.46 million, `od` 22.04 million | 25 380 000, 920 000, 9 460 000, 22 040 000 | Agrees |
| browser seconds | `cc` 11.6 s, `a.out` 0.41 s, `cc -S` 4.3 s | 11.59 s, 0.413 s, 4.29 s | Agrees (once) |
| ratio of clocks to seconds | 25.38 million ÷ 11.6 s = 2.19 MHz | the speed shown on the screen is 2.2 MHz | Agrees (calculation) |
| header words | 1160, 106, 1022, 740 (octal) = 624, 70, 530, 480 | calculation. Agrees with the answer of `size` | Agrees (calculation) |
| file size | 16 + 624 + 70 + 480 = 1,190 | `ls -l` gives 1190 | Agrees (calculation) |
| string bytes | 110 = `H`, 145 = `e`, 12 = newline | looked up the octal numbers in the ASCII table | Agrees (calculation) |
| free list | 134 at 1st and 5th, 2979 at 2nd and 43rd, 3030 at 8th and 9th | same as the output of `12-freelist.py` | Agrees |
| without throwaway files | `hello.c` is garbled, `cc -S` gives `Unknown character` | same on Node, the browser and the terminal version | Agrees |
| `icheck -s` | 150 million clocks, 0 overlaps | 149 700 000 clocks on Node. `t=` of the terminal version is 167 076 927 (including boot and login). 0 by `12-freelist.py` | Agrees |
| fixed copy | everything goes through without throwaway files | all 7 checks of `12-cc-hello.mjs` said "Agrees" | Agrees |
| order of `cc` stages and intermediate files | as in Fig. 1 | read V6's `cc.c`. The clocks per stage were not measured separately | Out of scope |
| figures | one plantuml block diagram | there is no instrument screen figure | Out of scope |

## Sources

Original work.

- Tools and page: `examples/09-pdp11` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT). A test script that runs the same steps is `tests/v6-scripts/cc-hello.v6`
- CPU RTL: Brad Parker's [cpus-pdp11](https://github.com/lisper/cpus-pdp11). No license is stated, and the source carries a copyright notice
- Order of the `cc` stages: [/usr/source/s1/cc.c](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/source/s1/cc.c) of UNIX V6. Usage in the manual pages [cc(1)](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/man/man1/cc.1) and [ed(1)](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/man/man1/ed.1); the free-list check in [icheck(8)](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/man/man8/icheck.8)
- UNIX V6 is published by [The Unix Heritage Society](https://www.tuhs.org/cgi-bin/utree.pl?file=V6) under the [license](https://www.tuhs.org/Archive/Caldera-license.pdf) issued by Caldera International in 2002
