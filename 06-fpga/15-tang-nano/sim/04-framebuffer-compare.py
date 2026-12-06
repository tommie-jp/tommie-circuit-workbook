#!/usr/bin/env python3
"""試験が落とした画面 (frame0.txt〜frame2.txt) を、元の絵を 4 倍に引き伸ばしたものと比べる。

試験はリセットの直後の 1 画面を捨てるので、落とした N 枚めの画面には、ペンが打った N 個の白い点が足されているはず。
使い方: python3 04-framebuffer-compare.py <frame*.txt のある所> [1 枚めを書き出す PNG]
"""
import importlib.util
import pathlib
import sys

here = pathlib.Path(__file__).parent
spec = importlib.util.spec_from_file_location("image", here / "04-framebuffer-image.py")
image = importlib.util.module_from_spec(spec)
spec.loader.exec_module(image)

W, H, SCALE = image.W, image.H, 4


def pen_dots(count):
    """ペンが打つ点を順に count 個 (fb_pen と同じ進み方)。"""
    x, y, right, down = 20, 100, True, True
    dots = []
    for _ in range(count):
        dots.append((x, y))
        if right:
            x, right = (W - 2, False) if x == W - 1 else (x + 1, True)
        else:
            x, right = (1, True) if x == 0 else (x - 1, False)
        if down:
            y, down = (H - 2, False) if y == H - 1 else (y + 1, True)
        else:
            y, down = (1, True) if y == 0 else (y - 1, False)
    return dots


def main():
    where = pathlib.Path(sys.argv[1])
    base = [[image.pixel(x, y) for x in range(W)] for y in range(H)]
    for number in range(3):
        want = [row[:] for row in base]
        for x, y in pen_dots(number + 1):
            want[y][x] = 7
        rows = (where / f"frame{number}.txt").read_text().split()
        assert len(rows) == H * SCALE and all(len(row) == W * SCALE for row in rows), "画面の大きさが違う"
        bad = sum(
            rows[sy][sx] != str(want[sy // SCALE][sx // SCALE])
            for sy in range(H * SCALE)
            for sx in range(W * SCALE)
        )
        changed = sum(
            rows[sy][sx] != str(base[sy // SCALE][sx // SCALE])
            for sy in range(H * SCALE)
            for sx in range(W * SCALE)
        )
        print(f"{number + 1} 枚め: 食い違い {bad} 画素 / {W * SCALE * H * SCALE}、初めの絵と違う画素 {changed}")
        if number == 0 and len(sys.argv) > 2:
            from PIL import Image

            picture = Image.new("RGB", (W * SCALE, H * SCALE))
            picture.putdata(
                [
                    (255 * (int(c) >> 2 & 1), 255 * (int(c) >> 1 & 1), 255 * (int(c) & 1)) if c.isdigit() else (128, 128, 128)
                    for row in rows
                    for c in row
                ]
            )
            picture.save(sys.argv[2], optimize=True)


if __name__ == "__main__":
    main()
