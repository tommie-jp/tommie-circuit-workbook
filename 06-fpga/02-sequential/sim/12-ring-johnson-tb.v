// tb_ring_johnson.v — 2-12
module tb_ring_johnson;
    reg        clk;
    reg        rst;
    reg        load;
    reg  [3:0] d;
    wire [3:0] q_ring;
    wire [3:0] q_fix;
    wire [3:0] q_john;
    wire [7:0] s_john;

    ring4     u_ring (.clk(clk), .rst(rst), .load(load), .d(d), .q(q_ring));
    ring4_fix u_fix  (.clk(clk), .rst(rst), .load(load), .d(d), .q(q_fix));
    johnson4  u_john (.clk(clk), .rst(rst), .load(load), .d(d), .q(q_john), .s(s_john));

    initial clk = 0;
    always #5 clk = ~clk;    // 立ち上がりは 5, 15, 25, ... us

    // 立ち上がりの 1 us 後に、3 つの値を 1 行に出す
    task show(input integer n);
        begin
            repeat (n) begin
                @(posedge clk); #1;
                $display("t=%0t ring=%b fix=%b john=%b s=%b", $time, q_ring, q_fix, q_john, s_john);
            end
        end
    endtask

    // 使わない状態 v を 1 クロックで入れる
    task inject(input [3:0] v);
        begin
            load = 1; d = v;
            @(posedge clk); #1;
            load = 0;
            $display("-- load %b: ring=%b fix=%b john=%b", v, q_ring, q_fix, q_john);
        end
    endtask

    initial begin
        $dumpfile("ring_johnson.vcd");
        $dumpvars(0, tb_ring_johnson);
        rst = 1; load = 0; d = 4'b0000;
        #12 rst = 0;                      // 12 us: 立ち上がり (15) の前に放す
        $display("-- reset: ring=%b john=%b", q_ring, q_john);
        show(9);
        inject(4'b0110);  show(5);
        inject(4'b0000);  show(4);
        inject(4'b0101);  show(8);
        $finish;
    end
endmodule
