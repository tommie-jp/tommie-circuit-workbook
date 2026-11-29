// seg7x2.v  1-8 のデコーダを function と localparam で書き直し、2 桁ぶん呼ぶ
module seg7x2 (
    input  wire [7:0] v,
    output wire [6:0] seg_hi,   // 上の 4 ビットの桁
    output wire [6:0] seg_lo    // 下の 4 ビットの桁
);
    // セグメント 1 本ずつのビット。{g, f, e, d, c, b, a} の並び、1 で点灯 (1-8 と同じ)
    localparam [6:0] SA = 7'b0000001;
    localparam [6:0] SB = 7'b0000010;
    localparam [6:0] SC = 7'b0000100;
    localparam [6:0] SD = 7'b0001000;
    localparam [6:0] SE = 7'b0010000;
    localparam [6:0] SF = 7'b0100000;
    localparam [6:0] SG = 7'b1000000;

    // 4 ビットの数を、点けるセグメントの OR に直す
    function [6:0] seg7;
        input [3:0] d;
        begin
            case (d)
                4'h0:    seg7 = SA | SB | SC | SD | SE | SF;
                4'h1:    seg7 = SB | SC;
                4'h2:    seg7 = SA | SB | SD | SE | SG;
                4'h3:    seg7 = SA | SB | SC | SD | SG;
                4'h4:    seg7 = SB | SC | SF | SG;
                4'h5:    seg7 = SA | SC | SD | SF | SG;
                4'h6:    seg7 = SA | SC | SD | SE | SF | SG;
                4'h7:    seg7 = SA | SB | SC;
                4'h8:    seg7 = SA | SB | SC | SD | SE | SF | SG;
                4'h9:    seg7 = SA | SB | SC | SD | SF | SG;
                4'hA:    seg7 = SA | SB | SC | SE | SF | SG;
                4'hB:    seg7 = SC | SD | SE | SF | SG;
                4'hC:    seg7 = SA | SD | SE | SF;
                4'hD:    seg7 = SB | SC | SD | SE | SG;
                4'hE:    seg7 = SA | SD | SE | SF | SG;
                default: seg7 = SA | SE | SF | SG;   // 4'hF
            endcase
        end
    endfunction

    assign seg_hi = seg7(v[7:4]);
    assign seg_lo = seg7(v[3:0]);
endmodule

// pri_n.v  1-10 のプライオリティエンコーダを、幅 N の function に書き直す
module pri_n #(
    parameter N = 8
) (
    input  wire [N-1:0]          req,
    output wire [clog2(N)-1:0]   code,
    output wire                  valid
);
    // n 個を区別するのに要るビット数 (定数の function。エラボレーションのときに計算する)
    function integer clog2;
        input integer n;
        integer k;
        begin
            clog2 = 0;
            for (k = n - 1; k > 0; k = k >> 1) clog2 = clog2 + 1;
        end
    endfunction

    localparam W = clog2(N);   // N = 8 なら 3

    // 下から順に見て、1 のビットの番号で上書きする。最後に残るのが、番号のいちばん大きい 1
    function [W:0] prio;       // {valid, code}
        input [N-1:0] r;
        integer i;
        begin
            prio = {(W + 1){1'b0}};
            for (i = 0; i < N; i = i + 1)
                if (r[i]) prio = {1'b1, i[W-1:0]};
        end
    endfunction

    assign {valid, code} = prio(req);
endmodule

// seg7_decoder.v  1-8 と同じ (比べるため)
module seg7_decoder (
    input  wire [3:0] d,
    output reg  [6:0] seg
);
    always @(*) begin
        case (d)
            4'h0:    seg = 7'b0111111;
            4'h1:    seg = 7'b0000110;
            4'h2:    seg = 7'b1011011;
            4'h3:    seg = 7'b1001111;
            4'h4:    seg = 7'b1100110;
            4'h5:    seg = 7'b1101101;
            4'h6:    seg = 7'b1111101;
            4'h7:    seg = 7'b0000111;
            4'h8:    seg = 7'b1111111;
            4'h9:    seg = 7'b1101111;
            4'hA:    seg = 7'b1110111;
            4'hB:    seg = 7'b1111100;
            4'hC:    seg = 7'b0111001;
            4'hD:    seg = 7'b1011110;
            4'hE:    seg = 7'b1111001;
            4'hF:    seg = 7'b1110001;
            default: seg = 7'b0000000;
        endcase
    end
endmodule

// pri_casez.v  1-10 と同じ (比べるため)
module pri_casez (
    input  wire [3:0] req,
    output reg  [1:0] code,
    output reg        valid
);
    always @(*) begin
        casez (req)
            4'b1???: begin code = 2'd3; valid = 1'b1; end
            4'b01??: begin code = 2'd2; valid = 1'b1; end
            4'b001?: begin code = 2'd1; valid = 1'b1; end
            4'b0001: begin code = 2'd0; valid = 1'b1; end
            default: begin code = 2'd0; valid = 1'b0; end
        endcase
    end
endmodule

// fn_cmp.v  書き直した物と元の物を並べる
module fn_cmp (
    input  wire [7:0] v,
    output wire [6:0] seg_hi,
    output wire [6:0] seg_lo,
    output wire       same_seg,  // seg7x2 と 1-8 のデコーダ 2 つが一致
    output wire [2:0] code8,     // pri_n #(8) に v を入れた答え
    output wire       valid8,
    output wire       same_pri4  // pri_n #(4) と 1-10 の pri_casez が一致 (v の下 4 ビット)
);
    wire [6:0] hi_old;
    wire [6:0] lo_old;
    wire [1:0] code4;
    wire       valid4;
    wire [1:0] code4_old;
    wire       valid4_old;
    seg7x2       u_new (.v(v), .seg_hi(seg_hi), .seg_lo(seg_lo));
    seg7_decoder u_hi  (.d(v[7:4]), .seg(hi_old));
    seg7_decoder u_lo  (.d(v[3:0]), .seg(lo_old));
    pri_n #(.N(8)) u_p8 (.req(v), .code(code8), .valid(valid8));
    pri_n #(.N(4)) u_p4 (.req(v[3:0]), .code(code4), .valid(valid4));
    pri_casez    u_pc  (.req(v[3:0]), .code(code4_old), .valid(valid4_old));
    assign same_seg  = (seg_hi == hi_old) && (seg_lo == lo_old);
    assign same_pri4 = ({valid4, code4} == {valid4_old, code4_old});
endmodule
