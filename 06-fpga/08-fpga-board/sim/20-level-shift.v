// 5 V の回路との行き来。10 kHz の方形波を 2SC1815 で 5 V に上げ、5 V の信号を分圧して戻し、2 段で受けて 3.3 V のピンに出し直す
module top_level (
    input  clk,        // 52 番ピン。ボードの 27 MHz
    input  rst_n,      // 4 番ピン。ボードの押しボタン (押すと 0)
    output drv_n,      // IO57 (22 番ピン)。2SC1815 のベースへ。トランジスタが反転するので、ここで先に反転しておく
    input  in5,        // IO56 (21 番ピン)。5 V の信号を 10 kΩ と 15 kΩ で分圧した物 (H は約 2.9 V)
    output echo        // IO38 (1 番ピン)。受けた値を 3.3 V で出し直す (Logic で見るなら DIO0)
);
    localparam [11:0] HALF = 12'd1350;   // 1350 クロックごとに反転 → 27 MHz ÷ 2700 = 10 kHz

    reg [11:0] cnt;
    reg        sq;
    always @(posedge clk)
        if (!rst_n) begin
            cnt <= 12'd0;
            sq  <= 1'b0;
        end else if (cnt == HALF - 12'd1) begin
            cnt <= 12'd0;
            sq  <= ~sq;
        end else begin
            cnt <= cnt + 12'd1;
        end

    assign drv_n = ~sq;      // sq = 1 のとき 2SC1815 が切れ、5 V の側が H になる

    // 外から来る信号は 2 段で受ける (9-2)
    reg s1, s2;
    always @(posedge clk) begin
        s1 <= in5;
        s2 <= s1;
    end
    assign echo = s2;
endmodule
