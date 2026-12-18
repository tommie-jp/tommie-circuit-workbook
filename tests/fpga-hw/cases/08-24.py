"""8-24 ROM の初期値: 題の rom256 (LUT) と、rom_style = "block" を付けた写し (ブロック RAM) を並べ、
書き込んだ直後から rom.hex の中身が読めるかを数える (rtl/08-24.v)。どちらに入ったかは、そのビルドの yosys の stat で見る"""
import os
import re

import hw

ID = "8-24"
SIM = "06-fpga/08-fpga-board/sim/11-block-ram-rom"
VERILOG = [f"{SIM}.v", "06-fpga/07-serial/sim/01-uart-tx.v", "tests/fpga-hw/rtl/08-24.v"]
CST = ["tests/fpga-hw/rtl/hw-txd.cst"]
DATA = {"rom.hex": f"{SIM}.hex"}
# わざと壊す: 0 番地の中身を 03 から 04 にする。どちらの ROM も 0 番地で期待と違い、1 周めの 0 番地も 04 になる
BREAK = (DATA["rom.hex"], "03\n0a\n", "04\n0a\n")
SECONDS = 10
WORDS = 256
FIRST = (0, 1, 2, 255)      # 1 周めに残す番地 (rtl/08-24.v の f_lut・f_blk。上の桁から)
# ブロック RAM の形 (yosys の share/yosys/gowin/brams.txt と cells_sim.v)。ROM は 1 個だけ入るはず (本文の表の 2 行め)
BRAMS = ("SP", "SPX9", "DP", "DPX9", "DPB", "DPX9B", "SDP", "SDPX9", "SDPB", "SDPX9B", "pROM", "pROMX9")


def expected_first():
    """rom.hex から 1 周めの 4 語を作る"""
    with open(os.path.join(hw.ROOT, DATA["rom.hex"])) as f:
        words = [int(line, 16) for line in f.read().split()]
    return sum(words[a] << (24 - 8 * n) for n, a in enumerate(FIRST))


def cell_counts(log_text):
    """yosys.log の最後の stat から、部品の名前 → 数 (最後に出た数。下の「下の階層を含めた数」が残る)"""
    last = log_text.rsplit("Printing statistics", 1)[-1]
    found = {}
    for line in last.splitlines():
        match = re.fullmatch(r"\s*(\d+)\s+([A-Za-z][A-Za-z0-9_]*)\s*", line)
        if match:
            found = {**found, match[2]: int(match[1])}
    return found


def check(board):
    log = os.path.join(hw.ROOT, "out", "fpga-hw", "build", f"{ID}-{board.build_mark:08x}", "yosys.log")
    with open(log) as f:
        cells = cell_counts(f.read())
    board.equal("合成したブロック RAM の数 (rom_style を付けた版だけが入る)", sum(cells.get(name, 0) for name in BRAMS), 1)
    board.equal("そのうち SPX9 (本文の表の形)", cells.get("SPX9", 0), 1)

    rows = [row for _, row in board.reports(SECONDS + 1)]
    first = expected_first()
    board.equal("書き込んだ直後の 1 周め: LUT 版の 0・1・2・255 番地", f"{rows[-1]['f_lut']:08x}", f"{first:08x}")
    board.equal("書き込んだ直後の 1 周め: ブロック RAM 版の 0・1・2・255 番地", f"{rows[-1]['f_blk']:08x}", f"{first:08x}")
    loops = (rows[-1]["loops"] - rows[0]["loops"]) & 0xFFFFFFFF
    board.near(f"{SECONDS} 秒に読んだ周の数 (1 周 {WORDS} 語)", loops, 27_000_000 * SECONDS / WORDS, 1e-3)
    board.equal("期待と違った読み: LUT 版 (書き込みの後の全部)", rows[-1]["e_lut"], 0)
    board.equal("期待と違った読み: ブロック RAM 版 (書き込みの後の全部)", rows[-1]["e_blk"], 0)
