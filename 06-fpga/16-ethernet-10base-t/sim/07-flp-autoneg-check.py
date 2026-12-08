"""16-7 の試験台が書き出した TX+ の立ち上がりの時刻から、FLP バーストを読み下す。

    python3 -I 07-flp-autoneg-check.py pulses.txt

回路 (flp_an) と別の道具で、バーストの間隔・1 か所の間隔・語の中身を確かめる。
"""
import sys
from pathlib import Path

CLOCK_NS = 1e9 / 60e6          # 60 MHz の 1 クロック
SLOT_US = 62.5
GAP_US = 1000.0                # これより長く空いたら次のバースト


def main(argv: list[str]) -> None:
    if len(argv) != 2:
        raise SystemExit(__doc__)
    times = [int(line) * CLOCK_NS / 1000 for line in Path(argv[1]).read_text(encoding="ascii").split()]   # µs
    bursts: list[list[float]] = [[]]
    for previous, now in zip([None] + times[:-1], times):
        if previous is not None and now - previous > GAP_US:
            bursts.append([])
        bursts[-1].append(now)
    words = []
    worst = 0.0
    for burst in bursts:
        if len(burst) == 1:
            words.append(None)                      # リンクパルス
            continue
        word = 0
        clocks = 0
        for now in burst:
            slot = (now - burst[0]) / SLOT_US
            worst = max(worst, abs(slot - round(slot)) * SLOT_US)
            if round(slot) % 2 == 0:
                clocks += 1
            else:
                word |= 1 << (round(slot) // 2)
        if clocks != 17:
            raise SystemExit(f"クロックのパルスが {clocks} 発 (17 のはず)")
        words.append(word)
    periods = [b[0] - a[0] for a, b in zip(bursts, bursts[1:])]
    runs: list[list] = []
    for word in words:
        if runs and runs[-1][0] == word:
            runs[-1][1] += 1
        else:
            runs.append([word, 1])
    print(f"バースト (とリンクパルス) の数: {len(bursts)}")
    print(f"バーストの間隔: {min(periods) / 1000:.3f} 〜 {max(periods) / 1000:.3f} ms")
    print(f"1 か所の間隔 62.5 µs からのずれ: 最大 {worst:.3f} µs")
    for word, count in runs:
        if word is None:
            print(f"  リンクパルス 1 発だけ × {count}")
        else:
            bits = [name for bit, name in ((0, "802.3"), (5, "10BASE-T"), (6, "10BASE-T 全二重"), (14, "Ack")) if word >> bit & 1]
            print(f"  語 0x{word:04x} × {count}  ({'・'.join(bits)})")


if __name__ == "__main__":
    main(sys.argv)
