// barrel_shl.v  8 ビットの左シフト。1・2・4 ビットずらす段を 3 つ重ねる
module barrel_shl (
    input  wire [7:0] din,
    input  wire [2:0] sh,
    output wire [7:0] dout
);
    wire [7:0] s1 = sh[0] ? {din[6:0], 1'b0}  : din;   // 段 1: 1 ビット
    wire [7:0] s2 = sh[1] ? {s1[5:0],  2'b00} : s1;    // 段 2: 2 ビット
    assign dout   = sh[2] ? {s2[3:0],  4'h0}  : s2;    // 段 3: 4 ビット
endmodule

// barrel_rol.v  8 ビットの左回転。押し出したビットを右から戻す
module barrel_rol (
    input  wire [7:0] din,
    input  wire [2:0] sh,
    output wire [7:0] dout
);
    wire [7:0] s1 = sh[0] ? {din[6:0], din[7]}   : din;
    wire [7:0] s2 = sh[1] ? {s1[5:0],  s1[7:6]}  : s1;
    assign dout   = sh[2] ? {s2[3:0],  s2[7:4]}  : s2;
endmodule

// shl_op.v  同じ左シフトを演算子 << で書く
module shl_op (
    input  wire [7:0] din,
    input  wire [2:0] sh,
    output wire [7:0] dout
);
    assign dout = din << sh;
endmodule

// shl_case.v  比べるための書き方。ずらす量ごとに 8 通りを case で選ぶ (8 入力のマルチプレクサが 8 本)
module shl_case (
    input  wire [7:0] din,
    input  wire [2:0] sh,
    output reg  [7:0] dout
);
    always @(*) begin
        case (sh)
            3'd0:    dout = din;
            3'd1:    dout = {din[6:0], 1'b0};
            3'd2:    dout = {din[5:0], 2'b0};
            3'd3:    dout = {din[4:0], 3'b0};
            3'd4:    dout = {din[3:0], 4'b0};
            3'd5:    dout = {din[2:0], 5'b0};
            3'd6:    dout = {din[1:0], 6'b0};
            default: dout = {din[0],   7'b0};
        endcase
    end
endmodule

// barrel_cmp.v  3 通りの左シフトと左回転を並べる
module barrel_cmp (
    input  wire [7:0] din,
    input  wire [2:0] sh,
    output wire [7:0] shl,
    output wire [7:0] rol,
    output wire       same
);
    wire [7:0] shl_o;
    wire [7:0] shl_c;
    barrel_shl u_shl (.din(din), .sh(sh), .dout(shl));
    barrel_rol u_rol (.din(din), .sh(sh), .dout(rol));
    shl_op     u_op  (.din(din), .sh(sh), .dout(shl_o));
    shl_case   u_cs  (.din(din), .sh(sh), .dout(shl_c));
    assign same = (shl == shl_o) && (shl == shl_c);
endmodule
