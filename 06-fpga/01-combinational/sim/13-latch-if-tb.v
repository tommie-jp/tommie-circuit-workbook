// tb_latch_cmp.v  en と d を 1 ms ごとに変え、q_bad と q_fix を並べて出す
`timescale 1ms / 1us
module tb_latch_cmp;
    reg        en;
    reg  [3:0] d;
    wire [3:0] q_bad;
    wire [3:0] q_fix;
    latch_cmp dut (.en(en), .d(d), .q_bad(q_bad), .q_fix(q_fix));

    reg [7:0] steps [0:7];   // {en, 3'b0, d}
    integer i;
    initial begin
        steps[0] = 8'h13; steps[1] = 8'h15; steps[2] = 8'h05; steps[3] = 8'h09;
        steps[4] = 8'h19; steps[5] = 8'h1c; steps[6] = 8'h02; steps[7] = 8'h07;
        $dumpfile("latch_cmp.vcd");
        $dumpvars(0, tb_latch_cmp);
        $display("# t_ms en d q_bad q_fix");
        for (i = 0; i < 8; i = i + 1) begin
            en = steps[i][4];
            d  = steps[i][3:0];
            #0.5;
            $display("%0d %b %h %h %h", i, en, d, q_bad, q_fix);
            #0.5;
        end
        $finish;
    end
endmodule
