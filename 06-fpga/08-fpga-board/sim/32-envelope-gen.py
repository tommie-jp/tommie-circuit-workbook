"""8-32 の表を作る。sim のフォルダで `python3 -I 32-envelope-gen.py` と打つ。

- 32-envelope-songs.hex: 8-30 の曲の表 (30-melody-songs.hex) を、8-30 が下げた分だけ上げて元の調に戻した物
- 32-envelope-ftw.hex: 音の番号 (MIDI の番号 - 47) から、標本ごとに位相に足す刻み (FTW) を引く表 (64 語)

8-30 は矩形波の半周期を標本の整数に丸めたので、丸めのずれが大きい音を避けて調を下げた。
8-32 は位相の足し算 (DDS) で高さを作り、ずれが 1 セント未満になるので、楽譜の調に戻す。
"""
import math
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
FS = 46875                      # 標本の速さ (27 MHz ÷ 18 ÷ 32)
PHASE_BITS = 24
NOTE_OFFSET = 47                # 音の番号 = MIDI の番号 - 47

# 8-30 が楽譜から下げた半音の数 (曲の表の見出しの「楽譜 … から -N 半音」と同じ)
SHIFT = [0, 0, 9, 7, 9, 9, 14, 3, 0, 2, 2, 0, 2, 0, 5]


def ftw_of(note: int) -> int:
    """音の番号の FTW。0 (休み) は 0"""
    if note == 0:
        return 0
    f = 440.0 * 2.0 ** ((note + NOTE_OFFSET - 69) / 12.0)
    return round(f * 2 ** PHASE_BITS / FS)


def transpose_songs(src: Path) -> list[str]:
    out = []
    song = -1
    header = re.compile(r"^// 曲 (\d+)、")
    shift_note = re.compile(r"から -(\d+) 半音")
    for line in src.read_text(encoding="utf-8").splitlines():
        m = header.match(line)
        if m:
            song = int(m.group(1)) - 1
            if shift_note.search(line) is None and SHIFT[song] != 0:
                sys.exit(f"曲 {song + 1} の見出しに下げた半音が無い: {line}")
            m2 = shift_note.search(line)
            if m2 and int(m2.group(1)) != SHIFT[song]:
                sys.exit(f"曲 {song + 1}: 見出しの半音 ({m2.group(1)}) が SHIFT と違う")
            line = shift_note.sub(r"の調 (8-30 は -\1 半音下げていた)", line)
            out.append(line)
            continue
        if line.startswith("//") or not line.strip():
            out.append(line.replace("8-30 の曲の表", "8-32 の曲の表 (8-30 の表を元の調に戻した物。32-envelope-gen.py が書く)", 1))
            continue
        code, _, comment = line.partition("//")
        words = []
        for w in code.split():
            v = int(w, 16)
            note, length = v >> 6, v & 63
            if note != 0:
                note += SHIFT[song]
                if note > 63:
                    sys.exit(f"曲 {song + 1}: 音の番号が 63 を超えた")
            words.append(f"{note << 6 | length:03X}")
        names = []
        for w in words:
            note = int(w, 16) >> 6
            if int(w, 16) == 0:
                continue
            names.append(name_of(note))
        text = " ".join(words)
        if comment and names:
            out.append(f"{text:<40}// {' '.join(names)}")
        else:
            out.append(f"{text:<40}//{comment}" if comment else text)
    return out


def name_of(note: int) -> str:
    if note == 0:
        return "休"
    m = note + NOTE_OFFSET
    return ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"][m % 12] + str(m // 12 - 1)


def main() -> None:
    songs = transpose_songs(HERE / "30-melody-songs.hex")
    (HERE / "32-envelope-songs.hex").write_text("\n".join(songs) + "\n", encoding="utf-8")
    lines = ["// 8-32 の FTW の表。番地 = 音の番号 (MIDI - 47)、値 = round(f × 2^24 ÷ 46 875)。32-envelope-gen.py が書く"]
    for n in range(64):
        lines.append(f"{ftw_of(n):06X}  // {n:2d} {name_of(n)}")
    (HERE / "32-envelope-ftw.hex").write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
