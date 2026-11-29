#!/usr/bin/env python3
"""5-20 の tx8n1.pio を rp2040-pio-emulator (pioemu 0.88.0) で回し、線の並びを 8N1 として読み下す。
命令は pioasm (Pico SDK 2.2.0 のビルドが tx8n1.pio から出した tx8n1.pio.h) の 6 語を写した。
分周の値は Pico SDK 2.2.0 の pio_calculate_clkdiv8_from_float (最寄りの 1/256 に丸める) を真似て出す。
使い方: python3 20-pio-uart-tx-pio.py   (pip install rp2040-pio-emulator==0.88.0)"""
import struct
import sys
from collections import deque
from pioemu import emulate, State

OPCODES = [0x80a0, 0xe027, 0xe700, 0x6601, 0x0043, 0xe701]   # pull / set x,7 / set pins,0 [7] / out pins,1 [6] / jmp x-- 3 / set pins,1 [7]
SYS_HZ, BAUD = 150_000_000, 115_200
TEXT = b"Hi\r\n"
fails = []


def f32(x):
    return struct.unpack("f", struct.pack("f", x))[0]


def clkdiv():
    div = f32(f32(SYS_HZ) / f32(8.0 * BAUD))
    div = f32(div + 0.5 / 256)
    i = int(div)
    return i, int(f32((div - i) * 256))


state = State(transmit_fifo=deque(TEXT), pin_values=1, pin_directions=1)
line = []
for before, after in emulate(OPCODES, stop_when=lambda op, s: s.clock >= 400, initial_state=state,
                             out_base=0, out_count=1, set_base=0, set_count=1,
                             shift_osr_right=True, wrap_target=0, wrap_top=5):
    line.extend([after.pin_values & 1] * (after.clock - before.clock))   # 遅れ [n] の間も同じ値

# 読み下し: 立ち下がりを見つけ、スタートの真ん中 (4 サイクル後) から 8 サイクルごとに読む
got, widths, i = [], [], 0
while i < len(line) - 90:
    if line[i] == 0 and (i == 0 or line[i - 1] == 1):
        start_len = next(k for k in range(i, len(line)) if line[k] != 0 or k - i >= 8) - i
        bits = [line[i + 4 + 8 * (b + 1)] for b in range(8)]
        stop = line[i + 4 + 8 * 9]
        got.append(sum(v << b for b, v in enumerate(bits)))
        widths.append((start_len, stop))
        i += 80
    else:
        i += 1
print("字:", [hex(c) for c in got], "期待", [hex(c) for c in TEXT])
if got != list(TEXT):
    fails.append("字の並び")
# 1 ビット = 8 サイクル: 'H' (0x48) のデータの線の長さを数える
h0 = line.index(0)
runs, k = [], h0
while k < h0 + 80:
    v, n = line[k], 0
    while k < len(line) and line[k] == v and n < 200:
        k, n = k + 1, n + 1
    runs.append((v, n))
print("'H' の線 (値, サイクル):", runs[:8])
if any(n % 8 for _, n in runs[:5]) or runs[5][1] < 8:   # 最後はストップ (次の字が待っていれば 8 + 2 サイクル)
    fails.append("ビットの長さ")
i, f = clkdiv()
d = i + f / 256
print("分周 %d + %d/256 = %.5f → %.1f bps (%.4f %%)、1 ビット %.4f us" % (i, f, d, SYS_HZ / (8 * d), (SYS_HZ / (8 * d) / BAUD - 1) * 100, 8 * d / SYS_HZ * 1e6))
print("NG: " + ", ".join(fails) if fails else "ok")
sys.exit(1 if fails else 0)
