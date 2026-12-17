// 9-4 の輪 (top_ring) を、段数 3・5・7・9 ごとに 3 個ずつ、計 12 個置き、1 個ずつ発振させて数える。
// 同じ段数の 3 個は置かれる場所が違うので、配線の遅れの違いも 1 回の書き込みで見える。
// 一度に回すのは 1 個だけ。となりの輪の電源の揺れや、輪どうしの引き込みを混ぜない
module ring_bank #(
    parameter GATE   = 6_750_000,               // 数える長さ (27 MHz で 0.25 秒)
    parameter SETTLE = 27_000                   // 輪を替えてから数え始めるまで (1 ms)
) (
    input                clk,
    output reg [32*13-1:0] counts,              // 分周した出力の立ち上がりの数。0 番が一番下、12 番は全部止めたとき
    output reg [31:0]    rounds                 // 13 個を一巡した回数
);
    reg  [12:0] sel;                            // 1 つだけ 1。輪の en に直に使うので、FF から出す
    wire [11:0] div;
    genvar g;
    generate
        for (g = 0; g < 12; g = g + 1) begin : bank
            top_ring #(.N(3 + 2*(g/3))) u (.en(sel[g]), .div_out(div[g]));
        end
    endgenerate

    // 止まっている輪の出力は動かないので、全部の XOR は回っている 1 個と同じ回数だけ変わる。
    // 輪が 13 GHz でも 1/1024 は 13 MHz で、27 MHz で受けて数えられる
    reg [3:0]  s;
    reg [31:0] timer, n;
    reg [3:0]  k;
    // 全部止めた所 (12 番) から始める
    initial begin sel = 13'h1000; s = 0; timer = 0; n = 0; k = 4'd12; counts = 0; rounds = 0; end
    always @(posedge clk) begin
        s     <= {s[2:0], ^div};
        timer <= timer + 32'd1;
        if (timer < SETTLE) n <= 32'd0;
        else if (s[2] && !s[3]) n <= n + 32'd1;
        if (timer == SETTLE + GATE) begin
            counts[32*k +: 32] <= n;
            timer <= 32'd0;
            sel   <= {sel[11:0], sel[12]};
            k     <= (k == 4'd12) ? 4'd0 : k + 4'd1;
            if (k == 4'd11) rounds <= rounds + 32'd1;
        end
    end
endmodule

module hw_top (
    input  clk,        // 4 番ピン
    output txd         // 69 番ピン
);
    wire [32*13-1:0] counts;
    wire [31:0]      rounds;
    ring_bank u_bank (.clk(clk), .counts(counts), .rounds(rounds));
    hw_report #(.ID_LEN(3), .ID("9-4"), .N(15), .NAMES({
        "  rounds", "     off", "     n9c", "     n9b", "     n9a", "     n7c", "     n7b", "     n7a",
        "     n5c", "     n5b", "     n5a", "     n3c", "     n3b", "     n3a", "   build"})) u_rep (
        .clk(clk), .values({rounds, counts, `HW_BUILD}), .txd(txd), .busy());
endmodule
