---
book: fpga
chapter: 14
id: 14-8
title: MMU — separating kernel and user with 8 pages
tier: 300
source: 自作 (道具とページは tommie-jp/soft-fpga、MIT。CPU と MMU の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権の表示だけがある。動いているのは UNIX 第 6 版で、Caldera が 2002 年に出した BSD 形式のライセンスで公開されている。RTL はこの題に写さず、UNIX のソースは数行だけ引く)
board: —
device: SIM
ja: ba644e7679c7774314051212f60d40ec09661010
---

# 14-8 MMU — separating kernel and user with 8 pages

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the PC and nothing is built, so there is nothing to wire.

> [!NOTE]
> The numbers in this exercise were taken by running soft-fpga's test Wasm model under Node (2026-11-22, `sim/08-mmu.mjs`).
> The disk embedded in the test model has different contents from the public page's disk. Physical addresses depend on how memory is free, so different steps give different values.
> The browser screen was not opened today. It has not been run on a real FPGA board.

PDP-11 addresses are 16 bits, so a program can point to at most 64 KB. Main memory in this model is 192 KB (14-3), and the I/O registers are at addresses above that.
Turning a 16-bit address into an 18-bit address is the job of the **MMU** (the memory management circuit; the KT11-D on the PDP-11/40).

In 14-7 you saw the stack switch on entering a system call and the kernel read a user address. The MMU does both.
The RISC-V of Chapter 13 kept the address mapping in a table in main memory, and the CPU walked that table. The PDP-11 has no table. The whole mapping is in 32 registers, and the OS only has to rewrite those registers.

In this exercise you do four things.

1. Read the 32 registers while it waits at the prompt, and do four address calculations by hand
2. Separate the registers that are rewritten when the process changes from those that are not
3. Count how many times the registers are written in one process switch
4. See `fork` make a copy of a process using user pages as windows

## How an address is translated

In a 16-bit virtual address, the top 3 bits are the page number (0–7) and the low 13 bits the position within the page. One page is 8 KB.
Each page has two registers.

- **PAR** (page address register): where in main memory the page starts. The unit is 64 bytes (0100 in octal), and UNIX calls these 64 bytes one click
- **PDR** (page descriptor register): the page length, the direction it grows, and the read/write permission

The physical address is "PAR × 0100 + position within the page". There is a set of 8 each for the kernel and for the user, and the CPU mode (the top 2 bits of PS in 14-7) selects which set is used.

| Register | Address (physical, octal) | Name in the UNIX source |
| --- | --- | --- |
| kernel PDR 0–7 | 772300–772316 | KISD0–7 |
| kernel PAR 0–7 | 772340–772356 | KISA0–7 |
| user PDR 0–7 | 777600–777616 | UISD0–7 |
| user PAR 0–7 | 777640–777656 | UISA0–7 |
| SR0 | 777572 | the MMU works when bit 0 is 1 |

In a PDR, bits 14–8 are the length (clicks − 1), bit 6 is the "written" flag, bit 3 is the direction of growth (1 for downward), and bits 2–1 are the permission (00 = not usable, 01 = read only, 11 = read and write).

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/plantuml/08-mmu-pages.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The mapping while waiting at the prompt — the kernel from address 0, the shell in 3 places

rectangle "Kernel virtual addresses" as KV {
  rectangle "Pages 0–5\n000000–137777" as K05 #E6F4EA
  rectangle "Page 6 (u area)\n140000–141777" as K6 #FFF8E1
  rectangle "Page 7 (I/O)\n160000–177777" as K7 #FCE4EC
}
rectangle "User virtual addresses (sh)" as UV {
  rectangle "Page 0 (instructions)\n000000–011577" as U0 #E3F2FD
  rectangle "Page 1 (data)\n020000–024377" as U1 #E3F2FD
  rectangle "Page 7 (stack)\n175400–177777" as U7 #E3F2FD
}
rectangle "Physical addresses (18 bits)" as P {
  rectangle "0000000–0137777\nthe kernel itself" as P0 #E6F4EA
  rectangle "0117300–0121277\nu area of process 0" as P6 #FFF8E1
  rectangle "0134300–\ninstructions of sh (4992 B)" as PT #E3F2FD
  rectangle "0150100–0161077\nu area, data, stack of sh" as PS #E3F2FD
  rectangle "0760000–0777777\nI/O registers" as PIO #FCE4EC
}
K05 --> P0 : PAR 0000–1200
K6 --> P6 : KISA6 = 1173\n(changes per process)
K7 --> PIO : PAR 7600
U0 --> PT : PAR 1343
U1 --> PS : PAR 1521
U7 --> PS : PAR 1411
@enduml
```

</details>

## Procedure

### Read it on a PC

Fetch the public repository and pass its location to the script. The test model is in the repository, so no build is needed.

```bash
# bash on WSL2
git clone --recurse-submodules https://github.com/tommie-jp/soft-fpga.git
node <workbook>/06-fpga/14-unix-v6/sim/08-mmu.mjs soft-fpga
```

The script does three things.

1. It follows the boot one clock at a time and prints the clock at which 1 is written to bit 0 of SR0
2. It logs in as root, stops at the prompt, and reads the 32 registers with the harness's `sim_update_mmu`
3. It types `echo hi` and counts the writes to the PAR and PDR addresses for 3 million clocks from Enter. It also lists the clocks at which `UIPAR0` (user PAR 0) and `KISA6` in the ring (4-8) changed

### Look at it in the browser

The MMU panel of the [public page](https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/) (opened with the "MMU" button) shows the same 32 registers (14-1).
If the `UIPAR0` and `KISA6` rows are shown in the Logic Analyzer, their values change every time you type a command. The public page's disk has different contents from the test one, so the values may not match this exercise.

## What the results show

### Until the MMU turns on

2,301,790 clocks after `rkunix` is typed, the kernel writes `000001` to SR0 and the MMU starts working (PC at this point is `003442`).
Before that the kernel has written all 8 of its own PARs and PDRs. So that the meaning of addresses does not change the moment the MMU turns on, the PARs of pages 0–5 are set to values that point to the physical address equal to the virtual address.

### The kernel's 8 pages

| Page | PAR | PDR | Physical base | Length, permission |
| --- | --- | --- | --- | --- |
| 0 | 0000 | 077406 | 0000000 | 8192 B, read and write |
| 1 | 0200 | 077406 | 0020000 | 8192 B, read and write |
| 2 | 0400 | 077406 | 0040000 | 8192 B, read and write |
| 3 | 0600 | 077506 | 0060000 | 8192 B, read and write |
| 4 | 1000 | 077506 | 0100000 | 8192 B, read and write |
| 5 | 1200 | 077406 | 0120000 | 8192 B, read and write |
| 6 | 1173 | 007506 | 0117300 | 1024 B, read and write |
| 7 | 7600 | 077506 | 0760000 | 8192 B, read and write |

- For pages 0–5 the PAR goes up by 0200. 0200 × 0100 = 020000, exactly one page, so the virtual and physical addresses have the same value
- PAR 7600 of page 7 points to the 8 KB from physical 0760000. The terminal, the disk, the clock and the MMU's own registers are there. The user set has no such mapping, so user programs cannot touch I/O
- Only page 6 has just 1024 B. This is the u area, covered in the next section
- Pages whose PDR is `077506` have the "written" flag (bit 6) set. Pages 0–2 and page 5 do not. Pages 0–2 are taken to be where the kernel's instructions are (not checked against the symbol table)

### The shell's 8 pages and the process layout

The user set while waiting at the prompt belongs to the shell that ran last.

| Page | PAR | PDR | Physical base | Length, permission | Contents |
| --- | --- | --- | --- | --- | --- |
| 0 | 1343 | 046402 | 0134300 | 4992 B, read only | instructions |
| 1 | 1521 | 021506 | 0152100 | 2304 B, read and write | data |
| 2–6 | 1343 | 000000 | — | not usable | — |
| 7 | 1411 | 066116 | 0141100 | 1280 B, read and write, downward | stack |

- The instruction page is read only. When the same program runs twice, the two processes share these instructions (after the `fork` below, the child's PAR 0 stays at 1343 too)
- The stack page grows downward, and only the 1280 B down from the top end of the virtual addresses, 177777, can be used. PAR 1411 is the value for the base of the page (virtual 160000), so the physical addresses actually usable are 0156500–0161077
- The 1343 in the PARs of the unusable pages 2–6 comes from how `sureg` below writes them, and means nothing
- UNIX places one process contiguously in the order "u area of 16 clicks → data → stack". The shell's u area is from 1501, the data 36 clicks from 1521, and the stack 20 clicks from 1565, 72 clicks (4608 B) in all

### Four calculations

| Mode | Virtual address | Page, position | PAR × 0100 | Physical address | What address it is |
| --- | --- | --- | --- | --- | --- |
| kernel | 141776 | 6, 01776 | 0117300 | 0121276 | top end of the u area (the first word of the kernel stack) |
| kernel | 177566 | 7, 17566 | 0760000 | 0777566 | the terminal's transmit register |
| user | 001144 | 0, 01144 | 0134300 | 0135444 | shell instructions |
| user | 177510 | 7, 17510 | 0141100 | 0160610 | shell stack |

In 14-7, the same virtual 141776 while `echo` was running was physical 0200276. KISA6 at that time was 1763, and 1763 × 0100 + 01776 = 0200276.

### The u area — the same virtual address, different contents per process

The kernel keeps the information of the running process (open files, system call arguments, the error number) in a structure called `u`. The kernel stack is above it too.
`u` is at a different physical address for each process, but the kernel rewrites the PAR of its page 6 (KISA6) to that process's value, so to the kernel it always appears at virtual 140000.

In the 3 million clocks from Enter of `echo hi`, KISA6 changed 35 times. Five values appeared.

| KISA6 | Clocks spent at that value | Whose u area |
| --- | --- | --- |
| 1173 | 2,325,166 | process 0 (where it waits when there is nothing to run) |
| 1501 | 306,045 | the shell |
| 1743 | 184,923 | the child made by `fork` |
| 1763 | 167,164 | the child after it became `echo` by `exec` (its place moved) |
| 1270 | 6,719 | another process. Taken to be init, but not checked |

How processes are switched is covered in 14-10. Here you only see that KISA6 is written at every switch and the contents of virtual 140000 are swapped.

### 23 writes in one switch

When it switches to the shell, 23 writes to the registers follow in a row: 1 to KISA6 and 22 to user PARs and PDRs.
What the 22 are is decided by `sureg()`. This function first writes "the value kept in the u area + where the process is placed" to the 8 PARs, then writes the 8 PDRs.
While writing the PDRs, it rewrites only the PARs of pages that cannot be written.

```c
*--rp = *--up;
if((*rp & WO) == 0)
    rp[(UISA-UISD)/2] =- a;
```

- The pages that cannot be written are the instruction page and the unusable pages. The instructions are elsewhere, so it corrects them by subtracting the difference in placement
- In the shell there are 6 unwritable pages (page 0 and 2–6), so it is 8 + 8 + 6 = 22. `echo` puts instructions and data in one page (writable page 0), so its unwritable pages are 6 (1–6), the same 22
- Because of this, user PAR 0 takes another value just once partway through the switch. For the shell it goes 1343 → 1501 → 1343, and the 1501 in between lasts about 630 clocks (the first one measured was 634 clocks). Watching `UIPAR0` in the ring, this moment appears as a narrow pulse
- In the 3 million clocks, `sureg()` ran 21 times (21 writes to PDR 7)

### fork copies with PAR 0 and PAR 1 as windows

During `fork` (T = 107,008–228,005), user PAR 0 advances by 1: 1501, 1502, 1503 … 1610. That is 72 values, the same number as the shell's 72 clicks.
The kernel's `copyseg` puts the source click in PAR 0 and the destination in PAR 1, reads 64 bytes from user virtual address 0 and writes them to virtual address 020000.

- Each click writes the registers 8 times (set PAR 0, PAR 1, PDR 0, PDR 1, then restore them when done). 72 clicks make 576, which agrees with the writes counted in this interval (160 + 416)
- The reads use the instruction `mfpi` and the writes `mtpi`, 32 words per click. These two translate addresses with the pages of "the previous mode", and they are the means by which the kernel uses the user set (`fuiword` in 14-7 is also `mfpi`)
- The first destination is 1743, the same value as the child's u area (KISA6 in the table above)
- In the 3 million clocks there were 2,973 reads through the user set with `mfpi` and 9,031 writes with `mtpi`

### When an address goes out of range

An address past the length in the PDR, or a write to a read-only page, is stopped by the MMU and turned into a trap at vector 250. UNIX notices with this trap when the stack runs short, and grows the stack.
During `echo hi` this trap happened 0 times. The growing is not seen in this exercise.

## Values to check

The test model of 391e29d of soft-fpga (`sim-test.wasm`) was run on Node 24 (2026-11-22).

| Item | Value | Kind |
| --- | --- | --- |
| MMU turns on | 2,301,790 clocks after typing `rkunix` | checked by running |
| kernel PAR 0–5 | 0000, 0200, 0400, 0600, 1000, 1200 | checked by running |
| kernel PAR 7 | 7600 (physical 0760000) | checked by running |
| KISA6 while waiting at the prompt | 1173, PDR `007506` (1024 B) | checked by running |
| shell PAR 0, 1, 7 | 1343, 1521, 1411 | checked by running |
| shell PDR 0, 1, 7 | `046402`, `021506`, `066116` | checked by running |
| the four calculations | 0121276, 0777566, 0135444, 0160610 | calculated value (same as the script's calculation) |
| virtual 141776 while `echo` runs | physical 0200276 (KISA6 = 1763) | checked by running (the ring of 14-7) |
| times KISA6 changed | 35, with 5 values | checked by running |
| writes in one switch | 23 (there were 17 such groups). 22 when KISA6 is not written | checked by running |
| times `sureg()` ran | 21 | checked by running |
| PAR 0 during `fork` | 72 values, 1501–1610 | checked by running |
| register writes during `fork` | 576 (160 + 416) | checked by running |
| size of 72 clicks | 72 × 64 = 4608 B | calculated value |
| traps at vector 250 | 0 | checked by running |
| where the stack grows | — | not checked |

- The PARs were read two ways and compared. The values read from the register array and the values worked back from the harness's `sim_virt_to_phys` (a line brought out for observation) were the same for all 8 user registers
- The writes of `fork` split into 160 and 416 because the writes pause for 6,317 clocks partway. Why they pause has not been checked

## Verification by simulation

`sim/08-mmu.mjs` was run with `sim-test.wasm` of 391e29d of soft-fpga (Node 24.14, 2026-11-22).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| kernel and shell tables | as in the tables | same | Agrees |
| PDR lengths | `046402` → 78 clicks = 4992 B, `021506` → 36 clicks = 2304 B, `066116` → 128 − 108 = 20 clicks = 1280 B, `007506` → 16 clicks = 1024 B | same as the values the script decoded | Agrees (calculation) |
| the four calculations | as in the table | same as the script's output | Agrees (calculation) |
| process layout | 1501 + 020 = 1521, 1521 + 044 = 1565, 1565 + 024 = 1611 | PAR 1 = 1521, end of the `fork` window = 1610 | Agrees (calculation) |
| stack PAR | 1565 − (0200 − 024) = 1411 | PAR 7 = 1411 | Agrees (calculation) |
| address of 14-7 | 1763 × 0100 + 01776 = 0200276 | same as the physical address in the ring of 14-7 | Agrees (calculation) |
| KISA6 table | 5 values and clock counts | same. The clock counts total 2,990,017 (3 million with the 9,983 before the first change) | Agrees |
| write counts | 17 groups of 23, 576 for `fork` | same | Agrees |
| the 22 of `sureg()` | 8 + 8 + 6 | PAR 2–6 42 times (21 × 2), each PDR 21 times | Agrees |
| steps in the browser | as in the procedure | needs a browser. The screen layout was written from reading `web/index.html` | Out of scope |
| whose u area 1270 is | not checked | the process table was not read | Out of scope |

## Sources

Original work.

- Tools, page, harness (`examples/09-pdp11/cxx/harness.cpp`) and test model: [examples/09-pdp11](https://github.com/tommie-jp/soft-fpga/tree/main/examples/09-pdp11) of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT). The public page is <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/>
- CPU and MMU RTL: [cpus-pdp11](https://github.com/lisper/cpus-pdp11) (Brad Parker). No license is stated
- UNIX Sixth Edition source: `sureg()` is in [main.c](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/ken/main.c), `copyseg` in [m40.s](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/conf/m40.s) (The Unix Heritage Society). The 3 quoted lines are from `main.c`, under the [Caldera license (2002)](https://www.tuhs.org/Archive/Caldera-license.pdf)
- Bit layout of PAR and PDR: [PDP-11 Memory Management](https://gunkies.org/wiki/PDP-11_Memory_Management) and [KT11-D Memory Management](https://gunkies.org/wiki/KT11-D_Memory_Management) (Computer History Wiki)
- How processes are placed: [UNIX V6 memory layout](https://gunkies.org/wiki/UNIX_V6_memory_layout) (same)
