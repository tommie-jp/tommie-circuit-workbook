"""9-4 リングオシレータ: 段数 3・5・7・9 の輪を 3 個ずつ 1 個ずつ回し、1/1024 の出力を数えて、1 段の遅れを出す"""
ID = "9-4"
SIM = "06-fpga/09-timing/sim/04-ring-oscillator"
VERILOG = [f"{SIM}.v", f"{SIM}-half.v", f"{SIM}-top.v", "06-fpga/07-serial/sim/01-uart-tx.v", "tests/fpga-hw/rtl/09-04.v"]
CST = ["tests/fpga-hw/rtl/hw-txd.cst"]
# わざと壊す: 1 段目の NAND を AND にする。反転が偶数個になり、輪は発振しない
BREAK = (VERILOG[0], ".INIT(4'b0111)", ".INIT(4'b1000)")
NEXTPNR = ["--ignore-loops"]  # わざと作った輪なので、無視させる (本文)
GATE = 0.25  # 数える秒数 (rtl/09-04.v)
DIV = 1024
STAGES = (3, 5, 7, 9)
TPD_PS = (100, 2000)  # 1 段の遅れの、おおまかな範囲。遅れの値は石・温度・配置で変わるので、合否は「桁」だけで見る


def stage_delay_ps(stages, count):
    """周期 = 2 × N × 1 段の遅れ"""
    return 1e12 / (2 * stages * count / GATE * DIV)


def check(hw):
    hw.skip_seconds(3.5)  # 13 回 × 0.251 秒で一巡
    (_, row), = hw.reports(1)
    hw.equal("輪を一巡した", row["rounds"] > 0, True)
    means = {}
    for stages in STAGES:
        counts = [row[f"n{stages}{copy}"] for copy in "abc"]
        hw.equal(f"{stages} 段: 3 個とも発振した", all(counts), True)
        if not all(counts):
            continue
        delays = [stage_delay_ps(stages, count) for count in counts]
        means[stages] = sum(delays) / 3
        mhz = "・".join(f"{count / GATE * DIV / 1e6:.2f}" for count in counts)
        hw.note(f"{stages} 段: 輪の周波数 (MHz)", mhz)
        hw.note(f"{stages} 段: 1 段の遅れ (ps)", "・".join(f"{d:.1f}" for d in delays))
        hw.equal(f"{stages} 段: 1 段の遅れが {TPD_PS[0]}〜{TPD_PS[1]} ps", all(TPD_PS[0] < d < TPD_PS[1] for d in delays), True)
    hw.equal("en が 0 のとき、全部の輪が止まっている (立ち上がりの数)", row["off"], 0)
    if len(means) == len(STAGES):
        periods = [2 * n * means[n] for n in STAGES]
        hw.equal("段数を増やすと、周期の平均が伸びる", periods == sorted(periods), True)
