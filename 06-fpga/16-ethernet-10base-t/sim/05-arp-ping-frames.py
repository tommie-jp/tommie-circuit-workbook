"""16-5・16-6 の試験のフレームを作り (gen)、回路が返したフレームを読み下して確かめる (check)。

    python3 -I 05-arp-ping-frames.py gen <出力先のディレクトリ>     # PC が送るフレームを 1 行 1 バイトの 16 進で
    python3 -I 05-arp-ping-frames.py check dump.txt arp ping        # 返ってきた順に、期待する返事と突き合わせる

返事の期待値は、回路のやり方 (来たフレームを書き換える) をなぞらず、Python で一から組み立てる。
検査和も一から計算し直すので、回路の「0x0800 を足すだけ」が正しいかも分かる。
"""
import struct
import sys
import zlib
from pathlib import Path

MY_MAC = bytes.fromhex("020000000002")
MY_IP = bytes((192, 168, 1, 251))
PC_MAC = bytes.fromhex("020000000010")
PC_IP = bytes((192, 168, 1, 10))
OTHER_IP = bytes((192, 168, 1, 1))
PING_DATA = b"abcdefghijklmnopqrstuvwabcdefghi"      # 32 バイト
UDP_DATA = b"hello from PC to FPGA 16-6\n"
UDP_PORT = 1234
UDP_BIG = bytes(range(256)) * 5 + bytes(range(192))    # 1,472 バイト。1 フレームに入る最大の UDP のデータ
CLOCKS_PER_SYMBOL = 3


def checksum(data: bytes) -> int:
    """1 の補数の和の補数 (IP・ICMP・UDP に共通)。"""
    if len(data) % 2:
        data += b"\x00"
    total = sum(struct.unpack(">%dH" % (len(data) // 2), data))
    while total >> 16:
        total = (total & 0xFFFF) + (total >> 16)
    return ~total & 0xFFFF


def ethernet(dst: bytes, src: bytes, ethertype: int, payload: bytes) -> bytes:
    frame = dst + src + struct.pack(">H", ethertype) + payload
    return frame + bytes(max(0, 60 - len(frame)))


def arp(op: int, sha: bytes, spa: bytes, tha: bytes, tpa: bytes) -> bytes:
    return struct.pack(">HHBBH", 1, 0x0800, 6, 4, op) + sha + spa + tha + tpa


def ipv4(proto: int, src: bytes, dst: bytes, payload: bytes, ident: int = 0x1234) -> bytes:
    header = bytearray(struct.pack(">BBHHHBBH4s4s", 0x45, 0, 20 + len(payload), ident, 0x4000, 64, proto, 0, src, dst))
    struct.pack_into(">H", header, 10, checksum(bytes(header)))
    return bytes(header) + payload


def icmp_echo(kind: int, data: bytes, ident: int = 0xBEEF, seq: int = 1) -> bytes:
    body = struct.pack(">BBHHH", kind, 0, 0, ident, seq) + data
    return body[:2] + struct.pack(">H", checksum(body)) + body[4:]


def udp(src: bytes, dst: bytes, sport: int, dport: int, data: bytes) -> bytes:
    length = 8 + len(data)
    pseudo = src + dst + struct.pack(">BBH", 0, 17, length)
    body = struct.pack(">HHHH", sport, dport, length, 0) + data
    return body[:6] + struct.pack(">H", checksum(pseudo + body) or 0xFFFF) + data


FRAMES = {
    # PC が送る物
    "arp": ethernet(b"\xff" * 6, PC_MAC, 0x0806, arp(1, PC_MAC, PC_IP, bytes(6), MY_IP)),
    "other": ethernet(b"\xff" * 6, PC_MAC, 0x0806, arp(1, PC_MAC, PC_IP, bytes(6), OTHER_IP)),
    "ping": ethernet(MY_MAC, PC_MAC, 0x0800, ipv4(1, PC_IP, MY_IP, icmp_echo(8, PING_DATA))),
    "udp": ethernet(MY_MAC, PC_MAC, 0x0800, ipv4(17, PC_IP, MY_IP, udp(PC_IP, MY_IP, 40000, UDP_PORT, UDP_DATA))),
    "udp9999": ethernet(MY_MAC, PC_MAC, 0x0800, ipv4(17, PC_IP, MY_IP, udp(PC_IP, MY_IP, 40000, 9999, UDP_DATA))),
    "udpbig": ethernet(MY_MAC, PC_MAC, 0x0800, ipv4(17, PC_IP, MY_IP, udp(PC_IP, MY_IP, 40000, UDP_PORT, UDP_BIG))),
}
REPLIES = {
    # 回路が返すはずの物 (一から組み立てる)
    "arp": ethernet(PC_MAC, MY_MAC, 0x0806, arp(2, MY_MAC, MY_IP, PC_MAC, PC_IP)),
    "ping": ethernet(PC_MAC, MY_MAC, 0x0800, ipv4(1, MY_IP, PC_IP, icmp_echo(0, PING_DATA))),
    "udp": ethernet(PC_MAC, MY_MAC, 0x0800, ipv4(17, MY_IP, PC_IP, udp(MY_IP, PC_IP, UDP_PORT, 40000, UDP_DATA))),
    "udpbig": ethernet(PC_MAC, MY_MAC, 0x0800, ipv4(17, MY_IP, PC_IP, udp(MY_IP, PC_IP, UDP_PORT, 40000, UDP_BIG))),
}


def read_frames(path: str) -> list[bytes]:
    """1 クロック 1 行の "pm" から、フレーム (プリアンブルから FCS まで) をバイトの列にして取り出す。"""
    names = {"00": "I", "01": "L", "10": "H"}
    clocks = [names[line.strip()] for line in Path(path).read_text(encoding="ascii").split()]
    symbols = "".join(clocks[i] for i in range(1, len(clocks), CLOCKS_PER_SYMBOL))
    frames = []
    for burst in symbols.replace("I", " ").split():
        if len(burst) < 100:                 # リンクパルス
            continue
        tail = len(burst) - len(burst.rstrip("H"))
        data = burst[:len(burst) - tail + (len(burst) - tail) % 2]
        bits = []
        for i in range(0, len(data), 2):
            pair = data[i:i + 2]
            if pair not in ("LH", "HL"):
                raise SystemExit(f"{i} シンボルめ: {pair} はマンチェスターでない")
            bits.append(1 if pair == "LH" else 0)
        frames.append(bytes(sum(bit << k for k, bit in enumerate(bits[i:i + 8])) for i in range(0, len(bits), 8)))
    return frames


def check(path: str, expected: list[str]) -> None:
    frames = read_frames(path)
    failed = len(frames) != len(expected)
    print(f"{'合った' if not failed else '違う  '}  返ってきたフレームの数: {len(frames)} (期待 {len(expected)})")
    for name, got in zip(expected, frames):
        want = REPLIES[name]
        body, fcs = got[8:-4], got[-4:]
        rows = [
            ("プリアンブルと SFD", got[:8].hex(), "55555555555555d5"),
            (f"中身 {len(want)} バイト (一から組み立てた返事と)", body.hex(), want.hex()),
            ("FCS (zlib.crc32 と)", fcs.hex(), struct.pack("<I", zlib.crc32(body)).hex()),
        ]
        if name != "arp":
            rows.append(("IP ヘッダの検査和 (足し直すと 0)", checksum(body[14:34]), 0))
        if name == "ping":
            rows.append(("ICMP の検査和 (足し直すと 0)", checksum(body[34:]), 0))
        if name.startswith("udp"):
            pseudo = body[26:34] + struct.pack(">BBH", 0, 17, len(body) - 34)
            rows.append(("UDP の検査和 (疑似ヘッダと足し直すと 0)", checksum(pseudo + body[34:]), 0))
        print(f"--- {name} の返事")
        for label, value, target in rows:
            ok = value == target
            failed |= not ok
            shown = value if not isinstance(value, str) or len(value) <= 16 else value[:16] + "…"
            print(f"{'合った' if ok else '違う  '}  {label}: {shown}")
            if not ok:
                print(f"        期待: {target}")
    raise SystemExit(1 if failed else 0)


def main(argv: list[str]) -> None:
    if len(argv) == 3 and argv[1] == "gen":
        for name, frame in FRAMES.items():
            Path(argv[2], f"{name}.hex").write_text("\n".join(f"{byte:02x}" for byte in frame) + "\n", encoding="ascii")
            print(f"{name}.hex: {len(frame)} バイト")
    elif len(argv) >= 4 and argv[1] == "check":
        check(argv[2], argv[3:])
    else:
        raise SystemExit(__doc__)


if __name__ == "__main__":
    main(sys.argv)
