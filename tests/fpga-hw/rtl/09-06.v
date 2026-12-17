// 9-6 の見張り (meta_detect) を 2 つ置き、MS5351 の方形波 (ボードの水晶と別の水晶) を同時に受けさせる。
//   u_slow: 本文どおり 27 MHz。1 段目が決まるのを待てる時間は 30 ns 余り
//   u_fast: PLL の 594 MHz。待てる時間は 1.7 ns から 1 段目→2 段目の経路の遅れを引いた分 (8-10 の rPLL)
// 食い違い (err) と、2 段目の出力 q の変わり目を数える。数は 27 MHz の側で数え、1 秒に 1 行送る (hw_report)
// 回路IDは 9-6。長く回す 9-6-long は、先に rtl/09-06-long.v を読ませて ID だけ替える (回路は同じ)
`ifndef META_ID
`define META_ID_LEN 3
`define META_ID "9-6"
`endif
module hw_top (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  clk1,       // 11 番ピン。MS5351 の CLK1。ここでは「クロックと無関係に変わる入力」に使う
    output txd         // 69 番ピン
);
    // ---- 27 MHz の見張り。本文の回路そのまま ----
    wire qa, erra;
    meta_detect u_slow (.clk(clk), .d_async(clk1), .q(qa), .err(erra));

    // ---- 594 MHz の見張り ----
    // 27 MHz × 22 = 594 MHz。VCO は ODIV 2 で 1188 MHz (範囲 400〜1200 MHz)
    wire fast, lock;
    rPLL #(.FCLKIN("27"), .IDIV_SEL(0), .FBDIV_SEL(21), .ODIV_SEL(2), .DEVICE("GW2AR-18")) pll (
        .CLKIN(clk), .CLKOUT(fast), .LOCK(lock), .CLKOUTP(), .CLKOUTD(), .CLKOUTD3(), .RESET(1'b0), .RESET_P(1'b0),
        .CLKFB(1'b0), .FBDSEL(6'b0), .IDSEL(6'b0), .ODSEL(6'b0), .PSDA(4'b0), .DUTYDA(4'b0), .FDLY(4'b0));
    wire qb, errb;
    meta_detect u_fast (.clk(fast), .d_async(clk1), .q(qb), .err(errb));

    // 速い側で数えると 594 MHz の加算器が要る。食い違いは稀なので、1 回ごとに反転する FF にして 27 MHz で受ける。
    // 27 MHz の 1 クロックの間に 2 回食い違うと 1 回と数えるので、数は「少なくとも」
    reg tb = 1'b0;
    always @(posedge fast) if (errb) tb <= ~tb;

    // 速いクロックの物差し: 反転するだけの FF の連なり (9-3 のおまけと同じ)。n[7] は 594 / 256 = 2.32 MHz
    reg [7:0] n = 8'd0;
    always @(posedge fast) n[0] <= ~n[0];
    always @(negedge n[0]) n[1] <= ~n[1];
    always @(negedge n[1]) n[7:2] <= n[7:2] + 6'd1;

    // ---- 27 MHz の側で数える ----
    reg [2:0] s_tb = 0, s_qb = 0, s_n7 = 0;      // 2 段で受け、3 段目と比べて変わり目を出す (9-2)
    reg [1:0] s_lock = 0;
    reg       qa_d = 1'b0;
    reg [31:0] na = 0, ea = 0, nb = 0, eb = 0, nf = 0;
    always @(posedge clk) begin
        s_tb   <= {s_tb[1:0], tb};
        s_qb   <= {s_qb[1:0], qb};
        s_n7   <= {s_n7[1:0], n[7]};
        s_lock <= {s_lock[0], lock};
        qa_d   <= qa;
        if (qa != qa_d)          na <= na + 32'd1;
        if (erra)                ea <= ea + 32'd1;
        if (s_qb[2] != s_qb[1])  nb <= nb + 32'd1;
        if (s_tb[2] != s_tb[1])  eb <= eb + 32'd1;
        if (s_n7[1] && !s_n7[2]) nf <= nf + 32'd1;
    end

    hw_report #(.ID_LEN(`META_ID_LEN), .ID(`META_ID), .N(7), .NAMES({
        "    lock", "      nf", "      eb", "      nb", "      ea", "      na", "   build"})) u_rep (
        .clk(clk), .values({31'd0, s_lock[1], nf, eb, nb, ea, na, `HW_BUILD}), .txd(txd), .busy());
endmodule
