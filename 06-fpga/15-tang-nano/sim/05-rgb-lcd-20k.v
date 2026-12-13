// 15-5 の top_lcd を Tang Nano 20K に載せる包み。20K のボタンは押すと 1 なので、反転して rst_n に渡す (8-25)。
// top_lcd・lcd_timing は 9K と同じ物を 1 行も変えずに使う。替わるのはピンの番号 (05-rgb-lcd-20k.cst) だけ
module top20k (
    input        clk,          // 4 番ピン。ボードの 27 MHz
    input        btn,          // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output       lcd_clk,      // 77 番ピン。ドットクロック 9 MHz
    output       lcd_hsync,    // 25 番ピン
    output       lcd_vsync,    // 26 番ピン
    output       lcd_de,       // 48 番ピン。見える所で 1
    output [4:0] lcd_r,        // 42・41・40・39・38 番ピン ([0] から)
    output [5:0] lcd_g,        // 37・36・35・34・33・32 番ピン
    output [4:0] lcd_b         // 31・30・29・28・27 番ピン
);
    top_lcd u (.clk(clk), .rst_n(~btn), .lcd_clk(lcd_clk), .lcd_hsync(lcd_hsync), .lcd_vsync(lcd_vsync),
               .lcd_de(lcd_de), .lcd_r(lcd_r), .lcd_g(lcd_g), .lcd_b(lcd_b));
endmodule
