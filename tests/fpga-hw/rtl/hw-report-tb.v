`timescale 1ns / 1ps
// hw_report と hw_handover を、UART を字に戻して標準出力へ流す。読んで判定するのは test_hw.py
module tb_report;
    reg  clk = 1'b0, rxd = 1'b1;
    wire txd, txd2;
    always #18.5185 clk = ~clk;
    hw_report #(.ID_LEN(3), .ID("2-7"), .N(3), .NAMES({"    high", "  period", "   build"}), .EVERY(200_000)) u (
        .clk(clk), .values({32'd13500000, 32'd27000000, 32'h3fa91c20}), .txd(txd), .busy());
    hw_handover #(.ID_LEN(4), .ID("8-26"), .BUILD(32'hdeadbeef), .EVERY(200_000)) h (
        .clk(clk), .rxd(rxd), .dut_txd(1'b0), .txd(txd2));
    localparam real BIT = 8680.6;
    task rx1(output [7:0] b); integer i; begin
        @(negedge txd); #(BIT*1.5); for (i = 0; i < 8; i = i + 1) begin b[i] = txd; #BIT; end end endtask
    task rx2(output [7:0] b); integer i; begin
        @(negedge txd2); #(BIT*1.5); for (i = 0; i < 8; i = i + 1) begin b[i] = txd2; #BIT; end end endtask
    reg [7:0] a, b;
    reg [8*80-1:0] la, lb;
    initial begin la = 0; a = 0; while (a != 8'h0A) begin rx1(a); if (a > 8'h1F) la = {la, a}; end $display("%0s", la); end
    initial begin
        lb = 0; b = 0; while (b != 8'h0A) begin rx2(b); if (b > 8'h1F) lb = {lb, b}; end $display("%0s", lb);
        #(BIT*3) $display("before %b", txd2);
        rxd = 1'b0; #BIT rxd = 1'b1; #1000 $display("after %b", txd2);
        #1100000 $display("cut %b", txd2);      // 0 のままの線は 1 ms で切れる
        #8000000 $finish;
    end
endmodule
