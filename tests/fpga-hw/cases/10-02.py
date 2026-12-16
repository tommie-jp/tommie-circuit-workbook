"""10-2 の RAM: 本文の表の順とでたらめな読み書きを入れ、シミュレーションと、本文の決まりから書いたモデルの両方と比べる"""
import random

import hw_wave as wave

ID = "10-2"
VERILOG = ["tests/fpga-hw/rtl/10-02.v", "tests/fpga-hw/rtl/hw-wave.v", "06-fpga/10-memory-arithmetic/sim/02-ram.v",
           "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v"]
CST = ["tests/fpga-hw/rtl/hw-wave.cst"]
# わざと壊す: we を 1 クロック遅らせる
BREAK = (VERILOG[0], "wire       we    = stim[12];", "reg we; always @(posedge clk) we <= stim[12];")
STIM_BITS = 16
SIGNALS = [("rdata", 8), ("wdata", 8), ("addr", 4), ("we", 1), ("", 3), ("rdata512", 8)]
ECHO = {"wdata": 0, "addr": 8, "we": 12}     # probe に写した stim と、stim の中の一番下のビット。治具の故障を見分ける
# 「見るべき値」の表の (we, addr, wdata)。最初の読みは、書く前の語なので実機では決まらない
TABLE = [(1, 3, 0xA5), (1, 7, 0x3C), (0, 3, 0), (0, 7, 0), (1, 3, 0x5A), (0, 3, 0), (0, 7, 0)]
TABLE_RDATA = ["a5", "3c", "a5", "5a", "3c"]     # 表の 35〜75 us の立ち上がりの後
TABLE_READ = 4                                   # その最初の値が見えるクロック (頭の休み 1 語 + 書き 2 回 + 読み 1 回)


def make_stim():
    """休み 1 語 → 本文の表 → 全部の番地に書く → 全部読む → でたらめ (3 回に 1 回は前と同じ番地)。
    頭を休みにするのは、再生を待つ間も最初の語が入り続けるから"""
    rnd = random.Random(1002)
    ops = [(0, 0, 0), *TABLE, *((1, a, 0x1F * a + 0x21 & 0xFF) for a in range(16)), *((0, a, 0xFF) for a in range(16))]
    addr = 0
    while len(ops) < wave.DEPTH:
        addr = addr if rnd.random() < 1 / 3 else rnd.randrange(16)
        ops.append((int(rnd.random() < 0.5), addr, rnd.randrange(256)))
    return [we << 12 | a << 8 | data for we, a, data in ops]


STIM = make_stim()


def model_errors(rows, name="rdata"):
    """本文の決まり「rdata は、前の立ち上がりの番地の、書く前の語」だけで書いたモデル。実機の記録だけを見る。
    戻り値は (違ったクロック, 書きながら読んで前と違う語を書いた回数)"""
    mem, want, errors, overwrites = {}, None, [], 0
    for n, r in enumerate(rows):
        if want is not None and r[name] != want:
            errors.append(n)
        want = mem.get(r["addr"])               # まだ書いていない番地は None で、比べない
        if r["we"]:
            overwrites += want is not None and want != r["wdata"]
            mem = {**mem, r["addr"]: r["wdata"]}
    return errors, overwrites


def check(hw):
    rows = wave.check(hw, VERILOG, STIM, STIM_BITS, SIGNALS, ECHO)
    hw.equal("本文の表の RDATA", [f"{r['rdata']:02x}" for r in rows[TABLE_READ:TABLE_READ + len(TABLE_RDATA)]], TABLE_RDATA)
    errors, overwrites = model_errors(rows)
    hw.equal("RAM のモデルと違うクロックの数", len(errors), 0)
    hw.equal("512 語 (ブロック RAM) がモデルと違うクロックの数", len(model_errors(rows, "rdata512")[0]), 0)
    hw.equal("書きながら読む所を 100 回より多く試した", overwrites > 100, True)
