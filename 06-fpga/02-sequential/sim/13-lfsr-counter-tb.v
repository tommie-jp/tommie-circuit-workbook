// tb_counter_lfsr.v — 2-13 の counter.v (差し替え用) が lfsr と同じ並びを出すか
module tb_counter_lfsr;
    reg        clk;
    reg        rst;
    wire [7:0] count;
    wire [7:0] q;
    wire       unused_bit;
    integer    n, diff;

    counter u_c (.clk(clk), .rst(rst), .count(count));
    lfsr #(.W(8), .TAPS(8'b1011_1000), .SEED(8'd1)) u_l (.clk(clk), .rst(rst), .q(q), .bit_out(unused_bit));

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        rst = 1; diff = 0;
        #12 rst = 0;
        for (n = 0; n < 300; n = n + 1) begin
            @(negedge clk);
            if (count !== q) diff = diff + 1;
        end
        $display("counter vs lfsr: 300 clocks, mismatches = %0d", diff);
        $finish;
    end
endmodule
