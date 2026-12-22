// Tang Nano 20K の最上位。ボタンを押している間だけ、ボードの I2S のアンプ (MAX98357A) へ正弦波を送る。
// S1 (88 番) で 440 Hz、S2 (87 番) で 1 kHz。離すと PA_EN を 0 にしてアンプを止める。
// 正弦波は 10-8 の DDS と同じ作りで、位相を進めるのがクロックごとではなく標本 (46 875 Hz) ごと
// ボードの RGB LED は、出す音の大きさのレベルメーター (8-29 の level_meter)
module top #(
    parameter [23:0] FTW_A = 24'd157_482,   // 440 Hz。2^24 × 440 ÷ 46 875
    parameter [23:0] FTW_B = 24'd357_914    // 1 kHz。2^24 × 1000 ÷ 46 875
) (
    input  clk,                        // 4 番ピン。ボードの 27 MHz
    input  s1,                         // 88 番ピン。ボタン S1 (押すと 1)
    input  s2,                         // 87 番ピン。ボタン S2 (押すと 1)
    output pa_en,                      // 51 番ピン。アンプを動かす (1 で動く)
    output bclk,                       // 56 番ピン
    output lrclk,                      // 55 番ピン
    output din,                        // 54 番ピン
    output rgb                         // 79 番ピン。ボードの RGB LED (WS2812) の DIN。レベルメーター (8-29)
);
    // 64 語の正弦の表: round(2047 × sin(2π i / 64))。16 ビットの一杯 (32 767) の 1/16 (−24 dB) に抑えてある
    function signed [15:0] sine64(input [5:0] i);
        case (i)
            6'd0:    sine64 = 16'sd0;  6'd1:    sine64 = 16'sd201;  6'd2:    sine64 = 16'sd399;  6'd3:    sine64 = 16'sd594;
            6'd4:    sine64 = 16'sd783;  6'd5:    sine64 = 16'sd965;  6'd6:    sine64 = 16'sd1137;  6'd7:    sine64 = 16'sd1299;
            6'd8:    sine64 = 16'sd1447;  6'd9:    sine64 = 16'sd1582;  6'd10:   sine64 = 16'sd1702;  6'd11:   sine64 = 16'sd1805;
            6'd12:   sine64 = 16'sd1891;  6'd13:   sine64 = 16'sd1959;  6'd14:   sine64 = 16'sd2008;  6'd15:   sine64 = 16'sd2037;
            6'd16:   sine64 = 16'sd2047;  6'd17:   sine64 = 16'sd2037;  6'd18:   sine64 = 16'sd2008;  6'd19:   sine64 = 16'sd1959;
            6'd20:   sine64 = 16'sd1891;  6'd21:   sine64 = 16'sd1805;  6'd22:   sine64 = 16'sd1702;  6'd23:   sine64 = 16'sd1582;
            6'd24:   sine64 = 16'sd1447;  6'd25:   sine64 = 16'sd1299;  6'd26:   sine64 = 16'sd1137;  6'd27:   sine64 = 16'sd965;
            6'd28:   sine64 = 16'sd783;  6'd29:   sine64 = 16'sd594;  6'd30:   sine64 = 16'sd399;  6'd31:   sine64 = 16'sd201;
            6'd32:   sine64 = 16'sd0;  6'd33:   sine64 = -16'sd201;  6'd34:   sine64 = -16'sd399;  6'd35:   sine64 = -16'sd594;
            6'd36:   sine64 = -16'sd783;  6'd37:   sine64 = -16'sd965;  6'd38:   sine64 = -16'sd1137;  6'd39:   sine64 = -16'sd1299;
            6'd40:   sine64 = -16'sd1447;  6'd41:   sine64 = -16'sd1582;  6'd42:   sine64 = -16'sd1702;  6'd43:   sine64 = -16'sd1805;
            6'd44:   sine64 = -16'sd1891;  6'd45:   sine64 = -16'sd1959;  6'd46:   sine64 = -16'sd2008;  6'd47:   sine64 = -16'sd2037;
            6'd48:   sine64 = -16'sd2047;  6'd49:   sine64 = -16'sd2037;  6'd50:   sine64 = -16'sd2008;  6'd51:   sine64 = -16'sd1959;
            6'd52:   sine64 = -16'sd1891;  6'd53:   sine64 = -16'sd1805;  6'd54:   sine64 = -16'sd1702;  6'd55:   sine64 = -16'sd1582;
            6'd56:   sine64 = -16'sd1447;  6'd57:   sine64 = -16'sd1299;  6'd58:   sine64 = -16'sd1137;  6'd59:   sine64 = -16'sd965;
            6'd60:   sine64 = -16'sd783;  6'd61:   sine64 = -16'sd594;  6'd62:   sine64 = -16'sd399;  default: sine64 = -16'sd201;
        endcase
    endfunction

    reg [1:0]  b1, b2;                 // ボタンはクロックと無関係に変わるので 2 段で受ける
    reg [23:0] phase;
    reg [15:0] sample;
    reg        on;
    wire       tick;
    initial begin b1 = 2'b00; b2 = 2'b00; phase = 24'd0; sample = 16'd0; on = 1'b0; end

    always @(posedge clk) begin
        b1 <= {b1[0], s1};
        b2 <= {b2[0], s2};
        if (tick) begin                // 1 フレームに 1 回。次の標本を作る
            on <= b1[1] | b2[1];
            if (b1[1] | b2[1]) begin
                phase  <= phase + (b2[1] ? FTW_B : FTW_A);
                sample <= sine64(phase[23:18]);
            end else begin
                phase  <= 24'd0;       // 離したら位相を 0 に戻し、0 を送る
                sample <= 16'd0;
            end
        end
    end

    i2s_tx u_i2s (.clk(clk), .left(sample), .right(sample),
                  .bclk(bclk), .lrclk(lrclk), .din(din), .tick(tick));

    assign pa_en = on;

    level_meter u_meter (.clk(clk), .tick(tick), .sample(sample), .rgb(rgb));   // RGB LED: 出す音の大きさ (8-29)
endmodule
