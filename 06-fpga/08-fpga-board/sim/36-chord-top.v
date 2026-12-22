// Tang Nano 20K の最上位。8-35 の曲に伴奏の声部を足し、和音で鳴らす。
//   - 声部は 4 つ (0 = 旋律、1 = 低音、2・3 = 内声)。声部ごとに 8-30 と同じ形の表を持つ (36-chord-songs.hex。36-chord-gen.py が作る)
//   - 声部の計算は 1 つの回路を順に使い回す (時分割)。1 標本は 576 クロックあり、tick の後の 8 クロックで 4 声部を 2 クロックずつ計算する
//     1 クロックめ: その声部の番地で曲の表を、音の番号で FTW の表を引く。2 クロックめ: 位相・エンベロープ・表の進みを計算し、声部の値を足し込む
//   - 声部の値は 8-33 と同じ (矩形波 × エンベロープ)。伴奏 (声部 1〜3) は旋律の半分の大きさ
//   - 足した値は次の tick で音量を掛け、8-35 の残響と飽和を通して出す。4 声部と残響を足すと 16 ビットを超えることがあり、ここで飽和が効く
//   - 曲は旋律 (声部 0) が終わると終わる。ボタン・LED は 8-35 と同じ
//   - ボードの RGB LED は、出す音の大きさのレベルメーター (8-29 の level_meter)
// I2S の送り手は 15-10 の i2s_tx、エンベロープの計算は 8-33 の env_step
module top #(
    parameter        SONGS  = "36-chord-songs.hex",   // 曲の表のファイル (声部ごとの表を並べた物)
    parameter        FTWS   = "33-envelope-ftw.hex",  // 音の番号から FTW を引く表
    parameter        SCALE  = 1,           // テンポを何倍にするか (テストベンチで速めるため。実機は 1)
    parameter [19:0] GAP    = 20'd1406,    // 音の終わりの、離した後 (RELEASE) の時間。0.03 秒
    parameter [19:0] PAUSE  = 20'd46875,   // 曲の終わりから次の曲まで。1 秒
    parameter [8:0]  DEB    = 9'd469,      // ボタンを読む間隔。0.01 秒 (チャタリングをまたぐ)
    parameter [14:0] BLINK  = 15'd23438,   // LED0 の点滅の半周期。0.5 秒
    parameter [15:0] ATK    = 16'd700,     // 立ち上がりで毎標本足す量。65 535 ÷ 700 = 94 標本 = 2 ms
    parameter [3:0]  DEC    = 4'd15,       // 減衰の時定数 2^15 標本 = 0.70 秒
    parameter [15:0] SUS    = 16'd0,       // 減衰が近づく音量 (0 = ピアノのように消えていく)
    parameter [3:0]  REL    = 4'd8,        // 離した後の時定数 2^8 標本 = 5.5 ms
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
    output       rgb                       // 79 番ピン。ボードの RGB LED (WS2812) の DIN。レベルメーター (8-29)
);
    localparam [3:0] NSONG = 4'd15;          // 曲の数
    localparam       NV    = 4;              // 声部の数
`include "36-chord-starts.vh"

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

    reg [11:0] rom [0:2047];               // 曲の表。上の 6 ビットが音の番号、下の 6 ビットが長さ (16 分音符の数)
    initial $readmemh(SONGS, rom, 0, WORDS - 1);
    reg [23:0] ftw_rom [0:63];             // 音の番号 → FTW
    initial $readmemh(FTWS, ftw_rom);

    // ---- 8-35 と同じ: ボタン・音量・LED・曲の番号 ----
    reg [1:0]  b1, b2;                     // ボタンを 2 段で受ける
    reg        btn2;                       // 10 ms ごとに読んだ S2
    reg [6:0]  hold;                       // S2 を押し続けている時間 (10 ms の数。LONG で止める)
    reg [2:0]  vol;                        // 音量の段 0〜4 (-12・-6・0・+6・+12 dB)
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
    reg [10:0] vaddr  [0:NV-1];            // 曲の表の番地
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
    reg        ph;                         // 0 = 表を引く、1 = 計算する
    reg        run;                        // 声部の計算の途中
    reg [11:0] word;                       // 表から読んだ語
    reg [23:0] ftw;                        // 音の番号の FTW
    integer    k;
    initial begin
        b1 = 2'b00; b2 = 2'b00; btn2 = 1'b0; hold = 7'd0; vol = 3'd2; gain = 15'd4096; show = 16'd0;
        hold1 = 7'd0; rev = 1'b1; dry = 16'sd0; dcnt = 9'd0; btn = 1'b0; press = 1'b0;
        song = 4'd0; state = PLAY; wcnt = 20'd0; restart = 1'b0; vclr = 1'b0;
        sample = 16'sd0; bcnt = 15'd0; blink = 1'b1;
        mix = 16'sd0; acc = 16'sd0; vi = 3'd0; ph = 1'b0; run = 1'b0; word = 12'd0; ftw = 24'd0;
        for (k = 0; k < NV; k = k + 1) begin
            vaddr[k] = start_of(4'd0, k[1:0]);   // 曲 1 の各声部の頭から
            vnote[k] = 6'd0; vrem[k] = 20'd0; vtrig[k] = 1'b0; vdone[k] = 1'b0;
            vphase[k] = 24'd0; vst[k] = 2'd0; vlevel[k] = 32'd0;
        end
    end

    // 表は、今計算している声部の番地と音の番号で引く (クロックで読む。次のクロックで使う)
    wire [1:0] v = vi[1:0];
    always @(posedge clk) word <= rom[vaddr[v]];
    always @(posedge clk) ftw  <= ftw_rom[vnote[v]];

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
    env_step u_env (.st(vst[v]), .level(vlevel[v]), .trig(vtrig[v]), .gate(gate),
                    .atk(ATK), .dec(DEC), .sus(SUS), .rel(REL), .st_n(st_n), .level_n(level_n));
    wire signed [12:0] wave = vphase[v][23] ? 13'sd2048 : -13'sd2048;
    /* verilator lint_off UNUSEDSIGNAL */      // 下の 16 ビットは ÷ 65 536 で捨てる
    wire signed [31:0] prod = wave * $signed({1'b0, vlevel[v][31:16]});
    /* verilator lint_on UNUSEDSIGNAL */
    wire signed [15:0] vs   = (v == 2'd0) ? $signed(prod[31:16]) : ($signed(prod[31:16]) >>> 1);   // 伴奏は半分

    always @(posedge clk) begin
        if (tick) begin                    // 声部の計算を始める
            run <= 1'b1; vi <= 3'd0; ph <= 1'b0; acc <= 16'sd0;
        end else if (run) begin
            if (!ph)
                ph <= 1'b1;                // 表を引く (word・ftw が次のクロックでそろう)
            else begin
                acc <= acc + vs;
                if (vclr) begin
                    vphase[v] <= 24'd0; vst[v] <= 2'd0; vlevel[v] <= 32'd0;
                end else begin
                    vphase[v] <= vphase[v] + ftw;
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
                    vaddr[v] <= vaddr[v] + 11'd1;
                    vtrig[v] <= (word[11:6] != 6'd0);
                end
                ph <= 1'b0;
                if (vi == NV - 1) begin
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
            vol <= 3'd2; gain <= 15'd4096; show <= 16'd0; hold1 <= 7'd0; rev <= 1'b1; dry <= 16'sd0;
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

            dry    <= loud[27:12];         // ÷ 4096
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

    level_meter u_meter (.clk(clk), .tick(tick), .sample(sample), .rgb(rgb));   // RGB LED: 出す音の大きさ (8-29)
endmodule
