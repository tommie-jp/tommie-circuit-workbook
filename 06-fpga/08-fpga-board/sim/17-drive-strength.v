// 同じ 50 kHz の方形波を 2 本のピンに出す。2 本の違いは制約ファイルの DRIVE (駆動の強さ) だけ
module top_drive (
    input  clk,        // 52 番ピン。ボードの 27 MHz
    input  rst_n,      // 4 番ピン。ボードの押しボタン (押すと 0)
    output sq_4ma,     // IO38。DRIVE=4
    output sq_24ma     // IO57。DRIVE=24
);
    localparam [8:0] HALF = 9'd270;   // 270 クロックごとに反転 → 27 MHz ÷ 540 = 50 kHz

    reg [8:0] cnt;
    reg       q;

    always @(posedge clk)
        if (!rst_n) begin
            cnt <= 9'd0;
            q   <= 1'b0;
        end else if (cnt == HALF - 9'd1) begin
            cnt <= 9'd0;
            q   <= ~q;
        end else begin
            cnt <= cnt + 9'd1;
        end

    assign sq_4ma  = q;
    assign sq_24ma = q;
endmodule
