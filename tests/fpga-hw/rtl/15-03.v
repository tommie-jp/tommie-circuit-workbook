// 15-3 の最上位 (top) をそのまま使い、全 2 097 152 語の試験を繰り返させて、結果と時間を数えて送る。
// SDRAM の中身は FPGA を書き換えても残ることがあり、書く値は番地だけで決まる。書けていなくても、前の回の物を読んで
// 合格しかねない。そこで 1 回ごとにバンクの下の 1 本を裏返す。前の回の値は、どの番地でも期待と違う物になる
module sdram_watch (
    input             clk,
    input      [2:0]  led_n,                  // top の LED。{試験中, 不合格, 合格} (0 で点く)
    input             txd,                    // top の UART
    output reg        restart,                // top の btn へ。1 の間、試験は初めに戻る
    output reg        swap,                   // バンクの下の 1 本を裏返す
    output reg [31:0] passes, fails, clocks,  // 合格・不合格した回数、最後の回の時間 (ボタンを離してから終わるまで)
    output reg [31:0] text                    // 最後に終わった回で、top が UART に出した初めの 4 字
);
    reg [3:0] por;
    initial por = 4'd0;
    wire rst = !por[3];
    always @(posedge clk) if (rst) por <= por + 4'd1;

    wire [7:0] rx;
    wire       rx_valid;
    uart_rx #(.CLK_HZ(27_000_000), .BAUD(115_200)) u_rx (
        .clk(clk), .rst(rst), .rxd(txd), .data(rx), .valid(rx_valid), .frame_err(), .sample());

    localparam [1:0] S_PRESS = 2'd0, S_RUN = 2'd1, S_TEXT = 2'd2;
    reg [1:0]  state;
    reg [4:0]  hold;                          // ボタンを押している長さ
    reg [31:0] cnt;
    reg [2:0]  nch;
    reg [31:0] line;
    always @(posedge clk)
        if (rst) begin
            state <= S_PRESS; hold <= 5'd0; restart <= 1'b1; swap <= 1'b1; cnt <= 32'd0; nch <= 3'd0; line <= 32'd0;
            passes <= 32'd0; fails <= 32'd0; clocks <= 32'd0; text <= 32'd0;
        end else
            case (state)
                S_PRESS: begin
                    hold <= hold + 5'd1; cnt <= 32'd0; nch <= 3'd0;
                    if (hold == 5'd31) begin restart <= 1'b0; state <= S_RUN; end
                end
                S_RUN: begin                  // 離した直後の数クロックは、前の回の「終わった」が消えるまで見ない
                    cnt <= cnt + 32'd1;
                    if (led_n[2] && cnt > 32'd64) begin
                        clocks <= cnt;
                        if (led_n[1:0] == 2'b10) passes <= passes + 32'd1;
                        else                     fails  <= fails + 32'd1;
                        state <= S_TEXT;
                    end
                end
                default: if (rx_valid) begin  // "PASS\r\n" か "FAIL\r\n" を読み終えたら次の回
                    if (nch < 3'd4) line <= {line[23:0], rx};
                    nch <= nch + 3'd1;
                    if (nch == 3'd5) begin
                        text <= line; swap <= ~swap; restart <= 1'b1; hold <= 5'd0; state <= S_PRESS;
                    end
                end
            endcase
endmodule

module hw_top (
    input         clk, btn,
    output        txd,
    output [2:0]  led_n,
    output        O_sdram_clk, O_sdram_cke, O_sdram_cs_n, O_sdram_ras_n, O_sdram_cas_n, O_sdram_wen_n,
    output [3:0]  O_sdram_dqm,
    output [10:0] O_sdram_addr,
    output [1:0]  O_sdram_ba,
    inout  [31:0] IO_sdram_dq
);
    wire        dut_txd, restart, swap;
    wire [1:0]  ba;
    wire [31:0] passes, fails, clocks, text;
    top u_dut (
        .clk(clk), .btn(btn | restart), .txd(dut_txd), .led_n(led_n),
        .O_sdram_clk(O_sdram_clk), .O_sdram_cke(O_sdram_cke), .O_sdram_cs_n(O_sdram_cs_n), .O_sdram_ras_n(O_sdram_ras_n),
        .O_sdram_cas_n(O_sdram_cas_n), .O_sdram_wen_n(O_sdram_wen_n), .O_sdram_dqm(O_sdram_dqm),
        .O_sdram_addr(O_sdram_addr), .O_sdram_ba(ba), .IO_sdram_dq(IO_sdram_dq));
    // モードレジスタを書く命令 (4 本とも 0) のときは、バンクの線は番地ではないので裏返さない
    wire is_mode = {O_sdram_cs_n, O_sdram_ras_n, O_sdram_cas_n, O_sdram_wen_n} == 4'b0000;
    assign O_sdram_ba = ba ^ {1'b0, swap & ~is_mode};

    sdram_watch u_watch (.clk(clk), .led_n(led_n), .txd(dut_txd), .restart(restart), .swap(swap),
                         .passes(passes), .fails(fails), .clocks(clocks), .text(text));
    hw_report #(.ID_LEN(4), .ID("15-3"), .N(5), .NAMES({"    text", "  clocks", "   fails", "  passes", "   build"})) u_rep (
        .clk(clk), .values({text, clocks, fails, passes, `HW_BUILD}), .txd(txd), .busy());
endmodule
