`timescale 1ns/1ps
// top_io.v  75.9 µs ごとに 0xA5 と 0x3C を交互に 74HC595 へ送り、読み戻した値の上 6 ビットを LED に出す
module top_io (
    input  wire       clk,       // 52 番ピン。ボードの 27 MHz
    input  wire       qh,        // 38 番ピン (IO38)。74HC595 の QH' (9 番) から
    output wire       ser,       // 39 番ピン (IO39)。74HC595 の SER (14 番) へ
    output wire       srclk,     // 37 番ピン (IO37)。SRCLK (11 番) へ
    output wire       rclk,      // 36 番ピン (IO36)。RCLK (12 番) へ
    output wire [5:0] led_n      // 10・11・13・14・15・16 番ピン。読み戻しの上 6 ビット (0 で点く)
);
    reg [10:0] cnt;              // 2048 クロック = 75.9 µs ごとに送る
    reg        sel;              // 0 なら 0xA5、1 なら 0x3C
    /* verilator lint_off UNUSEDSIGNAL */
    wire [7:0] rx;               // 下の 2 ビットは LED が足りないので出さない
    wire       busy;
    /* verilator lint_on UNUSEDSIGNAL */
    initial begin
        cnt = 11'd0;
        sel = 1'b0;
    end

    always @(posedge clk) begin
        cnt <= cnt + 11'd1;
        if (cnt == 11'h7FF) sel <= ~sel;
    end

    hc595_tx #(.EARLY(1)) u (
        .clk(clk), .start(cnt == 11'd0), .data(sel ? 8'h3C : 8'hA5), .qh(qh),
        .ser(ser), .srclk(srclk), .rclk(rclk), .rx(rx), .busy(busy));

    assign led_n = ~rx[7:2];
endmodule
