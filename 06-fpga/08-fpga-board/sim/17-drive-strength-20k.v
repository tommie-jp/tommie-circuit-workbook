// Tang Nano 20K で 8-17 の 2 本の方形波を出す最上位。top_drive (17-drive-strength.v) はそのまま使い、ボタンの向きだけ合わせる
module top_drive20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  rst,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output sq_4ma,     // 73 番ピン (ヘッダの並び 01)。DRIVE=4
    output sq_24ma     // 31 番ピン (ヘッダの並び 14)。DRIVE=24
);
    top_drive u (.clk(clk), .rst_n(~rst), .sq_4ma(sq_4ma), .sq_24ma(sq_24ma));
endmodule
