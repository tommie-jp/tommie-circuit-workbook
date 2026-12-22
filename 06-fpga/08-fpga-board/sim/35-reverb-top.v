// Tang Nano 20K の最上位。8-34 の曲と音量に、残響 (リバーブ) と飽和を足す。
//   - 残響: 遅らせた音に 5/8 を掛けて戻す輪 (コム・フィルタ) を 2 本 (1531 標本 = 32.7 ms と 1999 標本 = 42.6 ms)。
//     遅れを素数にして、2 本の山が重ならないようにする。輪の出力の平均を、元の音に足す
//   - 飽和: 足した値が 16 ビット (-32768〜32767) を超えたら、端で止める。止めないと符号が反転し、大きな「バリッ」という音になる
//   - S1 を短く押して離すと次の曲 (8-34 は押した瞬間だった)。S1 を 1 秒押し続けると、残響の入り切り。電源を入れた直後は入り
//   - LED5 は残響が入りの間点く (音量を替えた後の 1 秒は、8-34 と同じく棒グラフ)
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
    reg        btn, press;                 // 10 ms ごとに読んだ S1、短く押して離した (1 標本だけ 1)
    reg [6:0]  hold1;                      // S1 を押し続けている時間 (10 ms の数。LONG で止める)
    reg        rev;                        // 1 で残響が入り
    reg signed [15:0] dry;                 // 8-34 の値 (残響の前)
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
        hold1 = 7'd0; rev = 1'b1; dry = 16'sd0;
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
    wire long1    = deb & b1[1] & (hold1 == LONG - 7'd1);         // S1 を押して 1 秒たった標本
    wire short1   = deb & ~b1[1] & btn & (hold1 != LONG);         // S1 を 1 秒より短く押して離した標本

    envelope u_env (.clk(clk), .clr(long_hit), .tick(tick), .trig(trig), .gate(gate),
                    .atk(ATK), .dec(DEC), .sus(SUS), .rel(REL), .level(level));

    // 矩形波 (±2048) × 音量。符号つき 13 ビット × 符号なし 16 ビットの掛け算 (DSP 1 個)
    wire signed [12:0] wave = phase[23] ? 13'sd2048 : -13'sd2048;
    /* verilator lint_off UNUSEDSIGNAL */      // 下の 16 ビットは ÷ 65 536、下の 12 ビットは ÷ 4096 で捨てる
    wire signed [31:0] prod = wave * $signed({1'b0, level});
    wire signed [31:0] loud = $signed(prod[31:16]) * $signed({1'b0, gain});   // 8-33 の値 × 音量 (掛け算器をもう 1 個)。切り出すと符号なしになるので $signed で包む
    /* verilator lint_on UNUSEDSIGNAL */

    // 残響の輪。輪の中身は 2 つの BSRAM に置く。ptr の番地には、ちょうど N 標本前に書いた値が入っている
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
    // 輪に戻す値 = 入力の 1/4 + N 標本前の 5/8。入力は ±8192 なので、輪の中は ±2048 ÷ (1 - 5/8) = ±5462 を超えない
    /* verilator lint_off UNUSEDSIGNAL */      // 下の 3 ビットは ÷ 8 で捨てる
    wire signed [18:0] fb1 = $signed({{3{r1[15]}}, r1}) * 19'sd5;
    wire signed [18:0] fb2 = $signed({{3{r2[15]}}, r2}) * 19'sd5;
    /* verilator lint_on UNUSEDSIGNAL */
    // 切り出し (fb1[18:3]) は符号なしになり、式の全体が符号なしで計算される。$signed で包む
    wire signed [15:0] y1  = (dry >>> 2) + $signed(fb1[18:3]);
    wire signed [15:0] y2  = (dry >>> 2) + $signed(fb2[18:3]);
    always @(posedge clk) if (tick) begin
        c1[p1] <= y1;
        c2[p2] <= y2;
        p1 <= (p1 == N1 - 11'd1) ? 11'd0 : p1 + 11'd1;
        p2 <= (p2 == N2 - 11'd1) ? 11'd0 : p2 + 11'd1;
    end

    // 元の音と残響を足し、16 ビットに飽和させる
    wire signed [16:0] wet  = ($signed({r1[15], r1}) + $signed({r2[15], r2})) >>> 1;
    wire signed [19:0] mix  = ($signed({{4{dry[15]}}, dry}) + (rev ? $signed({{3{wet[16]}}, wet}) : 20'sd0)) <<< BOOST;
    wire               over = (mix > 20'sd32767);
    wire               under = (mix < -20'sd32768);
    wire signed [15:0] out  = over ? 16'sd32767 : under ? -16'sd32768 : $signed(mix[15:0]);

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
            vol <= 3'd2; gain <= 15'd4096; show <= 16'd0; hold1 <= 7'd0; rev <= 1'b1; dry <= 16'sd0;
            btn2 <= 1'b1; hold <= LONG;    // 押し続けても、もう戻さない。離しても音量は替えない
        end else if (tick) begin           // 1 標本に 1 回
            // LED0 の点滅
            if (bcnt == BLINK - 15'd1) begin
                bcnt  <= 15'd0;
                blink <= ~blink;
            end else
                bcnt <= bcnt + 15'd1;

            // S1 は 10 ms ごとに読む。短く押して離したら次の曲 (short1)、1 秒押し続けたら残響の入り切り (long1)
            press <= short1;
            if (long1) rev <= ~rev;        // S1 を 1 秒: 残響の入り切り
            if (deb) begin
                dcnt  <= 9'd0;
                // S1: 押している間は時間を数える (LONG で止める)。短く押して離したら次の曲 (press)
                btn   <= b1[1];
                hold1 <= b1[1] ? ((hold1 == LONG) ? LONG : hold1 + 7'd1) : 7'd0;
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
            dry    <= loud[27:12];         // ÷ 4096。-8192〜8191 に収まる (+12 dB で 8-33 の 4 倍)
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
