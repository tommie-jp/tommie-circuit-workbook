"""9-8 の非同期 FIFO: 書く側は 27 MHz、読む側は MS5351 (別の水晶) で動かし、順番と、満杯・空の出方を決まりと比べる。

位相が毎回違うので、1 クロックずつの照合はせず、9-8 の決まりから書いた確かめだけで合否を決める
"""
import random
import sys

import hw as hw_parts
import hw_cdc as cdc
import hw_wave as wave

ID = "9-8"
VERILOG = ["tests/fpga-hw/rtl/09-08.v", "tests/fpga-hw/rtl/hw-wave2.v", "tests/fpga-hw/rtl/hw-wave.v",
           "06-fpga/09-timing/sim/08-async-fifo.v", "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v"]
CST = ["tests/fpga-hw/rtl/hw-wave.cst", "tests/fpga-hw/rtl/09-08-clk1.cst"]
# わざと壊す: 満杯を出さない。グレイを 2 進に替える壊し方は、たまにしか失敗しないので使わない
BREAK = (VERILOG[3], "assign wfull = (wgray == {~wq2_rgray[AW:AW-1], wq2_rgray[AW-2:0]});", "assign wfull = 1'b0;")
DEEP = 8                                # FIFO の深さ
RCLK_KHZ = (10_125, 25_000)             # 題の読む側の周波数と、書く側に近い周波数 (位相が少しずつずれていく)
ROUNDS = 5                              # 1 つの周波数で試す回数
STIM_BITS, PROBE_BITS = 12, 40
ECHO_SIGNALS = [("wdata", 8), ("winc", 1), ("rpat", 1)]
ECHO = {"wdata": 0, "winc": 8, "rpat": 9}
WRITE = [("wfull", 1), ("rnow_gray", 11), ("active", 1), ("", 17), *ECHO_SIGNALS]
READ = [("rdata", 8), ("rempty", 1), ("rinc", 1), ("wnow_gray", 12), ("rcyc", 8), *ECHO_SIGNALS]
WRITE_ROWS, DRAIN_FROM = 700, 700       # 書くのは clk の 700 まで。読む側は rclk の 700 から読み続けて空にする


def make_stim():
    """書く割合と読む割合を別々の周期で変え、満杯の側と空の側の両方に寄せる。最初の語と 700 からあとは書かない"""
    rnd = random.Random(908)
    words = []
    for n in range(wave.DEPTH):
        winc = 0 < n < WRITE_ROWS and rnd.random() < (1.0, 0.1, 0.6)[n // 60 % 3]
        rinc = n >= DRAIN_FROM or rnd.random() < (1.0, 0.1, 0.6)[n // 40 % 3]
        words.append(rnd.randrange(256) | winc << 8 | rinc << 9)
    return words


STIM = make_stim()


def judge(write, read):
    """1 回の試験の [(名前, 結果, 期待)]。write と read は、それぞれのクロックの 1 行ずつの記録"""
    written = [r["wdata"] for r in write if r["winc"] and not r["wfull"]]
    got = [r["rdata"] for r in read if r["rinc"] and not r["rempty"]]
    writes = cdc.running_count(r["winc"] and not r["wfull"] for r in write)
    reads = cdc.running_count(r["rinc"] and not r["rempty"] for r in read)
    # 位置は 2 段で受けるので、相手の番号を同じ 2 段で受けた物と同じだけ古い。古い位置で判定した値と一致するはず
    empty_errors, empty_known = cdc.flag_errors(
        read, "rempty", "wnow", lambda n, seen: int(reads[n] == writes[min(seen, len(write))]))
    full_errors, full_known = cdc.flag_errors(
        write, "wfull", "rnow", lambda n, seen: int(writes[n] - reads[min(seen, len(read))] == DEEP))
    return [
        ("届いた列が、書いた列と同じ (欠け・重なり・入れ替わり無し)", got == written, True),
        ("空の判定が、2 段で受けた書く位置と違うクロックの数", len(empty_errors), 0),
        ("満杯の判定が、2 段で受けた読む位置と違うクロックの数", len(full_errors), 0),
        ("満杯で待った書きと、空で待った読みがあり、判定の 6 割より多くが 1 つに決まる",
         any(r["winc"] and r["wfull"] for r in write) and any(r["rinc"] and r["rempty"] for r in read[:200])
         and empty_known > 0.6 * len(read) and full_known > 0.6 * len(write), True),
    ]


def stop_clock(hw):
    """MS5351 を止める。保存 (-s) はしない。失敗しても、それまでの判定は変えない"""
    try:
        hw.bl616(["pll_clk O1"])
    except hw_parts.CannotMeasure as e:
        print(f"9-8: MS5351 の CLK1 を止められなかった (電源を入れ直すと止まる)。{e}", file=sys.stderr)


def check(hw):
    text = wave.load_text(STIM, STIM_BITS)
    wave.switch(hw)
    wave.load(hw, text)
    run_no = 1
    wave.play(hw, run_no, len(STIM), PROBE_BITS)            # 1 回めは、読む側のパターンを控えるだけ
    try:
        for khz in RCLK_KHZ:
            hw.bl616([f"pll_clk O1={khz}K"])
            hw.port.reset_input_buffer()
            for turn in range(1, ROUNDS + 1):
                write, read = (wave.play(hw, run_no + k, len(STIM), PROBE_BITS) for k in (1, 2))
                run_no += 2
                wave.check_echo(write, STIM, WRITE, ECHO)
                wave.check_echo(read, STIM, READ, ECHO)
                write, read = cdc.write_side(cdc.to_fields(write, WRITE)), cdc.read_side(cdc.to_fields(read, READ))
                cdc.check_clocks(write, read, khz * 1000)
                for name, value, want in judge(write, read):
                    hw.equal(f"{khz} kHz の {turn} 回め: {name}", value, want)
    finally:
        stop_clock(hw)
