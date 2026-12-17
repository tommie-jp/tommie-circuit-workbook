module hw_top (input clk);
    wire fast, gclk, lock;
    rPLL #(.FCLKIN("27"), .IDIV_SEL(0), .FBDIV_SEL(3), .ODIV_SEL(8), .DEVICE("GW2AR-18")) pll (
        .CLKIN(clk), .CLKOUT(fast), .LOCK(lock), .CLKOUTP(), .CLKOUTD(), .CLKOUTD3(), .RESET(1'b0), .RESET_P(1'b0),
        .CLKFB(1'b0), .FBDSEL(6'b0), .IDSEL(6'b0), .ODSEL(6'b0), .PSDA(4'b0), .DUTYDA(4'b0), .FDLY(4'b0));
    reg en = 0;
    assign gclk = fast;
    // 速いクロックの側で受け直し、回路ごとに自分の ce を持たせる (1 本で配ると、その配線が先に間に合わなくなる)
    reg [2:0] es = 0;
    wire ce0, ce1, ce2, cen;
    always @(posedge gclk) es <= {es[1:0], en};
    (* keep *) DFF f0 (.CLK(gclk), .D(es[2]), .Q(ce0));
    (* keep *) DFF f1 (.CLK(gclk), .D(es[2]), .Q(ce1));
    (* keep *) DFF f2 (.CLK(gclk), .D(es[2]), .Q(ce2));
    (* keep *) DFF fn (.CLK(gclk), .D(es[2]), .Q(cen));

    wire [7:0] c0, c1, c2;
    slow_counter #(.K(0))  d0 (.clk(gclk), .ce(ce0), .c(c0));
    slow_counter #(.K(4))  d1 (.clk(gclk), .ce(ce1), .c(c1));
    slow_counter #(.K(12)) d2 (.clk(gclk), .ce(ce2), .c(c2));

    // 基準: 反転するだけの FF の連なり。速いのは 0 段目だけ
    reg [23:0] n = 0;
    always @(posedge gclk) if (cen) n[0] <= ~n[0];
    always @(negedge n[0]) n[1] <= ~n[1];
    always @(negedge n[1]) n[23:2] <= n[23:2] + 22'd1;

    // 27 MHz の側: 16001〜16256 クロック通し、止めて待ってから比べる。長さは毎回変える。
    // 一定にすると、通した数が 256 の倍数になったとき、止まっている回路も合格に見える
    reg [7:0] v = 0;
    wire [14:0] len = 15'd16001 + {7'd0, v};
    reg [14:0] dlen = 0;
    reg [14:0] t = 0;
    reg [23:0] pn = 0, dn = 0;
    reg [7:0] p0 = 0, p1 = 0, p2 = 0;
    reg [31:0] trials = 0, e0 = 0, e1 = 0, e2 = 0;
    reg [1:0] lk = 0;
    reg primed = 0;
    wire [23:0] d = n - pn;
    wire [7:0] want = d[7:0] + {d[6:0], 1'b0};
    always @(posedge clk) begin
        lk <= {lk[0], lock};
        if (!lk[1]) begin t <= 0; en <= 0; end
        else begin
            t <= (t == 15'd16511) ? 15'd0 : t + 15'd1;
            en <= (t < len);
            if (t == 15'd16500) begin
                v <= v + 8'd97; dlen <= len; pn <= n; p0 <= c0; p1 <= c1; p2 <= c2; dn <= d; primed <= 1;
                if (primed) begin
                    trials <= trials + 1;
                    if (c0 - p0 != want) e0 <= e0 + 1;
                    if (c1 - p1 != want) e1 <= e1 + 1;
                    if (c2 - p2 != want) e2 <= e2 + 1;
                end
            end
        end
    end
    hw_jtag #(.N(6), .ID("fof"), .BUILD(32'h0F0F0002)) u_jtag (.clk(clk),
        .values({16'd0, dlen, lk[1], e2, e1, e0, 8'd0, dn, trials}));
endmodule
