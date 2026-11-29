// tb_ds.v  27 MHz で 5 400 000 クロック (0.2 秒、ΔΣ の 600 000 ビット) を回し、
//          3 MHz の刻みごとの out_rc を ds_bits.txt に 1 行 1 ビットで書く (Python で RC と FFT にかける)。
//          最初の 600 µs ぶんは out_la と sync が変わった時刻 (クロックの番号) も出す
module tb_ds;
    reg  clk = 0;
    reg  rst_n = 0;
    wire out_rc, out_la, sync;
    integer n = 0, fd, ones = 0, nbits = 0;
    reg  pla = 0, psy = 1;

    dsdac u (.clk(clk), .rst_n(rst_n), .out_rc(out_rc), .out_la(out_la), .sync(sync));

    always #1 clk = ~clk;
    always @(posedge clk) if (rst_n) n <= n + 1;

    always @(negedge clk) if (n > 0) begin
        if (u.div == 4'd1) begin                  // 刻みの直後 (out が変わった後)
            $fwrite(fd, "%0d\n", out_rc);
            nbits = nbits + 1;
            if (out_rc) ones = ones + 1;
        end
        if (n <= 16200 && out_la !== pla) $display("clk %0d la %0d", n, out_la);
        if (n <= 16200 && sync !== psy)   $display("clk %0d sync %0d", n, sync);
        pla = out_la; psy = sync;
        if (n == 5400000) begin
            $display("%0d ビットのうち 1 は %0d (平均 %0.4f、3.3 V なら %0.4f V)",
                     nbits, ones, $itor(ones) / nbits, 3.3 * ones / nbits);
            $fclose(fd);
            $finish;
        end
    end

    initial begin
        fd = $fopen("ds_bits.txt", "w");
        repeat (2) @(negedge clk);
        rst_n = 1'b1;
    end
endmodule
