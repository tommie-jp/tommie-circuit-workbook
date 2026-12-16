"""15-3 の SDRAM に全 2 097 152 語を書き、待ってから読み戻す。リフレッシュを続けた時と止めた時、読む時刻を変えた時を比べる"""
import time

ID = "15-3-wait"
SLOW = True           # 約 5 分。題を名指ししたときだけ回す
SIM = "06-fpga/15-tang-nano/sim/03-sdram-20k"
VERILOG = ["tests/fpga-hw/rtl/15-03-wait.v", f"{SIM}-ctrl.v", f"{SIM}-test.v",
           "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v"]
CST = ["tests/fpga-hw/rtl/15-03-wait.cst"]
# わざと壊す: 頼んでもリフレッシュを出さない
BREAK = (VERILOG[0], "(is_refresh && !order[7])", "is_refresh")
WORDS = 2_097_152
RUN_SECONDS = 2       # 待ちを除いた 1 回の長さの上限
LONG = 7              # 待ちの符号。2 の 6 乗 = 64 秒


def wait_seconds(code):
    return 2 ** (code - 1) if code else 0


def run_once(hw, is_refreshed, latency, code):
    """1 回試して、違った語の数を返す"""
    (_, before), = hw.reports(1)
    order = is_refreshed << 7 | latency << 4 | code
    hw.port.write(bytes([order]))
    end = time.monotonic() + wait_seconds(code) + RUN_SECONDS + 4
    while time.monotonic() < end:
        (_, row), = hw.reports(1)
        if row["runs"] == before["runs"] + 1 and row["order"] == order:
            return row["errors"]
    raise AssertionError(f"試験が終わらない: order={order:02x} {row}")


def check(hw):
    for code in (0, LONG):
        hw.equal(f"リフレッシュあり、{wait_seconds(code)} 秒待つ: 違った語", run_once(hw, 1, 2, code), 0)
    for code in range(LONG + 1):
        errors = run_once(hw, 0, 2, code)
        hw.note(f"リフレッシュ無し、{wait_seconds(code)} 秒待つ: 違った語", errors)
    hw.equal(f"リフレッシュ無しの {wait_seconds(LONG)} 秒では中身が消える", errors > 0, True)
    for latency in range(1, 8):
        errors = run_once(hw, 1, latency, 0)
        hw.note(f"READ から {latency} クロックめを読む: 違った語", errors)
        if latency <= 2:                # 1 クロックめはまだデータが来ていない。3 から先は、線に残った値しだい
            hw.equal(f"{latency} クロックめで全部正しいか", errors == 0, latency == 2)
