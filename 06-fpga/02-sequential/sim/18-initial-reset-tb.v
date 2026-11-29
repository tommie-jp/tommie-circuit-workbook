// tb_initial_reset.v — 2-18
module tb_initial_reset;
    reg        clk;
    reg        rst_ext;              // 外から入れるリセット (途中で 1 回)
    wire       rst_por;
    wire       rst = rst_ext | rst_por;
    wire [3:0] q_none, q_init, q_rst;

    ctr_none u_n (.clk(clk), .q(q_none));
    ctr_init u_i (.clk(clk), .q(q_init));
    ctr_rst  u_r (.clk(clk), .rst(rst), .q(q_rst));
    por      u_p (.clk(clk), .rst(rst_por));

    initial clk = 0;
    always #5 clk = ~clk;    // 立ち上がりは 5, 15, 25, ... us

    always @(posedge clk) begin
        #1 $display("t=%0t none=%b init=%b rst=%b (rst_por=%b rst_ext=%b)",
                    $time, q_none, q_init, q_rst, rst_por, rst_ext);
    end

    initial begin
        $dumpfile("initial_reset.vcd");
        $dumpvars(0, tb_initial_reset);
        rst_ext = 0;
        #1 $display("t=%0t none=%b init=%b rst=%b (start)", $time, q_none, q_init, q_rst);
        #121 rst_ext = 1;               // 122 us: 外からリセット (125 の立ち上がりに掛かる)
        #6   rst_ext = 0;               // 128 us
        #30 $finish;
    end
endmodule
