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
