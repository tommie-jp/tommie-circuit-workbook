// 12-5 の top を Tang Nano 20K に載せる包み。20K のボタンは押すと 1 なので反転して btn_n へ (8-25・15-8)
module top20k (
    input        clk,      // 4 番ピン。27 MHz
    input        btn,      // 88 番ピン。S1 (押すと 1)
    input        rxd,      // 70 番ピン。ボードの USB シリアル (BL616) から FPGA へ
    output [7:0] dac,      // ヘッダの並び 01・02・05・08〜12 (FPGA の 73・74・77・27・28・25・26・29 番)
    output       sync      // ヘッダの並び 23 (FPGA の 71 番)
);
    top u (.clk(clk), .btn_n(~btn), .rxd(rxd), .dac(dac), .sync(sync));
endmodule
