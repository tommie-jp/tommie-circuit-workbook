// tb_dds.v  27 MHz を 1 クロックずつ回す。
//   最初の 6 000 クロック (約 222 µs) は dac と sync が変わったクロックの番号を出す (図と表のため)
//   続けて 27 000 000 クロック (1 秒) の sync の立ち上がりを数え、dac の 1 段の長さと sync の H・L の長さの最小・最大を出す
module tb_dds;
    reg        clk = 0;
    reg        rst_n = 0;
    wire [7:0] dac;
    wire       sync;
    integer    n = 0;                         // リセットが解けてからのクロックの数
    integer    rises = 0;
    integer    last_dac = 0, last_sync = 0;   // 前に変わったクロックの番号
    integer    smin = 1 << 30, smax = 0, hmin = 1 << 30, hmax = 0;
    integer    w;
    reg [7:0]  pdac;
    reg        psync;

    dds16 u (.clk(clk), .rst_n(rst_n), .dac(dac), .sync(sync));

    always #1 clk = ~clk;

    // n は、リセットが解けてから DUT が数えた立ち上がりの回数
    always @(posedge clk) if (rst_n) n <= n + 1;

    // 立ち下がりで読む (直前の立ち上がりで変わった値を、取り合いなく読める)
    always @(negedge clk) if (n > 0) begin
        if (dac !== pdac) begin
            if (n <= 6000) $display("clk %0d dac %0d", n, dac);
            w = n - last_dac;
            if (n > 1000 && w < smin) smin = w;   // 立ち上がり直後の 1 段 (0 から始まる) は除く
            if (n > 1000 && w > smax) smax = w;
            last_dac = n;
        end
        if (sync !== psync) begin
            if (n <= 6000) $display("clk %0d sync %0d", n, sync);
            w = n - last_sync;
            if (n > 6000 && w < hmin) hmin = w;
            if (n > 6000 && w > hmax) hmax = w;
            if (sync) rises = rises + 1;
            last_sync = n;
        end
        pdac = dac; psync = sync;
        if (n == 27000000 + 1) begin
            $display("1 秒 (27 000 000 クロック) の sync の立ち上がり: %0d 回", rises);
            $display("dac の 1 段: %0d〜%0d クロック、sync の H・L: %0d〜%0d クロック", smin, smax, hmin, hmax);
            $finish;
        end
    end

    initial begin
        pdac = 8'd128; psync = 1'b1;              // リセット中の値 (位相 0 の 128 と sync = 1)
        repeat (2) @(negedge clk);
        rst_n = 1'b1;                             // 立ち下がりで解く (次の立ち上がりから数える)
    end
endmodule
