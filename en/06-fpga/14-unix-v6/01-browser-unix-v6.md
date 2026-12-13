---
book: fpga
chapter: 14
id: 14-1
title: Touching PDP-11 UNIX V6 in the browser — from rkunix to login and ls
tier: 300
source: 自作 (道具とページは tommie-jp/soft-fpga、MIT。CPU の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権表示だけがある。ページが読み込むディスクには UNIX V6 (Caldera の 2002 年のライセンス) が入っている。どれもこの題には写さない)
board: —
device: WEB
ja: 619e98e5c1bcb6e0510267a74eb80e058e9b2609
---

# 14-1 Touching PDP-11 UNIX V6 in the browser — from rkunix to login and ls

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the browser and nothing is built, so there is nothing to wire.

> [!NOTE]
> The seconds were taken by opening the public page in a browser (Playwright's Chromium 149 on a Linux PC) (2026-11-22).
> The clock counts were taken by running a test Wasm built from the same RTL under Node 24, loaded with the public page's disk (`sim/01-boot-and-commands.mjs`).
> It has not been run on a real FPGA board. The speed depends on the PC and the browser.

In Chapter 13, a 64-bit RISC-V core booted Linux. Linux takes 330 million clocks to boot, so the page restored a state in which the boot was already done (13-1).
In this chapter, a 16-bit PDP-11 core boots the 1975 UNIX Sixth Edition (V6). V6 reaches login in 14 million clocks, so the page boots it from the start every time it is opened.

The core is Brad Parker's [cpus-pdp11](https://github.com/lisper/cpus-pdp11), Verilog written in 2009–2010 to run RT-11 and UNIX on an FPGA board.
This chapter does not use an FPGA. It takes the same path as 4-1 (Verilog → Verilator → C++ → Emscripten → browser) and computes the RTL one clock at a time.

The first exercise touches the finished product. Open the public page
<https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/> and `login:` appears in about 10 seconds.
Log in as `root` and type `ls /`, and the answer comes back in about 1 second. In that second the browser computes about 2.38 million clocks of the CPU RTL.

In this exercise you

1. open the page, log in and type commands
2. learn what happens between opening the page and the appearance of `login:`
3. measure the seconds and the clocks one command takes, and read them on three clocks (the PC's clock, the page's reference and the clock inside V6)
4. check the habits of a 1975 terminal (`#` and `@`, `chdir`, an uppercase terminal)

How it is made and what is inside are followed in the next exercises (14-2 boots it on a PC, 14-3 follows the boot, from 14-4 on the Logic Analyzer).

## How the page is built

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/plantuml/01-browser-unix-v6.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The public page — it fetches the disk and boots from the start inside a Worker

rectangle "unix_v6_rk05.dsk\n(one RK05 disk, 2.49 MB)" as DSK #FFF8E1
rectangle "Page index.html\nterminal (xterm.js), Boot Progress,\nRegisters, MMU, Stack / Memory,\nEvent Log, Logic Analyzer" as UI #E6F4EA
rectangle "Worker (sim-worker.js)\nruns 200,000 clocks, then\ntakes keystrokes and controls" as W #E6F4EA
rectangle "sim.wasm (165 kB)\nRTL of cpus-pdp11 (CPU, MMU, RK11,\nconsole, clock) + models of\nmain memory and the disk" as SIM #E6F4EA

DSK --> W : fetch
W --> SIM : passes the disk and resets,\nsends rkunix 3 s later
SIM --> W : characters from the console,\nwaveform record, registers
W --> UI : characters, waveforms, speed
UI --> W : keystrokes, Pause,\ntrigger settings
@enduml
```

</details>

- The page fetches `sim.wasm` (165,008 bytes) and the RK05 disk image (2,494,464 bytes, about 0.78 MB compressed in transfer). The RK05 is a removable 2.5 MB disk, and the V6 distribution fits on one of them
- `sim.wasm` holds more than the CPU. The MMU, the disk controller RK11, the console and the 60 Hz clock are in it as RTL too. Only the contents of main memory and of the disk are held by C++ models
- The Worker runs 200,000 clocks at a time (when the speed field is Normal) and passes the characters and the waveform record to the page. It runs the same way as in 4-9
- The waveform record is a ring (4-8) that keeps the latest 4,096 samples. How to use the Logic Analyzer starts in 14-4

![The public page. Terminal on the left, Registers and MMU on the right, Logic Analyzer at the bottom](../../../06-fpga/14-unix-v6/01-browser-unix-v6-page.png)

Fig. 2 is the screen after logging in and typing `ls /` and `date`. The panels on the right and the Logic Analyzer at the bottom are folded, so they were opened with the triangle to the left of each heading.

| Panel | What it shows | Exercise that looks closer |
| --- | --- | --- |
| Terminal | characters of the console. Click it before typing | this exercise |
| Boot Progress | the five stages of the boot (bootrom, kernel init, mem=, user space, login:) | 14-3 |
| The line above the terminal | PC, PSW, mode (Kernel / User), the current instruction | 14-4 |
| Registers | R0–R5, SP, PC, PSW | 14-4 |
| MMU | 8 sets of page registers each for the kernel and for the user | 14-8 |
| Stack / Memory | the stack, and the memory contents at an address you give | 14-10 |
| Logic Analyzer, Trigger | bus address and data, RD / WR, PC, mode, interrupts | 14-4, 14-6 |
| V6 Filesystem | the list of files on the disk, and taking them out | not used in this exercise |

## Procedure

### Log in and type commands

1. Open the page. `@` appears in the terminal, and 3 seconds later the page types `rkunix` by itself. `@` is the prompt of the boot program, and `rkunix` is the file name of the kernel to boot (14-3)
2. When `login:` appears, click the terminal and type `root` in lowercase. No password is asked, and the prompt `#` appears
3. Type the following five in order

```text
# ls /
# date
# who
# cat /etc/passwd
# ls -l /bin
```

If symbols come out as other characters, set the KBD field above the terminal to US or JIS to match your keyboard.

### Read the speed

A number such as `2.2 MHz (66%)` appears to the right of the speed field (Normal) in the toolbar.
The first number is the clocks computed per second, and the number in parentheses is the ratio to the 3.33 MHz reference the page sets. What the reference means is in "What the results show".

### Count the clocks on a PC

The browser screen does not show a running clock count. To count, fetch the public repository and run the test Wasm with Node.
No build is needed (`tests/sim-test.wasm` is in the repository).

```bash
# bash on WSL2
git clone https://github.com/tommie-jp/soft-fpga.git
curl -O https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/disk/unix_v6_rk05.dsk
node <workbook>/06-fpga/14-unix-v6/sim/01-boot-and-commands.mjs soft-fpga unix_v6_rk05.dsk
```

The script runs 10,000 clocks at a time until characters come out, then idles 400,000 clocks before typing the next line. It runs 30,000 clocks for each character it types.

```text
disk: 2494464 bytes, md5 75669c34990670daa9107cce480a430c
    590 000  @ of the boot ROM
 13 920 000  login:
 17 170 000  first # after typing root  (2 850 000 clocks)
 19 950 000  # ls /  (2 380 000 clocks)
 21 350 000  # date  (1 000 000 clocks)
 22 900 000  # who  (1 150 000 clocks)
 24 890 000  # cat /etc/passwd  (1 590 000 clocks)
 47 300 000  # ls -l /bin  (22 010 000 clocks)
 48 880 000  # date  (1 180 000 clocks)
date 00:13:53 → 00:14:39: 46 seconds on the V6 clock, 27 350 000 clocks in between (594 565 per second)
```

The number on the left is the clock count from reset, and the number in parentheses is the clocks from starting to type the line until the prompt comes back.

## What the results show

### 14 million clocks to login

| Clocks from reset | What happened |
| --- | --- |
| 590,000 | the boot program prints `@` and waits for a file name |
| 990,000–1.2 million | the script types `rkunix` and a newline (in the browser, the page types it after 3 seconds) |
| 13.92 million | `login:` appears |

- From typing `rkunix` to `login:` takes about 12.7 million clocks. In that time the kernel is read from the disk, memory is checked, the first process runs `/etc/init`, and `getty` prints `login:`. What happens in each stage is followed in 14-3
- The Linux of 13-2 took 330 million clocks to reach the shell. V6 needs one twenty-fourth of that. The kernel file `/rkunix` is only 28,636 bytes (seen with `ls -l /`)
- In the browser, it took 1.4 seconds from opening to `@` and 10.0 seconds to `login:`. About 3 seconds of that is waiting for the page to type `rkunix`

### The weight of one command, and three clocks

The same clock count is read on three clocks.

| Command | Clocks | Browser seconds (measured) | At the page's 3.33 MHz reference | On the clock inside V6 |
| --- | --- | --- | --- | --- |
| `root` (login) | 2.85 million | 1.3 s | 0.86 s | 4.8 s |
| `ls /` | 2.38 million | 1.1 s | 0.71 s | 4.0 s |
| `date` | 1.00 million | 0.47 s | 0.30 s | 1.7 s |
| `who` | 1.15 million | 0.52 s | 0.35 s | 1.9 s |
| `cat /etc/passwd` | 1.59 million | 0.57 s | 0.48 s | 2.7 s |
| `ls -l /bin` | 22.01 million | 10.1 s | 6.6 s | 36.7 s |

- The clocks column includes the idling while the line is typed (30,000 clocks per character). The browser seconds were measured from pressing Enter, so the shorter the line, the more the ratio of the two columns is off. Comparing with `ls -l /bin`, (22.01 million − 0.33 million) ÷ 10.1 s = 2.15 MHz, which agrees with the 2.2 MHz on the screen
- The page's 3.33 MHz reference is a rough guide set by the page's author. This RTL executes the instruction that sets a register to 0 (`CLR`) in 5 clocks. Matching this to the roughly 1.5 µs of the same instruction on a real PDP-11/40 gives 5 ÷ 1.5 µs = 3.33 MHz. The clocks per instruction are counted in 14-4. The ratio to the real machine changes with the kind of instruction, so read this column as a rough guide
- The clock inside V6 advances by counting 60 Hz interrupts (14-9). The simulation setting interrupts once every 10,000 clocks, so it advances 1 second per 600,000 clocks. Over the 27.35 million clocks between the two `date` commands, the V6 clock advanced 46 seconds (27.35 million ÷ 600,000 = 45.6 seconds)
- The browser runs 2.2 million clocks per second, so the V6 clock runs 3.7 times as fast as the PC's clock. In about 13 seconds in the browser, the answer of `date` advanced 46 seconds
- `ls -l /bin` takes 9 times as long as `ls /`. `/bin` holds 63 commands (counted with `ls /bin | wc`), and with `-l` it reads the inode of each one to print its size and date

### Habits of a 1975 terminal

Checked with `sim/01-shell-habits.mjs`.

| Typed | What happened | Why |
| --- | --- | --- |
| `echo abx#c` | prints `abc` | `#` erases the previous character. Terminals that printed on paper had no backspace character |
| `echo wrong@echo right` | prints `right` | `@` cancels the whole line typed so far |
| `cd /usr` | `cd: not found` | the command to change directory is `chdir` |
| `pwd` after `chdir /usr` | `/usr` | |
| `ROOT` in uppercase at `login:` | from then on every character printed is uppercase | V6 decides the terminal can print only uppercase. Typing `STTY -LCASE` sets it back |

- To put `#` or `@` in C source, put `\` in front of it (14-12)
- The kernel source is on the disk too. `ls /usr/sys/ken` shows `main.c`, `slp.c` and others, and `wc /usr/sys/ken/slp.c` answers 490 lines. In 14-10 and 14-11 you see on the waveform the moment a few lines of this source run

## Values to check

Taken from the public page (deployed 2026-11-22 03:05 UTC) and from `tests/sim-test.wasm` of 391e29d of the public repository loaded with the public page's disk (md5 `75669c34…`).

| Item | Value | Kind |
| --- | --- | --- |
| until `@` appears | 590,000 clocks. 1.4 s in the browser | checked by running |
| until `login:` appears | 13.92 million clocks. 10.0 s in the browser | checked by running |
| from typing `root` to `#` | 2.85 million clocks. 1.3 s in the browser | checked by running |
| `ls /` | 2.38 million clocks. 1.1 s in the browser. 11 lines (`bin` to `usr`) | checked by running |
| `ls -l /bin` | 22.01 million clocks. 10.1 s in the browser | checked by running |
| speed shown in the browser | 2.2 MHz (65–68%) | checked by running (changes with the PC) |
| 1 second of the V6 clock | 600,000 clocks. 46 seconds and 27.35 million clocks between two `date` commands | checked by running |
| ratio of the V6 clock to the PC's clock | 3.7 times (2.2 million ÷ 600,000) | calculated value |
| `ls /` at the page's 3.33 MHz reference | 0.71 s | calculated value |
| answer of `date` | `Fri Aug 15 00:13:53 EDT 1975` (right after login) | checked by running |
| `#`, `@`, `chdir`, uppercase terminal | as in the table above | checked by running |
| seconds on a real PDP-11/40 | not measured | not checked |

- Running the same steps in Node gives the same clock counts every time (two runs agreed). In the browser the moment each character is typed differs every time, so the counts vary by a few hundred thousand clocks
- `date` starts from 15 August 1975 because V6 starts its clock from the time left in the superblock of the disk. This PDP-11 model has no clock that keeps running with the power off

## Verification by simulation

`sim/01-boot-and-commands.mjs` and `sim/01-shell-habits.mjs` were run on Node 24.14, and the public page was opened in Chromium 149 to measure the seconds (2026-11-22).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| `@`, `login:`, first `#` | 590,000, 13.92 million, 17.17 million clocks | 590 000, 13 920 000, 17 170 000 | Agrees |
| clocks per command | as in the table | same (rounded up in steps of 10,000 clocks) | Agrees |
| browser seconds | `@` 1.4 s, `login:` 10.0 s, `ls /` 1.1 s, `ls -l /bin` 10.1 s | measured only once | Agrees (once) |
| V6 clock | 1 second per 600,000 clocks | 27 350 000 ÷ 46 = 594 565. `date` shows only whole seconds, so there is an error of 1 second | Agrees |
| seconds at 3.33 MHz | 2.38 million ÷ 3.33 million = 0.71 s | calculation | Agrees (calculation) |
| basis of the page's reference | `CLR` takes 5 clocks, about 1.5 µs on the real machine | read the comment in the page's source. The real machine's value is not checked | Out of scope |
| terminal habits | as in the table | same | Agrees |
| figures | one plantuml block diagram and one screenshot | there is no instrument screen figure | Out of scope |

## Sources

Original work.

- Tools, page and harness: `examples/09-pdp11` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT). The public page is <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/>
- CPU RTL: Brad Parker's [cpus-pdp11](https://github.com/lisper/cpus-pdp11). The author's description is [PDP-11 in Verilog](https://www.heeltoe.com/download/pdp11/README.html). The repository states no license, and the source carries a copyright notice (2009–2010). soft-fpga uses a modified version of it as a submodule
- UNIX V6 source and manuals: [the V6 tree of The Unix Heritage Society](https://www.tuhs.org/cgi-bin/utree.pl?file=V6). It is published under the [license](https://www.tuhs.org/Archive/Caldera-license.pdf) issued by Caldera International in 2002
- `#` and `@`, uppercase terminal: [stty(2)](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/man/man2/stty.2) and tty(4) of the V6 manual
