"""2-7 1 Hz の点滅: LED の周期と 1 の長さをクロックで数える"""
import statistics

ID = "2-7"
VERILOG = ["06-fpga/02-sequential/sim/07-blink-1hz.v", "06-fpga/07-serial/sim/01-uart-tx.v", "tests/fpga-hw/rtl/02-07.v"]
CST = ["tests/fpga-hw/rtl/02-07.cst"]
# わざと壊す: 分周を 2 倍にして 0.5 Hz にする
BREAK = (VERILOG[0], "CLK_HZ / (2 * BLINK_HZ)", "CLK_HZ / BLINK_HZ")


def check(hw):
    hw.skip_seconds(4)  # 周期が 1 回測れるまでの行は 0
    rows = hw.reports(6)
    last = rows[-1][1]
    hw.equal("LED の周期 (クロック)", last["period"], 27_000_000)
    hw.equal("LED が 1 の長さ (クロック)", last["high"], 13_500_000)
    # 上の 2 つは同じ 27 MHz で数えた数なので、クロックの狂いは見えない。PC の時計で粗く確かめる
    # 1 行だけ PC に遅れて届くことがある (2026-12-16 に 1 度、約 0.25 秒)。クロックの狂いなら全部の間隔がずれるので、中央値で見る
    gaps = [b - a for (a, _), (b, _) in zip(rows, rows[1:])]
    hw.near("行の間隔の中央値 (秒、PC の時計)", statistics.median(gaps), 1.0, 0.02)
