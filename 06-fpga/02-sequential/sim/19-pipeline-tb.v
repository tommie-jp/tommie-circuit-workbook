// tb_pipeline.v — 2-19
module tb_pipeline;
    reg        clk;
    reg        in_valid;
    reg  [7:0] a, b, c, d;
    wire       vc, vp;
    wire [9:0] yc, yp;
    reg  [9:0] expect_y [0:1023];
    integer    n_in, n_c, n_p, bad_c, bad_p, i;
    time       t_in0, t_c0, t_p0;

    sum4_comb u_c (.clk(clk), .in_valid(in_valid), .a(a), .b(b), .c(c), .d(d), .out_valid(vc), .y(yc));
    sum4_pipe u_p (.clk(clk), .in_valid(in_valid), .a(a), .b(b), .c(c), .d(d), .out_valid(vp), .y(yp));

    initial clk = 0;
    always #5 clk = ~clk;    // 立ち上がりは 5, 15, 25, ... us

    // 入力を 1 組与える (立ち上がりの 1 us 後に変え、次の立ち上がりで取られる)
    task put(input [7:0] va, input [7:0] vb, input [7:0] vcc, input [7:0] vd);
        begin
            a = va; b = vb; c = vcc; d = vd; in_valid = 1;
            expect_y[n_in] = {2'b00, va} + {2'b00, vb} + {2'b00, vcc} + {2'b00, vd};
            n_in = n_in + 1;
            @(posedge clk); #1;
        end
    endtask

    always @(posedge clk)
        if (in_valid && t_in0 == 0) t_in0 = $time;    // 最初の入力が取られた立ち上がり

    // 出てきた順に期待値と比べる。出力が落ち着いた立ち下がりで読む
    always @(negedge clk) begin
        if (vc) begin
            if (n_c == 0) t_c0 = $time;
            if (yc !== expect_y[n_c]) bad_c = bad_c + 1;
            if (n_c < 3) $display("t=%0d us comb  y=%0d", $time, yc);
            n_c = n_c + 1;
        end
        if (vp) begin
            if (n_p == 0) t_p0 = $time;
            if (yp !== expect_y[n_p]) bad_p = bad_p + 1;
            if (n_p < 3) $display("t=%0d us pipe  y=%0d", $time, yp);
            n_p = n_p + 1;
        end
    end

    initial begin
        $dumpfile("pipeline.vcd");
        $dumpvars(0, tb_pipeline);
        t_in0 = 0; n_in = 0; n_c = 0; n_p = 0; bad_c = 0; bad_p = 0;
        in_valid = 0; a = 0; b = 0; c = 0; d = 0;
        #11;                                   // 11 us: 立ち上がり (15) の 4 us 前
        put(8'd1,   8'd2,   8'd3,   8'd4);     // 15 us で取られる
        put(8'd10,  8'd20,  8'd30,  8'd40);
        put(8'd255, 8'd255, 8'd255, 8'd255);
        in_valid = 0;
        repeat (4) @(posedge clk);
        #1;
        for (i = 0; i < 1000; i = i + 1)        // 毎クロック 1 組、1000 組
            put(i[7:0] * 8'd37, i[7:0] * 8'd91 + 8'd5, 8'd255 - i[7:0], i[7:0] * i[7:0]);
        in_valid = 0;
        repeat (5) @(posedge clk);
        $display("first input taken at %0d us, first comb y at %0d us, first pipe y at %0d us", t_in0, t_c0, t_p0);
        $display("vectors in=%0d comb out=%0d mismatches=%0d, pipe out=%0d mismatches=%0d",
                 n_in, n_c, bad_c, n_p, bad_p);
        $finish;
    end
endmodule
