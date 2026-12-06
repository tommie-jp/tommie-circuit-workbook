#!/usr/bin/env python3
"""フレームバッファの初めの絵 (160 × 120、1 画素 3 ビット = 赤・緑・青) を $readmemh の形で書く。

1 行に 16 進 1 桁 (0〜7)。行の順は番地の順 (左上から右へ、上から下へ)。
使い方: python3 04-framebuffer-image.py > 04-framebuffer-image.hex
"""
W, H = 160, 120
WHITE, YELLOW, CYAN, GREEN, MAGENTA, RED, BLUE, BLACK = 7, 6, 3, 2, 5, 4, 1, 0
BARS = [WHITE, YELLOW, CYAN, GREEN, MAGENTA, RED, BLUE, BLACK]


def pixel(x, y):
    if x in (0, W - 1) or y in (0, H - 1):
        return WHITE                       # 縁の 1 画素の枠 (画面の端まで出ているかを見る)
    if y < 30:
        return BARS[x // 20]               # 上の 30 行は 8 本のカラーバー (1 本 20 画素)
    if (x - 80) ** 2 + (y - 75) ** 2 <= 30 ** 2:
        return RED if x < 80 else GREEN    # 真ん中の円 (左半分が赤、右半分が緑)
    if x == y + 20 or x == 139 - y + 20:
        return YELLOW                      # 斜めの線 2 本 (1 画素の幅)
    if (x // 8 + y // 8) % 2 == 0 and y >= 100:
        return BLUE                        # 下の 20 行は 8 画素の市松
    return BLACK


if __name__ == "__main__":
    for y in range(H):
        for x in range(W):
            print(f"{pixel(x, y):x}")
