`timescale 1ns/1ps
// pulse_sync.v  クロック A の 1 クロックのパルスを、クロック B の 1 クロックのパルスにして渡す (トグル式)
// A の側でパルスのたびに反転する 1 ビット (tog_a) を作り、B の側はその「レベル」を 2 段で受ける。
// B の側で 2 段目と 3 段目が違えば、A でパルスが 1 つあった。
module pulse_sync (
    input  wire clk_a,
    input  wire pulse_a,      // A の 1 クロックのパルス
    input  wire clk_b,
    output wire pulse_b       // B の 1 クロックのパルス
);
    reg       tog_a;          // A の側: パルスのたびに反転
    reg [2:0] s_b;            // B の側: 2 段で受け、3 段目で前の値を覚える

    initial begin
        tog_a = 1'b0;
        s_b   = 3'b000;
    end

    always @(posedge clk_a)
        if (pulse_a) tog_a <= ~tog_a;

    always @(posedge clk_b)
        s_b <= {s_b[1:0], tog_a};

    assign pulse_b = s_b[2] ^ s_b[1];
endmodule

// naive_sync.v  比べるための悪い例: パルスをそのまま 2 段で受け、立ち上がりを見る
module naive_sync (
    input  wire pulse_a,      // A の 1 クロックのパルス (A のクロックとだけ揃っている)
    input  wire clk_b,
    output wire pulse_b
);
    reg [2:0] s_b;

    initial s_b = 3'b000;

    always @(posedge clk_b)
        s_b <= {s_b[1:0], pulse_a};

    assign pulse_b = s_b[1] & ~s_b[2];
endmodule
