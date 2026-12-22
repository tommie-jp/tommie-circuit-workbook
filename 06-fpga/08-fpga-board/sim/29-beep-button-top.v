// Tang Nano 20K の最上位。8-28 の「鳴るだけ」に、状態と LED とボタンを足した。
//   - LED0 は実行中の印で、0.5 秒ごとに点滅する (8-31 と同じ)
//   - 最初に「ピピピ」(約 1 kHz を 0.1 秒鳴らして 0.1 秒休む、を 3 回) と鳴らし、そのあとは黙る
//   - S1 を押している間だけ約 440 Hz を鳴らす。S2 を押すと、ピピピからやり直す
//   - 音が出ている間は LED2 を点ける
//   - ボードの RGB LED は、出す音の大きさのレベルメーター (29-level-meter.v の level_meter)
// I2S の送り手は 15-10 の i2s_tx (06-fpga/15-tang-nano/sim/10-i2s-audio-i2s.v) をそのまま使う
module top #(
    parameter [5:0]  HALF_PI = 6'd23,      // ピピピの半周期の標本の数。46 875 ÷ (2 × 23) = 1 019 Hz
    parameter [5:0]  HALF_SW = 6'd53,      // S1 の音の半周期。46 875 ÷ (2 × 53) = 442 Hz
    parameter [15:0] AMP     = 16'd2048,   // 振幅。8-28 と同じ
    parameter [12:0] STEP    = 13'd4688,   // ピピピの 1 区切りの標本の数。4 688 ÷ 46 875 = 0.1 秒
    parameter [14:0] BLINK   = 15'd23438   // LED0 の点滅の半周期。23 438 ÷ 46 875 = 0.5 秒
) (
    input        clk,                      // 4 番ピン。ボードの 27 MHz
    input        s1,                       // 88 番ピン。ボタン S1 (押すと 1)。押している間だけ鳴る
    input        s2,                       // 87 番ピン。ボタン S2 (押すと 1)。ピピピからやり直す
    output       pa_en,                    // 51 番ピン。アンプを動かす (1 で動く)
    output       bclk,                     // 56 番ピン
    output       lrclk,                    // 55 番ピン
    output       din,                      // 54 番ピン
    output [5:0] led_n,                    // 15〜20 番ピン。ボードの LED (0 で点く)
    output       rgb                       // 79 番ピン。ボードの RGB LED (WS2812) の DIN。レベルメーター
);
    localparam BOOT = 1'b0;                // ピピピを鳴らしている
    localparam IDLE = 1'b1;                // 黙って、S1 を待つ

    reg [1:0]  b1, b2;                     // ボタンはクロックと無関係に変わるので 2 段で受ける
    reg        state;
    reg [2:0]  part;                       // ピピピの区切り 0〜5。偶数で鳴らし、奇数で休む
    reg [12:0] t;                          // 区切りの中の標本の番号
    reg [5:0]  nfr;                        // 矩形波の半周期の中の標本の番号
    reg        hi;                         // 矩形波の上の半分か
    reg [15:0] sample;                     // アンプへ送る値
    reg [14:0] bcnt;                       // LED0 の点滅の時間を数える
    reg        blink;                      // 1 で LED0 が点く
    wire       tick;                       // 1 標本に 1 回、i2s_tx が 1 にする
    initial begin
        b1 = 2'b00; b2 = 2'b11;            // b2 = 11: 動き出した直後の 2 クロックは、S2 を押したのと同じ扱い
        state = BOOT; part = 3'd0; t = 13'd0; nfr = 6'd0; hi = 1'b0; sample = 16'd0; bcnt = 15'd0; blink = 1'b1;
    end

    wire       sounding = ~b2[1] & ((state == BOOT) ? ~part[0] : b1[1]);   // S2 を押している間は黙る
    wire [5:0] half     = (state == BOOT) ? HALF_PI : HALF_SW;

    always @(posedge clk) begin
        b1 <= {b1[0], s1};
        b2 <= {b2[0], s2};
        if (b2[1]) begin                   // S2: 始めの状態に戻す
            state <= BOOT; part <= 3'd0; t <= 13'd0; nfr <= 6'd0; hi <= 1'b0; sample <= 16'd0; bcnt <= 15'd0; blink <= 1'b1;
        end else if (tick) begin           // 1 標本に 1 回
            if (bcnt == BLINK - 15'd1) begin   // LED0 の点滅
                bcnt  <= 15'd0;
                blink <= ~blink;
            end else
                bcnt <= bcnt + 15'd1;
            if (state == BOOT) begin       // ピピピの時間を数える
                if (t == STEP - 13'd1) begin
                    t <= 13'd0;
                    if (part == 3'd5) state <= IDLE;
                    else              part  <= part + 3'd1;
                end else
                    t <= t + 13'd1;
            end
            if (sounding) begin            // 矩形波。8-28 と同じ作り
                sample <= hi ? AMP : -AMP;
                if (nfr >= half - 6'd1) begin
                    nfr <= 6'd0;
                    hi  <= ~hi;
                end else
                    nfr <= nfr + 6'd1;
            end else begin                 // 黙る。0 を送り、次に鳴らすときは同じ位相から
                nfr <= 6'd0; hi <= 1'b0; sample <= 16'd0;
            end
        end
    end

    i2s_tx u_i2s (.clk(clk), .left(sample), .right(sample),
                  .bclk(bclk), .lrclk(lrclk), .din(din), .tick(tick));

    assign pa_en = 1'b1;                   // アンプは止めない (止めるとプツッと鳴ることがある)
    assign led_n = ~{3'b000, sounding, 1'b0, blink};  // LED0 は点滅、LED2 は鳴っている間

    level_meter u_meter (.clk(clk), .tick(tick), .sample(sample), .rgb(rgb));   // RGB LED: 出す音の大きさ
endmodule
