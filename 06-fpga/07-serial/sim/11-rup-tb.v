`timescale 1ns / 1ps
// 端末 (AD3 の Protocol の代わり) から RUP の行を 4800 bps で送り、rup_top の応答を読んで 1 行ずつ書き出す。
// 最初の PI の行と応答の変わり目を edge の行に書く
module tb_rup;
    localparam real BIT_NS = 208000.0;
    reg clk;
    initial begin
        clk = 1'b0;
        forever #6500 clk = ~clk;              // 13 us
    end
    reg  rst, line;
    wire txd, smp, led;
    wire [2:0] mo_col, mo_row;
    rup_top dut (.clk(clk), .rst(rst), .rxd(line), .txd(txd), .smp(smp), .led(led), .mo_col(mo_col), .mo_row(mo_row));

    task automatic send(input [7:0] b);
        integer k;
        begin
            line = 1'b0; #(BIT_NS);
            for (k = 0; k < 8; k = k + 1) begin line = b[k]; #(BIT_NS); end
            line = 1'b1; #(BIT_NS);
        end
    endtask
    // 字列を送る (最大 80 字)。\r と \n はそのまま
    task automatic sends(input [80*8-1:0] s, input integer len);
        integer j;
        begin
            for (j = len - 1; j >= 0; j = j - 1) send(s[j*8 +: 8]);
        end
    endtask

    // 応答を読む
    reg [7:0] rx;
    integer   b;
    reg [8*40-1:0] got;
    initial begin
        got = 0;
        #1000;
        forever begin
            @(negedge txd);
            #(BIT_NS * 1.5);
            for (b = 0; b < 8; b = b + 1) begin rx[b] = txd; #(BIT_NS); end
            if (rx == 8'h0A) begin $display("    応答: %0s\\r\\n", got); got = 0; end
            else if (rx != 8'h0D) got = {got[8*39-1:0], rx};
        end
    end

    // 最初の行 (PI) の変わり目
    reg rec = 1'b0;
    realtime t0;
    always @(line or txd) if (rec) $display("  edge %9.1f us  rxd=%b txd=%b", ($realtime - t0) / 1000.0, line, txd);

    task automatic case_(input [80*8-1:0] s, input integer len, input [8*24-1:0] what);
        begin
            $display("送る: %0s", what);
            sends(s, len);
            #(100 * BIT_NS);
        end
    endtask

    initial begin
        line = 1'b1; rst = 1'b1;
        #26000 rst = 1'b0;
        #(5 * BIT_NS);
        t0 = $realtime; rec = 1'b1;
        case_("PI\r\n", 4, "PI\\r\\n");
        rec = 1'b0;
        case_("VE\r\n", 4, "VE\\r\\n");
        case_("MOd3\r\n", 6, "MOd3\\r\\n");
        $display("    mo_col = %0d (d)、mo_row = %0d (3)、led = %b", mo_col, mo_row, led);
        case_("MOz9\r\n", 6, "MOz9\\r\\n");
        case_("pi\r\n", 4, "pi\\r\\n");
        case_("PI\n", 3, "PI\\n");
        case_("AA\r\n", 4, "AA\\r\\n");
        case_("\r\n", 2, "\\r\\n (空行)");
        case_("SB\r\n", 4, "SB\\r\\n");
        case_("PIPI\r\n", 6, "PIPI\\r\\n");
        case_("PINGO\r\n", 7, "PINGO\\r\\n");
        $display("送る: BO + 64 字 + \\r\\n");
        sends("BO", 2);
        repeat (64) send("0");
        sends("\r\n", 2);
        #(100 * BIT_NS);
        $display("送る: P、150 ms 待って I\\r\\n");
        send("P");
        #150000000;
        sends("I\r\n", 3);
        #(100 * BIT_NS);
        case_("PI\r\n", 4, "PI\\r\\n");
        $finish;
    end
endmodule
