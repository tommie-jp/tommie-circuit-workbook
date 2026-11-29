// tb_rst.v  リセットを解く時刻を立ち上がりの前後で少しずつ動かし、リングが壊れるかを見る。
// FF ごとにリセットが届く時刻をずらす (q[0] は 0 ns、q[1] は 1 ns 遅れて届く。仮の値)
`timescale 1ns/1ps
module tb_rst;
    localparam real HALF = 18.5185;    // 27 MHz
    localparam real SKEW = 1.0;        // q[1]〜q[3] へのリセットの線の遅れ (仮の値)

    reg  clk = 0;
    reg  arst_n = 0;                   // 外から来るリセット
    wire rst_n_s;                      // 合わせた後のリセット
    wire [3:0] q_raw, q_sync;
    wire [3:0] d_raw, d_sync;          // FF ごとに届くリセット

    // 合わせない: 外のリセットを直に配る。合わせる: rst_sync を通して配る
    assign d_raw[0] = arst_n;
    assign #(SKEW) d_raw[3:1] = {3{arst_n}};
    rst_sync us (.clk(clk), .arst_n(arst_n), .rst_n(rst_n_s));
    assign d_sync[0] = rst_n_s;
    assign #(SKEW) d_sync[3:1] = {3{rst_n_s}};

    ring4 u_raw  (.clk(clk), .en(1'b1), .rst_n(d_raw),  .q(q_raw));
    ring4 u_sync (.clk(clk), .en(1'b1), .rst_n(d_sync), .q(q_sync));

    always #(HALF) clk = ~clk;         // 立ち上がりは 18.5185 + 37.037 × k ns

    integer k, bad_raw = 0, bad_sync = 0;
    real off;
    initial begin
        for (k = 0; k < 9; k = k + 1) begin
            off = -1.7 + 0.4 * k;      // 立ち上がりからの、解く時刻 (ns。負は前)
            arst_n = 0;
            #(18.5185 + 37.037 * (8 * k + 4) + off - $realtime);
            arst_n = 1;                // ここで解く
            #(37.037 * 6);             // 6 クロック回す
            if (q_raw  != 4'b0001 && q_raw  != 4'b0010 && q_raw  != 4'b0100 && q_raw  != 4'b1000) bad_raw  = bad_raw + 1;
            if (q_sync != 4'b0001 && q_sync != 4'b0010 && q_sync != 4'b0100 && q_sync != 4'b1000) bad_sync = bad_sync + 1;
            $display("立ち上がりから %5.1f ns で解いた: 合わせない %b、合わせる %b", off, q_raw, q_sync);
        end
        $display("1 が 1 つでなくなった回数: 合わせない %0d / 9、合わせる %0d / 9", bad_raw, bad_sync);
        $finish;
    end

    initial begin
        $dumpfile("rst.vcd");
        $dumpvars(0, tb_rst);
    end
endmodule
