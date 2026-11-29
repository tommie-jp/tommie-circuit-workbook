// TMDS の符号器 (DVI 1.0 の 3.3.1 の手順)。8 ビットの色を 10 ビットにする。
// 1 と 0 の変わり目を減らす (XOR か XNOR で並べ直す) のと、1 と 0 の数をならす (反転して送る) の 2 段
module tmds_encoder (
    input            clk,
    input            rst,
    input            de,        // 1: 色を送る  0: 制御の記号を送る
    input      [1:0] ctrl,      // 制御 (青の通り道では {vsync, hsync})
    input      [7:0] d,
    output reg [9:0] q          // q[0] から先に送る
);
    function [3:0] ones8(input [7:0] v);
        integer k;
        begin
            ones8 = 4'd0;
            for (k = 0; k < 8; k = k + 1) ones8 = ones8 + {3'd0, v[k]};
        end
    endfunction

    // 1 段目: 変わり目を減らす
    wire [3:0] n1d = ones8(d);
    wire       use_xnor = (n1d > 4'd4) || (n1d == 4'd4 && !d[0]);
    wire [8:0] qm;
    assign qm[0] = d[0];
    genvar i;
    generate
        for (i = 1; i < 8; i = i + 1) begin : g_qm
            assign qm[i] = use_xnor ? ~(qm[i-1] ^ d[i]) : (qm[i-1] ^ d[i]);
        end
    endgenerate
    assign qm[8] = ~use_xnor;

    // 2 段目: これまでに送った 1 と 0 の差 (cnt) を見て、反転するかを決める
    wire [3:0]        n1q  = ones8(qm[7:0]);
    wire signed [5:0] diff = $signed({2'b00, n1q}) - $signed(6'd4);   // (1 の数 − 0 の数) ÷ 2
    reg  signed [5:0] cnt;

    always @(posedge clk)
        if (rst) begin
            q   <= 10'd0;
            cnt <= 6'sd0;
        end else if (!de) begin
            case (ctrl)
                2'b00:   q <= 10'b1101010100;
                2'b01:   q <= 10'b0010101011;
                2'b10:   q <= 10'b0101010100;
                default: q <= 10'b1010101011;
            endcase
            cnt <= 6'sd0;
        end else if (cnt == 6'sd0 || diff == 6'sd0) begin
            q   <= {~qm[8], qm[8], qm[8] ? qm[7:0] : ~qm[7:0]};
            cnt <= qm[8] ? cnt + 2 * diff : cnt - 2 * diff;
        end else if ((cnt > 0 && diff > 0) || (cnt < 0 && diff < 0)) begin
            q   <= {1'b1, qm[8], ~qm[7:0]};
            cnt <= cnt + (qm[8] ? 6'sd2 : 6'sd0) - 2 * diff;
        end else begin
            q   <= {1'b0, qm[8], qm[7:0]};
            cnt <= cnt - (qm[8] ? 6'sd0 : 6'sd2) + 2 * diff;
        end
endmodule
