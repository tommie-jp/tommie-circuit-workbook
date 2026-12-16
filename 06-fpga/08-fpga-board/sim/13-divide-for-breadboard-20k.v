// Tang Nano 20K で 8-13 の分周を動かす最上位。top_div と違うのはボタンの向きとピンの番号だけ
module top_div_20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  rst,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output out_3m,     // 73 番ピン (ヘッダの並び 01)。27 MHz ÷ 9   = 3 MHz
    output out_1m,     // 74 番ピン (ヘッダの並び 02)。27 MHz ÷ 27  = 1 MHz
    output out_100k    // 77 番ピン (ヘッダの並び 05)。27 MHz ÷ 270 = 100 kHz
);
    clkdiv #(.N(9))   d3m   (.clk(clk), .rst(rst), .out(out_3m));
    clkdiv #(.N(27))  d1m   (.clk(clk), .rst(rst), .out(out_1m));
    clkdiv #(.N(270)) d100k (.clk(clk), .rst(rst), .out(out_100k));
endmodule
