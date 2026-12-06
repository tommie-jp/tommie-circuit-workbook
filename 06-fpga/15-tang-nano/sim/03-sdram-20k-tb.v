`timescale 1ns / 1ps
// top に SDRAM のモデルをつなぎ、試験が終わるまで回す。UART の字を読んで "PASS" / "FAIL" を出す。
// N_LOG2・STEP で試す語数と番地の飛び方、REF_CLKS・RD_LAT でコントローラをわざと壊した場合を試す
module tb_sdram;
    parameter integer N_LOG2   = 12;
    parameter [20:0]  STEP     = 21'd2049;
    parameter integer REF_CLKS = 400;
    parameter integer RD_LAT   = 2;
    parameter integer TRACE    = 0;         // 1 にすると最初の読み書きの命令の時刻を書く
    localparam real HALF = 1.0e9 / 27.0e6 / 2.0;

    reg clk = 1'b0;
    always #(HALF) clk = ~clk;

    reg  btn = 1'b0;
    wire txd;
    wire [2:0] led_n;
    wire sclk, cke, cs_n, ras_n, cas_n, we_n;
    wire [3:0] dqm;
    wire [10:0] a;
    wire [1:0] ba;
    wire [31:0] dq;

    top #(.N_LOG2(N_LOG2), .STEP(STEP), .REF_CLKS(REF_CLKS), .RD_LAT(RD_LAT)) dut (
        .clk(clk), .btn(btn), .txd(txd), .led_n(led_n),
        .O_sdram_clk(sclk), .O_sdram_cke(cke), .O_sdram_cs_n(cs_n), .O_sdram_ras_n(ras_n),
        .O_sdram_cas_n(cas_n), .O_sdram_wen_n(we_n), .O_sdram_dqm(dqm), .O_sdram_addr(a),
        .O_sdram_ba(ba), .IO_sdram_dq(dq));

    // だれも出していない間の線は、決まらない値の代わりに弱い 0 にする (読むのが遅れたら必ず違う値になる)
    assign (weak1, weak0) dq = 32'd0;

    sdram_model mem (.clk(sclk), .cke(cke), .cs_n(cs_n), .ras_n(ras_n), .cas_n(cas_n), .we_n(we_n),
                     .ba(ba), .a(a), .dqm(dqm), .dq(dq));

    // UART (115 200 bps) の字を読む
    localparam real BIT_NS = 1.0e9 / 115384.6;     // 送信は 234 クロックで 1 ビット
    reg [7:0]  rx;
    reg [47:0] msg = 48'd0;
    integer    b, nchar = 0;
    initial forever begin
        @(negedge txd);
        #(BIT_NS * 1.5);
        for (b = 0; b < 8; b = b + 1) begin
            rx[b] = txd;
            #(BIT_NS);
        end
        msg = {msg[39:0], rx};
        nchar = nchar + 1;
    end

    // 命令の時刻 (TRACE = 1 のとき)。SDRAM が読む立ち上がり (sclk) で書く
    realtime t0 = 0;
    wire [3:0] cmd = {cs_n, ras_n, cas_n, we_n};
    integer ntrace = 0;
    always @(posedge sclk)
        if (TRACE != 0 && cmd != 4'b0111 && ntrace < 40) begin
            if (t0 == 0) t0 = $realtime;
            $display("  %10.1f ns  cmd %b  ba %0d  a %03h  dq %08h", $realtime - t0, cmd, ba, a, dq);
            ntrace = ntrace + 1;
        end
    always @(posedge clk)
        if (TRACE != 0 && dut.u_ctrl.ack)
            $display("  %10.1f ns  ack  we %b  rdata %08h", $realtime - t0, dut.we, dut.rdata);

    realtime t_ready = 0, t_done = 0;
    always @(posedge dut.ready) t_ready = $realtime;

    initial begin
        #1000;
        wait (led_n[2] == 1'b1);                   // 試験中の LED が消える = 終わった
        t_done = $realtime;
        wait (nchar == 6);
        #1000;
        $display("N = %0d 語・STEP %0d・REF_CLKS %0d・RD_LAT %0d: LED 合格 %b 不合格 %b、違った語 %0d、UART \"%c%c%c%c\"",
                 1 << N_LOG2, STEP, REF_CLKS, RD_LAT, ~led_n[0], ~led_n[1], dut.errors,
                 msg[47:40], msg[39:32], msg[31:24], msg[23:16]);
        $display("  初期化 %0.1f us、試験 %0.3f ms (1 語あたり書き・読み合わせて %0.1f クロック)",
                 t_ready / 1000.0, (t_done - t_ready) / 1.0e6, (t_done - t_ready) / (2.0 * HALF) / (1 << N_LOG2));
        $display("  モデル: 書き %0d・読み %0d・リフレッシュ %0d 回 (初期化 %0d 回)、間隔の最大 %0.3f us、破った決まり %0d 件",
                 mem.n_write, mem.n_read, mem.n_ref, mem.init_ref, mem.max_ref_gap / 1000.0, mem.violations);
        $finish;
    end
endmodule
