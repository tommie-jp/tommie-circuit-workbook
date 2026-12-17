"""15-6 SPI フラッシュ: 7 か所を読ませ、openFPGALoader が JTAG から読んだ中身と比べる。フラッシュには書かない"""
import os
import re
import subprocess
import tempfile

import hw
import hw_jtag

ID = "15-6"
SIM = "06-fpga/15-tang-nano/sim/06-spi-flash-read"
VERILOG = [f"{SIM}-top-20k.v", f"{SIM}.v", f"{SIM}-spi-byte.v", "06-fpga/07-serial/sim/01-uart-tx.v",
           "06-fpga/07-serial/sim/02-uart-rx.v", "tests/fpga-hw/rtl/hw-jtag.v", "tests/fpga-hw/rtl/15-06.v"]
CST = [f"{SIM}-20k.cst", "tests/fpga-hw/rtl/15-06.cst"]
PACK = ["--mspi_as_gpio"]  # フラッシュの 4 本を、ふつうの入出力にする
JTAG = ["wakes", "ids", "reads", "others", "bits", "period", "cut", "rxd_falls"]  # rtl/15-06.v の values の並び (下から)
# わざと壊す: 番地の一番上のバイトに、一番下のバイトを送る。出る命令は変わらないので、フラッシュは書き換わらない
BREAK = (VERILOG[1], "8'd1:    txb = ADDR[23:16];", "8'd1:    txb = ADDR[7:0];")
# (番地, バイト数)。rtl/15-06.v の ADDRS・SIZES と同じ順。初めの 1 つが本文の既定。
# 頭の約 907 KB に中身があり、その上が 0xFF のフラッシュ (出荷時の LiteX) で、番地のどの 1 本が 0 か 1 に固まっても、どれかの答えが変わる
READS = [(0x100000, 16), (0x000000, 251), (0x03C5A6, 251), (0x0C3A59, 251), (0x13C5A6, 16), (0x23C5A6, 16), (0x43C5A6, 16)]
JEDEC = re.compile(r"Jedec ID\s*: ([0-9a-f]+)\s+memory type\s*: ([0-9a-f]+)\s+memory capacity\s*: ([0-9a-f]+)")
PERIOD = 4            # SCK の周期 (クロック)。27 MHz / 4 = 6.75 MHz
HEAD_BITS = 8 + 32    # 0xAB の 1 バイトと、0x9F の 4 バイト


def dump(addr, size, path):
    """openFPGALoader で読む。付けるのは読むだけの --dump-flash。戻り値は (ID の 3 バイト, 中身)"""
    args = ["openFPGALoader", "-b", "tangnano20k", "--external-flash", "--dump-flash", "-o", str(addr), "--file-size", str(size), path]
    try:
        done = subprocess.run(args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=60)
    except OSError as e:
        raise hw.CannotMeasure(f"openFPGALoader が動かない。OSS CAD Suite の bin を PATH に足す (8-3 の 2): {e}") from None
    except subprocess.TimeoutExpired:
        raise hw.CannotMeasure("openFPGALoader が 60 秒でフラッシュを読み終わらない") from None
    text = done.stdout.decode(errors="replace")
    match = JEDEC.search(text)
    if done.returncode or not match or not os.path.exists(path):
        raise hw.CannotMeasure(f"openFPGALoader でフラッシュを読めない (終了コード {done.returncode}): {text.strip()[-300:]}")
    with open(path, "rb") as f:
        data = f.read()
    if len(data) != size:
        raise hw.CannotMeasure(f"openFPGALoader が {addr:#08x} から読んだのは {len(data)} バイト (頼んだのは {size})")
    return bytes(int(x, 16) for x in match.groups()), data


def prepare():
    """書き込みの前に、期待値を別の道 (JTAG) で読む。FPGA の中の回路は消えるが、すぐ後で書く"""
    with tempfile.TemporaryDirectory() as tmp:
        rows = [dump(addr, size, os.path.join(tmp, f"{n}.bin")) for n, (addr, size) in enumerate(READS)]
    if len({jedec for jedec, _ in rows}) != 1:
        raise hw.CannotMeasure(f"openFPGALoader の読んだ ID が、読むたびに違う: {[j.hex() for j, _ in rows]}")
    heads = [data[:16] for _, data in rows]
    if any(heads.count(heads[n]) > 1 for n in (2, 3)):  # 番地の下の桁と上の 3 本は、この 2 か所がほかと違うことで見分ける
        raise hw.CannotMeasure("フラッシュの中身がほとんど同じ値で、番地の間違いを見分けられない。20K のビットストリームの入ったフラッシュで測る")
    return rows


def check(board):
    before = board.read()
    gots = [board.exchange(b"%d" % n, 3 + size, timeout=2.0) for n, (_, size) in enumerate(READS)]
    after = board.read()
    count = {k: after[k] - before[k] for k in ("wakes", "ids", "reads", "others", "bits", "rxd_falls")}
    falls = hw_jtag.uart_falls(b"".join(b"%d" % n for n in range(len(READS))))
    silent = hw.CannotMeasure if any(gots) else hw.SerialSilent
    if count["rxd_falls"] != falls:
        raise silent(f"PC → FPGA の道で字が化けたか落ちた: 線の立ち下がりが {count['rxd_falls']} 回 (期待 {falls})")
    bits = sum(HEAD_BITS + 32 + 8 * size for _, size in READS)
    if not all(gots) and count["bits"] == bits and not after["cut"]:
        raise silent("FPGA → PC の道で字が落ちた: FPGA は全部読み終えたのに、1 字も届かない回がある")
    for n, ((addr, size), (jedec, data), got) in enumerate(zip(READS, board.prepared, gots)):
        if n == 0:
            board.equal("フラッシュの ID", got[:3].hex(), jedec.hex())
        board.equal(f"{addr:#08x} から {size} バイト", got.hex(), (jedec + data).hex())
    board.equal("0xAB・0x9F・0x03 の数", [count[k] for k in ("wakes", "ids", "reads")], [len(READS)] * 3)
    board.equal("ほかの命令の数", count["others"], 0)
    board.equal("SCK の数", count["bits"], bits)
    board.equal("SCK の一番短い周期 (クロック)", after["period"], PERIOD)
    board.equal("送り過ぎで線を切ったか", after["cut"], 0)
