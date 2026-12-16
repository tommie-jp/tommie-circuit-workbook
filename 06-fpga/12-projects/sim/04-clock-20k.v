// 12-4 の top を Tang Nano 20K に載せる包み。20K のボタンは押すと 1 なので反転して渡す (8-25)
module top20k (
    input        clk,          // 4 番ピン。ボードの 27 MHz
    input        btn_hour,     // 88 番ピン。ボードの押しボタン S1 (押すと 1)。時を 1 進める
    input        btn_min,      // 87 番ピン。ボードの押しボタン S2 (押すと 1)。分を 1 進める
    input        sync_n,       // ヘッダの並び 05 (FPGA の 77 番)。正時の合図 (押すと 0)
    output [7:0] seg,          // a〜g・dp
    output [3:0] dig,          // DIG1〜DIG4 のトランジスタへ
    output       sec           // ヘッダの並び 01 (FPGA の 73 番)。秒の前半だけ 1
);
    top u (.clk(clk), .btn_hour_n(~btn_hour), .btn_min_n(~btn_min), .sync_n(sync_n),
           .seg(seg), .dig(dig), .sec(sec));
endmodule
