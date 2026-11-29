// tb_sdp.v  同じクロックで、書きながら別の番地を読む・同じ番地を読む・書いた後で読む、を 1 クロックずつ並べる
module tb_sdp;
    reg        clk = 0;
    reg        we = 0;
    reg  [3:0] waddr = 0, raddr = 0;
    reg  [7:0] wdata = 0;
    wire [7:0] rdata;
    integer    ng = 0;

    sdpram #(.ABITS(4), .WIDTH(8)) u (.wclk(clk), .we(we), .waddr(waddr), .wdata(wdata),
                                      .rclk(clk), .raddr(raddr), .rdata(rdata));

    always #5 clk = ~clk;        // 立ち上がりは 5, 15, 25, ... us

    // 入力は立ち上がりの 1 us 後に変え、次の立ち上がりを待つ。その後の rdata を期待値と比べる
    task step(input w, input [3:0] wa, input [7:0] wd, input [3:0] ra, input [7:0] expect_rd);
        begin
            we = w; waddr = wa; wdata = wd; raddr = ra;
            @(posedge clk); #1;
            $display("%3d us の立ち上がり: we=%0d waddr=%0d wdata=%h raddr=%0d → rdata=%h", $time - 1, w, wa, wd, ra, rdata);
            if (rdata !== expect_rd) ng = ng + 1;
        end
    endtask

    initial begin
        $dumpfile("sdp.vcd");
        $dumpvars(0, tb_sdp);
        @(posedge clk); #1;                     // 6 us
        step(1, 4'd0, 8'h11, 4'd0, 8'h00);      // 0 番地に 11 を書く。同じ番地を読むと書く前の 00
        step(1, 4'd1, 8'h22, 4'd0, 8'h11);      // 1 番地に 22 を書きながら、0 番地を読む → 11
        step(1, 4'd2, 8'h33, 4'd2, 8'h00);      // 2 番地に 33 を書きながら、同じ 2 番地を読む → 書く前の 00
        step(0, 4'd0, 8'h00, 4'd2, 8'h33);      // 書かずに 2 番地を読む → 33
        step(0, 4'd0, 8'h00, 4'd1, 8'h22);      // 1 番地を読む → 22
        if (ng == 0) $display("PASS"); else $display("FAIL: %0d 件", ng);
        #4 $finish;
    end
endmodule
