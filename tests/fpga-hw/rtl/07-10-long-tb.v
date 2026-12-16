`timescale 1ns / 1ps
// 7-10-long の数をボード無しで出す。cases/07-10-long.py の期待値は本文の数で、ここの結果と同じになる。
//   iverilog -g2012 "-DHW_BUILD=32'h0" で 07-10-long.v・hw-report.v・題の 10-fifo-echo.v・01-uart-tx.v・02-uart-rx.v と一緒に回す
module tb_long;
    reg clk = 1'b0;
    always #18.518 clk = ~clk;
    hw_top dut (.clk(clk), .txd());
    initial begin
        #290_000_000;                         // 9600 bps の 256 字が終わるまで
        $display("even  %0d %0d / %0d %0d", dut.c0[15:0], dut.c0[31:16], dut.m0[15:0], dut.m0[31:16]);
        $display("fast1 %0d %0d / %0d %0d", dut.c1[15:0], dut.c1[31:16], dut.m1[15:0], dut.m1[31:16]);
        $display("fast4 %0d %0d / %0d %0d", dut.c2[15:0], dut.c2[31:16], dut.m2[15:0], dut.m2[31:16]);
        $display("slow  %0d %0d / %0d %0d", dut.c3[15:0], dut.c3[31:16], dut.m3[15:0], dut.m3[31:16]);
        $display("tiny  %0d %0d / %0d %0d", dut.c4[15:0], dut.c4[31:16], dut.m4[15:0], dut.m4[31:16]);
        $display("rx    %0d %0d", dut.rx[15:0], dut.rx[31:16]);
        $finish;
    end
endmodule
