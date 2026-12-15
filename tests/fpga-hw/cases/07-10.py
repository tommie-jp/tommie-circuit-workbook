"""7-10 の FIFO 付きエコー: 間をあけずに 12 字を入れ、返る字・字の間隔・あふれて捨てる字をクロック単位で比べる"""
import hw_wave as wave

ID = "7-10"
VERILOG = ["tests/fpga-hw/rtl/07-10.v", "tests/fpga-hw/rtl/hw-wave.v", "06-fpga/07-serial/sim/10-fifo-echo.v",
           "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v"]
CST = ["tests/fpga-hw/rtl/hw-wave.cst"]
# わざと壊す: 本文の「書いて最初に踏んだ誤り」。先頭を写さずに送信へつなぐと、1 クロック遅れて次の字を読む
BREAK = (VERILOG[2], ".data(tx_data)", ".data(fdata)")
STIM_BITS = 4
SIGNALS = [("a_txd", 1), ("a_err", 1), ("a_smp", 1), ("a_level", 5),
           ("b_txd", 1), ("b_err", 1), ("b_level", 2), ("rxd", 1), ("", 3)]
ECHO = {"rxd": 0}           # probe に写した stim と、stim の中の一番下のビット。治具の故障を見分ける
DEPTH = 2048                # 1024 クロックでは 6 字しか入らず、あふれる所まで届かない。rtl/07-10.v の AW と同じ
CHARS = [0x55, 0xA3, 0x00, 0xFF, 0x3C, 0x81, 0x7E, 0x12, 0xC4, 0x69, 0x96]
NO_STOP = 0x0F              # 最後に、ストップビットの無い字を 1 つ。捨てて err を立てるのが正しい
BIT_RX, BIT_A, BIT_B = 16, 16, 24       # 1 ビットのクロック数: 線と、a と b の送信 (rtl/07-10.v)
IDLE = 16
GAP = 2                     # 送信が字の間に空けるクロック (本文の「1 字あたりの遅れ」26 us = 2 クロック)


def make_stim():
    frames = [[0, *(c >> i & 1 for i in range(8)), stop] for c, stop in [*((c, 1) for c in CHARS), (NO_STOP, 0)]]
    return [1] * IDLE + [bit for frame in frames for bit in frame for _ in range(BIT_RX)] + [1]


STIM = make_stim()


def read_uart(line, bit):
    """線の波形から (始まりのクロック, 字) を読む。記録の終わりで切れた字は数えない"""
    found, n = [], 1
    while n + 10 * bit <= len(line):
        if line[n - 1] == 1 and line[n] == 0:
            bits = [line[n + bit * k + bit // 2] for k in range(10)]
            if bits[0] != 0 or bits[9] != 1:
                return [*found, (n, None)]          # 字の形になっていない
            found.append((n, sum(b << k for k, b in enumerate(bits[1:9]))))
            n += 10 * bit
        else:
            n += 1
    return found


def fifo_model(deep, bit):
    """本文の決まりで書いたモデル。字は 1 字ぶんの時間ごとに着き、送信は前の字から 10 ビット + GAP で次を取る。
    満杯のときに着いた字は捨てる。戻り値は (入った字の番号, 捨てた字の番号)"""
    kept, dropped, takes = [], [], []            # takes は、入った字を送信が取り出す時刻
    for n in range(len(CHARS)):
        now = n * 10 * BIT_RX
        if sum(t >= now for t in takes) == deep:
            dropped.append(n)
        else:
            kept.append(n)
            takes.append(max(now, takes[-1] + 10 * bit + GAP) if takes else now)
    return kept, dropped


def check(hw):
    rows = wave.check(hw, VERILOG, STIM, STIM_BITS, SIGNALS, ECHO, depth=DEPTH)
    # count は記録の間に返り終わる字の数
    for name, deep, bit, count in (("a", 16, BIT_A, 11), ("b", 2, BIT_B, 7)):
        kept, dropped = fifo_model(deep, bit)
        got = read_uart([r[f"{name}_txd"] for r in rows], bit)
        starts = [n for n, _ in got]
        level = [r[f"{name}_level"] for r in rows]
        # 出し入れが同じクロックに重なると数え落とすが、この STIM では重ならない
        ups = sum(after > before for before, after in zip(level, level[1:]))
        hw.equal(f"{name}: 返った字", [c for _, c in got], [CHARS[n] for n in kept[:count]])
        hw.equal(f"{name}: 返る字の間隔 (クロック)", [b - a for a, b in zip(starts, starts[1:])], [10 * bit + GAP] * (count - 1))
        hw.equal(f"{name}: FIFO に入った字の数 ({len(dropped)} 字を捨てる)", ups, len(kept))
        # err は、最初に捨てた字か、最後のストップビットの無い字の、ストップビットの所で立つ
        stop_from = IDLE + 10 * BIT_RX * min([*dropped, len(CHARS)]) + 9 * BIT_RX
        err = [r[f"{name}_err"] for r in rows]
        rise = err.index(1) if 1 in err else None
        hw.equal(f"{name}: err が、{'あふれた' if dropped else 'ストップビットの無い'}字の終わりに立ち、1 のまま",
                 rise is not None and stop_from <= rise < stop_from + BIT_RX and all(err[rise:]), True)
    # got はループの最後の b。10 字目 (番号 9) も捨てるが、記録の間に次の字が返らないので、上の「入った字の数」で見る
    back = [c for _, c in got]
    hw.equal("b: 返った列で、途中の抜けた字の番号", [n for n, c in enumerate(CHARS[:8]) if c not in back], [6])
    hw.equal("b: 2 字の FIFO が満杯になり、それより増えない", max(r["b_level"] for r in rows), 2)
