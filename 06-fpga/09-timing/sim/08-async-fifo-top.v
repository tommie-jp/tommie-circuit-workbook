// top_afifo.v  27 MHz で 0, 1, 2, … を書き、PLL の 10.125 MHz で読んで順番を確かめる
module top_afifo (
    input  wire clk,          // 52 番ピン。ボードの 27 MHz (書く側)
    output reg  err,          // 38 番ピン。読んだ値が順番どおりでなかったら 1 のまま
    output wire msb           // 37 番ピン。読んだ値の最上位ビット
);
    wire rclk, locked;
    pll10 pll (.clock_in(clk), .clock_out(rclk), .locked(locked));

    reg  [7:0] wdata, expect;
    wire [7:0] rdata;
    wire wfull, rempty;
    initial begin
        wdata  = 8'd0;
        expect = 8'd0;
        err    = 1'b0;
    end

    async_fifo #(.DW(8), .AW(3)) u (
        .wclk(clk), .winc(1'b1), .wdata(wdata), .wfull(wfull),
        .rclk(rclk), .rinc(1'b1), .rdata(rdata), .rempty(rempty));

    always @(posedge clk)
        if (!wfull) wdata <= wdata + 8'd1;

    always @(posedge rclk)
        if (!rempty) begin
            if (rdata != expect) err <= 1'b1;
            expect <= expect + 8'd1;
        end

    assign msb = rdata[7];
endmodule
