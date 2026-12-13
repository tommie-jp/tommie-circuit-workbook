---
book: fpga
chapter: 12
id: 12-8
title: Playing Reversi from a PC — play against play.py and compare the circuit with C over 200 games
tier: 300
source: 自作。プロトコルは tommie-jp/reversi-uart-protocol v0.2 (CC BY 4.0)
board: BB
device: PICO
ja: be4b6a8053f9e97ee312f4f13cb52d874c6501ad
---

# 12-8 Playing Reversi from a PC — play against play.py and compare the circuit with C over 200 games

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was built as far as the `.uf2`, loaded on an RP2350 emulator (picoemu),
> and made to play 200 games over UART0. On a PC, the same program ran with a stand-in stdio and played 200 games against the PC-side program.
> Writing it to a real Pico 2, playing against a PC over USB and the Debug Probe, and measuring with the AD3 have not been done.
> picoemu does not bring USB out, so the USB path has not been checked on picoemu either.
> The time column of "Values to check" is to be filled in by measuring.

In 12-2, the Reversi accelerator of 12-1 was put on the Soft-FPGA of the Pico 2, and a `.uf2` was made that answers the lines of the Reversi UART protocol.
This exercise writes its opponent, the PC side. The Python program play.py plays a game against the Pico 2 and checks each move of the Pico 2 against the rules.
The same play.py runs 200 games against a random opponent and confirms that the `.uf2` of the circuit build and of the C build (and the `reversi.c` they come from) choose the same moves.

This exercise has no schematic, wiring diagram, Analog Discovery 3 figure or logic analyzer figure. The circuit, wiring and instruments are the same as in 12-2, and the circuit of the previous exercise is not repeated.
The rules for the lines exchanged are in "Lines spoken" of 12-2, and the Pico 2 program and its build are in "Pico 2 program" of 12-2.

## The PC side — play.py

The PC side is written in Python. A person plays (the default), or it runs many games against an opponent that plays at random. **It checks each move of the Pico 2 against the rules by itself**, and stops if a move is not legal.
It opens the serial port with pyserial (`pip install pyserial`).

```python
#!/usr/bin/env python3
"""12-2 PC side: play against the Pico 2 over the Reversi UART protocol.

    python3 play.py /dev/ttyACM0            # a person plays (PC is white, Pico 2 is black)
    python3 play.py /dev/ttyACM0 --cpu white --random 5   # 5 games against a random opponent

The board rules are counted again in this file, and each move of the Pico 2 is checked for legality.
"""
import argparse
import random
import sys

DIRS = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]
EMPTY, BLACK, WHITE = 0, 1, 2


def new_board():
    b = [[EMPTY] * 8 for _ in range(8)]
    b[3][3], b[3][4], b[4][3], b[4][4] = WHITE, BLACK, BLACK, WHITE   # d4 e4 d5 e5
    return b


def flips(b, r0, c0, me):
    """List of (row, column) of the discs flipped when me is placed at (r0, c0). Empty if the move is not possible"""
    if b[r0][c0] != EMPTY:
        return []
    you = BLACK + WHITE - me
    out = []
    for dr, dc in DIRS:
        r, c, line = r0 + dr, c0 + dc, []
        while 0 <= r < 8 and 0 <= c < 8 and b[r][c] == you:
            line.append((r, c))
            r, c = r + dr, c + dc
        if line and 0 <= r < 8 and 0 <= c < 8 and b[r][c] == me:
            out += line
    return out


def moves(b, me):
    return [(r, c) for r in range(8) for c in range(8) if flips(b, r, c, me)]


def play(b, r, c, me):
    for fr, fc in flips(b, r, c, me):
        b[fr][fc] = me
    b[r][c] = me


def coord(r, c):
    return "abcdefgh"[c] + str(r + 1)


def show(b):
    mark = {EMPTY: ".", BLACK: "X", WHITE: "O"}
    lines = ["  a b c d e f g h"]
    for r in range(8):
        lines.append(f"{r + 1} " + " ".join(mark[b[r][c]] for c in range(8)))
    return "\n".join(lines)


class Link:
    """Send one line at a time, receive one line at a time. A line ends with CR LF"""

    def __init__(self, write, readline):
        self._write, self._readline = write, readline

    def send(self, s):
        self._write((s + "\r\n").encode("ascii"))

    def recv(self):
        raw = self._readline()
        if not raw:
            raise EOFError("the other side went silent")
        return raw.decode("ascii").rstrip("\r\n")


def wait_move(link, log):
    """Wait for MO or PA from the Pico 2. Other lines (RE, answers starting with +) are logged and skipped"""
    while True:
        line = link.recv()
        log.append("< " + line)
        if line.startswith("MO") or line == "PA":
            return line
        if line.startswith("-"):
            raise RuntimeError(f"the Pico 2 returned an error: {line}")


def game(link, cpu, choose, log):
    """Play one game. cpu is the color of the Pico 2 (BLACK or WHITE). choose(b, legal) picks the PC's move.
    Returns (number of black discs, number of white discs)"""
    b = new_board()
    pc = BLACK + WHITE - cpu
    link.send("SB" if cpu == BLACK else "SW")
    log.append("> " + ("SB" if cpu == BLACK else "SW"))
    turn = BLACK
    while True:
        if turn == cpu:
            line = wait_move(link, log)
            legal = moves(b, cpu)
            if line == "PA":
                if legal:
                    raise RuntimeError(f"the Pico 2 passed although it could move: {[coord(*m) for m in legal]}")
            else:
                r, c = int(line[3]) - 1, "abcdefgh".index(line[2])
                if (r, c) not in legal:
                    raise RuntimeError(f"the Pico 2 move {line} is not legal")
                play(b, r, c, cpu)
        else:
            if not moves(b, BLACK) and not moves(b, WHITE):
                nb = sum(row.count(BLACK) for row in b)
                nw = sum(row.count(WHITE) for row in b)
                end = "EB" if nb > nw else "EW" if nw > nb else "ED"
                link.send(end)
                log.append("> " + end)
                return nb, nw
            legal = moves(b, pc)
            if legal:
                r, c = choose(b, legal)
                play(b, r, c, pc)
                msg = "MO" + coord(r, c)
            else:
                msg = "PA"
            link.send(msg)
            log.append("> " + msg)
        turn = BLACK + WHITE - turn


def human(b, legal):
    print(show(b))
    while True:
        s = input(f"your move ({' '.join(coord(*m) for m in legal)}): ").strip().lower()
        if len(s) == 2 and s[0] in "abcdefgh" and s[1] in "12345678":
            m = (int(s[1]) - 1, "abcdefgh".index(s[0]))
            if m in legal:
                return m
        print("that move is not possible")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("port")
    ap.add_argument("--cpu", choices=["black", "white"], default="black")
    ap.add_argument("--random", type=int, metavar="N", help="N games against a random opponent")
    ap.add_argument("--baud", type=int, default=115200)
    a = ap.parse_args()
    import serial                       # pyserial
    ser = serial.Serial(a.port, a.baud, timeout=5)
    link = Link(ser.write, ser.readline)
    link.send("PI")
    print("<", link.recv())             # RE may come first
    cpu = BLACK if a.cpu == "black" else WHITE
    rng = random.Random(1)
    games = a.random or 1
    for _ in range(games):
        log = []
        choose = (lambda b, legal: rng.choice(legal)) if a.random else human
        nb, nw = game(link, cpu, choose, log)
        print(f"black {nb} white {nw}")
    link.send("XB")
    print("<", link.recv())


if __name__ == "__main__":
    sys.exit(main())
```

- The board rules rewrite the idea of the reference implementation of 12-1 (follow 8 directions one square at a time) in Python. The answers of the Pico 2 are checked in another language, written another way
- The PC decides the end of the game. When neither side can move, it sends `EB` `EW` `ED` by the disc count. The Pico 2 does not decide the end of the game (§11 of the protocol)
- After the PC moves, the Pico 2 always returns `MO` or `PA`. Even in a position where neither side can move, the PC sends `EB` and the like after it receives `PA` from the Pico 2
- `game()` takes where to send and where to receive from as a `Link`, so a PC process or TCP can be connected in place of the serial port for testing ("Verification with the program" below)

## Run it

### Without a Debug Probe (the default)

1. Connect USB while holding BOOTSEL of the Pico 2, and copy `reversi122.uf2` to the drive that appears (0-2)
2. After writing, the Pico 2 restarts and a USB serial port appears: `/dev/ttyACM0` or similar on Linux, `COM3` or similar on Windows
3. In a terminal program (set to send CR LF line endings), type `PI` and see `+PI` come back. It is USB, so any speed (bps) setting works
4. Play with `python3 play.py /dev/ttyACM0`. For 5 games against a random opponent, `python3 play.py /dev/ttyACM0 --random 5`

When the Pico 2 is rewritten or stopped with BOOTSEL, the USB serial port disappears once and comes back. If play.py was left open, open it again.

### With a Debug Probe

Keep the same `.uf2`, insert the 3 wires (green, yellow, black) of Fig. 3 (wiring diagram) of 12-2, and open the UART port of the Probe.

1. Connect the Debug Probe to the PC. The Probe brings out 2 ports: one for writing and one for UART. On Linux, together with the USB of the Pico 2, `/dev/ttyACM0` and `/dev/ttyACM1` appear. The numbers change with the order of connection, so choose by name in the next step
2. Look for a name containing `Debug_Probe` with `ls /dev/serial/by-id/`, and play with `python3 play.py /dev/serial/by-id/<that name>` (115200 bps is the default of play.py)
3. If you write from the Probe, BOOTSEL is not needed (0-9)

The answers come out on both USB and UART0. If you open the USB port of the Pico 2 in another terminal while playing through the Probe, you see the same answers.
If the Pico 2 starts first, the `RE` line comes out before the PC opens the port and is thrown away. play.py skips `RE`, so either order works.

## Values to check

| Item | Value | Where it came from |
| --- | --- | --- |
| 200 games against a random opponent (Pico 2 black 100, white 100) | played to the end, all 5 582 moves of the Pico 2 legal. Pico 2 won 165, drew 2, lost 33 | PC test (same for the circuit build and the C build) and picoemu |
| clocks the circuit used to search over 200 games | 41 387 (thought 5 774 times, 7.2 per time on average) | `clocks` of `XB` |

- The 5 774 times it thought include the 5 582 moves of the Pico 2 and the 192 times it returned `PA` because it had no place to move
- It wins about 80 % against a random opponent because it chooses moves that take corners and flip many discs. It cannot beat a strong opponent (it does not look ahead)

## Verification with the program

The program of 12-2 played against play.py in 2 places: on a PC and on picoemu. The check with the SDK mock (layer A) is in 12-2.

### 200 games on a PC — the circuit build and the C build

`sim/02-reversi-uart-run.sh` builds the `reversi.c` of 12-2 in 2 ways with a stand-in for the PC (`sim/02-reversi-uart-pcstub/`: `getchar_timeout_us` reads standard input, `stdio_put_string` writes standard output, and UART1 and GPIO do nothing),
and `sim/02-reversi-uart-test.py` makes them play against play.py. The circuit build turns the Verilog of 12-1 into C++ with Verilator 5.042 and connects it to the `accel.cpp` of 12-2.

```text
ok  ./reversi_fpga: fixed answers ['RE', '+PI', '+VE02wb-reversi-12-2', 'MOd3', 'MOf3', '-02 lowercase', '-03 need CR LF', '-04 bad coord', '-05 illegal move', '-06 not my game', '-01 unknown']
ok  ./reversi_c: fixed answers (the same 11 lines)
ok  ./reversi_fpga: played 200 games to the end. Pico 2 moves 5582, passes 192, all legal
    Pico 2 won 165, drew 2, lost 33  +XB moves=5774 clocks=41387 us=11087
ok  ./reversi_c: played 200 games to the end. Pico 2 moves 5582, passes 192, all legal
    Pico 2 won 165, drew 2, lost 33  +XB moves=5774 clocks=41387 us=4490
ok  the logs of the 2 builds are the same (11848 lines)
PASS
```

`us=` is PC time and changes a little on every run (4 runs: circuit build 13 438, 13 629, 11 599, 11 087; C build 4 066, 4 886, 4 189, 4 490).
The logs of the 2 builds (every line the PC and the Pico 2 sent) do not differ by a single character, so the circuit build and the C build chose the same move in every position of the 200 games.

### picoemu — running the whole `.uf2`

The `.uf2` built with USB was loaded as a Cortex-M33 on the RP2350 emulator picoemu (the `wb-picoemu` image, the same version as 5-2),
with UART0 connected to TCP by `-net-uart0` and UART1 (the copy) by `-net-uart1`.
`sim/02-reversi-uart-emu.py` runs `game()` of play.py over the UART0 TCP, plays the same random opponent against the PC build (`reversi_c`) too, and compares the logs.
It also checks that the copy arriving on UART1 is the same as the characters sent to UART0.

**picoemu does not bring USB CDC out** (it runs as far as starting USB enumeration). So the PC talks to it over UART0, the Debug Probe path.
The main loop does not tell USB from UART0, so if it passes over UART0, lines are handled the same way. The USB path itself (how TinyUSB behaves, output being thrown away before the port is opened) is to be checked on hardware.
The GP2 marker and the state of GP16–GP18 were not looked at on picoemu. picoemu closes the VCD of `-gpio-trace` only when it runs to the end, and stopping in the middle of a game cuts the file half written (seen in layer A of 12-2).

```bash
# bash on WSL2
docker run --rm -v "$PWD":/w -w /w wb-picoemu python3 -I 02-reversi-uart-emu.py build/reversi122.uf2 ./reversi_c 200
```

| `.uf2` | Result |
| --- | --- |
| `reversi122.uf2` (circuit build) | 200 games, all 5 582 moves of the Pico 2 legal. Same as the PC log. The UART1 copy is the same as the 35 602 characters sent. `+XB moves=5774 clocks=41387 us=351346938` |
| `reversi122_c.uf2` (C build) | 200 games, likewise the same as the PC log. The copy is the same too. `+XB moves=5774 clocks=41387 us=91437902` |

The `us` of picoemu is the time picoemu advances by counting instructions, not hardware time (5-2). Inside picoemu the circuit build counted about 3.8 times the time of the C build.
That is close to the PC ratio (about 2.8–3.4 times), but the ratio on hardware is to be checked by measuring.

What has not been checked: playing against a real Pico 2, and that play.py can talk over each of USB and the Debug Probe. The rest is summarized at the end of "Verification with the program" of 12-2.

## Sources

Original work.

- Rules for the lines: the README of [tommie-jp/reversi-uart-protocol](https://github.com/tommie-jp/reversi-uart-protocol) (draft v0.2, CC BY 4.0). §5 characters and line endings, §7 line format and answer codes, §8 coordinates, §11 CPU states (the PC decides the end of the game)
