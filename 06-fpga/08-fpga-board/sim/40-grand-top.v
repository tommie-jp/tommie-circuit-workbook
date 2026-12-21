// Tang Nano 20K の最上位。8-39 の声部を 4 つから 8 つに増やし、曲 × 声部ごとの「音栓」を足す。
//   - 声部の計算は 1 声部 3 クロックのまま。8 声部でも 24 クロックで、1 標本の 576 クロックに十分収まる
//   - 音栓 (stop_of) は {オクターブ, 音量}。同じ表を 1 オクターブ上・2 オクターブ上・1 オクターブ下で鳴らし (FTW を 2 倍・4 倍・半分)、
//     声部の値を 1・1/2・1/4・1/8 倍にして足す。パイプオルガンの 4 フィート・2 フィート・16 フィートの管と同じ考え
//   - 15 曲とも 8 声にする: 0 旋律、1 低音、2・3 内声、4 旋律の 4 フィート、5 旋律の 2 フィート、6 低音の 16 フィート、7 分散和音
//   - 曲の表は 40-grand-songs.hex (40-grand-gen.py が書く)。歓喜の歌の伴奏は手で書き、ほかの 14 曲は旋律と低音から読んだ和音で作る。
//     8 声 × 15 曲で 2048 語を超えるので、表を 4096 語 (番地 12 ビット) にした
//   - 弦 (Karplus-Strong) の高さは輪の長さで決まるので、音栓のオクターブは輪の長さの表を引く音の番号に足す (12・24)。
//     輪は 512 語なので 1 オクターブ下は作れない。弦の曲の声部 6 は、低音を 1 オクターブ上で重ねる
//   - 弦の輪は声部ごとに 512 語なので、8 声部で 4096 語にした
// I2S の送り手は 15-10 の i2s_tx、エンベロープの計算は 8-33 の env_step
module top #(
    parameter        SONGS  = "40-grand-songs.hex",   // 曲の表のファイル (声部ごとの表を並べた物)
    parameter        FTWS   = "33-envelope-ftw.hex",  // 音の番号から FTW を引く表
    parameter        WAVES  = "37-wave-tables.hex",   // 波形の表 (音色 × 256 語)
    parameter        DLYS   = "38-ks-delay.hex",      // 音の番号から輪の長さを引く表
    parameter        SINES  = "39-fm-sine.hex",       // FM の正弦の表 (1024 語)
    parameter        METER  = "40-grand-meter.hex",   // レベルメーターの色の表 (128 語)
    parameter        SCALE  = 1,           // テンポを何倍にするか (テストベンチで速めるため。実機は 1)
    parameter [19:0] GAP    = 20'd1406,    // 音の終わりの、離した後 (RELEASE) の時間。0.03 秒
    parameter [19:0] PAUSE  = 20'd46875,   // 曲の終わりから次の曲まで。1 秒
    parameter [8:0]  DEB    = 9'd469,      // ボタンを読む間隔。0.01 秒 (チャタリングをまたぐ)
    parameter [14:0] BLINK  = 15'd23438,   // LED0 の点滅の半周期。0.5 秒
    parameter [6:0]  LONG   = 7'd100,      // 長押し。ボタンを読む間隔 (10 ms) の 100 回 = 1 秒
    parameter [15:0] SHOW   = 16'd46875,   // 音量を替えた後、LED を棒グラフにする時間。1 秒
    parameter [10:0] N1     = 11'd1531,    // 残響の輪 1 の遅れ (標本)。32.7 ms
    parameter [10:0] N2     = 11'd1999,    // 残響の輪 2 の遅れ (標本)。42.6 ms
    parameter [2:0]  BOOST  = 3'd0         // 出す前に 2^BOOST 倍する。試験で桁あふれを起こすためだけに使う (実機は 0)
) (
    input        clk,                      // 4 番ピン。ボードの 27 MHz
    input        s1,                       // 88 番ピン。ボタン S1 (押すと 1)。短く押すと次の曲、1 秒で残響の入り切り
    input        s2,                       // 87 番ピン。ボタン S2 (押すと 1)。短く押すと音量、1 秒で始めに戻る
    output       pa_en,                    // 51 番ピン。アンプを動かす (1 で動く)
    output       bclk,                     // 56 番ピン
    output       lrclk,                    // 55 番ピン
    output       din,                      // 54 番ピン
    output [5:0] led_n,                    // 15〜20 番ピン。ボードの LED (0 で点く)
    output       rgb                       // 79 番ピン。ボードの WS2812 (RGB LED) の DIN。出す音の大きさのレベルメーター (色と明るさ)
);
    localparam [3:0] NSONG = 4'd15;          // 曲の数
    localparam       NV    = 8;              // 声部の数
    localparam [2:0] VLAST = 3'(NV - 1);       // 最後の声部の番号
`include "40-grand-starts.vh"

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

    // 曲ごとの音色: 0 = 正弦 (ピアノ風)、1 = パイプオルガン、2 = リードオルガン、3 = クラリネット、4 = フルート、5 = 笙 (以上 8-37)、
    // 6 = ギター、7 = チェンバロ、8 = ハープ、9 = 琴 (Karplus-Strong、8-38)、10 = ピアノ、11 = オルゴール、12 = 木琴、13 = 鐘 (FM)
    function [3:0] timbre_of(input [3:0] song);
        case (song)
            4'd0:  timbre_of = 4'd11;  // きらきら星: オルゴール
            4'd2:  timbre_of = 4'd10;  // エリーゼのために: ピアノ
            4'd6:  timbre_of = 4'd10;  // トルコ行進曲: ピアノ
            4'd8:  timbre_of = 4'd12;  // お正月: 木琴
            4'd12: timbre_of = 4'd10;  // 春が来た: ピアノ
            4'd13: timbre_of = 4'd13;  // 夕焼け小焼け: 鐘 (夕方のチャイム)
            4'd1:  timbre_of = 4'd1;   // 歓喜の歌: パイプオルガン
            4'd3:  timbre_of = 4'd6;   // グリーンスリーブス: ギター (リュート)
            4'd4:  timbre_of = 4'd7;   // メヌエット: チェンバロ
            4'd5:  timbre_of = 4'd8;   // カノン: ハープ
            4'd7:  timbre_of = 4'd3;   // 家路: クラリネット (原曲はイングリッシュホルン)
            4'd9:  timbre_of = 4'd5;   // 一月一日: 笙
            4'd10: timbre_of = 4'd9;   // さくらさくら: 琴
            4'd11: timbre_of = 4'd2;   // ふるさと: リードオルガン
            4'd14: timbre_of = 4'd4;   // 赤とんぼ: フルート
            default: timbre_of = 4'd0; // 正弦
        endcase
    endfunction
    // 弦の音色の引数 {g, soft}。g は輪を 1 周するごとに掛ける値 (65 536 で 1 倍)。1 に近いほど長く響く。
    // soft = 1 なら、はじく乱数を 2 つずつ平均して入れる (指や爪でなく、柔らかくはじいた音)
    function [16:0] ks_of(input [3:0] t);
        case (t)
            4'd6: ks_of = {16'd65400, 1'b1};   // ギター: 0.9979
            4'd7: ks_of = {16'd65300, 1'b0};   // チェンバロ: 0.9964、硬い
            4'd8: ks_of = {16'd65470, 1'b1};   // ハープ: 0.9990、長く響く
            default: ks_of = {16'd65350, 1'b0};   // 琴: 0.9972、硬い
        endcase
    endfunction
    localparam [15:0] GDAMP = 16'd60000;   // 音の終わりの g (0.92)。弦を押さえたように速く止める
    // FM の音色の引数 {R × 16, 深さ I の最大, I の減衰の時定数 2^idec 標本, 半分}。I は 65 535 で 12.6 ラジアン。
    // 半分 = 1 なら出力を半分 (-6 dB) にする
    function [28:0] fm_of(input [3:0] t);
        case (t)
            4'd11: fm_of = {8'd64, 16'd8000,  4'd12, 1'b0};   // オルゴール: R = 4、I = 1.5、87 ms で減る
            4'd12: fm_of = {8'd56, 16'd14000, 4'd10, 1'b0};   // 木琴: R = 3.5、I = 2.7、22 ms
            4'd13: fm_of = {8'd22, 16'd40000, 4'd14, 1'b1};   // 鐘: R = 1.375 (整数でない)、I = 7.7、0.35 秒。実機で大きすぎたので半分
            default: fm_of = {8'd16, 16'd12000, 4'd13, 1'b0}; // ピアノ: R = 1、I = 2.3、0.17 秒
        endcase
    endfunction
    // 音色ごとのエンベロープ {atk, dec, sus, rel}。atk は毎標本足す量 (65 535 ÷ atk 標本で立ち上がる)
    function [39:0] env_of(input [3:0] t);
        case (t)
            4'd1: env_of = {16'd280, 4'd12, 16'd60000, 4'd9};    // オルガン: 5 ms で立ち上がり、鳴り続ける
            4'd2: env_of = {16'd150, 4'd12, 16'd55000, 4'd10};   // リードオルガン: 9 ms
            4'd3: env_of = {16'd100, 4'd13, 16'd50000, 4'd9};    // クラリネット: 14 ms
            4'd4: env_of = {16'd30,  4'd13, 16'd50000, 4'd10};   // フルート: 47 ms
            4'd5: env_of = {16'd20,  4'd14, 16'd60000, 4'd11};   // 笙: 70 ms
            4'd11: env_of = {16'd3000, 4'd14, 16'd0, 4'd10};     // オルゴール: 0.35 秒で減る
            4'd12: env_of = {16'd3000, 4'd12, 16'd0, 4'd9};      // 木琴: 87 ms で減る
            4'd13: env_of = {16'd3000, 4'd15, 16'd0, 4'd13};     // 鐘: 0.7 秒で減り、音の終わりの後も 0.17 秒響く
            default: env_of = {16'd700, 4'd15, 16'd0, 4'd8};     // ピアノ風: 2 ms で立ち上がり、0.7 秒で減る (8-33)
        endcase
    endfunction

    // 声部ごとの音栓 (15 曲に共通): 0 旋律 1 倍、1 低音 1/2、2・3 内声 1/4、4 旋律の 4 フィート 1/4、
    // 5 旋律の 2 フィート 1/8、6 低音の 16 フィート 1/4、7 分散和音 1/8
    function [3:0] stop_by_v(input [2:0] v);
        case (v)
            3'd0: stop_by_v = {2'd0, 2'd0};
            3'd1: stop_by_v = {2'd0, 2'd1};
            3'd2: stop_by_v = {2'd0, 2'd2};
            3'd3: stop_by_v = {2'd0, 2'd2};
            3'd4: stop_by_v = {2'd1, 2'd2};
            3'd5: stop_by_v = {2'd2, 2'd3};
            3'd6: stop_by_v = {2'd3, 2'd2};
            default: stop_by_v = {2'd0, 2'd3};
        endcase
    endfunction

    // 曲 × 声部ごとの音栓 {オクターブ, 音量}。
    // オクターブ: 0 = 表のまま (8 フィート)、1 = 1 オクターブ上 (4 フィート)、2 = 2 オクターブ上 (2 フィート)、3 = 1 オクターブ下 (16 フィート)。
    // 音量: 声部の値を 2^n で割る (0 = 1 倍、1 = 1/2、2 = 1/4、3 = 1/8)
    function [3:0] stop_of(input [3:0] song, input [2:0] v);
        case ({song, v})
            {4'd5, 3'd2}: stop_of = {2'd0, 2'd1};   // カノン: 声部 2 は 8-36 のカノンの声部 (旋律と同じ重み)、1/2
            {4'd3, 3'd6}: stop_of = {2'd1, 2'd3};   // グリーンスリーブス (ギター): 弦は 1 オクターブ下を作れないので、低音の 4 フィート、1/8
            {4'd4, 3'd6}: stop_of = {2'd1, 2'd3};   // メヌエット (チェンバロ): 同じ
            {4'd5, 3'd6}: stop_of = {2'd1, 2'd3};   // カノン (ハープ): 同じ
            {4'd10, 3'd6}: stop_of = {2'd1, 2'd3};  // さくらさくら (琴): 同じ
            default: stop_of = stop_by_v(v);
        endcase
    endfunction

    localparam       PLAY = 1'b0;          // 曲を鳴らしている
    localparam       WAIT = 1'b1;          // 曲の終わりの休み

    reg [11:0] rom [0:4095];               // 曲の表。上の 6 ビットが音の番号、下の 6 ビットが長さ (16 分音符の数)
    initial $readmemh(SONGS, rom, 0, WORDS - 1);
    reg [23:0] ftw_rom [0:63];             // 音の番号 → FTW
    initial $readmemh(FTWS, ftw_rom);
    reg [15:0] wrom [0:2047];              // 波形の表。番地 = {音色 3 ビット, 位相の上 8 ビット}
    initial $readmemh(WAVES, wrom, 0, 1535);
    reg [16:0] dly_rom [0:63];             // 音の番号 → 輪の長さ × 256 (整数の部分 L と端数 a)
    initial $readmemh(DLYS, dly_rom);
    reg [15:0] srom [0:1023];              // FM の正弦の表
    initial $readmemh(SINES, srom);

    // ---- 8-35 と同じ: ボタン・音量・LED・曲の番号 ----
    reg [1:0]  b1, b2;                     // ボタンを 2 段で受ける
    reg        btn2;                       // 10 ms ごとに読んだ S2
    reg [6:0]  hold;                       // S2 を押し続けている時間 (10 ms の数。LONG で止める)
    reg [2:0]  vol;                        // 音量の段 0〜4 (-12・-6・0・+6・+12 dB)。8 声部は大きいので -12 dB から始める
    reg [14:0] gain;                       // 今の音量の倍率。4096 で 1 倍 (0 dB)。目標は 1024 << vol
    reg [15:0] show;                       // LED を棒グラフにする残りの標本の数
    reg [8:0]  dcnt;                       // ボタンを読む間隔を数える
    reg        btn, press;                 // 10 ms ごとに読んだ S1、短く押して離した (1 標本だけ 1)
    reg [6:0]  hold1;                      // S1 を押し続けている時間 (10 ms の数。LONG で止める)
    reg        rev;                        // 1 で残響が入り
    reg signed [15:0] dry;                 // 声部を足して音量を掛けた値 (残響の前)
    reg [3:0]  song;                       // 曲の番号 - 1 (0〜14)
    reg        state;
    reg [19:0] wcnt;                       // 曲の終わりの休みの残り
    reg        restart;                    // 1 なら、この標本で全声部を曲の頭に戻す
    reg        vclr;                       // 1 なら、この標本で全声部の位相と音量も 0 にする (S2 の長押し)
    reg signed [15:0] sample;
    reg [14:0] bcnt;                       // LED0 の点滅の時間を数える
    reg        blink;                      // 1 で LED0 が点く
    wire       tick;

    // ---- 声部ごとの状態 (小さな配列。時分割で 1 つずつ読み書きする) ----
    reg [11:0] vaddr  [0:NV-1];            // 曲の表の番地
    reg [5:0]  vnote  [0:NV-1];            // 鳴らしている音の番号 (0 = 休み)
    reg [19:0] vrem   [0:NV-1];            // 今の音 (か休み) の残りの標本の数
    reg        vtrig  [0:NV-1];            // 音を読んだ次の標本だけ 1
    reg        vdone  [0:NV-1];            // 声部の表を終わりまで読んだ
    reg [23:0] vphase [0:NV-1];            // 位相
    reg [1:0]  vst    [0:NV-1];            // エンベロープの段
    reg [31:0] vlevel [0:NV-1];            // エンベロープの音量 (16.16。上 16 ビットを掛ける)
    reg signed [15:0] mix;                 // 前の標本で全声部を足した値
    reg signed [15:0] acc;                 // 足している途中の値
    reg [2:0]  vi;                         // 計算している声部
    reg [1:0]  ph;                         // 0 = 表の語 i を引く、1 = 語 i+1 を引く、2 = 計算する
    reg [15:0] wa;                         // 波形の表の語 i
    reg [15:0] wd;                         // 波形の表から読んだ語 (クロックで読む)
    reg        run;                        // 声部の計算の途中
    reg [11:0] word;                       // 表から読んだ語
    reg [23:0] ftw;                        // 音の番号の FTW
    integer    k;
    initial begin
        b1 = 2'b00; b2 = 2'b00; btn2 = 1'b0; hold = 7'd0; vol = 3'd0; gain = 15'd1024; show = 16'd0;
        hold1 = 7'd0; rev = 1'b1; dry = 16'sd0; dcnt = 9'd0; btn = 1'b0; press = 1'b0;
        song = 4'd0; state = PLAY; wcnt = 20'd0; restart = 1'b0; vclr = 1'b0;
        sample = 16'sd0; bcnt = 15'd0; blink = 1'b1;
        mix = 16'sd0; acc = 16'sd0; vi = 3'd0; ph = 2'd0; wa = 16'd0; wd = 16'd0; run = 1'b0; word = 12'd0; ftw = 24'd0;
        for (k = 0; k < NV; k = k + 1) begin
            vaddr[k] = start_of(4'd0, k[2:0]);   // 曲 1 の各声部の頭から
            vnote[k] = 6'd0; vrem[k] = 20'd0; vtrig[k] = 1'b0; vdone[k] = 1'b0;
            vphase[k] = 24'd0; vst[k] = 2'd0; vlevel[k] = 32'd0;
        end
    end

    // 表は、今計算している声部の番地と音の番号で引く (クロックで読む。次のクロックで使う)
    wire [2:0] v = vi;
    always @(posedge clk) word <= rom[vaddr[v]];
    always @(posedge clk) ftw  <= ftw_rom[vnote[v]];
    // 波形の表は 1 声部に 2 回引く (ph = 0 で語 i、ph = 1 で語 i+1)
    wire [3:0]  tmb   = timbre_of(song);
    wire        ks    = (tmb >= 4'd6) & (tmb < 4'd10);   // 弦の音色 (Karplus-Strong)
    wire        fm    = (tmb >= 4'd10);                   // FM の音色
    wire [2:0]  wtab  = ks ? 3'd0 : tmb[2:0];
    wire [7:0]  widx  = vphase[v][23:16] + {7'd0, ph == 2'd1};
    always @(posedge clk) wd <= wrom[{wtab, widx}];

    // 音栓: 表の FTW をオクターブの分だけずらす (位相の進みが 2 倍で 1 オクターブ上)
    wire [3:0]  sp  = stop_of(song, v);
    wire [23:0] ftv = (sp[3:2] == 2'd3) ? {1'b0, ftw[23:1]} : (ftw << sp[3:2]);

    wire [3:0] next = (song == NSONG - 4'd1) ? 4'd0 : song + 4'd1;
    wire deb      = (dcnt == DEB - 9'd1);  // ボタンを読む標本 (10 ms に 1 回)
    wire long_hit = tick & deb & b2[1] & (hold == LONG - 7'd1);   // S2 を押して 1 秒たった標本
    wire bump     = deb & ~b2[1] & btn2 & (hold != LONG);         // S2 を 1 秒より短く押して離した標本
    wire long1    = deb & b1[1] & (hold1 == LONG - 7'd1);         // S1 を押して 1 秒たった標本
    wire short1   = deb & ~b1[1] & btn & (hold1 != LONG);         // S1 を 1 秒より短く押して離した標本

    // ---- 1 声部の計算 (時分割で使い回す) ----
    wire        gate = (state == PLAY) & ~vdone[v] & (vnote[v] != 6'd0) & (vrem[v] >= GAP);
    wire [1:0]  st_n;
    wire [31:0] level_n;
    wire [39:0] ep = env_of(tmb);
    env_step u_env (.st(vst[v]), .level(vlevel[v]), .trig(vtrig[v]), .gate(gate),
                    .atk(ep[39:24]), .dec(ep[23:20]), .sus(ep[19:4]), .rel(ep[3:0]), .st_n(st_n), .level_n(level_n));
    // 線形補間: 語 i (wa) と語 i+1 (wd) の間を、位相の次の 8 ビット (frac) で分ける
    wire [7:0]         frac = vphase[v][15:8];
    wire signed [16:0] dw   = $signed({wd[15], wd}) - $signed({wa[15], wa});
    /* verilator lint_off UNUSEDSIGNAL */      // 下の 8 ビットは ÷ 256、下の 16 ビットは ÷ 65 536 で捨てる
    wire signed [25:0] dfr  = dw * $signed({1'b0, frac});
    wire signed [15:0] wave = $signed(wa) + $signed(dfr[23:8]);
    wire signed [31:0] prod = wave * $signed({1'b0, vlevel[v][31:16]});
    /* verilator lint_on UNUSEDSIGNAL */

    // ---- 弦 (Karplus-Strong) ----
    reg signed [15:0] ksm [0:4095];        // 声部ごとの輪 (512 語 × 8)。番地 = {声部, 輪の中の位置}
    reg [8:0]  kw   [0:NV-1];              // 次に書く位置
    reg [8:0]  kexc [0:NV-1];              // はじいた乱数を出す残りの標本の数
    reg signed [15:0] kr, xa;              // 輪から読んだ値、x[n-L]
    reg [15:0] lfsr;                       // 乱数 (16 ビットの LFSR)。声部を 1 つ計算するたびに進める
    reg signed [15:0] kprev [0:NV-1];      // 声部ごとの前の乱数 (柔らかい音色の平均に使う)
    integer    ki;
    initial begin
        // 1 回に 2 語。Yosys 0.72 は initial のループを 4000 回までしか展開しない
        for (ki = 0; ki < 2048; ki = ki + 1) begin ksm[ki] = 16'sd0; ksm[ki + 2048] = 16'sd0; end
        for (ki = 0; ki < NV; ki = ki + 1) begin kw[ki] = 9'd0; kexc[ki] = 9'd0; kprev[ki] = 16'sd0; end
        kr = 16'sd0; xa = 16'sd0; lfsr = 16'hACE1;
    end
    // 音栓のオクターブ (1 = 12 半音上、2 = 24 半音上) を、輪の長さの表を引く音の番号に足す。表の外 (63 より上) は 63 で止める
    wire [6:0]  kn7  = {1'b0, vnote[v]} + ((sp[3:2] == 2'd1) ? 7'd12 : (sp[3:2] == 2'd2) ? 7'd24 : 7'd0);
    wire [5:0]  knote = kn7[6] ? 6'd63 : kn7[5:0];
    wire [16:0] dly  = dly_rom[knote];     // LUT の表 (クロックを待たずに読む)
    wire [8:0]  dl   = dly[16:8];          // L
    wire [7:0]  da   = dly[7:0];           // a (1/256 単位)
    wire [16:0] kp   = ks_of(tmb);
    wire [8:0]  kra  = kw[v] - dl - {8'd0, ph == 2'd1};   // ph = 0 で x[n-L]、ph = 1 で x[n-L-1] の位置
    wire        kwe  = run & (ph == 2'd2) & ks;
    wire signed [15:0] nz0   = $signed(lfsr) >>> 3;        // 乱数 (±4096)
    /* verilator lint_off UNUSEDSIGNAL */      // ÷ 2・÷ 256・÷ 65 536 で捨てる下のビット
    wire signed [16:0] nzs   = $signed({nz0[15], nz0}) + $signed({kprev[v][15], kprev[v]});
    wire signed [15:0] burst = kp[0] ? $signed(nzs[16:1]) : nz0;   // 柔らかい音色は前の乱数と平均
    wire signed [26:0] kmix  = xa * $signed({1'b0, 10'd256 - {2'd0, da}}) + kr * $signed({2'b0, da});
    wire signed [15:0] kavg  = kmix[23:8];
    wire [15:0]        kg    = gate ? kp[16:1] : GDAMP;
    wire signed [32:0] kfb   = kavg * $signed({1'b0, kg});
    /* verilator lint_on UNUSEDSIGNAL */
    wire               pluck = vtrig[v] | (kexc[v] != 9'd0);
    wire signed [15:0] ky    = pluck ? burst : $signed(kfb[31:16]);
    always @(posedge clk) begin
        kr <= ksm[{v, kra}];
        if (kwe) ksm[{v, kw[v]}] <= ky;
    end

    // ---- FM ----
    reg [23:0] vpm [0:NV-1];               // 変調波の位相
    reg [31:0] vmi [0:NV-1];               // 変調の深さ I (指数で減る。16.16 で持ち、上 16 ビットを掛ける)
    reg [15:0] sr;                         // 正弦の表から読んだ値 (ph = 1 で変調波、ph = 2 で搬送波)
    integer    fi;
    initial begin
        for (fi = 0; fi < NV; fi = fi + 1) begin vpm[fi] = 24'd0; vmi[fi] = 32'd0; end
        sr = 16'd0;
    end
    wire [28:0] fp   = fm_of(tmb);
    /* verilator lint_off UNUSEDSIGNAL */      // 捨てる下のビットと上のビット
    wire [31:0] ftwm = ftv * {24'd0, fp[28:21]};                 // 変調波の刻み × 16
    wire signed [32:0] moff = $signed(sr) * $signed({1'b0, vmi[v][31:16]});   // 変調波 × 深さ
    wire [23:0] cph  = vphase[v] + moff[29:6];                   // ずらした搬送波の位相
    wire signed [31:0] fprod = $signed(sr) * $signed({1'b0, vlevel[v][31:16]});   // 搬送波 × エンベロープ
    /* verilator lint_on UNUSEDSIGNAL */
    wire [9:0]  sad  = (ph == 2'd1) ? cph[23:14] : vpm[v][23:14];  // ph = 0 で変調波、ph = 1 で搬送波を引く
    always @(posedge clk) sr <= srom[sad];
    wire signed [15:0] fw   = $signed(fprod[31:16]) >>> (fp[0] ? 4 : 3);   // ±4096 (半分の音色は ±2048)

    wire signed [15:0] vw   = ks ? ky : fm ? fw : $signed(prod[31:16]);   // 声部の値 (弦・FM・波形の表 × エンベロープ)
    wire signed [15:0] vs   = vw >>> sp[1:0];                  // 音栓の音量 (1・1/2・1/4・1/8 倍)

    always @(posedge clk) begin
        if (tick) begin                    // 声部の計算を始める
            run <= 1'b1; vi <= 3'd0; ph <= 2'd0; acc <= 16'sd0;
        end else if (run) begin
            if (ph == 2'd0)
                ph <= 2'd1;                // 曲の表・FTW・波形の語 i を引く (次のクロックでそろう)
            else if (ph == 2'd1) begin
                wa <= wd;                  // 語 i を取っておき、語 i+1 を引く
                xa <= kr;                  // 輪の x[n-L] を取っておき、x[n-L-1] を引く
                ph <= 2'd2;
            end else begin
                acc <= acc + vs;
                // 弦: 輪の位置を進め、はじいた乱数の残りを数え、乱数を進める
                kw[v]  <= kw[v] + 9'd1;
                kexc[v] <= vclr ? 9'd0 : vtrig[v] ? dl - 9'd1 : (kexc[v] != 9'd0) ? kexc[v] - 9'd1 : 9'd0;
                kprev[v] <= nz0;
                lfsr   <= {1'b0, lfsr[15:1]} ^ (lfsr[0] ? 16'hB400 : 16'h0000);
                // FM: 変調波の位相を進め、深さを減らす (音の頭で最大に戻す)
                vpm[v] <= vclr ? 24'd0 : vpm[v] + ftwm[27:4];
                vmi[v] <= vclr ? 32'd0 : vtrig[v] ? {fp[20:5], 16'd0} : vmi[v] - (vmi[v] >> fp[4:1]);
                if (vclr) begin
                    vphase[v] <= 24'd0; vst[v] <= 2'd0; vlevel[v] <= 32'd0;
                end else begin
                    vphase[v] <= vphase[v] + ftv;
                    vst[v]    <= st_n;
                    vlevel[v] <= level_n;
                end
                // 表を進める
                vtrig[v] <= 1'b0;
                if (restart) begin
                    vaddr[v] <= start_of(song, v); vrem[v] <= 20'd0; vnote[v] <= 6'd0; vdone[v] <= 1'b0;
                end else if (vdone[v])
                    ;
                else if (vrem[v] != 20'd0)
                    vrem[v] <= vrem[v] - 20'd1;
                else if (word == 12'h000) begin
                    vdone[v] <= 1'b1; vnote[v] <= 6'd0;
                end else begin
                    vnote[v] <= word[11:6];
                    vrem[v]  <= word[5:0] * sixteenth_of(song) - 20'd1;
                    vaddr[v] <= vaddr[v] + 12'd1;
                    vtrig[v] <= (word[11:6] != 6'd0);
                end
                ph <= 2'd0;
                if (vi == VLAST) begin
                    run <= 1'b0;
                    mix <= acc + vs;
                end else
                    vi <= vi + 3'd1;
            end
        end
    end

    /* verilator lint_off UNUSEDSIGNAL */      // 下の 12 ビットは ÷ 4096 で捨てる
    wire signed [31:0] loud = mix * $signed({1'b0, gain});   // 全声部の和 × 音量
    /* verilator lint_on UNUSEDSIGNAL */
    // 8 声部を足すと、+12 dB で ÷ 4096 の値が 16 ビットを超える。切り詰めると符号が返って「バリッ」と割れるので、飽和させる
    wire signed [19:0] lq   = loud[31:12];
    wire signed [15:0] dsat = (lq > 20'sd32767) ? 16'sd32767 : (lq < -20'sd32768) ? -16'sd32768 : lq[15:0];

    // ---- 8-35 と同じ: 残響と飽和 ----
    reg signed [15:0] c1 [0:2047];
    reg signed [15:0] c2 [0:2047];
    reg [10:0]        p1, p2;
    reg signed [15:0] r1, r2;              // N 標本前の輪の値 (クロックで読む)
    integer           ci;
    initial begin
        for (ci = 0; ci < 2048; ci = ci + 1) begin c1[ci] = 16'sd0; c2[ci] = 16'sd0; end
        p1 = 11'd0; p2 = 11'd0; r1 = 16'sd0; r2 = 16'sd0;
    end
    always @(posedge clk) begin r1 <= c1[p1]; r2 <= c2[p2]; end
    /* verilator lint_off UNUSEDSIGNAL */      // 下の 3 ビットは ÷ 8 で捨てる
    wire signed [18:0] fb1 = $signed({{3{r1[15]}}, r1}) * 19'sd5;
    wire signed [18:0] fb2 = $signed({{3{r2[15]}}, r2}) * 19'sd5;
    /* verilator lint_on UNUSEDSIGNAL */
    wire signed [15:0] y1  = (dry >>> 2) + $signed(fb1[18:3]);
    wire signed [15:0] y2  = (dry >>> 2) + $signed(fb2[18:3]);
    always @(posedge clk) if (tick) begin
        c1[p1] <= y1;
        c2[p2] <= y2;
        p1 <= (p1 == N1 - 11'd1) ? 11'd0 : p1 + 11'd1;
        p2 <= (p2 == N2 - 11'd1) ? 11'd0 : p2 + 11'd1;
    end
    wire signed [16:0] wet   = ($signed({r1[15], r1}) + $signed({r2[15], r2})) >>> 1;
    wire signed [19:0] mixo  = ($signed({{4{dry[15]}}, dry}) + (rev ? $signed({{3{wet[16]}}, wet}) : 20'sd0)) <<< BOOST;
    wire               over  = (mixo > 20'sd32767);
    wire               under = (mixo < -20'sd32768);
    wire signed [15:0] out   = over ? 16'sd32767 : under ? -16'sd32768 : $signed(mixo[15:0]);

    // 音量の目標と、今の倍率から目標までの差
    wire [14:0]        target = 15'd1024 << vol;
    wire signed [15:0] diff   = $signed({1'b0, target}) - $signed({1'b0, gain});
    wire signed [15:0] step   = diff >>> 8;

    always @(posedge clk) begin
        b1 <= {b1[0], s1};
        b2 <= {b2[0], s2};
        if (long_hit) begin                // S2 を 1 秒: 電源を入れた直後と同じ状態に戻る
            dcnt <= 9'd0; btn <= 1'b0; press <= 1'b0; song <= 4'd0; state <= PLAY; wcnt <= 20'd0;
            restart <= 1'b1; vclr <= 1'b1; sample <= 16'sd0; bcnt <= 15'd0; blink <= 1'b1;
            vol <= 3'd0; gain <= 15'd1024; show <= 16'd0; hold1 <= 7'd0; rev <= 1'b1; dry <= 16'sd0;
            btn2 <= 1'b1; hold <= LONG;    // 押し続けても、もう戻さない。離しても音量は替えない
        end else if (tick) begin           // 1 標本に 1 回
            if (bcnt == BLINK - 15'd1) begin
                bcnt  <= 15'd0;
                blink <= ~blink;
            end else
                bcnt <= bcnt + 15'd1;

            press <= short1;
            if (long1) rev <= ~rev;        // S1 を 1 秒: 残響の入り切り
            if (deb) begin
                dcnt  <= 9'd0;
                btn   <= b1[1];
                hold1 <= b1[1] ? ((hold1 == LONG) ? LONG : hold1 + 7'd1) : 7'd0;
                btn2  <= b2[1];
                hold  <= b2[1] ? ((hold == LONG) ? LONG : hold + 7'd1) : 7'd0;
            end else
                dcnt <= dcnt + 9'd1;

            if (bump) begin
                vol  <= (vol == 3'd4) ? 3'd0 : vol + 3'd1;
                show <= SHOW;
            end else if (show != 16'd0)
                show <= show - 16'd1;
            gain <= (step != 16'sd0) ? gain + step[14:0] : (diff != 16'sd0) ? gain + 15'd1 : gain;

            // 曲を進める: 声部の表は声部の計算が進める。ここは曲の切り替えだけ
            vclr    <= 1'b0;
            restart <= 1'b0;
            if (press) begin               // 次の曲を頭から
                song <= next; state <= PLAY; restart <= 1'b1;
            end else if (state == WAIT) begin
                if (wcnt != 20'd0)
                    wcnt <= wcnt - 20'd1;
                else begin                 // 休み終わり。次の曲を頭から
                    song <= next; state <= PLAY; restart <= 1'b1;
                end
            end else if (vdone[0] && !restart) begin   // 旋律が終わった
                state <= WAIT; wcnt <= PAUSE - 20'd1;
            end

            dry    <= dsat;                // ÷ 4096 して飽和させた値
            sample <= out;                 // 1 標本前の dry に残響を足して飽和させた値
        end
    end

    i2s_tx u_i2s (.clk(clk), .left(sample), .right(sample),
                  .bclk(bclk), .lrclk(lrclk), .din(din), .tick(tick));

    wire [3:0] num = song + 4'd1;          // 曲の番号 (1〜15)
    assign pa_en = 1'b1;
    wire [4:0] bar = 5'b11111 >> (3'd4 - vol);   // 音量の棒グラフ (-12 dB で LED1 だけ、+12 dB で LED1〜LED5)
    // LED0 は点滅。LED1〜LED5 は、音量を替えた後の 1 秒は棒グラフ、ほかは曲の番号 (LED1〜LED4) と残響の入り切り (LED5)
    assign led_n = ~{(show != 16'd0) ? bar : {rev, num}, blink};

    // ---- RGB LED: レベルメーター (デジタルのピークメーター。1 個の LED で、色と明るさで大きさを見せる) ----
    // ピークは、上がるときはすぐ追い、下がるときは PPM と同じく 20 dB を約 1.5 秒で落とす
    // (1 標本ごとに 1/32768 ずつ減らす。時定数 0.70 秒 = 12.4 dB/秒。振幅を一定の割合で減らすと、dB では一定の速さで下がる)。
    // ピークを、2 進の桁 (4 ビット) とその下の 3 ビットで約 0.75 dB 刻みの番号にし、色の表 (40-grand-meter.py が書く) を引く。
    // 送るのは 7-12 の ws2812_tx (変えていない)。送り終えたら今の色を送り直す (約 331 µs ごと)
    wire [15:0] mag = sample[15] ? 16'(-sample) : sample;   // |標本| (-32768 は 32768)
    reg  [31:0] lvl;                       // ピーク × 65536 (下の 16 ビットで、小さい値でもゆっくり減らす)
    initial lvl = 32'd0;
    always @(posedge clk) if (tick) lvl <= ({mag, 16'd0} > lvl) ? {mag, 16'd0} : lvl - (lvl >> 15);
    wire [15:0] lv = lvl[31:16];
    function [6:0] meter_idx(input [15:0] x);   // {一番上の 1 の位置, その下の 3 ビット}。0 は 0
        integer b;
        /* verilator lint_off UNUSEDSIGNAL */   // 使うのは 14〜12 ビットめだけ
        reg [15:0] y;
        /* verilator lint_on UNUSEDSIGNAL */
        begin
            meter_idx = 7'd0;
            for (b = 1; b < 16; b = b + 1)
                if (x[b]) begin
                    y = x << (15 - b);         // 一番上の 1 を 15 ビットめに寄せる
                    meter_idx = {4'(b), y[14:12]};
                end
        end
    endfunction
    reg [15:0] meter [0:127];              // {赤, 緑}
    initial $readmemh(METER, meter);
    wire [6:0] midx = meter_idx(lv);
    wire [7:0] red   = meter[midx][15:8];
    wire [7:0] green = meter[midx][7:0];
    wire       rbusy;
    reg        rstart;
    initial rstart = 1'b0;
    always @(posedge clk) rstart <= !rbusy && !rstart;
    /* verilator lint_off PINCONNECTEMPTY */
    ws2812_tx u_rgb (.clk(clk), .rst(1'b0), .start(rstart), .grb({green, red, 8'd0}), .dout(rgb), .busy(rbusy), .done());
    /* verilator lint_on PINCONNECTEMPTY */
endmodule
