"""15-6 のフラッシュに書けるかの簡易の試験: 末尾の 1 セクタだけを消して 16 バイト書き、読み返す。

フラッシュの ID (0x9F) と固有 ID (0x4B、石ごとに違う番号) も読み、記録に残す。ボードを見分けるのに使える。

回すたびにそのセクタを 1 回消す (石の寿命は 1 セクタあたり 10 万回ほど)。名指ししたときだけ回る。
書く前に、openFPGALoader でそのセクタを読み、試験の外の中身があれば消さずに止める。
"""
import importlib.util
import os
import random
import tempfile

import hw
import hw_jtag

ID = "15-6-wr"
SLOW = True           # フラッシュを消すので、全部回すときには入れない。題を名指ししたときだけ回す
SIM = "06-fpga/15-tang-nano/sim/06-spi-flash-read"
VERILOG = ["tests/fpga-hw/rtl/15-06-write.v", f"{SIM}-spi-byte.v", "06-fpga/07-serial/sim/01-uart-tx.v",
           "06-fpga/07-serial/sim/02-uart-rx.v", "tests/fpga-hw/rtl/hw-jtag.v"]
CST = [f"{SIM}-20k.cst", "tests/fpga-hw/rtl/15-06.cst"]
PACK = ["--mspi_as_gpio"]  # フラッシュの 4 本を、ふつうの入出力にする (15-6 と同じ)
JTAG = ["wakes", "ids", "uids", "wrens", "rdsrs", "erases", "progs", "reads", "others", "outside",
        "erase_polls", "prog_polls", "erase_clks", "prog_clks", "timeout", "cut", "rxd_falls"]  # rtl/15-06-write.v の values の並び (下から)
# わざと壊す: 書く前の書き込み許可 (0x06) を、書き込み禁止 (0x04) にする。石は書き込みを無視するので、何も変わらない
BREAK = (VERILOG[0], "S_WREN2: op = 8'h06;", "S_WREN2: op = 8'h04;")
ADDR = 0x7FF000       # rtl/15-06-write.v の ADDR。64 Mbit の最後の 4 KB
SECTOR = 4096
N = 16
UID = 16             # 固有 ID として読むバイト数。64 ビットの石では、後ろの 8 バイトは意味を持たない
SIZE = 1 + 2 * N + 3 + UID   # 届くバイト数
CAPACITY = 0x17       # ID の 3 バイト目。2 の 23 乗バイト = 64 Mbit
CLK_HZ = 27_000_000
# 消去と書き込みの時間の範囲 (ms)。手元の XT25F64B のデータシートは見つからず、同じメーカーの 3.3 V・64 Mbit の
# XT25F64F (Rev 1.0、2021-12-08) の AC 特性の表の値を使う。typ は 25 °C・3.3 V、max はその表の上限
DATASHEET = "XT25F64F Rev 1.0"
T_SE = (65, 2000)     # 4 KB のセクタの消去 tSE (typ, max)
T_PP = (0.4, 2)       # 1 ページ (256 バイト) の書き込み tPP (typ, max)。この試験は 16 バイトなので、もっと短くてよい
TIMEOUT = 5.0         # PC が 52 バイトを待つ秒数。消去の max 2 秒に余裕を足した
# ID の 1 バイト目 (JEDEC のメーカー番号)。SPI フラッシュでよく出会う物だけ。20K では XTX と Winbond を見た (15-6)
MAKERS = {0x0B: "XTX", 0xEF: "Winbond", 0xC8: "GigaDevice", 0x85: "Puya", 0xC2: "Macronix", 0x9D: "ISSI",
          0x20: "Micron または XMC", 0x68: "Boya", 0x5E: "Zbit", 0x1F: "Adesto", 0xBF: "SST (Microchip)"}
# 3 バイト目を「2 の何乗バイトか」で表すメーカー。Adesto と SST は別の数え方 (SST の 64 Mbit は 0x43) なので入れない
POWER_OF_TWO = {0x0B, 0xEF, 0xC8, 0x85, 0xC2, 0x9D, 0x20, 0x68, 0x5E}


def describe(jedec):
    """ID の 3 バイトを、メーカー・種類・容量の字にする。種類の番号の意味はメーカーごとに違うので 16 進のまま。
    容量は 3 バイト目を 2 の何乗バイトかと読んだ値。その決まりのメーカー (POWER_OF_TWO) でなければ「推定」と書く"""
    maker, kind, size = jedec
    mbit = f"{2 ** size * 8 // 2 ** 20} Mbit"
    if not 16 <= size <= 30:
        capacity = f"不明 (0x{size:02X})"
    elif maker in POWER_OF_TWO:
        capacity = f"{mbit} (0x{size:02X})"
    else:
        capacity = f"{mbit} (推定。0x{size:02X})"
    return f"メーカー {MAKERS.get(maker, '不明')} (0x{maker:02X})・種類 0x{kind:02X}・容量 {capacity}"


def pattern(seed):
    return bytes((seed + 17 * i) & 0xFF for i in range(N))


def read_case():
    """15-6 の題 (openFPGALoader で読む dump) を借りる"""
    path = os.path.join(os.path.dirname(os.path.realpath(__file__)), "15-06.py")
    spec = importlib.util.spec_from_file_location("case_15_06_for_write", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def prepare():
    """消す前に、セクタを JTAG から読む。試験が書いた 16 バイトのほかに中身があれば、消さずに止める"""
    with tempfile.TemporaryDirectory() as tmp:
        jedec, data = read_case().dump(ADDR, SECTOR, os.path.join(tmp, "sector.bin"))
    if jedec[2] != CAPACITY:
        raise hw.CannotMeasure(f"フラッシュの容量が 64 Mbit でない (ID {jedec.hex()})。消す番地 {ADDR:#08x} が末尾にならない")
    if data[N:] != b"\xff" * (SECTOR - N):
        used = next(i for i in range(N, SECTOR) if data[i] != 0xFF)
        raise hw.CannotMeasure(f"{ADDR + used:#08x} に試験の外の中身がある。消さずに止める")
    return jedec


def check(board):
    seed = random.randrange(256)          # 回ごとに変える。前の回の中身を読んで合格しないように
    before = board.read()
    got = board.exchange(bytes([seed]), SIZE, timeout=TIMEOUT)
    after = board.read()
    count = {k: after[k] - before[k] for k in JTAG if k not in ("erase_polls", "prog_polls", "erase_clks", "prog_clks", "timeout", "cut")}
    silent = hw.CannotMeasure if got else hw.SerialSilent
    if count["rxd_falls"] != hw_jtag.uart_falls(bytes([seed])):
        raise silent(f"PC → FPGA の道で字が化けたか落ちた: 線の立ち下がりが {count['rxd_falls']} 回")
    if len(got) != SIZE:
        raise silent(f"FPGA → PC の道で字が落ちた: 届いたのは {len(got)} バイト (期待 {SIZE})")
    jedec, uid = got[1 + 2 * N:4 + 2 * N], got[4 + 2 * N:]
    board.note("フラッシュの ID (0x9F)", describe(jedec))
    board.note("フラッシュの固有 ID (0x4B。ボードを見分ける番号)", uid.hex(), is_secret=True)
    board.equal("FPGA が読んだ ID と openFPGALoader が読んだ ID", jedec.hex(), board.prepared.hex())
    board.equal("書き込み許可の後の状態レジスタ (WEL = bit 1)", got[0] & 0x03, 0x02)
    board.equal("消した後の 16 バイト", got[1:1 + N].hex(), "ff" * N)
    board.equal("書いた後の 16 バイト", got[1 + N:1 + 2 * N].hex(), pattern(seed).hex())
    board.equal("終わりを待ちきれなかったか", after["timeout"], 0)
    board.equal("0xAB・0x9F・0x4B・0x06・0x20・0x02・0x03 の数",
                [count[k] for k in ("wakes", "ids", "uids", "wrens", "erases", "progs", "reads")], [1, 1, 1, 2, 1, 1, 2])
    board.equal("状態を読んだ数 (0x05)", count["rdsrs"], 1 + after["erase_polls"] + after["prog_polls"])
    board.equal("ほかの命令の数", count["others"], 0)
    board.equal("セクタの外を消す・書く命令の数", count["outside"], 0)
    board.equal("消している間に石が忙しかったか (状態を 2 回以上読む)", after["erase_polls"] >= 2, True)
    board.equal("書いている間に石が忙しかったか (状態を 2 回以上読む)", after["prog_polls"] >= 2, True)
    board.within("消去の時間 (4 KB のセクタ)", after["erase_clks"] * 1000 / CLK_HZ, (0, T_SE[1]), "ms",
                 f"{DATASHEET} の tSE。typ {T_SE[0]} ms")
    board.within("書き込みの時間 (16 バイト)", after["prog_clks"] * 1000 / CLK_HZ, (0, T_PP[1]), "ms",
                 f"{DATASHEET} の tPP。256 バイトで typ {T_PP[0]} ms")
