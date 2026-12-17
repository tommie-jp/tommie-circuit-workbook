// 11-17 のおまけの試験台。PLL と JTAG の窓口は、シミュレーション用の空の箱にする (速いクロックは 100 MHz)
`timescale 1ps/1ps
module rPLL(input CLKIN, output reg CLKOUT=0, output LOCK, CLKOUTP, CLKOUTD, CLKOUTD3, input RESET,RESET_P,CLKFB, input [5:0] FBDSEL,IDSEL,ODSEL, input [3:0] PSDA,DUTYDA,FDLY);
 parameter FCLKIN="27",IDIV_SEL=0,FBDIV_SEL=0,ODIV_SEL=8,DEVICE=""; assign LOCK=1; always #5000 CLKOUT=~CLKOUT; endmodule
module hw_jtag #(parameter N=1, ID="", BUILD=0)(input clk, input [32*N-1:0] values); endmodule
module tb; reg clk=0; always #18519 clk=~clk; hw_top u(clk);
 initial begin #(64'd2_000_000_000); $display("回数 %0d 不一致 %0d 時間切れ %0d クロック違い %0d 値 %08x クロック %0d", u.trials,u.bad,u.hung,u.off,u.last,u.lcyc); $finish; end endmodule
module LUT1(input I0, output F); parameter INIT=2'b01; assign F=INIT[I0]; endmodule
