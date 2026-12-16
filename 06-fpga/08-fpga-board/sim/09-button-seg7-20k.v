// Tang Nano 20K に載せる最上位。8-9 の top_btn_seg をそのまま入れ、ボードのボタンの向きだけ合わせる (8-25)
module top_btn_seg_20k (
    input        clk,       // 4 番ピン。ボードの 27 MHz
    input        rst,       // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    input        btn_n,     // IO28 (ヘッダの並び 09)。ブレッドボードの押しボタン (押すと 0)
    output [6:0] seg        // {g, f, e, d, c, b, a}。1 で点灯
);
    // 書き込んだ直後の 8 クロックは、S1 を押さなくてもリセットする (2-18)
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk) if (!por[3]) por <= por + 1'b1;
    wire rst_i = rst || !por[3];

    top_btn_seg u (.clk(clk), .rst_n(~rst_i), .btn_n(btn_n), .seg(seg));
endmodule
