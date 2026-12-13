// fa_top.v  1-6 の全加算器を Tang Nano のピンにつなぐ最上位 (20K と 9K で同じ)
// スイッチ 3 つ (押すと 0) を a・b・cin に、ボードの LED 2 つ (0 で点く) を sum・cout にする
module fa_top (
    input  wire [2:0] sw_n,    // sw_n[0] = a、sw_n[1] = b、sw_n[2] = cin。0 で入
    output wire [1:0] led_n    // led_n[0] = sum、led_n[1] = cout。0 で点灯
);
    wire a   = ~sw_n[0];
    wire b   = ~sw_n[1];
    wire cin = ~sw_n[2];
    wire sum;
    wire cout;
    full_adder u_fa (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));
    assign led_n = ~{cout, sum};
endmodule

// full_adder.v  1-6 と同じ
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

// half_adder.v  1-6 と同じ
module half_adder (
    input  wire a,
    input  wire b,
    output wire sum,
    output wire carry
);
    assign sum   = a ^ b;
    assign carry = a & b;
endmodule
