// gray_counter.v — 2-14 グレイコードのカウンタ
// 2 進のカウンタ b と並べて、グレイの値 g もレジスタに持つ。g は b と同じ立ち上がりで変わる
/* verilator lint_off DECLFILENAME */
module gray_counter #(
    parameter W = 4
) (
    input          clk,
    input          rst,
    output [W-1:0] bin,
    output [W-1:0] gray
);
    reg  [W-1:0] b;
    reg  [W-1:0] g;
    wire [W-1:0] b_next = b + 1'b1;

    assign bin  = b;
    assign gray = g;

    always @(posedge clk)
        if (rst) begin
            b <= {W{1'b0}};
            g <= {W{1'b0}};
        end else begin
            b <= b_next;
            g <= b_next ^ (b_next >> 1);    // 2 進 → グレイ (図1)
        end
endmodule

// グレイ → 2 進 (読む側)。上のビットから XOR を積み重ねる
module gray2bin #(
    parameter W = 4
) (
    input  [W-1:0] g,
    output [W-1:0] b
);
    genvar i;
    assign b[W-1] = g[W-1];
    generate
        for (i = W - 2; i >= 0; i = i - 1) begin : g_xor
            assign b[i] = b[i + 1] ^ g[i];
        end
    endgenerate
endmodule
