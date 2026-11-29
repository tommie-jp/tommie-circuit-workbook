// meta_ff.v  メタステーブルを真似る D-FF のモデル (Icarus Verilog の 4 値で X を使う。仮の値)
// 窓は立ち上がりの前 W ns。D が窓の中で変わると Q は X (0 でも 1 でもない) になり、
// 窓の真ん中からの距離 x に応じて、TAU × ln((W / 2) / x) だけ余計にかかってから決まる。
// 真ん中より前に変わったら新しい値、後なら古い値に決まる。合成しない。
`timescale 1ns/1fs
module meta_ff #(
    parameter real TCQ = 0.5,    // ふつうの clk-to-q (ns)
    parameter real W   = 0.1,    // 窓の幅 (ns) = 100 ps
    parameter real TAU = 0.05    // 決まる速さの時定数 τ (ns) = 50 ps
) (
    input  wire clk,
    input  wire d,
    output reg  q
);
    real t_d = -1000.0;          // D が最後に変わった時刻
    real dt;                     // D が変わってから立ち上がりまで
    real x;                      // 窓の真ん中からの距離
    real extra;                  // 余計にかかった時間
    reg  v_new, v_old;

    initial q = 1'b0;
    always @(d) t_d = $realtime;

    always @(posedge clk) begin
        dt    = $realtime - t_d;
        v_new = d;
        v_old = q;
        if (dt > 0.0 && dt < W) begin
            x = (dt > W / 2.0) ? dt - W / 2.0 : W / 2.0 - dt;
            extra = (x > 0.0) ? TAU * $ln((W / 2.0) / x) : 100.0;
            #(TCQ) q = 1'bx;                         // 迷っている
            #(extra) q = (dt > W / 2.0) ? v_new : v_old;
        end else begin
            #(TCQ) q = v_new;
        end
    end
endmodule
