// 8-22 の top_td4 を Tang Nano 20K に載せる包み。20K のボタンは押すと 1 なので、反転して rst_n に渡す (8-25)。
// top_td4 (sim/06-same-verilog-on-fpga-td4.v) も TD4.v も変えない
module top20k (
    input        clk,       // 4 番ピン。ボードの 27 MHz
    input        btn,       // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    input  [3:0] sw_n,      // DIP スイッチ。ヘッダの 10〜13 番 (IO25・IO26・IO29・IO30)。ON で 0
    output [3:0] led_n,     // ボードの LED (15〜18 番ピン)。0 で点く
    output [3:0] out,       // ヘッダの 1・2・5・8 番 (IO73・IO74・IO77・IO27)。AD3 の DIO3〜DIO0
    output       td4_clk    // ヘッダの 9 番 (IO28)。AD3 の DIO4
);
    top_td4 u (.clk(clk), .rst_n(~btn), .sw_n(sw_n), .led_n(led_n), .out(out), .td4_clk(td4_clk));
endmodule
