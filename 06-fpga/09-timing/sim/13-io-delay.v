`timescale 1ns/1ps
// hc595_tx.v  74HC595 へ 8 ビットを送り、同時に QH' から前の 8 ビットを読み戻す
// SRCLK は 27 MHz の 16 分周 (1.6875 MHz)。1 ビットは 16 クロックで、0〜7 が L、8〜15 が H
module hc595_tx #(
    parameter EARLY = 1           // 1 = SER を SRCLK の立ち下がりで変える (正しい)
                                  // 0 = SER を SRCLK の立ち上がりと同じクロックで変える (悪い例)
) (
    input  wire       clk,
    input  wire       start,      // 1 クロックの 1 で送り始める
    input  wire [7:0] data,       // 送る値 (上の桁から送る)
    input  wire       qh,         // 74HC595 の QH' (9 番) から戻る線
    output reg        ser,        // 74HC595 の SER (14 番)
    output reg        srclk,      // SRCLK (11 番)
    output reg        rclk,       // RCLK (12 番)
    output reg  [7:0] rx,         // QH' から読み戻した 8 ビット
    output wire       busy
);
    reg [3:0] ph;                 // 1 ビットの中の位置 (0〜15)
    reg [3:0] n;                  // 何ビット目か (0〜7)、8 = 送り終えて RCLK
    reg [7:0] sh;                 // 送る値の残り
    reg       run;

    initial begin
        ph = 0; n = 0; sh = 0; run = 0;
        ser = 0; srclk = 0; rclk = 0; rx = 0;
    end

    assign busy = run;

    always @(posedge clk) begin
        if (!run) begin
            rclk <= 1'b0;
            if (start) begin
                run <= 1'b1;
                sh  <= data;
                ph  <= 4'd0;
                n   <= 4'd0;
            end
        end else if (n == 4'd8) begin
            rclk <= (ph < 4'd8);  // 送り終えたら RCLK を 8 クロック (296 ns) だけ H
            ph   <= ph + 4'd1;
            if (ph == 4'd15) run <= 1'b0;
        end else begin
            if (ph == 4'd0) begin
                srclk <= 1'b0;
                if (EARLY) ser <= sh[7];              // 立ち下がりで変える: 立ち上がりまで 296 ns ある
            end
            if (ph == 4'd8) begin
                srclk <= 1'b1;
                if (!EARLY) ser <= sh[7];             // 悪い例: 立ち上がりと同時に変わる
                rx <= {rx[6:0], qh};                  // QH' は前の立ち上がりから 592 ns たっている
            end
            if (ph == 4'd15) begin
                sh <= {sh[6:0], 1'b0};
                n  <= n + 4'd1;
                if (n == 4'd7) srclk <= 1'b0;
            end
            ph <= ph + 4'd1;
        end
    end
endmodule
