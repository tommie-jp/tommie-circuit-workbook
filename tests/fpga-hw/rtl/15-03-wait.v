// 15-3 のコントローラと試験の回路をそのまま使い、書いてから読むまで待たせて、リフレッシュの効き目を見る。
// PC から 1 字届くと、全 2 097 152 語を書き、待ち、読み戻す。字の中身:
//   [7]   リフレッシュを続けるか (0 なら、初期化のあとの REFRESH を NOP に替える)
//   [6:4] READ を出してから何クロックめの線を読むか (1〜7。本文の RD_LAT)
//   [3:0] 待つ長さ。0 は待たない、n は 2 の (n - 1) 乗 秒
module hw_top (
    input         clk, rxd,
    output        txd,
    output        O_sdram_clk, O_sdram_cke, O_sdram_cs_n, O_sdram_ras_n, O_sdram_cas_n, O_sdram_wen_n,
    output [3:0]  O_sdram_dqm,
    output [10:0] O_sdram_addr,
    output [1:0]  O_sdram_ba,
    inout  [31:0] IO_sdram_dq
);
`ifdef HW_SIM
    localparam integer SECOND = 27_000, N_LOG2 = 8;
    localparam [20:0]  STEP = 21'd8193;
`else
    localparam integer SECOND = 27_000_000, N_LOG2 = 21;
    localparam [20:0]  STEP = 21'd1;
`endif
    reg [3:0] por;
    initial por = 4'd0;
    wire rst = !por[3];
    always @(posedge clk) if (rst) por <= por + 4'd1;

    wire [7:0] order_in;
    wire       order_valid;
    uart_rx #(.CLK_HZ(27_000_000), .BAUD(115_200)) u_rx (
        .clk(clk), .rst(rst), .rxd(rxd), .data(order_in), .valid(order_valid), .frame_err(), .sample());

    reg [7:0]  order;
    reg [5:0]  hold;                          // 0 になるまで試験をリセットする
    reg        is_ordered, swap;              // swap は、前の回の中身で合格しないようにバンクの線を 1 本裏返す (15-03.v と同じ)
    reg [31:0] runs, refreshes;
    wire       dut_rst = rst || !is_ordered || hold != 6'd0;

    wire        req, we, ack, ready, done;
    wire [20:0] addr;
    wire [31:0] wdata, rdata, dq_o;
    wire        dq_oe;
    wire [3:0]  cmd;
    wire [1:0]  ba;
    wire [21:0] errors;

    // 全部書き終えると we が 0 になる。そこから待つ間は、試験の回路に「まだ使えない」と見せて読ませない
    reg [24:0] tick;
    reg [8:0]  seconds;
    wire [8:0] want = (order[3:0] == 4'd0) ? 9'd0 : 9'd1 << (order[3:0] - 4'd1);
    always @(posedge clk)
        if (dut_rst || we) begin tick <= 25'd0; seconds <= 9'd0; end
        else if (seconds != want) begin
            tick <= (tick == SECOND - 1) ? 25'd0 : tick + 25'd1;
            if (tick == SECOND - 1) seconds <= seconds + 9'd1;
        end
    mem_test #(.N_LOG2(N_LOG2), .STEP(STEP)) u_test (
        .clk(clk), .rst(dut_rst), .ready(ready && (we || seconds == want)), .req(req), .we(we), .addr(addr),
        .wdata(wdata), .rdata(rdata), .ack(ack), .done(done), .fail(), .errors(errors));

    // コントローラは RD_LAT = 7 で作り、線の値を 6 クロック前まで控えておいて、頼まれた時刻の物を渡す
    reg [31:0] past [1:6];
    integer k;
    always @(posedge clk) begin
        past[1] <= IO_sdram_dq;
        for (k = 2; k <= 6; k = k + 1) past[k] <= past[k-1];
    end
    wire [2:0] back = 3'd7 - order[6:4];
    sdram_ctrl #(.RD_LAT(7)) u_ctrl (
        .clk(clk), .rst(dut_rst), .req(req), .we(we), .addr(addr), .wdata(wdata), .rdata(rdata), .ack(ack), .ready(ready),
        .cke(O_sdram_cke), .cmd(cmd), .ba(ba), .a(O_sdram_addr), .dqm(O_sdram_dqm),
        .dq_o(dq_o), .dq_oe(dq_oe), .dq_i(back == 3'd0 ? IO_sdram_dq : past[back]));
    wire is_refresh = ready && cmd == 4'b0001;
    wire is_mode    = cmd == 4'b0000;
    assign {O_sdram_cs_n, O_sdram_ras_n, O_sdram_cas_n, O_sdram_wen_n} = (is_refresh && !order[7]) ? 4'b0111 : cmd;
    assign O_sdram_ba  = ba ^ {1'b0, swap & ~is_mode};
    assign IO_sdram_dq = dq_oe ? dq_o : 32'bz;
    assign O_sdram_clk = ~clk;

    reg was_done;
    always @(posedge clk)
        if (rst) begin
            order <= 8'd0; hold <= 6'd0; is_ordered <= 1'b0; swap <= 1'b0; runs <= 32'd0; refreshes <= 32'd0; was_done <= 1'b0;
        end else begin
            was_done <= done && !dut_rst;
            if (done && !dut_rst && !was_done) runs <= runs + 32'd1;
            if (order_valid) begin
                order <= order_in; hold <= 6'd63; is_ordered <= 1'b1; swap <= ~swap; refreshes <= 32'd0;
            end else begin
                if (hold != 6'd0) hold <= hold - 6'd1;
                if (is_refresh && order[7] && !done) refreshes <= refreshes + 32'd1;
            end
        end

    hw_report #(.ID_LEN(9), .ID("15-3-wait"), .N(5), .NAMES({"    refs", "  errors", "   order", "    runs", "   build"})
`ifdef HW_SIM
        , .EVERY(400_000)
`endif
    ) u_rep (.clk(clk), .values({refreshes, {10'd0, errors}, {24'd0, order}, runs, `HW_BUILD}), .txd(txd), .busy());
endmodule
