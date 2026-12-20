"""8-39 の正弦の表を作る。sim のフォルダで `python3 -I 39-fm-gen.py` と打つ。

FM の変調波と搬送波の両方に使う、1 周期 1024 語の正弦の表。値は round(32 767 × sin(2π i / 1024))。
補間はしない (FM は倍音の多い音を作るので、表の粗さ (-55 dB ほど) は聞こえにくい)。
書く物: 39-fm-sine.hex (1024 語。1 語 16 ビットの 2 の補数)
"""
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
N = 1024


def main() -> None:
    lines = ["// 8-39 の正弦の表。1 周期 1024 語、値は round(32767 × sin(2π i / 1024))。39-fm-gen.py が書く"]
    vals = [round(32767 * math.sin(2 * math.pi * i / N)) for i in range(N)]
    for i in range(0, N, 16):
        lines.append(" ".join(f"{v & 0xFFFF:04X}" for v in vals[i:i + 16]))
    (HERE / "39-fm-sine.hex").write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
