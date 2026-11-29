// tb_bb.v  4 つの盤を 10 us ずつ置いて波形に残し、乱数の盤 10 000 面で、1 マスずつ辿る素朴な参照と突き合わせる
module tb_bb;
    reg  [63:0] own = 0, opp = 0;
    wire [63:0] empty, adj, legal;
    wire [6:0]  n_own, n_opp, n_legal;
    integer     i, r, c, dr, dc, d, rr, cc, seen, ng = 0, k;
    reg  [63:0] want_legal, want_adj, t, bad;
    reg  [31:0] r32;

    bitboard u (.own(own), .opp(opp), .empty(empty), .adj(adj), .legal(legal),
                .n_own(n_own), .n_opp(n_opp), .n_legal(n_legal));

    // 1 マスずつ辿る参照: 空きのマスから 8 方向へ、相手の石が 1 つ以上続いて自分の石に当たれば合法手
    task reference;
        begin
            want_legal = 64'd0; want_adj = 64'd0;
            for (i = 0; i < 64; i = i + 1) if (!own[i] && !opp[i]) begin
                r = i / 8; c = i % 8;
                for (d = 0; d < 9; d = d + 1) if (d != 4) begin
                    dr = d / 3 - 1; dc = d % 3 - 1;
                    rr = r + dr; cc = c + dc; seen = 0;
                    if (rr >= 0 && rr < 8 && cc >= 0 && cc < 8 && opp[rr * 8 + cc]) want_adj[i] = 1'b1;
                    while (rr >= 0 && rr < 8 && cc >= 0 && cc < 8 && opp[rr * 8 + cc]) begin
                        rr = rr + dr; cc = cc + dc; seen = seen + 1;
                    end
                    if (seen > 0 && rr >= 0 && rr < 8 && cc >= 0 && cc < 8 && own[rr * 8 + cc]) want_legal[i] = 1'b1;
                end
            end
        end
    endtask

    task show(input [63:0] o, input [63:0] p);
        begin
            own = o; opp = p; #10;
            reference;
            // 東へだけ、端の始末 (NOT_A) をせずにずらした場合
            t = (own << 1) & opp;
            for (k = 0; k < 5; k = k + 1) t = t | ((t << 1) & opp);
            bad = (t << 1) & empty;
            $display("own=%h opp=%h  石 %0d 対 %0d  合法手 %0d (%h)  隣の空き %0d  東を端の始末無しで: %h",
                     own, opp, n_own, n_opp, n_legal, legal, u.popcount(adj), bad);
            if (legal !== want_legal || adj !== want_adj) ng = ng + 1;
        end
    endtask

    initial begin
        $dumpfile("bb.vcd");
        $dumpvars(0, tb_bb);
        show(64'h0000_0008_1000_0000, 64'h0000_0010_0800_0000);   // 始めの局面 (黒の番)
        show(64'h0000_0000_0000_0020, 64'h0000_0000_0000_00C0);   // f1 が自分、g1・h1 が相手 (a2 は空き)
        show(64'h0000_0000_00FF_0000, 64'h0000_0000_FF00_0000);   // 3 段目が全部自分、4 段目が全部相手
        show(64'h0000_081C_3E00_0000, 64'h0000_3422_0000_0000);   // 中盤らしい形
        $dumpoff;
        for (k = 0; k < 10000; k = k + 1) begin
            for (i = 0; i < 64; i = i + 1) begin
                r32 = $random;
                own[i] = (r32[3:0] < 4'd5);                   // 5/16 を自分の石
                opp[i] = (r32[3:0] >= 4'd5 && r32[3:0] < 4'd10);  // 5/16 を相手の石、残りは空き
            end
            #1;
            reference;
            if (legal !== want_legal || adj !== want_adj || n_own + n_opp + u.popcount(empty) != 64) ng = ng + 1;
        end
        if (ng == 0) $display("PASS: 4 面と乱数の 10000 面で参照と同じ");
        else         $display("FAIL: %0d 件", ng);
        $finish;
    end
endmodule
