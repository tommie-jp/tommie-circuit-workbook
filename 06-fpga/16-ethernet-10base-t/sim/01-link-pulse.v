// 27 MHz を PLL で 60 MHz にし、リンクパルスを IO32 (TX+)・IO31 (TX-) に出す
module top_nlp (
    input  clk,        // 52 番ピン。ボードの 27 MHz
    output tx_p,       // IO32。R2 (47 Ω) を通って RJ45 のピン 1
    output tx_m,       // IO31。R1 (47 Ω) を通って RJ45 のピン 2
    output beat,       // IO48。リンクパルス 32 発ごとに反転する。間隔を測る線
    output led_lock_n, // 10 番ピン。PLL が locked したら点く
    output led_beat_n  // 11 番ピン。beat と同じ動きを LED で見る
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
