"""8-36 の表を作る。sim のフォルダで `python3 -I 36-chord-gen.py` と打つ。

声部ごとに 1 本ずつ、8-30 と同じ形 (1 語 = 音の番号 6 ビット + 長さ 6 ビット、000 で終わり) の表を持つ。
  声部 0: 旋律 (33-envelope-songs.hex)
  声部 1: 低音 (36-chord-v1.hex)
  声部 2・3: 内声 (36-chord-v2.hex・36-chord-v3.hex。無ければ空)
これを 1 つの表 (36-chord-songs.hex) に並べ、曲と声部ごとの始めの番地を 36-chord-starts.vh に書く。
空の声部は、表の末尾の 000 を指す (始めから終わっている)。
曲ごとに、各声部の長さ (16 分音符の数の和) が旋律と同じかを確かめる。違えば止まる。
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
NV = 4
NAMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]


def name_of(note: int) -> str:
    if note == 0:
        return "休"
    m = note + 47
    return NAMES[m % 12] + str(m // 12 - 1)


def read_tracks(path: Path) -> dict[int, tuple[str, list[int]]]:
    """// 曲 N の見出しごとに、見出しの行と語の並び (終わりの 000 を含む) を返す"""
    songs: dict[int, tuple[str, list[int]]] = {}
    cur = None
    for line in path.read_text(encoding="utf-8").splitlines():
        m = re.match(r"^// 曲 (\d+)、", line)
        if m:
            cur = int(m.group(1))
            songs[cur] = (line, [])
            continue
        if cur is None:
            continue
        songs[cur][1].extend(int(w, 16) for w in line.split("//")[0].split())
    return songs


def total(words: list[int]) -> int:
    return sum(w & 63 for w in words if w != 0)


def main() -> None:
    melody = read_tracks(HERE / "33-envelope-songs.hex")
    voices = [melody]
    for v in range(1, NV):
        f = HERE / f"36-chord-v{v}.hex"
        voices.append(read_tracks(f) if f.exists() else {})

    out = ["// 8-36 の曲の表。声部ごとの表を並べた物。36-chord-gen.py が 33-envelope-songs.hex と 36-chord-v1〜3.hex から書く",
           "// 1 語 12 ビット: 上の 6 ビットが音の番号 (MIDI - 47、0 = 休み)、下の 6 ビットが長さ (16 分音符の数)。000 で声部の終わり"]
    starts: dict[tuple[int, int], int] = {}
    addr = 0
    for song in sorted(melody):
        want = total(melody[song][1])
        for v in range(NV):
            if song not in voices[v]:
                continue
            head, words = voices[v][song]
            if words[-1] != 0:
                sys.exit(f"曲 {song} 声部 {v}: 終わりの 000 が無い")
            got = total(words)
            if got != want:
                sys.exit(f"曲 {song} 声部 {v}: 長さ {got} (16 分音符) が旋律の {want} と違う")
            starts[(song, v)] = addr
            out.append(f"// 曲 {song} 声部 {v}、番地 0x{addr:03X}〜" + ("" if v else head[head.index(":"):]))
            for i in range(0, len(words), 8):
                chunk = words[i:i + 8]
                names = " ".join(name_of(w >> 6) for w in chunk if w != 0)
                out.append(f"{' '.join(f'{w:03X}' for w in chunk):<40}// {names or '終わり'}")
            addr += len(words)
    empty = addr
    out.append(f"// 空の声部が指す終わり、番地 0x{empty:03X}")
    out.append("000")
    words_total = addr + 1
    if words_total > 2048:
        sys.exit(f"表が 2048 語を超えた ({words_total})")
    (HERE / "36-chord-songs.hex").write_text("\n".join(out) + "\n", encoding="utf-8")

    vh = ["// 8-36 の曲の表の始めの番地。36-chord-gen.py が書く (手で直さない)",
          f"localparam WORDS = {words_total};            // 曲の表の語の数",
          "function [10:0] start_of(input [3:0] song, input [1:0] v);   // 曲 song (0〜14) の声部 v の始めの番地",
          "    case ({song, v})"]
    for song in sorted(melody):
        for v in range(NV):
            a = starts.get((song, v), empty)
            vh.append(f"        {{4'd{song - 1}, 2'd{v}}}: start_of = 11'h{a:03X};")
    vh += [f"        default: start_of = 11'h{empty:03X};", "    endcase", "endfunction"]
    (HERE / "36-chord-starts.vh").write_text("\n".join(vh) + "\n", encoding="utf-8")
    print(f"36-chord-songs.hex: {words_total} 語、声部ごとの曲の数 "
          + " ".join(str(sum(1 for s in melody if (s, v) in starts)) for v in range(NV)))


if __name__ == "__main__":
    main()
