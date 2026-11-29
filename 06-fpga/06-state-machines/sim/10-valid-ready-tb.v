// 3 つの段を、同じ送り手・受け手の止まり方で回す。
// 決まり (valid を出したら受け渡すまで valid とデータを変えない) の破れ・抜け・重なりを数え、1 クロックあたりの語数を出す
module chain #(parameter MODE = 0) (
    input             clk, rst,
    input             go,            // 送り手: 次の語を出すか
    input             rdy,           // 受け手: 受けるか
    output reg [31:0] n_recv,        // 受けた語の数
    output reg [31:0] n_err          // 決まりの破れと、順番の違い
);
    reg        src_v;
    reg  [7:0] src_d;
    wire       in_ready, out_valid;
    wire [7:0] out_data;
    reg  [7:0] expect_d;
    reg        prev_stall;           // 前のクロックで out_valid && !out_ready だった
    reg  [7:0] prev_d;

    generate
        if (MODE == 0) pipe_half u (.clk(clk), .rst(rst), .in_valid(src_v), .in_ready(in_ready), .in_data(src_d),
                                    .out_valid(out_valid), .out_ready(rdy), .out_data(out_data));
        else if (MODE == 1) pipe_full u (.clk(clk), .rst(rst), .in_valid(src_v), .in_ready(in_ready), .in_data(src_d),
                                    .out_valid(out_valid), .out_ready(rdy), .out_data(out_data));
        else if (MODE == 2) pipe_skid u (.clk(clk), .rst(rst), .in_valid(src_v), .in_ready(in_ready), .in_data(src_d),
                                    .out_valid(out_valid), .out_ready(rdy), .out_data(out_data));
        else pipe_bad u (.clk(clk), .rst(rst), .in_valid(src_v), .in_ready(in_ready), .in_data(src_d),
                                    .out_valid(out_valid), .out_ready(rdy), .out_data(out_data));
    endgenerate

    // 送り手: valid を出したら受け取られるまで下げない。データは 0, 1, 2, … の順
    always @(posedge clk)
        if (rst) begin
            src_v <= 1'b0;
            src_d <= 8'd0;
        end else if (!src_v || in_ready) begin
            if (src_v) src_d <= src_d + 8'd1;        // 受け取られた
            src_v <= go;
        end

    // 受け手と見張り
    always @(posedge clk)
        if (rst) begin
            n_recv <= 0; n_err <= 0; expect_d <= 8'd0; prev_stall <= 1'b0; prev_d <= 8'd0;
        end else begin
            if (prev_stall && (!out_valid || out_data != prev_d)) n_err <= n_err + 1;   // 待たせたのに変えた
            if (out_valid && rdy) begin
                if (out_data != expect_d) n_err <= n_err + 1;                          // 抜けか重なり
                expect_d <= expect_d + 8'd1;
                n_recv   <= n_recv + 1;
            end
            prev_stall <= out_valid && !rdy;
            prev_d     <= out_data;
        end
endmodule

// 見張りが働くかを見るための、わざと壊した段: ready をいつも 1 にし、満杯でも上書きする
module pipe_bad #(parameter W = 8) (
    input              clk, rst,
    input              in_valid,
    output             in_ready,
    input      [W-1:0] in_data,
    output             out_valid,
    input              out_ready,
    output     [W-1:0] out_data
);
    reg         full;
    reg [W-1:0] q;
    assign in_ready  = 1'b1;
    assign out_valid = full;
    assign out_data  = q;
    always @(posedge clk)
        if (rst) full <= 1'b0;
        else if (in_valid) begin full <= 1'b1; q <= in_data; end
        else if (out_ready) full <= 1'b0;
endmodule

module tb_valid_ready;
    reg clk = 1'b0, rst = 1'b1;
    reg go, rdy;
    wire [31:0] r0, r1, r2, r3, e0, e1, e2, e3;
    chain #(0) c0 (.clk(clk), .rst(rst), .go(go), .rdy(rdy), .n_recv(r0), .n_err(e0));
    chain #(1) c1 (.clk(clk), .rst(rst), .go(go), .rdy(rdy), .n_recv(r1), .n_err(e1));
    chain #(2) c2 (.clk(clk), .rst(rst), .go(go), .rdy(rdy), .n_recv(r2), .n_err(e2));
    chain #(3) c3 (.clk(clk), .rst(rst), .go(go), .rdy(rdy), .n_recv(r3), .n_err(e3));
    always #5 clk = ~clk;

    integer k, n;
    task run(input integer pv, input integer pr, input integer clocks);   // pv, pr: 1 を出す割合 (%)
        begin
            rst = 1'b1; go = 1'b0; rdy = 1'b0;
            repeat (2) @(posedge clk);
            #1 rst = 1'b0;
            for (k = 0; k < clocks; k = k + 1) begin
                go  = (($random & 32'h7fffffff) % 100) < pv;
                rdy = (($random & 32'h7fffffff) % 100) < pr;
                @(posedge clk); #1;
            end
            $display("valid %0d%% ready %0d%%: words/clock half %0d.%03d full %0d.%03d skid %0d.%03d, errors %0d %0d %0d",
                     pv, pr, r0 / clocks, (r0 % clocks) * 1000 / clocks, r1 / clocks, (r1 % clocks) * 1000 / clocks,
                     r2 / clocks, (r2 % clocks) * 1000 / clocks, e0, e1, e2);
            n = n + e0 + e1 + e2;
        end
    endtask

    initial begin
        n = 0;
        run(100, 100, 100000);
        run(100,  50, 100000);
        run( 50, 100, 100000);
        run( 70,  70, 100000);
        $display("broken stage (valid 70%% ready 70%%): errors %0d", e3);
        if (n == 0 && e3 != 0) $display("PASS"); else $display("FAIL");
        $finish;
    end
endmodule
