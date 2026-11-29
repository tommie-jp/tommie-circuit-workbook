`timescale 1ns/1ps
// top_rst.v  ボードの押しボタンを非同期のリセットにし、解くのをクロックに合わせてからリングに配る
module top_rst (
    input  wire       clk,       // 52 番ピン。ボードの 27 MHz
    input  wire       btn_n,     // 4 番ピン。ボードの押しボタン (押すと 0 = リセット)
    output wire [3:0] led_n      // 10・11・13・14 番ピン。ボードの LED (0 で点く)
);
    wire rst_n;
    wire [3:0] q;
    reg  [23:0] div;             // 2^24 クロック (0.62 s) ごとに 1 歩
    wire en = (div == 24'hFFFFFF);
    initial div = 24'd0;

    rst_sync us (.clk(clk), .arst_n(btn_n), .rst_n(rst_n));

    always @(posedge clk or negedge rst_n)
        if (!rst_n) div <= 24'd0; else div <= div + 24'd1;

    // リングは同じ clk で、en のクロックだけ進める。4 本のリセットは同じ線
    ring4 ur (.clk(clk), .en(en), .rst_n({4{rst_n}}), .q(q));

    assign led_n = ~q;
endmodule
