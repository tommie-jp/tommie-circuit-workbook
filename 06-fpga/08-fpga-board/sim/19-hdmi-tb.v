// video_core を 2 画面と少し (841 000 クロック) 回し、走査のタイミングを数え、TMDS の 10 ビットを
// テストベンチの中で元の 8 ビットに戻して、カラーバーの色と比べる
module tb_hdmi;
    reg clk = 1'b0;
    reg rst = 1'b1;
    wire [9:0] t0, t1, t2;
    wire de, hs, vs;

    video_core dut (.clk(clk), .rst(rst), .tmds0(t0), .tmds1(t1), .tmds2(t2),
                    .de_q(de), .hsync_q(hs), .vsync_q(vs));

    always #1 clk = ~clk;

    // 10 ビットから 8 ビットへ戻す (DVI 1.0 の 3.3.3 の手順)
    function [7:0] tmds_decode(input [9:0] q);
        reg [7:0] v;
        integer k;
        begin
            v = q[9] ? ~q[7:0] : q[7:0];
            tmds_decode[0] = v[0];
            for (k = 1; k < 8; k = k + 1)
                tmds_decode[k] = q[8] ? (v[k] ^ v[k-1]) : ~(v[k] ^ v[k-1]);
        end
    endfunction

    function [9:0] ctrl_sym(input [1:0] c);
        case (c)
            2'b00:   ctrl_sym = 10'b1101010100;
            2'b01:   ctrl_sym = 10'b0010101011;
            2'b10:   ctrl_sym = 10'b0101010100;
            default: ctrl_sym = 10'b1010101011;
        endcase
    endfunction

    function integer ones10(input [9:0] q);
        integer k;
        begin
            ones10 = 0;
            for (k = 0; k < 10; k = k + 1) ones10 = ones10 + q[k];
        end
    endfunction

    // 期待する色 (画素の番号 px は de の中で 0〜639)
    function [23:0] bar_rgb(input integer px);
        case (px / 80)
            0: bar_rgb = 24'hFFFFFF;  1: bar_rgb = 24'hFFFF00;  2: bar_rgb = 24'h00FFFF;  3: bar_rgb = 24'h00FF00;
            4: bar_rgb = 24'hFF00FF;  5: bar_rgb = 24'hFF0000;  6: bar_rgb = 24'h0000FF;  default: bar_rgb = 24'h000000;
        endcase
    endfunction

    integer n = 0, px = 0, de_total = 0, color_err = 0, ctrl_err = 0;
    integer hs_low = 0, vs_low = 0, lines = 0, hs_falls = 0, vs_falls = 0;
    integer first_vs_fall = -1, second_vs_fall = -1;
    integer disp0 = 0, disp1 = 0, disp2 = 0, maxdisp = 0;
    reg     hs_d = 1'b1, vs_d = 1'b1, de_d = 1'b0;
    reg [23:0] got;

    always @(negedge clk) if (!rst) begin      // 立ち下がりで読む (立ち上がりで変わった値が落ち着いてから)
        n = n + 1;
        if (n <= 420000) begin                 // 1 画面ぶんだけ数える
            if (de) begin
                got = {tmds_decode(t2), tmds_decode(t1), tmds_decode(t0)};
                if (got !== bar_rgb(px)) color_err = color_err + 1;
                px = px + 1;
                de_total = de_total + 1;
                disp0 = disp0 + 2 * ones10(t0) - 10;
                disp1 = disp1 + 2 * ones10(t1) - 10;
                disp2 = disp2 + 2 * ones10(t2) - 10;
                if (disp0 > maxdisp) maxdisp = disp0;
                if (-disp0 > maxdisp) maxdisp = -disp0;
                if (disp1 > maxdisp) maxdisp = disp1;
                if (-disp1 > maxdisp) maxdisp = -disp1;
                if (disp2 > maxdisp) maxdisp = disp2;
                if (-disp2 > maxdisp) maxdisp = -disp2;
            end else begin
                if (t0 !== ctrl_sym({vs, hs}) || t1 !== ctrl_sym(2'b00) || t2 !== ctrl_sym(2'b00))
                    ctrl_err = ctrl_err + 1;
                if (de_d) begin                // 見える所の終わり: 次の行は画素 0 から
                    px = 0;
                    lines = lines + 1;
                    disp0 = 0; disp1 = 0; disp2 = 0;   // 符号器の差も制御の記号の間に 0 に戻る
                end
            end
            if (!hs) hs_low = hs_low + 1;
            if (!vs) vs_low = vs_low + 1;
            if (hs_d && !hs) hs_falls = hs_falls + 1;
        end
        if (vs_d && !vs) begin                 // 2 画面目まで見て、vsync の間隔を測る
            vs_falls = vs_falls + 1;
            if (first_vs_fall < 0) first_vs_fall = n;
            else if (second_vs_fall < 0) second_vs_fall = n;
        end
        hs_d = hs; vs_d = vs; de_d = de;
    end

    initial begin
        #5 rst = 1'b0;
        wait (n == 841000);
        $display("1 画面 (420000 クロック) の中: de %0d クロック、見える行 %0d", de_total, lines);
        $display("hsync: 0 の数 %0d (立ち下がり %0d 回、1 回 %0d クロック)", hs_low, hs_falls, hs_low / hs_falls);
        $display("vsync: 0 の数 %0d クロック (%0d 行)", vs_low, vs_low / 800);
        $display("vsync の立ち下がりの間隔: %0d クロック", second_vs_fall - first_vs_fall);
        $display("色の食い違い %0d、制御の記号の食い違い %0d", color_err, ctrl_err);
        $display("1 行の中の 1 と 0 の差の最大: %0d ビット", maxdisp);
        $finish;
    end
endmodule
