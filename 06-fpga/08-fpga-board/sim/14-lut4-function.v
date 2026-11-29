// 14-lut4-function.v — LUT 1 個に入る関数と、入らない関数
// parity4 : 4 入力の XOR (1 の数が奇数なら 1)。ゲートなら XOR 3 個
// prime   : N ビットの数 n が素数なら 1。N = 4 なら 2・3・5・7・11・13 で 1
module parity4 (
    input  wire [3:0] d,
    output wire       y
);
    assign y = d[0] ^ d[1] ^ d[2] ^ d[3];
endmodule

module prime #(
    parameter N = 4                    // 入力のビット数 (1〜8)
) (
    input  wire [N-1:0] n,
    output wire         y
);
    // ビット i が 1 なら i は素数 (0〜255)。表を引くだけの回路
    localparam [255:0] PRIMES =
        256'h8028228800800a28028208820a00a08800228a20208828828208a20a08a28ac;
    wire [7:0] i = {{(8 - N){1'b0}}, n};
    assign y = PRIMES[i];
endmodule

// 合成で数を比べるための包み (N を 4〜8 にして prime を 1 つずつ置く)
module prime4 (input wire [3:0] n, output wire y);  prime #(.N(4)) u (.n(n), .y(y));  endmodule
module prime5 (input wire [4:0] n, output wire y);  prime #(.N(5)) u (.n(n), .y(y));  endmodule
module prime6 (input wire [5:0] n, output wire y);  prime #(.N(6)) u (.n(n), .y(y));  endmodule
module prime7 (input wire [6:0] n, output wire y);  prime #(.N(7)) u (.n(n), .y(y));  endmodule
module prime8 (input wire [7:0] n, output wire y);  prime #(.N(8)) u (.n(n), .y(y));  endmodule

// 規則のある 8 入力の関数との比べ: 4 ビットの a と b が等しいか
module eq4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    output wire       y
);
    assign y = (a == b);
endmodule
