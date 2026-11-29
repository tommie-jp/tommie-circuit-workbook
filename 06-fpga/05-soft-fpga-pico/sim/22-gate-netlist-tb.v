`timescale 1ns / 1ns
// 5-22 の結線の表と同じ全加算器を、ゲート 1 つ 1 時刻 (#1) の遅れで Icarus Verilog に回させる。
// C の表の方式と同じ入力の並びを 10 時刻ごとに入れ、線が変わった時刻を「入力を変えてから何時刻目か」で出す。
module tb;
    reg a = 0, b = 0, cin = 0;
    wire x1, s, g1, g2, cout;
    xor #1 u1 (x1, a, b);
    xor #1 u2 (s, x1, cin);
    and #1 u3 (g1, a, b);
    and #1 u4 (g2, x1, cin);
    or  #1 u5 (cout, g1, g2);

    integer t0 = 0, v;
    always @(x1)   if ($time > 5) $display("  t=%0d X1=%b",   $time - t0, x1);
    always @(s)    if ($time > 5) $display("  t=%0d S=%b",    $time - t0, s);
    always @(g1)   if ($time > 5) $display("  t=%0d G1=%b",   $time - t0, g1);
    always @(g2)   if ($time > 5) $display("  t=%0d G2=%b",   $time - t0, g2);
    always @(cout) if ($time > 5) $display("  t=%0d COUT=%b", $time - t0, cout);

    initial begin
        #10;                                        // 全部 0 で落ち着かせる
        for (v = 0; v < 8; v = v + 1) begin
            t0 = $time;
            $display("in %b%b%b", v[2], v[1], v[0]);
            {a, b, cin} = v[2:0];
            #9 $display("  -> S=%b COUT=%b", s, cout);
            #1;
        end
        t0 = $time; $display("in 011"); {a, b, cin} = 3'b011;
        #10 $finish;
    end
endmodule
