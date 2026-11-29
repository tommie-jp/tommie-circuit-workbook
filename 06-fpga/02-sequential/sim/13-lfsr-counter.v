// counter.v — 2-13 の 8 ビット LFSR を、soft-fpga の examples/01-counter の counter.v に差し替える形 (4-3)
// モジュール名とポート (clk rst count[7:0]) を元のカウンタと同じにし、1 つのファイルで閉じる
module counter (
    input        clk,
    input        rst,
    output [7:0] count
);
    reg  [7:0] r;
    wire       fb = ^(r & 8'b1011_1000);    // x^8 + x^6 + x^5 + x^4 + 1

    assign count = r;

    always @(posedge clk)
        if (rst) r <= 8'd1;
        else     r <= {r[6:0], fb};
endmodule
