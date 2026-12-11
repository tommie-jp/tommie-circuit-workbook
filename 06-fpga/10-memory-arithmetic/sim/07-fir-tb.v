// tb_fir.v  インパルス・ステップ・いちばん速い振動 (255 と 0 の交互) を入れて波形に残し、
//           乱数 10 000 標本で、テストベンチの中の計算 (参照のモデル) と突き合わせる
module tb_fir;
    reg        clk = 0;
    reg        rst = 1;
    reg  [7:0] x = 0;
    wire [7:0] y;
    integer    k, ng = 0;
    integer    h [0:4];          // 参照のモデルの遅延の列
    integer    want;
    reg [31:0] r32;

    fir5 u (.clk(clk), .rst(rst), .ce(1'b1), .x(x), .y(y));

    always #5 clk = ~clk;        // 立ち上がりは 5, 15, 25, ... us

    // 標本を 1 つ置いて、立ち上がりを 1 回待つ。この立ち上がりで x を取り込み、y には 1 つ前までの和が出る
    task put(input [7:0] v);
        begin
            x = v;
            @(posedge clk); #1;
            $display("%4d us の立ち上がりの後  x=%3d  y=%3d", $time - 1, x, y);
        end
    endtask

    initial begin
        $dumpfile("fir.vcd");
        $dumpvars(0, tb_fir);
        @(posedge clk); #1;
        rst = 0;
        put(8'd160);                                  // インパルス (1 標本だけ 160)
        for (k = 0; k < 5; k = k + 1) put(8'd0);
        for (k = 0; k < 6; k = k + 1) put(8'd160);    // ステップ (0 から 160 へ)
        for (k = 0; k < 8; k = k + 1) put(k[0] ? 8'd0 : 8'd255);   // 255 と 0 の交互
        $dumpoff;

        // 乱数で参照のモデルと突き合わせる。参照は (x0 + 4x1 + 6x2 + 4x3 + x4 + 8) / 16 を整数で
        for (k = 0; k < 5; k = k + 1) h[k] = 0;
        rst = 1; @(posedge clk); #1; rst = 0;
        for (k = 0; k < 10000; k = k + 1) begin
            r32 = $random;
            x = r32[7:0];
            h[4] = h[3]; h[3] = h[2]; h[2] = h[1]; h[1] = h[0]; h[0] = {24'd0, x};
            @(posedge clk); #1;
            if (k > 0 && y !== want[7:0]) ng = ng + 1;      // y は 1 つ前の標本までの和 (1 クロック遅れる)
            want = (h[0] + 4 * h[1] + 6 * h[2] + 4 * h[3] + h[4] + 8) / 16;
        end
        if (ng == 0) $display("PASS: 乱数 10000 標本とも参照のモデルと同じ");
        else         $display("FAIL: %0d 件", ng);
        $finish;
    end
endmodule
