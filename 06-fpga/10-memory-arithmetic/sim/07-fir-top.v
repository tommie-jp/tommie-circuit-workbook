// fir_top.v  Tang Nano 20K で fir5 を動かす。MCP3008 (10 ビットの ADC) の CH7 を 40 kHz ごとに読み、
//   上位 8 ビットを fir5 に入れ、出力を 8 本のピンから R-2R の抵抗網へ出す
//   27 MHz を 27 で割った 1 MHz が SPI のクロック。1 標本は 25 クロック分 (24 クロックで読み、1 クロック分は CS を上げて休む)
//   = 675 クロック = 25 us = 40 kHz
module fir_top (
    input  wire       clk,         // 4 番ピン。ボードの 27 MHz
    input  wire       rst,         // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output reg        adc_cs_n,    // MCP3008 の CS/SHDN (10 番)
    output reg        adc_sclk,    // MCP3008 の CLK (13 番)
    output reg        adc_din,     // MCP3008 の DIN (11 番)。FPGA から ADC へ
    input  wire       adc_dout,    // MCP3008 の DOUT (12 番)。ADC から FPGA へ
    output wire [7:0] dac          // R-2R へ。dac[7] が最上位
);
    // 送る 24 ビット: 0x01 (スタートビット)、0xF0 (SGL/DIFF = 1・D2 D1 D0 = 111 で CH7)、0x00。上の桁から 1 つずつ出す
    localparam [23:0] CMD = 24'h01_F0_00;

    reg  [4:0] ph;       // SPI の 1 クロックの中の位置 0〜26 (0〜12 は CLK が 0、13〜26 は 1)
    reg  [4:0] slot;     // 何クロック目か 0〜24 (0〜23 で読み、24 は休み)
    reg  [7:0] got;      // 読んだ B9〜B2 (10 ビットの上位 8 ビット)
    reg  [7:0] x;        // fir5 に入れる標本
    reg        ce;       // 1 標本ごとに 1 クロックだけ 1

    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin
        ph = 5'd0; slot = 5'd0;
        adc_cs_n = 1'b1; adc_sclk = 1'b0; adc_din = 1'b0;
        got = 8'd0; x = 8'd0; ce = 1'b0;
    end

    always @(posedge clk) begin
        if (rst) begin
            ph <= 5'd0; slot <= 5'd0;
            adc_cs_n <= 1'b1; adc_sclk <= 1'b0; adc_din <= 1'b0;
            got <= 8'd0; x <= 8'd0; ce <= 1'b0;
        end else begin
            ce <= 1'b0;
            ph <= (ph == 5'd26) ? 5'd0 : ph + 5'd1;
            if (ph == 5'd26) slot <= (slot == 5'd24) ? 5'd0 : slot + 5'd1;

            if (ph == 5'd0) begin                        // CLK を下げ、次のビットを DIN に置く
                adc_sclk <= 1'b0;
                adc_cs_n <= (slot == 5'd24);             // 24 番目は CS を上げて休む
                adc_din  <= (slot < 5'd24) ? CMD[5'd23 - slot] : 1'b0;
                if (slot == 5'd24) begin                 // 読み終えた標本を fir5 へ渡す
                    x  <= got;
                    ce <= 1'b1;
                end
            end
            if (ph == 5'd13 && slot < 5'd24) begin       // CLK を上げる。ADC は前の立ち下がりで DOUT を出してある
                adc_sclk <= 1'b1;
                if (slot >= 5'd14 && slot <= 5'd21)      // 14〜21 番目 (15〜22 クロック目) が B9〜B2
                    got <= {got[6:0], adc_dout};
            end
        end
    end

    fir5 u_fir (.clk(clk), .rst(rst), .ce(ce), .x(x), .y(dac));
endmodule
