// top_level の外 (2SC1815 と分圧) を「反転して D クロック遅れる」モデルで置き、
// 5400 クロック (2 周期) のあいだの echo の H・L の数と、sq から echo までの遅れを数える
module tb_level;
    reg clk = 1'b0;
    reg rst_n = 1'b0;
    wire drv_n, echo;
    localparam integer D = 56;          // 外の回路の遅れ (2SC1815 の蓄積の目安 2.07 µs ≒ 56 クロック)
    reg [D-1:0] line = {D{1'b0}};
    wire in5 = line[D-1];

    top_level dut (.clk(clk), .rst_n(rst_n), .drv_n(drv_n), .in5(in5), .echo(echo));

    always #1 clk = ~clk;
    always @(posedge clk) line <= {line[D-2:0], ~drv_n};   // 反転して遅らせる

    integer n = 0, h = 0, l = 0, t_sq = -1, t_echo = -1;
    reg sq_d = 1'b0, echo_d = 1'b0;
    always @(negedge clk) if (rst_n) begin
        n = n + 1;
        if (n > 2700 && n <= 8100) begin    // 1 周期目は飛ばして、2〜3 周期目を数える
            if (echo) h = h + 1; else l = l + 1;
            if (!sq_d && dut.sq && t_sq < 0) t_sq = n;
            if (!echo_d && echo && t_sq >= 0 && t_echo < 0) t_echo = n;
        end
        sq_d = dut.sq; echo_d = echo;
    end

    initial begin
        #10 rst_n = 1'b1;
        wait (n == 8200);
        $display("echo: H %0d クロック・L %0d クロック (5400 クロック = 2 周期)", h, l);
        $display("sq の立ち上がりから echo の立ち上がりまで: %0d クロック", t_echo - t_sq);
        $finish;
    end
endmodule
