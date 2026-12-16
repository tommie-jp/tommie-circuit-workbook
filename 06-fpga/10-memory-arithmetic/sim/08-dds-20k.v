// top_dds20k.v  Tang Nano 20K に載せる最上位。20K の押しボタン S1 は押すと 1 なので、反転して dds16 の rst_n へ入れる
module top_dds20k (
    input        clk,    // 4 番ピン。ボードの 27 MHz
    input        rst,    // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output [7:0] dac,    // ヘッダ IO73・IO74・IO77・IO27・IO28・IO25・IO26・IO29 (並び 01・02・05・08〜12)
    output       sync    // ヘッダ IO30 (並び 13)
);
    dds16 u (.clk(clk), .rst_n(~rst), .dac(dac), .sync(sync));
endmodule
