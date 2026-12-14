`timescale 1ns / 1ps
// 9K の top.v (8-25) を 27 MHz のクロックで回し、led_n の変わり目の時刻を書く。途中でボタン (rst_n = 0) を 0.3 s 押す
module tb_top;
    reg clk = 1'b0;
    reg rst_n = 1'b0;
    wire led_n;
    top dut (.clk(clk), .rst_n(rst_n), .led_n(led_n));
    always #18.5185 clk = ~clk;            // 27 MHz
    always @(led_n) $display("led_n = %b at %0.6f s (rst_n = %b)", led_n, $realtime / 1.0e9, rst_n);
    initial begin
        #200 rst_n = 1'b1;
        #1700000000.0 rst_n = 1'b0;        // 1.7 s でボタンを押す (LED は点いている最中)
        #300000000.0  rst_n = 1'b1;        // 2.0 s で離す
        #1200000000.0;
        $finish;
    end
endmodule
