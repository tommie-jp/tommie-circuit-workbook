---
book: fpga
chapter: 14
id: 14-10
title: swtch — seeing "You are not expected to understand this" on the waveform
tier: 300
source: 自作 (道具とページは tommie-jp/soft-fpga、MIT。CPU の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権の表示だけがある。動いているのは UNIX 第 6 版で、Caldera が 2002 年に出した BSD 形式のライセンスで公開されている。RTL はこの題に写さず、UNIX のソースは数行だけ引く)
board: —
device: SIM
ja: 8bec4a4ac686f69d4c5b05e10019153c7342650b
---

# 14-10 swtch — seeing "You are not expected to understand this" on the waveform

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside a PC and nothing is built, so there is nothing to wire.

> [!NOTE]
> The numbers in this exercise were taken by running the test Wasm model of soft-fpga (391e29d) with Node (2026-11-22, `sim/10-swtch-sswap.mjs`).
> The disk embedded in the test model differs in content from the public page's disk. The kernel `/rkunix` and `cc` are the same on the two disks (`sim/10-compare-disks.mjs`), so the addresses are the same on the public page too.
> The browser screen was not opened today. It has not been run on a real FPGA board.

The kernel of UNIX Sixth Edition (V6) has one often-quoted comment. It is `You are not expected to understand this.`, written at the end of `swtch()`, the function that switches processes.
The comment is usually introduced with the following three statements.

1. The function restores an earlier stack frame, and `return` returns from a different function
2. It relied on the way the PDP-11 C compiler saved registers
3. Dennis Ritchie later wrote that this design was fundamentally broken

In this exercise the real V6 kernel is stopped just before the line under the comment, and the three statements are checked with register and stack values.
On the way you also find that this line does its work only when the disk is much slower than the CPU.

## The code and three functions

Under the comment are the following 4 lines ([`ken/slp.c`](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/ken/slp.c)).

```c
    if(rp->p_flag&SSWAP) {
        rp->p_flag =& ~SSWAP;
        aretu(u.u_ssav);
    }
```

`rp` is the process about to run. If that process carries the `SSWAP` mark, the mark is cleared and `aretu(u.u_ssav)` is called.
Right after this, `swtch()` does `return(1)`.

`aretu` and its companions `savu` and `retu` are short functions written in assembler ([`conf/m40.s`](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/conf/m40.s)).

| Function | What it does |
| --- | --- |
| `savu(a)` | writes the current SP and R5 to the 2 words that `a` points to |
| `retu(p)` | rewrites KISA6 to `p` to switch the u area, and reads the 2 words of `u.u_rsav` into SP and R5 |
| `aretu(a)` | leaves the u area as it is, and reads the 2 words that `a` points to into SP and R5 |

Only SP and R5 are saved, not the PC. R5 is the C frame pointer.
The u area is a 1 KB block per process holding the kernel stack and the `user` structure, and it appears at kernel address 140000 (14-8).
`u.u_rsav` is at its start, address 140000, and `u.u_ssav` is at address 140336. All addresses are in octal.

## Why a second save area is needed

One case in which `SSWAP` is set is when memory runs short in `newproc()`, the body of `fork`.
There is no room for the child, so the parent writes its own memory as it is out to the swap area. The written copy becomes the child. Things then happen in this order.

1. `newproc` calls `savu(u.u_rsav)` and `savu(u.u_ssav)`. Both places get the SP and R5 of the `newproc` frame
2. `newproc` calls `xswap`, and `xswap` calls `swap`. `swap` asks the disk to write and waits with `sleep` until it is done
3. `sleep` calls `swtch`. `swtch` first does `savu(u.u_rsav)`, so the parent's `u.u_rsav` changes to the values of the `swtch` frame
4. The disk reads the parent's memory and writes it to the swap area

A real disk is slow, so 3 finishes before 4. The child's `u.u_rsav` written to the disk points to the frames the parent stacked in order to wait.
If the child started from there, it would wait for a write that finished long ago.
So the same values are also kept in `u.u_ssav`, which 3 does not change, and the child gets the `SSWAP` mark. When the child runs for the first time, `swtch` sees the mark and replaces SP and R5 with the values in `u.u_ssav`.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/plantuml/10-swtch.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Kernel stack in the child's u area — aretu moves SP and R5 below the 4 frames the parent stacked

rectangle "u.u_rsav (140000)\nSP 141576, R5 141606" as RSAV #FFF8E1
rectangle "u.u_ssav (140336)\nSP 141672, R5 141712" as SSAV #E6F4EA

rectangle "Kernel stack (lower addresses at the top)" {
  rectangle "swtch frame  R5 141606\nreturns to sleep+170" as F1 #FFF8E1
  rectangle "sleep frame  R5 141622\nreturns to swap+212" as F2 #FFF8E1
  rectangle "swap frame  R5 141640\nreturns to xswap+126" as F3 #FFF8E1
  rectangle "xswap frame  R5 141662\nreturns to newproc+372" as F4 #FFF8E1
  rectangle "newproc frame  R5 141712\nreturns to fork+46" as F5 #E6F4EA
  rectangle "fork frame  R5 141726\nreturns to trap1+26" as F6 #FFFFFF
}

F1 -[hidden]down-> F2
F2 -[hidden]down-> F3
F3 -[hidden]down-> F4
F4 -[hidden]down-> F5
F5 -[hidden]down-> F6
RSAV -right-> F1 : read by retu
SSAV -right-> F5 : read by aretu
@enduml
```

</details>

- The 4 yellow ones are frames the parent stacked to wait for the disk. The child never called `sleep` or `swap`, yet it has them because they were copied along with the memory
- The addresses in the figure are the values measured in "What the results show" below

`SSWAP` is set in two other places: `expand()`, which grows memory, and `xalloc()`, where `exec` loads shared text.
Commands with shared text such as `sh`, `ls` and `cc` take the `xalloc()` path at every `exec`. This exercise looks at the `newproc()` path, which takes the form the comment talks about.

## Procedure

### Count on a PC

All you need is Node (22 or later) and a copy of [soft-fpga](https://github.com/tommie-jp/soft-fpga). The test Wasm model is in the repository, so no build is needed.

```bash
# bash on WSL2
git clone https://github.com/tommie-jp/soft-fpga.git
node <workbook>/06-fpga/14-unix-v6/sim/10-swtch-sswap.mjs soft-fpga
```

The script works in this order. It takes about 25 seconds in all.

1. Boot V6, log in as root, create a program `swp.c` that runs out of memory with `cat`, and pass it through `cc`. Multiplying a process grown by 16000 bytes into 8 with `fork` uses up the room in main memory (the RTL's main memory goes up to octal address 600000, 192 KB)

   ```c
   main(){ int i; sbrk(16000); for(i=0;i<3;i++) fork(); sleep(4); }
   ```

2. Add a wait of 4096 clocks before each RK11 transfer (the same setting as "RK seek" in 14-9)
3. Set a trigger on the clock at which the instruction word 142762 is fetched at address 016000. That is `bicb $10,1(r2)`, the C `rp->p_flag =& ~SSWAP`. The instruction is passed only when `SSWAP` is set
4. Run `a.out` and stop at the trigger. From the clock-by-clock record left in the ring (4-8), list SP, R5 and the bus reads and writes
5. Set the wait back to 0 and do the same
6. Stop once more, move the trigger to address 035004 (`fork+46`), and read the registers where it returned

### See it in the browser

The [public page](https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/) can stop at the same place. For the screen layout see 14-1, for the trigger see 14-6.

1. Log in as root, create the `swp.c` above with `cat >swp.c` and pass it through `cc swp.c`. That `cc` works and `a.out` runs on the public page's disk too was checked with the PC model
2. Set "RK seek" of the Logic Analyzer to `4K clk (1.2 ms)`
3. Choose `V6 swtch: SSWAP path (aretu u_ssav)` from the Trigger presets and press Set
4. Run `a.out` in the terminal. When it stops, read the chain of R5 in the Stack / Memory panel

Do 2 and 3 after creating `swp.c`. If you set them first, it stops on the `xalloc()` path taken by the `exec` of the login and of `cc`.

## What the results show

### The stack at the moment it stops

When it stops, `retu` is done, SP is 141576 and R5 is 141606. These equal the 2 words of the child's `u.u_rsav`.
V6 C puts the caller's R5 at `(R5)` and the return address at `2(R5)` at the entry of a function. Following the chain from R5 reads the call history.

| R5 | Return address | Frame of which function |
| --- | --- | --- |
| 141606 | 014442 (`sleep+170`) | `swtch` |
| 141622 | 045716 (`swap+212`) | `sleep` |
| 141640 | 020510 (`xswap+126`) | `swap` |
| 141662 | 016420 (`newproc+372`) | `xswap` |
| 141712 | 035004 (`fork+46`) | `newproc` |
| 141726 | 022534 (`trap1+26`) | `fork` |

What is running is the newborn child, and it is not waiting for the disk. Still, the top 4 rows are there. The order of 3 and 4 in the previous section is left on the stack as it was.
If it returned like this, the return address would be `sleep+170`.

### Before and after aretu

With the fetch at address 016000 as T = 0, the events are listed by clock.

| T [clocks] | Address | What happened | SP | R5 |
| --- | --- | --- | --- | --- |
| 0 | 016000 | fetch `bicb $10,1(r2)` (trigger) | 141576 | 141606 |
| 30 | 141576 | write the argument 140336 (address of `u.u_ssav`) to the stack | 141576 | 141606 |
| 33 | 016012 | fetch `jsr pc,*$_aretu` | 141576 | 141606 |
| 41 | 141574 | push the return address 016016 | 141574 | 141606 |
| 98 | 140336 | read the first word of `u.u_ssav`, 141672 | **141672** | 141606 |
| 109 | 140340 | read the second word, 141712 | 141672 | **141712** |
| 141 | 016016 | return to `swtch` and fetch `mov $1,r0` | 141672 | 141712 |

- Just by reading 2 words, SP moves from 141576 to 141672 and R5 from 141606 to 141712
- `aretu` returns to the rest of `swtch` with `jmp (r1)`, so the PC stays inside `swtch`. The function is the same; only the frame has been replaced by that of `newproc`
- Following the chain from R5 at T = 141 gives `fork+46`, `trap1+26`, `trap+560`. The 4 frames the parent stacked are gone from the history

### return(1) returns to fork

`return(1)` becomes `jmp cret`. `cret` is the common cleanup every V6 C function uses at its exit, and it takes the registers and the return address relative to R5.

| T [clocks] | Address read | Value read | Goes into |
| --- | --- | --- | --- |
| 175 | 141710 | 063154 | R4 |
| 186 | 141706 | 063230 | R3 |
| 197 | 141704 | 057722 | R2 |
| 216 | 141712 | 141726 | R5 (`fork` frame) |
| 227 | 141714 | 035004 | PC (`fork+46`) |

At T = 231 the CPU fetches `tst r0` at address 035004. It is the instruction right after `newproc()` is called inside `fork`, and R0 is 1.
It was not `fork` that called `swtch`, yet the `return(1)` of `swtch` took the form of `newproc` returning 1 to `fork`. This is the first statement.
The parent returns to the same address with the `return(0)` at the end of `newproc`. `fork` goes on as the child if R0 is 1 and as the parent if it is 0.

This way of returning works because the V6 C compiler makes the same shape of frame for every function.
Every function calls the same `csv` at its entry, which pushes R4, R3 and R2 right below R5 in the same order. The exit is the same `cret`, which relies on R5 alone to take out the 3 registers and the return address.
So if R5 is pointed at another function's frame before `return`, it passes as that function's `return`. This rule is what the second statement refers to.

### With a fast disk, nothing happens

Setting the wait before the transfer back to 0 and doing the same, the values do not change across `aretu`.

| Wait before the transfer | `u.u_rsav` | `u.u_ssav` | Before `aretu` (SP, R5) | After `aretu` (SP, R5) |
| --- | --- | --- | --- | --- |
| 4096 clocks | 141576, 141606 | 141672, 141712 | 141576, 141606 | 141672, 141712 |
| 0 | 141672, 141712 | 141672, 141712 | 141672, 141712 | 141672, 141712 |

With a wait of 0, the RK11 of this model starts the transfer as soon as it is asked to write.
`u.u_rsav` is the first 2 words of the u area, so it goes out to the disk before the parent's `swtch` rewrites it. The order of 3 and 4 in the previous section is swapped, and the two save areas hold the same values.
It still returns to `fork+46` with R0 = 1. `aretu(u.u_ssav)` is called but changes nothing.

A real RK05 takes about 70 ms on average for the head movement and the rotational wait together (14-9).
The model's 4096 clocks correspond to 1.2 ms in the screen display. That much wait is enough to make the order the same as on the real machine, and this line does its work.
`aretu(u.u_ssav)` is a line that assumes the disk is much slower than the CPU.

### What Ritchie wrote later

Dennis Ritchie takes up this comment in a later page, [Odd Comments and Strange Doings in Unix](https://9p.io/who/dmr/odd.html).
Ritchie says the comment was meant as "This won't be on the exam".
He goes on to write that the mechanism of exchanging processes with `savu` and `retu` was fundamentally broken,
because it switched to an earlier stack frame and ran the return code in a different function from the one that saved the state.
It worked with the PDP-11 compiler because the return code was the same in every function. With the Interdata compiler, the return code changed with the registers saved.
When Ritchie and Steve Johnson first moved the system to another machine, this part was "on the exam". After about a week of struggling, the two rebuilt the mechanism. The third statement is this story.

In the table above too, the `cret` of `swtch` cleans up the frame of `newproc`. With a compiler whose frames differ by function, neither the places of R4, R3 and R2 nor the position of the return address would match.

In the Seventh Edition, the three functions were replaced by `save` and `resume` ([`m40.s`](https://github.com/dspinellis/unix-history-repo/blob/Research-V7/usr/sys/40/m40.s)). They have the same form as `setjmp` and `longjmp` and do not rely on another function's `return`. The comment is gone too.
`u_ssav` and `SSWAP` remain in the Seventh Edition. `swtch` calls `resume(p->p_addr, n? u.u_ssav: u.u_rsav)` at its end ([`slp.c`](https://github.com/dspinellis/unix-history-repo/blob/Research-V7/usr/sys/sys/slp.c)).
What was rebuilt is the way frames are switched; the design with two save areas remained.

## Values to check

The test Wasm model of soft-fpga 391e29d was run on Node 24.14 (2026-11-22). Addresses are octal, and T is the clock count from the fetch at address 016000.

| Item | Value | Kind |
| --- | --- | --- |
| word at the `swtch` entry 015562 | 004567 (`jsr r5,csv`) | checked by running |
| SP, R5 when stopped (wait 4096) | 141576, 141606 (same as `u.u_rsav`) | checked by running |
| chain of R5 when stopped | `sleep`, `swap`, `xswap`, `newproc`, `fork`, `trap1` | checked by running |
| 2 words of `u.u_ssav` | 141672, 141712 | checked by running |
| clock at which SP changes | after the read at T = 98 (141576 → 141672) | checked by running |
| clock at which R5 changes | after the read at T = 109 (141606 → 141712) | checked by running |
| clock of the return to `swtch` | T = 141 (fetch at address 016016) | checked by running |
| 5 words read by `cret` | 063154, 063230, 057722, 141726, 035004 | checked by running |
| fetch of `fork+46` | T = 231, R0 = 1, SP 141716, R5 141726 | checked by running |
| before and after `aretu` with wait 0 | neither SP nor R5 changes (141672, 141712) | checked by running |
| stopped with the trigger at `fork+46` | R0 = 1, SP 141716, R5 141726 | checked by running |
| `cc swp.c` and `a.out` on the public page's disk | they work. `a.out` is 568 bytes | checked with the PC model |
| time of the 4096-clock wait | 1.2 ms | value shown on the screen. Not checked |
| clocks until the parent's `swtch` rewrites `u.u_rsav` with wait 0 | not measured | not checked |

- Running the same steps twice, the output does not change by a single character. The value of KISA6 (the place of the u area) changes if the disk contents differ
- No interrupt came between T = 0 and T = 231. `aretu` re-enables interrupts at its end, so the clock interrupt (14-9) may come in here on some runs. Then the numbers after T = 141 grow
- In the run with wait 0, the T values are 18–27 clocks larger than in the 4096 run (the return to `swtch` is at T = 159, the fetch of `fork+46` at T = 258). Some gaps between bus reads and writes are longer, but the reason has not been checked

## Verification by simulation

`sim/10-swtch-sswap.mjs` was run against soft-fpga 391e29d (Node 24.14, 2026-11-22).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| SP, R5 when stopped and `u.u_rsav` | 141576, 141606 | same | Agrees |
| 6 levels of the R5 chain | as in the table | same | Agrees |
| T in the table before and after `aretu` | 0, 30, 33, 41, 98, 109, 141 | same | Agrees |
| T and values in the `cret` table | 175, 186, 197, 216, 227 | same | Agrees |
| return address | `fork+46` (035004), R0 = 1 | same | Agrees |
| run with wait 0 | `u.u_rsav` = `u.u_ssav`, no change across it | same | Agrees |
| trigger at `fork+46` | SP = R5 of `u.u_ssav` + 4 (141716), R5 = contents of that address (141726) | same | Agrees |
| soft-fpga test `tests/swtch` | 14 cases | all 14 passed | Agrees |
| kernel and `cc` are the same on the two disks | same | md5 of `/rkunix`, `/bin/cc`, `/lib/c0` match | Agrees |
| steps in the browser (preset, Stack / Memory panel) | as in the steps | needs a browser. The preset name was checked in the soft-fpga source | Out of scope |
| Ritchie's page and the Seventh Edition source | as in the text | checked by reading the page, `slp.c` and `m40.s` | Agrees (read) |

## Sources

Original work. The subject and the observation steps follow the soft-fpga document [Seeing "You are not expected to understand this" with the Logic Analyzer (in Japanese)](https://github.com/tommie-jp/soft-fpga/blob/main/docs/09-PDP11/27-swtch-You-are-not-expected-to-understand-this.md), and the numbers were taken again.

- Tools, page and test (`examples/09-pdp11/tests/swtch`): [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT). The public page is <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/>
- CPU RTL: Brad Parker's [cpus-pdp11](https://github.com/lisper/cpus-pdp11). soft-fpga uses a [copy](https://github.com/tommie-jp/cpus-pdp11) with changes such as a wait added to the RK11
- UNIX Sixth Edition source: [the V6 tree of TUHS](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/ken/slp.c) (`ken/slp.c`, `conf/m40.s`). It is published under [Caldera's 2002 license](https://www.tuhs.org/Archive/Caldera-license.pdf)
- Ritchie's explanation: [Odd Comments and Strange Doings in Unix](https://9p.io/who/dmr/odd.html)
- Seventh Edition source: the Research-V7 branch of [dspinellis/unix-history-repo](https://github.com/dspinellis/unix-history-repo/blob/Research-V7/usr/sys/sys/slp.c)
