// 入力の組み合わせを全部入れ、parity4・prime4〜prime8・eq4 の出力を、テストベンチで計算した答えと比べる。
// RTL (14-lut4-function.v) でも、合成したネットリスト (yosys の write_verilog) でも同じテストベンチを使う
module tb_lut4;
    reg  [7:0] n;
    wire       yp, y4, y5, y6, y7, y8, ye;

    parity4 u_p (.d(n[3:0]), .y(yp));
    prime4  u4  (.n(n[3:0]), .y(y4));
    prime5  u5  (.n(n[4:0]), .y(y5));
    prime6  u6  (.n(n[5:0]), .y(y6));
    prime7  u7  (.n(n[6:0]), .y(y7));
    prime8  u8  (.n(n),      .y(y8));
    eq4     u_e (.a(n[3:0]), .b(n[7:4]), .y(ye));

    function is_prime(input integer v);
        integer k;
        begin
            is_prime = (v >= 2);
            for (k = 2; k * k <= v; k = k + 1)
                if (v % k == 0) is_prime = 0;
        end
    endfunction

    integer i, err, ones4, primes8;
    initial begin
        err = 0; ones4 = 0; primes8 = 0;
        for (i = 0; i < 256; i = i + 1) begin
            n = i[7:0];
            #1;
            if (i < 16) begin
                if (yp !== ^n[3:0])          err = err + 1;
                if (y4 !== is_prime(i))      err = err + 1;
                if (yp) ones4 = ones4 + 1;
            end
            if (i < 32  && y5 !== is_prime(i)) err = err + 1;
            if (i < 64  && y6 !== is_prime(i)) err = err + 1;
            if (i < 128 && y7 !== is_prime(i)) err = err + 1;
            if (y8 !== is_prime(i)) err = err + 1;
            if (y8) primes8 = primes8 + 1;
            if (ye !== (n[3:0] == n[7:4])) err = err + 1;
        end
        $display("parity4: 16 通りのうち 1 が %0d 通り", ones4);
        $display("prime8 : 256 通りのうち素数 %0d 個", primes8);
        $display("食い違い %0d 件", err);
        $finish;
    end
endmodule
