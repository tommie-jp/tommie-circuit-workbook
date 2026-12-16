// 07-fir-top-9k.v  10-7 の fir_top を Tang Nano 9K に載せる包み。9K のボタンは押すと 0 なので反転して rst へ
module fir_top_9k (
    input  wire       clk,         // 52 番ピン。ボードの 27 MHz
    input  wire       rst_n,       // 4 番ピン。ボードの押しボタン (押すと 0)
    output wire       adc_cs_n,    // MCP3008 の CS/SHDN (10 番)。ヘッダの IO48 (並び 30)
    output wire       adc_sclk,    // MCP3008 の CLK (13 番)。ヘッダの IO32 (並び 27)
    output wire       adc_din,     // MCP3008 の DIN (11 番)。ヘッダの IO49 (並び 29)
    input  wire       adc_dout,    // MCP3008 の DOUT (12 番)。ヘッダの IO31 (並び 28)
    output wire [7:0] dac          // R-2R へ。ヘッダの並び 13〜20 (dac[0] が並び 13)
);
    fir_top u (.clk(clk), .rst(~rst_n), .adc_cs_n(adc_cs_n), .adc_sclk(adc_sclk),
               .adc_din(adc_din), .adc_dout(adc_dout), .dac(dac));
endmodule
