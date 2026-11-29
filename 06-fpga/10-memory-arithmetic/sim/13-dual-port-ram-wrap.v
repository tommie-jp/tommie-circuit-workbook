// 13-dual-port-ram.v の sdpram を nextpnr で通すための包み (8-11 の ramwrap と同じ考え)。
// ピンを減らすため、書く番地・書く値・we・読む番地を 1 本のシフトレジスタ (si) で入れ、読んだ値は全ビットの排他的論理和 (so) にして 1 本で出す。
module sdpwrap #(
    parameter ABITS = 8,
    parameter WIDTH = 8
) (
    input  clk,
    input  si,
    output so
);
    reg  [2*ABITS+WIDTH:0] sr;
    wire [WIDTH-1:0] rdata;

    always @(posedge clk) sr <= {sr[2*ABITS+WIDTH-1:0], si};

    sdpram #(.ABITS(ABITS), .WIDTH(WIDTH)) u (
        .wclk(clk), .we(sr[2*ABITS+WIDTH]), .waddr(sr[2*ABITS+WIDTH-1:ABITS+WIDTH]),
        .wdata(sr[ABITS+WIDTH-1:ABITS]), .rclk(clk), .raddr(sr[ABITS-1:0]), .rdata(rdata)
    );

    assign so = ^rdata;
endmodule
