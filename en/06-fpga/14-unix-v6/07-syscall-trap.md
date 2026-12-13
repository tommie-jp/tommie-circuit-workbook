---
book: fpga
chapter: 14
id: 14-7
title: The entry of a system call — into the kernel with the trap instruction, back with rtt
tier: 300
source: 自作 (道具とページは tommie-jp/soft-fpga、MIT。CPU の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権の表示だけがある。動いているのは UNIX 第 6 版で、Caldera が 2002 年に出した BSD 形式のライセンスで公開されている。RTL はこの題に写さず、UNIX のソースは数行だけ引く)
board: —
device: SIM
ja: 0fe18a89351475cee76fc42ed63bfef477cf6beb
---

# 14-7 The entry of a system call — into the kernel with the trap instruction, back with rtt

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the PC and nothing is built, so there is nothing to wire.

> [!NOTE]
> The numbers in this exercise were taken by running soft-fpga's test Wasm model with Node (2026-11-22, `sim/07-syscall.mjs`).
> The disk embedded in the test model differs in content from the public page's disk. Rebuilding the kernel changes both the addresses and the clock counts.
> The browser screen was not opened today. It has not been run on a real FPGA board.

Type `echo hi` in the shell, and `hi` appears and the prompt comes back. In that time the shell and `echo` ask the kernel for work 26 times.
There is one way to ask: execute the `trap` instruction. The UNIX assembler writes this instruction as `sys`.

In 11-10 you added interrupts to your own CPU and saw it jump to a fixed address when a line goes high.
The `trap` instruction makes the same jump with an instruction instead of a line. On the PDP-11 the jump also switches the CPU mode from user to kernel, and the stack is swapped too.
The PDP-11's `trap` and `rtt` correspond to RISC-V's `ecall` and `sret` seen in 13-10.

In this exercise you do three things.

1. count the system calls during `echo hi` one by one
2. pick one `write` that writes 1 character to the terminal, and read its 17-clock entry and 11-clock exit one clock at a time
3. list in order the functions the kernel calls inside that `write`, and see the clock at which the character reaches the terminal's register

## What the trap instruction does

The `trap` instructions are the 256 words from `104400` to `104777` in octal, and the CPU does not use the low 8 bits. UNIX puts the system call number there.
`sys write` is number 4, so it is `104404`.

When the CPU executes a `trap` instruction, it reads the 2 words at addresses 034 and 036 (the **vector**). The word at 034 becomes the new PC, and the word at 036 the new PS (processor status word).
The top 2 bits of the PS are the current mode: 00 is kernel, 11 is user. The 2 bits below them remember the previous mode.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/plantuml/07-syscall-trap.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 sys write through the kernel and back — vector 034, the kernel stack, rtt

rectangle "User program (echo)\nsys indir (104400)\nPS = 170000, SP = 177510" as USER #E3F2FD
rectangle "Vector 034, 036\nnew PC = 000320\nnew PS = 000346" as VEC #FFF8E1
rectangle "Kernel stack\n(down from the top of the u area, 142000)\npushes old PS and old PC" as STACK #FFF8E1
rectangle "trap (assembler) → call\npushes registers, calls trap() in C" as ASM #E6F4EA
rectangle "trap() (C)\nreads the number and arguments from user addresses,\ncalls write() from the sysent table" as C #E6F4EA
rectangle "rtt\nrestores the pushed PC and PS" as RTT #E6F4EA

USER --> VEC : trap instruction
VEC --> STACK : mode changes to kernel
STACK --> ASM
ASM --> C
C --> RTT : return value in R0, failure in the C bit
RTT --> USER : mode returns to user
@enduml
```

</details>

- The contents of the vector are set by a table (`l.s`) made when the kernel is built. The `000346` at 036 is priority 7 (all interrupts held off), and the 6 in the low 5 bits marks "system call"
- There is one stack pointer per mode. When the mode changes, the place SP points to changes too, so the old PS and PC are pushed onto the kernel stack. Where the kernel stack is, is covered in 14-8
- How arguments are passed differs per call. `write` puts the file number in R0, and the buffer address and the character count in the 2 words after `sys`. The return value goes in R0. On failure the C bit of the PS is set and R0 holds the error number

A C program does not execute `sys write` directly. The arguments change on every call, so the library puts the 3 words `sys write; buffer; count` in a writable data area and points at that address with `sys indir` (number 0).
When the kernel sees `indir`, it treats the word pointed to as the real system call. For both the `write` and the `read` seen in this exercise, the instruction word is `104400`.

## Procedure

### Count on a PC

Fetch the public repository. The test model (`examples/09-pdp11/tests/sim-test.wasm`) is in the repository, so no build is needed.

```bash
# bash on WSL2
git clone --recurse-submodules https://github.com/tommie-jp/soft-fpga.git
node <workbook>/06-fpga/14-unix-v6/sim/07-syscall.mjs soft-fpga            # echo hi
node <workbook>/06-fpga/14-unix-v6/sim/07-syscall.mjs soft-fpga date       # another line
```

The script boots `rkunix`, logs in as root and types `echo hi`. The clock at which Enter is sent is T = 0.
The ring (4-8) takes 1 sample every 4 clocks by default, so it is switched to 1 sample per clock. The ring keeps 4096 samples, so the script runs 2048 clocks at a time and reads the new samples (`sim/07-trace-lib.mjs`).

One system call is defined as the span between the following two clocks.

- Start: the clock at which a `trap` instruction in user mode enters the trap (the sample where `TRAP` in the ring is 1)
- End: the clock at which `rtt` finishes and Mode changes from kernel to user

The start of the output is as follows (the columns on the right are left out).

```text
line "echo hi"  console "\r\nhi\r\n# "
    T[clk]  call             user pc  clocks   insns     rd     wr  io  prevmode  other vectors
    100895  fork             010000   124875   10689  22421   6499 1166     6914  {"100":13}
    230778  time             010656     2758     245    484     93  22        2  {"100":1}
    269118  close            007624     2422     220    416     81  17        2  {}
    278633  exec (indir)     007764    24949    2279   4349    814  86       11  {"100":3}
    304481  exec (indir)     007764   306882   28455  53690   9726 1778     4897  {"100":30,"220":6}
    614943  write (indir)    001146    10573     979   1857    301  73        7  {"100":1,"064":1}
    653845  exit             001216    65617    6355  11646   1225 364        2  {"100":6,"220":1,"064":1}
    725206  time             010656     2188     196    380     73  17        2  {}
```

### View in the browser

The [public page](https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/) can stop at the same place (14-1).

1. Boot `rkunix` and log in as root
2. Set Smpl of the Logic Analyzer to `1tick/smpl`
3. Choose `TRAP` as the Trigger type, enter `100` in Post and press Set
4. Press Enter in the terminal. It stops at the shell's next system call
5. To the right of the sample where the `TRAP` line rises, read the rows `Mode`, `PC`, `PSW`, `SP` and `WR`

The public page's disk differs in content from the test disk, so the addresses and the T values may not match this exercise.

## What the results show

### The 17 clocks of the entry

The entry of the `write` with which `echo` writes `h` (T = 614 943) is drawn.
The figure uses a dummy scale of 1 clock = 1 µs, and the time does not stand for anything real. Read the numbers on the horizontal axis as clocks counted from the clock that entered the trap.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/logic/07-syscall-trap.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Trap entry, kernel fetch 17 clocks later
device: generic
sample: 10MHz
window: 30us
start: -6us
signals:
  clk: dio0 clock 1MHz
  TRAP: dio1 pulse 0us 1us
  Mode_User: dio2 edges -6us=1 5us=0
  RD: dio3 edges -6us=0 -4us=1 -2us=0 2us=1 4us=0 6us=1 8us=0 9us=1 11us=0 18us=1 20us=0
  WR: dio4 edges -6us=0 12us=1 14us=0 15us=1 17us=0
  SP_Kernel: dio5 edges -6us=0 11us=1
cursors: [0.75us, 17.75us]
```

</details>

| T [clocks] | CPU state (14-4) | What happens |
| --- | --- | --- |
| −5 to −3 | f1 | reads `104400` from virtual 001144. The physical address is 0201444 (user page 0) |
| −2, −1 | c1, e1 | decodes the instruction and decides on a trap |
| 0 (X1) | w1 | `TRAP` goes to 1. From here the physical address follows the kernel page values |
| 1 to 3 | f1 | reads the next word once, but discards it unused |
| 4 | t0 | enters the trap sequence |
| 5 to 7 | t1 | `Mode` becomes kernel. Reads the new PC `000320` from address 034 |
| 8 to 10 | t2 | reads the new PS `000346` from address 036 |
| 11 to 13 | t3 | PS becomes `030346`, and SP changes from `177510` to `142000`. Writes the old PS `170000` to virtual 141776 (physical 0200276) |
| 14 to 16 | t4 | writes the old PC `001146` to virtual 141774 (physical 0200274) |
| 17 (X2) | f1 | starts fetching the instruction at kernel address 000320 (`trap`) |

- `Mode_User` in the figure is a row made for the figure that is 1 while `Mode` in the ring is user, and `SP_Kernel` is 1 while SP points to the kernel stack. `RD` and `WR` are bus reads and writes, each lasting 2 clocks
- The cursors are placed 3/4 clock to the right to avoid the clock edges. X1 points at the sample T = 0, X2 at T = 17. The trigger mark is not placed because it overlaps the X1 label (T = 0 is the rising edge of `TRAP`)

- The new PS is the vector's `000346` plus the 2 bits "previous mode = user" (`030000`). The kernel uses these 2 bits later to read user addresses
- SP jumps at T = 11 because it switches to the kernel's SP. The user's SP stays at `177510`, kept separately
- The pushed PC `001146` is the address of the word after `sys indir`, which holds the address where the real system call is placed. It is not an instruction
- From starting to fetch the `trap` instruction (T = −5) to starting to fetch the first kernel instruction (T = 17) is 22 clocks. The average instruction measured in this exercise is 10.8 clocks, so the mode changes in the time of 2 instructions

### Inside the kernel — until the character reaches the register

From T = 17 on, the script prints the function entries by name (the kernel's name table is read from `/rkunix` on the disk).

| T [clocks] | Function entered | What it does |
| --- | --- | --- |
| 18 | `trap` (assembler) | pushes the PS, pushes the registers with `call` |
| 246 | `trap` (C) | looks at the kind of trap. 6 + user = system call |
| 568–1640 | `fuiword` × 5 | reads 5 words from user addresses. The `sys indir` word, the word after it, the `sys write` it points to, the buffer address, the count |
| 2134 | `write` → `rdwr` → `writei` | follows the file number to the terminal device |
| 3120 | `ttwrite` → `cpass` → `fuibyte` | reads 1 character from the user's buffer |
| 3931 | `ttyoutput` → `putc` → `ttstart` | puts the character in the output queue and starts transmitting |
| 5456 | — | writes `350` to the terminal's transmit register (physical 0777566). That is `h` (`150`) plus the parity bit |
| 5725 | `klxint` | the transmit-done interrupt (vector 064). It enters in the middle of `write` |
| 7109 | `clock` | the clock interrupt (vector 100, 14-9). This also enters partway |
| 10561 | — | starts fetching `rtt` |

- The 6 times the kernel reads user addresses (5 `fuiword` and 1 `fuibyte`) use an instruction called `mfpi`. Only during the 3 clocks of the read does the `Mode` line become user, and the MMU translates the address with the user pages (14-8)
- After reading these 5 words, `trap()` adds 2 to the pushed PC. The next 2 lines do that

```c
a = fuiword(pc);
pc =+ 2;
```

### The 11 clocks of the exit

| T [clocks] | CPU state | What happens |
| --- | --- | --- |
| 10561–10563 | f1 | reads `rtt` (`000006`) from address 000522 (the end of `call`) |
| 10564, 10565 | c1, e1 | decodes the instruction |
| 10566–10568 | o1 | reads the PC from virtual 141774. The value is `001150` |
| 10569–10571 | o2 | reads the PS from virtual 141776. The value is `170000` |
| 10572 | f1 | `Mode` returns to user, and SP returns to `177510` |

- The PC pushed at the entry is `001146`, and the PC restored at the exit is `001150`. The kernel added 2, so `echo` skips the 1 word after `sys indir` and continues
- The restored PS is `170000` with the C bit 0, and R0 is 1, the number of characters written. A failed call sets the C bit (the first `exec` in the table below)

### The weight of one system call

From the Enter of `echo hi` until the shell enters the `read` that waits for the next line is 761 394 clocks, with 26 system calls.

| Call | Count | Clocks | Instructions | Note |
| --- | --- | --- | --- | --- |
| `time` | 2 | 2 188, 2 758 | 196, 245 | the 2 758 one had 1 clock interrupt |
| `close` | 1 | 2 422 | 220 | fails because the number is not open. C = 1, R0 = 11 (octal. 9 = EBADF) |
| `read` (1 character) | 7 | 5 832–10 458 | 514–962 | the shell reads the typed line 1 character at a time |
| `write` (1 character) | 5 | 10 573–15 927 | 979–1 487 | includes the transmit interrupt |
| `exec` (failed) | 1 | 24 949 | 2 279 | there is no `echo` in the current directory. C = 1, R0 = 2 (ENOENT) |
| `fork` | 1 | 124 875 | 10 689 | makes a copy of the shell (14-8) |
| `exec` (succeeded) | 1 | 306 882 | 28 455 | reads `/bin/echo` from the disk. 6 RK11 interrupts (14-9) |
| `exit` | 1 | 65 617 | 6 355 | switches to another process at the end (14-10) |

- The `time` with no interrupt took 2 188 clocks and 196 instructions, close to the cost of just entering and leaving. The 22 clocks of the entry and 11 of the exit are only 1.5% of it. The rest is saving and restoring registers and `fuiword` reading the number and arguments
- Of the 761 394 clocks, 41 701 clocks (5.5%) and 4 143 instructions were in user mode. Most of the work of `echo hi` is inside the kernel
- There are 2 `exec` calls because the shell first tries the name as typed and, if that fails, tries again with `/bin/` in front (the order in `texec` of `sh.c`)

## Values to check

The test model (`sim-test.wasm`) of 391e29d of soft-fpga was run on Node 24 (2026-11-22). The addresses are those of `/rkunix` on the test disk.

| Item | Value | Kind |
| --- | --- | --- |
| contents of vector 034, 036 | PC `000320`, PS `000346` | checked by running |
| from `TRAP` until Mode becomes kernel | 5 clocks | checked by running |
| from `TRAP` to starting to fetch the first kernel instruction | 17 clocks | checked by running |
| from starting to fetch the `trap` instruction to the same point | 22 clocks | checked by running |
| words pushed onto the kernel stack | PS `170000` at 141776, PC `001146` at 141774 | checked by running |
| from starting to fetch `rtt` until Mode returns to user | 11 clocks | checked by running |
| PC returned to | `001150` (pushed value + 2) | checked by running |
| a 1-character `write` | 10 573 clocks, 979 instructions, 1 857 bus reads and 301 writes | checked by running |
| the character reaches the transmit register | 5 456 clocks after `TRAP` | checked by running |
| reads of user addresses inside `write` | 6 (5 `fuiword`, 1 `fuibyte`) | checked by running |
| `time` with no interrupt | 2 188 clocks, 196 instructions | checked by running |
| system calls of `echo hi` | 26, 761 394 clocks | checked by running |
| of which in user mode | 41 701 clocks (5.5%), 4 143 instructions | checked by running |
| average per instruction | 10.8 clocks (10 573 ÷ 979) | calculated value |
| time on a real PDP-11/40 | — | not checked |

- Running the same steps on the same model gives the same output every time (two runs agreed). In the browser the moment each character is typed differs every time, so the clock interrupts land elsewhere and the clock counts change
- The terminal of this model has the CPU read vector 064 of the transmit-done interrupt 121 clocks after the transmit register is written. A real terminal takes a few ms per character, so the interrupt comes after returning from `write`

## Verification by simulation

`sim/07-syscall.mjs` was run with `sim-test.wasm` of 391e29d of soft-fpga (Node 24.14, 2026-11-22).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| T in Fig. 2 and the entry table | −5, 0, 4, 5, 11, 17 | same | Agrees |
| positions of `RD` and `WR` in Fig. 2 | reads for 2 clocks from −4, 2, 6, 9, 18; writes for 2 clocks from 12, 15 | same | Agrees |
| readings of Fig. 2 | X1 = 0.75 µs, X2 = 17.75 µs, ΔX (Δ is delta) = 17 µs (dummy scale) | same as the readings of the logic fence's `check` | Agrees |
| vector and pushed words | `000320`, `000346`, `170000`, `001146` | same | Agrees |
| T in the function table | 18, 246, 568–1640, 2134, 3120, 3931, 5456, 5725, 7109, 10561 | same | Agrees |
| T and values in the exit table | 10561–10572, PC `001150`, PS `170000` | same | Agrees |
| weight table | as in the table | same | Agrees |
| share of user mode | 41 701 ÷ 761 394 = 5.5% | calculation | Agrees (calculation) |
| share of entry and exit | (22 + 11) ÷ 2 188 = 1.5% | calculation | Agrees (calculation) |
| same output on two runs | same | match with `cmp` | Agrees |
| browser procedure | as in the procedure | needs a browser. The screen layout was written from reading `web/index.html` | Out of scope |
| reason for the discarded read at T = 1 to 3 | not checked | the inside of the RTL was not followed | Out of scope |

## Sources

Original work.

- Tools, page, harness (`examples/09-pdp11/cxx/harness.cpp`) and test model: [examples/09-pdp11](https://github.com/tommie-jp/soft-fpga/tree/main/examples/09-pdp11) of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT). The public page is <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/>
- CPU RTL: [cpus-pdp11](https://github.com/lisper/cpus-pdp11) (Brad Parker). No license is stated
- UNIX Sixth Edition source: [trap.c](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/ken/trap.c), [m40.s](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/conf/m40.s), [sysent.c](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/ken/sysent.c) (The Unix Heritage Society). The 2 quoted lines are from `trap.c`, under the [Caldera license (2002)](https://www.tuhs.org/Archive/Caldera-license.pdf)
