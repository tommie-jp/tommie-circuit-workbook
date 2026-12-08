"""16-2 のフレームを作り (gen)、試験台が書き出した TX+・TX- の列を読み下す (check)。

    python3 -I 02-tx-frame-frame.py gen   > frame.hex      # 60 バイトを 1 行 1 バイトの 16 進で
    python3 -I 02-tx-frame-frame.py check dump.txt          # 回路の出力を読み下し、CRC を zlib で突き合わせる

回路 (eth_tx) とは別の計算 (zlib.crc32 と、ここで書いた IP の検査和) で確かめるための道具。
"""
import struct
import sys
import zlib

SRC_MAC = bytes.fromhex("020000000002")       # ローカル管理のアドレス
SRC_IP = bytes((192, 168, 1, 251))            # ルータの LAN に合わせて書き換える
UDP_PORT = 1234
PAYLOAD = b"FPGA 10BASE-T 16-2"               # 18 バイト。Ethernet 14 + IP 20 + UDP 8 + 18 = 60 (最小のフレーム)
CLOCKS_PER_SYMBOL = 3                         # 60 MHz ÷ 20 MHz


def ip_checksum(header: bytes) -> int:
    total = sum(struct.unpack(">%dH" % (len(header) // 2), header))
    while total >> 16:
        total = (total & 0xFFFF) + (total >> 16)
    return ~total & 0xFFFF


def build_frame() -> bytes:
    udp = struct.pack(">HHHH", UDP_PORT, UDP_PORT, 8 + len(PAYLOAD), 0) + PAYLOAD
    ip = bytearray(struct.pack(">BBHHHBBH4s4s", 0x45, 0, 20 + len(udp), 0, 0, 64, 17, 0,
                               SRC_IP, b"\xff\xff\xff\xff"))
    struct.pack_into(">H", ip, 10, ip_checksum(bytes(ip)))
    return b"\xff" * 6 + SRC_MAC + b"\x08\x00" + bytes(ip) + udp


def read_symbols(path: str) -> list[str]:
    """1 クロック 1 行の "pm" を、3 クロックごとのシンボル (I・L・H) の列に直す。"""
    names = {"00": "I", "01": "L", "10": "H"}
    with open(path, encoding="ascii") as handle:
        clocks = [names[line.strip()] for line in handle if line.strip()]
    symbols: list[str] = []
    index = 0
    while index < len(clocks):
        run = index
        while run < len(clocks) and clocks[run] == clocks[index]:
            run += 1
        count, rest = divmod(run - index, CLOCKS_PER_SYMBOL)
        if clocks[index] != "I" and rest != 0:
            raise SystemExit(f"{index} クロックめ: {clocks[index]} が {run - index} クロック (3 の倍数でない)")
        symbols.extend(clocks[index] * (count + (1 if rest else 0)))
        index = run
    return symbols


def check(path: str) -> None:
    symbols = read_symbols(path)
    first = next(i for i, s in enumerate(symbols) if s != "I")
    last = len(symbols) - 1 - next(i for i, s in enumerate(reversed(symbols)) if s != "I")
    body = symbols[first:last + 1]
    tail = 0
    while body[-1 - tail] == "H":
        tail += 1
    # 最後のビットが 1 (LOW → HIGH) なら、その後半の HIGH が TP_IDL とつながって見える
    extra = (len(body) - tail) % 2
    data, tail = body[:len(body) - tail + extra], tail - extra
    bits = []
    for i in range(0, len(data), 2):
        pair = "".join(data[i:i + 2])
        if pair not in ("LH", "HL"):
            raise SystemExit(f"{i} シンボルめ: {pair} はマンチェスターでない")
        bits.append(1 if pair == "LH" else 0)
    octets = bytes(sum(bit << k for k, bit in enumerate(bits[i:i + 8])) for i in range(0, len(bits), 8))
    preamble, frame, fcs = octets[:8], octets[8:-4], octets[-4:]
    expected = build_frame()
    want_fcs = struct.pack("<I", zlib.crc32(frame))
    ip = frame[14:34]
    results = [
        ("シンボルの数 (プリアンブルから FCS まで)", len(data), 2 * 8 * (8 + len(expected) + 4)),
        ("TP_IDL の HIGH のシンボルの数", tail, 6),
        ("プリアンブルと SFD", preamble.hex(), "55555555555555d5"),
        ("データ 60 バイト", frame.hex(), expected.hex()),
        ("FCS (zlib.crc32 と)", fcs.hex(), want_fcs.hex()),
        ("IP ヘッダの検査和 (足し直すと 0)", ip_checksum(ip), 0),
    ]
    failed = 0
    for name, got, want in results:
        ok = got == want
        failed += not ok
        shown = got if not isinstance(got, str) or len(got) <= 16 else got[:16] + "…"
        print(f"{'合った' if ok else '違う  '}  {name}: {shown}")
        if not ok:
            print(f"        期待: {want}")
    print(f"宛先 {frame[0:6].hex(':')}  送り元 {frame[6:12].hex(':')}  EtherType 0x{frame[12:14].hex()}")
    print(f"IP {'.'.join(map(str, ip[12:16]))} → {'.'.join(map(str, ip[16:20]))}  UDP {struct.unpack('>H', frame[34:36])[0]}"
          f" → {struct.unpack('>H', frame[36:38])[0]}  データ {frame[42:].decode('ascii')!r}")
    raise SystemExit(1 if failed else 0)


def main(argv: list[str]) -> None:
    if len(argv) == 2 and argv[1] == "gen":
        print("\n".join(f"{byte:02x}" for byte in build_frame()))
    elif len(argv) == 3 and argv[1] == "check":
        check(argv[2])
    else:
        raise SystemExit(__doc__)


if __name__ == "__main__":
    main(sys.argv)
