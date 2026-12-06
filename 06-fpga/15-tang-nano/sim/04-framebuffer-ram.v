// 160 × 120 画素・1 画素 3 ビット (赤・緑・青が 1 ビットずつ) のフレームバッファ。
// 読み口と書き口が別の RAM (10-13)。読み出しはクロックに合わせるので、番地を渡した次のクロックで値が出る (8-11)
module fb_ram #(
    parameter INIT = "04-framebuffer-image.hex"
) (
    input             clk,
    input             we,          // 1 のクロックで waddr に wdata を書く
    input      [14:0] waddr,
    input      [2:0]  wdata,
    input      [14:0] raddr,
    output reg [2:0]  rdata        // raddr を渡した次のクロックで出る
);
    reg [2:0] mem [0:19199];       // 160 × 120 = 19 200 語

    initial $readmemh(INIT, mem);

    always @(posedge clk) begin
        if (we) mem[waddr] <= wdata;
        rdata <= mem[raddr];
    end
endmodule
