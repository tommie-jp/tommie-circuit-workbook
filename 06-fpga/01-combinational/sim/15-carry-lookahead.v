// half_adder.v (1-6 と同じ)
module half_adder (
    input  wire a,
    input  wire b,
    output wire sum,
    output wire carry
);
    assign sum   = a ^ b;
    assign carry = a & b;
endmodule

// full_adder.v (1-6 と同じ)
module full_adder (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);
    wire s1, c1, c2;
    half_adder u_ha1 (.a(a),  .b(b),   .sum(s1),  .carry(c1));
    half_adder u_ha2 (.a(s1), .b(cin), .sum(sum), .carry(c2));
    assign cout = c1 | c2;
endmodule

// ripple_n.v  全加算器を N 個並べたリップルの加算器 (1-12 の g_ripple と同じ形)
module ripple_n #(
    parameter N = 16
) (
    input  wire [N-1:0] a,
    input  wire [N-1:0] b,
    input  wire         cin,
    output wire [N-1:0] sum,
    output wire         cout
);
    wire [N:0] c;
    assign c[0] = cin;
    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : g_fa
            full_adder u_fa (.a(a[i]), .b(b[i]), .cin(c[i]), .sum(sum[i]), .cout(c[i+1]));
        end
    endgenerate
    assign cout = c[N];
endmodule

// cla4.v  4 ビットの桁上げ先見。桁上げを下の桁の答えを待たずに g と p から直に作る
module cla4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       gg,    // この 4 ビットが桁上げを生む
    output wire       pg     // この 4 ビットが cin を素通しする
);
    wire [3:0] g = a & b;    // 生成 (generate): 両方 1 なら必ず桁上げ
    wire [3:0] p = a ^ b;    // 伝搬 (propagate): どちらか 1 なら cin を通す
    wire c1 = g[0] | (p[0] & cin);
    wire c2 = g[1] | (p[1] & g[0]) | (p[1] & p[0] & cin);
    wire c3 = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & cin);
    assign gg  = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0]);
    assign pg  = &p;
    assign sum = p ^ {c3, c2, c1, cin};
endmodule

// cla16.v  cla4 を 4 つ並べ、ブロックの桁上げも先見の回路で作る (2 段の桁上げ先見)
module cla16 (
    input  wire [15:0] a,
    input  wire [15:0] b,
    input  wire        cin,
    output wire [15:0] sum,
    output wire        cout
);
    wire [3:0] gg;
    wire [3:0] pg;
    wire [4:0] c;            // c[k] はブロック k への桁上げ (c[4] が cout)
    assign c[0] = cin;
    assign c[1] = gg[0] | (pg[0] & c[0]);
    assign c[2] = gg[1] | (pg[1] & gg[0]) | (pg[1] & pg[0] & c[0]);
    assign c[3] = gg[2] | (pg[2] & gg[1]) | (pg[2] & pg[1] & gg[0]) | (pg[2] & pg[1] & pg[0] & c[0]);
    assign c[4] = gg[3] | (pg[3] & gg[2]) | (pg[3] & pg[2] & gg[1]) | (pg[3] & pg[2] & pg[1] & gg[0])
                | (pg[3] & pg[2] & pg[1] & pg[0] & c[0]);
    genvar k;
    generate
        for (k = 0; k < 4; k = k + 1) begin : g_blk
            cla4 u_cla (.a(a[4*k+3:4*k]), .b(b[4*k+3:4*k]), .cin(c[k]),
                        .sum(sum[4*k+3:4*k]), .gg(gg[k]), .pg(pg[k]));
        end
    endgenerate
    assign cout = c[4];
endmodule

// adder16_cmp.v  リップルと桁上げ先見の 16 ビットを並べて答えを比べる
module adder16_cmp (
    input  wire [15:0] a,
    input  wire [15:0] b,
    input  wire        cin,
    output wire [15:0] sum,
    output wire        cout,
    output wire        same
);
    wire [15:0] sum_r;
    wire        cout_r;
    ripple_n #(.N(16)) u_r (.a(a), .b(b), .cin(cin), .sum(sum_r), .cout(cout_r));
    cla16              u_c (.a(a), .b(b), .cin(cin), .sum(sum),   .cout(cout));
    assign same = ({cout, sum} == {cout_r, sum_r});
endmodule
