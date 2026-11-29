#!/usr/bin/env python3
"""5-18 の step518.uf2 を picoemu (5-2 の版) に載せ、GP22 に 1 ms ごとに端を入れて (40 ms から)、
立ち上がりの数と LED (GP18〜GP21 = count[3:0]、GP2〜GP5 は逆順) と CLK の写し (GP16) を突き合わせる。
使い方: python3 18-ext-clock-step-emu.py <picoemu> <step518.uf2>   (wb-picoemu の中で)"""
import os
import subprocess
import sys
import tempfile

N_RISE = 20                                   # 入れる立ち上がりの数 (16 で一周する所も通る)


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


def rev4(v):
    return ((v >> 3) & 1) | ((v >> 1) & 2) | ((v << 1) & 4) | ((v << 3) & 8)


def main():
    emu, uf2 = sys.argv[1], sys.argv[2]
    with tempfile.TemporaryDirectory() as d:
        sp, vcd = os.path.join(d, "s.txt"), os.path.join(d, "t.vcd")
        with open(sp, "w") as f:
            f.write("30ms: gpio22 0\n")     # picoemu は台本の最初の行の端を拾わないので、変わらない行を先に置く
            for k in range(N_RISE):
                f.write("%dms: gpio22 1\n%dms: gpio22 0\n" % (2 * k + 40, 2 * k + 41))
            f.write("%dms: gpio23 0\n" % (2 * N_RISE + 50))   # 走りを最後の端より先まで延ばす (picoemu は最後の行の時刻で止まる)
        subprocess.run([emu, uf2, "-arch", "m33", "-clock", "150", "-gpio-trace", vcd,
                        "-max-steps", "400000000", "-script", sp], capture_output=True, check=False)
        ev = [e for e in parse_vcd(vcd) if e[0] > 0]
    st, fails, rises, falls = {}, 0, 0, 0
    for (t, p, v) in ev:
        st[p] = v
        if p == 16:
            if v == 1:
                rises += 1
            else:
                falls += 1
        if p == 17 and v == 0 and st.get(16) == 1:     # 立ち上がりの BUSY が終わった所
            mon = sum(st.get(18 + i, 0) << i for i in range(4))
            led = sum(st.get(2 + i, 0) << (3 - i) for i in range(4))
            if mon != rises % 16 or led != mon:
                fails += 1
                print("NG  t=%d us rise #%d MON=%d LED=%d" % (t, rises, mon, led))
    print("CLK の写しの立ち上がり %d・立ち下がり %d (入れた端 %d・%d)" % (rises, falls, N_RISE, N_RISE))
    print("立ち上がりごとの LED = 立ち上がりの数 mod 16: 不一致 %d" % fails)
    sys.exit(0 if (fails == 0 and rises == N_RISE and falls == N_RISE) else 1)


main()
