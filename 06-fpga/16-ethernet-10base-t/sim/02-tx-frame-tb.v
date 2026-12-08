// eth_tx にフレームを 1 個送らせ、TX+・TX- を 1 クロックごとに dump.txt へ書き出す。
// 読み下しは 02-tx-frame-frame.py check が行う (回路と別の道具で CRC を計算して突き合わせる)
module tb_tx;
    reg clk = 1'b0;
    reg rst = 1'b1;
    reg start = 1'b0;
    wire tx_p;
    wire tx_m;
    wire busy;
    wire [10:0] rd_idx;
    reg  [7:0]  rd_data;
    reg  [7:0]  frame [0:63];
    integer fd;
    integer n = 0;
    integer t_start = 0;
    reg was_busy = 1'b0;

    eth_tx dut (.clk(clk), .rst(rst), .start(start), .len(11'd60),
                .rd_idx(rd_idx), .rd_data(rd_data), .tx_p(tx_p), .tx_m(tx_m), .busy(busy));

    always #1 clk = ~clk;

    always @(posedge clk) begin
        rd_data <= frame[rd_idx[5:0]];
        n <= n + 1;
        was_busy <= busy;
        if (n >= 900) $fwrite(fd, "%b%b\n", tx_p, tx_m);
        if (busy && !was_busy) t_start <= n;
        if (!busy && was_busy) $display("フレームの長さ: %0d クロック (busy の幅)", n - t_start);
        start <= (n == 1000);
        if (n == 5000) begin
            $fclose(fd);
            $finish;
        end
    end

    initial begin
        $readmemh("frame.hex", frame);
        fd = $fopen("dump.txt", "w");
        #10 rst = 1'b0;
    end
endmodule
