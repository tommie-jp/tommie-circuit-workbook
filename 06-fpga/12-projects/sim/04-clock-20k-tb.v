// top20k のボタンの向きを確かめる。27 MHz のまま、S1 (時) を 1 にして 40 ms 押し、離して 40 ms 待つ。S2 (分) も同じ
module tb_clock20k;
    reg clk = 0;
    reg btn_hour = 0, btn_min = 0;
    wire [7:0] seg;
    wire [3:0] dig;
    wire       sec;

    top20k dut (.clk(clk), .btn_hour(btn_hour), .btn_min(btn_min), .sync_n(1'b1),
                .seg(seg), .dig(dig), .sec(sec));

    always #1 clk = ~clk;                      // 1 周期 = 2 時間単位 = 27 MHz の 1 クロックとみなす

    task ms(input integer n);
        repeat (n * 27_000) @(posedge clk);
    endtask

    initial begin
        ms(40);  $display("released 40 ms: hhmm=%h", dut.u.u.now[23:8]);
        btn_hour = 1; ms(40); btn_hour = 0; ms(40);
        $display("S1 once:        hhmm=%h", dut.u.u.now[23:8]);
        btn_min = 1;  ms(40); btn_min = 0;  ms(40);
        $display("S2 once:        hhmm=%h", dut.u.u.now[23:8]);
        if (dut.u.u.now[23:8] === 16'h0101) $display("PASS");
        else                                $display("FAIL");
        $finish;
    end
endmodule
