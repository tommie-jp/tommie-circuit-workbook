// dec_counter.v  3-8 の 10 進カウンタに、形式検証の性質を足した (3-15)
// シミュレーションと合成では FORMAL が無いので、性質の行は読まれない
module dec_counter (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    output reg  [3:0] q
);
    always @(posedge clk) begin
        if (!rst_n) q <= 4'd0;
        else if (en) begin
            if (q == 4'd9) q <= 4'd0;
            else           q <= q + 4'd1;
        end
    end

`ifdef FORMAL
    // 性質: どの時刻でも成り立つべきこと
    always @* begin
`ifndef ONLY_NOT12
        assert (q <= 4'd9);          // 性質 A: 9 を超えない
`endif
`ifdef WITH_NOT12
        assert (q != 4'd12);         // 性質 B: 12 にならない
`endif
    end
`endif
endmodule
