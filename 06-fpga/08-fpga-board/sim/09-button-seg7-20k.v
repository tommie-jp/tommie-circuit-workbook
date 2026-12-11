// Tang Nano 20K に載せる最上位。8-9 の top_btn_seg をそのまま入れ、ボードのボタンの向きだけ合わせる (8-25)
module top_btn_seg_20k (
    input        clk,       // 4 番ピン。ボードの 27 MHz
    input        rst,       // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    input        btn_n,     // IO77 (ヘッダの 5 番)。ブレッドボードの押しボタン (押すと 0)
    output [6:0] seg        // {g, f, e, d, c, b, a}。1 で点灯
);
    top_btn_seg u (.clk(clk), .rst_n(~rst), .btn_n(btn_n), .seg(seg));
endmodule
