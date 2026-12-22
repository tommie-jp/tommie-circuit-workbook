---
book: fpga
chapter: 8
id: 8-33
title: 音にエンベロープを掛ける — 位相の足し算で高さを作り、鳴り始めと減り方をつける
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-19
reviewed: 2026-12-19
---

# 8-33 音にエンベロープを掛ける — 位相の足し算で高さを作り、鳴り始めと減り方をつける

> [!NOTE]
> 2026-12-19 に Tang Nano 20K に書き込んで鳴らした。値が正しいかは、Python のモデルと 1 標本ずつ突き合わせて確かめた (下の「シミュレーションでの確かめ」)。
> 2026-12-19 に実機の試験 (`npm run fpga:hw`。I2S の 3 本と LED をシミュレーションと 1 クロックずつ照合) に合格した。
> **2026-12-22 に足した RGB LED のレベルメーター (8-29) は、実機で確かめていない** (PC のシミュレーションと、ビットストリーム作りまで)。

[8-30](30-melody.md) の曲は、音量が一定の矩形波で鳴る。鳴り始めも終わりも急に切り替わるので、電子音らしく単調に聞こえる。
楽器の音は、叩いた・はじいた瞬間に大きくなり、そのあと減っていく。耳は、この**音量の時間変化 (エンベロープ)** で楽器を聞き分けている。
この題では、8-30 の曲を次の 2 つだけ替えて鳴らす。

- **音の高さを位相の足し算 (DDS) で作る。** 8-30 は矩形波の半周期を標本の整数に丸めたので、高さが平均律から最大 10 セントずれた。
  DDS では、ずれが 0.03 セント未満になる。そこで曲を楽譜の調に戻す
- **音量にエンベロープを掛ける。** 鳴り始めに 2 ms で立ち上げ、0.7 秒の時定数で減らし、音の終わりで 5.5 ms の時定数で消す。ピアノのような「ポーン」という音になる

曲の進め方・ボタン・LED は 8-30 と同じ。

| 時 | 音 | LED |
| --- | --- | --- |
| 動き出した直後 | 曲 1「きらきら星」から鳴らす | LED0 が点滅 (実行中の印)。LED1〜LED4 に曲の番号を 2 進数で出す。RGB LED は音の大きさのメーター |
| 曲が終わる | 1 秒休んで次の曲へ。曲 15 の次は曲 1 | 番号が 1 つ進む |
| S1 を押す | 鳴っている曲を飛ばし、次の曲を頭から | 番号が 1 つ進む |
| S2 を押す | 曲 1 の頭に戻る | 番号が 1 に戻る |

回路とつなぎ方は 8-28 と同じで、スピーカーを `SPEAKER_P` と `SPEAKER_N` の間につなぐ (8-28 の図1 と「接続時の注意」)。足す部品は無い。
前の題と同じ基板をそのまま使い、プログラムだけを替える題なので、AD3・オシロの図は 8-28 を指して載せない。
実体配線図は、ボードの LED の見え方を示す 1 枚 (「RGB LED」の図1) だけ載せる。配線は 8-28 の図1 と同じ。

この題から 8-40 までの 8 題で、曲を楽器らしい音色で鳴らす。

| 題 | 足す物 |
| --- | --- |
| 8-33 (この題) | DDS とエンベロープ |
| [8-34](34-volume.md) | S2 で音量を替える |
| [8-35](35-reverb.md) | 残響と、桁あふれを止める飽和 |
| [8-36](36-chord.md) | 4 声部の和音 (原曲の伴奏) |
| [8-37](37-wave-table.md) | 波形の表 (オルガン・クラリネット・フルート・笙) |
| [8-38](38-karplus-strong.md) | 弦の音 (ギター・チェンバロ・ハープ・琴) |
| [8-39](39-fm.md) | FM 音源 (ピアノ・オルゴール・木琴・鐘) |
| [8-40](40-grand.md) | 8 声部と音栓 (歓喜の歌をオルガンらしく厚くする) |

## 音の高さ — 位相の足し算 (DDS)

24 ビットの数 (位相) を 1 周とみなし、標本ごとに一定の刻み (FTW) を足していく。位相が 1 周する速さが音の周波数になる。

周波数 = FTW × 46 875 ÷ 2<sup>24</sup>、FTW = round(周波数 × 2<sup>24</sup> ÷ 46 875)

FTW を 1 変えると、周波数は 46 875 ÷ 2<sup>24</sup> = 0.0028 Hz 変わる。丸めのずれは、表の 63 音 (C3〜D8) のどれでも 0.03 セント未満で、耳では分からない。
矩形波は位相の最上位ビットそのもの (1 なら +2048、0 なら −2048)。

| 音 | 平均律 | FTW | 出る周波数 | ずれ (セント) |
| --- | --- | --- | --- | --- |
| C3 | 130.81 Hz | 46 820 | 130.814 Hz | +0.010 |
| C4 | 261.63 Hz | 93 639 | 261.624 Hz | −0.008 |
| A4 | 440.00 Hz | 157 482 | 440.000 Hz | −0.002 |
| C5 | 523.25 Hz | 187 279 | 523.251 Hz | +0.001 |
| A5 | 880.00 Hz | 314 964 | 879.999 Hz | −0.002 |

8-30 は丸めのずれが大きい音を避けて 10 曲の調を下げた。この題はずれを気にしなくてよいので、`33-envelope-gen.py` が 8-30 の曲の表を下げた分だけ上げ、楽譜の調に戻す
(エリーゼのためにはイ短調、トルコ行進曲はイ短調、家路は変ニ長調、など)。同じスクリプトが、音の番号から FTW を引く 64 語の表も書く。

| ファイル | 中身 |
| --- | --- |
| `33-envelope-songs.hex` | 曲の表。形は 8-30 と同じ (1 語 12 ビット = 音の番号 6 ビット + 長さ 6 ビット) |
| `33-envelope-ftw.hex` | 音の番号 (MIDI の番号 − 47) → FTW (24 ビット) |

## エンベロープ

音量 `level` (0〜65 535) を標本ごとに 1 回計算し、矩形波に掛ける。出す値 = 矩形波 × `level` ÷ 65 536。

| 段 | 入る時 | 1 標本の計算 | この題の値 |
| --- | --- | --- | --- |
| 立ち上がり (ATTACK) | 音を読んだ標本 (`trig`) | `level += atk`。65 535 に届いたら減衰へ | `atk` = 700 → 94 標本 = 2.0 ms |
| 減衰 (DECAY) | 立ち上がりの後 | `level -= (level − sus) >> dec`。`sus` へ指数で近づく | `dec` = 15 → 時定数 2<sup>15</sup> 標本 = 0.70 秒、`sus` = 0 |
| 離した後 (RELEASE) | 音の終わりの 0.03 秒 (`gate` が 0) | `level -= level >> rel` | `rel` = 8 → 時定数 2<sup>8</sup> 標本 = 5.5 ms |

- **掛け算の代わりにシフトで減らす。** `level >> 15` を引くと、毎標本 1/32 768 ずつ減り、指数の減り方になる。時定数は 2<sup>15</sup> 標本 = 0.70 秒
- **音量は小数を足して 32 ビットで持つ。** 上の 16 ビットが `level`、下の 16 ビットが小数。16 ビットのままだと、`level − sus` が 2<sup>15</sup> を切った所で `>> 15` が 0 になり、減衰が止まる (`sus` = 0 なら 32 767 = −6 dB で止まる)。小数があれば、0 の近くまで減り続ける
- **立ち上がりは 0 に戻さない。** 鳴っている音に次の音が来ても、今の音量から上げる。0 に落とすと「プツッ」と鳴る
- `sus` を 0 にすると、ピアノのように消えていく音。オルガンのように押している間は鳴り続ける音は、`sus` を大きくする (8-37)
- 8-30 の音の切り替わりの「プツッ」は、立ち上がりの 2 ms と離した後の 5.5 ms で消える

## Verilog

`33-envelope-env.v`。エンベロープの 1 標本ぶんの計算 (`env_step`) と、それにレジスタを付けた `envelope`。
`env_step` を分けてあるのは、8-36 で 1 つの計算を 4 声部に使い回す (時分割) ため。

```verilog
// エンベロープ (音量の時間変化)。標本ごと (tick) に 1 回動く。音量 level は 0〜65 535 (65 535 で波をそのまま出す)。
//   - trig が 1 の標本で立ち上がり (ATTACK) に入る。音量は 0 に戻さず、今の値から上げる (鳴っている音を切らない)
//   - 立ち上がり: 毎標本 atk を足し、65 535 に届いたら減衰 (DECAY) へ
//   - 減衰: 毎標本 (level - sus) の 1/2^dec を引く。sus へ指数で近づく。時定数は 2^dec 標本
//   - gate が 0 になったら離した後 (RELEASE): 毎標本 level の 1/2^rel を引き、0 へ指数で近づく
//   - 音量は下に 16 ビットの小数を足した 32 ビットで計算する。16 ビットのままだと、(level - sus) が 2^dec より小さくなった所で
//     引く量が 0 になり、減衰が止まる (dec = 15・sus = 0 なら -6 dB で止まる)。小数があれば、差が 0.5 LSB を切るまで減る
// 引数 (atk・dec・sus・rel) はポートにして、曲ごと・音色ごとに替えられるようにしてある
//
// env_step は 1 標本ぶんの計算だけ (状態を持たない)。8-36 は 1 つの env_step を声部の数だけ順に使い回す (時分割)
module env_step (
    input      [1:0]  st,              // 今の段 (0 = RELEASE、1 = ATTACK、2 = DECAY)
    input      [31:0] level,           // 今の音量 (上 16 ビットが整数、下 16 ビットが小数)
    input             trig,            // 音の鳴り始め
    input             gate,            // 1 の間は鳴らしている
    input      [15:0] atk,             // 立ち上がりで毎標本足す量
    input      [3:0]  dec,             // 減衰の時定数 2^dec 標本
    input      [15:0] sus,             // 減衰が近づく値 (保持の音量)
    input      [3:0]  rel,             // 離した後の時定数 2^rel 標本
    output reg [1:0]  st_n,            // 次の標本の段
    output reg [31:0] level_n          // 次の標本の音量
);
    localparam [1:0] RELEASE = 2'd0, ATTACK = 2'd1, DECAY = 2'd2;
    wire [32:0] up    = {1'b0, level} + {1'b0, atk, 16'd0};
    wire [31:0] above = (level > {sus, 16'd0}) ? level - {sus, 16'd0} : 32'd0;
    wire [31:0] fall  = level >> rel;

    always @* begin
        st_n = st; level_n = level;
        if (trig)
            st_n = ATTACK;
        else case (st)
            ATTACK:
                if (!gate) st_n = RELEASE;
                else if (up[32]) begin level_n = 32'hFFFF_0000; st_n = DECAY; end
                else level_n = up[31:0];
            DECAY:
                if (!gate) st_n = RELEASE;
                else level_n = level - (above >> dec);
            default:                           // RELEASE。level >> rel が 0 になったら (ごく小さい音量) 0 にする
                level_n = (fall != 32'd0) ? level - fall : 32'd0;
        endcase
    end
endmodule

// 1 声部ぶんのエンベロープ (8-33〜8-35)。env_step に、段と音量のレジスタを付けた物
module envelope (
    input             clk,
    input             clr,             // 1 の間、音量を 0 にして止める (S2)
    input             tick,            // 1 標本に 1 回
    input             trig,
    input             gate,
    input      [15:0] atk,
    input      [3:0]  dec,
    input      [15:0] sus,
    input      [3:0]  rel,
    output     [15:0] level            // 音量の整数の部分
);
    reg  [1:0]  st;
    reg  [31:0] lv;                    // 小数つきの音量
    wire [1:0]  st_n;
    wire [31:0] level_n;
    initial begin st = 2'd0; lv = 32'd0; end

    env_step u_step (.st(st), .level(lv), .trig(trig), .gate(gate),
                     .atk(atk), .dec(dec), .sus(sus), .rel(rel), .st_n(st_n), .level_n(level_n));

    always @(posedge clk) begin
        if (clr) begin
            st <= 2'd0; lv <= 32'd0;
        end else if (tick) begin
            st <= st_n; lv <= level_n;
        end
    end
    assign level = lv[31:16];
endmodule
```

`33-envelope-top.v`。8-30 の `top.v` から、矩形波の作り方と音量の掛け算を替えた。

```verilog
// Tang Nano 20K の最上位。8-30 の曲を、音量の時間変化 (エンベロープ) のついた音で鳴らす。
//   - 音の高さは位相の足し算 (DDS): 24 ビットの位相に、標本ごとに音の番号の刻み (FTW) を足す。矩形波は位相の最上位ビット
//   - 音量は envelope (33-envelope-env.v): 鳴り始めに 2 ms で立ち上げ、0.7 秒の時定数で減らし、音の終わりの 0.03 秒で消す
//   - 出す値 = 矩形波 (±2048) × 音量 ÷ 65 536。矩形波の大きさは 8-30 と同じ
//   - 曲の表は 8-30 の表を元の調に戻した物 (33-envelope-songs.hex)。曲の進め方・ボタン・LED は 8-30 と同じ
//   - ボードの RGB LED は、出す音の大きさのレベルメーター (8-29 の level_meter)
// I2S の送り手は 15-10 の i2s_tx
module top #(
    parameter        SONGS  = "33-envelope-songs.hex", // 曲の表のファイル
    parameter        FTWS   = "33-envelope-ftw.hex",   // 音の番号から FTW を引く表
    parameter        SCALE  = 1,           // テンポを何倍にするか (テストベンチで速めるため。実機は 1)
    parameter [19:0] GAP    = 20'd1406,    // 音の終わりの、離した後 (RELEASE) の時間。0.03 秒
    parameter [19:0] PAUSE  = 20'd46875,   // 曲の終わりから次の曲まで。1 秒
    parameter [8:0]  DEB    = 9'd469,      // ボタンを読む間隔。0.01 秒 (チャタリングをまたぐ)
    parameter [14:0] BLINK  = 15'd23438,   // LED0 の点滅の半周期。0.5 秒
    parameter [15:0] ATK    = 16'd700,     // 立ち上がりで毎標本足す量。65 535 ÷ 700 = 94 標本 = 2 ms
    parameter [3:0]  DEC    = 4'd15,       // 減衰の時定数 2^15 標本 = 0.70 秒
    parameter [15:0] SUS    = 16'd0,       // 減衰が近づく音量 (0 = ピアノのように消えていく)
    parameter [3:0]  REL    = 4'd8         // 離した後の時定数 2^8 標本 = 5.5 ms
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

    localparam       PLAY = 1'b0;          // 曲を鳴らしている
    localparam       WAIT = 1'b1;          // 曲の終わりの休み

    reg [11:0] rom [0:1023];               // 曲の表。上の 6 ビットが音の番号、下の 6 ビットが長さ (16 分音符の数)
    initial $readmemh(SONGS, rom, 0, WORDS - 1);
    reg [23:0] ftw_rom [0:63];             // 音の番号 → FTW
    initial $readmemh(FTWS, ftw_rom);

    reg [1:0]  b1, b2;                     // ボタンを 2 段で受ける
    reg [8:0]  dcnt;                       // ボタンを読む間隔を数える
    reg        btn, press;                 // 10 ms ごとに読んだ S1、押した瞬間 (1 標本だけ 1)
    reg [3:0]  song;                       // 曲の番号 - 1 (0〜14)
    reg        state;
    reg [9:0]  addr;                       // 曲の表の番地
    reg [11:0] word;                       // 表から読んだ語 (クロックで読む。BSRAM に入る)
    reg [5:0]  note;                       // 鳴らしている音の番号 (0 = 休み)
    reg [19:0] rem;                        // 今の音 (か休み) の残りの標本の数
    reg        trig;                       // 音を読んだ次の標本だけ 1 (エンベロープの立ち上がりの合図)
    reg [23:0] ftw;                        // 今の音の FTW (クロックで読む)
    reg [23:0] phase;                      // 位相。1 周が 2^24
    reg signed [15:0] sample;
    reg [14:0] bcnt;                       // LED0 の点滅の時間を数える
    reg        blink;                      // 1 で LED0 が点く
    wire       tick;
    wire [15:0] level;
    initial begin
        b1 = 2'b00; b2 = 2'b11;            // 動き出した直後の 2 クロックは、S2 を押したのと同じ扱い (8-29)
        dcnt = 9'd0; btn = 1'b0; press = 1'b0; song = 4'd0; state = PLAY; word = 12'd0; ftw = 24'd0;
        addr = 10'd0; note = 6'd0; rem = 20'd0; trig = 1'b0; phase = 24'd0; sample = 16'sd0; bcnt = 15'd0; blink = 1'b1;
    end

    // 番地と音の番号は tick の時にしか変わらず、次の tick は 576 クロック後。1 クロック遅れて読んでも間に合う
    always @(posedge clk) word <= rom[addr];
    always @(posedge clk) ftw  <= ftw_rom[note];

    wire [3:0] next = (song == NSONG - 4'd1) ? 4'd0 : song + 4'd1;
    wire       gate = (state == PLAY) & (note != 6'd0) & (rem >= GAP);

    envelope u_env (.clk(clk), .clr(b2[1]), .tick(tick), .trig(trig), .gate(gate),
                    .atk(ATK), .dec(DEC), .sus(SUS), .rel(REL), .level(level));

    // 矩形波 (±2048) × 音量。符号つき 13 ビット × 符号なし 16 ビットの掛け算 (DSP 1 個)
    wire signed [12:0] wave = phase[23] ? 13'sd2048 : -13'sd2048;
    /* verilator lint_off UNUSEDSIGNAL */      // 下の 16 ビットは ÷ 65 536 で捨てる
    wire signed [31:0] prod = wave * $signed({1'b0, level});
    /* verilator lint_on UNUSEDSIGNAL */

    always @(posedge clk) begin
        b1 <= {b1[0], s1};
        b2 <= {b2[0], s2};
        if (b2[1]) begin                   // S2: 始めに戻る
            dcnt <= 9'd0; btn <= 1'b0; press <= 1'b0; song <= 4'd0; state <= PLAY;
            addr <= 10'd0; note <= 6'd0; rem <= 20'd0; trig <= 1'b0; phase <= 24'd0; sample <= 16'sd0; bcnt <= 15'd0; blink <= 1'b1;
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
            trig <= 1'b0;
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
                trig <= (word[11:6] != 6'd0);
            end

            // 音: 位相を進め、矩形波に音量を掛ける
            phase  <= phase + ftw;
            sample <= prod[31:16];         // ÷ 65 536 (切り捨ては負の向き)。-2048〜2047 に収まる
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

- **FTW の表もクロックで読む** (`ftw <= ftw_rom[note]`)。音の番号は `tick` の時にしか変わらないので、1 クロック遅れて読んでも間に合う
- **掛け算は 13 ビット × 17 ビット** (矩形波 × 符号を付けた音量)。FPGA の掛け算器 (DSP) 1 個に入る。下の 16 ビットは ÷ 65 536 で捨てるので、Verilator の未使用の警告を `lint_off` で止めた
- **`trig` は休みでは立てない。** 休みの間は `gate` も 0 なので、前の音が離した後の時定数で消える

合成から書き込みまでは 8-30 と同じ 4 手。リポジトリの `06-fpga/08-fpga-board/sim/` のファイルをそのまま使う。
I2S の送り手 `i2s_tx` は 15-10 の物 (`06-fpga/15-tang-nano/sim/10-i2s-audio-i2s.v`)、制約ファイル `33-envelope.cst` は 8-30 の物と同じ中身。

```bash
# WSL2 の bash (06-fpga/08-fpga-board/sim のフォルダで)
python3 -I 33-envelope-gen.py         # 曲の表と FTW の表を書く (リポジトリには書いた物も置いてある)
yosys -p "read_verilog -sv 33-envelope-top.v 33-envelope-env.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v 29-level-meter.v ../../07-serial/sim/12-ws2812.v; synth_gowin -top top -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=33-envelope.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

## RGB LED

ボードの RGB LED は、アンプへ送る音の大きさのレベルメーター。[8-29](../08-fpga-board/29-beep-button.md) の `level_meter` (`29-level-meter.v`) に、
I2S へ出す標本 `sample` と標本の合図 `tick` をつなぐ。ピークの追い方と色の並び (緑 → 黄 → 赤) は 8-29 の「RGB LED のレベルメーター」。
音の頭は振幅 2048 (−24.1 dBFS) で緑に点き、音が減るのにつれてメーターも暗くなる (メーターが下がる速さは 20 dB で約 1.5 秒)。
図1 は、曲 3 を鳴らしている間のボードの LED。3 は 2 進数で 0011 なので LED1 と LED2 が点き、LED0 は点滅、RGB LED は緑。LED の周りだけを切り抜いて描いた。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/33-envelope.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図1 曲 3 を鳴らしている間 (LED の周り)
board: full
view: U1.LED U1.WS2812
parts:
  U1: tang-nano-20k @ b10 led=1,2 blink=0 rgb=green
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

エンベロープの値は耳でしか分からないので、**同じ計算を Python で書いたモデル** (`33-envelope-model.py`) と、Verilog の出した標本を 1 つずつ突き合わせる。

1. テストベンチ (`33-envelope-tb.v`) が、標本ごとの値と、ボタンを変えた標本の番号を `33-envelope-dump.txt` に書く。
   I2S の線も受け手と同じ読み方で読み、内部の標本と同じ並び (1 フレーム遅れ) で出ているかを見る
2. モデルが同じ筋書きで同じ計算をし、全部の標本が一致するかを見る。曲の始めの番地と 16 分音符の長さは `33-envelope-top.v` から読むので、曲を足してもモデルは直さなくてよい

テンポだけ 50 倍速にし (`SCALE = 50`)、音の高さ・エンベロープ・ボタンを読む 10 ms は本物のまま。筋書きは、曲 1 を終わりまで → 休んで曲 2 → S1 で曲 3 → S2 で曲 1 の頭。

```bash
# WSL2 の bash (06-fpga/08-fpga-board/sim のフォルダで)
iverilog -g2012 -s tb_envelope -o tb 33-envelope-tb.v 33-envelope-top.v 33-envelope-env.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v \
    29-level-meter.v ../../07-serial/sim/12-ws2812.v
vvp -n tb
python3 -I 33-envelope-model.py check 33-envelope-dump.txt
```

```text
標本 35343、曲 1 の後は曲 2、S1 で曲 3、S2 で曲 1
I2S で読んだフレーム 35342: 内部の標本と食い違い 0 (1 フレーム遅れ、S2 を押したフレームを除く)、左右の違い 0、pa_en = 1
RGB LED の色の標本 (消・緑・黄系・赤): 6 35337 0 0、色の表の番号の最大 88、WS2812 へ送ったビットの 1 は 54792 回
33-envelope-tb.v:118: $finish called at 753984038123103 (1fs)
モデルと突き合わせた標本 35343、全部一致 (0 でない標本 34867、いちばん大きい値 2048)
```

- 35 343 標本が全部モデルと一致した。いちばん大きい値は 2048 で、8-30 の矩形波と同じ大きさ
- S2 を押したフレームだけは、`sample` が `tick` を待たずに 0 になるので数えない
- RGB LED は始めの 6 標本のほかは緑 (色の表の番号の最大 88 = −24.1 dBFS)。WS2812 へは送り続けている

PC で聞くには、モデルから WAV を書き出す。`all` なら 15 曲を続けて、曲の番号ならその曲だけを書く。PC で聞きやすいよう、値を 8 倍 (+18 dB) にして書く。

```bash
# WSL2 の bash (06-fpga/08-fpga-board/sim のフォルダで)
python3 -I 33-envelope-model.py wav 33-envelope.wav all   # 15 曲を続けて
python3 -I 33-envelope-model.py wav song03.wav 3          # 曲 3 (エリーゼのために) だけ
```

Verilator 5.053 の lint (`-Wall`) は、ファイル名とモジュール名の違い (DECLFILENAME) のほかは何も言わない。
合成・配置配線 (OSS CAD Suite 2026-12-20 の Yosys 0.72+34・nextpnr-himbaechel 0.11.1-218) の結果は次のとおり。

| 見る所 | 結果 |
| --- | --- |
| LUT4・ALU・DFF・IOB | 1 167・338・279・14 (レベルメーターを足す前は 672・234・210・13) |
| ブロック RAM (BSRAM) | 1 / 46 (曲の表) |
| 掛け算器 (MULT18X18) | 2 (音の長さ・音量) |
| 最高の周波数の見積り | 119.35 MHz (27 MHz で PASS。レベルメーターを足す前は 152.37 MHz) |

## 見るべき値

| 項目 | 見るべき値 | 実機 (聞いて・見て書く) |
| --- | --- | --- |
| 書き込んだ直後 | きらきら星が「ポーン」という減っていく音で鳴る。LED0 が点滅、LED1 だけ点く | |
| 音の切り替わり | 8-30 で聞こえた「プツッ」が無い | |
| 調 | エリーゼのために・トルコ行進曲などが 8-30 より高い (楽譜の調) | |
| S1・S2・曲の終わり | 8-30 と同じ | |
| RGB LED | 音の頭で緑に点き、音が減るのにつれて暗くなる | 未確認 |

## 出典

自作。ピンと部品の出典は 8-28、I2S の決まりは 15-10、曲の出典は 8-30 と同じ。

参考: [Direct digital synthesis — Wikipedia](https://en.wikipedia.org/wiki/Direct_digital_synthesis)・[Envelope (music) — Wikipedia](https://en.wikipedia.org/wiki/Envelope_(music))
