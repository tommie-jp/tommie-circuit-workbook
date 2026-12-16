---
book: fpga
chapter: 0
id: 0-8
title: Installing the tools on Windows (MSYS2)
tier: 200
source: 自作
board: —
device: SIM
ja: cdac5fd281bf077c823c0638e3d83684cd9aff9a
---

# 0-8 Installing the tools on Windows (MSYS2)

0-2 put the tools in a Docker container. For a Windows PC that cannot use Docker, or when you want to open a waveform viewer window outside the container,
this exercise gives the steps to install them directly on Windows with **MSYS2**. It installs Verilator, Icarus Verilog, Yosys and GTKWave, which are enough for the exercises of Chapters 1–3.
After installing, check each tool once with circuits of this book (0-7 and 1-6).

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It only installs tools on the PC, so it has no logic analyzer screen either.

> [!NOTE]
> The steps of this exercise have **not been typed on Windows**. The package names and versions were checked on the MSYS2 package pages (2026-11-29),
> and the check script was run on Linux. The values on Windows are left blank as "measure and fill in".

## Overview

- **MSYS2** is an environment that gives Linux-like commands (bash, pacman) on Windows. Tools are installed with a system called `pacman`
- MSYS2 has several "environments". This book uses **UCRT64**: the terminal opened from "MSYS2 UCRT64" in the Start menu.
  Packages whose names start with `mingw-w64-ucrt-x86_64-` are the UCRT64 tools
- Do not mix environments. Typed in the terminal of another environment (MINGW64, CLANG64 and so on), the installed tools are not found
- Windows `C:\Users\…` is written `/c/Users/…` inside MSYS2
- The Pico SDK (from Chapter 5) is not installed in this exercise. Use the Docker container of 0-2

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/plantuml/08-msys2-windows.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "Install MSYS2\n(installer from\nmsys2.org)" as I #FFF8E1
rectangle "In the UCRT64 terminal\npacman -Syu\n(update everything)" as U #E8F0FE
rectangle "Install the tools\nwith pacman -S" as S #E8F0FE
rectangle "Check five items\nwith check-tools.sh" as C #E6F4EA

I --> U
U --> S
S --> C
@enduml
```

</details>

## 1. Install MSYS2

1. Get the installer from the [MSYS2 page](https://www.msys2.org/) and install it in the default place (`C:\msys64`)
2. Open **MSYS2 UCRT64** from the Start menu
3. Update everything. If it tells you to close the terminal partway, close it, reopen UCRT64 and type the command again

```bash
# MSYS2 UCRT64 terminal (Windows)
pacman -Syu
```

## 2. Install the tools

```bash
# MSYS2 UCRT64 terminal (Windows)
pacman -S --needed \
    mingw-w64-ucrt-x86_64-verilator \
    mingw-w64-ucrt-x86_64-gcc \
    mingw-w64-ucrt-x86_64-python \
    make \
    mingw-w64-ucrt-x86_64-iverilog \
    mingw-w64-ucrt-x86_64-yosys \
    mingw-w64-ucrt-x86_64-gtkwave \
    git
```

| Package | Used for | Version on the page (2026-11-29) |
| --- | --- | --- |
| `mingw-w64-ucrt-x86_64-verilator` | lint and conversion to C++ (0-7, Chapters 1–3) | 5.054-1 |
| `mingw-w64-ucrt-x86_64-gcc` | builds the C++ that Verilator writes | 16.2.0-7 |
| `mingw-w64-ucrt-x86_64-python` | called by Verilator during `--build` (note below) | (check on the page) |
| `make` | called by Verilator during `--build` | (check on the page) |
| `mingw-w64-ucrt-x86_64-iverilog` | testbenches written in Verilog (3-6) | 1~13.0-2 |
| `mingw-w64-ucrt-x86_64-yosys` | synthesis and circuit size (5-24, 8-8) | 0.66-1 |
| `mingw-w64-ucrt-x86_64-gtkwave` | waveform viewer (0-6) | 3.3.128-1 |

- `--needed` does not reinstall what is already installed
- On the MSYS2 page, the only dependencies of Verilator were `perl` and `libwinpthread`. Building C++ with `--build` needs a compiler and `make` separately.
  Python was added because, when `--build` was run on Linux, Verilator called `verilator_includer` (a Python script) (an estimate; not checked on Windows)
- These versions differ from the ones used to check this book (Verilator 5.042, Icarus Verilog 12.0, Yosys 0.70+16). The number of lint warnings (0-7) and the synthesis numbers (8-8) can change with the version

## 3. Check

Get the textbook repository and run the check script inside `06-fpga`.

```bash
# MSYS2 UCRT64 terminal (Windows)
cd /c/Users/<name>
git clone https://github.com/tommie-jp/tommie-circuit-workbook.git
cd tommie-circuit-workbook/06-fpga
sh 00-tools/sim/08-msys2-check.sh
```

The script runs five items in order and stops at the first one that fails (`set -eu`).

```sh
# check-tools.sh  (excerpt)
verilator --lint-only -Wall -Wno-DECLFILENAME 00-tools/sim/07-verilator-lint-good.v
verilator -Wall -Wno-DECLFILENAME --cc --exe --build -j 2 --Mdir "$B/obj" --top-module full_adder \
    "$PWD/01-combinational/sim/06-adders.v" "$PWD/01-combinational/sim/06-adders-tb.cpp" > "$B/build.log"
"$B/obj/Vfull_adder"
iverilog -o "$B/a.vvp" 01-combinational/sim/06-adders.v 01-combinational/sim/06-adders-tb.v
vvp -n "$B/a.vvp"
yosys -p "read_verilog 01-combinational/sim/06-adders.v; synth_gowin -top full_adder; tee -q -o $B/stat.txt stat" > "$B/yosys.log"
```

- `$B` is a work folder made with `mktemp -d`. It keeps the textbook folder clean
- The sim files are numbered, like `06-adders.v`, and differ from the module name (`full_adder`). That is why the lint's `DECLFILENAME` (0-7) is silenced
- The `.cpp` is passed with an absolute path, `"$PWD/…"`. With some Verilator versions, a relative path makes the build fail (0-11)

GTKWave is a tool that opens a window, so the script does not check it. Open the VCD of 0-6 and see that the waveform window appears.

## Values to check

The results of running on Linux (Verilator 5.042, Icarus Verilog 12.0, Yosys 0.70+16), and a column to fill in on Windows.

| What to check | Output on Linux | Output on Windows (MSYS2 UCRT64) |
| --- | --- | --- |
| 1 versions | `Verilator 5.042`, `Icarus Verilog version 12.0`, `Yosys 0.70+16` | measure and fill in |
| 2 lint (`good.v` of 0-7) | no warnings, `lint ok` | measure and fill in |
| 3 build and run the full adder | the same 8 lines as 1-6 (up to `1 1 1 1 1`) | measure and fill in |
| 4 Icarus Verilog | `sum ok 8/8` | measure and fill in |
| 5 Yosys synthesis | `9 cells`, `2   LUT3` | measure and fill in (the number can change because the version differs) |
| last | `all ok`, exit code 0 | measure and fill in |

- The 8 lines of item 3 are the same as the output in "Run it" of 1-6: after the heading `# a b cin sum cout`, from `0 0 0 0 0` to `1 1 1 1 1`
- The 9 cells of item 5 are 2 LUT3 (sum and cout), 3 input buffers, 2 output buffers and 2 `$scopeinfo`, marks that keep the hierarchy names (not parts of the circuit)
- If an item fails, reinstall the tool of that item. If only item 3 fails, the compiler, `make` or Python is often missing (an estimate)

## Verification by simulation (Windows not covered)

The check script is in `sim/08-msys2-check.sh`. It was run in `06-fpga` on Linux (Ubuntu on WSL2) and gave the values in the "Output on Linux" column of the text.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| 1 versions | 5.042, 12.0, 0.70+16 | the same | Agrees |
| 2 lint | no warnings | no warnings | Agrees |
| 3 full adder | 8 lines | the same 8 lines as the table of 1-6 | Agrees |
| 4 Icarus Verilog | `sum ok 8/8` | the same | Agrees |
| 5 Yosys | 9 cells, LUT3 2 | the same | Agrees |
| overall | `all ok`, exit code 0 | the same | Agrees |
| package names and versions | as in the table | all eight MSYS2 package pages opened with 200 and the versions were read | Agrees |

Not checked:

- Typing `pacman` in MSYS2 on Windows, and the script passing with the installed tools (no Windows PC was used)
- Whether Python and `make` are really needed (an estimate from the Linux build log)

## Sources

Original work. The MSYS2 installation follows the [MSYS2 page](https://www.msys2.org/), the differences between environments follow [MSYS2 Environments](https://www.msys2.org/docs/environments/),
and the package versions and dependencies follow the MSYS2 package pages such as [mingw-w64-ucrt-x86_64-verilator](https://packages.msys2.org/packages/mingw-w64-ucrt-x86_64-verilator).
