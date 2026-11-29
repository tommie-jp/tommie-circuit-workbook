`timescale 1us / 1ns
// HD44780 の取り込み方を真似たモデルで lcd_init を確かめる。
// E の立ち下がりで D7〜D4 を取り込み、8 ビットの接続のうちは 1 回で 1 語、4 ビットにしてからは 2 回で 1 語にする。
// 資料の待ち時間 (40 ms・4.1 ms・100 µs・1.52 ms・37 µs) と E の幅を守っているかを数える
module tb_lcd;
    reg clk = 1'b0, rst = 1'b1;
    wire rs, e, done;
    wire [3:0] d;
    lcd_init dut (.clk(clk), .rst(rst), .rs(rs), .e(e), .d(d), .done(done));
    always #500 clk = ~clk;            // 1 kHz

    real    t0, t_rise, t_last, need, gap, min_slack;
    integer seen_rise, n_e, n_bad, mode4, half, n_cmd, n_chr, pos, disp_on, i, n_init3;
    reg [3:0] hi;
    reg [7:0] b;
    reg [8*16:1] text;
    reg [3:0] d_at_rise;
    reg       rs_at_rise;

    initial begin
        seen_rise = 0; n_e = 0; n_bad = 0; mode4 = 0; half = 0; n_cmd = 0; n_chr = 0; pos = 0; disp_on = 0; n_init3 = 0;
        need = 40000.0; min_slack = 1.0e9; text = {16{8'h20}};
        #2000 rst = 1'b0;
        t0 = $realtime - 500.0; t_last = t0;     // 0 ms は最初の立ち上がり (2.5 ms) の 1 クロック前。図3 と同じ数え方
    end

    always @(posedge e) begin seen_rise = 1; t_rise = $realtime; d_at_rise = d; rs_at_rise = rs; end

    always @(negedge e) if (seen_rise) begin           // リセットで 0 になった所は数えない
        n_e = n_e + 1;
        gap = t_rise - t_last;                          // 前の取り込みからの間 (µs)
        if (gap < need) n_bad = n_bad + 1;
        if (gap - need < min_slack) min_slack = gap - need;
        if ($realtime - t_rise < 0.45) n_bad = n_bad + 1; // E の幅 450 ns 以上
        if (d !== d_at_rise || rs !== rs_at_rise) n_bad = n_bad + 1;   // E が 1 の間に変わった
        t_last = $realtime;
        need = 37.0;
        if (!mode4) begin                               // 8 ビットの接続: 4 本だけで 1 語
            b = {d, 4'h0};
            n_cmd = n_cmd + 1;
            if (d == 4'h3) begin
                n_init3 = n_init3 + 1;
                need = (n_init3 == 1) ? 4100.0 : 100.0;
            end
            if (d == 4'h2) mode4 = 1;
            $display("  %8.3f ms  8-bit  RS=%0d 0x%02h", ($realtime - t0) / 1000.0, rs, b);
        end else if (!half) begin
            hi = d; half = 1;
        end else begin
            half = 0;
            b = {hi, d};
            if (rs) begin
                text[8*(16 - pos) -: 8] = b; pos = pos + 1; n_chr = n_chr + 1;
                need = 43.0;
            end else begin
                n_cmd = n_cmd + 1;
                if (b == 8'h01) begin need = 1520.0; text = {16{8'h20}}; pos = 0; end
                if (b[7:3] == 5'b00001) disp_on = b[2];
            end
            $display("  %8.3f ms  4-bit  RS=%0d 0x%02h", ($realtime - t0) / 1000.0, rs, b);
        end
    end

    initial begin
        wait (done);
        #5000;
        $display("E pulses %0d, commands %0d, chars %0d, display %s, line 1 \"%s\"",
                 n_e, n_cmd, n_chr, disp_on ? "on" : "off", text);
        $display("timing violations %0d, smallest margin %0.1f us", n_bad, min_slack);
        $finish;
    end
    always @(posedge done) $display("done at %0.3f ms", ($realtime - t0) / 1000.0);
endmodule
