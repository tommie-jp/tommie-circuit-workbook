---
book: fpga
chapter: 0
id: 0-11
title: Running regressions in CI — Verilator tests on GitHub Actions
tier: 200
source: 自作
board: —
device: SIM
ja: c5f7325a7e31b50644d31048a190cbc7fa5ddd60
---

# 0-11 Running regressions in CI — Verilator tests on GitHub Actions

Running all the tests that passed before again each time the circuit is changed is called **regression testing**. Run by hand, it is forgotten most on the days you are in a hurry.
**CI** (continuous integration) is a system that runs the chosen tests automatically on another PC each time you push to GitHub and tells you when they fail.
On GitHub, GitHub Actions does this.

In this exercise the lint and the exhaustive test of the 4-bit adder of 1-7 are put into one script, and the GitHub Actions configuration is written.
Locally, a deliberately inserted mistake is checked to fail the test, and the test is checked to pass with the Verilator of Ubuntu 24.04, the same as in CI.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).
It looks at test results rather than waveforms, so it has no logic analyzer screen figure either.

## Overview

- A test reports pass or fail with its **exit code**. 0 is a pass, anything other than 0 a fail. CI looks only at this (it does not read the text on the screen)
- The lint of 0-7 returns exit code 1 when there is a warning, and the self-checking testbench of 3-3 returns 1 when there is a mismatch. Calling these two in order is already a CI test
- The GitHub Actions configuration is a YAML file placed in `.github/workflows/` of the repository. It says "when (at each push)", "where (on an Ubuntu PC)" and "what (the commands)"
- The CI PC is clean every time, and the tools are installed every time. **The tool versions can differ** from your own. This is why something that passes locally can fail in CI
- Make the tests runnable locally with the same commands. If the steps run only in CI, a failure cannot be reproduced locally

## Shape of the repository

```text
rtl/adder4.v              circuit
tb/tb_adder4.cpp          exhaustive test (exit code 1 on a mismatch)
tests/run-tests.sh        script that runs the lint and the tests in order
.github/workflows/verilog.yml   GitHub Actions configuration
```

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/plantuml/11-ci-regression.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "git push" as P #FFF8E1
rectangle "GitHub Actions\nborrows an Ubuntu 24.04 PC" as A #E8F0FE
rectangle "install Verilator\nwith apt" as I #E8F0FE
rectangle "tests/run-tests.sh\nlint → build → exhaustive" as T #E8F0FE
rectangle "exit code 0\ngreen check" as OK #E6F4EA
rectangle "exit code not 0\nred cross (notified by mail)" as NG #FDECEA

P --> A
A --> I
I --> T
T --> OK
T --> NG
@enduml
```

</details>

## Verilog

The circuit is the ripple adder of 1-7 rewritten to fit in one file.

```verilog
// adder4.v  circuit tested in CI. The 4-bit ripple adder of 1-7 in one file
module adder4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
    wire [4:0] c /* verilator split_var */;   // carries. split_var makes each bit be treated as a separate wire
    assign c[0] = cin;
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : g_fa
            assign sum[i]  = a[i] ^ b[i] ^ c[i];
            assign c[i+1]  = (a[i] & b[i]) | (c[i] & (a[i] ^ b[i]));
        end
    endgenerate
    assign cout = c[4];
endmodule
```

`/* verilator split_var */` was not written at first. It was added after the Verilator of CI failed; the reason is in "Failing because of a version difference" below.

## Testbench and test script

The testbench compares all combinations of a, b and cin (512) with `a + b + cin` in C++ and outputs the first mismatch and the count.

```cpp
// tb_adder4.cpp  (excerpt) exit code 1 on a mismatch
        int want = top.a + top.b + top.cin;
        int got = (top.cout << 4) | top.sum;
        if (got != want) {
            if (bad == 0)
                std::printf("NG: a=%x b=%x cin=%d -> %02x (want %02x)\n", top.a, top.b, top.cin, got, want);
            bad++;
        }
    }
    std::printf("adder4: %d of 512 cases differ\n", bad);
    return bad == 0 ? 0 : 1;
```

```sh
#!/bin/sh
# run-tests.sh  runs the lint and the tests in order. If any one fails, it stops with a non-zero exit code
set -eu
verilator --version
verilator --lint-only -Wall rtl/adder4.v
mkdir -p build
verilator -Wall --cc --exe --build -j 2 --Mdir build/obj rtl/adder4.v "$PWD/tb/tb_adder4.cpp"
./build/obj/Vadder4
echo "all tests passed"
```

- With `set -e`, if any command on the way returns non-zero, the script stops there and ends with that exit code. If the lint fails, it does not go on to the test
- `verilator --version` is printed first to leave the version in the CI log. When it fails, it can be compared with your local version
- The testbench `.cpp` is passed with an absolute location, `"$PWD/tb/..."`, also because of a version difference (below)

## GitHub Actions configuration

```yaml
# .github/workflows/verilog.yml  runs the lint and the tests at each push and pull request
name: verilog
on:
  push:
  pull_request:
jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v7
      - name: Install the tools
        run: sudo apt-get update && sudo apt-get install -y --no-install-recommends verilator
      - name: Lint and tests
        run: sh tests/run-tests.sh
```

- `on:` is "when". It runs at each push and pull request
- `runs-on:` is "where". With `ubuntu-latest` the result can change on the day GitHub updates its contents, so the version is named
- `actions/checkout` is the component that fetches the repository contents to the CI PC. Its version is v7, the same as the CI of this book's repository
- The compiler (`g++`) and `make` are the ones already on GitHub's Ubuntu PC (an assumption; if they are not there, add them to `apt-get install`)
- The result appears in the Actions tab of the GitHub repository. When it fails, the person who pushed gets a mail

## Run it

### Run it locally

```bash
# bash on WSL2
sh tests/run-tests.sh
echo $?
```

Locally (Verilator 5.042) the last 2 lines were as follows, and the exit code was 0.

```text
adder4: 0 of 512 cases differ
all tests passed
```

### Make a mistake on purpose and watch the test fail

`(c[i] & (a[i] ^ b[i]))` in the carry equation was rewritten as `(c[i] & a[i])`. The lint looks only at grammar and style, so this mistake passes through it.

```text
NG: a=0 b=1 cin=1 -> 00 (want 02)
adder4: 187 of 512 cases differ
```

The exit code was 1. In CI a red cross appears here. With `b = 1` and `cin = 1` the carry disappeared, because the propagate condition (`a ^ b`) was dropped.

### Failing because of a version difference

To run with the same version as CI, Verilator was installed with apt (`verilator` `g++` `make`) in Docker's `ubuntu:24.04` and the script was run. What got installed was 5.020.
The `adder4.v` before `split_var` was written passed with 5.042 locally but failed the lint with 5.020.

```text
Verilator 5.020 2024-01-01 rev (Debian 5.020-1)
%Warning-UNOPTFLAT: rtl/adder4.v:9:16: Signal unoptimizable: Circular combinational logic: 'adder4.c'
%Error: Exiting due to 1 warning(s)
```

- Seen as one bundle, the 5 bits of `c` use `c[0]` to make `c[1]` and `c[1]` to make `c[2]`, so the bundle looks as if it were made from itself (as if there were a loop).
  In fact each bit is decided in turn from the bottom, so there is no loop. The old version looked at it as a bundle and warned
- Adding `/* verilator split_var */` makes each bit a separate wire, and the warning disappeared with both 5.020 and 5.042
- One more thing: with 5.020, passing `tb/tb_adder4.cpp` as a relative location made the build fail with `No rule to make target 'tb/tb_adder4.cpp'`. With the absolute location `"$PWD/tb/tb_adder4.cpp"` it passed

After the fix, 5.020 also printed `adder4: 0 of 512 cases differ` and `all tests passed`, and the exit code was 0.
To keep the versions the same, one way is to use the Docker container of 0-2 (with Verilator installed from source) in CI too.

## Values to check

| Where it ran | Verilator | Circuit | Exit code | Output |
| --- | --- | --- | --- | --- |
| local | 5.042 | correct | 0 | 0 cases, `all tests passed` |
| local | 5.042 | carry equation broken | 1 | 187 of 512 cases |
| Ubuntu 24.04 in Docker | 5.020 | version without `split_var` | 1 | `UNOPTFLAT` |
| Ubuntu 24.04 in Docker | 5.020 | correct (with `split_var`) | 0 | 0 cases, `all tests passed` |
| GitHub Actions | should be 5.020 | correct | measure and write it in | measure and write it in (not pushed in this exercise) |

- To add a test, just add one line to `run-tests.sh`. The CI configuration does not change
- A green CI means "the tests you wrote passed", not a proof that the circuit is correct. Mistakes for inputs not tried are not found (a circuit that can be tested exhaustively is tested exhaustively; 3-4)

## Verification by simulation

The circuit is in `sim/11-ci-regression.v`, the testbench in `sim/11-ci-regression-tb.cpp` and the script in `sim/11-ci-regression.sh`.
They were copied into the repository shape of the text (`rtl/` `tb/` `tests/`) and run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| local 5.042 | exit code 0, 0 cases | the same | Agrees |
| broken circuit | exit code 1, 187 cases, the first at a=0 b=1 cin=1 | the same (the lint passed) | Agrees |
| apt version in Docker's `ubuntu:24.04` | 5.020 | `Version: 5.020-1` | Agrees |
| 5.020 without `split_var` | fails with `UNOPTFLAT` | the same | Agrees |
| 5.020 with the `.cpp` passed relatively | `No rule to make target` | the same | Agrees |
| fixed version on 5.020 | exit code 0, 0 cases | the same | Agrees |
| `verilog.yml` | reads as YAML | read with `yaml` (Node) | Agrees |

What has not been checked:

- Actually running it on GitHub Actions (not pushed). Whether the apt of the runner's Ubuntu 24.04 installs the same 5.020 as Docker's `ubuntu:24.04` is also to be checked by running it

## Sources

Original work. How to write GitHub Actions follows the [GitHub Actions documentation](https://docs.github.com/ja/actions),
and the component that fetches the repository is [actions/checkout](https://github.com/actions/checkout).
`UNOPTFLAT` and `split_var` follow the [Verilator manual](https://veripool.org/guide/latest/).
