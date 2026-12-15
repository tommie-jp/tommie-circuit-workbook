// top_mon の試験台。CLK0 = 25 MHz、CLK1 = 50 MHz、CLK2 = 止めたまま。出力の周期と H の幅を測る
`timescale 1ns / 1ps
module tb_mon;
    reg clk0 = 1'b0, clk1 = 1'b0, clk2 = 1'b0;
    wire mon0, mon1, mon2;
    top_mon dut (.clk0(clk0), .clk1(clk1), .clk2(clk2), .mon0(mon0), .mon1(mon1), .mon2(mon2));

    always #20 clk0 = ~clk0;           // 周期 40 ns
    always #10 clk1 = ~clk1;           // 周期 20 ns

    integer edges2 = 0;
    always @(mon2) if ($time > 0) edges2 = edges2 + 1;

    realtime r0, f0, r1, f1;
    initial begin
        @(posedge mon0) r0 = $realtime; @(negedge mon0) f0 = $realtime; @(posedge mon0);
        $display("mon0: 周期 %0.0f ns (%0.3f kHz)、H %0.0f ns", $realtime - r0, 1.0e6 / ($realtime - r0), f0 - r0);
    end
    initial begin
        @(posedge mon1) r1 = $realtime; @(negedge mon1) f1 = $realtime; @(posedge mon1);
        $display("mon1: 周期 %0.0f ns (%0.3f kHz)、H %0.0f ns", $realtime - r1, 1.0e6 / ($realtime - r1), f1 - r1);
    end
    initial begin
        #10000;
        $display("mon2: 変わり目 %0d 回 (CLK2 は止めたまま)", edges2);
        $finish;
    end
endmodule
