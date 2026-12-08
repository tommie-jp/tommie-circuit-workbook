"""7-1 の本文の数を算術で確かめる (回路は無い)。

使い方: python3 sim/01-rules.py
"""
import math

PPM = 500e-6  # 周波数の許容偏差 (無線設備規則 別表第一号、アマチュア局、4 MHz 超 29.7 MHz 以下)


def dbm(watt):
    return 10 * math.log10(watt / 1e-3)


def main():
    for f in (7.000e6, 7.030e6, 7.100e6):
        print("%.3f MHz の 500 ppm = ±%.0f Hz" % (f / 1e6, f * PPM))
    for p in (0.05, 0.3):
        print(
            "%.2f W = %.1f dBm、上限 +20 %% は %.2f W、帯域外 %.1f dBc、スプリアス領域 %.1f dBc"
            % (p, dbm(p), p * 1.2, dbm(100e-6) - dbm(p), dbm(50e-6) - dbm(p))
        )
    print("25 ボー: 短点 %.0f ms、%.0f WPM" % (1e3 / 25, 1200 / (1e3 / 25)))
    print("0.3 W の連続短点 (デューティ 50 %%) の平均電力 %.2f W、20 mW の %.1f 倍" % (0.3 / 2, 0.15 / 0.02))


if __name__ == "__main__":
    main()
