`timescale 1ns / 1ps
// 12-6 の capture を F (force_trig) で止めたとき、標本が抜けないかを見る。1 クロックに 1 進む番号を入れ、
// 読んだ 4096 個が DIV ずつ進んでいれば PASS。F が tick と重なる所も当たるように、OFF を 0〜DIV-1 で変えて回す
module tb_force;
    parameter DIV = 1, OFF = 0;
    reg         clk = 1'b0, rst = 1'b1, arm = 1'b0, force_trig = 1'b0;
    reg  [7:0]  num = 8'd0, prev;
    reg  [11:0] ra = 12'd0;
    wire        waiting, done;
    wire [11:0] start;
    wire [7:0]  rd;
    integer     i, bad = 0;
    always #5 clk = ~clk;
    always @(posedge clk) num <= num + 8'd1;

    // 0x00 で ch0 が立ち上がることは無いので、F が来るまで待ち続ける
    capture dut (.clk(clk), .rst(rst), .din(num), .arm(arm), .force_trig(force_trig), .div(DIV[15:0]),
                 .mask(8'hff), .value(8'h00), .edge_en(1'b1), .edge_ch(3'd0), .pre(12'd1024),
                 .waiting(waiting), .done(done), .start(start), .ra(ra), .rd(rd));

    initial begin
        repeat (4) @(negedge clk);
        rst = 1'b0;
        @(negedge clk) arm = 1'b1;
        @(negedge clk) arm = 1'b0;
        repeat (6000 * DIV + OFF) @(negedge clk);
        force_trig = 1'b1;
        @(negedge clk) force_trig = 1'b0;
        wait (done);
        for (i = 0; i < 4096; i = i + 1) begin
            ra = start + i;
            repeat (2) @(negedge clk);
            if (i > 0 && rd !== prev + DIV[7:0]) bad = bad + 1;
            prev = rd;
        end
        if (bad == 0) $display("PASS: div=%0d off=%0d", DIV, OFF);
        else          $display("FAIL: div=%0d off=%0d, %0d gaps", DIV, OFF, bad);
        $finish;
    end
endmodule
