// Tang Nano 9K の HDMI の受け口に、フレームバッファの絵を出す最上位。8-19 の top_hdmi の video_core を fb_core に替えただけ。
// 27 MHz → PLL で 126 MHz (画素の 5 倍) → CLKDIV で 25.2 MHz (画素)。OSER10 が 10 ビットを 1 本に並べ、ELVDS_OBUF が差動で出す
module top_fb (
    input        clk,          // 52 番ピン。ボードの 27 MHz
    input        rst_n,        // 4 番ピン。ボードの押しボタン (押すと 0)
    output       tmds_clk_p,   // 69・68 番ピン (HDMI の受け口へ。ボードの上で配線済み)
    output       tmds_clk_n,
    output [2:0] tmds_d_p,     // 71・70 / 73・72 / 75・74 番ピン
    output [2:0] tmds_d_n
);
    wire clk_5x, clk_px, locked;

    /* verilator lint_off PINCONNECTEMPTY */    // 使わない PLL の出力 (CLKOUTP・CLKOUTD・CLKOUTD3)
    rPLL #(
        .FCLKIN("27.0"),
        .IDIV_SEL(2),          // → 9 MHz
        .FBDIV_SEL(13),        // → 126 MHz (gowin_pll で求めた)
        .ODIV_SEL(4)           // → VCO 504 MHz
    ) pll (.CLKOUTP(), .CLKOUTD(), .CLKOUTD3(), .RESET(1'b0), .RESET_P(1'b0), .CLKFB(1'b0),
           .FBDSEL(6'b0), .IDSEL(6'b0), .ODSEL(6'b0), .PSDA(4'b0), .DUTYDA(4'b0), .FDLY(4'b0),
           .CLKIN(clk), .CLKOUT(clk_5x), .LOCK(locked));
    /* verilator lint_on PINCONNECTEMPTY */

    CLKDIV #(.DIV_MODE("5")) div5 (.HCLKIN(clk_5x), .RESETN(locked), .CALIB(1'b0), .CLKOUT(clk_px));

    // PLL が落ち着くまでと、ボタンを押している間はリセット (画素のクロックに合わせて 2 段で受ける)
    reg [1:0] rst_s;
    always @(posedge clk_px or negedge locked)
        if (!locked) rst_s <= 2'b11;
        else         rst_s <= {rst_s[0], ~rst_n};
    wire rst = rst_s[1];

    wire [9:0] t0, t1, t2;
    /* verilator lint_off PINCONNECTEMPTY */
    fb_core core (.clk(clk_px), .rst(rst), .tmds0(t0), .tmds1(t1), .tmds2(t2),
                  .de_q(), .hsync_q(), .vsync_q());
    /* verilator lint_on PINCONNECTEMPTY */

    wire [2:0] ser;
    wire [9:0] t [0:2];
    assign t[0] = t0;
    assign t[1] = t1;
    assign t[2] = t2;
    genvar c;
    generate
        for (c = 0; c < 3; c = c + 1) begin : g_ser
            OSER10 s (.Q(ser[c]),
                      .D0(t[c][0]), .D1(t[c][1]), .D2(t[c][2]), .D3(t[c][3]), .D4(t[c][4]),
                      .D5(t[c][5]), .D6(t[c][6]), .D7(t[c][7]), .D8(t[c][8]), .D9(t[c][9]),
                      .PCLK(clk_px), .FCLK(clk_5x), .RESET(rst));
            ELVDS_OBUF o (.I(ser[c]), .O(tmds_d_p[c]), .OB(tmds_d_n[c]));
        end
    endgenerate

    // クロックの通り道は画素のクロックそのもの (Sipeed の例と同じ)
    ELVDS_OBUF oc (.I(clk_px), .O(tmds_clk_p), .OB(tmds_clk_n));
endmodule
