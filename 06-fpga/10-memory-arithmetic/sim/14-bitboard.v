// bitboard.v  64 ビットで盤を持ち、ずらしと AND・OR で 64 マスをまとめて計算する。
//   ビットの番号は 行 × 8 + 列 (a1 = 0、h1 = 7、a8 = 56、h8 = 63)。own が打つ側の石、opp が相手の石
//   出力: 石の数 (n_own・n_opp)、空きのマス (empty)、相手の石に隣り合う空きのマス (adj)、合法手 (legal) とその数 (n_legal)
module bitboard (
    input  wire [63:0] own,
    input  wire [63:0] opp,
    output wire [63:0] empty,
    output wire [63:0] adj,
    output wire [63:0] legal,
    output reg  [6:0]  n_own,
    output reg  [6:0]  n_opp,
    output reg  [6:0]  n_legal
);
    localparam [63:0] NOT_A = 64'hFEFE_FEFE_FEFE_FEFE;   // a の列 (0, 8, 16, …) を 0 にする
    localparam [63:0] NOT_H = 64'h7F7F_7F7F_7F7F_7F7F;   // h の列 (7, 15, 23, …) を 0 にする

    // 盤全体を方向 d に 1 マスずらす。列が 1 つ右へ進む向きは、はみ出して次の行の a へ回り込んだ石を NOT_A で消す
    function [63:0] shift(input [63:0] b, input [2:0] d);
        case (d)
            3'd0: shift = (b << 1) & NOT_A;     // 東 (列 + 1)
            3'd1: shift = (b >> 1) & NOT_H;     // 西 (列 − 1)
            3'd2: shift =  b << 8;              // 北 (行 + 1)。上へはみ出した石は 64 ビットの外へ落ちる
            3'd3: shift =  b >> 8;              // 南 (行 − 1)
            3'd4: shift = (b << 9) & NOT_A;     // 北東
            3'd5: shift = (b << 7) & NOT_H;     // 北西
            3'd6: shift = (b >> 7) & NOT_A;     // 南東
            default: shift = (b >> 9) & NOT_H;  // 南西
        endcase
    endfunction

    // 方向 d の合法手: 自分の石から d へ、相手の石が 1 つ以上続き、その先が空き
    function [63:0] legal_dir(input [63:0] o, input [63:0] p, input [63:0] e, input [2:0] d);
        reg [63:0] t;
        integer k;
        begin
            t = shift(o, d) & p;                   // 自分の石の隣にある相手の石
            for (k = 0; k < 5; k = k + 1)
                t = t | (shift(t, d) & p);         // 相手の石が続く限り伸ばす (間に挟めるのは最大 6 個)
            legal_dir = shift(t, d) & e;
        end
    endfunction

    function [6:0] popcount(input [63:0] b);
        integer k;
        begin
            popcount = 7'd0;
            for (k = 0; k < 64; k = k + 1)
                popcount = popcount + {6'd0, b[k]};
        end
    endfunction

    assign empty = ~(own | opp);
    assign adj = (shift(opp, 3'd0) | shift(opp, 3'd1) | shift(opp, 3'd2) | shift(opp, 3'd3) |
                  shift(opp, 3'd4) | shift(opp, 3'd5) | shift(opp, 3'd6) | shift(opp, 3'd7)) & empty;
    assign legal = legal_dir(own, opp, empty, 3'd0) | legal_dir(own, opp, empty, 3'd1) |
                   legal_dir(own, opp, empty, 3'd2) | legal_dir(own, opp, empty, 3'd3) |
                   legal_dir(own, opp, empty, 3'd4) | legal_dir(own, opp, empty, 3'd5) |
                   legal_dir(own, opp, empty, 3'd6) | legal_dir(own, opp, empty, 3'd7);

    always @(*) begin
        n_own   = popcount(own);
        n_opp   = popcount(opp);
        n_legal = popcount(legal);
    end
endmodule
