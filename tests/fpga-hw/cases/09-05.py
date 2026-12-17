"""9-5 グリッチ: 題の top_glitch を M = 4・8・16 で置き、グリッチの数と、FF で受けた y_reg が 0 のままかを数え、
MS5351 (別の水晶) で取った y の 1 の割合からパルスの幅を出す (rtl/09-05.v)"""
ID = "9-5"
SIM = "06-fpga/09-timing/sim/05-glitch"
VERILOG = [f"{SIM}.v", f"{SIM}-top.v", "06-fpga/07-serial/sim/01-uart-tx.v", "tests/fpga-hw/rtl/09-05.v"]
CST = ["tests/fpga-hw/rtl/hw-txd.cst", "tests/fpga-hw/rtl/09-08-clk1.cst", "tests/fpga-hw/rtl/09-05.cst"]
# わざと壊す: XOR の片側を反転する。y は論理で常に 1 になり、FF で受けた y_reg も 1 になる。
# 遅れる経路の LUT をインバータにする壊し方は、M が偶数なので反転が打ち消し合い、壊れない
BREAK = (VERILOG[0], "assign y = a ^ d[M];", "assign y = a ^ ~d[M];")
SAMPLE_KHZ = (47_317, 31_123)  # 幅を取るクロック。27 MHz と簡単な比にならない値を 2 つ。どちらでも同じ幅になれば、位相が満遍なくずれている
SECONDS = 10
AGREE = 0.03              # 2 つの周波数の幅の差の許し
EDGE_HZ = 27_000_000 // 8  # a は 8 クロックごとに反転する。立ち上がりと立ち下がりで 1 秒に 3,375,000 回
RUN = 0.9                 # 1 秒のうち、CLK1 の側で数える割合 (rtl/09-05.v の RUN)
MS = (4, 8, 16)
WIDTH_NS = (0.3, 40)      # M = 4 から 16 のパルスの幅の、おおまかな範囲。合否は「桁」と順番だけ
NAMES = ("samples", *(f"{k}{m:02d}" for m in MS for k in "eprn"))


def diff(rows):
    """行の間の増えた分を足す (32 ビットで 1 周しても合う)"""
    return {k: sum((b[k] - a[k]) & 0xFFFFFFFF for a, b in zip(rows, rows[1:])) for k in NAMES}


def widths_ns(d):
    """{M: (a の立ち上がりの後の幅, 立ち下がりの後の幅)}。1 の割合 = 幅 × 1 秒の回数 (片側は EDGE_HZ / 2)"""
    return {m: tuple(d[f"{k}{m:02d}"] / d["samples"] / (EDGE_HZ / 2) * 1e9 for k in "pn") for m in MS}


def judge(hw, khz, rows):
    """1 つの周波数の判定。戻り値は幅 (取れなければ None)"""
    seconds = len(rows) - 1
    d = diff(rows)
    hw.near(f"{khz} kHz: CLK1 で取った数 ({seconds} 秒の {RUN:.0%})", d["samples"], khz * 1000 * RUN * seconds, 1e-3)
    for m in MS:
        hw.equal(f"{khz} kHz: M = {m}: グリッチで動いた FF の回数 ({seconds} 秒)", d[f"e{m:02d}"], EDGE_HZ * seconds)
        hw.equal(f"{khz} kHz: M = {m}: FF で受けた y_reg が 1 だったクロック", d[f"r{m:02d}"], 0)
    if not d["samples"]:
        return None
    w = widths_ns(d)
    for m in MS:
        hw.note(f"{khz} kHz: M = {m}: パルスの幅 (ns、a の立ち上がりの後・立ち下がりの後)", f"{w[m][0]:.2f}・{w[m][1]:.2f}")
        hw.equal(f"{khz} kHz: M = {m}: 幅が {WIDTH_NS[0]}〜{WIDTH_NS[1]} ns", all(WIDTH_NS[0] < x < WIDTH_NS[1] for x in w[m]), True)
    means = [sum(w[m]) / 2 for m in MS]
    hw.equal(f"{khz} kHz: LUT を増やすと幅が伸びる", means == sorted(means), True)
    return w


def agree(hw, first, second):
    """2 つの周波数で取った幅が合うか"""
    pairs = [(a, b) for m in MS for a, b in zip(first[m], second[m])]
    worst = max(abs(a - b) / max(a, b) for a, b in pairs)
    hw.equal(f"2 つの周波数の幅の差が {AGREE:.0%} 以内 (一番大きい差 {worst:.1%})", worst <= AGREE, True)


def stop_clock(hw):
    """MS5351 を止める。保存 (-s) はしない"""
    import sys
    import hw as hw_parts
    try:
        hw.bl616(["pll_clk O1"])
    except hw_parts.CannotMeasure as e:
        print(f"{ID}: MS5351 の CLK1 を止められなかった (電源を入れ直すと止まる)。{e}", file=sys.stderr)


def check(hw):
    try:
        found = []
        for khz in SAMPLE_KHZ:
            hw.bl616([f"pll_clk O1={khz}K"])
            hw.port.reset_input_buffer()
            hw.skip_seconds(3)      # クロックを替えた瞬間と、その前に写した数を除く
            found.append(judge(hw, khz, [row for _, row in hw.reports(SECONDS + 1)]))
        if all(found):
            agree(hw, *found)
    finally:
        stop_clock(hw)
