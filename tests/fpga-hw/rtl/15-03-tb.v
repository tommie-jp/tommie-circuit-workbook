`timescale 1ns / 1ps
// 15-3 の包みに題の SDRAM のモデルをつなぎ、2 回ぶん回す。1 回の長さ (クロック数) は cases/15-03.py の CLOCKS の元。
// verilator --binary --timing で、15-03.v・hw-report.v・題の -ctrl.v -test.v -top.v -model.v・7-1 と 7-2 の UART と一緒に回す
// (-DHW_BUILD="32'h0"、約 20 秒)。モデルは違反を 1 件言う。回と回の間の初期化でリフレッシュが空くためで、そのあと全部書き直す
module tb_sdram_hw;
    reg clk = 1'b0;
    always #18.518 clk = ~clk;
    wire sclk, cke, cs_n, ras_n, cas_n, we_n;
    wire [3:0]  dqm;
    wire [10:0] a;
    wire [1:0]  ba;
    wire [31:0] dq;
    hw_top dut (.clk(clk), .btn(1'b0), .txd(), .led_n(), .O_sdram_clk(sclk), .O_sdram_cke(cke), .O_sdram_cs_n(cs_n),
                .O_sdram_ras_n(ras_n), .O_sdram_cas_n(cas_n), .O_sdram_wen_n(we_n), .O_sdram_dqm(dqm),
                .O_sdram_addr(a), .O_sdram_ba(ba), .IO_sdram_dq(dq));
    assign (weak1, weak0) dq = 32'd0;
    sdram_model mem (.clk(sclk), .cke(cke), .cs_n(cs_n), .ras_n(ras_n), .cas_n(cas_n), .we_n(we_n),
                     .ba(ba), .a(a), .dqm(dqm), .dq(dq));
    initial begin
        wait (dut.passes + dut.fails == 32'd2 && dut.restart);
        $display("passes %0d fails %0d clocks %0d text %c%c%c%c violations %0d", dut.passes, dut.fails, dut.clocks,
                 dut.text[31:24], dut.text[23:16], dut.text[15:8], dut.text[7:0], mem.violations);
        $finish;
    end
endmodule
