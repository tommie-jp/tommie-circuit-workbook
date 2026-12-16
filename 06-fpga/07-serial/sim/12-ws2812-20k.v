// Tang Nano 20K の最上位。9K の top_ws2812 をそのまま入れ、ボタンの向きだけ合わせる (8-25)
module top_ws2812_20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  rst,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output din         // IO73 (ヘッダの並び 01)。74HCT125 で 5 V にして WS2812B の DIN へ
);
    top_ws2812 u (.clk(clk), .rst_n(~rst), .din(din));
endmodule
