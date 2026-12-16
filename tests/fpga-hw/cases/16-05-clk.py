"""16-5 の ARP と ping への返事に、別の水晶 (MS5351) で動く相手から ping を送り続ける。位相は少しずつずれ、あらゆる重なり方を通る"""
import sys

import hw as hw_parts

ID = "16-5-clk"
SLOW = True                 # 約 2 分。題を名指ししたときだけ回す
SIM = "06-fpga/16-ethernet-10base-t/sim"
VERILOG = ["tests/fpga-hw/rtl/16-05-clk.v", f"{SIM}/05-arp-ping-eth-reply.v", f"{SIM}/03-rx-manchester-eth-rx.v",
           f"{SIM}/02-tx-frame-eth-tx.v", f"{SIM}/01-link-pulse-pll60-20k.v", "06-fpga/07-serial/sim/01-uart-tx.v"]
CST = ["tests/fpga-hw/rtl/hw-txd.cst", "tests/fpga-hw/rtl/09-08-clk1.cst"]
FREQ = 61                   # 一番速いクロック (相手の 60.6 MHz)。全部のクロックに掛かる
# わざと壊す: RXD を FF で受けず、たくさんの FF で直に使う。シミュレーションと、相手も同じクロックで動く 16-5 では見つからない
BREAK = (VERILOG[2], """    wire edge_seen = (sync[1] != sync[2]);
    wire mid_edge  = edge_seen && (gap >= MID_MIN);      // ビットの真ん中の変わり目
    wire [7:0] next_shift = {sync[1], shift};
""", """    wire edge_seen = (rxd != sync[0]);
    wire mid_edge  = edge_seen && (gap >= MID_MIN);
    wire [7:0] next_shift = {rxd, shift};
""")
CLK_HZ = 60_000_000
PERIOD = 9600               # ping 1 回ぶん。相手のクロックで数える。rtl/16-05-clk.v と同じ
PEER_KHZ = (60_000, 59_994, 60_006, 59_400, 60_600)     # 名目どおり、規格の端 (±100 ppm)、16-3 の試験の端 (±1 %)
SECONDS = 20
MAX_PPM = 40                # 頼んだ周波数と、2 つの水晶の差の許し。100 ppm の刻みの半分より小さくし、設定が効かなかったことを見分ける
MIN_SLIPS = 100             # 位相が 1 クロックぶん回った回数。これより少なければ、いろいろな重なり方を試したことにならない
GAP_RANGE = (576, 650)      # 受け終わりから返事まで。9.6 us 以上


def counts(first, last):
    """2 つの行の間に増えた数"""
    return {k: (last[k] - first[k]) % 2**32 for k in ("ok", "silent", "ignored", "wrong", "stamp", "odd")}


def peer_hz(diff):
    """相手の周波数。題の 60 MHz (27 MHz の水晶から) を物差しにして測る"""
    slots = diff["ok"] + diff["silent"] + diff["ignored"] + diff["wrong"]
    if not slots or not diff["stamp"]:
        raise hw_parts.CannotMeasure("相手の ping が 1 個も数えられていない。MS5351 の CLK1 が止まっているか、題の側の PLL が動いていない")
    return slots * PERIOD / diff["stamp"] * CLK_HZ


def judge(hw, khz, rows):
    """1 つの周波数の、1 秒ごとの行の列を判定に足す"""
    diff = counts(rows[0], rows[-1])
    hz = peer_hz(diff)
    ppm = (hz / (khz * 1000) - 1) * 1e6
    if abs(ppm) > MAX_PPM:
        raise hw_parts.CannotMeasure(f"相手のクロックが {khz} kHz でない ({hz / 1000:.1f} kHz)")
    slips = round(abs(hz - CLK_HZ) * diff["stamp"] / CLK_HZ)
    if slips < MIN_SLIPS:
        raise hw_parts.CannotMeasure(f"2 つのクロックが近過ぎて、位相が {slips} 周しか動いていない")
    slots = diff["ok"] + diff["silent"] + diff["ignored"] + diff["wrong"]
    hw.note(f"{khz} kHz: 頼んだ周波数との差 (ppm)", round(ppm, 2))
    hw.equal(f"{khz} kHz: ping {slots - diff['ignored']:,} 個のうち、返事の来ない物", diff["silent"], 0)
    hw.equal(f"{khz} kHz: 波形の違う返事・余分な返事", diff["wrong"], 0)
    # 壊れた物は 4 回に 1 回。行の切れ目の分だけ 1 ずれる
    hw.equal(f"{khz} kHz: FCS の壊れた ping {diff['ignored']:,} 個には答えない (全体の 4 分の 1)", abs(diff["ignored"] * 4 - slots) <= 4, True)
    gap = (min(r["gapmin"] for r in rows), max(r["gapmax"] for r in rows))
    hw.equal(f"{khz} kHz: 受け終わりから返事まで {gap[0]}〜{gap[1]} クロック", GAP_RANGE[0] <= gap[0] <= gap[1] <= GAP_RANGE[1], True)
    hw.equal(f"{khz} kHz: 線の変わり目の間隔が 1 クロックずれて見えた ({diff['odd']:,} 回)。位相は {slips:,} 周", diff["odd"] > 0, True)


def stop_clock(hw):
    """MS5351 を止める。保存 (-s) はしない。失敗しても、それまでの判定は変えない"""
    try:
        hw.bl616(["pll_clk O1"])
    except hw_parts.CannotMeasure as e:
        print(f"{ID}: MS5351 の CLK1 を止められなかった (電源を入れ直すと止まる)。{e}", file=sys.stderr)


def check(hw):
    try:
        for khz in PEER_KHZ:
            hw.bl616([f"pll_clk O1={khz}K"])
            hw.port.reset_input_buffer()
            hw.skip_seconds(3)          # クロックを替えた瞬間の乱れを除く
            hw.port.reset_input_buffer()
            judge(hw, khz, [row for _, row in hw.reports(SECONDS + 1)])
    except hw_parts.CannotMeasure as e:
        if all(r["ok"] for r in hw.results):
            raise
        print(f"{ID}: 不合格のあとで測れなくなった。残りの速さは見ていない。{e}", file=sys.stderr)      # 見つけた不合格を隠さない
    finally:
        stop_clock(hw)
