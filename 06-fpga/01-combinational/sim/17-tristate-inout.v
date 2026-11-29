// tri_bus.v  3 ステートのバッファ 2 つで、1 本の線 bus を分け合う
module tri_bus (
    input  wire oe0,
    input  wire a0,
    input  wire oe1,
    input  wire a1,
    output wire bus
);
    assign bus = oe0 ? a0 : 1'bz;   // oe0 が 0 なら線を放す (Z)
    assign bus = oe1 ? a1 : 1'bz;   // 同じ線に 2 つ目の駆動
endmodule

// bidir.v  双方向のピン。oe が 1 なら dout を出し、0 なら放して外の値を din に読む
module bidir (
    inout  wire pad,
    input  wire oe,
    input  wire dout,
    output wire din
);
    assign pad = oe ? dout : 1'bz;
    assign din = pad;
endmodule
