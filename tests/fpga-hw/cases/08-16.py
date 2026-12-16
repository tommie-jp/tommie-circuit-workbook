"""8-16 中のロジックアナライザ: 8-13 の 3 本の分周を la で取り、4,096 個の標本を全部、本文の決まりから作った値と比べる"""
import importlib.util
import os
import sys

import hw
import hw_wave

ID = "8-16"
LA = "06-fpga/12-projects/sim/06-la"
VERILOG = ["06-fpga/08-fpga-board/sim/16-internal-la-20k.v", "06-fpga/08-fpga-board/sim/13-divide-for-breadboard-clkdiv.v",
           f"{LA}.v", f"{LA}-capture.v", f"{LA}-uart-rx.v", "06-fpga/07-serial/sim/01-uart-tx.v", "tests/fpga-hw/rtl/08-16.v"]
CST = ["06-fpga/08-fpga-board/sim/16-internal-la-20k.cst"]
# わざと壊す: 並びの頭を 1 個ずらす。トリガの所が 1 標本ずれる
BREAK = (VERILOG[3], "start <= wa - pre;", "start <= wa - pre + 1'b1;")
PERIOD = 270                # 3 本の周期 9・27・270 クロックの最小公倍数
# (速さ, トリガ, 前に残す数)
SHOTS = [("27M", "rise:2", 16), ("27M", "rise:2", 1024), ("27M", "rise:2", 4000), ("27M", "rise:2", 0), ("27M", "rise:2", 4095),
         ("1M", "rise:2", 1024), ("5.4M", "rise:2", 100), ("27M", "rise:3+pattern:xxxxx00x", 500)]
NEVER = "pattern:xxxx1xx0"  # p3 が 1 で out_3m が 0。起こらないので、止めるまで待ち続ける


def load_la():
    """12-6 の la.py。読み手も題の物を使う"""
    spec = importlib.util.spec_from_file_location("workbook_la", os.path.join(hw.ROOT, f"{LA}.py"))
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module     # dataclass が自分のモジュールを引くのに要る
    spec.loader.exec_module(module)
    return module


def low_bits(phase):
    """3 本がそろって立ち上がってから phase クロックめの {p3, out_100k, out_1m, out_3m}。H は 4・13・135 クロック (8-13 の表)"""
    phase %= PERIOD
    return (phase % 9 < 4) | (phase % 27 < 13) << 1 | (phase < 135) << 2 | (phase % 9 == 0) << 3


def wrong_samples(samples, div):
    """期待と違う標本の数。どこから取り始めたかは毎回違うので、270 通りのうち一番合う始まりで数える。tick は最初の値から数える"""
    ticks = sum((s >> 4) != ((samples[0] >> 4) + n * div) % 16 for n, s in enumerate(samples))
    lows = min(sum((s & 15) != low_bits(start + n * div) for n, s in enumerate(samples)) for start in range(PERIOD))
    return ticks, lows


def is_trigger(samples, pre, trig):
    """pre 番めがトリガの条件に合うか。立ち上がりの 1 つ前は、残してあるときだけ見る"""
    edge = trig.edge_ch is None or (samples[pre] >> trig.edge_ch & 1
                                    and (pre == 0 or not samples[pre - 1] >> trig.edge_ch & 1))
    return bool(edge) and (samples[pre] ^ trig.value) & trig.mask == 0


def parse(la, raw):
    if not raw:
        raise AssertionError("la が 1 字も返さない")
    try:
        return la.parse_dump(raw)
    except ValueError as e:     # 字が落ちたか化けた。この通信に CRC は無い
        raise hw.CannotMeasure(f"la の返事が崩れた: {e}") from None


def check(board):
    la = load_la()
    hw_wave.switch(board)       # 改行 1 字は la が読み捨てる
    size = la.DEPTH + 1
    for rate, trigger, pre in SHOTS:
        div, trig = la.parse_rate(rate), la.parse_trigger(trigger)
        samples = parse(la, board.exchange(la.build_command(div, trig, pre), size, timeout=3))
        name = f"{rate}・{trigger}・前に {pre}"
        board.equal(f"{name}: 期待と違う標本 (tick、下の 4 ビット)", list(wrong_samples(samples, div)), [0, 0])
        board.equal(f"{name}: トリガの所", is_trigger(samples, pre, trig), True)
    idle = board.exchange(la.build_command(1, la.parse_trigger(NEVER), 1024), size, timeout=1)
    board.equal("起こらないトリガで待つ間の返り (字)", len(idle), 0)
    samples = parse(la, board.exchange(b"F", size, timeout=3))
    board.equal("F で止めたときの、期待と違う標本", list(wrong_samples(samples, 1)), [0, 0])
