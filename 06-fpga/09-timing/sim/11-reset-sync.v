`timescale 1ns/1ps
// rst_sync.v  非同期のリセットを、かけるときはすぐ、解くときはクロックに合わせて解く
module rst_sync (
    input  wire clk,
    input  wire arst_n,       // 外から来るリセット (0 でかける。クロックと無関係)
    output wire rst_n         // 中の回路へ配るリセット
);
    reg r1, r2;

    initial begin
        r1 = 1'b0;
        r2 = 1'b0;
    end

    always @(posedge clk or negedge arst_n)
        if (!arst_n) begin
            r1 <= 1'b0;       // かけるのは即座 (クロックを待たない)
            r2 <= 1'b0;
        end else begin
            r1 <= 1'b1;       // 解くのは 2 段を通して、立ち上がりの直後
            r2 <= r1;
        end

    assign rst_n = r2;
endmodule

// ring4.v  1 が 1 つだけ回るリング (ワンホット)。リセットで 0001
// 配線の遅れを真似るため、FF ごとにリセットの線を分けた (合成では 4 本とも同じ線につなぐ)
module ring4 (
    input  wire       clk,
    input  wire       en,     // 1 のクロックだけ 1 歩進む (2-5 のクロックイネーブル)
    input  wire [3:0] rst_n,  // FF ごとのリセット (0 でかける)
    output wire [3:0] q
);
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : g_ff
            localparam [0:0] INIT = (i == 0) ? 1'b1 : 1'b0;   // リセットの値 0001
            reg b;
            initial b = INIT;
            always @(posedge clk or negedge rst_n[i])
                if (!rst_n[i]) b <= INIT;
                else if (en)   b <= q[(i + 3) % 4];            // 1 つ下の桁から受ける
            assign q[i] = b;
        end
    endgenerate
endmodule
