// tb_qmul.v  Q4.4 (8 ビット、小数 4 ビット) の掛け算を 5 通り波形に残し、
//            65 536 通りの全部で誤差を数える。Q8.8 (16 ビット) は乱数で 100 万通り
module tb_qmul;
    reg  signed [7:0]  a = 0, b = 0;
    wire signed [7:0]  p, pt;
    wire               sat, satt;
    reg  signed [15:0] a16 = 0, b16 = 0;
    wire signed [15:0] p16;
    wire               sat16;

    qmul #(.W(8),  .F(4), .ROUND(1)) ur  (.a(a),   .b(b),   .p(p),   .sat(sat));
    qmul #(.W(8),  .F(4), .ROUND(0)) ut  (.a(a),   .b(b),   .p(pt),  .sat(satt));
    qmul #(.W(16), .F(8), .ROUND(1)) u16 (.a(a16), .b(b16), .p(p16), .sat(sat16));

    integer i, j, k, ng, nsat;
    reg [31:0] r32;
    real    exact, er, et, er_max, er_min, et_max, et_min;

    // 1 通りを置いて、値を 10 進で出す (Q4.4 は 16 で割ると値になる)
    task show(input signed [7:0] ta, input signed [7:0] tb);
        begin
            a = ta; b = tb; #10;
            $display("%8.4f x %8.4f = %8.4f (切り捨て %8.4f) p=%h sat=%0d  正しい積 %8.4f",
                     $itor(a) / 16.0, $itor(b) / 16.0, $itor(p) / 16.0, $itor(pt) / 16.0,
                     p, sat, $itor(a) * $itor(b) / 256.0);
        end
    endtask

    initial begin
        $dumpfile("qmul.vcd");
        $dumpvars(0, tb_qmul);
        show(8'sh18, 8'shDC);   //  1.5    × −2.25
        show(8'sh02, 8'sh50);   //  0.125  ×  5.0  (0.1 は 0.125 になる)
        show(8'sh32, 8'sh20);   //  3.125  ×  2.0  (π は 3.125 になる)
        show(8'sh13, 8'sh13);   //  1.1875 × 1.1875 (四捨五入と切り捨てで違う)
        show(8'sh40, 8'sh28);   //  4.0    ×  2.5  (10 は表せない)
        $dumpoff;

        // Q4.4 の全部。誤差は「結果 − 正しい積」を LSB (1/16) で測る
        ng = 0; nsat = 0;
        er_max = -9.0; er_min = 9.0; et_max = -9.0; et_min = 9.0;
        for (i = -128; i < 128; i = i + 1)
            for (j = -128; j < 128; j = j + 1) begin
                a = i[7:0]; b = j[7:0]; #1;
                exact = $itor(i) * $itor(j) / 16.0;           // 正しい積 (LSB の数)
                if (exact >= 127.5 || exact < -128.5) begin   // 四捨五入しても収まらない
                    nsat = nsat + 1;
                    if (!sat || p !== (exact > 0.0 ? 8'sd127 : -8'sd128)) ng = ng + 1;
                end else begin
                    er = $itor(p) - exact;
                    if (sat) ng = ng + 1;
                    if (er > er_max) er_max = er;
                    if (er < er_min) er_min = er;
                end
                if (exact < 128.0 && exact >= -128.0) begin   // 切り捨てで収まる
                    et = $itor(pt) - exact;
                    if (et > et_max) et_max = et;
                    if (et < et_min) et_min = et;
                end
            end
        $display("Q4.4 全 65536 通り: 張り付き %0d 通り、四捨五入の誤差 %0.4f..%0.4f LSB、切り捨て %0.4f..%0.4f LSB",
                 nsat, er_min, er_max, et_min, et_max);
        if (er_max > 0.5 || er_min < -0.5 || et_max > 0.0 || et_min <= -1.0) ng = ng + 1;

        // Q8.8 を乱数で。値は −8〜+8 に絞り、積が張り付かない範囲で誤差を見る
        er_max = -9.0; er_min = 9.0;
        for (k = 0; k < 1000000; k = k + 1) begin
            r32 = $random;
            a16 = {{4{r32[11]}}, r32[11:0]};
            b16 = {{4{r32[27]}}, r32[27:16]};
            #1;
            exact = $itor(a16) * $itor(b16) / 256.0;
            er = $itor(p16) - exact;
            if (sat16) ng = ng + 1;
            if (er > er_max) er_max = er;
            if (er < er_min) er_min = er;
        end
        $display("Q8.8 乱数 1000000 通り (-8..+8): 四捨五入の誤差 %0.4f..%0.4f LSB", er_min, er_max);
        if (er_max > 0.5 || er_min < -0.5) ng = ng + 1;
        if (ng == 0) $display("PASS"); else $display("FAIL: %0d 件", ng);
        $finish;
    end
endmodule
