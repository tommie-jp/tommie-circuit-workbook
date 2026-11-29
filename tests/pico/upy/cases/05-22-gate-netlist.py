PROGRAM = '06-fpga/05-soft-fpga-pico/22-gate-netlist-1.py'
BUDGET_US = 6_000_000      # 0 s と 5 s の 2 回

WANT = """A B CIN | S COUT | t
0 0 0   | 0 0    | 0
0 0 1   | 1 0    | 1
0 1 0   | 1 0    | 2
0 1 1   | 0 1    | 2
1 0 0   | 1 0    | 2
1 0 1   | 0 1    | 2
1 1 0   | 0 1    | 2
1 1 1   | 1 1    | 1
111 -> 011:
  t=0 A=0
  t=1 X1=1
  t=1 G1=0
  t=2 S=0
  t=2 G2=1
  t=2 COUT=0
  t=3 COUT=1
"""


def check(S, out, ok):
    ok(out == WANT * 2, '表と 111 -> 011 の並びを 2 回 (C 版と同じ字): %r' % out[:80])
    flips = [e for e in S.events if e[1] == 25]
    ok(len(flips) == 2, 'LED (GP25) は表ごとに反転: %s' % flips)
