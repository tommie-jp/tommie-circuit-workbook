// オートネゴシエーションの回路 (flp_an) を 2 通りの相手とつないで、終わりまで進むかを見る。
//   MODE = 0: 相手も flp_an (全二重ができる)。5 ms 遅れて動き出す → 両方が done、全二重
//   MODE = 1: 相手は 16-2 の eth_tx (リンクパルスしか出さない)   → 並列検出で done、半二重
// A の TX+ の立ち上がりの時刻 (クロックの番号) を pulses.txt に書き出す。読み下しは 07-flp-autoneg-check.py
`timescale 1ps / 1ps
module tb_an;
    parameter integer MODE = 0;
    localparam integer HALF = 8333;

    reg clk = 1'b0;
    reg rst_a = 1'b1;
    reg rst_b = 1'b1;
    integer n = 0;
    integer fd;

    wire        a_p;
    wire        a_done;
    wire        a_fd;
    wire [15:0] a_partner;
    wire        b_p;
    wire        b_done;
    wire        b_fd;
    wire [15:0] b_partner;
    wire        nlp_p;
    /* verilator lint_off UNUSEDSIGNAL */
    wire        nlp_m;
    wire        nlp_busy;
    wire [10:0] nlp_idx;
    /* verilator lint_on UNUSEDSIGNAL */
    reg         a_p_q = 1'b0;
    reg         a_done_q = 1'b0;
    reg         b_done_q = 1'b0;

    wire to_a = (MODE == 0) ? b_p : nlp_p;

    flp_an #(.BREAK_SYM(22'd20_000)) a (.clk(clk), .rst(rst_a), .rxd(to_a), .tx_p(a_p),
        .done(a_done), .full_duplex(a_fd), .partner(a_partner));
    flp_an #(.BREAK_SYM(22'd20_000)) b (.clk(clk), .rst(rst_b), .rxd(a_p), .tx_p(b_p),
        .done(b_done), .full_duplex(b_fd), .partner(b_partner));
    eth_tx nlp (.clk(clk), .rst(rst_b), .start(1'b0), .len(11'd60), .rd_idx(nlp_idx), .rd_data(8'h00),
        .tx_p(nlp_p), .tx_m(nlp_m), .busy(nlp_busy));

    always #(HALF) clk = ~clk;

    always @(posedge clk) begin
        n <= n + 1;
        a_p_q <= a_p;
        a_done_q <= a_done;
        b_done_q <= b_done;
        if (a_p && !a_p_q) $fwrite(fd, "%0d\n", n);
        if (a_done && !a_done_q)
            $display("A が終わった: %0d クロックめ (%0d ms)、相手の語 %04x、全二重 %0d", n, n / 60000, a_partner, a_fd);
        if (MODE == 0 && b_done && !b_done_q)
            $display("B が終わった: %0d クロックめ (%0d ms)、相手の語 %04x、全二重 %0d", n, n / 60000, b_partner, b_fd);
        if (n == 30_000_000 || (a_done && (MODE != 0 || b_done) && n % 600_000 == 0)) begin
            if (!a_done) $display("A は終わらなかった");
            $fclose(fd);
            $finish;
        end
    end

    initial begin
        fd = $fopen("pulses.txt", "w");
        #100000 rst_a = 1'b0;
        #5000000000 rst_b = 1'b0;     // 5 ms 後
    end
endmodule
