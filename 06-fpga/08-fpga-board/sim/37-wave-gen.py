"""8-37 の波形の表を作る。sim のフォルダで `python3 -I 37-wave-gen.py` と打つ。

1 周期を 256 語で持つ表を、音色ごとに 1 つ作る。倍音 (基音の整数倍の正弦波) を、決めた強さで足して作る。
表の最大値 (絶対値) を音色ごとの大きさ (既定は PEAK) にそろえる。足した後に線形補間するので、表の語の間も滑らかにつながる。
書く物: 37-wave-tables.hex (音色の番号 × 256 語。1 語 16 ビットの 2 の補数)

倍音の強さは、楽器の音の特徴を大まかにまねた値で、測った物ではない:
  - クラリネット: 管の片方が閉じているので、奇数次の倍音が強い
  - フルート: 基音が強く、倍音は弱い
  - オルガン: パイプオルガンは基音と 2・4 倍 (オクターブ上) が強い。リードオルガンは倍音が多く明るい
  - 笙: 倍音が多く、高い倍音も残る
"""
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
N = 256
PEAK = 3072

# 音色の番号・名前・倍音の強さ (1 次 = 基音から)・表の最大値
TIMBRES = [
    (0, "正弦 (ピアノ風の減衰で使う)", [1.0], PEAK),
    (1, "パイプオルガン", [1.0, 0.6, 0.0, 0.35, 0.0, 0.12, 0.0, 0.15], PEAK),
    (2, "リードオルガン", [1.0, 0.7, 0.55, 0.45, 0.35, 0.3, 0.25, 0.2, 0.15, 0.12], PEAK),
    # 家路で使う。実機で聞いて大きすぎたので、半分 (-6 dB) にした (2026-12-19)
    (3, "クラリネット", [1.0, 0.0, 0.75, 0.0, 0.5, 0.0, 0.3, 0.0, 0.2, 0.0, 0.1], PEAK // 2),
    (4, "フルート", [1.0, 0.25, 0.1, 0.05], PEAK),
    (5, "笙", [1.0, 0.45, 0.6, 0.35, 0.4, 0.25, 0.3, 0.2, 0.2, 0.15, 0.12, 0.1], PEAK),
]


def table(harm: list[float], peak_to: int) -> list[int]:
    raw = [sum(a * math.sin(2 * math.pi * (k + 1) * i / N) for k, a in enumerate(harm)) for i in range(N)]
    peak = max(abs(v) for v in raw)
    return [round(v * peak_to / peak) for v in raw]


def main() -> None:
    lines = ["// 8-37 の波形の表。音色ごとに 1 周期 256 語 (1 語 16 ビットの 2 の補数)。37-wave-gen.py が書く"]
    for num, name, harm, peak_to in TIMBRES:
        lines.append(f"// 音色 {num}: {name}。番地 0x{num * N:03X}〜。倍音の強さ {harm}、最大値 {peak_to}")
        t = table(harm, peak_to)
        for i in range(0, N, 16):
            lines.append(" ".join(f"{v & 0xFFFF:04X}" for v in t[i:i + 16]))
    (HERE / "37-wave-tables.hex").write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
