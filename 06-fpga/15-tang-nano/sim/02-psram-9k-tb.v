`timescale 1ns / 1ps
// top に PSRAM のモデルをつなぎ、試験が終わるまで回す。UART の字を読んで "PASS" / "FAIL" を出す。
// CR0・LAT でコントローラの設定を変えた場合 (設定を書かない・レイテンシを数え違える) を試す
module tb_psram;
    parameter integer N_LOG2 = 10;
    parameter [20:0]  STEP   = 21'd2049;
    parameter [15:0]  CR0    = 16'h8FEF;
    parameter integer LAT    = 6;
    parameter integer TRACE  = 0;           // 1 にすると最初の読み書きの CK の変わり目を書く
    localparam real HALF = 1.0e9 / 27.0e6 / 2.0;

    reg clk = 1'b0;
    always #(HALF) clk = ~clk;

    reg  btn_n = 1'b1;
    wire txd;
    wire [2:0] led_n;
    wire [1:0] ck, ck_n, cs_n, reset_n, rwds;
    wire [15:0] dq;

    top #(.N_LOG2(N_LOG2), .STEP(STEP), .CR0(CR0), .LAT(LAT)) dut (
        .clk(clk), .btn_n(btn_n), .txd(txd), .led_n(led_n),
        .O_psram_ck(ck), .O_psram_ck_n(ck_n), .O_psram_cs_n(cs_n), .O_psram_reset_n(reset_n),
        .IO_psram_dq(dq), .IO_psram_rwds(rwds));

    // だれも出していない間のデータの線は、決まらない値の代わりに弱い 0 にする (読む時刻がずれたら必ず違う値になる)
    assign (weak1, weak0) dq[7:0] = 8'd0;

    psram_model mem (.ck(ck[0]), .ck_n(ck_n[0]), .cs_n(cs_n[0]), .reset_n(reset_n[0]),
                     .dq(dq[7:0]), .rwds(rwds[0]));

    // 1 番の石は選ばれないこと
    integer die1 = 0;
    always @(cs_n[1] or ck[1]) if ($time > 0 && (cs_n[1] !== 1'b1 || ck[1] !== 1'b0)) die1 = die1 + 1;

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

    // CK の変わり目ごとの線の値 (TRACE = 1 のとき)
    realtime t0 = 0;
    integer ntrace = 0;
    always @(negedge cs_n[0]) if (TRACE != 0 && ntrace < 120) begin
        if (t0 == 0) t0 = $realtime;
        $display("  %9.1f ns  CS# 下げる", $realtime - t0);
    end
    always @(posedge cs_n[0]) if (TRACE != 0 && t0 != 0 && ntrace < 120)
        $display("  %9.1f ns  CS# 上げる", $realtime - t0);
    always @(ck[0]) if (TRACE != 0 && !cs_n[0] && ntrace < 120) begin
        $display("  %9.1f ns  CK %b  dq %02h  rwds %b", $realtime - t0, ck[0], dq[7:0], rwds[0]);
        ntrace = ntrace + 1;
    end
    always @(posedge clk)
        if (TRACE != 0 && dut.u_ctrl.ack)
            $display("  %9.1f ns  ack  we %b  rdata %04h  rwds_ok %b", $realtime - t0, dut.we, dut.rdata, dut.rwds_ok);

    realtime t_ready = 0, t_done = 0;
    always @(posedge dut.ready) t_ready = $realtime;

    initial begin
        wait (led_n[2] == 1'b0);                   // 試験中の LED が点く
        wait (led_n[2] == 1'b1);                   // 消える = 終わった
        t_done = $realtime;
        wait (nchar == 6);
        #1000;
        $display("N = %0d 語・STEP %0d・CR0 %04h・LAT %0d: LED 合格 %b 不合格 %b、違った語 %0d、UART \"%c%c%c%c\"",
                 1 << N_LOG2, STEP, CR0, LAT, ~led_n[0], ~led_n[1], dut.errors,
                 msg[47:40], msg[39:32], msg[31:24], msg[23:16]);
        $display("  初期化 %0.1f us、試験 %0.3f ms (1 語あたり書き・読み合わせて %0.1f クロック)",
                 t_ready / 1000.0, (t_done - t_ready) / 1.0e6, (t_done - t_ready) / (2.0 * HALF) / (1 << N_LOG2));
        $display("  モデル: 設定 %0d・書き %0d・読み %0d 回、設定レジスタ 0 = %04h、破った決まり %0d 件、1 番の石が動いた %0d 回",
                 mem.n_cfg, mem.n_write, mem.n_read, mem.cr0, mem.violations, die1);
        $finish;
    end
endmodule
