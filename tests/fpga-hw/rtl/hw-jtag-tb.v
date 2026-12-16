`timescale 1ns / 1ps
// 8-26 の包みに UART で 2 字送り、JTAG で番地 0〜8 を読んで標準出力へ流す。判定は test_hw_jtag.py。
// GW_JTAG のモデルは hw-jtag-model.v
module tb_jtag;
    reg  clk = 1'b0, rxd = 1'b1;
    wire txd, err_n;
    always #18.5185 clk = ~clk;
    hw_top u (.clk(clk), .btn(1'b0), .rxd(rxd), .txd(txd), .err_n(err_n), .rxd_mon(), .txd_mon());
    localparam real BIT = 8680.6;
    task send(input [7:0] b); integer i; begin
        rxd = 1'b0; #BIT; for (i = 0; i < 8; i = i + 1) begin rxd = b[i]; #BIT; end rxd = 1'b1; #BIT; end endtask
    task dump; integer a; reg [39:0] got; begin
        for (a = 0; a < 9; a = a + 1) begin
            u.u_jtag.u_bus.u_jtag.scan(1'b1, 8, a, got);
            u.u_jtag.u_bus.u_jtag.scan(1'b0, 40, 40'd0, got);
            $display("%0d %08x %02x", a, got[31:0], got[39:32]);
        end end endtask
    initial begin
        #2000 send(8'h55); send(8'h0F); #(BIT*25);
        dump;
        force u.dut_txd = 1'b0; #1100000 $display("cut %b", txd);       // 0 のままの線は 1 ms で切れる
        $finish(0);
    end
endmodule
