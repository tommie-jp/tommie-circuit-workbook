// 15-carry-chain-add8.v — 8 ビットの足し算。合成すると ALU が 8 個、桁上げの鎖でつながる
module add8 (
    input  wire [7:0] a,
    input  wire [7:0] b,
    output wire [8:0] s          // s[8] が最上位の桁上げ
);
    assign s = a + b;
endmodule
