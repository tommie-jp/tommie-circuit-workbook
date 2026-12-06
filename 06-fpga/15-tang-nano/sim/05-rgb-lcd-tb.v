`timescale 1ns / 1ps
// top_lcd を 2 画面と少し回す。液晶と同じく lcd_clk の立ち上がりで線を読み、走査の数を数える。
// 色と de が変わってから lcd_clk が立ち上がるまで (セットアップ) と、立ち上がってから次に変わるまで (ホールド) も測る。
// 2 画面めの見える画素は frame.txt に 16 進 4 桁 (RGB565) で落とす (05-rgb-lcd-compare.py が比べる)
module tb_lcd;
    localparam real HALF = 1.0e9 / 27.0e6 / 2.0;
    reg clk = 1'b0;
    always #(HALF) clk = ~clk;
    reg rst_n = 1'b0;

    wire       lcd_clk, hs, vs, de;
    wire [4:0] r, b;
    wire [5:0] g;
    top_lcd dut (.clk(clk), .rst_n(rst_n), .lcd_clk(lcd_clk), .lcd_hsync(hs), .lcd_vsync(vs), .lcd_de(de),
                 .lcd_r(r), .lcd_g(g), .lcd_b(b));

    // 色・de・同期のどれかが変わった時刻
    realtime t_change = 0, t_rise = 0, setup_min = 1.0e9, hold_min = 1.0e9;
    always @(r or g or b or de or hs or vs) begin
        t_change = $realtime;
        if (t_rise > 0 && t_change - t_rise < hold_min) hold_min = t_change - t_rise;
    end

    integer dots = 0, frame = 0, de_frame = 0, de_line = 0, lines = 0, line_bad = 0;
    integer dots_frame = 0, dots_at_vs = -1, vs_period = 0, hs_high = 0, vs_high_lines = 0, hs_rises = 0;
    integer high_ps = 0, fd;
    realtime t_fall = 0, period = 0, t_prev_rise = 0;
    reg hs_d = 1'b0, vs_d = 1'b0, de_d = 1'b0;

    initial fd = $fopen("frame.txt", "w");
    always @(negedge lcd_clk) t_fall = $realtime;

    always @(posedge lcd_clk) if (rst_n) begin
        if ($realtime - t_change < setup_min) setup_min = $realtime - t_change;
        if (t_prev_rise > 0) period = $realtime - t_prev_rise;
        t_prev_rise = $realtime;
        t_rise = $realtime;
        dots = dots + 1;
        if (!vs_d && vs) begin                 // vsync の立ち上がり = 見える所の終わり。画面の区切りにする
            if (dots_at_vs >= 0) vs_period = dots - dots_at_vs;
            dots_at_vs = dots;
            frame = frame + 1;
            if (frame == 2) $fclose(fd);
        end
        if (frame == 1) begin                  // 区切りから区切りまでの 1 画面を数える
            dots_frame = dots_frame + 1;
            if (de) begin
                de_frame = de_frame + 1;
                de_line  = de_line + 1;
                $fwrite(fd, "%04x\n", {r, g, b});
            end
            if (de_d && !de) begin             // 見える行の終わり
                lines = lines + 1;
                if (de_line != 480) line_bad = line_bad + 1;
                de_line = 0;
            end
            if (hs) hs_high = hs_high + 1;
            if (!hs_d && hs) begin
                hs_rises = hs_rises + 1;
                if (vs) vs_high_lines = vs_high_lines + 1;
            end
        end
        hs_d = hs; vs_d = vs; de_d = de;
    end
    always @(negedge lcd_clk) if (rst_n && t_rise > 0) high_ps = $rtoi(($realtime - t_rise) * 1000.0);

    initial begin
        #100 rst_n = 1'b1;
        wait (frame == 2);
        $display("ドットクロック: 周期 %0.2f ns (%0.3f MHz)、1 の幅 %0.2f ns", period, 1000.0 / period, high_ps / 1000.0);
        $display("1 画面 %0d 画素 (vsync の間隔 %0d 画素)、見える画素 %0d、見える行 %0d、480 画素でない行 %0d",
                 dots_frame, vs_period, de_frame, lines, line_bad);
        $display("hsync: 1 の数 %0d 画素 (立ち上がり %0d 回、1 回 %0d 画素)、vsync が 1 の行 %0d",
                 hs_high, hs_rises, hs_high / hs_rises, vs_high_lines);
        $display("画面の速さ %0.3f Hz", 1.0e9 / (period * vs_period));
        $display("セットアップの最小 %0.2f ns、ホールドの最小 %0.2f ns", setup_min, hold_min);
        $finish;
    end
endmodule
