`timescale 1ns / 1ps
// 20K の自己テストの top を 27 MHz で 4.6 s 回し、led_n の変わり目の時刻を書く。3.2 s から S1、3.7 s から S2 を 0.2 s ずつ押す
module tb_first_test;
    reg clk = 1'b0;
    reg s1 = 1'b0, s2 = 1'b0;
    wire [5:0] led_n;
    top dut (.clk(clk), .s1(s1), .s2(s2), .led_n(led_n));
    always #18.5185 clk = ~clk;            // 27 MHz
    always @(led_n) $display("led_n = %b at %0.6f s (s1 = %b, s2 = %b)", led_n, $realtime / 1.0e9, s1, s2);
    initial begin
        #3200000000.0 s1 = 1'b1;           // 3.2 s で S1 を押す (全点灯)
        #200000000.0  s1 = 1'b0;
        #300000000.0  s2 = 1'b1;           // 3.7 s で S2 を押す (全消灯)
        #200000000.0  s2 = 1'b0;
        #700000000.0;
        $finish;
    end
endmodule
