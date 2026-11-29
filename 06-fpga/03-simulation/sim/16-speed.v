// speed_top.v  シミュレーションの速さを測るための回路 (3-16)
// 32 ビットのカウンタを N 個並べ、全部の XOR を 1 本の出力にまとめる (最適化で消されないように)
module speed_top #(
    parameter N = 1
) (
    input  wire        clk,
    input  wire        rst_n,
    output wire [31:0] out
);
    wire [31:0] q [0:N-1];
    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : g
            reg [31:0] cnt;
            always @(posedge clk) begin
                if (!rst_n) cnt <= 32'd0;
                else        cnt <= cnt + (2 * i + 1);   // カウンタごとに足す数を変える
            end
            assign q[i] = cnt;
        end
    endgenerate

    // 全部の XOR
    wire [31:0] x [0:N];
    assign x[0] = 32'd0;
    generate
        for (i = 0; i < N; i = i + 1) begin : gx
            assign x[i + 1] = x[i] ^ q[i];
        end
    endgenerate
    assign out = x[N];
endmodule
