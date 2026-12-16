// 9-8 の非同期 FIFO を、書く側 27 MHz・読む側 MS5351 (別の水晶) で流し続け、順番の食い違いを数える。
//   gray: 本文の async_fifo。bin: 位置をグレイコードにせず、2 進のまま渡す FIFO
//   jump: FIFO を使わず、8 ビットの数え上げをグレイと 2 進で渡し、2 段で受けた値が飛んだ (か戻った) 回数
//   pll : 本文の最上位 top_afifo。pll10 だけ 20K の設定に替える
module async_fifo_bin (                       // async_fifo の「2 進 → グレイ」を抜いた物
    input            wclk, winc,
    input      [7:0] wdata,
    output           wfull,
    input            rclk, rinc,
    output     [7:0] rdata,
    output           rempty,
    output reg       is_odd                   // 位置の引き算で出した中身の数が、深さの 8 を超えた
);
    reg [7:0] mem [0:7];
    reg [3:0] wbin, rbin, wq1, wq2, rq1, rq2;
    initial begin wbin = 0; rbin = 0; wq1 = 0; wq2 = 0; rq1 = 0; rq2 = 0; end
    always @(posedge wclk) begin
        if (winc && !wfull) mem[wbin[2:0]] <= wdata;
        wbin <= wbin + {3'd0, winc & ~wfull};
        {wq2, wq1} <= {wq1, rbin};
    end
    assign wfull = (wbin == {~wq2[3], wq2[2:0]});
    always @(posedge rclk) begin
        rbin <= rbin + {3'd0, rinc & ~rempty};
        {rq2, rq1} <= {rq1, wbin};
    end
    assign rempty = (rbin == rq2);
    wire [3:0] level = rq2 - rbin;
    initial is_odd = 1'b0;
    always @(posedge rclk) is_odd <= level > 4'd8;
    assign rdata  = mem[rbin[2:0]];
endmodule

// 続きの数を読めたかを数える。食い違ったら、読んだ値から数え直す
module order_count (
    input             clk, en,
    input      [7:0]  data,
    output reg [31:0] words, errors
);
    reg [7:0] want;
    initial begin words = 0; errors = 0; want = 0; end
    always @(posedge clk)
        if (en) begin
            words <= words + 32'd1; want <= data + 8'd1;
            if (data != want) errors <= errors + 32'd1;
        end
endmodule

module pll10 (input clock_in, output clock_out, output locked);   // gowin_pll -d "GW2AR-18 C8/I7" -i 27 -o 10.125 の値
    rPLL #(.FCLKIN("27.0"), .IDIV_SEL(7), .FBDIV_SEL(2), .ODIV_SEL(64)) pll (
        .CLKOUTP(), .CLKOUTD(), .CLKOUTD3(), .RESET(1'b0), .RESET_P(1'b0), .CLKFB(1'b0), .FBDSEL(6'b0), .IDSEL(6'b0),
        .ODSEL(6'b0), .PSDA(4'b0), .DUTYDA(4'b0), .FDLY(4'b0), .CLKIN(clock_in), .CLKOUT(clock_out), .LOCK(locked));
endmodule

module hw_top (input clk, clk1, output txd);
    // --- 書く側。どちらの FIFO にも 0, 1, 2, … を休まず書く ---
    reg  [7:0] gw, cbin, cgray;
    wire       gfull, gempty;
    wire [7:0] gdata;
    initial begin gw = 0; cbin = 0; cgray = 0; end
    wire [7:0] cnext = cbin + 8'd1;
    always @(posedge clk) begin
        if (!gfull) gw <= gw + 8'd1;
        cbin <= cnext; cgray <= (cnext >> 1) ^ cnext;
    end
    async_fifo #(.DW(8), .AW(3)) u_gray (.wclk(clk), .winc(1'b1), .wdata(gw), .wfull(gfull),
                                         .rclk(clk1), .rinc(1'b1), .rdata(gdata), .rempty(gempty));

    // --- 読む側 ---
    wire [31:0] gwords, gerrs;
    order_count u_g (.clk(clk1), .en(!gempty), .data(gdata), .words(gwords), .errors(gerrs));
    // 2 進の FIFO は、配置でビットごとの遅れが変わるので 8 個並べる
    wire [7:0]  bad, odd;
    genvar n;
    generate for (n = 0; n < 8; n = n + 1) begin : g_bin
        reg  [7:0]  bw;
        wire        bfull, bempty;
        wire [7:0]  bdata;
        wire [31:0] berr;
        initial bw = 0;
        always @(posedge clk) if (!bfull) bw <= bw + 8'd1;
        async_fifo_bin u_bin (.wclk(clk), .winc(1'b1), .wdata(bw), .wfull(bfull),
                              .rclk(clk1), .rinc(1'b1), .rdata(bdata), .rempty(bempty), .is_odd(odd[n]));
        order_count u_b (.clk(clk1), .en(!bempty), .data(bdata), .words(), .errors(berr));
        reg [31:0] last;
        initial last = 0;
        always @(posedge clk1) last <= berr;
        assign bad[n] = berr != last;         // このクロックで食い違った
    end endgenerate
    reg [31:0] berrs, blevel;                 // 8 個のどれかで、読んだ順番が食い違ったクロックと、中身の数が 8 を超えたクロックの数
    initial begin berrs = 0; blevel = 0; end
    always @(posedge clk1) begin
        if (bad != 8'd0) berrs <= berrs + 32'd1;
        if (odd != 8'd0) blevel <= blevel + 32'd1;
    end
    reg  [7:0] g1, g2, gold, b1, b2, bold;
    reg [31:0] gjump, bjump;
    initial begin g1 = 0; g2 = 0; gold = 0; b1 = 0; b2 = 0; bold = 0; gjump = 0; bjump = 0; end
    wire [7:0] gval = {g2[7], g2[6:0] ^ gval[7:1]};   // グレイ → 2 進 (上のビットから順に)
    wire [7:0] gstep = gval - gold, bstep = b2 - bold;
    always @(posedge clk1) begin
        g1 <= cgray; g2 <= g1; gold <= gval;
        b1 <= cbin;  b2 <= b1; bold <= b2;
        // 1 クロックの間に書く側は 3 つまでしか進まない (10.125 MHz で 2.7)。受ける時刻の揺れに 1 つ足す
        if (gstep > 8'd4) gjump <= gjump + 32'd1;
        if (bstep > 8'd4) bjump <= bjump + 32'd1;
    end

    // --- 本文の最上位 ---
    wire perr, pmsb;
    top_afifo u_pll (.clk(clk), .err(perr), .msb(pmsb));
    reg [2:0]  ps, es;
    reg [31:0] laps;                          // msb が立ち上がった回数 (256 語に 1 回)
    initial begin ps = 0; es = 0; laps = 0; end
    always @(posedge clk) begin
        ps <= {ps[1:0], pmsb}; es <= {es[1:0], perr};
        if (ps[1] && !ps[2]) laps <= laps + 32'd1;
    end

    // --- 読む側の数を clk へ渡す。1 秒に 1 回、行を送る半秒前に控える ---
    reg [24:0] sec;
    reg        ask;
    initial begin sec = 0; ask = 0; end
    always @(posedge clk) begin
        sec <= (sec == 25'd26_999_999) ? 25'd0 : sec + 25'd1;
        if (sec == 25'd13_500_000) ask <= ~ask;
    end
    reg [2:0]   asked;
    reg [191:0] held;
    initial begin asked = 0; held = 0; end
    always @(posedge clk1) begin
        asked <= {asked[1:0], ask};
        if (asked[2] != asked[1]) held <= {bjump, gjump, berrs, blevel, gerrs, gwords};
    end
    hw_report #(.ID_LEN(8), .ID("9-8-long"), .N(9),
                .NAMES({"    laps", "     err", "   bjump", "   gjump", "   berrs", "  blevel", "   gerrs", "  gwords", "   build"})) u_rep (
        .clk(clk), .values({laps, {31'd0, es[2]}, held, `HW_BUILD}), .txd(txd), .busy());
endmodule
