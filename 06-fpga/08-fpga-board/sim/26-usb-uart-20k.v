// 8-26 の top を Tang Nano 20K に載せる包み。20K のボタンは押すと 1 なので、反転して rst_n に渡す (8-25)
module top20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  btn,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    input  rxd,        // 70 番ピン。PC → FPGA (ボードの USB シリアル)
    output txd,        // 69 番ピン。FPGA → PC
    output err_n,      // 15 番ピン。ボードの LED (0 で点く)
    output rxd_mon,    // 73 番ピン (ヘッダの並び 01)。rxd の写し
    output txd_mon     // 74 番ピン (ヘッダの並び 02)。txd の写し
);
    top u (.clk(clk), .rst_n(~btn), .rxd(rxd), .txd(txd), .err_n(err_n),
           .rxd_mon(rxd_mon), .txd_mon(txd_mon));
endmodule
