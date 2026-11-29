// sdpram.v  読み口と書き口が別の RAM (simple dual port)。書くのは waddr、読むのは raddr で、同じクロックの中で両方が働く
//   読みもクロックに合わせる (ブロック RAM に入る形。8-11)。書き口と読み口のクロックは別にもできる (wclk・rclk)
module sdpram #(
    parameter ABITS = 4,
    parameter WIDTH = 8
) (
    input                  wclk,
    input                  we,
    input      [ABITS-1:0] waddr,
    input      [WIDTH-1:0] wdata,
    input                  rclk,
    input      [ABITS-1:0] raddr,
    output reg [WIDTH-1:0] rdata
);
    reg [WIDTH-1:0] mem [0:(1 << ABITS) - 1];

    always @(posedge wclk)
        if (we) mem[waddr] <= wdata;     // 書き口

    always @(posedge rclk)
        rdata <= mem[raddr];             // 読み口 (1 クロック遅れて出る)
endmodule
