// 480 × 272 の液晶の走査のタイミング。クロックは 27 MHz のまま、3 クロックに 1 回の tick で 1 画素進む (9 MHz)。
// 横は 560 画素 (後ろの空き 30・見える 480・前の空き 50)、縦は 297 行 (後ろ 5・見える 272・前 20)。
// 数は Sipeed の例 (lcd_4.3) の値。同期の線は、前の空きの間だけ 1 にする (液晶は de で位置を決める)
module lcd_timing #(
    parameter [9:0] H_BP = 10'd30, H_VIS = 10'd480, H_FP = 10'd50,
    parameter [9:0] V_BP = 10'd5,  V_VIS = 10'd272, V_FP = 10'd20
) (
    input            clk,       // 27 MHz
    input            rst,
    output           tick,      // 3 クロックに 1 回だけ 1。次のクロックで画素が進む
    output reg       lcd_clk,   // 液晶へ出すドットクロック。画素が進んだ次のクロックで立ち上がる
    output reg [9:0] x,         // 0〜559 (行の頭から数える。見える所は 30〜509)
    output reg [9:0] y,         // 0〜296 (見える所は 5〜276)
    output           de,        // 見える所 (480 × 272) で 1
    output           hsync,
    output           vsync
);
    localparam [9:0] H_TOTAL = H_BP + H_VIS + H_FP;
    localparam [9:0] V_TOTAL = V_BP + V_VIS + V_FP;

    reg [1:0] phase;            // 0 → 1 → 2 → 0。画素の中の何クロック目か
    assign tick = (phase == 2'd2);

    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin phase = 2'd0; lcd_clk = 1'b0; x = 10'd0; y = 10'd0; end

    always @(posedge clk)
        if (rst) begin
            phase   <= 2'd0;
            lcd_clk <= 1'b0;
            x       <= 10'd0;
            y       <= 10'd0;
        end else begin
            phase   <= tick ? 2'd0 : phase + 2'd1;
            lcd_clk <= (phase != 2'd2);          // phase 0 の間 0、phase 1・2 の間 1
            if (tick) begin
                if (x == H_TOTAL - 10'd1) begin
                    x <= 10'd0;
                    y <= (y == V_TOTAL - 10'd1) ? 10'd0 : y + 10'd1;
                end else
                    x <= x + 10'd1;
            end
        end

    assign de    = (x >= H_BP) && (x < H_BP + H_VIS) && (y >= V_BP) && (y < V_BP + V_VIS);
    assign hsync = (x >= H_BP + H_VIS);
    assign vsync = (y >= V_BP + V_VIS);
endmodule
