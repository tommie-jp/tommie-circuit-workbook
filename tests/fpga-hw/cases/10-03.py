"""10-3 の FIFO: でたらめな push・pop を 1 クロックごとに入れ、シミュレーションと、待ち行列のモデルの両方と比べる"""
import random
from collections import deque

import hw_wave as wave

ID = "10-3"
VERILOG = ["tests/fpga-hw/rtl/10-03.v", "tests/fpga-hw/rtl/hw-wave.v", "06-fpga/10-memory-arithmetic/sim/03-fifo.v",
           "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v"]
CST = ["tests/fpga-hw/rtl/hw-wave.cst"]
# わざと壊す: pop を 1 クロック遅らせる
BREAK = (VERILOG[0], "wire       pop  = stim[5];", "reg pop; always @(posedge clk) pop <= stim[5];")
STIM_BITS = 8
SIGNALS = [("dout", 4), ("full", 1), ("empty", 1), ("count", 3), ("din", 4), ("push", 1), ("pop", 1), ("clr", 1)]
ECHO = {"din": 0, "push": 4, "pop": 5, "clr": 6}     # probe に写した stim と、stim の中の一番下のビット。治具の故障を見分ける


def make_stim():
    """64 クロックごとに、あふれる側と空になる側を入れ替える。時々 clr"""
    rnd = random.Random(1003)
    words = []
    for n in range(wave.DEPTH):
        push_rate = (0.8, 0.3, 0.5)[n // 64 % 3]
        words.append(rnd.randrange(16) | (rnd.random() < push_rate) << 4 | (rnd.random() < 1.1 - push_rate) << 5
                     | (rnd.random() < 0.01) << 6)
    return words


STIM = make_stim()


def model_errors(rows):
    """本文の決まりから手で書いたモデル。実機の記録だけを見る"""
    queue, errors = deque(), []
    for n, r in enumerate(rows):
        want = (len(queue), len(queue) == 4, not queue)
        if (r["count"], r["full"], r["empty"]) != want or (queue and r["dout"] != queue[0]):
            errors.append(n)
        was_full, was_empty = len(queue) == 4, not queue
        if r["pop"] and not was_empty:
            queue.popleft()
        if r["push"] and not was_full:
            queue.append(r["din"])
        if r["clr"]:
            queue.clear()
    return errors


def check(hw):
    rows = wave.check(hw, VERILOG, STIM, STIM_BITS, SIGNALS, ECHO)
    hw.equal("待ち行列のモデルと違うクロックの数", len(model_errors(rows)), 0)
    hw.equal("満杯のときの push と空のときの pop を試した",
             any(r["full"] and r["push"] for r in rows) and any(r["empty"] and r["pop"] for r in rows), True)
