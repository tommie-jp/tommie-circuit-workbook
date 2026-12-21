"""8-40 の表を作る。sim のフォルダで `python3 -I 40-grand-gen.py` と打つ。

声部は 8 つ。表の形は 8-36 と同じ (1 語 = 音の番号 6 ビット + 長さ 6 ビット、000 で終わり)。
  - 15 曲とも 8 声: 0 = 旋律、1 = 低音、2・3 = 内声、4・5 = 旋律の 4・2 フィート、6 = 低音の 16 フィート、7 = 分散和音
  - 声部 4・5 は旋律 (声部 0) の表を、声部 6 は低音 (声部 1) の表を指す (SHARE)。
    同じ表をオクターブ上・下で鳴らすのは回路の stop_by_v (音栓) で、表には写さない
  - 曲 2 (歓喜の歌): 低音・内声・分散和音は下の JOY に手で書いた
  - ほかの 14 曲: 低音は 8-36 の表。内声と分散和音は、旋律と低音から窓ごとに読んだ和音で作る (accompany)。
    カノンの声部 2 は 8-36 のカノンの声部のまま (KEEP)。`--chords` を付けると、読んだ和音を曲ごとに出す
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


# ---- 歓喜の歌のほかの曲: 旋律と低音から和音を読み、内声・分散和音を作る ----
# 曲ごとの和音を見る窓 (16 分音符の数) と、最初の窓の長さ (弱起の分。0 なら窓と同じ)
WINDOW = {1: (8, 0), 3: (6, 2), 4: (6, 2), 5: (12, 0), 6: (4, 0), 7: (8, 4), 8: (8, 0), 9: (8, 0),
          10: (8, 0), 11: (8, 0), 12: (12, 0), 13: (8, 0), 14: (8, 0), 15: (4, 0)}
KEEP = {6: {2}}                            # 曲 6 (カノン) の声部 2 は 8-36 のカノンの声部。そのまま使う
QUALITY = {"": (0, 4, 7), "m": (0, 3, 7), "7": (0, 4, 7, 10), "dim": (0, 3, 6)}
LOW_INNER, LOW_ARP, TOP = 53, 55, 76       # 内声の下の端 (F3)・分散和音の下の端 (G3)・伴奏の上の端 (E5)。MIDI の番号


def timeline(words: list[int]) -> list[tuple[int, int, int]]:
    """表の語 → (始まり, 終わり, MIDI の番号。休みは 0) の並び。時刻は 16 分音符の数"""
    out, t = [], 0
    for w in words:
        if w == 0:
            break
        n, d = w >> 6, w & 63
        out.append((t, t + d, n + 47 if n else 0))
        t += d
    return out


def windows(length: int, size: int, first: int) -> list[tuple[int, int]]:
    edges = [0] + list(range(first or size, length, size)) + [length]
    return [(a, b) for a, b in zip(edges, edges[1:]) if b > a]


def scale_of(notes: list[tuple[int, int, int]]) -> set[int]:
    """曲で長く鳴る音名 7 つまで (調の音階の代わり)。鳴らない音名は入れない (さくらさくらの音階には C# が無い)"""
    dur = [0] * 12
    for a, b, m in notes:
        if m:
            dur[m % 12] += b - a
    return {pc for pc in sorted(range(12), key=lambda pc: -dur[pc])[:7] if dur[pc] > 0}


def chord_of(mel, bass, a, b, scale):
    """窓 [a, b) の和音 (根音, 種類, 低音の音名)。低音が休みなら None"""
    w = [0.0] * 12
    for line, k in ((mel, 1.0), (bass, 1.5)):
        for s, e, m in line:
            ov = min(b, e) - max(a, s)
            if m and ov > 0:
                w[m % 12] += ov * k * (1.5 if s == a else 1.0)
    low = [m for s, e, m in bass if m and s < b and e > a]
    if not low:
        return None
    bpc = low[0] % 12
    total = sum(w)
    best = None
    for root in range(12):
        for q, iv in QUALITY.items():
            pcs = {(root + i) % 12 for i in iv}
            if bpc not in pcs:
                continue
            score = sum(w[p] for p in pcs) - 1.2 * sum(w[p] for p in range(12) if p not in pcs)
            score -= 0.4 * total * len(pcs - scale) + (0.15 * total if q in ("7", "dim") else 0)
            score += 0.3 * total if root == bpc else 0
            if best is None or score > best[0]:
                best = (score, root, q)
    return best[1], best[2], bpc


def pick(pc: int, lo: int, hi: int, prev: int) -> int:
    """音名 pc の、[lo, hi] にあって prev にいちばん近い高さ。無ければ hi の下で最も近い高さ"""
    cands = [m for m in range(lo, hi + 1) if m % 12 == pc]
    if not cands:
        cands = [m for m in range(48, hi + 1) if m % 12 == pc] or [pc + 60]
    return min(cands, key=lambda m: (abs(m - prev), -m))


def words_of(notes: list[tuple[int, int]]) -> list[int]:
    """(MIDI の番号, 長さ) の並び → 表の語。同じ高さが続けば 1 つにまとめ、63 を超える長さは分ける"""
    merged: list[list[int]] = []
    for m, d in notes:
        if merged and merged[-1][0] == m:
            merged[-1][1] += d
        else:
            merged.append([m, d])
    out = []
    for m, d in merged:
        while d > 0:
            k = min(d, 63)
            out.append(((m - 47) if m else 0) << 6 | k)
            d -= k
    return out + [0]


def accompany(song: int, mel_words: list[int], bass_words: list[int]) -> dict[int, list[int]]:
    """内声 (声部 2・3。KEEP の声部は除く) と分散和音 (声部 7) の表を作る"""
    mel, bass = timeline(mel_words), timeline(bass_words)
    length = mel[-1][1]
    scale = scale_of(mel + bass)
    size, first = WINDOW[song]
    inner = [v for v in (2, 3) if v not in KEEP.get(song, set())]
    parts: dict[int, list[tuple[int, int]]] = {v: [] for v in inner + [7]}
    prev = {2: 67, 3: 62}                  # 内声の始めの目安 (G4・D4)
    chords = []
    wins = windows(length, size, first)
    for i, (a, b) in enumerate(wins):
        c = chord_of(mel, bass, a, b, scale)
        chords.append(c)
        if c is None:
            for v in parts:
                parts[v].append((0, b - a))
            continue
        root, q, bpc = c
        pcs = [(root + x) % 12 for x in QUALITY[q]]
        others = [p for p in pcs if p != bpc] if q != "7" else [(root + 4) % 12, (root + 10) % 12]
        top = min([m for s, e, m in mel if m and s < b and e > a] + [TOP + 1]) - 1
        top = min(top, TOP)
        for v, p in zip(inner, others[-len(inner):] if len(inner) == 1 else others[:2]):
            m = pick(p, LOW_INNER, top, prev[v])
            prev[v] = m
            parts[v].append((m, b - a))
        if len(inner) == 2 and parts[2][-1][0] < parts[3][-1][0]:
            parts[2][-1], parts[3][-1] = parts[3][-1], parts[2][-1]
            prev[2], prev[3] = parts[2][-1][0], parts[3][-1][0]
        lo = pick(root, LOW_ARP, LOW_ARP + 11, LOW_ARP)
        tones = sorted({pick(p, lo, lo + 12, lo + 6) for p in pcs if p != root} | {lo})
        mid, high = tones[len(tones) // 2], tones[-1]
        if i == len(wins) - 1:             # 最後の窓は分散させず、低い音を伸ばす
            parts[7].append((lo, b - a))
            continue
        pattern, t = [lo, high, mid, high], 0
        while t < b - a:
            d = min(2, b - a - t)
            parts[7].append((pattern[(t // 2) % 4], d))
            t += d
    return {v: words_of(n) for v, n in parts.items()}, chords


CHORD_NAMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]


def chord_text(chords) -> str:
    out = []
    for c in chords:
        if c is None:
            out.append("-")
        else:
            root, q, bpc = c
            name = CHORD_NAMES[root] + q
            out.append(name if bpc == root else f"{name}/{CHORD_NAMES[bpc]}")
    merged = [x for i, x in enumerate(out) if i == 0 or x != out[i - 1]]
    return " ".join(merged)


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
    for song in sorted(melody):
        if song == JOY_SONG:
            continue
        parts, chords = accompany(song, melody[song][1], voices[1][song][1])
        for v, words in parts.items():
            voices[v][song] = (melody[song][0], words)
        if "--chords" in sys.argv:
            print(f"曲 {song}: {chord_text(chords)}")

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
            what = title[title.index(":"):] if v == 0 else f" ({WHAT[v]})" if v in WHAT else ""
            out.append(f"// 曲 {song} 声部 {v}、番地 0x{addr:03X}〜{what}")
            for i in range(0, len(words), 8):
                chunk = words[i:i + 8]
                names = " ".join(name_of(w >> 6) for w in chunk if w != 0)
                out.append(f"{' '.join(f'{w:03X}' for w in chunk):<40}// {names or '終わり'}")
            addr += len(words)
        for v, src in SHARE.items():
            starts[(song, v)] = starts[(song, src)]
    empty = addr
    out.append(f"// 空の声部が指す終わり、番地 0x{empty:03X}")
    out.append("000")
    words_total = addr + 1
    if words_total > 4096:
        sys.exit(f"表が 4096 語を超えた ({words_total})")
    (HERE / "40-grand-songs.hex").write_text("\n".join(out) + "\n", encoding="utf-8")

    vh = ["// 8-40 の曲の表の始めの番地。40-grand-gen.py が書く (手で直さない)",
          f"localparam WORDS = {words_total};            // 曲の表の語の数",
          "function [11:0] start_of(input [3:0] song, input [2:0] v);   // 曲 song (0〜14) の声部 v の始めの番地",
          "    case ({song, v})"]
    for song in sorted(melody):
        for v in range(NV):
            if (song, v) in starts:
                vh.append(f"        {{4'd{song - 1}, 3'd{v}}}: start_of = 12'h{starts[(song, v)]:03X};")
    vh += [f"        default: start_of = 12'h{empty:03X};   // 空の声部", "    endcase", "endfunction"]
    (HERE / "40-grand-starts.vh").write_text("\n".join(vh) + "\n", encoding="utf-8")
    print(f"40-grand-songs.hex: {words_total} 語、声部ごとの曲の数 "
          + " ".join(str(sum(1 for s in melody if (s, v) in starts)) for v in range(NV)))


if __name__ == "__main__":
    main()
