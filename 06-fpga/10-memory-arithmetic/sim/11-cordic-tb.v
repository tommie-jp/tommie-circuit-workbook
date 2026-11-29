// tb_cordic.v  30° を 1 回、段ごとの x・y・z を出して波形に残す。続けて −90°〜+90° を 0.5° 刻みで $cos・$sin と比べる
module tb_cordic;
    reg               clk = 0, rst = 1, start = 0;
    reg  signed [15:0] angle = 0;
    wire signed [15:0] c, s;
    wire               busy, done, dir;
    wire        [3:0]  i;
    integer            k, clocks, emax, e, worst, ia, ci, si;
    real               a;

    cordic u (.clk(clk), .rst(rst), .start(start), .angle(angle), .cos_o(c), .sin_o(s),
              .busy(busy), .done(done), .dir(dir), .i(i));

    always #5 clk = ~clk;        // 立ち上がりは 5, 15, 25, ... us

    task run(input signed [15:0] ta);
        begin
            angle = ta; start = 1;
            @(posedge clk); #1;
            start = 0; clocks = 0;
            while (!done) begin
                if ($test$plusargs("trace") || ta == 16'sd8579)
                    if (k < 0) $display("段 %2d  向き %s  x=%6d y=%6d z=%6d", i, dir ? "-" : "+", u.x, u.y, u.z);
                @(posedge clk); #1;
                clocks = clocks + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("cordic.vcd");
        $dumpvars(0, tb_cordic);
        @(posedge clk); #1; @(posedge clk); #1;
        rst = 0;
        k = -1;
        run(16'sd8579);          // 30° = π/6 = 0.5236 rad → 8579
        $display("30 度: cos=%0d (%0.5f) sin=%0d (%0.5f)、start の次の立ち上がりから done まで %0d クロック",
                 c, $itor(c) / 16384.0, s, $itor(s) / 16384.0, clocks);
        $dumpoff;
        emax = 0; worst = 0;
        for (k = -180; k <= 180; k = k + 1) begin
            a = $itor(k) * 0.5 * 3.14159265358979 / 180.0;      // 0.5° 刻み
            ia = $rtoi(a * 16384.0 + (a >= 0 ? 0.5 : -0.5));
            run(ia[15:0]);
            a = $itor(angle) / 16384.0;                          // 丸めた角度で比べる
            ci = {{16{c[15]}}, c}; si = {{16{s[15]}}, s};   // 符号を伸ばして 32 ビットに
            e = ci - $rtoi($cos(a) * 16384.0 + 0.5); if (e < 0) e = -e; if (e > emax) begin emax = e; worst = k; end
            e = si - $rtoi($sin(a) * 16384.0 + ($sin(a) >= 0 ? 0.5 : -0.5)); if (e < 0) e = -e; if (e > emax) begin emax = e; worst = k; end
        end
        $display("-90〜+90 度を 0.5 度刻みで 361 通り: 誤差の最大 %0d LSB (%0.1f 度のとき)", emax, worst * 0.5);
        $finish;
    end
endmodule
