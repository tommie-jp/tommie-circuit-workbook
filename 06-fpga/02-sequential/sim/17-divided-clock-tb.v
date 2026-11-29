// tb_divided_clock.v — 2-17
`timescale 1us/1ns
module tb_divided_clock;
    reg        clk;
    reg        rst;
    wire [3:0] cnt_b, cap_b, cnt_g, cap_g;
    wire       clk_div, tick;
    wire [3:0] cnt_e, cap_e, cnt_l, cap_l;
    wire       div_e, div_l;

    div_bad  u_b (.clk(clk), .rst(rst), .cnt(cnt_b), .clk_div(clk_div), .cap(cap_b));
    div_good u_g (.clk(clk), .rst(rst), .cnt(cnt_g), .tick(tick),       .cap(cap_g));
    // clk_div が早く届く (1 ns) か、遅く届く (3 ns) か。cnt の遅れは 2 ns
    div_bad_delay #(.D_Q(0.002), .D_DIV(0.001)) u_e (.clk(clk), .rst(rst), .cnt(cnt_e), .clk_div(div_e), .cap(cap_e));
    div_bad_delay #(.D_Q(0.002), .D_DIV(0.003)) u_l (.clk(clk), .rst(rst), .cnt(cnt_l), .clk_div(div_l), .cap(cap_l));

    initial clk = 0;
    always #5 clk = ~clk;    // 立ち上がりは 5, 15, 25, ... us

    initial begin
        $dumpfile("divided_clock.vcd");
        $dumpvars(0, tb_divided_clock);
        rst = 1;
        #12 rst = 0;                      // 12 us: 立ち上がり (15) の前に放す
        repeat (8) begin
            @(posedge clk); #1;
            $display("t=%0t cnt=%0d  bad: clk_div=%b cap=%0d  good: tick=%b cap=%0d  delay(div 1ns)=%0d delay(div 3ns)=%0d",
                     $time, cnt_b, clk_div, cap_b, tick, cap_g, cap_e, cap_l);
        end
        $finish;
    end
endmodule
