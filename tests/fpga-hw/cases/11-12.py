"""11-12 の Apple-1 を 20K に載せ、ボードの USB シリアルで wozmon と Integer BASIC に字を打つ。

会話は 11-20 の試験台 (sim/12-apple1-fpga-tb.cpp) と同じで、返る字を 1 字も違わずに比べる。
実機だけで見る物として、BASIC の FOR の 1 周のクロック数を PC の時計で測り、試験台の 1,260 クロックと比べる。

6502 のコア (hoglet の cpu_65c02) と ROM の中身 (wozmon と Integer BASIC) はこのリポジトリに置かない。
11-17 の cpu-build.sh と同じく、環境変数 SOFT_FPGA に tommie-jp/soft-fpga の置き場を入れる
"""
import importlib.util
import os
import re
import time

import hw as hw_parts

ID = "11-12"
SIM = "06-fpga/11-cpu/sim/12-apple1-fpga"
VERILOG = ["tests/fpga-hw/rtl/11-12.v", f"{SIM}.v", f"{SIM}-pia.v", f"{SIM}-uart-rx.v", "06-fpga/07-serial/sim/01-uart-tx.v"]
CST = ["tests/fpga-hw/rtl/hw-wave.cst"]
# わざと壊す: 画面の「送っている間は待て」を出さない。wozmon と BASIC は待たずに次の字を書き、送り切れない字が消える
BREAK = (VERILOG[2], "wire       dsp_busy = tx_req || tx_busy || lf_pend;", "wire       dsp_busy = 1'b0;")
CORE = "examples/04-6502/verilog/hoglet"
HARNESS = "examples/04-6502/cxx/harness.cpp"
HEX_LINE = ("0300: a2 00 bd 10 03 f0 06 20 ef ff e8 d0 f5 4c 00 ff", "0310: c8 c5 cc cc cf 8d 00")    # HELLO を出す (11-7)
CLK_HZ = 27_000_000
PASS_CLOCKS = 1260          # BASIC の FOR/NEXT の 1 周 (11-8・11-20 の試験台)
LOOPS = (5_000, 30_000)     # 2 つの長さの差を測り、行の送り受けにかかる時間を消す
PASS_RATIO = 0.02           # USB の遅れの揺れ (数 ms) を 0.8 秒の差に対して許す


def external():
    """コアと ROM の中身を soft-fpga から読む。コアの ALU は Gowin の部品の名前とぶつかるので替える (11-20)"""
    root = os.environ.get("SOFT_FPGA")
    if not root or not os.path.isdir(os.path.join(root, CORE)):
        raise hw_parts.CannotMeasure(f"環境変数 SOFT_FPGA に tommie-jp/soft-fpga の置き場を入れる ({CORE} が要る)")
    with open(os.path.join(root, CORE, "cpu_65c02.v")) as f:
        cpu = re.sub(r"^ALU (.*)\(", r"alu65 \1(", f.read(), flags=re.M)
    with open(os.path.join(root, CORE, "ALU.v")) as f:
        alu = re.sub(r"^module ALU\b", "module alu65", f.read(), flags=re.M)
    return {"cpu65.v": cpu, "alu65.v": alu, "rom.hex": rom_hex(os.path.join(root, HARNESS))}


def rom_hex(harness):
    """題の 12-apple1-fpga-rom.py と同じ並びの ROM ($E000 BASIC、$FF00 wozmon)"""
    spec = importlib.util.spec_from_file_location("rom", os.path.join(hw_parts.ROOT, f"{SIM}-rom.py"))
    rom_py = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(rom_py)
    with open(harness) as f:
        source = f.read()
    rom = bytearray([0xFF] * rom_py.ROM_SIZE)
    rom[0x0000:0x1000] = rom_py.c_array(source, "BASIC", 4096)
    rom[0x1F00:0x2000] = rom_py.c_array(source, "WOZMON", 256)
    return "".join(f"{b:02X}\n" for b in rom)


def read_until(hw, want, timeout):
    """want が届くまで読む。戻り値は (届いた字, 届いた時刻)"""
    got, end = b"", time.monotonic() + timeout
    while want not in got:
        if time.monotonic() > end:
            raise AssertionError(f"{timeout} 秒待っても {want!r} が来ない。届いた字: {got[-80:]!r}")
        got += hw.port.read(max(1, hw.port.in_waiting))
    return got, time.monotonic()


def type_line(hw, text, want, timeout=2.0):
    """人が打つのと同じく 1 字ずつ送り、エコーを待つ (キーボードの箱は 1 字)。CR を送ってから want までの字と、かかった秒を返す"""
    for c in text.encode():
        hw.port.write(bytes([c]))
        echo, _ = read_until(hw, bytes([c]).upper(), 1.0)
        if echo != bytes([c]).upper():
            raise AssertionError(f"{text!r} の {chr(c)!r} のエコーが {echo!r}")
    hw.port.write(b"\r")
    start = time.monotonic()
    got, at = read_until(hw, want, timeout)
    return got.decode("ascii", "replace"), at - start


def answer(hw, name, text, want, wait):
    """1 行を打ち、CR のあとに返った字が want と同じかを見る。改行が見えるように repr で並べる"""
    hw.equal(name, repr(type_line(hw, text, wait)[0]), repr(want))


def run_loop(hw, count):
    type_line(hw, f"10 FOR I=1 TO {count}", b">")
    _, seconds = type_line(hw, "RUN", b"\r\n\r\n>", timeout=10.0)
    return seconds


def check(hw):
    hw.reports(1)                           # 名乗りの行と行の間で送る
    hw.port.reset_input_buffer()
    hw.port.write(b"\x1b")                  # ESC: wozmon は行を捨てて `\` を出す。この字が名乗りを止める
    read_until(hw, b"\\\r\n", 2.0)
    for line in HEX_LINE:                   # 書いた番地の前の値 (RAM の初めは 0) が返る
        type_line(hw, line, f"{line[:4]}: 00\r\n".encode())
    answer(hw, "wozmon: 0300R で HELLO", "0300R", "\r\n\r\n0300: A2HELLO\r\n\\\r\n", b"\\\r\n")
    answer(hw, "E000R で Integer BASIC の > が出る", "E000R", "\r\n\r\nE000: 4C\r\n>", b">")
    answer(hw, "BASIC: print 2+3 で 5 (小文字で打つ)", "print 2+3", "\r\n5\r\n\r\n>", b">")
    type_line(hw, "20 NEXT I", b">")
    type_line(hw, "30 END", b">")
    short, long = (run_loop(hw, n) for n in LOOPS)
    clocks = (long - short) * CLK_HZ / (LOOPS[1] - LOOPS[0])
    hw.note(f"BASIC: FOR {LOOPS[0]:,} 回と {LOOPS[1]:,} 回の時間 (秒)", f"{short:.3f}・{long:.3f}")
    hw.near("BASIC: FOR/NEXT の 1 周のクロック数 (27 MHz として、PC の時計で)", round(clocks, 1), PASS_CLOCKS, PASS_RATIO)
