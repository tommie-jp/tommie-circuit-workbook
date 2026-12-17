// 11-17 のおまけの試験台 (cpu-top.v 用)。PLL と JTAG の窓口は空の箱。毎回の指紋を出す
`timescale 1ps/1ps
module rPLL(input CLKIN, output reg CLKOUT=0, output LOCK, CLKOUTP, CLKOUTD, CLKOUTD3, input RESET,RESET_P,CLKFB, input [5:0] FBDSEL,IDSEL,ODSEL, input [3:0] PSDA,DUTYDA,FDLY);
 parameter FCLKIN="27",IDIV_SEL=0,FBDIV_SEL=0,ODIV_SEL=8,DEVICE=""; assign LOCK=1; always #5000 CLKOUT=~CLKOUT; endmodule
module LUT1(input I0, output F); parameter INIT=2'b01; assign F=INIT[I0]; endmodule
module hw_jtag #(parameter N=1, ID="", BUILD=0)(input clk, input [32*N-1:0] values); endmodule
module tb;  reg clk=0; always #18519 clk=~clk; hw_top u(clk); integer q=0; always @(posedge clk) if(u.trials!=q) begin q<=u.trials; $display("#%0d %08x",u.trials,u.last); end 
 initial begin #(64'd1_400_000_000); $display("回数 %0d 不一致 %0d 指紋 %08x", u.trials,u.bad,u.last); $finish; end
 integer n=0; always @(posedge u.fast) if ($test$plusargs("trace") && !u.rst && n<4000) begin n<=n+1; $display("%0d %08x",n,u.obs); end endmodule
