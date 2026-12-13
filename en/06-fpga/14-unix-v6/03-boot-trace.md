---
book: fpga
chapter: 14
id: 14-3
title: Following the boot — boot ROM, block 0, kernel, first user mode
tier: 300
source: 自作 (道具とハーネスは tommie-jp/soft-fpga の examples/09-pdp11、MIT。CPU と周辺の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権の表示だけがある。動いているのは UNIX 第 6 版で、Caldera International が 2002 年に出したライセンスで配られている。RTL は題に写さず、UNIX のソースは数行だけ引く)
board: —
device: SIM
ja: e74fe18fec2c77eea2431e6b1ec040fad6a53628
---

# 14-3 Following the boot — boot ROM, block 0, kernel, first user mode

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the PC and nothing is built, so there is nothing to wire.

> [!NOTE]
> The numbers in this exercise were taken by running the test Wasm model in 391e29d of soft-fpga (`examples/09-pdp11/tests/sim-test.wasm`) under Node 24 (2026-11-22, `sim/03-boot-milestones.mjs`).
> The disk was replaced with the one the public page serves (`unix_v6_rk05.dsk`, md5 `75669c34…`). Run with the disk embedded in the test model, the numbers shift by up to about 1,200 clocks.
> The browser screen was not opened today. It has not been run on a real FPGA board.

In 14-1 you answered `rkunix` to `@` and waited for `login:` to appear. This exercise lists, in order of clocks from reset, what happened inside the PDP-11 during that wait.

From reset to `login:` takes 13,759,852 clocks, and in that time four programs run in turn: the boot ROM, the program placed in block 0 of the disk, the kernel (`rkunix`), and the first user program (`init` and its children). Each program places the next one in main memory and moves PC there. You see this hand-over three times.

The Linux of Chapter 13 took 330 million clocks to get to the same point (13-2). UNIX Sixth Edition gets there in one twenty-fourth of that. It is short, so even looking at every clock takes only a few seconds.

In this exercise you do three things.

1. Pick the stages from reset to `login:` out of the bus address, PC and PSW
2. Check what ran between the stages by the disk reads and the instruction counts
3. Learn what fills the 4.96 million clocks until the kernel enters user mode for the first time

## The hand-over between four programs

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/plantuml/03-boot-trace.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Hand-over in the boot — each program places the next in main memory and moves PC

rectangle "Boot ROM\naddress 173000, 29 words\nreads block 0 of the disk\nto address 0" as ROM #FFF8E1
rectangle "Program of block 0\nmoves itself to address 137000\nfills main memory with 0\nprints @ and asks for a name" as BOOT #FFF8E1
rectangle "Kernel rkunix\n28,636 bytes from address 0\nturns on the MMU\ncounts free main memory" as KERNEL #E6F4EA
rectangle "First user program\n11 words copied to address 0\n→ /etc/init → login" as USER #E3F2FD

ROM --> BOOT : PC ← 0\n(T = 18,795)
BOOT --> KERNEL : PC ← 0\n(T = 3,301,342)
KERNEL --> USER : user-mode PC ← 0\n(T = 8,265,952)
@enduml
```

</details>

All three times the destination is address 0, but it points to different places. The first and second times the MMU is off, and address 0 is physical address 0. The third time the MMU is on, and address 0 in user mode maps to physical address 125300 (pages are covered in 14-8).

## What marks the stages

The ring (4-8) of the Logic Analyzer (4-2) holds the top-level signals of the model, 11 words per sample. These signals mark the stages.

| Signal | Meaning | Used for the stages |
| --- | --- | --- |
| `PC` | program counter | the 173000 range is the boot ROM, the 137000 range the block 0 program after it moved |
| `PSW` | status word. The top 2 bits are the current mode | the first clock at which they become `11` is the first user mode |
| `PhysAddr`, `WR`, `Data` | physical bus address, write flag and value | writes to peripheral registers (table below) |
| `RK` | state machine of the disk controller RK11 | a read or write is in progress while it is not 0 |
| `INT`, `Vec` | interrupt request and its vector | the first clock and disk interrupts |

The peripheral registers are in the top 8 KB of the physical address space (the I/O page).

| Physical address (octal) | Register | What writing it does |
| --- | --- | --- |
| 777404 | RKCS of the RK11 | setting bit 0 (GO) to 1 starts a read or write |
| 777406, 777410, 777412 | RKWC, RKBA, RKDA | word count (negative), main memory address, place on the disk |
| 777566 | console transmit XBUF | the character written appears on the terminal |
| 777560 | console receive RCSR | setting bit 6 to 1 interrupts on a key |
| 777572 | SR0 of the MMU | setting bit 0 to 1 starts address relocation |
| 777546 | LKS of the KW11 clock | setting bit 6 to 1 interrupts every 1/60 s |

By default the ring takes only one sample every 4 clocks. The write flag `WR` lasts only 2 clocks, so with the default more than half of them are missed (the numbers are in 14-6). The script of this exercise switches to sampling every clock before it runs.

## Procedure

Fetch the public repository and the public page's disk. The Wasm model is in the repository, so no build is needed.

```bash
# bash on WSL2
git clone https://github.com/tommie-jp/soft-fpga.git
curl -O https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/disk/unix_v6_rk05.dsk
node <workbook>/06-fpga/14-unix-v6/sim/03-boot-milestones.mjs soft-fpga unix_v6_rk05.dsk
```

The script runs 2,000 clocks at a time and then reads all the new samples of the ring (`sim/03-trace-lib.mjs`). After `@` appears, at clock 1,000,000 from reset, it puts `rkunix` and a newline into the input queue at once. The moment the keys go in is fixed, so the same model and the same disk give the same numbers every time. It finishes in about 10 seconds on a PC.

```text
T=      130  PC to rom (PC 173000)
T=      391  RK11 #1: read, block 0, 512 words → address 000000 (PC 173050)
T=    18795  PC to low (PC 000000)
      (boot ROM: 18795 clocks, 2123 instructions, 1 RK11 read/write)
T=    26558  PC to boot-hi (PC 137000)
T=   586044  "@" to the console (PC 137542)
T=   999999  "rkunix\r" into the input queue
T=  1000030  reads the first key (PC 137452)
T=  1018618  RK11 #2: read, block 2, 256 words → address 135040 (PC 137670)
T=  1028719  RK11 #3: read, block 87, 256 words → address 135040 (PC 137670)
T=  1039691  RK11 #4: read, block 14, 256 words → address 135040 (PC 137670)
T=  1049845  RK11 #5: read, block 1469, 256 words → address 135040 (PC 137670)
T=  2562237  RK11 #117: read, block 1469, 256 words → address 135040 (PC 137670)
T=  3301342  PC to low (PC 000000)
      (block 0 program: 3282547 clocks, 362960 instructions, 116 RK11 reads/writes)
T=  3301772  MMU on: SR0 ← 000001 (PC 003442)
T=  3516341  kernel touches user space for the first time (instruction 006511, PC 002246)
T=  8114832  clock enabled: LKS ← 115 (PC 004234)
T=  8121069  first interrupt request: vector 100
T=  8136435  RK11 #118: read, block 1, 256 words → address 076260 (PC 045130)
T=  8144703  first interrupt request: vector 220
T=  8265952  first user mode (PSW 170000, UISA0 1253)
      (kernel (until user mode): 4964610 clocks, 467610 instructions, 2 RK11 reads/writes)
T= 13274782  key interrupt enabled: RCSR ← 103 (PC 052214)
T= 13274804  first interrupt request: vector 064
T= 13742753  "l" to the console (PC 051412)
T= 13759852  " " to the console (PC 051412)
console: "@rkunix\r\n\n\rlogin: "
197 RK11 reads/writes (1 for block 0, 116 loading rkunix, 80 after the kernel started)
loading rkunix: indirect block 1469 57 times, 56 data blocks (28672 bytes), last 1469 1539 1469
writes by the kernel to user space before user mode 78507, maximum UISA0 meanwhile 6000
```

Part of the output is omitted. Addresses and register values are octal; T and block numbers are decimal.

## What the results show

### The whole — four intervals

The stages are drawn as a figure. The figure uses a provisional scale of 1 clock = 1 µs, and the rows are not ring signals themselves. They are rows made for the figure that change from 0 to 1 at the stages of the output above.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/logic/03-boot-trace-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Reset to login 13.76 M, X1-X2 4.96 M clocks
device: generic
window: 14s
signals:
  Boot:   edges 0s=1 3.301342s=0
  Prompt: edges 0s=0 586.044ms=1
  Keys:   edges 0s=0 1s=1
  Kernel: edges 0s=0 3.301342s=1
  Clock:  edges 0s=0 8.114832s=1
  User:   edges 0s=0 8.265952s=1
  Login:  edges 0s=0 13.759852s=1
cursors: [3.301342s, 8.265952s]
trigger: Kernel rising at 3.301342s
```

</details>

| Row | When it becomes 1 |
| --- | --- |
| `Boot` | while the boot ROM and the block 0 program run |
| `Prompt` | after `@` appears |
| `Keys` | after `rkunix` is put in (at the moment the script chose) |
| `Kernel` | after PC moves to the kernel entry (address 0) |
| `Clock` | after the clock interrupt is enabled |
| `User` | after the first user mode (after this it goes back and forth between kernel and user) |
| `Login` | after `login:` has been printed |

Both cursors are placed right on stages, so the clock count between stages can be read as ΔX (Δ is delta).

| Interval | Clocks | Instructions | RK11 reads/writes |
| --- | --- | --- | --- |
| boot ROM (T = 0–18,795) | 18,795 | 2,123 | 1 |
| block 0 program (to 3,301,342) | 3,282,547 | 362,960 | 116 |
| kernel until the first user mode (to 8,265,952) | 4,964,610 (X1–X2) | 467,610 | 2 |
| `init` to `login:` (to 13,759,852) | 5,493,900 | about 508,000 | 78 |

- The interval of the block 0 program includes the time spent waiting for keys. The 410,000 clocks from `@` appearing to `rkunix` being put in are a wait chosen by the script
- One instruction takes 9 to 11 clocks on average. The clocks per instruction are counted in 14-4

### Boot ROM — reading block 0 with 29 words

The first 30,000 clocks enlarged.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/logic/03-boot-trace-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 First 30,000 clocks, block 0 read and moved
device: generic
window: 30ms
signals:
  ROM:  edges 0s=0 130us=1 18.795ms=0
  RK:   edges 0s=0 394us=1 18.765ms=0
  Low:  edges 0s=0 18.795ms=1 26.558ms=0
  High: edges 0s=0 26.558ms=1
cursors: [18.795ms, 26.558ms]
trigger: ROM rising at 130us
```

</details>

`ROM` is 1 while PC is in the 173000 range, `RK` while the RK11 state machine is not 0, and `Low` and `High` while PC is in the range of address 0 and in the 137000 range.

- When reset is released, PC starts at 173000 (T = 130). Here is a 29-word program that asks the RK11 to "read 512 words from block 0 to address 0". It writes 5 (read and GO) to RKCS at T = 391
- The read takes 18,371 clocks. That is about 36 clocks per word: the model reads the IDE disk one word at a time and copies it into main memory. Meanwhile the ROM keeps looping on the "done" bit of RKCS. Most of the 2,123 instructions of the interval are this wait
- When the read is done, the ROM sets PC to 0 with `CLR PC` (T = 18,795). The program just read starts running

### The block 0 program — moving itself, filling main memory, finding the file

The block 0 program sits where the kernel it is about to read will go (from address 0). So it first copies itself to address 137000 and jumps there (T = 26,558, X2 in Fig. 3). The copy takes 7,763 clocks.

`@` appears at T = 586,044, 560,000 clocks after the move. In that time PC keeps looping over three instructions at 137040–137046. It is a loop that fills the 24,320 words from address 0 to 137000 with 0.

When it receives `rkunix` and a newline, the program walks the file system by itself. Comparing the blocks it read with the contents of the disk, they read as follows.

| Read | Block | Contents |
| --- | --- | --- |
| #2 | 2 | the first block of the inode area. The inode of the root directory (number 1) is here |
| #3 | 87 | the contents of the root directory. `rkunix` is inode 198 |
| #4 | 14 | the block that holds inode 198. The size is 28,636 bytes and the block list is in indirect block 1469 |
| #5–#117 | 1469 and 1472, 1475, …, 1539 | reads the indirect block and a data block of the file in turn |

- There are 56 data blocks (28,672 bytes), and the indirect block is read again for each one. The indirect block is read 57 times. The last read is to learn that there is no 57th block
- The data blocks are spaced every third block. This is taken to be a layout that leaves gaps so that, on a spinning disk, the next block comes under the head about when it can be read, but it has not been checked in documents of the time. The disk of this model does not spin, so it does not affect the speed
- When reading is done it sets PC to 0 (T = 3,301,342). The first instruction of the kernel is at address 0

### The kernel — of its 4.96 million clocks, 4.59 million go to counting and filling main memory

430 clocks into the kernel, 1 is written to SR0 of the MMU (T = 3,301,772). From here on, addresses are relocated through 8 pages (14-8).

After that, no interrupt comes at all until the clock is enabled at T = 8,114,832. What the kernel does in this time is count the size of main memory. A loop at the start of `main()` tries 64-byte blocks one at a time.

```c
for(;;) {
    UISA->r[0] = i;
    if(fuibyte(0) < 0)
        break;
    clearseg(i);
    maxmem++;
    mfree(coremap, 1, i);
    i++;
}
```

- `UISA->r[0] = i` points user page 0 at the i-th block of main memory. `fuibyte(0)` tries to read 1 byte there. If it can, `clearseg(i)` fills 32 words with 0
- When the kernel touches main memory through a user page, the bus mode is 3 (user). The PSW mode stays 0 (kernel). The first time this happens is T = 3,516,341, and the instruction was 006511 (`mfpi (r1)`)
- Up to the first user mode there are 78,507 writes of this kind: 32 words × 2,453 blocks plus 11 more words. The 11 words match the number copied to address 0 for the first user program
- Where user page 0 points (UISA0) goes up to 6000 (octal). 6000 × 64 bytes = 192 KB, the end of main memory in this model. Trying to read there causes a bus error trap (T = 8,108,980, checked in 14-6), and the loop ends
- The free memory is 2,453 blocks = 156,992 bytes. The kernel uses the remaining 39,616 bytes

After the clock is enabled, things go fast. The first clock interrupt comes at T = 8,121,069, the read of the first block of the disk (the superblock, block 1) at T = 8,136,435, and its completion interrupt at T = 8,144,703.

### The first user mode

At T = 8,265,952, PSW becomes 170000. The top 2 bits are `11`: user mode. PC is 0, and user page 0 points to block 1253 (physical address 125300).

Here is the 11-word program the kernel copied from itself. It holds a single system call, "execute `/etc/init`", and 16 clocks later it is back in the kernel (the system call entry is in 14-7).

`init` opens the terminal and starts the program that prints `login:`. The key interrupt is enabled at T = 13,274,782, and the last space of `login:` appears at T = 13,759,852. In this interval the disk is read or written 78 times.

### How many seconds on the kernel's clock

The clock of this model issues a 1/60 s interrupt every 10,000 clocks (an RTL constant). The constant for the real board is 50 MHz ÷ 60, and the model shrinks it to one eighty-third.

From enabling the clock to `login:` is 5,645,020 clocks, so to the kernel it is 564 ticks, about 9.4 seconds. The kernel's clock does not count the 8.11 million clocks before that.

## Values to check

`sim-test.wasm` of 391e29d of soft-fpga was run on Node 24.14 and booted with the public page's disk (2026-11-22).

| Item | Value | Kind |
| --- | --- | --- |
| first instruction fetched after reset | T = 130, PC 173000 | checked by running |
| boot ROM reads block 0 | 512 words, 18,371 clocks | checked by running |
| into the block 0 program | T = 18,795 | checked by running |
| moves to address 137000 | T = 26,558 (ΔX = 7,763 clocks in Fig. 3) | checked by running |
| `@` appears | T = 586,044 | checked by running |
| loading `rkunix` | 56 data blocks, indirect block 57 times, 116 RK11 reads in all | checked by running |
| size of `rkunix` | 28,636 bytes (inode 198) | checked by reading the disk |
| kernel entry | T = 3,301,342 (with the keys put in at clock 1,000,000) | checked by running |
| MMU turns on | T = 3,301,772 | checked by running |
| clock enabled | T = 8,114,832 | checked by running |
| first user mode | T = 8,265,952, PSW 170000, UISA0 = 1253 | checked by running |
| from the kernel entry to the first user mode | 4,964,610 clocks (ΔX in Fig. 2), 467,610 instructions | checked by running |
| end of main memory | 192 KB (UISA0 = 6000) | checked by running |
| free main memory | 2,453 blocks = 156,992 bytes | calculated value (from the write count) |
| `login:` finished | T = 13,759,852 | checked by running |
| RK11 reads/writes | 197 (1 + 116 + 2 + 78) | checked by running |
| boot time on the kernel's clock | about 9.4 seconds | calculated value (10,000 clocks = 1/60 s) |
| seconds until `login:` appears in the browser | — | not checked (measured in 14-1) |

## Verification by simulation

`sim/03-boot-milestones.mjs` was run (Node 24.14, 2026-11-22).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| T of the stages (Fig. 2, Fig. 3 and the table) | as on the left | same. Two runs gave matching output | Agrees |
| readings of Fig. 2 | X1 = 3.301342 s, X2 = 8.265952 s (provisional scale), ΔX = 4.96461 s | `logic-fence check` rounds to 4 digits: X1 3.301 s, X2 8.266 s, ΔX 4.965 s | Agrees |
| readings of Fig. 3 | X1 = 18.795 ms, X2 = 26.558 ms, ΔX = 7.763 ms | readings X1 18.80 ms, X2 26.56 ms, ΔX 7.763 ms | Agrees |
| sum of the intervals | 18,795 + 3,282,547 + 4,964,610 + 5,493,900 = 13,759,852 | calculation | Agrees (calculation) |
| meaning of the blocks read | 2, 87, 14, 1469 and 56 data blocks | inodes 1 and 198 and the indirect block of the disk were read separately and compared | Agrees |
| writes to user space | 78,507 = 32 × 2,453 + 11 | calculation | Agrees (calculation) |
| end of main memory | 6000 (octal) × 64 = 196,608 bytes = 192 KB | the RTL bus answers "not present" from address 600000 (octal) on | Agrees |
| difference from the local work-in-progress build | — | with the same disk the output was the same as the 391e29d model | Agrees |
| numbers with the embedded disk | shift by up to about 1,200 clocks | with the embedded disk of a locally built test model, the kernel entry is 20 clocks later, the first user mode 116 clocks later, and `login:` 1,167 clocks earlier | Out of scope (different disk) |
| reason for the every-third-block layout | a layout for a spinning disk | documents of the time not consulted | Out of scope |
| browser screen | — | not opened today | Out of scope |

## Sources

Original work.

- Tools, harness (`examples/09-pdp11/cxx/harness.cpp`) and test model: [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT). The public page is <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/>
- RTL of the CPU, MMU, RK11, clock and boot ROM: [lisper/cpus-pdp11](https://github.com/lisper/cpus-pdp11) (Brad Parker. No license is stated, only a copyright notice). The 29 words of the boot ROM are in [`rtl/bootrom.v`](https://github.com/lisper/cpus-pdp11/blob/master/rtl/bootrom.v)
- UNIX Sixth Edition source: [the V6 tree of TUHS](https://www.tuhs.org/cgi-bin/utree.pl?file=V6). The loop that counts main memory is in [`usr/sys/ken/main.c`](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/ken/main.c), and the source of the block 0 program is [`usr/source/mdec/fsboot.s`](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/source/mdec/fsboot.s). The terms of distribution are [Caldera International's 2002 license](https://www.tuhs.org/Archive/Caldera-license.pdf)
