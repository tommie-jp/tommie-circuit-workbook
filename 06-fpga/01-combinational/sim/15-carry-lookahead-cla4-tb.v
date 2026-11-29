// tb_cla4.v  cla4 の a・b・cin の全部 (512 通り) を a + b + cin と比べる。cout は gg | (pg & cin) で作る
module tb_cla4;
    reg  [3:0] a;
    reg  [3:0] b;
    reg        cin;
    wire [3:0] sum;
    wire       gg;
    wire       pg;
    integer    i;
    integer    bad = 0;
    cla4 dut (.a(a), .b(b), .cin(cin), .sum(sum), .gg(gg), .pg(pg));
    initial begin
        for (i = 0; i < 512; i = i + 1) begin
            {cin, a, b} = i[8:0];
            #1;
            if ({gg | (pg & cin), sum} !== a + b + cin) bad = bad + 1;
        end
        $display("cla4: 512 通りを試し、食い違いは %0d 件", bad);
        $finish;
    end
endmodule
