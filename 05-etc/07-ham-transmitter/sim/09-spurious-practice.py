"""7-9 の表の数を算術で確かめる (回路の解析は 03-nanovna 6-17 の LPF だけ)。

使い方: python3 sim/09-spurious-practice.py
"""
import math

CARRIER_DBM = 25.0  # 送信機に見立てた搬送波 (EXT GAIN を入れた後の読み)
F0 = 7.1e6
R0 = 50.0
ESR = 0.43  # 6-17 のコイルの直列抵抗 (Q 150)


def dbm(watt):
    return 10 * math.log10(watt / 1e-3)


def lpf_s21_db(freq):
    """6-17 の 5 次ローパス (470p - 1.444u - 820p - 1.444u - 470p) の S21。"""
    w = 2 * math.pi * freq
    m = [[1, 0], [0, 1]]

    def mul(a, b):
        return [
            [a[0][0] * b[0][0] + a[0][1] * b[1][0], a[0][0] * b[0][1] + a[0][1] * b[1][1]],
            [a[1][0] * b[0][0] + a[1][1] * b[1][0], a[1][0] * b[0][1] + a[1][1] * b[1][1]],
        ]

    def shunt(c):
        return [[1, 0], [1j * w * c, 1]]

    def series(ind):
        return [[1, ESR + 1j * w * ind], [0, 1]]

    for stage in (shunt(470e-12), series(1.444e-6), shunt(820e-12), series(1.444e-6), shunt(470e-12)):
        m = mul(m, stage)
    a, b, c, d = m[0][0], m[0][1], m[1][0], m[1][1]
    return 20 * math.log10(abs(2 / (a + b / R0 + c * R0 + d)))


def main():
    print("許容値 (1 W 以下): 帯域外 %.1f dBm / スプリアス領域 %.1f dBm" % (dbm(100e-6), dbm(50e-6)))
    print("搬送波 %.1f dBm = %.3f W" % (CARRIER_DBM, 1e-3 * 10 ** (CARRIER_DBM / 10)))
    print("dBc に直すと 帯域外 %.1f / スプリアス領域 %.1f" % (dbm(100e-6) - CARRIER_DBM, dbm(50e-6) - CARRIER_DBM))
    v_in = 1.0 * R0 / (1000 + R0)  # AD3 の W1 1 V を 1 kΩ で落とした振幅
    print("AD3: %.1f mV(p) = %.1f dBm" % (v_in * 1e3, dbm((v_in / math.sqrt(2)) ** 2 / R0)))
    print("25 ボー: 短点 %.0f ms、周期 %.0f ms、%.1f Hz、%.0f WPM" % (1e3 / 25, 2e3 / 25, 25 / 2, 1200 / (1e3 / 25)))
    loss0 = lpf_s21_db(F0)
    print("n  f[MHz]  方形波[dBc]  LPF[dB]  LPF の後[dBc]  [dBm]")
    for n in (3, 5, 7):
        sq = 20 * math.log10(1 / n)
        att = lpf_s21_db(n * F0)
        after = sq + att - loss0
        print("%d  %5.1f  %7.2f  %7.2f  %8.2f  %7.2f / LPF 無し %.2f" % (n, n * F0 / 1e6, sq, att, after, CARRIER_DBM + after, CARRIER_DBM + sq))
    n = 111  # 図4 の右端 (800 MHz) に入る一番高い奇数次
    print("方形波の %d 倍 %.1f MHz: %.2f dBm (許容値 -13 dBm まで %.1f dB)"
          % (n, n * F0 / 1e6, CARRIER_DBM + 20 * math.log10(1 / n), -13 - (CARRIER_DBM + 20 * math.log10(1 / n))))
    for name, rbw, atten, ext in (("図1", 1e3, 10, 45), ("図2", 200, 10, 45), ("図3", 10e3, 10, 45), ("図4", 100e3, 0, 54)):
        print("%s のフロア %.1f dBm" % (name, -102 + 10 * math.log10(rbw / 30e3) + atten + ext))
    fs = 125e6
    for f in (fs - F0, fs + F0):
        x = math.pi * f / fs
        print("DAC の像 %.1f MHz: sinc で %.1f dB" % (f / 1e6, 20 * math.log10(abs(math.sin(x) / x))))


if __name__ == "__main__":
    main()
