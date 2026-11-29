// cordic.v  CORDIC の回転で cos と sin を出す。1 クロックに 1 段、14 段。
//   角度 angle はラジアンの Q2.14 (16384 = 1.0 rad)、範囲は −π/2〜+π/2 (−25736〜+25736)
//   出力 cos・sin は Q1.14 (16384 = 1.0)
module cordic (
    input  wire               clk,
    input  wire               rst,
    input  wire               start,     // 1 クロックだけ 1。そのとき angle を取り込む
    input  wire signed [15:0] angle,
    output reg  signed [15:0] cos_o,     // done のときに正しい
    output reg  signed [15:0] sin_o,
    output reg                busy,
    output reg                done,
    output wire               dir,       // いまの段で回す向き (1 = 時計回り。z が負)
    output reg         [3:0]  i          // いまの段の番号
);
    localparam signed [16:0] K = 17'sd9949;   // 1 / (14 段の伸び 1.6468) = 0.60725 を前もって掛けておく

    // atan(2^-i) を Q2.14 で
    function signed [16:0] atan_t(input [3:0] k);
        case (k)
            4'd0: atan_t = 17'sd12868;  4'd1: atan_t = 17'sd7596;  4'd2:  atan_t = 17'sd4014;
            4'd3: atan_t = 17'sd2037;   4'd4: atan_t = 17'sd1023;  4'd5:  atan_t = 17'sd512;
            4'd6: atan_t = 17'sd256;    4'd7: atan_t = 17'sd128;   4'd8:  atan_t = 17'sd64;
            4'd9: atan_t = 17'sd32;     4'd10: atan_t = 17'sd16;   4'd11: atan_t = 17'sd8;
            4'd12: atan_t = 17'sd4;     default: atan_t = 17'sd2;
        endcase
    endfunction

    reg signed [16:0] x, y, z;         // 1 ビット多く持ち、途中のあふれを防ぐ
    assign dir = z[16];
    wire signed [16:0] xs = x >>> i;   // 2^-i を掛ける = i ビット右へずらす
    wire signed [16:0] ys = y >>> i;
    wire signed [16:0] xn = dir ? x + ys : x - ys;            // z ≥ 0 なら反時計回り、z < 0 なら時計回りに回す
    wire signed [16:0] yn = dir ? y - xs : y + xs;
    wire signed [16:0] zn = dir ? z + atan_t(i) : z - atan_t(i);  // 回した角度を z から引いて、残りの角度にする

    always @(posedge clk) begin
        done <= 1'b0;
        if (rst) begin
            x <= 17'sd0; y <= 17'sd0; z <= 17'sd0; i <= 4'd0;
            busy <= 1'b0; cos_o <= 16'sd0; sin_o <= 16'sd0;
        end else if (start && !busy) begin
            x <= K; y <= 17'sd0; z <= {angle[15], angle}; i <= 4'd0; busy <= 1'b1;
        end else if (busy) begin
            x <= xn;  y <= yn;  z <= zn;
            i <= i + 4'd1;
            if (i == 4'd13) begin                  // 14 段目を回し終えた値を出す
                busy  <= 1'b0;
                done  <= 1'b1;
                cos_o <= xn[15:0];
                sin_o <= yn[15:0];
            end
        end
    end
endmodule
