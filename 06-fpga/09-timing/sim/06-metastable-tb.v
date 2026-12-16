// tb_meta.v  モデルの FF (meta_ff) を 1 段目にして、D を窓の真ん中へ少しずつ近づける。
// 決まるまでの時間と、2 段目 (ra・rb) が食い違うかを見る。最後に MTBF の目安を計算する。
`timescale 1ns/1fs
module tb_meta;
    localparam real HALF = 18.5185;           // 27 MHz の半周期 (ns)
    localparam real PER  = 2.0 * HALF;        // 37.037 ns
    localparam real W    = 0.1;               // 窓の幅 (仮の値) 100 ps
    localparam real TAU  = 0.05;              // τ (仮の値) 50 ps
    localparam real TCQ  = 0.5;

    reg  clk = 0;
    reg  d   = 0;
    wire q1;                                  // 1 段目 (モデル)
    reg  ra = 0, rb = 0, err = 0;             // 2 段目 2 つと食い違いの印
    integer n_err = 0;
    real t_clk = 0.0, t_x = 0.0;

    meta_ff #(.TCQ(TCQ), .W(W), .TAU(TAU)) u1 (.clk(clk), .d(d), .q(q1));

    always #(HALF) clk = ~clk;                // 立ち上がりは 18.5185 + 37.037 × k ns
    always @(posedge clk) begin
        t_clk = $realtime;
        ra  <= q1;                            // 9-2 の 2 段目と同じく 1 クロック待って受ける
        rb  <= q1;
        err <= (ra !== rb);
    end
    always @(posedge err) n_err = n_err + 1;

    // Q1 が X に入った時刻と、X を出た時刻
    always @(q1) begin
        if (q1 === 1'bx) t_x = $realtime;
        else if (t_x > 0.0) begin
            $display("  Q1 は X に入り、%7.1f ps 余計にかかって %b に決まった",
                     ($realtime - t_clk - TCQ) * 1000.0, q1);
            t_x = 0.0;
        end
    end

    // k 番目の立ち上がりの dt ns 前に D を反転する
    task flip_before(input integer k, input real dt);
        real t;
        begin
            t = HALF + PER * k - dt;
            #(t - $realtime) d = ~d;
            $display("D を %0d 番目の立ち上がりの %9.5f ps 前に反転 (窓の真ん中から %9.5f ps)",
                     k, dt * 1000.0, (dt - W / 2.0) * 1000.0);
        end
    endtask

    real tr;
    integer i;
    initial begin
        $dumpfile("meta.vcd");
        $dumpvars(0, tb_meta);
        flip_before(2, 0.2);            // 窓の外 (200 ps 前)
        flip_before(4, 0.09);           // 窓の中、真ん中から 40 ps
        flip_before(6, 0.07);           // 20 ps
        flip_before(8, 0.051);          // 1 ps
        flip_before(10, 0.05001);       // 10 fs
        flip_before(12, 0.049999);      // 真ん中の 1 fs 後 (古い値に決まる)
        #(PER * 3);
        $display("2 段目の食い違い %0d 回", n_err);

        // MTBF の目安 = exp(tr / τ) / (W × f_clk × f_data)。f_data は 1 秒あたりの変化の数
        $display("MTBF の目安 (W = 100 ps・τ = 50 ps・f_clk = 27 MHz・f_data = 2e6 回/s)");
        for (i = 0; i < 4; i = i + 1) begin
            tr = (i == 0) ? 0.5 : (i == 1) ? 1.0 : (i == 2) ? 2.0 : 33.91;   // 33.91 は 20K の見積り (9K は 30.03)
            $display("  決まるのを待てる時間 %6.2f ns: log10(MTBF/s) = %7.2f", tr,
                     (tr / TAU) / $ln(10.0) - $log10(W * 1.0e-9 * 27.0e6 * 2.0e6));
        end
        $finish;
    end
endmodule
