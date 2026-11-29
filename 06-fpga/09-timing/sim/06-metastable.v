// meta_detect.v  1 段目の FF の迷いが、次の立ち上がりまで残ったかを見張る
// 1 段目 r1 の出力を、2 つの FF (ra・rb) が同じ立ち上がりで受ける。
// r1 が次の立ち上がりまでに決まっていれば ra と rb は必ず同じ値になる。
// 違えば、r1 は 1 クロック (37 ns) たっても 0 と 1 の間にいた (メタステーブルが残った)。
module meta_detect (
    input  wire clk,
    input  wire d_async,   // クロックと無関係に変わる信号
    output wire q,         // 2 段目の出力 (9-2 の同期回路の出力と同じ)
    output reg  err        // ra と rb が食い違った立ち上がりで 1 (1 クロック)
);
    reg  r1;               // 1 段目。窓を破るかもしれない
    wire ra, rb;           // 2 段目を 2 つ

    initial begin
        r1  = 1'b0;
        err = 1'b0;
    end

    // 同じ入力の FF 2 つは、合成で 1 つにまとめられてしまう (ra ^ rb は常に 0 と見なされ、消える)。
    // dff1 の中で keep を付けて、別々の FF のまま残す
    dff1 fa (.clk(clk), .d(r1), .q(ra));
    dff1 fb (.clk(clk), .d(r1), .q(rb));

    always @(posedge clk) begin
        r1  <= d_async;
        err <= ra ^ rb;    // 食い違いの印
    end

    assign q = ra;
endmodule

// dff1.v  ただの D-FF 1 個。合成では Gowin の DFF を直に置き、keep でまとめさせない
module dff1 (
    input  wire clk,
    input  wire d,
    output wire q
);
`ifdef SYNTHESIS
    (* keep *) DFF ff (.CLK(clk), .D(d), .Q(q));
`else
    reg r;
    initial r = 1'b0;
    always @(posedge clk) r <= d;
    assign q = r;
`endif
endmodule
