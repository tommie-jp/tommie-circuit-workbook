"""10BASE-T の線の波形を、PC で作る・読む。題の回路は使わずに書いた、外の相手 (PC とルータ) の役。使い方は README.md"""
import struct
import zlib
from collections import namedtuple

CLK_HZ = 60_000_000
HALF_BIT = 3                        # 50 ns。1 ビットはこの 2 つ分
TP_IDL = 6 * HALF_BIT               # フレームの終わりの印。1 を 300 ns
MIN_GAP = 576                       # フレームの間は 9.6 us 以上あける
PREAMBLE = b"\x55" * 7 + b"\xd5"
LINK_PULSE = 2 * HALF_BIT           # リンクパルスの幅。100 ns

# raw は宛先 MAC から FCS まで。フレームの形をしていなければ None。start と end は、かたまりの初めと終わりの次のクロック
Frame = namedtuple("Frame", "raw start end")


def with_fcs(body, is_good=True):
    """宛先 MAC から FCS の手前までに FCS を付ける。is_good が偽なら、FCS の最後の 1 ビットを裏返す"""
    fcs = zlib.crc32(body) ^ (0 if is_good else 1 << 31)
    return body + struct.pack("<I", fcs)


def frame_wave(body, speed=1.0, is_good=True):
    """フレーム 1 個を、60 MHz の 1 クロックごとの線の値にする。speed は相手のクロックの速さ (1.01 なら 1 % 速い)"""
    halves = []
    for byte in PREAMBLE + with_fcs(body, is_good):
        for k in range(8):
            bit = byte >> k & 1
            halves += [1 - bit, bit]            # 1 は L→H、0 は H→L
    halves += [1] * (TP_IDL // HALF_BIT)
    total = round(len(halves) * HALF_BIT / speed)
    return [halves[min(int(n * speed / HALF_BIT), len(halves) - 1)] for n in range(total)]


def read_tx(wave):
    """送信の 2 本 (tx_p, tx_m) の列を読む。戻り値は (Frame の列, リンクパルスの数)"""
    found, pulses, n = [], 0, 0
    while n < len(wave):
        if wave[n] == (0, 0):
            n += 1
            continue
        start = n
        while n < len(wave) and wave[n] != (0, 0):
            n += 1
        burst = wave[start:n]
        if burst == [(1, 0)] * LINK_PULSE:
            pulses += 1
        else:
            found.append(Frame(decode(burst), start, n))
    return found, pulses


def decode(burst):
    """かたまり 1 つを FCS までのバイトの列にする。半ビットの長さ・マンチェスターの形・頭と終わりの印が違えば None"""
    bits_len = len(burst) - TP_IDL
    if bits_len <= 0 or bits_len % (16 * HALF_BIT) or set(burst[bits_len:]) != {(1, 0)}:
        return None
    halves = [burst[n:n + HALF_BIT] for n in range(0, bits_len, HALF_BIT)]
    if any(len(set(h)) != 1 or h[0] not in ((1, 0), (0, 1)) for h in halves):
        return None
    levels = [h[0][0] for h in halves]
    if any(a == b for a, b in zip(levels[::2], levels[1::2])):
        return None
    bits = levels[1::2]                         # 後半の値がビットの値
    data = bytes(sum(b << k for k, b in enumerate(bits[n:n + 8])) for n in range(0, len(bits), 8))
    return data[len(PREAMBLE):] if data.startswith(PREAMBLE) else None
