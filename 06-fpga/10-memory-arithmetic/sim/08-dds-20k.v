// top_dds20k.v  Tang Nano 20K に載せる最上位。20K の押しボタン S1 は押すと 1 なので、反転して dds16 の rst_n へ入れる
module top_dds20k (
    input        clk,    // 4 番ピン。ボードの 27 MHz
    input        rst,    // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output [7:0] dac,    // ヘッダ 1・2・4・5・8〜11 番 (IO73・IO74・IO85・IO77・IO27・IO28・IO25・IO26)
    output       sync    // ヘッダ 12 番 (IO29)
);
    dds16 u (.clk(clk), .rst_n(~rst), .dac(dac), .sync(sync));
endmodule
