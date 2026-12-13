---
book: fpga
chapter: 0
id: 0-2
title: Installing the tools — Verilator and the Pico SDK in Docker
tier: 50
source: 自作
board: —
device: SIM
ja: 4f62d56d634188c0918956ed69db7c3aabc7bd60
---

# 0-2 Installing the tools — Verilator and the Pico SDK in Docker

This exercise has no wiring diagram and no Analog Discovery 3 figure. There is nothing to build: it only installs tools on the PC.

This book uses 2 sets of tools.

- **Verilator**: checks Verilog (lint), turns it into C++ and simulates it. Used in Chapters 1–4
- **Pico SDK**: turns C / C++ into a `.uf2` for the Pico 2. Used from Chapter 5

Installed directly on the PC, the procedure easily breaks on version differences. So the tools go into Docker containers: the PC stays clean, and everyone gets the same versions.

## The tools as a whole

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/plantuml/02-install-tools-docker.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "PC (Docker)" {
  rectangle "Container sfa-dev\nUbuntu 24.04 + Verilator + cmake\n(docker/compose.yml of soft-fpga)" as A #E8F0FE
  rectangle "Container wb-pico-sdk\nUbuntu 24.04 + Pico SDK + arm-none-eabi-gcc\n(the Dockerfile of this exercise)" as B #E8F0FE
}
rectangle "counter.v\n(Verilog)" as V #FFF8E1
rectangle "build/sim\n(simulator that runs on the PC)" as S #E6F4EA
rectangle "blink.uf2\n(file to write to the Pico 2)" as U #E6F4EA

V --> A : lint and\nVerilator
A --> S
B --> U : C source
@enduml
```

</details>

## 1. Verilator (the soft-fpga Docker)

The soft-fpga repository provides a container with Verilator in it.

```bash
# bash on WSL2
git clone https://github.com/tommie-jp/soft-fpga.git
cd soft-fpga
docker compose -f docker/compose.yml run --rm dev
```

The first time, the container is built (`docker/Dockerfile`). It installs Verilator from source on Ubuntu 24.04 (the version is `VERILATOR_TAG` in the Dockerfile; v5.048 when this was checked), so it takes a while.
From the second time on, the container already built starts at once.

When the prompt appears, type the following inside the container. The repository is at `/work`.

```bash
# bash inside the container (the repository is at /work)
verilator --version
cmake -S examples/01-counter -B /tmp/b1
cmake --build /tmp/b1
/tmp/b1/sim
```

`examples/01-counter` is an 8-bit counter, used in 0-5. Here you only check that "the Verilog becomes C++ and runs".

The lint that finds mistakes in the Verilog is the next single line. 0-7 uses it in detail.

```bash
# bash inside the container (the repository is at /work)
verilator --lint-only -Wall examples/01-counter/verilog/counter.v
```

With no warnings, only the 3 lines of Verilator's report (Verilation Report) appear, and the exit code is 0.

## 2. Pico SDK (a Dockerfile of your own)

The Pico SDK is not in soft-fpga's `docker/Dockerfile`. For the Pico 2, make the following `Dockerfile` separately.

```dockerfile
FROM ubuntu:24.04
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        ca-certificates git cmake ninja-build build-essential python3 \
        gcc-arm-none-eabi libnewlib-arm-none-eabi libstdc++-arm-none-eabi-newlib \
    && rm -rf /var/lib/apt/lists/*
ARG PICO_SDK_TAG=2.2.0
RUN git clone --depth 1 --branch ${PICO_SDK_TAG} https://github.com/raspberrypi/pico-sdk.git /opt/pico-sdk
ENV PICO_SDK_PATH=/opt/pico-sdk
WORKDIR /work
CMD ["bash"]
```

```bash
# bash on WSL2
docker build -t wb-pico-sdk .
```

As a test, build a small C program that toggles GP15 every 0.5 s. Put 3 files in a work folder.

`main.c`:

```c
#include "pico/stdlib.h"

int main(void) {
    gpio_init(15);
    gpio_set_dir(15, GPIO_OUT);
    while (true) {
        gpio_put(15, 1);
        sleep_ms(500);
        gpio_put(15, 0);
        sleep_ms(500);
    }
}
```

`CMakeLists.txt`:

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(blink C CXX ASM)
pico_sdk_init()
add_executable(blink main.c)
target_link_libraries(blink pico_stdlib)
pico_add_extra_outputs(blink)
```

Copy `pico_sdk_import.cmake` from `external/` of the Pico SDK (inside the container it is `/opt/pico-sdk/external/pico_sdk_import.cmake`).

```bash
# bash on WSL2
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD":/work wb-pico-sdk \
  bash -c 'cmake -S . -B build -DPICO_BOARD=pico2 && cmake --build build -j8'
```

If `build/blink.uf2` appears, the tools are installed.

- Forget `PICO_BOARD=pico2` and the build is for the Pico (RP2040); it does not run on the Pico 2
- During configuration, "TinyUSB submodule has not been initialized" appears. It does not matter as long as you do not use `printf` over USB; carry on
- During configuration, picotool is fetched from the network and built. Without a network it fails
- Writing the `.uf2` to the Pico 2 is done on the PC side. Hold the BOOTSEL button while connecting USB, and copy `blink.uf2` to the USB drive that appears. USB cannot be reached from inside the container

## Values to check

Both containers were actually run, and gave the following output (Ubuntu on WSL2, Docker 29.6).

| What to check | What to type | What came out |
| --- | --- | --- |
| Verilator version | `verilator --version` (inside sfa-dev) | `Verilator 5.048 2026-04-26 rev v5.048` |
| Building and running the counter | `/tmp/b1/sim` | `OK: all checks passed (head=644)` |
| lint | `verilator --lint-only -Wall …/counter.v` | no warnings (exit code 0) |
| Pico SDK version | `git -C /opt/pico-sdk describe --tags` (inside wb-pico-sdk) | `2.2.0` |
| Compiler | `arm-none-eabi-gcc --version` | `13.2.1 20231009` |
| `.uf2` | `ls -l build/blink.uf2` | a file of 12800 bytes appears |

`/tmp/b1/sim` is the self-test in `examples/01-counter/cxx/main_linux.cpp`; when everything passes it prints one `OK` line.
One of the checks is "after reset, 100 clocks make `count` 100": counting from 0, it becomes 100 on the 100th rising edge. `head=644` is the number of records, including the checks after that.
This exercise does not write `blink.uf2` to a Pico 2 and run it. The check on hardware is in 0-3 and 0-4.

## Verification by simulation (including items out of scope)

As in the text, soft-fpga's `docker/Dockerfile` (`sfa-dev:local`, Verilator v5.048) and `wb-pico-sdk` from the `Dockerfile` above were built and checked.
soft-fpga gave the same results at both `ac6b663` and the latest (`a96633a`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Verilator version | `Verilator 5.048 2026-04-26 rev v5.048` | the same | Agrees |
| lint of `counter.v` | no warnings, exit code 0 | no warnings, exit code 0 (the 3 lines of the Verilation Report) | Agrees |
| Building and running the counter | `OK: all checks passed (head=644)` | the same (includes the check that count is 100 after 100 clocks) | Agrees |
| Pico SDK version | `2.2.0` | `2.2.0` | Agrees |
| Compiler | `13.2.1 20231009` | `arm-none-eabi-gcc (15:13.2.rel1-2) 13.2.1 20231009` | Agrees |
| `blink.uf2` | 12800 bytes | 12800 bytes | Agrees |

Not verified:

- Writing `blink.uf2` to a Pico 2 and running it (hardware; 0-3 and 0-4)

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`, `npm run pico`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| LED blink | GP15 toggles every 500 ms | C: mock of the Pico SDK; picoemu (Cortex-M33) |

Not checked: the lighting on real hardware

## Sources

Original work. The Verilator container is from `docker/` and `examples/01-counter` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga).
The Pico SDK is 2.2.0 of [raspberrypi/pico-sdk](https://github.com/raspberrypi/pico-sdk).
The use of the Pico SDK is from Raspberry Pi's "Getting started with Raspberry Pi Pico-series".
