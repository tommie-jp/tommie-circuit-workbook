`timescale 1ns / 1ps
// hw_wave と題の wave_dut をつなぎ、PC の役をする。送る字は +pc=<16 進のファイル>、返りは標準出力。判定は test_hw_wave.py
module tb_wave;
    localparam CLK_HZ = 1_600_000, BAUD = 100_000, BIT = 16;     // 1 ビット 16 クロック (速く回すため)
    reg  clk = 1'b0, rxd = 1'b1;
    wire txd, dut_rst;
    wire [`SW-1:0] stim;
    wire [`PW-1:0] probe;
    // 書く前のメモリの x は、実機では 0 か 1 のどちらかに決まる。ここでは 0 にして治具へ渡す
    reg  [`PW-1:0] seen;
    integer m;
    always @(*) for (m = 0; m < `PW; m = m + 1) seen[m] = (probe[m] === 1'b1);
    always #5 clk = ~clk;
    hw_wave #(.SW(`SW), .PW(`PW), .AW(`AW), .EVERY(`EVERY), .CLK_HZ(CLK_HZ), .BAUD(BAUD)) u (
        .clk(clk), .rxd(rxd), .txd(txd), .dut_rst(dut_rst), .stim(stim), .probe(seen));
    wave_dut d (.clk(clk), .rst(dut_rst), .stim(stim), .probe(probe));

    reg [7:0] pc [0:32767];
    reg [8*256-1:0] name;
    reg [7:0] c;
    integer i, b, k, lines;
    initial begin
        for (i = 0; i < 32768; i = i + 1) pc[i] = 8'h00;
        if (!$value$plusargs("pc=%s", name)) $finish(0);
        $readmemh(name, pc);
        repeat (100) @(posedge clk);
        for (i = 0; pc[i] != 8'h00; i = i + 1) begin
            rxd = 1'b0; repeat (BIT) @(posedge clk);
            for (b = 0; b < 8; b = b + 1) begin rxd = pc[i][b]; repeat (BIT) @(posedge clk); end
            rxd = 1'b1; repeat (BIT) @(posedge clk);
            if (pc[i] == "E" || pc[i] == "G") begin k = lines; wait (lines != k); end   // 返りの行を待つ
        end
        repeat (100) @(posedge clk);
        $finish(0);
    end
    integer j;
    initial begin
        lines = 0;
        forever begin
            @(negedge txd); repeat (BIT / 2) @(posedge clk);
            for (j = 0; j < 8; j = j + 1) begin repeat (BIT) @(posedge clk); c[j] = txd; end
            repeat (BIT) @(posedge clk);
            $write("%c", c);
            if (c == 8'h0A) lines = lines + 1;
        end
    end
endmodule
