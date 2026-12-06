#!/usr/bin/env python3
"""試験が落とした 1 画面 (frame.txt、1 行に RGB565 の 16 進 4 桁) を、同じ絵を Python で作ったものと比べる。

使い方: python3 05-rgb-lcd-compare.py <frame.txt> [書き出す PNG]
"""
import sys

W, H = 480, 272


def pixel(x, y):
    """見える所の中の位置 (x 0〜479、y 0〜271) の色を (赤 5 ビット, 緑 6 ビット, 青 5 ビット) で返す。"""
    if x in (0, W - 1) or y in (0, H - 1):
        return (31, 63, 31)
    ramp5, ramp6 = x // 16, x // 8
    if y < 68:
        return (ramp5, 0, 0)
    if y < 136:
        return (0, ramp6, 0)
    if y < 204:
        return (0, 0, ramp5)
    return (ramp5, ramp6, ramp5)


def main():
    words = [int(line, 16) for line in open(sys.argv[1]).read().split()]
    assert len(words) == W * H, f"画素の数が違う: {len(words)}"
    got = [(w >> 11, w >> 5 & 63, w & 31) for w in words]
    bad = sum(got[y * W + x] != pixel(x, y) for y in range(H) for x in range(W))
    print(f"食い違い {bad} 画素 / {W * H}")
    print(f"赤の段 {len({p[0] for p in got})}、緑の段 {len({p[1] for p in got})}、青の段 {len({p[2] for p in got})}")
    if len(sys.argv) > 2:
        from PIL import Image

        picture = Image.new("RGB", (W, H))
        # 5 ビットと 6 ビットを 8 ビットに広げる (上のビットを下にくり返す)
        picture.putdata([(r << 3 | r >> 2, g << 2 | g >> 4, b << 3 | b >> 2) for r, g, b in got])
        picture.save(sys.argv[2], optimize=True)


if __name__ == "__main__":
    main()
