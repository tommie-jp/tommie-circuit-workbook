"""10-4 の掛け算: 波形 (1 クロックごとの動き) と、全 65 536 通りの積の両方を、シミュレーションと本文の決まりから確かめる"""
import random
from itertools import accumulate

import hw_wave as wave

ID = "10-4"
VERILOG = ["tests/fpga-hw/rtl/10-04.v", "tests/fpga-hw/rtl/hw-wave.v", "06-fpga/10-memory-arithmetic/sim/04-multiplier-op.v",
           "06-fpga/10-memory-arithmetic/sim/04-multiplier-seq.v",
           "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v"]
CST = ["tests/fpga-hw/rtl/hw-wave.cst"]
# わざと壊す: mcand を 14 ビットにする。a を 7 回ずらすと 15 本目のビットまで届くので、a と b がどちらも 128 以上のときだけ違う
BREAK = (VERILOG[3], "reg [15:0] mcand;", "reg [13:0] mcand;")
STIM_BITS = 20
SIGNALS = [("p_seq", 16), ("p_op", 16), ("busy", 1), ("done", 1), ("b", 8), ("a", 8), ("start", 1), ("", 1)]
ECHO = {"b": 0, "a": 8, "start": 16}     # probe に写した stim と、stim の中の一番下のビット。治具の故障を見分ける
CLOCKS = 8                               # 取り込んでから done まで (本文の「見るべき値」)
TABLE = (13, 11)                         # 本文の例
TABLE_P = [0, 13, 39, 39, 143, 143, 143, 143, 143]     # 本文の表の P。取り込んだ次のクロックから done まで
EDGES = [(255, 255), (0, 255), (255, 0), (1, 255), (255, 1), (128, 128), (127, 129), (170, 85)]


def make_stim():
    """休み 1 語 → 本文の 13 × 11 → 端の値 → でたらめ。計算中も a・b を毎クロック変え、start も時々立てる"""
    rnd = random.Random(1004)

    def noise(start=0):
        return start, rnd.randrange(256), rnd.randrange(256)
    ops = [(0, 0, 0)]
    for pair in (TABLE, *EDGES):
        ops += [(1, *pair), *(noise() for _ in range(CLOCKS + 2))]
    while len(ops) < wave.DEPTH:
        ops.append(noise(int(rnd.random() < 0.3)))
    return [start << 16 | a << 8 | b for start, a, b in ops]


STIM = make_stim()


def model_errors(rows):
    """本文の決まりだけで書いたモデル。実機の記録だけを見る: start で a・b を取り込み、8 クロックあとに 1 クロックだけ done、
    そのとき p は a × b。計算中の start は無視する。* の p は、いつも今の a × b。
    戻り値は (違ったクロック, 終わった掛け算の数, 計算中に来た start の数)"""
    left, product, errors, finished, ignored = 0, None, [], 0, 0
    is_done = False
    for n, r in enumerate(rows):
        is_ok = r["busy"] == (left > 0) and r["done"] == is_done and r["p_op"] == r["a"] * r["b"]
        if is_done:
            is_ok = is_ok and r["p_seq"] == product
            finished += 1
        if not is_ok:
            errors.append(n)
        is_done = left == 1
        ignored += left > 0 and r["start"]
        if left:
            left -= 1
        elif r["start"]:
            left, product = CLOCKS, r["a"] * r["b"]
    return errors, finished, ignored


def sweep_sums():
    """全部の積を a・b の順に足した数 (rtl/10-04.v の mul_sweep と同じ足し方)"""
    sums = list(accumulate(a * b for a in range(256) for b in range(256)))
    return sums[-1] & 0xFFFFFFFF, sum(sums) & 0xFFFFFFFF


def check(hw):
    (_, row), = hw.reports(1)
    hw.equal("全数: 済んだ掛け算の数", row["count"], 65_536)
    hw.equal("全数: 演算子 * の積の合計 2 つ", (row["op1"], row["op2"]), sweep_sums())
    hw.equal("全数: シフトと加算の積の合計 2 つ", (row["seq1"], row["seq2"]), sweep_sums())
    hw.equal("全数: 2 つの回路の積が違った組の数", row["differ"], 0)
    rows = wave.check(hw, VERILOG, STIM, STIM_BITS, SIGNALS, ECHO)
    hw.equal("本文の表の P (13 × 11)", [r["p_seq"] for r in rows[2:2 + len(TABLE_P)]], TABLE_P)
    errors, finished, ignored = model_errors(rows)
    hw.equal("本文の決まりのモデルと違うクロックの数", len(errors), 0)
    hw.equal("掛け算を 80 回より多く、計算中の start を 100 回より多く試した", finished > 80 and ignored > 100, True)
