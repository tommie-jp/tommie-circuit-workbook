// tb_carry_delay.v  ゲート 1 つを 1 ns として、0xFFFF + 0x0001 の桁上げが cout に届く時刻を比べる
`timescale 1ns / 1ps
module tb_carry_delay;
    reg  [15:0] a;
    reg  [15:0] b;
    reg         cin;
    wire [15:0] sum_r;
    wire [15:0] sum_c;
    wire        cout_r;
    wire        cout_c;
    ripple16_gates u_r (.a(a), .b(b), .cin(cin), .sum(sum_r), .cout(cout_r));
    cla16_gates    u_c (.a(a), .b(b), .cin(cin), .sum(sum_c), .cout(cout_c));

    initial begin
        a = 16'hFFFF; b = 16'h0000; cin = 1'b0;
        #100;                       // 落ち着くまで待つ
        $dumpfile("carry_delay.vcd");
        $dumpvars(0, tb_carry_delay);
        $display("# t_ns what");
        b = 16'h0001;               // ここを 0 ns とする
    end
    always @(cout_r) if ($time >= 100) $display("%0d cout_r=%b", $time - 100, cout_r);
    always @(cout_c) if ($time >= 100) $display("%0d cout_c=%b", $time - 100, cout_c);
    always @(sum_r)  if ($time >= 100) $display("%0d sum_r=%h", $time - 100, sum_r);
    always @(sum_c)  if ($time >= 100) $display("%0d sum_c=%h", $time - 100, sum_c);
    initial #200 $finish;
endmodule
