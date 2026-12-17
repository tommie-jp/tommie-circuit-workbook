"""9-6 メタステーブル: 見張り (meta_detect) を 27 MHz と PLL の 594 MHz で動かし、MS5351 の方形波を受けて食い違いを数える。

27 MHz の側は本文の答え (食い違いは見えない) を確かめる。594 MHz の側は待てる時間を縮めた記録で、食い違いの数は合否に入れない
(出ても回路の誤りではない。本文の「見るべき値」)
"""
import sys

import hw as hw_parts

ID = "9-6"
SIM = "06-fpga/09-timing/sim/06-metastable"
VERILOG = [f"{SIM}.v", "06-fpga/07-serial/sim/01-uart-tx.v", "tests/fpga-hw/rtl/09-06.v"]
CST = ["tests/fpga-hw/rtl/hw-txd.cst", "tests/fpga-hw/rtl/09-08-clk1.cst"]
# わざと壊す: FFb が 1 段目でなく入力をじかに受ける。入力が変わるたびに ra と rb が 1 クロック食い違う
BREAK = (VERILOG[0], "dff1 fb (.clk(clk), .d(r1), .q(rb));", "dff1 fb (.clk(clk), .d(d_async), .q(rb));")
FAST_HZ = 594_000_000       # rtl/09-06.v の PLL (27 MHz × 22)
DATA_KHZ = (1_000, 10_000)  # 本文の 1 MHz と、変わり目を 10 倍にした物。10 MHz の半周期 50 ns は 27 MHz の 1 クロックより長く、全部の変わり目を数えられる
SECONDS = {1_000: 5, 10_000: 20}
RATIO = 1e-3                # 水晶 2 つの差 (100 ppm 台) と、窓の端の 1 回を許す
NAMES = ("na", "ea", "nb", "eb", "nf")


def diff(rows):
    """行の間の増えた分を足す。数は 32 ビットで、10 MHz を 10 分数えると 1 周する"""
    return {k: sum((b[k] - a[k]) & 0xFFFFFFFF for a, b in zip(rows, rows[1:])) for k in NAMES}


def judge(hw, khz, rows):
    d = diff(rows)
    # 秒数は速い側の物差しから出す。行を 1 つ読み落としても、数えた長さに合う
    seconds = max(1, round(d["nf"] * 256 / FAST_HZ))
    edges = 2 * khz * 1000 * seconds
    hw.equal(f"{khz} kHz: PLL の locked", all(r["lock"] for r in rows), True)
    hw.near(f"{khz} kHz: 594 MHz の側のクロック ({seconds} 秒、Hz)", d["nf"] * 256 // seconds, FAST_HZ, 1e-5)
    hw.near(f"{khz} kHz: 27 MHz の側の 2 段目の変わり目 ({seconds} 秒)", d["na"], edges, RATIO)
    hw.near(f"{khz} kHz: 594 MHz の側の 2 段目の変わり目 ({seconds} 秒)", d["nb"], edges, RATIO)
    hw.equal(f"{khz} kHz: 27 MHz の側の食い違い ({d['na']:,} 回の変わり目のうち)", d["ea"], 0)
    hw.note(f"{khz} kHz: 594 MHz の側の食い違い ({d['nb']:,} 回の変わり目のうち。少なくとも)", d["eb"])


def stop_clock(hw):
    """MS5351 を止める。保存 (-s) はしない。失敗しても、それまでの判定は変えない"""
    try:
        hw.bl616(["pll_clk O1"])
    except hw_parts.CannotMeasure as e:
        print(f"{ID}: MS5351 の CLK1 を止められなかった (電源を入れ直すと止まる)。{e}", file=sys.stderr)


def check(hw, data_khz=DATA_KHZ, seconds=SECONDS):
    try:
        for khz in data_khz:
            hw.bl616([f"pll_clk O1={khz}K"])
            hw.port.reset_input_buffer()
            hw.skip_seconds(2)          # クロックを替えた瞬間の乱れを除く
            judge(hw, khz, [row for _, row in hw.reports(seconds[khz] + 1)])
    finally:
        stop_clock(hw)
