// 640 × 480・60 Hz の走査のタイミング。1 クロックが 1 画素 (25.2 MHz)
// 横は 800 クロック (見える 640・前 16・同期 96・後 48)、縦は 525 行 (見える 480・前 10・同期 2・後 33)
module video_timing (
    input            clk,
    input            rst,
    output reg [9:0] x,         // 0〜799
    output reg [9:0] y,         // 0〜524
    output           de,        // 見える所 (640 × 480) で 1
    output           hsync,     // 負の同期 (同期の間 0)
    output           vsync
);
    localparam [9:0] H_VIS = 10'd640, H_FP = 10'd16, H_SYNC = 10'd96, H_TOTAL = 10'd800;
    localparam [9:0] V_VIS = 10'd480, V_FP = 10'd10, V_SYNC = 10'd2,  V_TOTAL = 10'd525;

    always @(posedge clk)
        if (rst) begin
            x <= 10'd0;
            y <= 10'd0;
        end else if (x == H_TOTAL - 10'd1) begin
            x <= 10'd0;
            y <= (y == V_TOTAL - 10'd1) ? 10'd0 : y + 10'd1;
        end else begin
            x <= x + 10'd1;
        end

    assign de    = (x < H_VIS) && (y < V_VIS);
    assign hsync = ~((x >= H_VIS + H_FP) && (x < H_VIS + H_FP + H_SYNC));
    assign vsync = ~((y >= V_VIS + V_FP) && (y < V_VIS + V_FP + V_SYNC));
endmodule
