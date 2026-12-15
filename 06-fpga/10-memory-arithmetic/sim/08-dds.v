// dds16.v  DDS の基本。位相アキュムレータに毎クロック FTW を足し、位相の上位 4 ビットで 16 語の正弦の表を引く
//   出る周波数 = FTW × 27 MHz ÷ 2^24。FTW = 6214 で 10 000.35 Hz
module dds16 #(
    parameter [23:0] FTW = 24'd6214     // 1 クロックに進む位相 (2^24 で 1 周)
) (
    input            clk,               // 52 番ピン。ボードの 27 MHz
    input            rst_n,             // 4 番ピン。ボードの押しボタン (押すと 0)
    output reg [7:0] dac,               // 正弦の値 (0〜255)。IO38 (dac[0]) から IO28 (dac[7]) へ
    output           sync               // 位相の前半 (0〜π) だけ 1。IO29 へ
);
    reg [23:0] phase;
    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial phase = 24'd0;

    // 16 語の正弦の表: floor(127.5 + 127.5 × sin(2π i / 16) + 0.5)
    function [7:0] sine16(input [3:0] i);
        case (i)
            4'd0:  sine16 = 8'd128;  4'd1:  sine16 = 8'd176;  4'd2:  sine16 = 8'd218;  4'd3:  sine16 = 8'd245;
            4'd4:  sine16 = 8'd255;  4'd5:  sine16 = 8'd245;  4'd6:  sine16 = 8'd218;  4'd7:  sine16 = 8'd176;
            4'd8:  sine16 = 8'd128;  4'd9:  sine16 = 8'd79;   4'd10: sine16 = 8'd37;   4'd11: sine16 = 8'd10;
            4'd12: sine16 = 8'd0;    4'd13: sine16 = 8'd10;   4'd14: sine16 = 8'd37;   default: sine16 = 8'd79;
        endcase
    endfunction

    always @(posedge clk)
        if (!rst_n) phase <= 24'd0;
        else        phase <= phase + FTW;     // 2^24 を超えた分は捨てる (1 周したら頭に戻る)

    always @(posedge clk)
        dac <= sine16(phase[23:20]);          // 上位 4 ビットだけで表を引く

    assign sync = ~phase[23];
endmodule
