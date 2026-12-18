"""8-37 の遅延の表を作る。sim のフォルダで `python3 -I 37-ks-gen.py` と打つ。

Karplus-Strong の輪の 1 周の長さ P = 46 875 ÷ f (標本) を、音の番号ごとに持つ。
P は整数にならないので、整数の部分 L と端数 a (1/256 単位) に分けて、Lfix = round(P × 256) を書く。
輪は y[n] = g × ((1 - a) x[n-L] + a x[n-L-1]) で、遅れは L + a 標本になる (低い周波数で)。
書く物: 37-ks-delay.hex (64 語。番地 = 音の番号、値 = Lfix の 17 ビット)
"""
from pathlib import Path

HERE = Path(__file__).resolve().parent
FS = 46875
NAMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]


def main() -> None:
    lines = ["// 8-37 の遅延の表。番地 = 音の番号 (MIDI - 47)、値 = round(46 875 ÷ f × 256)。37-ks-gen.py が書く"]
    for n in range(64):
        if n == 0:
            lines.append("06400  //  0 休み (使わない。100 標本)")
            continue
        m = n + 47
        f = 440.0 * 2 ** ((m - 69) / 12)
        p = FS / f
        lfix = round(p * 256)
        if lfix >> 8 > 510:
            raise SystemExit(f"音の番号 {n}: 遅延 {p:.1f} 標本が 511 を超える")
        lines.append(f"{lfix:05X}  // {n:2d} {NAMES[m % 12]}{m // 12 - 1} {f:8.2f} Hz、{p:7.2f} 標本")
    (HERE / "37-ks-delay.hex").write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
