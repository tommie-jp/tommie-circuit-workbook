// Tang Nano 20K に載せる最上位。パッケージの中の SDRAM を全部書いて読み戻し、LED と UART で合否を出す。
// O_sdram_… と IO_sdram_dq は決まった名前で、制約ファイルにピンの番号を書かない (道具が名前で中の配線につなぐ)
module top #(
    parameter integer CLK_HZ = 27_000_000,
    parameter integer N_LOG2 = 21,
    parameter [20:0]  STEP   = 21'd1,
    parameter integer T_INIT = 8192,
    parameter integer REF_CLKS = 400,
    parameter integer RD_LAT = 2
) (
    input         clk,           // 4 番ピン。ボードの 27 MHz
    input         btn,           // 88 番ピン。ボードの押しボタン S1 (押すと 1)。押すと試験をやり直す
    output        txd,           // 69 番ピン。FPGA → PC (ボードの USB シリアル)
    output [2:0]  led_n,         // 15・16・17 番ピン。ボードの LED (0 で点く)。合格・不合格・試験中
    output        O_sdram_clk,
    output        O_sdram_cke,
    output        O_sdram_cs_n,
    output        O_sdram_ras_n,
    output        O_sdram_cas_n,
    output        O_sdram_wen_n,
    output [3:0]  O_sdram_dqm,
    output [10:0] O_sdram_addr,
    output [1:0]  O_sdram_ba,
    inout  [31:0] IO_sdram_dq
);
    // 電源を入れた直後の 15 クロックと、ボタンを押している間をリセットにする (初期値から始まる。2-18)
    reg [3:0] por;
    reg [1:0] btn_s;
    initial begin
        por   = 4'd0;
        btn_s = 2'b00;
    end
    always @(posedge clk) begin
        btn_s <= {btn_s[0], btn};                  // ボタンは 2 段で受ける (9-2)
        if (btn_s[1])        por <= 4'd0;
        else if (por != 4'hf) por <= por + 4'd1;
    end
    wire rst = (por != 4'hf);

    wire        req, we, ack, ready, done, fail;
    wire [20:0] addr;
    wire [31:0] wdata, rdata, dq_o;
    wire        dq_oe;
    wire [3:0]  cmd;
    wire [21:0] errors;

    mem_test #(.N_LOG2(N_LOG2), .STEP(STEP)) u_test (
        .clk(clk), .rst(rst), .ready(ready), .req(req), .we(we), .addr(addr),
        .wdata(wdata), .rdata(rdata), .ack(ack), .done(done), .fail(fail), .errors(errors));

    sdram_ctrl #(.T_INIT(T_INIT), .REF_CLKS(REF_CLKS), .RD_LAT(RD_LAT)) u_ctrl (
        .clk(clk), .rst(rst), .req(req), .we(we), .addr(addr), .wdata(wdata), .rdata(rdata),
        .ack(ack), .ready(ready),
        .cke(O_sdram_cke), .cmd(cmd), .ba(O_sdram_ba), .a(O_sdram_addr), .dqm(O_sdram_dqm),
        .dq_o(dq_o), .dq_oe(dq_oe), .dq_i(IO_sdram_dq));

    assign {O_sdram_cs_n, O_sdram_ras_n, O_sdram_cas_n, O_sdram_wen_n} = cmd;
    assign IO_sdram_dq = dq_oe ? dq_o : 32'bz;
    assign O_sdram_clk = ~clk;      // 半クロックずらす。SDRAM は命令とデータの真ん中で読む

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

    wire unused = &{1'b0, errors};
endmodule
