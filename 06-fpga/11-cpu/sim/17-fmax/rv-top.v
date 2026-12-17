// 11-17 のおまけ: PicoRV32 の最高クロックを測る最上位。CPU と RAM は PLL の速いクロック、判定と JTAG は 27 MHz
// 毎回リセットからやり直し、総和・クロック数・時間切れを数える。HEX・WANT・CYC は rv-build.sh が決める
module hw_top (input clk);
    wire fast, lock;
    rPLL #(.FCLKIN("27"), .IDIV_SEL(0), .FBDIV_SEL(3), .ODIV_SEL(8), .DEVICE("GW2AR-18")) pll (
        .CLKIN(clk), .CLKOUT(fast), .LOCK(lock), .CLKOUTP(), .CLKOUTD(), .CLKOUTD3(), .RESET(1'b0), .RESET_P(1'b0),
        .CLKFB(1'b0), .FBDSEL(6'b0), .IDSEL(6'b0), .ODSEL(6'b0), .PSDA(4'b0), .DUTYDA(4'b0), .FDLY(4'b0));
    reg go = 0;                                  // 27 MHz の側から: 1 で走らせる
    reg [2:0] gs = 0;
    reg rst = 1;
    always @(posedge fast) begin gs <= {gs[1:0], go}; rst <= !gs[2]; end
    wire halt, trap;
    wire [31:0] code;
    rv_frame #(.MEM_WORDS(1024), .HEX(`HEX)) u (.clk(fast), .rst(rst), .txd(), .pin(), .halt(halt),
        .exit_code(code), .trap(trap), .bad_addr());
    reg [19:0] cyc = 0;                          // リセットが明けてから止まるまでのクロック数
    always @(posedge fast) if (rst) cyc <= 0; else if (!halt) cyc <= cyc + 1;

    // 正しい答えとクロック数。LUT の中身で持ち、プログラムを替えても配置配線が変わらないようにする
    wire [51:0] want;
    localparam [51:0] W = {`CYC, `WANT};
    genvar i;
    generate for (i = 0; i < 52; i = i + 1) begin : wt
        (* keep *) LUT1 #(.INIT(W[i] ? 2'b11 : 2'b00)) k (.I0(lock), .F(want[i]));
    end endgenerate
    reg [17:0] t = 0, took = 0;
    reg [1:0] hs = 0, lk = 0;
    reg [31:0] trials = 0, bad = 0, hung = 0, off = 0, last = 0;
    reg [19:0] lcyc = 0;
    wire timeout = (t == 18'd200000);            // 約 7.4 ms
    always @(posedge clk) begin
        lk <= {lk[0], lock};
        hs <= {hs[0], halt};
        if (!lk[1]) begin t <= 0; go <= 0; end
        else if (t < 18'd64) begin t <= t + 1; go <= 0; end
        else begin
            go <= 1; t <= t + 1;
            if (t > 18'd80 && (hs[1] || timeout)) begin
                t <= 0; go <= 0; trials <= trials + 1; took <= t; last <= code; lcyc <= cyc;
                if (!hs[1]) hung <= hung + 1;
                else begin
                    if (code != want[31:0]) bad <= bad + 1;
                    if (cyc != want[51:32]) off <= off + 1;
                end
            end
        end
    end
    hw_jtag #(.N(7), .ID("rvfm"), .BUILD(32'h0F0F0003)) u_jtag (.clk(clk),
        .values({12'd0, lcyc, 13'd0, lk[1], took, last, off, hung, bad, trials}));
endmodule
