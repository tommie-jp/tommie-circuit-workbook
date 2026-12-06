// Tang Nano 9K に載せる最上位。パッケージの中の PSRAM (2 個のうち 0 番) を全部書いて読み戻し、LED と UART で合否を出す。
// O_psram_… と IO_psram_… は決まった名前で、制約ファイルにピンの番号を書かない (道具が名前で中の配線につなぐ)
module top #(
    parameter integer CLK_HZ = 27_000_000,
    parameter integer N_LOG2 = 21,
    parameter [20:0]  STEP   = 21'd1,
    parameter integer T_INIT = 8192,
    parameter [15:0]  CR0    = 16'h8FEF,
    parameter integer LAT    = 6
) (
    input         clk,           // 52 番ピン。ボードの 27 MHz
    input         btn_n,         // 4 番ピン。ボードの押しボタン (押すと 0)。押すと試験をやり直す
    output        txd,           // 17 番ピン。FPGA → PC (ボードの USB シリアル)
    output [2:0]  led_n,         // 10・11・13 番ピン。ボードの LED (0 で点く)。合格・不合格・試験中
    output [1:0]  O_psram_ck,
    output [1:0]  O_psram_ck_n,
    output [1:0]  O_psram_cs_n,
    output [1:0]  O_psram_reset_n,
    inout  [15:0] IO_psram_dq,
    inout  [1:0]  IO_psram_rwds
);
    // 電源を入れた直後の 15 クロックと、ボタンを押している間をリセットにする (初期値から始まる。2-18)
    reg [3:0] por;
    reg [1:0] btn_s;
    initial begin
        por   = 4'd0;
        btn_s = 2'b11;
    end
    always @(posedge clk) begin
        btn_s <= {btn_s[0], btn_n};                // ボタンは 2 段で受ける (9-2)
        if (!btn_s[1])        por <= 4'd0;
        else if (por != 4'hf) por <= por + 4'd1;
    end
    wire rst = (por != 4'hf);

    wire        req, we, ack, ready, done, fail, rwds_ok;
    wire [20:0] addr;
    wire [15:0] wdata, rdata;
    wire [21:0] errors;
    wire        ck, ck_n, cs_n, reset_n, dq_oe, rwds_o, rwds_oe;
    wire [7:0]  dq_o;

    mem_test16 #(.N_LOG2(N_LOG2), .STEP(STEP)) u_test (
        .clk(clk), .rst(rst), .ready(ready), .req(req), .we(we), .addr(addr),
        .wdata(wdata), .rdata(rdata), .rd_ok(rwds_ok), .ack(ack),
        .done(done), .fail(fail), .errors(errors));

    psram_ctrl #(.T_INIT(T_INIT), .CR0(CR0), .LAT(LAT)) u_ctrl (
        .clk(clk), .rst(rst), .req(req), .we(we), .addr(addr), .wdata(wdata), .rdata(rdata),
        .ack(ack), .ready(ready), .rwds_ok(rwds_ok),
        .ck(ck), .ck_n(ck_n), .cs_n(cs_n), .reset_n(reset_n),
        .dq_o(dq_o), .dq_oe(dq_oe), .dq_i(IO_psram_dq[7:0]),
        .rwds_o(rwds_o), .rwds_oe(rwds_oe), .rwds_i(IO_psram_rwds[0]));

    // 0 番の石につなぐ。1 番の石は選ばず (CS# = 1)、クロックも止めておく
    assign O_psram_ck      = {1'b0, ck};
    assign O_psram_ck_n    = {1'b1, ck_n};
    assign O_psram_cs_n    = {1'b1, cs_n};
    assign O_psram_reset_n = {reset_n, reset_n};
    assign IO_psram_dq[7:0]  = dq_oe ? dq_o : 8'bz;
    assign IO_psram_dq[15:8] = 8'bz;
    assign IO_psram_rwds[0]  = rwds_oe ? rwds_o : 1'bz;
    assign IO_psram_rwds[1]  = 1'bz;

    assign led_n = ~{!done, done && fail, done && !fail};

    // 終わったら 1 秒ごとに "PASS" か "FAIL" を送る
    localparam integer SW = $clog2(CLK_HZ);
    reg [SW-1:0] sec;
    reg [2:0]    nch;            // 次に送る字の番号 (0〜5)。6 で休み
    reg [7:0]    ch;
    reg          start;
    wire         busy;

    always @(*)
        case (nch)
            3'd0:    ch = fail ? "F" : "P";
            3'd1:    ch = "A";
            3'd2:    ch = fail ? "I" : "S";
            3'd3:    ch = fail ? "L" : "S";
            3'd4:    ch = 8'h0D;
            default: ch = 8'h0A;
        endcase

    always @(posedge clk)
        if (rst || !done) begin
            sec <= {SW{1'b0}}; nch <= 3'd0; start <= 1'b0;
        end else begin
            start <= 1'b0;
            sec   <= (sec == CLK_HZ[SW-1:0] - 1'b1) ? {SW{1'b0}} : sec + 1'b1;
            if (sec == CLK_HZ[SW-1:0] - 1'b1) nch <= 3'd0;
            else if (nch != 3'd6 && !busy && !start) begin
                start <= 1'b1;
            end
            if (start) nch <= nch + 3'd1;
        end

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(115_200)) u_tx (
        .clk(clk), .rst(rst), .data(ch), .start(start), .txd(txd), .busy(busy));

    wire unused = &{1'b0, errors, IO_psram_dq[15:8], IO_psram_rwds[1]};
endmodule
