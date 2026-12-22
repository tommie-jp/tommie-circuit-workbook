---
book: fpga
chapter: 8
id: 8-30
title: オルゴール — 音の高さと長さの表を BSRAM に置き、15 曲を順に鳴らす
tier: 100
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-19
---

# 8-30 オルゴール — 音の高さと長さの表を BSRAM に置き、15 曲を順に鳴らす

> [!NOTE]
> 2026-12-22 に 15 曲の版を Tang Nano 20K で鳴らし、旋律と速さを耳で確かめた (2026-12-19 の 10 曲の版に世界の曲 6 曲を足し、荒城の月を外した版)。
> 15 曲の版は、Verilator の lint、PC のシミュレーション (鳴った音を 1 つずつ曲の表と突き合わせる)、Yosys・nextpnr・gowin_pack のビットストリーム作りを通し、
> 2026-12-19 に実機の試験 (`npm run fpga:hw 8-30`。I2S の 3 本と LED をシミュレーションと 1 クロックずつ照合) にも合格した。
> 音の高さと長さは測っていない。「見るべき値」の表の実機の欄が空の所は、計算値とシミュレーションの値。
> **2026-12-22 に足した RGB LED のレベルメーター (8-29) は、実機で確かめていない** (PC のシミュレーションと、ビットストリーム作りまで)。

[8-29](29-beep-button.md) の矩形波に、**曲の表**を足して曲を鳴らす。表は 1 音を 1 語 (音の高さと長さ) にした並びで、FPGA の中のメモリ (BSRAM) に置く。
回路は表を 1 語ずつ読み、その高さの矩形波をその長さだけ鳴らす。曲を替えるのは表だけで、回路は替えない。

| 時 | 音 | LED |
| --- | --- | --- |
| 動き出した直後 | 曲 1「きらきら星」から鳴らす | LED0 が点滅 (実行中の印)。LED1〜LED4 に曲の番号を 2 進数で出す。RGB LED は音の大きさのメーターで緑 |
| 曲が終わる | 1 秒休んで次の曲へ。曲 15 の次は曲 1 | 番号が 1 つ進む |
| S1 を押す | 鳴っている曲を飛ばし、次の曲を頭から | 番号が 1 つ進む |
| S2 を押す | 曲 1 の頭に戻る | 番号が 1 に戻る |

回路とつなぎ方は 8-28 と同じで、スピーカーを `SPEAKER_P` と `SPEAKER_N` の間につなぐ (8-28 の図1 と「接続時の注意」)。足す部品は無い。
前の題と同じ基板をそのまま使い、プログラムだけを替える題なので、AD3・オシロの図は 8-28 を指して載せない。
実体配線図は、ボードの LED の見え方を示す 1 枚 (「RGB LED」の図1) だけ載せる。配線は 8-28 の図1 と同じ。

## 曲

前の 8 曲は世界で広く知られた曲、後ろの 7 曲は日本の唱歌。15 曲とも、日本で著作権の切れた旋律だけを使う (歌詞は使わない)。
作曲者が 1967 年までに亡くなった曲か、作曲者の分からない民謡で、2018 年に保護期間が没後 70 年に延びる前に切れている。
編曲や録音には別の権利が残ることがあるので、旋律は作曲者の楽譜 (か、それを写した楽譜) から写した。

| 番号 | LED4〜LED1 | 曲 | 作曲 | 速さ (4 分音符/分) | 楽譜から |
| --- | --- | --- | --- | --- | --- |
| 1 | 0001 | きらきら星 | フランス民謡 | 120 | |
| 2 | 0010 | 歓喜の歌 | ベートーヴェン (交響曲第 9 番の第 4 楽章の主題) | 120 | |
| 3 | 0011 | エリーゼのために (頭の 8 小節) | ベートーヴェン (WoO 59) | 72 | 9 半音下げ (イ短調 → ハ短調) |
| 4 | 0100 | グリーンスリーブス | イングランド民謡 | 90 | 7 半音下げ (ホ短調 → イ短調) |
| 5 | 0101 | メヌエット ト長調 (前半の 16 小節) | ペツォルト (BWV Anh. 114) | 100 | 9 半音下げ (ト長調 → 変ロ長調) |
| 6 | 0110 | カノン (第 1 ヴァイオリンの入りの 8 小節) | パッヘルベル | 60 | 9 半音下げ (ニ長調 → ヘ長調) |
| 7 | 0111 | トルコ行進曲 (頭の 2 句) | モーツァルト (K. 331 の第 3 楽章) | 120 | 14 半音下げ (イ短調 → ト短調) |
| 8 | 1000 | 家路 (第 2 楽章の主題の 12 小節) | ドヴォルザーク (交響曲第 9 番「新世界より」) | 52 | 3 半音下げ (変ニ長調 → 変ロ長調) |
| 9 | 1001 | お正月 | 滝廉太郎 | 100 | |
| 10 | 1010 | 一月一日 | 上真行 | 90 | 2 半音下げ (ニ長調 → ハ長調) |
| 11 | 1011 | さくらさくら | 日本古謡 | 72 | 2 半音下げ |
| 12 | 1100 | ふるさと | 岡野貞一 | 90 | |
| 13 | 1101 | 春が来た | 岡野貞一 | 110 | 2 半音下げ |
| 14 | 1110 | 夕焼け小焼け | 草川信 | 100 | |
| 15 | 1111 | 赤とんぼ | 山田耕筰 | 80 | 5 半音下げ (ヘ長調 → ハ長調) |

鳴らすのは 1 声 (旋律だけ) なので、伴奏のある曲は旋律の声部だけを写した。長い曲は、よく知られた頭の部分だけにした (括弧の中)。

- 唱歌と曲 1・2 は、曲ごとに 2〜3 の楽譜を 1 音ずつ突き合わせて写した。出典の間で違ったのは句の終わりを伸ばすか休むかだけで、音の高さはどれも一致した
- 曲 3〜8 は、パブリックドメインの楽譜を 1 つずつ写した (下の「出典」)。装飾音 (前打音・トリル・モルデント) は 16 分音符の表では書けないので外し、
  トルコ行進曲の終わりのトリル (付点 8 分音符と 32 分音符 2 つ) は 4 分音符 1 つにした。グリーンスリーブスは賛美歌の形の楽譜で、
  句の終わりに同じ音を 2 回歌う所 (付点 4 分音符 + 4 分音符) は、1 音を伸ばした形にした
- カノンは 8 小節目で句が切れないので、終わりに主音 (ヘ長調の F4) の全音符を 1 つ足して閉じた。楽譜に無い音はこの 1 つだけ
- 家路の楽譜はコーラングレ (F 管。書かれた音より 5 度低く鳴る) の譜なので、鳴る高さ (変ニ長調) に直してから写した
- 調を下げたのは、下の「音の高さ」の丸めのずれが大きい音を避けるため。曲ごとに、全部の音が ±10 セントに収まる一番近い調を選んだ

## 音の高さ

8-28 と同じく、矩形波の半周期を標本 (46 875 Hz) の整数にする。半周期 = 46 875 ÷ (2 × 周波数) を丸めるので、平均律の高さから少しずれる。
ずれはセント (半音の 1/100) で数える。ずれ = 1 200 × log<sub>2</sub>(出る周波数 ÷ 平均律の周波数)。

| 音 | 平均律 | 半周期 (標本) | 出る周波数 | ずれ (セント) |
| --- | --- | --- | --- | --- |
| D3 | 146.83 Hz | 160 | 146.48 Hz | −4.1 |
| D#3 | 155.56 Hz | 151 | 155.22 Hz | −3.9 |
| E3 | 164.81 Hz | 142 | 165.05 Hz | +2.5 |
| F3 | 174.61 Hz | 134 | 174.91 Hz | +2.9 |
| F#3 | 185.00 Hz | 127 | 184.55 Hz | −4.2 |
| G3 | 196.00 Hz | 120 | 195.31 Hz | −6.1 |
| G#3 | 207.65 Hz | 113 | 207.41 Hz | −2.0 |
| A3 | 220.00 Hz | 107 | 219.04 Hz | −7.6 |
| A#3 | 233.08 Hz | 101 | 232.05 Hz | −7.6 |
| B3 | 246.94 Hz | 95 | 246.71 Hz | −1.6 |
| C4 | 261.63 Hz | 90 | 260.42 Hz | −8.0 |
| C#4 | 277.18 Hz | 85 | 275.74 Hz | −9.1 |
| D4 | 293.66 Hz | 80 | 292.97 Hz | −4.1 |
| D#4 | 311.13 Hz | 75 | 312.50 Hz | +7.6 |
| E4 | 329.63 Hz | 71 | 330.11 Hz | +2.5 |
| F4 | 349.23 Hz | 67 | 349.81 Hz | +2.9 |
| F#4 | 369.99 Hz | 63 | 372.02 Hz | +9.5 |
| G4 | 392.00 Hz | 60 | 390.62 Hz | −6.1 |
| A4 | 440.00 Hz | 53 | 442.22 Hz | +8.7 |
| A#4 | 466.16 Hz | 50 | 468.75 Hz | +9.6 |
| C5 | 523.25 Hz | 45 | 520.83 Hz | −8.0 |
| D5 | 587.33 Hz | 40 | 585.94 Hz | −4.1 |

使う 22 音は、どれも ±10 セント以内に収まる。高い音ほど半周期の標本が少なく、1 標本の丸めが効く。たとえば B4 (493.88 Hz) は半周期 47.46 標本で、
47 なら +16.7 セント、48 なら −19.7 セントずれる。G#4 は +13.4、C#5 は +11.4、D#5 は −15.3、E5 は −21.7、F5 は −22.7、F#5 は −17.8 セント。
20 セントほどになると、隣の音と並べたときに外れて聞こえやすい。それで、これらの音を使う曲は、使う音が表の中に収まるまで調を下げた。
低い音は半周期の標本が多いので、D3 (146.83 Hz) まで下げても丸めのずれは 5 セントに満たない。

## 曲の表

`songs.hex`。1 語 12 ビットで 1 音: 上の 6 ビットが音の番号 (MIDI の番号 − 47。0 は休み)、下の 6 ビットが長さ (16 分音符の数)。`000` で曲の終わり。
全部で 808 語。曲 1 のところを抜き出すと次のとおり (全体はリポジトリの `06-fpga/08-fpga-board/sim/30-melody-songs.hex`)。

```text
// 8-30 の曲の表。1 語 12 ビットで 1 音: 上の 6 ビットが音の番号、下の 6 ビットが長さ (16 分音符の数)。000 で曲の終わり
// 音の番号 = MIDI の番号 - 47 (0 = 休み、C3 = 01、C4 = 0D、A4 = 16)。長さ: 4 = 4 分音符、8 = 2 分音符
//
// 曲 1、番地 0x000〜: きらきら星 (フランス民謡)。4 分音符 = 1 分に 120 拍
344 344 504 504 584 584 508             // C4 C4 G4 G4 A4 A4 G4
484 484 444 444 3C4 3C4 348             // F4 F4 E4 E4 D4 D4 C4
504 504 484 484 444 444 3C8             // G4 G4 F4 F4 E4 E4 D4
504 504 484 484 444 444 3C8             // G4 G4 F4 F4 E4 E4 D4
344 344 504 504 584 584 508             // C4 C4 G4 G4 A4 A4 G4
484 484 444 444 3C4 3C4 348             // F4 F4 E4 E4 D4 D4 C4
000                                     // 終わり
```

- `344` は 0x0D (= MIDI 60 の C4) を 4 (4 分音符) の長さ。`508` は 0x14 (G4) を 8 (2 分音符)
- 休みは音の番号 0 の語 (`002` なら 8 分休符)。エリーゼのためにやトルコ行進曲のように、曲の途中の休みも同じ形で書く
- 速さは曲ごとに回路の表 (`sixteenth_of`) に持つ。16 分音符の標本の数 = 46 875 × 60 ÷ (速さ × 4)。120 なら 5 859 標本 (0.125 秒)
- 表はファイルなので、曲を足すのも替えるのも表を書き直すだけでよい。回路の `start_of` (曲の始めの番地) と `sixteenth_of` だけは合わせて直す

## Verilog

`top.v`。`i2s_tx.v` は 15-10 の物 ([15-10](../15-tang-nano/10-i2s-audio.md) の「i2s_tx.v — 枠を作る」) を、`songs.hex` は上の表を同じフォルダに置く。

```verilog
// Tang Nano 20K の最上位。曲の表 (songs.hex) を順に読んで、ボードのアンプにつないだスピーカーで曲を鳴らす。
//   - 電源を入れると曲 1「きらきら星」から鳴らし、曲が終わると 1 秒休んで次の曲へ進む (曲 15 の次は曲 1)
//   - S1 を押すと、鳴っている曲を飛ばして次の曲を頭から鳴らす
//   - S2 を押すと、電源を入れた直後と同じ状態 (曲 1 の頭) に戻る
//   - LED0 は実行中の印で 1 秒ごとに点滅。LED1〜LED4 は曲の番号 (1〜15) を 2 進数で出す (LED1 が最下位)
//   - ボードの RGB LED は、出す音の大きさのレベルメーター (8-29 の level_meter)
// 矩形波と I2S は 8-29 と同じ。I2S の送り手は 15-10 の i2s_tx
module top #(
    parameter        SONGS  = "songs.hex", // 曲の表のファイル
    parameter        SCALE  = 1,           // テンポを何倍にするか (テストベンチで速めるため。実機は 1)
    parameter [19:0] GAP    = 20'd1406,    // 音の終わりの切れ目。0.03 秒。同じ高さの音が続いても分かれて聞こえる
    parameter [19:0] PAUSE  = 20'd46875,   // 曲の終わりから次の曲まで。1 秒
    parameter [8:0]  DEB    = 9'd469,      // ボタンを読む間隔。0.01 秒 (チャタリングをまたぐ)
    parameter [14:0] BLINK  = 15'd23438    // LED0 の点滅の半周期。0.5 秒
) (
    input        clk,                      // 4 番ピン。ボードの 27 MHz
    input        s1,                       // 88 番ピン。ボタン S1 (押すと 1)。次の曲へ
    input        s2,                       // 87 番ピン。ボタン S2 (押すと 1)。始めに戻る
    output       pa_en,                    // 51 番ピン。アンプを動かす (1 で動く)
    output       bclk,                     // 56 番ピン
    output       lrclk,                    // 55 番ピン
    output       din,                      // 54 番ピン
    output [5:0] led_n,                    // 15〜20 番ピン。ボードの LED (0 で点く)
    output       rgb                       // 79 番ピン。ボードの RGB LED (WS2812) の DIN。レベルメーター (8-29)
);
    localparam [3:0] NSONG = 4'd15;          // 曲の数
    localparam       WORDS = 808;            // 曲の表の語の数 (終わりの 000 を含む)

    function [9:0] start_of(input [3:0] song);   // 曲の始めの番地
        case (song)
            4'd0: start_of = 10'h000;   // きらきら星
            4'd1: start_of = 10'h02B;   // 歓喜の歌
            4'd2: start_of = 10'h06A;   // エリーゼのために
            4'd3: start_of = 10'h094;   // グリーンスリーブス
            4'd4: start_of = 10'h0DC;   // メヌエット ト長調
            4'd5: start_of = 10'h11D;   // カノン
            4'd6: start_of = 10'h14F;   // トルコ行進曲
            4'd7: start_of = 10'h19F;   // 家路
            4'd8: start_of = 10'h1E2;   // お正月
            4'd9: start_of = 10'h218;   // 一月一日
            4'd10: start_of = 10'h24D;   // さくらさくら
            4'd11: start_of = 10'h281;   // ふるさと
            4'd12: start_of = 10'h2AF;   // 春が来た
            4'd13: start_of = 10'h2D0;   // 夕焼け小焼け
            4'd14: start_of = 10'h306;   // 赤とんぼ
            default: start_of = 10'h000;
        endcase
    endfunction
    function [15:0] sixteenth_of(input [3:0] song);   // 16 分音符の標本の数 (SCALE で割って速める)
        case (song)
            4'd0: sixteenth_of = 16'd5859 / SCALE;   // 120 bpm
            4'd1: sixteenth_of = 16'd5859 / SCALE;   // 120 bpm
            4'd2: sixteenth_of = 16'd9766 / SCALE;   // 72 bpm
            4'd3: sixteenth_of = 16'd7812 / SCALE;   // 90 bpm
            4'd4: sixteenth_of = 16'd7031 / SCALE;   // 100 bpm
            4'd5: sixteenth_of = 16'd11719 / SCALE;   // 60 bpm
            4'd6: sixteenth_of = 16'd5859 / SCALE;   // 120 bpm
            4'd7: sixteenth_of = 16'd13522 / SCALE;   // 52 bpm
            4'd8: sixteenth_of = 16'd7031 / SCALE;   // 100 bpm
            4'd9: sixteenth_of = 16'd7812 / SCALE;   // 90 bpm
            4'd10: sixteenth_of = 16'd9766 / SCALE;   // 72 bpm
            4'd11: sixteenth_of = 16'd7812 / SCALE;   // 90 bpm
            4'd12: sixteenth_of = 16'd6392 / SCALE;   // 110 bpm
            4'd13: sixteenth_of = 16'd7031 / SCALE;   // 100 bpm
            4'd14: sixteenth_of = 16'd8789 / SCALE;   // 80 bpm
            default: sixteenth_of = 16'd5859 / SCALE;
        endcase
    endfunction
    function [7:0] half_of(input [5:0] note);   // 半周期の標本の数。46 875 ÷ (2 × 周波数) を丸めた
        case (note)
            6'd3: half_of = 8'd160;   // D3 (146.83 Hz) → 146.48 Hz、-4.1 セント
            6'd4: half_of = 8'd151;   // D#3 (155.56 Hz) → 155.22 Hz、-3.9 セント
            6'd5: half_of = 8'd142;   // E3 (164.81 Hz) → 165.05 Hz、+2.5 セント
            6'd6: half_of = 8'd134;   // F3 (174.61 Hz) → 174.91 Hz、+2.9 セント
            6'd7: half_of = 8'd127;   // F#3 (185.00 Hz) → 184.55 Hz、-4.2 セント
            6'd8: half_of = 8'd120;   // G3 (196.00 Hz) → 195.31 Hz、-6.1 セント
            6'd9: half_of = 8'd113;   // G#3 (207.65 Hz) → 207.41 Hz、-2.0 セント
            6'd10: half_of = 8'd107;   // A3 (220.00 Hz) → 219.04 Hz、-7.6 セント
            6'd11: half_of = 8'd101;   // A#3 (233.08 Hz) → 232.05 Hz、-7.6 セント
            6'd12: half_of = 8'd95;   // B3 (246.94 Hz) → 246.71 Hz、-1.6 セント
            6'd13: half_of = 8'd90;   // C4 (261.63 Hz) → 260.42 Hz、-8.0 セント
            6'd14: half_of = 8'd85;   // C#4 (277.18 Hz) → 275.74 Hz、-9.1 セント
            6'd15: half_of = 8'd80;   // D4 (293.66 Hz) → 292.97 Hz、-4.1 セント
            6'd16: half_of = 8'd75;   // D#4 (311.13 Hz) → 312.50 Hz、+7.6 セント
            6'd17: half_of = 8'd71;   // E4 (329.63 Hz) → 330.11 Hz、+2.5 セント
            6'd18: half_of = 8'd67;   // F4 (349.23 Hz) → 349.81 Hz、+2.9 セント
            6'd19: half_of = 8'd63;   // F#4 (369.99 Hz) → 372.02 Hz、+9.5 セント
            6'd20: half_of = 8'd60;   // G4 (392.00 Hz) → 390.62 Hz、-6.1 セント
            6'd22: half_of = 8'd53;   // A4 (440.00 Hz) → 442.22 Hz、+8.7 セント
            6'd23: half_of = 8'd50;   // A#4 (466.16 Hz) → 468.75 Hz、+9.6 セント
            6'd25: half_of = 8'd45;   // C5 (523.25 Hz) → 520.83 Hz、-8.0 セント
            6'd27: half_of = 8'd40;   // D5 (587.33 Hz) → 585.94 Hz、-4.1 セント
            default: half_of = 8'd53;
        endcase
    endfunction

    localparam       PLAY = 1'b0;          // 曲を鳴らしている
    localparam       WAIT = 1'b1;          // 曲の終わりの休み

    reg [11:0] rom [0:1023];               // 曲の表。上の 6 ビットが音の番号、下の 6 ビットが長さ (16 分音符の数)
    initial $readmemh(SONGS, rom, 0, WORDS - 1);   // 残りの番地は使わない

    reg [1:0]  b1, b2;                     // ボタンを 2 段で受ける
    reg [8:0]  dcnt;                       // ボタンを読む間隔を数える
    reg        btn, press;                 // 10 ms ごとに読んだ S1、押した瞬間 (1 標本だけ 1)
    reg [3:0]  song;                       // 曲の番号 - 1 (0〜14)
    reg        state;
    reg [9:0]  addr;                       // 曲の表の番地
    reg [11:0] word;                       // 表から読んだ語 (クロックで読む。FPGA のメモリ (BSRAM) に入る)
    reg [5:0]  note;                       // 鳴らしている音の番号 (0 = 休み)
    reg [19:0] rem;                        // 今の音 (か休み) の残りの標本の数
    reg [7:0]  nfr;                        // 矩形波の半周期の中の標本の番号
    reg        hi;
    reg [15:0] sample;
    reg [14:0] bcnt;                       // LED0 の点滅の時間を数える
    reg        blink;                      // 1 で LED0 が点く
    wire       tick;
    initial begin
        b1 = 2'b00; b2 = 2'b11;            // 動き出した直後の 2 クロックは、S2 を押したのと同じ扱い (8-29)
        dcnt = 9'd0; btn = 1'b0; press = 1'b0; song = 4'd0; state = PLAY; word = 12'd0;
        addr = 10'd0; note = 6'd0; rem = 20'd0; nfr = 8'd0; hi = 1'b0; sample = 16'd0; bcnt = 15'd0; blink = 1'b1;
    end

    // 番地は tick の時にしか変わらず、次の tick は 18 クロック後。1 クロック遅れて読んでも間に合う
    always @(posedge clk) word <= rom[addr];

    wire [3:0] next     = (song == NSONG - 4'd1) ? 4'd0 : song + 4'd1;
    wire       sounding = ~b2[1] & (state == PLAY) & (note != 6'd0) & (rem >= GAP);

    always @(posedge clk) begin
        b1 <= {b1[0], s1};
        b2 <= {b2[0], s2};
        if (b2[1]) begin                   // S2: 始めに戻る
            dcnt <= 9'd0; btn <= 1'b0; press <= 1'b0; song <= 4'd0; state <= PLAY;
            addr <= 10'd0; note <= 6'd0; rem <= 20'd0; nfr <= 8'd0; hi <= 1'b0; sample <= 16'd0; bcnt <= 15'd0; blink <= 1'b1;
        end else if (tick) begin           // 1 標本に 1 回
            // LED0 の点滅
            if (bcnt == BLINK - 15'd1) begin
                bcnt  <= 15'd0;
                blink <= ~blink;
            end else
                bcnt <= bcnt + 15'd1;

            // S1 は 10 ms ごとに読む。前に読んだ値が 0 で今が 1 なら、押した瞬間
            press <= 1'b0;
            if (dcnt == DEB - 9'd1) begin
                dcnt  <= 9'd0;
                btn   <= b1[1];
                press <= b1[1] & ~btn;
            end else
                dcnt <= dcnt + 9'd1;

            // 曲を進める
            if (press) begin               // 次の曲を頭から
                song  <= next;
                addr  <= start_of(next);
                note  <= 6'd0; rem <= 20'd0; state <= PLAY;
            end else if (rem != 20'd0)
                rem <= rem - 20'd1;
            else if (state == WAIT) begin  // 休み終わり。次の曲を頭から
                song  <= next;
                addr  <= start_of(next);
                state <= PLAY;
            end else if (word == 12'h000) begin  // 曲の終わり
                note  <= 6'd0; rem <= PAUSE - 20'd1; state <= WAIT;
            end else begin                 // 次の音
                note <= word[11:6];
                rem  <= word[5:0] * sixteenth_of(song) - 20'd1;
                addr <= addr + 10'd1;
            end

            // 矩形波 (8-29 と同じ)
            if (sounding) begin
                sample <= hi ? 16'd2048 : -16'd2048;
                if (nfr >= half_of(note) - 8'd1) begin
                    nfr <= 8'd0;
                    hi  <= ~hi;
                end else
                    nfr <= nfr + 8'd1;
            end else begin
                nfr <= 8'd0; hi <= 1'b0; sample <= 16'd0;
            end
        end
    end

    i2s_tx u_i2s (.clk(clk), .left(sample), .right(sample),
                  .bclk(bclk), .lrclk(lrclk), .din(din), .tick(tick));

    wire [3:0] num = song + 4'd1;          // 曲の番号 (1〜15)
    assign pa_en = 1'b1;
    assign led_n = ~{1'b0, num, blink};    // LED0 は点滅、LED1〜LED4 は曲の番号、LED5 は消す

    level_meter u_meter (.clk(clk), .tick(tick), .sample(sample), .rgb(rgb));   // RGB LED: 出す音の大きさ (8-29)
endmodule
```

- **表は `$readmemh` で読む。** 合成でもシミュレーションでも、`songs.hex` がメモリの初期値になる
- **表はクロックで読む** (`word <= rom[addr]`)。こう書くと Yosys が FPGA のメモリ (BSRAM) に置く。番地は `tick` の時にしか変わらず、次の `tick` は 576 クロック後なので、1 クロック遅れて読んでも間に合う
- **音の長さは `長さ × sixteenth_of(song)` 標本。** 6 ビット × 16 ビットの掛け算は、FPGA の掛け算器 (DSP) 1 つに入った
- **音の終わりに 0.03 秒 (`GAP`) の切れ目を置く。** 同じ高さの音が続いても (歓喜の歌の頭の E4 E4)、2 つに分かれて聞こえる
- **ボタンは 10 ms ごとに読む。** S1 は押すたびに 1 回だけ次の曲へ進めたいので、8-29 と違い、チャタリング (押した瞬間の数 ms の揺れ) を除く。10 ms ごとに読んだ値が 0 から 1 に変わった時を「押した」とする
- **S2 はリセットの代わり** (8-29 と同じ)。`b2` の初期値を `11` にして、動き出した直後も同じ扱いにする
- `SCALE` はテストベンチと実機の試験でテンポを速めるための引数。ボードでは 1 のまま使う

制約ファイル `top.cst` は 8-29 と同じ (ボタン 2 つと LED 6 つと RGB LED)。合成から書き込みまでは 8-29 と同じ 4 手で、`songs.hex` と `29-level-meter.hex` を同じフォルダに置いておく。

```bash
# WSL2 の bash (top.v・i2s_tx.v・ws2812.v・29-level-meter.v・songs.hex・29-level-meter.hex・top.cst を置いたフォルダで)
yosys -p "read_verilog -sv top.v i2s_tx.v ws2812.v 29-level-meter.v; synth_gowin -family gw2a -top top -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

## RGB LED

ボードの RGB LED は、アンプへ送る音の大きさのレベルメーター。[8-29](../08-fpga-board/29-beep-button.md) の `level_meter` (`29-level-meter.v`) に、
I2S へ出す標本 `sample` と標本の合図 `tick` をつなぐ。ピークの追い方と色の並び (緑 → 黄 → 赤) は 8-29 の「RGB LED のレベルメーター」。
この題の音は振幅 2048 (−24.1 dBFS) の矩形波なので、鳴っている間は緑。曲の間の 1 秒の休みでは 12 dB ほど下がって暗くなるが、消えない (消えるのは −60 dBFS より下)。
図1 は、曲 5 を鳴らしている間のボードの LED。5 は 2 進数で 0101 なので LED1 と LED3 が点き、LED0 は点滅、RGB LED は緑。LED の周りだけを切り抜いて描いた。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/30-melody.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図1 曲 5 を鳴らしている間 (LED の周り)
board: full
view: U1.LED U1.WS2812
parts:
  U1: tang-nano-20k @ b10 led=1,3 blink=0 rgb=green
  W1:
    type: usb-cable
    from: U1.USB
  SP1: speaker b36 b32 8Ω
wires:
  - U1.SPEAKER_P -- a36 orange
  - U1.SPEAKER_N -- a32 blue
```

</details>

## シミュレーションでの確かめ

テストベンチ (`sim/30-melody-tb.v`) は、受け手と同じ読み方で I2S を読み、鳴った音 (0 でない値が続く間) を 1 つずつ曲の表と突き合わせる。
音の高さは表の音の番号から平均律で計算し、半周期を丸めた分 (±10 セント) だけを許す。長さは表の長さと 1 標本以内で比べる。
テンポだけ 10 倍速にし (`SCALE = 10`)、音の高さとボタンを読む 10 ms は本物のまま。筋書きは、曲 1〜14 の頭の 6 音を聞いて S1 → 曲 15 を終わりまで → 休んで曲 1 へ →
S1 で曲 2 → S2 で曲 1。27 MHz で 7.3 秒ぶん回すので、3 分ほどかかる。

```bash
# WSL2 の bash (sim のフォルダで)
iverilog -g2012 -s tb_melody -o tb 30-melody-tb.v 30-melody-top.v 29-level-meter.v \
    ../../15-tang-nano/sim/10-i2s-audio-i2s.v ../../07-serial/sim/12-ws2812.v
vvp tb
```

```text
  曲 1 の音 0: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 1
  曲 1 の音 1: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 1
  曲 2 の音 0: 表 444、 330.11 Hz (平均律  329.63 Hz、 +2.5 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 2
  曲 2 の音 1: 表 444、 330.11 Hz (平均律  329.63 Hz、 +2.5 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 2
  曲 3 の音 0: 表 501、 390.62 Hz (平均律  392.00 Hz、 -6.1 セント)、長さ 835 標本 (表から 835)、LED1〜4 = 3
  曲 3 の音 1: 表 4c1、 372.02 Hz (平均律  369.99 Hz、 +9.5 セント)、長さ 835 標本 (表から 835)、LED1〜4 = 3
  曲 4 の音 0: 表 282、 219.04 Hz (平均律  220.00 Hz、 -7.6 セント)、長さ 1421 標本 (表から 1421)、LED1〜4 = 4
  曲 4 の音 1: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2983 標本 (表から 2983)、LED1〜4 = 4
  曲 5 の音 0: 表 484、 349.81 Hz (平均律  349.23 Hz、 +2.9 セント)、長さ 2671 標本 (表から 2671)、LED1〜4 = 5
  曲 5 の音 1: 表 2c2、 232.05 Hz (平均律  233.08 Hz、 -7.6 セント)、長さ 1265 標本 (表から 1265)、LED1〜4 = 5
  曲 6 の音 0: 表 584、 442.22 Hz (平均律  440.00 Hz、 +8.7 セント)、長さ 4543 標本 (表から 4543)、LED1〜4 = 6
  曲 6 の音 1: 表 504、 390.62 Hz (平均律  392.00 Hz、 -6.1 セント)、長さ 4543 標本 (表から 4543)、LED1〜4 = 6
  曲 7 の音 0: 表 281、 219.04 Hz (平均律  220.00 Hz、 -7.6 セント)、長さ 444 標本 (表から 444)、LED1〜4 = 7
  曲 7 の音 1: 表 201、 195.31 Hz (平均律  196.00 Hz、 -6.1 セント)、長さ 444 標本 (表から 444)、LED1〜4 = 7
  曲 8 の音 0: 表 3c3、 292.97 Hz (平均律  293.66 Hz、 -4.1 セント)、長さ 3915 標本 (表から 3915)、LED1〜4 = 8
  曲 8 の音 1: 表 481、 349.81 Hz (平均律  349.23 Hz、 +2.9 セント)、長さ 1211 標本 (表から 1211)、LED1〜4 = 8
  曲 9 の音 0: 表 488、 349.81 Hz (平均律  349.23 Hz、 +2.9 セント)、長さ 5483 標本 (表から 5483)、LED1〜4 = 9
  曲 9 の音 1: 表 504、 390.62 Hz (平均律  392.00 Hz、 -6.1 セント)、長さ 2671 標本 (表から 2671)、LED1〜4 = 9
  曲 10 の音 0: 表 508、 390.62 Hz (平均律  392.00 Hz、 -6.1 セント)、長さ 6107 標本 (表から 6107)、LED1〜4 = 10
  曲 10 の音 1: 表 584、 442.22 Hz (平均律  440.00 Hz、 +8.7 セント)、長さ 2983 標本 (表から 2983)、LED1〜4 = 10
  曲 11 の音 0: 表 504、 390.62 Hz (平均律  392.00 Hz、 -6.1 セント)、長さ 3763 標本 (表から 3763)、LED1〜4 = 11
  曲 11 の音 1: 表 504、 390.62 Hz (平均律  392.00 Hz、 -6.1 セント)、長さ 3763 標本 (表から 3763)、LED1〜4 = 11
  曲 12 の音 0: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2983 標本 (表から 2983)、LED1〜4 = 12
  曲 12 の音 1: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2983 標本 (表から 2983)、LED1〜4 = 12
  曲 13 の音 0: 表 484、 349.81 Hz (平均律  349.23 Hz、 +2.9 セント)、長さ 2415 標本 (表から 2415)、LED1〜4 = 13
  曲 13 の音 1: 表 3c2、 292.97 Hz (平均律  293.66 Hz、 -4.1 セント)、長さ 1137 標本 (表から 1137)、LED1〜4 = 13
  曲 14 の音 0: 表 508、 390.62 Hz (平均律  392.00 Hz、 -6.1 セント)、長さ 5483 標本 (表から 5483)、LED1〜4 = 14
  曲 14 の音 1: 表 504、 390.62 Hz (平均律  392.00 Hz、 -6.1 セント)、長さ 2671 標本 (表から 2671)、LED1〜4 = 14
  曲 15 の音 0: 表 202、 195.31 Hz (平均律  196.00 Hz、 -6.1 セント)、長さ 1615 標本 (表から 1615)、LED1〜4 = 15
  曲 15 の音 1: 表 342、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 1615 標本 (表から 1615)、LED1〜4 = 15
  曲 1 の音 0: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 1
  曲 1 の音 1: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 1
  曲 2 の音 0: 表 444、 330.11 Hz (平均律  329.63 Hz、 +2.5 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 2
  曲 2 の音 1: 表 444、 330.11 Hz (平均律  329.63 Hz、 +2.5 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 2
  曲 1 の音 0: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 1
  曲 1 の音 1: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 1
聞いた曲 15 / 15、終わりまで鳴らした曲 1、曲 15 が終わると曲 1、S1 で曲 2、S2 の後は曲 1
突き合わせた音 124、合わない音 0、LED1〜LED5 が合わない音 0、ボタンで切れた音 (数えない) 12、いちばん大きいずれ 9.5 セント
フレーム 343471、左右の違い 0、±2048 と 0 でない値 0、pa_en = 1
LED0 の点滅: S2 までに 14 回変わり、間隔 0.5000〜0.5000 秒
RGB LED の色の標本 (消・緑・黄系・赤): 3 343468 0 0、色の表の番号の最大 88、WS2812 へ送ったビットの 1 は 532440 回
30-melody-tb.v:150: $finish called at 7327381838660071 (1fs)
```

- どの曲も頭の音が表どおりの高さと長さで鳴り、LED1〜LED4 は曲の番号 (1〜15) になる。曲 15 は終わりまで鳴らして、全部の音が表と合った
- 曲 15 が終わると休んで曲 1 へ進み、S1 で曲 2、S2 で曲 1 の頭に戻る
- S1 や曲替わりで鳴りかけていた音は切れるので、数えない (12 音)
- LED0 は 0.5 秒ごとに変わる
- RGB LED は始めの 3 標本のほかはずっと緑 (色の表の番号の最大 88 = −24.1 dBFS)。WS2812 へは送り続けている

Verilator 5.053 の lint (`-Wall`) は、ファイル名とモジュール名の違い (DECLFILENAME) のほかは何も言わない。
合成・配置配線 (OSS CAD Suite 2026-12-20 の Yosys 0.72+34・nextpnr-himbaechel 0.11.1-218・gowin_pack (Apicula 0.37.dev33)) の結果は次のとおり。

| 見る所 | 結果 |
| --- | --- |
| LUT4・ALU・DFF・IOB | 725・246・184・14 (レベルメーターを足す前は 365・158・115・13) |
| ブロック RAM (BSRAM) | 1 / 46 (曲の表) |
| 掛け算器 (MULT18X18) | 1 (音の長さ) |
| 最高の周波数の見積り | 120.77 MHz (27 MHz で PASS。レベルメーターを足す前は 142.84 MHz) |

## 見るべき値

| 項目 | 見るべき値 | 実機 (聞いて・見て書く) |
| --- | --- | --- |
| 書き込んだ直後 | きらきら星が鳴る。LED0 が点滅、LED1 だけ点く (曲 1) | |
| S1 を押す | 次の曲を頭から鳴らす。LED1〜LED4 の番号が 1 つ進む | |
| 曲が終わる | 1 秒休んで次の曲へ。番号が 1 つ進む | |
| S2 を押す | 曲 1 の頭に戻る | |
| RGB LED | 鳴っている間は緑 (−24 dBFS)。曲の間の 1 秒の休みでは暗くなるが消えない | 未確認 |

## 出典

自作。ピンと部品の出典は 8-28、I2S の決まりは 15-10 の出典と同じ。旋律の出典は次のとおり。

- 歓喜の歌: [交響曲第9番 (ベートーヴェン) — Wikipedia](https://ja.wikipedia.org/wiki/交響曲第9番_(ベートーヴェン))
- きらきら星: [きらきら星 — Wikipedia](https://ja.wikipedia.org/wiki/きらきら星)
- エリーゼのために: [Für Elise, WoO 59 — Mutopia Project](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=931) (Breitkopf & Härtel 1888 年の版を LilyPond で写した譜。パブリックドメイン)
- グリーンスリーブス: [Greensleeves (hymntune) — Mutopia Project](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=1247) (賛美歌の形の 4 声の譜のソプラノ。パブリックドメイン)
- メヌエット ト長調: [Minuet in G, BWV Anh. 114 — Mutopia Project](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=75) (旧バッハ全集 (Bach-Gesellschaft) の版を写した譜。パブリックドメイン)
- カノン: [Pachelbel's Canon — Wikipedia](https://en.wikipedia.org/wiki/Pachelbel%27s_Canon) (記事の中の譜の Violin I)
- トルコ行進曲: [Sonate KV 331 — Rondo Alla Turca — Mutopia Project](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=108) (IMSLP の譜を写した物。パブリックドメイン)
- 家路: [Dv CA extrait.jpg — Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Dv_CA_extrait.jpg) (第 2 楽章のコーラングレの主題の総譜の切り抜き)・[交響曲第9番 (ドヴォルザーク) — Wikipedia](https://ja.wikipedia.org/wiki/交響曲第9番_(ドヴォルザーク))
- お正月: [池田小百合「なっとく童謡・唱歌」滝廉太郎](https://www.ne.jp/asahi/sayuri/home/doyobook/doyo00taki.htm) (1901 年の原譜)・[mu-tech「お正月」](https://mu-tech.org/Traditional/shogatsu.html)
- 一月一日: [官報 第 3037 号附録「祝日大祭日歌詞並楽譜」(1893 年、国立国会図書館デジタルコレクション)](https://dl.ndl.go.jp/info:ndljp/pid/2946301/7)・[mu-tech「一月一日」](https://mu-tech.org/Traditional/January_First.html)
- さくらさくら: [Sakura.song.png — Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Sakura.song.png)・[Sakura (ABC 譜)](https://trillian.mit.edu/~jc/music/abc/Japan/Sakura_Am.utf8.abc)
- ふるさと: [故郷 (唱歌) — Wikipedia](https://ja.wikipedia.org/wiki/故郷_(唱歌))・[pianojuku「ふるさと」](https://pianojuku.info/free-sheet-furusato)
- 春が来た: [春が来た — Wikipedia](https://ja.wikipedia.org/wiki/春が来た)・[pianojuku「春が来た」](https://pianojuku.info/free-sheet-harugakita)
- 夕焼け小焼け: [夕焼小焼 — Wikipedia](https://ja.wikipedia.org/wiki/夕焼小焼)・[pianojuku「夕焼け小焼け」](https://pianojuku.info/fre-sheet-yuyake-koyake/)
- 赤とんぼ: [赤とんぼ (童謡) — Wikipedia](https://ja.wikipedia.org/wiki/赤とんぼ_(童謡))・[pianojuku「赤とんぼ」](https://pianojuku.info/free-sheet-akatonbo)
