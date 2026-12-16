// 8-20 の top_level を Tang Nano 20K に載せる包み。20K のボタンは押すと 1 なので、反転して rst_n に渡す (8-25)
module top20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  btn,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output drv_n,      // IO77 (ヘッダの並び 05)。2SC1815 のベースへ
    input  in5,        // IO74 (ヘッダの並び 02)。5 V の信号を分圧した物
    output echo        // IO73 (ヘッダの並び 01)。受けた値を 3.3 V で出し直す
);
    top_level u (.clk(clk), .rst_n(~btn), .drv_n(drv_n), .in5(in5), .echo(echo));
endmodule
