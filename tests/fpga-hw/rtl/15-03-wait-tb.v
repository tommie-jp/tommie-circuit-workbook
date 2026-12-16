`timescale 1ns / 1ps
// 15-3-wait の回路に題の SDRAM のモデルをつなぎ、語を減らして順番と判定を見る (モデルの中身は待っても消えない)。
// 回し方: verilator --binary --timing -DHW_SIM "-DHW_BUILD=32'h0" で、15-03-wait.v・hw-report.v・題の -ctrl.v -test.v -model.v・7-1 と 7-2 の UART と一緒に回す
module tb_wait;
    reg clk = 1'b0;
    always #18.518 clk = ~clk;
    reg rxd = 1'b1;
    wire sclk, cke, cs_n, ras_n, cas_n, we_n;
    wire [3:0]  dqm;
    wire [10:0] a;
    wire [1:0]  ba;
    wire [31:0] dq;
    hw_top dut (.clk(clk), .rxd(rxd), .txd(), .O_sdram_clk(sclk), .O_sdram_cke(cke), .O_sdram_cs_n(cs_n),
                .O_sdram_ras_n(ras_n), .O_sdram_cas_n(cas_n), .O_sdram_wen_n(we_n), .O_sdram_dqm(dqm),
                .O_sdram_addr(a), .O_sdram_ba(ba), .IO_sdram_dq(dq));
    assign (weak1, weak0) dq = 32'd0;
    sdram_model mem (.clk(sclk), .cke(cke), .cs_n(cs_n), .ras_n(ras_n), .cas_n(cas_n), .we_n(we_n),
                     .ba(ba), .a(a), .dqm(dqm), .dq(dq));
    task order(input [7:0] c);
        integer i, n;
        begin
            n = dut.runs;
            rxd = 1'b0; #8680;
            for (i = 0; i < 8; i = i + 1) begin rxd = c[i]; #8680; end
            rxd = 1'b1; #8680;
            wait (dut.runs == n + 1);
            $display("order %02x errors %0d refs %0d violations %0d time %0t", c, dut.errors, dut.refreshes, mem.violations, $time);
        end
    endtask
    initial begin
        #1000;
        order(8'hA0); order(8'h90); order(8'hB0); order(8'hF0); order(8'hA2); order(8'h22);
        $finish;
    end
endmodule
