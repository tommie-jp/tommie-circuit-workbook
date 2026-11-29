#!/usr/bin/env python3
"""5-22: C の表の方式の出力 (c.txt) と、Icarus Verilog の #1 のゲート (22-gate-netlist-tb.v) の出力 (v.txt) を突き合わせる。
比べるのは、各入力の後に線が最後に変わった時刻と S・COUT、111 -> 011 で変わった線と時刻の組。
使い方: python3 22-gate-netlist-cmp.py <C 版の出力> <vvp の出力>   (C 版の出力は本文の gates.c を PC で 1 周だけ回した物)"""
import re
import sys

c = open(sys.argv[1]).read().split("A B CIN")[1]
v = open(sys.argv[2]).read()
rows = re.findall(r"^(\d) (\d) (\d)\s+\| (\d) (\d)\s+\| (\d+)$", c, re.M)
c_rows = {a + b + d: (s, co, int(t)) for a, b, d, s, co, t in rows}
c_log = sorted(re.findall(r"t=(\d+) (\w+)=(\d)", c.split("111 -> 011:")[1]))
blocks = re.split(r"^in ", v, flags=re.M)[1:]
fails = 0
for blk in blocks[:8]:
    vin = blk[:3]
    ev = re.findall(r"t=(\d+) (\w+)=(\d)", blk)
    last = max([int(t) for t, _, _ in ev], default=0)
    s, co = re.search(r"S=(\d) COUT=(\d)", blk).groups()
    ok = c_rows[vin] == (s, co, last)
    fails += not ok
    print("%s  C %s  Verilog %s  %s" % (vin, c_rows[vin], (s, co, last), "ok" if ok else "NG"))
v_log = sorted(re.findall(r"t=(\d+) (\w+)=(\d)", blocks[8]) + [("0", "A", "0")])
ok = v_log == c_log
fails += not ok
print("111 -> 011  C %s\n            Verilog %s  %s" % (c_log, v_log, "ok" if ok else "NG"))
sys.exit(1 if fails else 0)
