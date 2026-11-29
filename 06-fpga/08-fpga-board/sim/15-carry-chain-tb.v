// add8 に a と b の 65,536 通りを全部入れ、a + b と比べる。
// RTL でも、合成したネットリスト (ALU を使ったもの・-noalu のもの) でも同じテストベンチを使う
module tb_add8;
    reg  [7:0] a, b;
    wire [8:0] s;
    integer i, j, err, carries;

    add8 dut (.a(a), .b(b), .s(s));

    initial begin
        err = 0; carries = 0;
        for (i = 0; i < 256; i = i + 1)
            for (j = 0; j < 256; j = j + 1) begin
                a = i[7:0]; b = j[7:0];
                #1;
                if (s !== i + j) err = err + 1;
                if (s[8]) carries = carries + 1;
            end
        $display("65536 通りのうち s[8] = 1 が %0d 通り、食い違い %0d 件", carries, err);
        $finish;
    end
endmodule
