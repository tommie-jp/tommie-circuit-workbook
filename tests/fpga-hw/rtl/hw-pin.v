// 出力のピンを、同じピンから読み戻す。線をつながずに、出力の回路を通った 0 と 1 を見るため。
// ピンの番号が正しいか、電圧や立ち上がりの速さが正しいかは分からない (AD3 で見る)
module hw_pin (
    input      clk,
    input      d,
    inout      pad,
    output reg q            // d が変わってから 2 クロック後に変わる
);
    wire seen;
`ifdef SYNTHESIS
    IOBUF u_io (.I(d), .OEN(1'b0), .IO(pad), .O(seen));
`else
    assign pad  = d;
    assign seen = pad;
`endif
    reg meta;
    always @(posedge clk) {q, meta} <= {meta, seen};
endmodule
