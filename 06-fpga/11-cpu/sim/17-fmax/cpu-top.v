// 11-17 のおまけ: いろいろな CPU の最高クロックを測る最上位。CPU は PLL の速いクロック、判定と JTAG は 27 MHz
// CPU の番地とデータ (obs) を毎クロック混ぜて 32 ビットの指紋を作り、32768 クロックめの値を正解と比べる
module hw_top (input clk);
    wire fast, lock;
    rPLL #(.FCLKIN("27"), .IDIV_SEL(0), .FBDIV_SEL(3), .ODIV_SEL(8), .DEVICE("GW2AR-18")) pll (
        .CLKIN(clk), .CLKOUT(fast), .LOCK(lock), .CLKOUTP(), .CLKOUTD(), .CLKOUTD3(), .RESET(1'b0), .RESET_P(1'b0),
        .CLKFB(1'b0), .FBDSEL(6'b0), .IDSEL(6'b0), .ODSEL(6'b0), .PSDA(4'b0), .DUTYDA(4'b0), .FDLY(4'b0));
    reg go = 0;
    reg [2:0] gs = 0;
    reg rst = 1, rs1 = 1, run = 0;
    always @(posedge fast) begin gs <= {gs[1:0], go}; rst <= !gs[2]; rs1 <= rst; end
    wire [31:0] obs;
    dut d (.clk(fast), .rst(rst), .obs(obs));
    reg [31:0] s = 0, sig = 0;
    reg [15:0] cyc = 0;                          // 一番上のビットが 1 になったら止める。比べる回路が要らない
    always @(posedge fast) begin
        s   <= obs;
        run <= !rs1 && !cyc[15];
        if (rs1) cyc <= 0; else if (!cyc[15]) cyc <= cyc + 1;
        if (rs1) sig <= 0; else if (run) sig <= {sig[30:0], sig[31] ^ sig[21] ^ sig[1] ^ sig[0]} ^ s;
    end
    wire [31:0] want;                            // 正解は LUT の中身で持つ (プログラムを替えても配置が変わらない)
    localparam [31:0] W = `WANT;
    genvar i;
    generate for (i = 0; i < 32; i = i + 1) begin : wt
        (* keep *) LUT1 #(.INIT(W[i] ? 2'b11 : 2'b00)) k (.I0(lock), .F(want[i]));
    end endgenerate
    reg [15:0] t = 0, took = 0;
    reg [1:0] hs = 0, lk = 0;
    reg [31:0] trials = 0, bad = 0, last = 0;
    always @(posedge clk) begin
        lk <= {lk[0], lock};
        hs <= {hs[0], cyc[15]};
        if (!lk[1]) begin t <= 0; go <= 0; end
        else if (t < 16'd64) begin t <= t + 1; go <= 0; end
        else begin
            go <= 1; t <= t + 1;
            if (t > 16'd80 && (hs[1] || &t)) begin
                t <= 0; go <= 0;
            end
            // 止まったのを見てから 1 クロック待った値で比べる (指紋はもう動かない)
            if (t > 16'd80 && (hs[1] || &t)) begin
                trials <= trials + 1; took <= t; last <= sig;
                if (!hs[1] || sig != want) bad <= bad + 1;
            end
        end
    end
    hw_jtag #(.N(4), .ID("cpuf"), .BUILD(32'h0F0F0004)) u_jtag (.clk(clk), .values({15'd0, lk[1], took, last, bad, trials}));
endmodule
