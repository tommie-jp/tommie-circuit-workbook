// tb_pwm.v  10-9 の tb_ds と同じ形。27 MHz で 5 400 000 クロック (0.2 秒) を回し、3 MHz の刻みごとの out_rc を
//           pwm_bits.txt に書く。最初の 600 µs は out_la の変わり目のクロックの番号も出す。BITS は -GBITS=6 などで替える
module tb_pwm #(parameter BITS = 8);
    reg  clk = 0;
    reg  rst_n = 0;
    wire out_rc, out_la, sync;
    integer n = 0, fd, ones = 0, nbits = 0;
    reg  pla = 0;

    pwmdac #(.BITS(BITS)) u (.clk(clk), .rst_n(rst_n), .out_rc(out_rc), .out_la(out_la), .sync(sync));

    always #1 clk = ~clk;
    always @(posedge clk) if (rst_n) n <= n + 1;

    always @(negedge clk) if (n > 0) begin
        if (u.div == 4'd1) begin
            $fwrite(fd, "%0d\n", out_rc);
            nbits = nbits + 1;
            if (out_rc) ones = ones + 1;
        end
        if (n <= 16200 && out_la !== pla) $display("clk %0d la %0d", n, out_la);
        pla = out_la;
        if (n == 5400000) begin
            $display("%0d ビットのうち 1 は %0d (平均 %0.4f)", nbits, ones, $itor(ones) / nbits);
            $fclose(fd);
            $finish;
        end
    end

    initial begin
        fd = $fopen("pwm_bits.txt", "w");
        repeat (2) @(negedge clk);
        rst_n = 1'b1;
    end
endmodule
