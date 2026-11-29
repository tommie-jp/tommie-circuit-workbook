// 図2 の表を作る: 送り手はいつも valid、受け手は決まった並びで ready を下げる。pipe_skid の両側を 1 クロックずつ書き出す
module tb_wave;
    reg clk = 1'b0, rst = 1'b1;
    reg        src_v;
    reg  [7:0] src_d;
    reg        rdy;
    wire       in_ready, out_valid;
    wire [7:0] out_data;
    pipe_skid u (.clk(clk), .rst(rst), .in_valid(src_v), .in_ready(in_ready), .in_data(src_d),
                 .out_valid(out_valid), .out_ready(rdy), .out_data(out_data));
    localparam [19:0] READY = 20'b1111_1111_0111_1001_1111;   // 時間の順は右から左 (最下位ビットが 0 クロック目)
    integer i;
    reg take;
    initial begin
        src_v = 1'b0; src_d = 8'd0; rdy = 1'b0;
        #1 clk = 1'b1; #1 clk = 1'b0; rst = 1'b0;
        for (i = 0; i < 20; i = i + 1) begin
            src_v = 1'b1;
            rdy = READY[i];
            #1;
            $display("%0d in_valid=%b in_data=%0d in_ready=%b | out_valid=%b out_ready=%b out_data=%0d fire=%b skid=%b",
                     i, src_v, src_d, in_ready, out_valid, rdy, out_data, out_valid & rdy, u.sv);
            take = src_v && in_ready;                       // このクロックで受け取られるか (立ち上がりの前に見る)
            clk = 1'b1; #1 clk = 1'b0;
            if (take) src_d = src_d + 8'd1;                 // 送り手: 受け取られたら次の語
        end
        $finish;
    end
endmodule
