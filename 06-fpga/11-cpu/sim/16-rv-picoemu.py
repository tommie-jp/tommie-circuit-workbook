#!/usr/bin/env python3
"""11-16 の rv116.uf2 を RP2350 のエミュレータ picoemu (Cortex-M33) に載せ、ピンの変わり方をクロックの数で数える。
  CLK (GP16) の立ち上がりを数え、TXD (GP18) を 16 クロック 1 ビットで字に戻し、出力ピン (GP17) の反転の間隔を出す。
picoemu は 5-2 と同じ版 (danish9661/pico-emulator b83786f + 05-soft-fpga-pico/sim/picoemu-m33.patch)。
実時間は対象外 (picoemu は命令ごとの周期のモデル)。Cortex-M33 の命令の数は参考として出す。

使い方: python3 -I 16-rv-picoemu.py --picoemu <picoemu> --uf2 <rv116.uf2> [--steps 命令の数]
"""
import argparse
import os
import subprocess
import sys
import tempfile

DIV = 16                  # verilate.sh の -GCLK_HZ=16 -GBAUD=1
WANT_TEXT = "Hello, RISC-V!\n"
WANT_CLOCKS = 15019       # 反転から反転までのクロック (シミュレーションの値)


def parse_vcd(path):
    ids, t, out = {}, 0, []
    for line in open(path):
        line = line.strip()
        if line.startswith("$var"):
            p = line.split()
            ids[p[3]] = int(p[4].removeprefix("gpio"))
        elif line.startswith("#"):
            t = int(line[1:])
        elif line and line[0] in "01" and line[1:] in ids:
            out.append((t, ids[line[1:]], int(line[0])))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--picoemu", required=True)
    ap.add_argument("--uf2", required=True)
    ap.add_argument("--steps", type=int, default=200_000_000)
    a = ap.parse_args()
    with tempfile.TemporaryDirectory() as d:
        vcd = os.path.join(d, "t.vcd")
        subprocess.run([a.picoemu, a.uf2, "-arch", "m33", "-clock", "150", "-gpio-trace", vcd,
                        "-max-steps", str(a.steps)], capture_output=True, text=True)
        ev = parse_vcd(vcd)
    rises = 0                 # CLK の立ち上がりの数
    txd = []                  # 立ち上がりごとの TXD (GP18)
    cur = {16: 0, 17: 0, 18: 1}
    toggles = []              # (何番めの立ち上がり, picoemu の時刻 µs)
    t_first = t_last = None
    for t, p, v in ev:
        if p == 16 and v == 1:
            rises += 1
            txd.append(cur[18])
            t_first = t if t_first is None else t_first
            t_last = t
        if p == 17 and v != cur[17]:
            toggles.append((rises, t))
        if p in cur:
            cur[p] = v
    # TXD を字に戻す。立ち下がりから 1.5 ビット後に最初のビット、あとは 1 ビットごと
    text, i = "", 1
    while i < len(txd):
        if txd[i - 1] == 1 and txd[i] == 0 and i + DIV * 9 + DIV // 2 < len(txd):
            b = sum(txd[i + DIV + DIV // 2 + DIV * k] << k for k in range(8))
            text += chr(b)
            i += DIV * 9 + DIV // 2
        else:
            i += 1
    fails = 0
    ok = text == WANT_TEXT
    fails += not ok
    print("%s TXD (GP18) から読んだ字: %r" % ("PASS" if ok else "FAIL", text))
    gaps = [toggles[k][0] - toggles[k - 1][0] for k in range(1, len(toggles))]
    ok = len(gaps) >= 2 and all(g == WANT_CLOCKS for g in gaps)
    fails += not ok
    print("%s 出力ピン (GP17) の反転の間隔: %s クロック (期待 %d)。反転は %d 回" %
          ("PASS" if ok else "FAIL", sorted(set(gaps)), WANT_CLOCKS, len(toggles)))
    print("参考: CLK の立ち上がり %d 回で Cortex-M33 の %d 命令 = 1 クロックあたり約 %d 命令" %
          (rises, a.steps, a.steps // max(rises, 1)))
    if rises > 1:
        print("参考 (対象外): picoemu のモデルの時刻で 1 クロック %.2f µs" % ((t_last - t_first) / (rises - 1)))
    print("ALL PASS" if fails == 0 else "FAIL: %d 件" % fails)
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()
