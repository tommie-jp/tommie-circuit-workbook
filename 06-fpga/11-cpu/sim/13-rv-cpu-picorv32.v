// rv_cpu.v (PicoRV32 版)  枠 (rv_frame) の CPU の口に PicoRV32 を差す (11-13)
// PicoRV32 のパラメータは既定のまま。使わない口 (先読み・コプロセッサ・割り込み・トレース) は閉じる
module rv_cpu (
    input  wire        clk,
    input  wire        resetn,     // 0 でリセット
    output wire        mem_valid,  // 読み書きをしたい
    output wire        mem_instr,  // その読みは命令の取り出し
    input  wire        mem_ready,  // 枠が応えた
    output wire [31:0] mem_addr,
    output wire [31:0] mem_wdata,
    output wire [3:0]  mem_wstrb,  // 書くバイト (0000 なら読み)
    input  wire [31:0] mem_rdata,
    output wire        trap
);
    /* verilator lint_off PINCONNECTEMPTY */
    picorv32 u (
        .clk(clk), .resetn(resetn), .trap(trap),
        .mem_valid(mem_valid), .mem_instr(mem_instr), .mem_ready(mem_ready),
        .mem_addr(mem_addr), .mem_wdata(mem_wdata), .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata),
        .mem_la_read(), .mem_la_write(), .mem_la_addr(), .mem_la_wdata(), .mem_la_wstrb(),
        .pcpi_valid(), .pcpi_insn(), .pcpi_rs1(), .pcpi_rs2(),
        .pcpi_wr(1'b0), .pcpi_rd(32'd0), .pcpi_wait(1'b0), .pcpi_ready(1'b0),
        .irq(32'd0), .eoi(), .trace_valid(), .trace_data());
    /* verilator lint_on PINCONNECTEMPTY */
endmodule
