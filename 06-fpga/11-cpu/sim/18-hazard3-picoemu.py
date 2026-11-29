#!/usr/bin/env python3
"""11-18 の hazard118.uf2 (RISC-V でビルドした物) を RP2350 のエミュレータ picoemu の Hazard3 (-arch rv32) に載せ、
-debug の命令の記録から、blink の機械語が RAM で実行されることと、反転 1 回 (sw) が何命令ごとかを数える。
見るのは命令の並びだけ。picoemu の RISC-V の側は GPIO の記録にこの書き込みが出ないので、ピンは見ていない。
実時間も対象外。picoemu は 5-2 と同じ版 (Docker の wb-picoemu)。

使い方: python3 -I 18-hazard3-picoemu.py --picoemu <picoemu> --uf2 <hazard118.uf2>
"""
import argparse
import re
import subprocess
import sys

CODE = [0x00060793, 0x00079663, 0x00b52023, 0xff5ff06f, 0xfff78793, 0xff1ff06f]   # 11-16 の blink
WANT = 3004               # 反転 1 回の命令の数 (11-16 のシミュレーションの値)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--picoemu", required=True)
    ap.add_argument("--uf2", required=True)
    ap.add_argument("--steps", type=int, default=60000)
    a = ap.parse_args()
    r = subprocess.run([a.picoemu, a.uf2, "-arch", "rv32", "-clock", "150", "-max-steps", str(a.steps), "-debug"],
                       capture_output=True, text=True)
    trace = [(int(m.group(1), 16), int(m.group(2), 16))
             for m in re.finditer(r"\[RV-CORE0\] PC=0x([0-9A-Fa-f]+) instr=0x([0-9A-Fa-f]+)", r.stdout + r.stderr)]
    fails = 0
    first = next((k for k, (pc, i) in enumerate(trace) if i == CODE[0] and pc >> 28 == 2), None)
    ok = first is not None
    fails += not ok
    if not ok:
        print("FAIL blink の 1 語めが RAM (0x2000_0000 番台) で実行されなかった (記録 %d 行)" % len(trace))
        sys.exit(1)
    base = trace[first][0]
    print("PASS %d 命令めから、RAM の 0x%08X 番地の blink を実行している" % (first + 1, base))
    body = trace[first:]
    ok = all(0 <= pc - base < 24 and CODE[(pc - base) // 4] == i for pc, i in body)
    fails += not ok
    print("%s その後の %d 命令は全部 blink の 6 語の中で、機械語は 11-16 の物と同じ" % ("PASS" if ok else "FAIL", len(body)))
    sw = [k for k, (pc, i) in enumerate(body) if i == CODE[2]]
    gaps = sorted({sw[k] - sw[k - 1] for k in range(1, len(sw))})
    ok = len(sw) >= 4 and gaps == [WANT]
    fails += not ok
    print("%s sw (反転) は %d 回。間隔は %s 命令 (期待 %d)" % ("PASS" if ok else "FAIL", len(sw), gaps, WANT))
    print("ALL PASS" if fails == 0 else "FAIL: %d 件" % fails)
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()
