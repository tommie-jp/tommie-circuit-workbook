"""8-29 のレベルメーター (RGB LED 1 個) の色の表 29-level-meter.hex を書く。8-30・8-33〜8-40・15-10 も同じ表を使う。

番号 i (0〜127) は、ピーク |x| (0〜32768) の 2 進の桁 (上の 4 ビット) と、その下の 3 ビット (下の 3 ビット)。
番号 i の大きさは 20 log10((8 + i % 8) / 8 × 2^(i // 8) / 32768) dBFS (約 0.75 dB 刻み)。
色と明るさは、1 個の LED で大きさを見せるメーター (RME の機器など) と、
バーのメーターの色 (OBS・Audacity: 下は緑、-18 dBFS あたりから黄、-6 dBFS より上は赤) にならう。
  -60 dBFS より下: 消す
  -60〜-18 dBFS : 緑。見た目の明るさを dB に比例させる (15 % → 100 %)
  -18〜-6 dBFS  : 緑 → 黄 (赤を足していく)
  -6〜-1 dBFS   : 黄 → 赤 (緑を減らしていく)
  -1 dBFS 以上  : 赤
見た目の明るさ P から WS2812 の値へは、ガンマ 2.2 で直す (値 = MAX × P^2.2)。1 語は {赤 8 ビット, 緑 8 ビット}。
使い方: python3 -I 29-level-meter.py
"""
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
OUT = HERE / "29-level-meter.hex"
N = 128               # 番号の数 (桁 16 × 下の 3 ビット 8)
MAX = 64              # 一番明るいときの値 (255 の 1/4)
GAMMA = 2.2           # 見た目の明るさ → LED の値
OFF_DB, FULL_DB = -60.0, -18.0      # 緑が点き始める所と、一番明るくなる所
YELLOW_DB, RED_DB = -6.0, -1.0      # 黄になる所と、赤になる所
DIM = 0.15            # 点き始めの見た目の明るさ


def db_of(i: int) -> float:
    """番号 i が表すピークの大きさ (dBFS)"""
    return 20 * math.log10((8 + i % 8) / 8 * 2 ** (i // 8) / 32768)


def color_of(db: float) -> tuple[int, int]:
    """大きさ (dBFS) → (赤, 緑) の LED の値"""
    if db < OFF_DB:
        return 0, 0
    bright = min(1.0, DIM + (1 - DIM) * (db - OFF_DB) / (FULL_DB - OFF_DB))
    red = min(1.0, max(0.0, (db - FULL_DB) / (YELLOW_DB - FULL_DB)))
    green = 1.0 - min(1.0, max(0.0, (db - YELLOW_DB) / (RED_DB - YELLOW_DB)))
    level = MAX * bright ** GAMMA

    def led(x: float) -> int:
        return round(level * x ** GAMMA)

    return led(red), led(green)


def main() -> None:
    lines = ["// 8-29 のレベルメーターの色の表。29-level-meter.py が書く (手で直さない)",
             "// 1 語 = {赤 8 ビット, 緑 8 ビット}。番号 = {ピークの 2 進の桁 4 ビット, その下の 3 ビット}"]
    for i in range(N):
        db = db_of(i)
        red, green = color_of(db)
        lines.append(f"{red:02X}{green:02X}   // {i:3d}: {db:6.1f} dBFS")
    OUT.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"{OUT.name}: {N} 語")


if __name__ == "__main__":
    main()
