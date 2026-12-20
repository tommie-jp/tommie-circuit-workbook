"""8-40 の表を作る。sim のフォルダで `python3 -I 40-grand-gen.py` と打つ。

声部は 8 つ。表の形は 8-36 と同じ (1 語 = 音の番号 6 ビット + 長さ 6 ビット、000 で終わり)。
  - 曲 2 (歓喜の歌) 以外: 8-36 と同じ。声部 0 = 旋律、1 = 低音、2・3 = 内声、4〜7 = 空
  - 曲 2: 下の JOY に書いた 8 声。声部 4・5 は旋律 (声部 0) の表を、声部 6 は低音 (声部 1) の表を指す (SHARE)。
    同じ表をオクターブ上・下で鳴らすのは回路の stop_of (音栓) で、表には写さない
書く物: 40-grand-songs.hex (曲の表) と 40-grand-starts.vh (曲と声部ごとの始めの番地)
確かめる物: JOY の小節がどれも 16 分音符 16 個であること。どの曲も、各声部の長さの和が旋律と同じであること
"""
import importlib.util
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location("chord_gen", HERE / "36-chord-gen.py")
chord_gen = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(chord_gen)
read_tracks, total, name_of = chord_gen.read_tracks, chord_gen.total, chord_gen.name_of

NV = 8
JOY_SONG = 2
BAR = 16                                   # 1 小節の 16 分音符の数 (4 分の 4 拍子)
NAMES = {"C": 0, "C#": 1, "D": 2, "D#": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "G#": 8, "A": 9, "A#": 10, "B": 11}

# 歓喜の歌の伴奏。1 小節を | で区切り、音を「音名:16 分音符の数」で書く。旋律 (声部 0) は 33-envelope-songs.hex のまま。
# 和音 (半小節ごと): C C5 | G7 G | C C | C/G G | C C5 | G7 G | C C | G7 C | G C | G7 C | G C-G | Am-D7 G7 | 5〜8 小節と同じ。
# C5 は 3 度 (E) を抜いた C、G は 7 度 (F) を抜いた G。旋律の経過音 (1 小節めの F4・2 小節めの E4) と半音でぶつからないようにした
JOY = {
    # 声部 1: 低音。根音だけでなく、転回形 (C/E・G7/F・D7/F#) を混ぜて順に動く線にした。声部 6 がこれを 1 オクターブ下で重ねる
    1: """C3:16 | G3:16 | E3:8 C3:8 | G3:16 |
          C3:16 | G3:16 | E3:8 C3:8 | G3:8 C3:8 |
          G3:8 E3:8 | F3:8 E3:8 | G3:8 E3:4 D3:4 | A3:4 F#3:4 G3:8 |
          C3:16 | G3:16 | E3:8 C3:8 | G3:8 C3:8""",
    # 声部 2: 上の内声。伸ばす。導音 (B3) は C4 へ進める
    2: """C4:16 | D4:16 | C4:16 | C4:8 B3:8 |
          C4:16 | D4:16 | C4:16 | B3:8 C4:8 |
          B3:8 C4:8 | B3:8 C4:8 | B3:8 C4:4 B3:4 | C4:8 B3:8 |
          C4:16 | D4:16 | C4:16 | B3:8 C4:8""",
    # 声部 3: 下の内声。伸ばす。G7 の 7 度 (F3) は E3 へ下りる
    3: """G3:16 | B3:16 | G3:16 | G3:16 |
          G3:16 | B3:16 | G3:16 | F3:8 E3:8 |
          G3:16 | G3:16 | G3:16 | E3:4 D3:4 F3:8 |
          E3:8 G3:8 | B3:16 | G3:16 | F3:8 E3:8""",
    # 声部 7: 分散和音 (8 分音符で 低・高・中・高)。和音の音だけで作るので、旋律とぶつからない
    7: """G3:2 E4:2 C4:2 E4:2 G3:2 C4:2 G3:2 C4:2 | F3:2 D4:2 B3:2 D4:2 G3:2 D4:2 B3:2 D4:2 |
          G3:2 E4:2 C4:2 E4:2 G3:2 E4:2 C4:2 E4:2 | G3:2 E4:2 C4:2 E4:2 G3:2 D4:2 B3:2 D4:2 |
          G3:2 E4:2 C4:2 E4:2 G3:2 C4:2 G3:2 C4:2 | F3:2 D4:2 B3:2 D4:2 G3:2 D4:2 B3:2 D4:2 |
          G3:2 E4:2 C4:2 E4:2 G3:2 E4:2 C4:2 E4:2 | F3:2 D4:2 B3:2 D4:2 G3:2 E4:2 C4:2 E4:2 |
          G3:2 D4:2 B3:2 D4:2 G3:2 E4:2 C4:2 E4:2 | F3:2 D4:2 B3:2 D4:2 G3:2 E4:2 C4:2 E4:2 |
          G3:2 D4:2 B3:2 D4:2 G3:2 E4:2 B3:2 D4:2 | A3:2 E4:2 F#3:2 C4:2 F3:2 D4:2 B3:2 D4:2 |
          G3:2 E4:2 C4:2 E4:2 G3:2 C4:2 G3:2 C4:2 | F3:2 D4:2 B3:2 D4:2 G3:2 D4:2 B3:2 D4:2 |
          G3:2 E4:2 C4:2 E4:2 G3:2 E4:2 C4:2 E4:2 | F3:2 D4:2 B3:2 D4:2 G3:2 E4:2 C4:2 E4:2""",
}
SHARE = {4: 0, 5: 0, 6: 1}                 # 曲 2 で、声部 → 同じ表を使う声部 (4 = 旋律の 4 フィート、5 = 2 フィート、6 = 低音の 16 フィート)
WHAT = {1: "低音", 2: "上の内声", 3: "下の内声", 7: "分散和音"}


def note_of(name: str) -> int:
    """音名 (C3・F#3 など) → 音の番号 (MIDI - 47)"""
    m = re.fullmatch(r"([A-G]#?)(\d)", name)
    if not m:
        sys.exit(f"音名が読めない: {name}")
    n = NAMES[m.group(1)] + 12 * (int(m.group(2)) + 1) - 47
    if not 1 <= n <= 63:
        sys.exit(f"音の番号の外: {name} ({n})")
    return n


def joy_words(v: int, score: str) -> list[int]:
    words = []
    for i, bar in enumerate(score.split("|"), start=1):
        notes = []
        for tok in bar.split():
            name, sep, d = tok.partition(":")
            if not sep or not d.isdigit() or not 1 <= int(d) <= 63:
                sys.exit(f"歓喜の歌 声部 {v} の {i} 小節め: 「{tok}」が読めない (音名:長さ、長さは 1〜63)")
            notes.append((name, d))
        length = sum(int(d) for _, d in notes)
        if length != BAR:
            sys.exit(f"歓喜の歌 声部 {v} の {i} 小節め: 16 分音符 {length} 個 ({BAR} 個のはず)")
        words += [note_of(n) << 6 | int(d) for n, d in notes]
    return words + [0]


def main() -> None:
    melody = read_tracks(HERE / "33-envelope-songs.hex")
    voices: list[dict[int, tuple[str, list[int]]]] = [melody]
    for v in range(1, NV):
        f = HERE / f"36-chord-v{v}.hex"
        voices.append(read_tracks(f) if f.exists() else {})
    head = melody[JOY_SONG][0]
    for v in range(1, NV):
        voices[v].pop(JOY_SONG, None)
        if v in JOY:
            voices[v][JOY_SONG] = (head, joy_words(v, JOY[v]))

    out = ["// 8-40 の曲の表。40-grand-gen.py が 33-envelope-songs.hex・36-chord-v1〜7.hex (あるものだけ) と、スクリプトの中の歓喜の歌の伴奏から書く",
           "// 1 語 12 ビット: 上の 6 ビットが音の番号 (MIDI - 47、0 = 休み)、下の 6 ビットが長さ (16 分音符の数)。000 で声部の終わり"]
    starts: dict[tuple[int, int], int] = {}
    addr = 0
    for song in sorted(melody):
        want = total(melody[song][1])
        for v in range(NV):
            if song not in voices[v]:
                continue
            words = voices[v][song][1]
            if words[-1] != 0:
                sys.exit(f"曲 {song} 声部 {v}: 終わりの 000 が無い")
            if total(words) != want:
                sys.exit(f"曲 {song} 声部 {v}: 長さ {total(words)} (16 分音符) が旋律の {want} と違う")
            starts[(song, v)] = addr
            title = melody[song][0]
            what = title[title.index(":"):] if v == 0 else f" ({WHAT[v]})" if song == JOY_SONG else ""
            out.append(f"// 曲 {song} 声部 {v}、番地 0x{addr:03X}〜{what}")
            for i in range(0, len(words), 8):
                chunk = words[i:i + 8]
                names = " ".join(name_of(w >> 6) for w in chunk if w != 0)
                out.append(f"{' '.join(f'{w:03X}' for w in chunk):<40}// {names or '終わり'}")
            addr += len(words)
        if song == JOY_SONG:
            for v, src in SHARE.items():
                starts[(song, v)] = starts[(song, src)]
    empty = addr
    out.append(f"// 空の声部が指す終わり、番地 0x{empty:03X}")
    out.append("000")
    words_total = addr + 1
    if words_total > 2048:
        sys.exit(f"表が 2048 語を超えた ({words_total})")
    (HERE / "40-grand-songs.hex").write_text("\n".join(out) + "\n", encoding="utf-8")

    vh = ["// 8-40 の曲の表の始めの番地。40-grand-gen.py が書く (手で直さない)",
          f"localparam WORDS = {words_total};            // 曲の表の語の数",
          "function [10:0] start_of(input [3:0] song, input [2:0] v);   // 曲 song (0〜14) の声部 v の始めの番地",
          "    case ({song, v})"]
    for song in sorted(melody):
        for v in range(NV):
            if (song, v) in starts:
                vh.append(f"        {{4'd{song - 1}, 3'd{v}}}: start_of = 11'h{starts[(song, v)]:03X};")
    vh += [f"        default: start_of = 11'h{empty:03X};   // 空の声部", "    endcase", "endfunction"]
    (HERE / "40-grand-starts.vh").write_text("\n".join(vh) + "\n", encoding="utf-8")
    print(f"40-grand-songs.hex: {words_total} 語、声部ごとの曲の数 "
          + " ".join(str(sum(1 for s in melody if (s, v) in starts)) for v in range(NV)))


if __name__ == "__main__":
    main()
