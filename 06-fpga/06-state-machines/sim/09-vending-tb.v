// でたらめな投入 20 万クロックで、お金の出入りが合うか・おつりの枚数が最少かを調べる
module tb_vending;
    reg clk = 1'b0, rst = 1'b1;
    reg c10 = 0, c50 = 0, c100 = 0, cancel = 0;
    wire accept, vend, out50, out10;
    wire [4:0] amount;
    wire [1:0] state;

    vending dut (.clk(clk), .rst(rst), .c10(c10), .c50(c50), .c100(c100), .cancel(cancel),
                 .accept(accept), .vend(vend), .out50(out50), .out10(out10),
                 .amount(amount), .state(state));

    always #5 clk = ~clk;

    integer cyc, r, paid, n_vend, n50, n10, bad, cnt10, cnt50, n_cancel, max_amt, lost;
    integer vend_amt;

    initial begin
        paid = 0; n_vend = 0; n50 = 0; n10 = 0; bad = 0; cnt10 = 0; cnt50 = 0;
        n_cancel = 0; max_amt = 0; lost = 0;
        repeat (2) @(posedge clk);
        #1 rst = 1'b0;
        for (cyc = 0; cyc < 200000; cyc = cyc + 1) begin
            r = $random & 15;
            c10 = 0; c50 = 0; c100 = 0; cancel = 0;
            if      (r == 0) c10 = 1;
            else if (r == 1) c50 = 1;
            else if (r == 2) c100 = 1;
            else if (r == 3 && ($random & 7) == 0) cancel = 1;
            #2;
            // 投入口が閉じているときに入れた硬貨は数えない (機械が受け付けない)
            if (accept) paid = paid + (c10 ? 10 : 0) + (c50 ? 50 : 0) + (c100 ? 100 : 0);
            else if (c10 | c50 | c100) lost = lost + 1;
            if (cancel && accept) n_cancel = n_cancel + 1;
            if (vend) begin
                n_vend = n_vend + 1;
                if (amount < 15) bad = bad + 1;      // 足りないのに出した
                cnt10 = 0; cnt50 = 0;
            end
            if (out50) begin n50 = n50 + 1; cnt50 = cnt50 + 1; end
            if (out10) begin n10 = n10 + 1; cnt10 = cnt10 + 1; if (cnt10 > 4) bad = bad + 1; end
            if (state == 0 && cnt10 + cnt50 > 0) begin cnt10 = 0; cnt50 = 0; end
            if (amount > max_amt) max_amt = amount;
            @(posedge clk);
            #1;
        end
        $display("clocks %0d, paid %0d yen, vends %0d, change 50x%0d 10x%0d, left %0d yen",
                 cyc, paid, n_vend, n50, n10, amount * 10);
        $display("cancels %0d, coins refused while closed %0d, max amount %0d yen",
                 n_cancel, lost, max_amt * 10);
        $display("paid - (150*vends + change + left) = %0d, rule errors %0d",
                 paid - (150 * n_vend + 50 * n50 + 10 * n10 + amount * 10), bad);
        if (paid == 150 * n_vend + 50 * n50 + 10 * n10 + amount * 10 && bad == 0)
            $display("PASS"); else $display("FAIL");
        $finish;
    end
endmodule
