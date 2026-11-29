#!/usr/bin/env python3
"""5-21 の 7 つの .uf2 (opt521・_o0・_os・_o3・_v0・_v3・_ram) を picoemu (5-2 の版) に載せ、
CLK (GP16) の立ち上がりの間の平均を picoemu の時間 (µs) で出す。picoemu は命令ごとの周期のモデルで、
実機の時間ではない (フラッシュの読み出しの待ちも無い)。比だけを見る。
使い方: python3 21-optimize-speed-emu.py <picoemu> <.uf2 のフォルダ>   (wb-picoemu の中で)"""
import os
import subprocess
import sys
import tempfile

NAMES = ["opt521", "opt521_o0", "opt521_os", "opt521_o3", "opt521_v0", "opt521_v3", "opt521_ram"]


def period(emu, uf2):
    with tempfile.TemporaryDirectory() as d:
        vcd = os.path.join(d, "t.vcd")
        subprocess.run([emu, uf2, "-arch", "m33", "-clock", "150", "-gpio-trace", vcd,
                        "-max-steps", "100000000"], capture_output=True, check=False)
        t, rises = 0, []
        for line in open(vcd):
            line = line.strip()
            if line.startswith("#"):
                t = int(line[1:])
            elif line == "11":
                rises.append(t)
    rises = rises[1:]                        # 最初の 1 つはリセットの後の端
    return (rises[-1] - rises[0]) / (len(rises) - 1), len(rises)


def main():
    emu, folder = sys.argv[1], sys.argv[2]
    base = None
    for n in NAMES:
        p, k = period(emu, os.path.join(folder, n + ".uf2"))
        base = base or p
        print("%-11s %8.1f us/clock (%d clocks)  base / this = %.3f" % (n, p, k, base / p))


main()
