// adder4.v  CI で試す回路。1-7 の 4 ビットのリップル加算器を 1 ファイルにまとめたもの
module adder4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
    wire [4:0] c /* verilator split_var */;   // 桁上げ。split_var は 1 ビットずつ別の線として扱わせる
    assign c[0] = cin;
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : g_fa
            assign sum[i]  = a[i] ^ b[i] ^ c[i];
            assign c[i+1]  = (a[i] & b[i]) | (c[i] & (a[i] ^ b[i]));
        end
    endgenerate
    assign cout = c[4];
endmodule
