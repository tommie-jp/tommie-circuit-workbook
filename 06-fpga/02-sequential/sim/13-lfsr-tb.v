// tb_lfsr.v — 2-13
module tb_lfsr;
    reg        clk;
    reg        rst;
    wire [3:0] q4;
    wire       b4;
    wire [7:0] q8;
    wire       b8;
    wire [7:0] q8n;
    wire       b8n;
    wire [7:0] q8z;
    wire       b8z;
    integer    n, ones, p8, p8n;
    reg  [7:0] first8, first8n;
    reg  [255:0] seen;

    // 4 ビット: x^4 + x^3 + 1 (図の波形)
    lfsr #(.W(4), .TAPS(4'b1100),     .SEED(4'd1)) u4  (.clk(clk), .rst(rst), .q(q4),  .bit_out(b4));
    // 8 ビット: x^8 + x^6 + x^5 + x^4 + 1 (最長)
    lfsr #(.W(8), .TAPS(8'b1011_1000), .SEED(8'd1)) u8  (.clk(clk), .rst(rst), .q(q8),  .bit_out(b8));
    // 8 ビット: x^8 + x^4 + 1 (最長にならないタップ)
    lfsr #(.W(8), .TAPS(8'b1000_1000), .SEED(8'd1)) u8n (.clk(clk), .rst(rst), .q(q8n), .bit_out(b8n));
    // 8 ビット: 種が 0 (抜けない)
    lfsr #(.W(8), .TAPS(8'b1011_1000), .SEED(8'd0)) u8z (.clk(clk), .rst(rst), .q(q8z), .bit_out(b8z));

    initial clk = 0;
    always #5 clk = ~clk;    // 立ち上がりは 5, 15, 25, ... us

    initial begin
        $dumpfile("lfsr.vcd");
        $dumpvars(0, tb_lfsr);
        rst = 1;
        #12 rst = 0;                       // 12 us: 立ち上がり (15) の前に放す
        // 4 ビットの並びを 16 クロック出す
        $write("q4:");
        $write(" %0d", q4);
        for (n = 0; n < 16; n = n + 1) begin
            @(posedge clk); #1;
            $write(" %0d", q4);
        end
        $display("");
        $display("q8z after 16 clocks = %0d", q8z);
        // 8 ビットの周期と、1 周の間の値の種類・1 の数を数える
        @(negedge clk);
        first8 = q8; first8n = q8n;
        p8 = 0; p8n = 0; ones = 0; seen = 0;
        for (n = 1; n <= 300; n = n + 1) begin
            if (n <= 255) begin
                seen[q8] = 1'b1;
                if (b8) ones = ones + 1;
            end
            @(negedge clk);
            if (p8  == 0 && q8  == first8)  p8  = n;
            if (p8n == 0 && q8n == first8n) p8n = n;
        end
        $display("period x^8+x^6+x^5+x^4+1 = %0d", p8);
        $display("distinct values in one period = %0d (zero seen = %0d)", $countones(seen), seen[0]);
        $display("ones in bit_out over one period = %0d, zeros = %0d", ones, 255 - ones);
        $display("period x^8+x^4+1 = %0d", p8n);
        $finish;
    end
endmodule
