---
book: fpga
chapter: 8
id: 8-30
title: 曲を鳴らす — 音の高さと長さの表を BSRAM に置き、10 曲を順に
tier: 100
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-19
---

# 8-30 曲を鳴らす — 音の高さと長さの表を BSRAM に置き、10 曲を順に

> [!WARNING]
> **2026-12-19 に Tang Nano 20K の SRAM へ書き込み、10 曲を耳で確かめた。** Verilog は Verilator の lint を通し、PC のシミュレーションで鳴った音を 1 つずつ曲の表と突き合わせ、
> Yosys・nextpnr・gowin_pack で Tang Nano 20K 向けのビットストリーム作りまで通した。
> 2026-12-19 に実機の試験 (`npm run fpga:hw 8-30`。I2S の 3 本と LED をシミュレーションと 1 クロックずつ照合) は合格した。
> 「見るべき値」の表の実機の欄のほかは、計算値とシミュレーションの値。

[8-29](29-beep-button.md) の矩形波に、**曲の表**を足して曲を鳴らす。表は 1 音を 1 語 (音の高さと長さ) にした並びで、FPGA の中のメモリ (BSRAM) に置く。
回路は表を 1 語ずつ読み、その高さの矩形波をその長さだけ鳴らす。曲を替えるのは表だけで、回路は替えない。

| 時 | 音 | LED |
| --- | --- | --- |
| 動き出した直後 | 曲 1「歓喜の歌」から鳴らす | LED0 が点滅 (実行中の印)。LED1〜LED4 に曲の番号を 2 進数で出す |
| 曲が終わる | 1 秒休んで次の曲へ。曲 10 の次は曲 1 | 番号が 1 つ進む |
| S1 を押す | 鳴っている曲を飛ばし、次の曲を頭から | 番号が 1 つ進む |
| S2 を押す | 曲 1 の頭に戻る | 番号が 1 に戻る |

回路とつなぎ方は 8-28 と同じで、スピーカーを `SPEAKER_P` と `SPEAKER_N` の間につなぐ (8-28 の図1 と「接続時の注意」)。足す部品は無い。
前の題と同じ基板をそのまま使い、プログラムだけを替える題なので、実体配線図・AD3・オシロの図は 8-28 を指して載せない。

## 曲

10 曲とも、日本で著作権の切れた旋律だけを使う (歌詞は使わない)。作曲者が 1967 年までに亡くなった曲で、2018 年に保護期間が没後 70 年に延びる前に切れている。

| 番号 | LED4〜LED1 | 曲 | 作曲 | 速さ (4 分音符/分) | 楽譜から |
| --- | --- | --- | --- | --- | --- |
| 1 | 0001 | 歓喜の歌 | ベートーヴェン (交響曲第 9 番の第 4 楽章の主題) | 120 | |
| 2 | 0010 | きらきら星 | フランス民謡 | 120 | |
| 3 | 0011 | お正月 | 滝廉太郎 | 100 | |
| 4 | 0100 | 一月一日 | 上真行 | 90 | 2 半音下げ (ニ長調 → ハ長調) |
| 5 | 0101 | さくらさくら | 日本古謡 | 72 | 2 半音下げ |
| 6 | 0110 | 荒城の月 (山田耕筰の補作) | 滝廉太郎 | 66 | 7 半音下げ (ニ短調 → ト短調) |
| 7 | 0111 | ふるさと | 岡野貞一 | 90 | |
| 8 | 1000 | 春が来た | 岡野貞一 | 110 | 2 半音下げ |
| 9 | 1001 | 夕焼け小焼け | 草川信 | 100 | |
| 10 | 1010 | 赤とんぼ | 山田耕筰 | 80 | 5 半音下げ (ヘ長調 → ハ長調) |

旋律は、曲ごとに 2〜3 の楽譜 (出典) を 1 音ずつ突き合わせて写した。出典の間で違ったのは句の終わりを伸ばすか休むかだけで、音の高さはどれも一致した。
調を下げた曲は、下の「音の高さ」の丸めのずれが大きい音 (B4・E5・F5) を避けるため。

## 音の高さ

8-28 と同じく、矩形波の半周期を標本 (46 875 Hz) の整数にする。半周期 = 46 875 ÷ (2 × 周波数) を丸めるので、平均律の高さから少しずれる。
ずれはセント (半音の 1/100) で数える。ずれ = 1 200 × log<sub>2</sub>(出る周波数 ÷ 平均律の周波数)。

| 音 | 平均律 | 半周期 (標本) | 出る周波数 | ずれ (セント) |
| --- | --- | --- | --- | --- |
| G3 | 196.00 Hz | 120 | 195.31 Hz | −6.1 |
| A3 | 220.00 Hz | 107 | 219.04 Hz | −7.6 |
| A#3 | 233.08 Hz | 101 | 232.05 Hz | −7.6 |
| B3 | 246.94 Hz | 95 | 246.71 Hz | −1.6 |
| C4 | 261.63 Hz | 90 | 260.42 Hz | −8.0 |
| D4 | 293.66 Hz | 80 | 292.97 Hz | −4.1 |
| D#4 | 311.13 Hz | 75 | 312.50 Hz | +7.6 |
| E4 | 329.63 Hz | 71 | 330.11 Hz | +2.5 |
| F4 | 349.23 Hz | 67 | 349.81 Hz | +2.9 |
| G4 | 392.00 Hz | 60 | 390.62 Hz | −6.1 |
| A4 | 440.00 Hz | 53 | 442.22 Hz | +8.7 |
| A#4 | 466.16 Hz | 50 | 468.75 Hz | +9.6 |
| C5 | 523.25 Hz | 45 | 520.83 Hz | −8.0 |
| D5 | 587.33 Hz | 40 | 585.94 Hz | −4.1 |

使う 14 音は、どれも ±10 セント以内に収まる。高い音ほど半周期の標本が少なく、1 標本の丸めが効く。たとえば B4 (493.88 Hz) は半周期 47.46 標本で、
47 なら +16.7 セント、48 なら −19.7 セントずれる。E5 は −21.7 セント、F5 は −22.7 セント。20 セントほどになると、隣の音と並べたときに外れて聞こえやすい。
それで、これらの音を使う 4 曲は、使う音が表の中に収まるまで調を下げた。

## 曲の表

`songs.hex`。1 語 12 ビットで 1 音: 上の 6 ビットが音の番号 (MIDI の番号 − 47。0 は休み)、下の 6 ビットが長さ (16 分音符の数)。`000` で曲の終わり。
全部で 485 語。曲 1 のところを抜き出すと次のとおり (全体はリポジトリの `06-fpga/08-fpga-board/sim/30-melody-songs.hex`)。

```text
// 8-30 の曲の表。1 語 12 ビットで 1 音: 上の 6 ビットが音の番号、下の 6 ビットが長さ (16 分音符の数)。000 で曲の終わり
// 音の番号 = MIDI の番号 - 47 (0 = 休み、C3 = 01、C4 = 0D、A4 = 16)。長さ: 4 = 4 分音符、8 = 2 分音符
//
// 曲 1、番地 0x000〜: 歓喜の歌 (ベートーヴェン、交響曲第 9 番の第 4 楽章の主題。1824 年)。4 分音符 = 1 分に 120 拍
444 444 484 504                         // E4 E4 F4 G4
504 484 444 3C4                         // G4 F4 E4 D4
344 344 3C4 444                         // C4 C4 D4 E4
446 3C2 3C8                             // E4 D4 D4
444 444 484 504                         // E4 E4 F4 G4
504 484 444 3C4                         // G4 F4 E4 D4
344 344 3C4 444                         // C4 C4 D4 E4
3C6 342 348                             // D4 C4 C4
3C4 3C4 444 344                         // D4 D4 E4 C4
3C4 442 482 444 344                     // D4 E4 F4 E4 C4
3C4 442 482 444 3C4                     // D4 E4 F4 E4 D4
344 3C4 208                             // C4 D4 G3
444 444 484 504                         // E4 E4 F4 G4
504 484 444 3C4                         // G4 F4 E4 D4
344 344 3C4 444                         // C4 C4 D4 E4
3C6 342 348                             // D4 C4 C4
000                                     // 終わり
```

- `444` は 0x11 (= MIDI 64 の E4) を 4 (4 分音符) の長さ。`3C8` は 0x0F (D4) を 8 (2 分音符)
- 速さは曲ごとに回路の表 (`sixteenth_of`) に持つ。16 分音符の標本の数 = 46 875 × 60 ÷ (速さ × 4)。120 なら 5 859 標本 (0.125 秒)
- 表はファイルなので、曲を足すのも替えるのも表を書き直すだけでよい。回路の `start_of` (曲の始めの番地) と `sixteenth_of` だけは合わせて直す

## Verilog

`top.v`。`i2s_tx.v` は 15-10 の物 ([15-10](../15-tang-nano/10-i2s-audio.md) の「i2s_tx.v — 枠を作る」) を、`songs.hex` は上の表を同じフォルダに置く。

```verilog
// Tang Nano 20K の最上位。曲の表 (songs.hex) を順に読んで、ボードのアンプにつないだスピーカーで曲を鳴らす。
//   - 電源を入れると曲 1「歓喜の歌」から鳴らし、曲が終わると 1 秒休んで次の曲へ進む (曲 10 の次は曲 1)
//   - S1 を押すと、鳴っている曲を飛ばして次の曲を頭から鳴らす
//   - S2 を押すと、電源を入れた直後と同じ状態 (曲 1 の頭) に戻る
//   - LED0 は実行中の印で 1 秒ごとに点滅。LED1〜LED4 は曲の番号 (1〜10) を 2 進数で出す (LED1 が最下位)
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
    output [5:0] led_n                     // 15〜20 番ピン。ボードの LED (0 で点く)
);
    localparam [3:0] NSONG = 4'd10;          // 曲の数
    localparam       WORDS = 485;            // 曲の表の語の数 (終わりの 000 を含む)

    function [9:0] start_of(input [3:0] song);   // 曲の始めの番地
        case (song)
            4'd0: start_of = 10'h000;   // 歓喜の歌
            4'd1: start_of = 10'h03F;   // きらきら星
            4'd2: start_of = 10'h06A;   // お正月
            4'd3: start_of = 10'h0A0;   // 一月一日
            4'd4: start_of = 10'h0D5;   // さくらさくら
            4'd5: start_of = 10'h109;   // 荒城の月
            4'd6: start_of = 10'h13E;   // ふるさと
            4'd7: start_of = 10'h16C;   // 春が来た
            4'd8: start_of = 10'h18D;   // 夕焼け小焼け
            4'd9: start_of = 10'h1C3;   // 赤とんぼ
            default: start_of = 10'h000;
        endcase
    endfunction
    function [15:0] sixteenth_of(input [3:0] song);   // 16 分音符の標本の数 (SCALE で割って速める)
        case (song)
            4'd0: sixteenth_of = 16'd5859 / SCALE;   // 120 bpm
            4'd1: sixteenth_of = 16'd5859 / SCALE;   // 120 bpm
            4'd2: sixteenth_of = 16'd7031 / SCALE;   // 100 bpm
            4'd3: sixteenth_of = 16'd7812 / SCALE;   // 90 bpm
            4'd4: sixteenth_of = 16'd9766 / SCALE;   // 72 bpm
            4'd5: sixteenth_of = 16'd10653 / SCALE;   // 66 bpm
            4'd6: sixteenth_of = 16'd7812 / SCALE;   // 90 bpm
            4'd7: sixteenth_of = 16'd6392 / SCALE;   // 110 bpm
            4'd8: sixteenth_of = 16'd7031 / SCALE;   // 100 bpm
            4'd9: sixteenth_of = 16'd8789 / SCALE;   // 80 bpm
            default: sixteenth_of = 16'd5859 / SCALE;
        endcase
    endfunction
    function [7:0] half_of(input [5:0] note);   // 半周期の標本の数。46 875 ÷ (2 × 周波数) を丸めた
        case (note)
            6'd8: half_of = 8'd120;   // G3 (196.00 Hz) → 195.31 Hz、-6.1 セント
            6'd10: half_of = 8'd107;   // A3 (220.00 Hz) → 219.04 Hz、-7.6 セント
            6'd11: half_of = 8'd101;   // A#3 (233.08 Hz) → 232.05 Hz、-7.6 セント
            6'd12: half_of = 8'd95;   // B3 (246.94 Hz) → 246.71 Hz、-1.6 セント
            6'd13: half_of = 8'd90;   // C4 (261.63 Hz) → 260.42 Hz、-8.0 セント
            6'd15: half_of = 8'd80;   // D4 (293.66 Hz) → 292.97 Hz、-4.1 セント
            6'd16: half_of = 8'd75;   // D#4 (311.13 Hz) → 312.50 Hz、+7.6 セント
            6'd17: half_of = 8'd71;   // E4 (329.63 Hz) → 330.11 Hz、+2.5 セント
            6'd18: half_of = 8'd67;   // F4 (349.23 Hz) → 349.81 Hz、+2.9 セント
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
    reg [3:0]  song;                       // 曲の番号 - 1 (0〜9)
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

    wire [3:0] num = song + 4'd1;          // 曲の番号 (1〜10)
    assign pa_en = 1'b1;
    assign led_n = ~{1'b0, num, blink};    // LED0 は点滅、LED1〜LED4 は曲の番号、LED5 は消す
endmodule
```

- **表は `$readmemh` で読む。** 合成でもシミュレーションでも、`songs.hex` がメモリの初期値になる
- **表はクロックで読む** (`word <= rom[addr]`)。こう書くと Yosys が FPGA のメモリ (BSRAM) に置く。番地は `tick` の時にしか変わらず、次の `tick` は 576 クロック後なので、1 クロック遅れて読んでも間に合う
- **音の長さは `長さ × sixteenth_of(song)` 標本。** 6 ビット × 16 ビットの掛け算は、FPGA の掛け算器 (DSP) 1 つに入った
- **音の終わりに 0.03 秒 (`GAP`) の切れ目を置く。** 同じ高さの音が続いても (歓喜の歌の頭の E4 E4)、2 つに分かれて聞こえる
- **ボタンは 10 ms ごとに読む。** S1 は押すたびに 1 回だけ次の曲へ進めたいので、8-29 と違い、チャタリング (押した瞬間の数 ms の揺れ) を除く。10 ms ごとに読んだ値が 0 から 1 に変わった時を「押した」とする
- **S2 はリセットの代わり** (8-29 と同じ)。`b2` の初期値を `11` にして、動き出した直後も同じ扱いにする
- `SCALE` はテストベンチと実機の試験でテンポを速めるための引数。ボードでは 1 のまま使う

制約ファイル `top.cst` は 8-29 と同じ (ボタン 2 つと LED 6 つ)。合成から書き込みまでは 8-29 と同じ 4 手で、`songs.hex` を同じフォルダに置いておく。

```bash
# WSL2 の bash (top.v・i2s_tx.v・songs.hex・top.cst を置いたフォルダで)
yosys -p "read_verilog top.v i2s_tx.v; synth_gowin -family gw2a -top top -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

## シミュレーションでの確かめ

テストベンチ (`sim/30-melody-tb.v`) は、受け手と同じ読み方で I2S を読み、鳴った音 (0 でない値が続く間) を 1 つずつ曲の表と突き合わせる。
音の高さは表の音の番号から平均律で計算し、半周期を丸めた分 (±10 セント) だけを許す。長さは表の長さと 1 標本以内で比べる。
テンポだけ 10 倍速にし (`SCALE = 10`)、音の高さとボタンを読む 10 ms は本物のまま。筋書きは、曲 1〜9 の頭の 6 音を聞いて S1 → 曲 10 を終わりまで → 休んで曲 1 へ →
S1 で曲 2 → S2 で曲 1。27 MHz で 6 秒ぶん回すので、5 分ほどかかる。

```bash
# WSL2 の bash (sim のフォルダで)
iverilog -g2012 -s tb_melody -o tb 30-melody-tb.v 30-melody-top.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v
vvp tb
```

```text
  曲 1 の音 0: 表 444、 330.11 Hz (平均律  329.63 Hz、 +2.5 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 1
  曲 1 の音 1: 表 444、 330.11 Hz (平均律  329.63 Hz、 +2.5 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 1
  曲 2 の音 0: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 2
  曲 2 の音 1: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 2
  曲 3 の音 0: 表 488、 349.81 Hz (平均律  349.23 Hz、 +2.9 セント)、長さ 5483 標本 (表から 5483)、LED1〜4 = 3
  曲 3 の音 1: 表 504、 390.62 Hz (平均律  392.00 Hz、 -6.1 セント)、長さ 2671 標本 (表から 2671)、LED1〜4 = 3
  曲 4 の音 0: 表 508、 390.62 Hz (平均律  392.00 Hz、 -6.1 セント)、長さ 6107 標本 (表から 6107)、LED1〜4 = 4
  曲 4 の音 1: 表 584、 442.22 Hz (平均律  440.00 Hz、 +8.7 セント)、長さ 2983 標本 (表から 2983)、LED1〜4 = 4
  曲 5 の音 0: 表 504、 390.62 Hz (平均律  392.00 Hz、 -6.1 セント)、長さ 3763 標本 (表から 3763)、LED1〜4 = 5
  曲 5 の音 1: 表 504、 390.62 Hz (平均律  392.00 Hz、 -6.1 セント)、長さ 3763 標本 (表から 3763)、LED1〜4 = 5
  曲 6 の音 0: 表 3c4、 292.97 Hz (平均律  293.66 Hz、 -4.1 セント)、長さ 4119 標本 (表から 4119)、LED1〜4 = 6
  曲 6 の音 1: 表 3c4、 292.97 Hz (平均律  293.66 Hz、 -4.1 セント)、長さ 4119 標本 (表から 4119)、LED1〜4 = 6
  曲 7 の音 0: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2983 標本 (表から 2983)、LED1〜4 = 7
  曲 7 の音 1: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2983 標本 (表から 2983)、LED1〜4 = 7
  曲 8 の音 0: 表 484、 349.81 Hz (平均律  349.23 Hz、 +2.9 セント)、長さ 2415 標本 (表から 2415)、LED1〜4 = 8
  曲 8 の音 1: 表 3c2、 292.97 Hz (平均律  293.66 Hz、 -4.1 セント)、長さ 1137 標本 (表から 1137)、LED1〜4 = 8
  曲 9 の音 0: 表 508、 390.62 Hz (平均律  392.00 Hz、 -6.1 セント)、長さ 5483 標本 (表から 5483)、LED1〜4 = 9
  曲 9 の音 1: 表 504、 390.62 Hz (平均律  392.00 Hz、 -6.1 セント)、長さ 2671 標本 (表から 2671)、LED1〜4 = 9
  曲 10 の音 0: 表 202、 195.31 Hz (平均律  196.00 Hz、 -6.1 セント)、長さ 1615 標本 (表から 1615)、LED1〜4 = 10
  曲 10 の音 1: 表 342、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 1615 標本 (表から 1615)、LED1〜4 = 10
  曲 1 の音 0: 表 444、 330.11 Hz (平均律  329.63 Hz、 +2.5 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 1
  曲 1 の音 1: 表 444、 330.11 Hz (平均律  329.63 Hz、 +2.5 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 1
  曲 2 の音 0: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 2
  曲 2 の音 1: 表 344、 260.42 Hz (平均律  261.63 Hz、 -8.0 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 2
  曲 1 の音 0: 表 444、 330.11 Hz (平均律  329.63 Hz、 +2.5 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 1
  曲 1 の音 1: 表 444、 330.11 Hz (平均律  329.63 Hz、 +2.5 セント)、長さ 2199 標本 (表から 2199)、LED1〜4 = 1
聞いた曲 10 / 10、終わりまで鳴らした曲 1、曲 10 が終わると曲 1、S1 で曲 2、S2 の後は曲 1
突き合わせた音 94、合わない音 0、LED1〜LED5 が合わない音 0、ボタンで切れた音 (数えない) 9、いちばん大きいずれ 9.6 セント
フレーム 285784、左右の違い 0、±2048 と 0 でない値 0、pa_en = 1
LED0 の点滅: S2 までに 11 回変わり、間隔 0.5000〜0.5000 秒
30-melody-tb.v:134: $finish called at 6096725806663015 (1fs)
```

- どの曲も頭の音が表どおりの高さと長さで鳴り、LED1〜LED4 は曲の番号 (1〜10) になる。曲 10 は終わりまで鳴らして、全部の音が表と合った
- 曲 10 が終わると休んで曲 1 へ進み、S1 で曲 2、S2 で曲 1 の頭に戻る
- S1 や曲替わりで鳴りかけていた音は切れるので、数えない (9 音)
- LED0 は 0.5 秒ごとに変わる

Verilator 5.053 の lint (`-Wall`) は、ファイル名とモジュール名の違い (DECLFILENAME) のほかは何も言わない。
合成・配置配線 (Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179) の結果は次のとおり。

| 見る所 | 結果 |
| --- | --- |
| LUT4・ALU・DFF・IOB | 341・154・115・13 |
| ブロック RAM (BSRAM) | 1 / 46 (曲の表) |
| 掛け算器 (MULT18X18) | 1 (音の長さ) |
| 最高の周波数の見積り | 129.82 MHz (27 MHz で PASS) |

## 見るべき値

| 項目 | 見るべき値 | 実機 (聞いて・見て書く) |
| --- | --- | --- |
| 書き込んだ直後 | 歓喜の歌が鳴る。LED0 が点滅、LED1 だけ点く (曲 1) | 鳴った (2026-12-19) |
| S1 を押す | 次の曲を頭から鳴らす。LED1〜LED4 の番号が 1 つ進む | 10 曲とも鳴り、旋律と速さも合っていた (2026-12-19) |
| 曲が終わる | 1 秒休んで次の曲へ。番号が 1 つ進む | 進んだ (2026-12-19) |
| S2 を押す | 曲 1 の頭に戻る | |

## 出典

自作。ピンと部品の出典は 8-28、I2S の決まりは 15-10 の出典と同じ。旋律の出典は次のとおり。

- 歓喜の歌: [交響曲第9番 (ベートーヴェン) — Wikipedia](https://ja.wikipedia.org/wiki/交響曲第9番_(ベートーヴェン))
- きらきら星: [きらきら星 — Wikipedia](https://ja.wikipedia.org/wiki/きらきら星)
- お正月: [池田小百合「なっとく童謡・唱歌」滝廉太郎](https://www.ne.jp/asahi/sayuri/home/doyobook/doyo00taki.htm) (1901 年の原譜)・[mu-tech「お正月」](https://mu-tech.org/Traditional/shogatsu.html)
- 一月一日: [官報 第 3037 号附録「祝日大祭日歌詞並楽譜」(1893 年、国立国会図書館デジタルコレクション)](https://dl.ndl.go.jp/info:ndljp/pid/2946301/7)・[mu-tech「一月一日」](https://mu-tech.org/Traditional/January_First.html)
- さくらさくら: [Sakura.song.png — Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Sakura.song.png)・[Sakura (ABC 譜)](https://trillian.mit.edu/~jc/music/abc/Japan/Sakura_Am.utf8.abc)
- 荒城の月: [Kōjō no Tsuki — IMSLP](https://imslp.org/wiki/K%C5%8Dj%C5%8D_no_Tsuki_(Taki,_Rentar%C5%8D)) (山田耕筰の補作の譜)・[Moon on the Ruined Castle — flutetunes](https://www.flutetunes.com/tunes.php?id=328)
- ふるさと: [故郷 (唱歌) — Wikipedia](https://ja.wikipedia.org/wiki/故郷_(唱歌))・[pianojuku「ふるさと」](https://pianojuku.info/free-sheet-furusato)
- 春が来た: [春が来た — Wikipedia](https://ja.wikipedia.org/wiki/春が来た)・[pianojuku「春が来た」](https://pianojuku.info/free-sheet-harugakita)
- 夕焼け小焼け: [夕焼小焼 — Wikipedia](https://ja.wikipedia.org/wiki/夕焼小焼)・[pianojuku「夕焼け小焼け」](https://pianojuku.info/fre-sheet-yuyake-koyake/)
- 赤とんぼ: [赤とんぼ (童謡) — Wikipedia](https://ja.wikipedia.org/wiki/赤とんぼ_(童謡))・[pianojuku「赤とんぼ」](https://pianojuku.info/free-sheet-akatonbo)
