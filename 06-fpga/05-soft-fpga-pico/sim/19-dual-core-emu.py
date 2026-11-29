#!/usr/bin/env python3
"""5-19 の dual519 を、字を UART0 に出すように組み直した確かめ用の .uf2 (dual519_uart.uf2。本文の
CMakeLists.txt の USB の 2 行を外した物) で picoemu (5-2 の版) に載せ、SW1 OFF (1 コア) と SW1 ON (2 コア、-cores 2) で、
出る行 (count=1000, 2000, …) と、AUX の 1 回の反転の間の CLK の立ち上がりの数 (1000) を突き合わせる。
2 コアの picoemu は命令の数で止まらないので、壁時計で打ち切る。
使い方: python3 19-dual-core-emu.py <picoemu> <dual519_uart.uf2>   (wb-picoemu の中で)"""
import os
import re
import subprocess
import sys
import tempfile

DIP = {"OFF": "0ms: gpio10 1\n", "ON": "0ms: gpio10 0\n"}     # SW1 = GP10、ON で L
fails = []


def run(emu, uf2, mode):
    with tempfile.TemporaryDirectory() as d:
        sp, vcd, log = (os.path.join(d, n) for n in ("s.txt", "t.vcd", "o.txt"))
        open(sp, "w").write(DIP[mode] + "0ms: gpio11 1\n0ms: gpio12 1\n0ms: gpio13 1\n")
        cmd = [emu, uf2, "-arch", "m33", "-clock", "150", "-gpio-trace", vcd, "-script", sp]
        cmd += ["-max-steps", "150000000"] if mode == "OFF" else ["-cores", "2", "-max-steps", "20000000"]
        with open(log, "w") as f:
            try:
                subprocess.run(cmd, stdout=f, stderr=subprocess.STDOUT, timeout=None if mode == "OFF" else 20)
            except subprocess.TimeoutExpired:
                pass
        counts = [int(m) for m in re.findall(r"count=(\d+)", open(log, errors="replace").read())]
        rises, per, t = 0, [], 0
        with open(vcd, errors="replace") as f:
            for line in f:
                line = line.strip()
                if line == "11":
                    rises += 1
                elif line in ("12", "02") and rises:
                    per.append(rises)
                    rises = 0
    return counts, per


def main():
    emu, uf2 = sys.argv[1], sys.argv[2]
    for mode in ("OFF", "ON"):
        counts, per = run(emu, uf2, mode)
        full = counts[:-1]                      # 最後の行は途中で切れているかもしれない
        ok_lines = len(full) > 3 and all(c == 1000 * (i + 1) for i, c in enumerate(full))
        ok_aux = len(per) > 3 and all(p == 1000 for p in per[1:-1])
        print("SW1 %-3s: 行 %d 本 (%s … %s)、1000 ごとに抜けなし: %s。AUX の反転 %d 回、間の CLK の立ち上がり %s"
              % (mode, len(full), full[:2], full[-1:], ok_lines, len(per), sorted(set(per[1:-1]))))
        if not (ok_lines and ok_aux):
            fails.append(mode)
    print("NG: " + " ".join(fails) if fails else "ok")
    sys.exit(1 if fails else 0)


main()
