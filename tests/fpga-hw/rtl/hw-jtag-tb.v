`timescale 1ns / 1ps
// 8-26 の包みに UART で 2 字送り、JTAG で番地 0〜8 を読んで標準出力へ流す。判定は test_hw_jtag.py。
// GW_JTAG のモデルは、実機で見た並びに合わせた (tdi が 1 クロック遅れる。sc が Capture と Shift を兼ねる)
module GW_JTAG (
    input  tck_pad_i, tms_pad_i, tdi_pad_i, tdo_er1_i, tdo_er2_i,
    output tdo_pad_o, output reg tck_o, tdi_o, output test_logic_reset_o, run_test_idle_er1_o, run_test_idle_er2_o,
    output reg shift_dr_capture_dr_o, output pause_dr_o, output reg update_dr_o, enable_er1_o, enable_er2_o);
    initial {tck_o, tdi_o, shift_dr_capture_dr_o, update_dr_o, enable_er1_o, enable_er2_o} = 6'd0;
    task scan(input is_er2, input integer bits, input [39:0] send, output [39:0] got);
        integer i;
        begin
            got = 40'd0;
            enable_er1_o = !is_er2; enable_er2_o = is_er2;
            for (i = 0; i < bits + 6; i = i + 1) begin
                #83 tck_o = 1'b1;
                #1  shift_dr_capture_dr_o = (i < bits);
                    tdi_o = (i >= 1 && i <= bits) ? send[i - 1] : 1'b0;
                    update_dr_o = (i == bits + 2);
                #82 tck_o = 1'b0;
                #1  if (i < bits) got[i] = is_er2 ? tdo_er2_i : tdo_er1_i;
            end
        end
    endtask
endmodule
module BUFG (input I, output O);
    assign O = I;
endmodule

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
            u.u_jtag.u_jtag.scan(1'b1, 8, a, got);
            u.u_jtag.u_jtag.scan(1'b0, 40, 40'd0, got);
            $display("%0d %08x %02x", a, got[31:0], got[39:32]);
        end end endtask
    initial begin
        #2000 send(8'h55); send(8'h0F); #(BIT*25);
        dump;
        force u.dut_txd = 1'b0; #1100000 $display("cut %b", txd);       // 0 のままの線は 1 ms で切れる
        $finish(0);
    end
endmodule
