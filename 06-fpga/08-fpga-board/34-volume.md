---
book: fpga
chapter: 8
id: 8-34
title: S2 で音量を替える — 6 dB おきの 5 段、短押しと長押しを分ける
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-19
reviewed: 2026-12-19
---

# 8-34 S2 で音量を替える — 6 dB おきの 5 段、短押しと長押しを分ける

> [!NOTE]
> 2026-12-19 に Tang Nano 20K に書き込み、S2 で音量の段と LED の棒グラフが替わることを確かめた。値が正しいかは、Python のモデルと 1 標本ずつ突き合わせて確かめた。
> 2026-12-19 に実機の試験 (`npm run fpga:hw`。I2S の 3 本と LED をシミュレーションと 1 クロックずつ照合) に合格した。
> **2026-12-22 に足した RGB LED のレベルメーター (8-29) は、実機で確かめていない** (PC のシミュレーションと、ビットストリーム作りまで)。

[8-33](33-envelope.md) の曲に、音量のつまみの代わりを足す。ボードのボタンは S1 と S2 の 2 つしかなく、S1 は「次の曲」に使っている。
そこで S2 を、**短く押すと音量・1 秒押し続けると始めに戻る**の 2 通りに使い分ける。

| 操作 | 音 | LED |
| --- | --- | --- |
| 動き出した直後 | 曲 1 から 0 dB で鳴らす | 8-33 と同じ (LED0 が点滅、LED1〜LED4 に曲の番号) |
| S2 を短く押して離す | 音量を 1 段上げる。−12・−6・0・+6・+12 dB の 5 段で、+12 dB の次は −12 dB | 1 秒、LED1〜LED5 を音量の棒グラフにする (−12 dB で 1 個、+12 dB で 5 個) |
| S2 を 1 秒押し続ける | 曲 1 の頭・0 dB に戻る (押し続けても 1 回だけ) | 曲の番号に戻る |
| S1 を押す | 次の曲を頭から (8-33 と同じ) | 番号が 1 つ進む |

ボードには UPDATE のボタンもあるが、これは書き込み用の USB マイコン (BL616) の更新のボタンで、FPGA からは読めない (ボードの回路図では確かめていない)。

回路とつなぎ方は 8-28 と同じで、足す部品は無い。前の題と同じ基板をそのまま使い、プログラムだけを替える題なので、AD3・オシロの図は 8-28 を指して載せない。
実体配線図は、ボードの LED の見え方を示す 1 枚 (「RGB LED」の図1) だけ載せる。配線は 8-28 の図1 と同じ。

## 音量の段

音量は倍率 `gain` で持ち、4096 を 1 倍 (0 dB) とする。段 `vol` (0〜4) の目標は `1024 << vol` で、1 段ごとに 2 倍 = +6 dB。

| 段 `vol` | 目標の `gain` | 倍率 | 音量 | いちばん大きい値 |
| --- | --- | --- | --- | --- |
| 0 | 1 024 | 1/4 | −12 dB | ±512 |
| 1 | 2 048 | 1/2 | −6 dB | ±1 024 |
| 2 (始め) | 4 096 | 1 | 0 dB | ±2 048 (8-33 と同じ) |
| 3 | 8 192 | 2 | +6 dB | ±4 096 |
| 4 | 16 384 | 4 | +12 dB | ±8 192 |

- 出す値 = 8-33 の値 × `gain` ÷ 4096。+12 dB でも ±8 192 で、16 ビット (±32 767) に十分収まる
- **音量は急に替えない。** 毎標本、(目標 − 今の `gain`) の 1/256 ずつ近づける。時定数は 256 標本 = 5.5 ms。急に 2 倍にすると、波の途中で段がつき「プツッ」と鳴る
- 差が 256 より小さくなると 1/256 が 0 になって止まるので、そこからは 1 ずつ近づける。目標へ一度に跳ぶと、上げる最後に段がつく (−12 dB から −6 dB なら 1 793 → 2 048 で約 1.2 dB)。下げる向きは、算術シフトの 1/256 が −1 より 0 に寄らないので、そのまま目標に届く

## 短押しと長押し

S2 も S1 と同じく 10 ms ごとに読む (チャタリングを除く)。押している間は 10 ms の数 `hold` を数え、100 (1 秒) で止める。

- `hold` が 100 に届いた標本で、始めに戻る (`long_hit`)。`hold` は 100 のまま止めるので、押し続けてももう戻さない
- 離した時に `hold` が 100 に届いていなければ短押しで、音量を 1 段上げる (`bump`)。**押した時でなく離した時に数える**ので、長押しの最初で音量が替わらない
- 長押しで戻った後に離しても、`hold` が 100 なので音量は替えない

## Verilog

`34-volume-top.v`。8-33 の `top.v` に、S2 の読み方・音量・棒グラフを足した。エンベロープ (`33-envelope-env.v`) と I2S の送り手は 8-33 と同じ。

```verilog
// Tang Nano 20K の最上位。8-33 の曲に、S2 で音量を替える働きを足す。
//   - S2 を短く押して離すと、音量を 1 段上げる (-12・-6・0・+6・+12 dB の 5 段。+12 dB の次は -12 dB)。電源を入れた直後は 0 dB
//   - S2 を 1 秒押し続けると、電源を入れた直後と同じ状態 (曲 1 の頭・0 dB) に戻る。押し続けても 1 回だけ
//   - 音量は急に替えず、毎標本 (目標 - 今) の 1/256 ずつ近づける (時定数 5.5 ms)。急に替えると「プツッ」と鳴る
//   - 音量を替えたら 1 秒、LED1〜LED5 を音量の棒グラフにする (-12 dB で 1 個、+12 dB で 5 個)
//   - S2 は S1 と同じく 10 ms ごとに読む (チャタリングを除く)。音と曲の進め方は 8-33 と同じ
//   - ボードの RGB LED は、出す音の大きさのレベルメーター (8-29 の level_meter)
// I2S の送り手は 15-10 の i2s_tx、エンベロープは 8-33 の envelope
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
    parameter [3:0]  REL    = 4'd8,        // 離した後の時定数 2^8 標本 = 5.5 ms
    parameter [6:0]  LONG   = 7'd100,      // S2 の長押し。ボタンを読む間隔 (10 ms) の 100 回 = 1 秒
    parameter [15:0] SHOW   = 16'd46875    // 音量を替えた後、LED を棒グラフにする時間。1 秒
) (
    input        clk,                      // 4 番ピン。ボードの 27 MHz
    input        s1,                       // 88 番ピン。ボタン S1 (押すと 1)。次の曲へ
    input        s2,                       // 87 番ピン。ボタン S2 (押すと 1)。短く押すと音量、1 秒で始めに戻る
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
    reg        btn2;                       // 10 ms ごとに読んだ S2
    reg [6:0]  hold;                       // S2 を押し続けている時間 (10 ms の数。LONG で止める)
    reg [2:0]  vol;                        // 音量の段 0〜4 (-12・-6・0・+6・+12 dB)
    reg [14:0] gain;                       // 今の音量の倍率。4096 で 1 倍 (0 dB)。目標は 1024 << vol
    reg [15:0] show;                       // LED を棒グラフにする残りの標本の数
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
        b1 = 2'b00; b2 = 2'b00; btn2 = 1'b0; hold = 7'd0; vol = 3'd2; gain = 15'd4096; show = 16'd0;
        dcnt = 9'd0; btn = 1'b0; press = 1'b0; song = 4'd0; state = PLAY; word = 12'd0; ftw = 24'd0;
        addr = 10'd0; note = 6'd0; rem = 20'd0; trig = 1'b0; phase = 24'd0; sample = 16'sd0; bcnt = 15'd0; blink = 1'b1;
    end

    // 番地と音の番号は tick の時にしか変わらず、次の tick は 576 クロック後。1 クロック遅れて読んでも間に合う
    always @(posedge clk) word <= rom[addr];
    always @(posedge clk) ftw  <= ftw_rom[note];

    wire [3:0] next = (song == NSONG - 4'd1) ? 4'd0 : song + 4'd1;
    wire       gate = (state == PLAY) & (note != 6'd0) & (rem >= GAP);

    wire deb      = (dcnt == DEB - 9'd1);  // ボタンを読む標本 (10 ms に 1 回)
    wire long_hit = tick & deb & b2[1] & (hold == LONG - 7'd1);   // S2 を押して 1 秒たった標本
    wire bump     = deb & ~b2[1] & btn2 & (hold != LONG);         // S2 を 1 秒より短く押して離した標本

    envelope u_env (.clk(clk), .clr(long_hit), .tick(tick), .trig(trig), .gate(gate),
                    .atk(ATK), .dec(DEC), .sus(SUS), .rel(REL), .level(level));

    // 矩形波 (±2048) × 音量。符号つき 13 ビット × 符号なし 16 ビットの掛け算 (DSP 1 個)
    wire signed [12:0] wave = phase[23] ? 13'sd2048 : -13'sd2048;
    /* verilator lint_off UNUSEDSIGNAL */      // 下の 16 ビットは ÷ 65 536、下の 12 ビットは ÷ 4096 で捨てる
    wire signed [31:0] prod = wave * $signed({1'b0, level});
    wire signed [31:0] loud = $signed(prod[31:16]) * $signed({1'b0, gain});   // 8-33 の値 × 音量 (掛け算器をもう 1 個)。切り出すと符号なしになるので $signed で包む
    /* verilator lint_on UNUSEDSIGNAL */

    // 音量の目標と、今の倍率から目標までの差
    wire [14:0]        target = 15'd1024 << vol;
    wire signed [15:0] diff   = $signed({1'b0, target}) - $signed({1'b0, gain});
    wire signed [15:0] step   = diff >>> 8;

    always @(posedge clk) begin
        b1 <= {b1[0], s1};
        b2 <= {b2[0], s2};
        if (long_hit) begin                // S2 を 1 秒: 電源を入れた直後と同じ状態に戻る
            dcnt <= 9'd0; btn <= 1'b0; press <= 1'b0; song <= 4'd0; state <= PLAY;
            addr <= 10'd0; note <= 6'd0; rem <= 20'd0; trig <= 1'b0; phase <= 24'd0; sample <= 16'sd0; bcnt <= 15'd0; blink <= 1'b1;
            vol <= 3'd2; gain <= 15'd4096; show <= 16'd0;
            btn2 <= 1'b1; hold <= LONG;    // 押し続けても、もう戻さない。離しても音量は替えない
        end else if (tick) begin           // 1 標本に 1 回
            // LED0 の点滅
            if (bcnt == BLINK - 15'd1) begin
                bcnt  <= 15'd0;
                blink <= ~blink;
            end else
                bcnt <= bcnt + 15'd1;

            // S1 は 10 ms ごとに読む。前に読んだ値が 0 で今が 1 なら、押した瞬間
            press <= 1'b0;
            if (deb) begin
                dcnt  <= 9'd0;
                btn   <= b1[1];
                press <= b1[1] & ~btn;
                // S2: 押している間は時間を数える (LONG で止める)。離したら 0 に戻す
                btn2 <= b2[1];
                hold <= b2[1] ? ((hold == LONG) ? LONG : hold + 7'd1) : 7'd0;
            end else
                dcnt <= dcnt + 9'd1;

            // S2 を短く押して離したら、音量を 1 段上げ、LED を 1 秒棒グラフにする
            if (bump) begin
                vol  <= (vol == 3'd4) ? 3'd0 : vol + 3'd1;
                show <= SHOW;
            end else if (show != 16'd0)
                show <= show - 16'd1;

            // 音量を目標に近づける。差の 1/256 ずつ、差が 256 より小さくなったら 1 ずつ (段が付かないように)
            gain <= (step != 16'sd0) ? gain + step[14:0] : (diff != 16'sd0) ? gain + 15'd1 : gain;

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
            sample <= loud[27:12];         // ÷ 4096。-8192〜8191 に収まる (+12 dB で 8-33 の 4 倍)
        end
    end

    i2s_tx u_i2s (.clk(clk), .left(sample), .right(sample),
                  .bclk(bclk), .lrclk(lrclk), .din(din), .tick(tick));

    wire [3:0] num = song + 4'd1;          // 曲の番号 (1〜15)
    assign pa_en = 1'b1;
    wire [4:0] bar = 5'b11111 >> (3'd4 - vol);   // 音量の棒グラフ (-12 dB で LED1 だけ、+12 dB で LED1〜LED5)
    // LED0 は点滅。LED1〜LED5 は、音量を替えた後の 1 秒は棒グラフ、ほかは曲の番号 (LED1〜LED4) と消えた LED5
    assign led_n = ~{(show != 16'd0) ? bar : {1'b0, num}, blink};

    level_meter u_meter (.clk(clk), .tick(tick), .sample(sample), .rgb(rgb));   // RGB LED: 出す音の大きさ (8-29)
endmodule
```

- **音量の掛け算は掛け算器をもう 1 個使う** (`loud`)。8-33 の `prod[31:16]` を `$signed` で包んでから掛ける。範囲を切り出した値 (`x[31:16]`) は、元が符号つきでも Verilog では符号なしになるので、包まないと負の値が大きな正の値になる
- **S2 はリセットの代わりをやめた。** 8-33 までは S2 を押している間ずっと止めていたが、ここでは 1 秒たった標本 (`long_hit`) で 1 回だけ戻す。エンベロープの `clr` もこの標本だけ
- LED は `show` が 0 でない 1 秒の間だけ棒グラフで、ほかは 8-33 と同じ曲の番号

合成から書き込みまでは 8-33 と同じ (`33-envelope-top.v` を `34-volume-top.v` に替える)。

```bash
# WSL2 の bash (06-fpga/08-fpga-board/sim のフォルダで)
yosys -p "read_verilog -sv 34-volume-top.v 33-envelope-env.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v 29-level-meter.v ../../07-serial/sim/12-ws2812.v; synth_gowin -top top -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=33-envelope.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

## RGB LED

ボードの RGB LED は、アンプへ送る音の大きさのレベルメーター。[8-29](../08-fpga-board/29-beep-button.md) の `level_meter` (`29-level-meter.v`) に、
I2S へ出す標本 `sample` と標本の合図 `tick` をつなぐ。ピークの追い方と色の並び (緑 → 黄 → 赤) は 8-29 の「RGB LED のレベルメーター」。
色は音量の段で替わる。0 dB では 8-33 と同じ緑 (−24 dBFS)、+12 dB ではいちばん大きい値 8 188 が −12 dBFS で、緑に赤が少し混ざった黄緑 (色の表の番号 103)。−12 dB では −36 dBFS で暗い緑。
図1 は、S2 で +12 dB に上げた直後のボードの LED。LED1〜LED5 の 5 個が音量の棒グラフ、LED0 は点滅、RGB LED は黄緑。LED の周りだけを切り抜いて描いた。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/34-volume.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図1 +12 dB に上げた直後 (LED の周り)
board: full
view: U1.LED U1.WS2812
parts:
  U1: tang-nano-20k @ b10 led=1,2,3,4,5 blink=0 rgb=#0b4000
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

8-33 と同じく、テストベンチ (`34-volume-tb.v`) が標本を書き、Python のモデル (`34-volume-model.py`) が 1 標本ずつ突き合わせる。
モデルは 8-33 のモデルを読み込み、S2 と音量だけを足してある。テストベンチは LED の棒グラフと、S2 の短押し・長押しの効き方も見る。

テンポは 10 倍速 (`SCALE = 10`)。筋書きは、曲 1 の途中で S2 を短く 3 回 (0 → +6 → +12 → −12 dB) → S1 で曲 2 → S2 を 1.2 秒 (曲 1 の頭・0 dB に戻る)。

```bash
# WSL2 の bash (06-fpga/08-fpga-board/sim のフォルダで)
iverilog -g2012 -s tb_volume -o tb 34-volume-tb.v 34-volume-top.v 33-envelope-env.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v \
    29-level-meter.v ../../07-serial/sim/12-ws2812.v
vvp -n tb
python3 -I 34-volume-model.py check 34-volume-dump.txt
```

```text
S2 を短く押した: 音量の段 3、LED5〜LED1 = 01111
S2 を短く押した: 音量の段 4、LED5〜LED1 = 11111
S2 を短く押した: 音量の段 0、LED5〜LED1 = 00001
棒グラフが合わない回 0、1 秒後の LED5〜LED1 = 00001 (曲 1)
S1 の後: 曲 2・音量の段 0・LED5〜LED1 = 00010
S2 を 1.2 秒押した後: 曲 1・音量の段 2・LED5〜LED1 = 00001
標本 129605。I2S で読んだフレーム 129604: 内部の標本と食い違い 0 (1 フレーム遅れ)、左右の違い 0、pa_en = 1
RGB LED の色の標本 (消・緑・黄系・赤): 6 109117 20482 0、色の表の番号の最大 103、WS2812 へ送ったビットの 1 は 200904 回
34-volume-tb.v:135: $finish called at 2764906757073759 (1fs)
モデルと突き合わせた標本 129605、全部一致 (いちばん大きい値 8188)
```

- 短く押すたびに段が 1 つ上がり、+12 dB の次は −12 dB に回る。棒グラフは 1 秒で曲の番号に戻る
- 1.2 秒押すと曲 1・0 dB に戻り、離しても段は替わらない
- RGB LED は +12 dB の間だけ黄緑 (色の表の番号の最大 103 = −12.6 dBFS)。黄系に数えた標本は、この段の間の物
- いちばん大きい値は 8 188 (+12 dB で 8-33 の 4 倍)。8-33 の 2 048 でなく 2 047 の 4 倍なのは、音量の上限が 65 535 (1 倍より 1/65 536 小さい) で、2 048 × 65 535 ÷ 65 536 を切り捨てると 2 047 になるため。129 605 標本が全部モデルと一致した

WAV は 8-33 と同じく `python3 -I 34-volume-model.py wav <ファイル> <all か曲の番号> [段]` で書き出す (段を書かなければ 0 dB)。

Verilator 5.053 の lint (`-Wall`) は、DECLFILENAME のほかは何も言わない。合成・配置配線の結果は次のとおり。

| 見る所 | 結果 |
| --- | --- |
| LUT4・ALU・DFF・IOB | 1 192・424・323・14 (レベルメーターを足す前は 791・318・254・13) |
| ブロック RAM (BSRAM) | 1 / 46 (曲の表) |
| 掛け算器 (MULT18X18) | 3 (音の長さ・エンベロープ・音量) |
| 最高の周波数の見積り | 109.18 MHz (27 MHz で PASS。レベルメーターを足す前は 137.72 MHz) |

## 見るべき値

| 項目 | 見るべき値 | 実機 (聞いて・見て書く) |
| --- | --- | --- |
| S2 を短く押す | 音が 1 段大きくなり、LED が 1 秒だけ棒グラフになる (0 dB の次は 4 個) | 段と棒グラフがねらいどおり (2026-12-19) |
| +12 dB でもう 1 回 | −12 dB に戻り、棒グラフが 1 個 | 同上 |
| 段を替えた瞬間 | 「プツッ」と鳴らない | |
| S2 を 1 秒押し続ける | 曲 1 の頭・0 dB に戻る。押し続けても繰り返さない | |
| RGB LED | 0 dB で緑、+12 dB で黄緑、−12 dB で暗い緑 | 未確認 |

## 出典

自作。ピンと部品の出典は 8-28、I2S の決まりは 15-10、曲の出典は 8-30 と同じ。

参考: [Decibel — Wikipedia](https://en.wikipedia.org/wiki/Decibel)・[Exponential smoothing — Wikipedia](https://en.wikipedia.org/wiki/Exponential_smoothing)
