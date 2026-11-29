#!/usr/bin/env python3
"""nextpnr の配置の結果 (pnr.json) を読み、FPGA のタイルの升目に字で描く。

    python3 21-placement-map.py pnr.json

字: 3 = 3 MHz の分周 (d3m)、1 = 1 MHz (d1m)、k = 100 kHz (d100k)、
    * = 2 つ以上のまとまりが同じタイル、P = ピン (IBUF・OBUF)、. = 何も置いていないタイル。
X が横 (左が 0)、Y が縦 (上が 0)。nextpnr の座標のまま描く。
"""
import json
import re
import sys

GROUPS = (("d3m.", "3"), ("d1m.", "1"), ("d100k.", "k"))


def tiles_of(path):
    """(x, y) → 字 の辞書と、升目の大きさを返す。"""
    module = next(iter(json.load(open(path))["modules"].values()))
    marks = {}
    for name, cell in module["cells"].items():
        m = re.match(r"X(\d+)Y(\d+)/", cell["attributes"].get("NEXTPNR_BEL", ""))
        if not m:
            continue
        xy = (int(m[1]), int(m[2]))
        if cell["type"] in ("IBUF", "OBUF"):
            marks[xy] = "P"
            continue
        for prefix, ch in GROUPS:
            if name.startswith(prefix):
                old = marks.get(xy)
                marks[xy] = ch if old in (None, ch) else ("P" if old == "P" else "*")
    return marks


def main(path):
    marks = tiles_of(path)
    width = 47     # GW1N-9C の X は 0〜46 (nextpnr の座標)
    height = 29    # Y は 0〜28
    print("     " + "".join(str(x // 10) if x % 10 == 0 else " " for x in range(width)))
    print("     " + "".join(str(x % 10) for x in range(width)))
    for y in range(height):
        print(f"Y{y:<3} " + "".join(marks.get((x, y), ".") for x in range(width)))
    counts = {ch: sum(1 for v in marks.values() if v == ch) for _, ch in GROUPS}
    print("タイルの数:", " ".join(f"{ch}={n}" for ch, n in counts.items()),
          "*=" + str(sum(1 for v in marks.values() if v == "*")))


if __name__ == "__main__":
    main(sys.argv[1])
