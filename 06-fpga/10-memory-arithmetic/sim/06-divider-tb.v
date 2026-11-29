// tb_div.v  200 ÷ 7 の波形を取る。+full を付けると 0〜255 ÷ 1〜255 の全部を / % と突き合わせる
module tb_div;
    reg        clk = 0;
    reg        rst = 1;
    reg        start = 0;
    reg  [7:0] a = 0, b = 0;
    wire [7:0] q, r, q_op, r_op;
    wire       busy, done, dz;
    integer    i, j, clocks;
    integer    ng = 0;

    div8_seq us (.clk(clk), .rst(rst), .start(start), .a(a), .b(b),
                 .q(q), .r(r), .busy(busy), .done(done), .dz(dz));
    div8_op  uo (.a(a), .b(b), .q(q_op), .r(r_op));

    always #5 clk = ~clk;        // 立ち上がりは 5, 15, 25, ... us

    task run(input [7:0] ta, input [7:0] tb);
        begin
            a = ta; b = tb; start = 1;
            @(posedge clk); #1;
            start = 0;
            clocks = 0;
            while (!done) begin
                @(posedge clk); #1;
                clocks = clocks + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("div.vcd");
        $dumpvars(0, tb_div);
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        run(8'd200, 8'd7);       // 波形に残す 1 回
        $display("200 / 7: seq q=%0d r=%0d  op q=%0d r=%0d (start の次の立ち上がりから done まで %0d クロック)",
                 q, r, q_op, r_op, clocks);
        if (q !== 8'd28 || r !== 8'd4 || dz) ng = ng + 1;
        #20;
        run(8'd200, 8'd0);       // 0 で割る
        $display("200 / 0: q=%h r=%0d dz=%0d (%0d クロック)", q, r, dz, clocks);
        if (q !== 8'hFF || r !== 8'd200 || !dz) ng = ng + 1;
        if ($test$plusargs("full")) begin
            $dumpoff;
            for (i = 0; i < 256; i = i + 1)
                for (j = 1; j < 256; j = j + 1) begin
                    run(i[7:0], j[7:0]);
                    if (q !== q_op || r !== r_op || dz || clocks != 8) ng = ng + 1;
                end
            if (ng == 0) $display("PASS: 65280 通りとも / %% と同じ、どれも 8 クロック");
            else         $display("FAIL: %0d 件", ng);
        end else begin
            if (ng == 0) $display("PASS: 200 / 7 と 200 / 0");
            else         $display("FAIL");
        end
        $finish;
    end
endmodule
