---
book: fpga
chapter: 3
id: 3-15
title: A first step into formal verification — proving a property of a counter
tier: 200
source: 自作
board: —
device: SIM
ja: 7625c145ee44f780187ba8875450dbdbbeaf87f3
---

# 3-15 A first step into formal verification — proving a property of a counter

In 3-8, a watcher (`assert`) saying "never above 9" was attached to a decimal counter and checked by feeding testbench inputs.
But the fact that it did not go off for the inputs fed does not show that it stays at or below 9 for **every sequence of inputs** (3-9, 3-10).

**Formal verification** does not feed inputs. Instead it turns the circuit and the property into logical formulas and
has a SAT solver (a tool that searches for values that satisfy a formula) search for "a sequence of inputs that breaks the property".
If it finds there is none, that is not a test but a **proof**.

In this exercise, the `sat` command of Yosys proves "never above 9" for the counter of 3-8, and for the circuit with mistake 1 of 3-8 it produces a sequence that breaks it.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- The property is written as an `assert` inside the circuit's Verilog, enclosed in `` `ifdef FORMAL ``. It is active only when read with `read_verilog -formal`, and does not get mixed into simulation or synthesis
- The proof uses **temporal induction**. Two things are checked:
  1. **Base case**: the property holds in the initial state (here `q = 0`, the same as after the reset)
  2. **Induction step**: from **any** state in which the property holds, after one clock with any inputs, the property still holds
- If both hold, it holds any number of clocks later. The induction step also examines states that cannot be reached from the initial state, so it is strong
- If the induction step fails, the property is not necessarily wrong. It may only have found a breaking sequence from an unreachable state. In that case, strengthen the property (add another property) and try again
- Extending the base case over many clocks to search for a breaking sequence is called **bounded model checking** (BMC). A sequence that is found is called a **counterexample**

## Flow diagram

Fig. 1 is the flow of Yosys `sat -tempinduct`.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/plantuml/15-formal.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title Fig. 1 sat -tempinduct: check the base case and the induction step for lengths from 1 up

start
:read the circuit and asserts with read_verilog -formal;
:prepare the circuit with prep;
:length k = 1;
repeat
  if (base case: does the property break within k clocks from q = 0?) then (yes)
    :print the counterexample, FAIL;
    stop
  endif
  if (induction step: does it break right after a sequence where it held for k clocks?) then (no)
    :SUCCESS (proved);
    stop
  endif
  :print the induction-step counterexample, increase k by 1;
repeat while (k has not passed the limit (-maxsteps)?) is (yes)
:proof failed (undecided);
stop
@enduml
```

</details>

## Verilog

The whole thing is in `sim/15-formal.v`. The circuit is `dec_counter` of 3-8 unchanged, with the properties added after it.

```verilog
`ifdef FORMAL
    always @* begin
`ifndef ONLY_NOT12
        assert (q <= 4'd9);          // property A: never above 9
`endif
`ifdef WITH_NOT12
        assert (q != 4'd12);         // property B: never 12
`endif
    end
`endif
```

- Property A is the same expression as the first watcher of 3-8
- Property B is "never 12". If A holds, B holds too, but trying to prove B alone runs into trouble in the induction step ("Property B alone" below)
- `WITH_NOT12` and `ONLY_NOT12` are flags for choosing the properties. With neither, only A is checked
- Verilator lint without `FORMAL` gave no warnings other than `DECLFILENAME` for the file name. The same with `-DFORMAL`

The wrong circuit `sim/15-formal-bad.v` goes back at 10 instead of at 9, the same as mistake 1 of 3-8.

## Run it

```bash
# bash on WSL2
yosys -p 'read_verilog -formal dec_counter.v; prep -top dec_counter; chformal -lower;
          sat -tempinduct -prove-asserts -set-init-zero -verify'
```

- `chformal -lower` turns the `$check` cell that Yosys makes from an `assert` into `$assert`, which `sat` can read. Without it, Yosys stops with `No SAT model available for cell … ($check)`
- `-prove-asserts` proves every `assert` in the circuit
- `-set-init-zero` sets every register in the initial state to 0. It is the same as `q = 0` after the reset
- With `-verify`, the Yosys exit code becomes 1 when the proof fails (usable in CI)

The result of checking property A with Yosys 0.70+16 (excerpt) was as follows. The exit code was 0.

```text
** Trying induction with length 1 **
[base case 1] Solving problem with 164 variables and 437 clauses..
Base case for induction length 1 proven.
[induction step 1] Solving problem with 334 variables and 893 clauses..
Induction step proven: SUCCESS!
```

It was proved with length 1. Whatever `q` is from 0 to 9, and whatever `rst_n` and `en` are, the next `q` is within 0 to 9.
3-8 tried only one input sequence, but here it holds for **every input sequence**.

### Property B alone

Property B alone (`-DONLY_NOT12 -DWITH_NOT12`) was checked, limited to length 1 (`-maxsteps 1`), with the inputs and outputs printed (`-verify` removed, `-show-inputs -show-outputs` added).

```text
Base case for induction length 1 proven.
Induction step failed. Incrementing induction length.
  init \q                       11         b          1011
     1 \en                       1         1             1
     1 \q                       11         b          1011
     1 \rst_n                    1         1             1
     2 \q                       12         c          1100
Reached maximum number of time steps -> proof failed.
```

(The header and separator lines, the `clk` lines and the `en` and `rst_n` lines at time 2 are omitted.) The counterexample of the induction step was: from `q = 11`, one clock with `en = 1` gives 12.
11 is not 12, so property B holds, but it breaks at the next step. Yet `q = 11` is a state that can never be reached when starting from 0.
B is true, but B alone cannot be proved by induction.

So, writing both A and B (`-DWITH_NOT12`) and checking gave `SUCCESS` with length 1 (exit code 0).
A tells the induction step that "it is never at 11", so the counterexample starting from 11 disappears. Strengthening by adding properties makes the proof go through: this is the key to using induction.

### Counterexample for the wrong circuit

Checking property A on `sim/15-formal-bad.v`, the induction step kept failing for lengths 1 to 10, and a counterexample was found in the base case of length 11.

```text
[base case 11] Solving problem with 2632 variables and 7473 clauses..
SAT temporal induction proof finished - model found for base case: FAIL!
```

The run with `-verify` gave exit code 1. The counterexample printed was a sequence that goes from `q = 0` with `en = 1` for 10 clocks and reaches `q = 10` at time 11
(`rst_n` at the last time was 0, but `q` is decided by the clock before that time, so it does not matter).
The mistake that 3-8 found at 120 ns by writing and running a testbench is found here without writing a single input.

## Instrument settings

Nothing is built, so no instrument is used. The counterexample for the wrong circuit (`en`, `rst_n` and `q` at times 1 to 11 as printed by Yosys) is drawn
in Fig. 2 in the same form as a logic analyzer screen. It is a calculated figure with one time step treated as one clock = 1 µs, not a waveform measured on hardware.
`rst_n` was 1 at times 1 to 10 and 0 at 11. Cursor X1 is placed in the middle of time 11 (10–11 µs).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/logic/15-formal.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Counterexample, q reaches 10 in 10 clocks
device: generic
window: 11us
axis: us
signals:
  clk: clock 1MHz
  en: pattern 11111111111 bit 1us
  rst_n: pattern 11111111110 bit 1us
  q0: pattern 01010101010 bit 1us
  q1: pattern 00110011001 bit 1us
  q2: pattern 00001111000 bit 1us
  q3: pattern 00000000111 bit 1us
buses:
  q: q3..q0 dec
cursors: [10.5us]
```

</details>

Fig. 2 is the counterexample for the wrong `dec_counter`: from q = 0, q = 10 after 10 clocks (property A breaks).

## Values to check

| What was checked | Circuit | Yosys result | Exit code (`-verify`) |
| --- | --- | --- | --- |
| Property A (`q <= 9`) | correct | `SUCCESS` with length 1 (proved) | 0 |
| Property B (`q != 12`) alone, `-maxsteps 1` | correct | the induction step fails with the counterexample `q = 11`, `proof failed` | 1 |
| Properties A and B | correct | `SUCCESS` with length 1 | 0 |
| Property A | wrong (goes back at 10) | counterexample (`q = 10`) in the base case of length 11, `FAIL` | 1 |

- At X1 in Fig. 2, `q = 10`, with `en` and `rst_n` at 1 for 10 clocks. The same thing is happening as at the trough at 120 ns in Fig. 2 of 3-8
- A 4-bit counter has only 16 states, so each check finished in under a second. As the number of states grows, the solver time rises sharply.
  The first step into formal verification is to use it on properties of small parts (counters, state machines, the full and empty flags of a FIFO)

## Verification by simulation

`sim/15-formal.v` (no flags, `-DONLY_NOT12 -DWITH_NOT12`, `-DWITH_NOT12`) and `sim/15-formal-bad.v` were checked again with `sat` of Yosys 0.70+16.
The same files were also run through Verilator 5.042 lint (with and without `FORMAL`) and read by Icarus Verilog 12.0 (`-DFORMAL`).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| Property A | SUCCESS with length 1, exit code 0 | same | Agrees |
| Property B alone | induction-step counterexample `q = 11 → 12`, proof failed, exit code 1 | same | Agrees |
| Properties A and B | SUCCESS with length 1, exit code 0 | same | Agrees |
| Wrong circuit | counterexample in the base case of length 11, q goes 0–10, exit code 1 | same | Agrees |
| Fig. 2 | values at times 1–11 of the counterexample | agree with the Yosys table (`check` reads q = 10) | Agrees |
| lint and reading | only `DECLFILENAME`; no errors in Icarus | same | Agrees |

With this version of Yosys, checking property B alone without `-maxsteps` printed `SUCCESS` at length 4 after extending the induction length.
A sequence that waits at `q = 10` with `en = 0` and then goes on to 11 and 12 can be built for any length (it was confirmed with `sat -seq 5` that the sequence 10, 10, 10, 11, 12 can be built),
so the reason for this result has not been fully worked out here. The text uses only induction of length 1.

## Sources

Original work. `-tempinduct`, `-prove-asserts` and `-set-init-zero` of `sat` follow the `sat` entry of the Yosys manual, and `-lower` of `chformal` follows the text of `yosys -p "help chformal"`.
With SymbiYosys (`sby`), this procedure can be collected into a configuration file (not used in this exercise).

See also: [Yosys manual (sat)](https://yosyshq.readthedocs.io/projects/yosys/en/latest/cmd/index_passes_sat.html), [Formal verification (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E5%BD%A2%E5%BC%8F%E7%9A%84%E6%A4%9C%E8%A8%BC), [Model checking (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%83%A2%E3%83%87%E3%83%AB%E6%A4%9C%E6%9F%BB)
