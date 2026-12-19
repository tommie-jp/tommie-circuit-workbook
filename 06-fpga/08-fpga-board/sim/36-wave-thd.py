"""8-36 の「表の大きさと補間の効き方」の表を計算する。

  python3 -I 36-wave-thd.py

440 Hz の正弦を、24 ビットの位相の足し算 (8-32 の DDS) で正弦の表から引き、基本以外の成分の和と基本の比を dB で出す。
表は最大値 3 072 に丸めた整数。補間は 36-wave-top.v と同じ (語 i + (語 i+1 - 語 i) × 次の 8 ビット ÷ 256 を切り捨て)。
直流 (0 Hz) は数えない。切り捨てで平均が少し負にずれる (-0.18) が、スピーカーからは音として出ないため。
"""
import math

import numpy as np

FS = 46875
FTW = round(440 * (1 << 24) / FS)
N = 1 << 18                                     # 標本の数 (5.6 秒)
AMP = 3072


def table(size: int) -> list[int]:
    return [round(AMP * math.sin(2 * math.pi * i / size)) for i in range(size)]


def render(size: int, interp: bool) -> np.ndarray:
    t = table(size)
    bits = size.bit_length() - 1                # 表の番地のビット数
    out = np.empty(N)
    ph = 0
    for n in range(N):
        i = ph >> (24 - bits)
        if interp:
            frac = (ph >> (16 - bits)) & 255     # 番地の次の 8 ビット
            a, b = t[i], t[(i + 1) % size]
            out[n] = a + (((b - a) * frac) >> 8)
        else:
            out[n] = t[i]
        ph = (ph + FTW) & 0xFFFFFF
    return out


def distortion_db(x: np.ndarray) -> float:
    """基本 (実際の周波数の正弦と余弦) と直流を最小二乗で当てはめて引き、残りの電力と基本の電力の比。
    FFT で窓を掛けると、窓の漏れが -70 dB ほどで残り、256 語・補間ありの値が読めない"""
    f = FTW * FS / (1 << 24)
    n = np.arange(len(x))
    a = np.column_stack([np.sin(2 * np.pi * f * n / FS), np.cos(2 * np.pi * f * n / FS), np.ones(len(x))])
    c, *_ = np.linalg.lstsq(a, x, rcond=None)
    rest = x - a @ c
    fund = (c[0] ** 2 + c[1] ** 2) / 2
    return 10 * math.log10(np.mean(rest ** 2) / fund)


if __name__ == "__main__":
    for size, interp, note in ((64, False, "64 語・補間なし"), (256, False, "256 語・補間なし"), (256, True, "256 語・補間あり")):
        print(f"{note}: {distortion_db(render(size, interp)):.0f} dB")
