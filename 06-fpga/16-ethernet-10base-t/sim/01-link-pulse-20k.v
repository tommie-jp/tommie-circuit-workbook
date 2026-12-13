// Tang Nano 20K で 16-1 のリンクパルスを出す最上位。top_nlp と違うのはピンの番号だけ
module top_nlp_20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    output tx_p,       // IO71 (ヘッダの 23 番)。R2 (47 Ω) を通って RJ45 のピン 1
    output tx_m,       // IO72 (ヘッダの 24 番)。R1 (47 Ω) を通って RJ45 のピン 2
    output beat,       // IO42 (ヘッダの 36 番)。リンクパルス 32 発ごとに反転する。間隔を測る線
    output led_lock_n, // 15 番ピン。ボードの LED。PLL が locked したら点く
    output led_beat_n  // 16 番ピン。ボードの LED。beat と同じ動きを見る
);
    wire clk60;
    wire locked;
    reg  [1:0] rst_sync = 2'b11;   // locked を 60 MHz の FF 2 段で受けてからリセットに使う

    pll60 pll (.clock_in(clk), .clock_out(clk60), .locked(locked));

    always @(posedge clk60)
        rst_sync <= {rst_sync[0], ~locked};

    nlp_tx nlp (.clk(clk60), .rst(rst_sync[1]), .tx_p(tx_p), .tx_m(tx_m), .beat(beat));

    assign led_lock_n = ~locked;
    assign led_beat_n = ~beat;
endmodule
