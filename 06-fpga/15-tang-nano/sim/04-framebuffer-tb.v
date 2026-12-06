// fb_core を 4 画面と少し回し、TMDS の 10 ビットを元の 8 ビットに戻して、見える画素の色を 1 画面ごとにファイルに落とす。
// リセットの直後の 1 画面めは捨て (頭の 1 画素がリセット中の値になる)、最初の vsync のあとの 3 画面を落とす。
// 落としたファイルは 04-framebuffer-compare.py が元の絵と比べる。ALIGN = 0 で組むと、同期を遅らせないときのずれが見える
module tb_fb;
    parameter ALIGN = 1;
    reg clk = 1'b0;
    reg rst = 1'b1;
    wire [9:0] t0, t1, t2;
    wire de, hs, vs;

    fb_core #(.ALIGN(ALIGN)) dut (.clk(clk), .rst(rst), .tmds0(t0), .tmds1(t1), .tmds2(t2),
                                  .de_q(de), .hsync_q(hs), .vsync_q(vs));

    always #1 clk = ~clk;

    // 10 ビットから 8 ビットへ戻す (DVI 1.0 の 3.3.3 の手順。8-19 の試験と同じ)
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

    integer n = 0, n_started = 0, frame = 0, px = 0, de_total = 0, bad_level = 0, we_count = 0;
    integer hs_low = 0, vs_low = 0, fd;
    reg [7:0] r, g, b;
    reg       started = 1'b0, vs_d = 1'b1;

    initial fd = $fopen("frame0.txt", "w");

    always @(negedge clk) if (!rst) begin      // 立ち下がりで読む (立ち上がりで変わった値が落ち着いてから)
        n = n + 1;
        if (dut.we) we_count = we_count + 1;
        if (vs_d && !vs) started = 1'b1;       // 最初の vsync から数え始める
        vs_d = vs;
        if (started && n_started < 420000) begin
            n_started = n_started + 1;
            if (!hs) hs_low = hs_low + 1;
            if (!vs) vs_low = vs_low + 1;
        end
        if (started && de && frame < 3) begin
            r = tmds_decode(t2);
            g = tmds_decode(t1);
            b = tmds_decode(t0);
            // 色は各 8 ビットが全部 0 か全部 1 のはず
            if ((r != 8'h00 && r != 8'hFF) || (g != 8'h00 && g != 8'hFF) || (b != 8'h00 && b != 8'hFF))
                bad_level = bad_level + 1;
            $fwrite(fd, "%0d", {r[0], g[0], b[0]});
            px = px + 1;
            if (frame == 0) de_total = de_total + 1;
            if (px % 640 == 0) $fwrite(fd, "\n");
            if (px == 307200) begin            // 1 画面ぶん落とした。次の画面のファイルへ
                $fclose(fd);
                px = 0;
                frame = frame + 1;
                if (frame == 1) fd = $fopen("frame1.txt", "w");
                if (frame == 2) fd = $fopen("frame2.txt", "w");
            end
        end
    end

    initial begin
        #5 rst = 1'b0;
        wait (n == 4 * 420000 + 10);
        $display("ALIGN = %0d: 1 画面 (420000 クロック) の中の de %0d クロック、hsync の 0 %0d クロック、vsync の 0 %0d クロック",
                 ALIGN, de_total, hs_low, vs_low);
        $display("落とした画面 %0d 枚、0x00 でも 0xFF でもない色 %0d、4 画面の間に書き込んだ回数 %0d", frame, bad_level, we_count);
        $finish;
    end
endmodule
