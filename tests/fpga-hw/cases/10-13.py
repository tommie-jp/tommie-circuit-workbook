"""10-13 の読み口と書き口が別の RAM: 同じクロックの 2 つはシミュレーションと本文の決まりの両方と、
読み口だけ MS5351 (別の水晶) の 1 つは本文の決まりと比べる"""
import random
import sys

import hw as hw_parts
import hw_cdc as cdc
import hw_wave as wave

ID = "10-13"
VERILOG = ["tests/fpga-hw/rtl/10-13.v", "tests/fpga-hw/rtl/hw-wave2.v", "tests/fpga-hw/rtl/hw-wave.v",
           "06-fpga/10-memory-arithmetic/sim/13-dual-port-ram.v",
           "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v"]
CST = ["tests/fpga-hw/rtl/hw-wave.cst", "tests/fpga-hw/rtl/09-08-clk1.cst"]
# わざと壊す: 同じ番地を書きながら読んだとき、書く前の語でなく、書いている語を出す
BREAK = (VERILOG[3], "rdata <= mem[raddr];", "rdata <= (we && waddr == raddr) ? wdata : mem[raddr];")
RCLK_KHZ = (10_125, 25_000)             # 9-8 と同じ 2 つ
ROUNDS = 3                              # 1 つの周波数で試す回数
STIM_BITS, PROBE_BITS = 28, 80
SIGNALS = [("rdata16", 8), ("rdata256", 8), ("wdata", 8), ("waddr", 8), ("raddr", 8), ("we", 1), ("", 3)]
ECHO = {"wdata": 0, "waddr": 8, "raddr": 16, "we": 24}
WRITE = [*SIGNALS, ("rnow_gray", 11), ("active", 1), ("", 24)]
READ = [*SIGNALS, ("far_rdata", 8), ("far_raddr", 8), ("wnow_gray", 12), ("rcyc", 8)]
# 本文の「見るべき値」の (we, waddr, wdata, raddr) と、立ち上がりの後の rdata
TABLE = [(1, 0, 0x11, 0), (1, 1, 0x22, 0), (1, 2, 0x33, 2), (0, 0, 0, 2), (0, 0, 0, 1)]
TABLE_RDATA = ["00", "11", "00", "33", "22"]
TABLE_READ = 5                          # その最初の値が見えるクロック (頭の休み 1 語 + 0 を書く 3 語 + 読み 1 回)
HOT = 8                                 # 読み書きの半分を寄せる番地の数。同じ番地がよく重なるようにする


def make_stim():
    """休み 1 語 → 0〜2 番地を 0 に → 本文の表 → 全部の番地に書く (読むのは、もう書いた番地) → でたらめ → 休み 1 語。
    頭と終わりを休みにするのは、再生の前と後も、その語が入り続けるから"""
    rnd = random.Random(1013)
    ops = [(0, 0, 0, 0), *((1, a, 0, 0) for a in range(3)), *TABLE]
    ops += [(1, a, rnd.randrange(256), rnd.randrange(max(1, a))) for a in range(256)]
    while len(ops) < wave.DEPTH - 1:
        waddr, other = (rnd.randrange(HOT if rnd.random() < 0.5 else 256) for _ in range(2))
        ops.append((int(rnd.random() < 0.5), waddr, rnd.randrange(256), waddr if rnd.random() < 0.25 else other))
    ops.append((0, 0, 0, 0))
    return [we << 24 | raddr << 16 | waddr << 8 | wdata for we, waddr, wdata, raddr in ops]


STIM = make_stim()


def same_clock_errors(rows, name, words):
    """同じクロックの RAM。本文の決まり「rdata は、前の立ち上がりの raddr の、書く前の語」だけで書いたモデル。
    戻り値は (違ったクロック, 同じ番地を、違う語で書きながら読んだ回数)"""
    mem, want, errors, collisions = {}, None, [], 0
    for n, r in enumerate(rows):
        if want is not None and r[name] != want:
            errors.append(n)
        want = mem.get(r["raddr"] % words)      # まだ書いていない番地は None で、比べない
        if r["we"]:
            waddr = r["waddr"] % words
            collisions += waddr == r["raddr"] % words and want not in (None, r["wdata"])
            mem = {**mem, waddr: r["wdata"]}
    return errors, collisions


def far_reads(write, read):
    """別のクロックの読み。1 回ごとの (読めた語, 読めてよい語の集まり, 読んだときの clk の番号)。
    rclk の行 n の終わりで読んだ語は行 n+1 に出る。そのときの clk の番号は、2 段で受けるので行 n+2 の wnow に出る"""
    history = {}
    for n, r in enumerate(write):
        if r["we"]:
            history.setdefault(r["waddr"], []).append((n, r["wdata"]))
    out = []
    for n in range(len(read) - 2):
        now, words = read[n + 2]["wnow"], history.get(read[n]["far_raddr"], [])
        allowed = set()
        for d in range(-cdc.STAMP_SLACK, cdc.STAMP_SLACK + 1):
            past = [data for row, data in words if row < now + d]
            allowed.add(past[-1] if past else None)
        out.append((read[n + 1]["far_rdata"], allowed, now))
    return out


def judge(write, read):
    """別のクロックの RAM の 1 回の試験の [(名前, 結果, 期待)]。
    同じ番地の書きと読みが 1 クロックの内に重なった所は比べない。実機では、前後の語のビットが混ざった語も読めた"""
    reads = far_reads(write, read)
    sure = [(got, *allowed, now) for got, allowed, now in reads if len(allowed) == 1 and None not in allowed]
    return [
        ("書いた語と違う語を読んだ回数 (読みと書きが重なった所を除く)", sum(got != want for got, want, _ in sure), 0),
        ("読みの 8 割より多くを比べ、うち 200 回より多くが書いている間の読み",
         len(sure) > 0.8 * len(reads) and sum(now < len(write) for *_, now in sure) > 200, True),
    ]


def stop_clock(hw):
    """MS5351 を止める。保存 (-s) はしない。失敗しても、それまでの判定は変えない"""
    try:
        hw.bl616(["pll_clk O1"])
    except hw_parts.CannotMeasure as e:
        print(f"{ID}: MS5351 の CLK1 を止められなかった (電源を入れ直すと止まる)。{e}", file=sys.stderr)


def same_clock_part(probes):
    """記録のうち、27 MHz だけで動く wave_dut の分"""
    return [p & (1 << wave.width(SIGNALS)) - 1 for p in probes]


def check(hw):
    golden = wave.simulate(VERILOG, STIM, STIM_BITS, wave.width(SIGNALS))
    known = wave.check_known(golden)
    text = wave.load_text(STIM, STIM_BITS)
    wave.switch(hw)
    wave.load(hw, text)
    run_no, diffs = 1, []
    first = wave.play(hw, run_no, len(STIM), PROBE_BITS)    # 1 回めは、読み口のパターンを控えるだけ。同じクロックの 2 つは動く

    def compare(probes):
        wave.check_echo(same_clock_part(probes), STIM, SIGNALS, ECHO)
        diffs.append(wave.first_diff(same_clock_part(probes), golden, SIGNALS))
    compare(first)
    try:
        for khz in RCLK_KHZ:
            hw.bl616([f"pll_clk O1={khz}K"])
            hw.port.reset_input_buffer()
            for turn in range(1, ROUNDS + 1):
                pair = [wave.play(hw, run_no + k, len(STIM), PROBE_BITS) for k in (1, 2)]
                run_no += 2
                for probes in pair:
                    compare(probes)
                write, read = cdc.write_side(cdc.to_fields(pair[0], WRITE)), cdc.read_side(cdc.to_fields(pair[1], READ))
                cdc.check_clocks(write, read, khz * 1000)
                for name, value, want in judge(write, read):
                    hw.equal(f"別のクロック {khz} kHz の {turn} 回め: {name}", value, want)
    finally:
        stop_clock(hw)
    rows = cdc.to_fields(same_clock_part(first), SIGNALS)
    bad = [d for d in diffs if d]
    got = "無し" if not bad else f"{len(bad)} 回。初めはクロック {bad[0][0]} の {bad[0][1]} が {bad[0][2]} (期待 {bad[0][3]})"
    hw.equal(f"同じクロック: {len(diffs)} 回の再生 (1 回 {known} ビット) で、シミュレーションと違った回", got, "無し")
    for name, words in (("rdata16", 16), ("rdata256", 256)):
        hw.equal(f"同じクロック {words} 語: 本文の表の RDATA",
                 [f"{r[name]:02x}" for r in rows[TABLE_READ:TABLE_READ + len(TABLE)]], TABLE_RDATA)
        errors, collisions = same_clock_errors(rows, name, words)
        hw.equal(f"同じクロック {words} 語: 本文の決まりと違うクロックの数", len(errors), 0)
        hw.equal(f"同じクロック {words} 語: 書きながら同じ番地を読む所を 50 回より多く試した", collisions > 50, True)
