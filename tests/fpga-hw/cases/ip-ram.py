"""Apicula の HIL で試していない RAM の簡易の試験: 分散 RAM (RAM16SDP4) と、BSRAM のバイトごとの書き込み (rtl/ip-ram.v)。
どちらも全部の番地に書いて読み返す周を 27 MHz で回し続け、10 秒の間に期待と違った読みが 0 回かを数える。
どの部品に入ったかは、そのビルドの yosys の stat で見る (バイトの口を使うことは test_hw_ip_ram.py が合成の結果で確かめる)"""
import os

import hw

ID = "ip-ram"
# 2026-12-22 の道具 (OSS CAD Suite 2026-12-20) では、BSRAM のバイトごとの書き込みがいつも不合格になる (README の「RAM の簡易の試験」)。
# 全部を回すときに毎回落ちないよう、名指ししたときだけ回す
SLOW = True
VERILOG = ["tests/fpga-hw/rtl/ip-ram.v", "06-fpga/07-serial/sim/01-uart-tx.v"]
CST = ["tests/fpga-hw/rtl/hw-txd.cst"]
# わざと壊す: BSRAM に書くバイトを 1 つずらす。1 バイトだけ書く周で、期待と違うバイトが書き換わる
BREAK = (VERILOG[0], "if (lanes[l]) mem[a][8*l +: 8] <= wd[8*l +: 8];",
         "if (lanes[(l + 1) % LANES]) mem[a][8*l +: 8] <= wd[8*l +: 8];")
SECONDS = 10
CLK_HZ = 27_000_000
LUT_WORDS, BRAM_WORDS = 16, 512


def build_dir(board):
    return os.path.join(hw.ROOT, "out", "fpga-hw", "build", f"{ID}-{board.build_mark:08x}")


def check(board):
    with open(os.path.join(build_dir(board), "yosys.log")) as f:
        cells = hw.cell_counts(f.read())
    board.equal("分散 RAM の部品 (RAM16SDP4。16 語 × 8 ビット = 4 ビット幅の 2 個)", cells.get("RAM16SDP4", 0), 2)
    board.equal("BSRAM の部品 (書く口と読む口が別の SDPX9B が 1 個だけ)",
                {name: cells[name] for name in hw.BRAMS if cells.get(name)}, {"SDPX9B": 1})

    rows = [row for _, row in board.reports(SECONDS + 1)]
    first, last = rows[0], rows[-1]
    for name, word, words in (("分散 RAM", "l", LUT_WORDS), ("BSRAM", "b", BRAM_WORDS)):
        passes = (last[f"{word}pass"] - first[f"{word}pass"]) & 0xFFFFFFFF
        board.near(f"{name}: {SECONDS} 秒に読み終えた周 (1 周 {2 * words + 1} クロック)", passes,
                   CLK_HZ * SECONDS / (2 * words + 1), 1e-3)
        board.equal(f"{name}: 期待と違った読み (書き込みの後の全部)", last[f"{word}err"], 0)
    if last["berr"]:
        board.note("BSRAM: 最初に違った読みの周・番地 (奇数の周は 1 バイトだけ書く)", f"{last['bfpass']} 周め・{last['bfaddr']} 番地")
        board.note("BSRAM: 最初に違った読みの値 (読んだ値 / 期待)", f"{last['bfgot']:08x} / {last['bfwant']:08x}")
