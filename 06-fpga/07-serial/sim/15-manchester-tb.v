`timescale 1ns / 1ps
// 送り手 (AD3 の Patterns の代わり) が 1 ビットを 208 us × SKEW の長さでマンチェスタ符号を送り、
// manch_echo_top が受けた字と送り返した字を数える。送り返した字は、もう 1 つの manch_rx で読む。
// 比べのため、同じずれの UART (8N1) を 7-2 の uart_rx で受けた場合も数える
module tb_manch;
    parameter real SKEW = 1.0;
    localparam real BIT_NS = 208000.0;

    reg clk;
    initial begin
        clk = 1'b0;
        forever #6500 clk = ~clk;              // 13 us
    end
    reg  rst, line, uline;
    wire txd, led;
    manch_echo_top dut (.clk(clk), .rst(rst), .rxd(line), .txd(txd), .led(led));

    // 送り返しを読む受け手と、UART の受け手
    wire [7:0] ed, ud;
    wire ev, ee, uv, ufe, usmp;
    manch_rx #(.H(8)) u_back (.clk(clk), .rst(rst), .line_in(txd), .data(ed), .valid(ev), .err(ee));
    uart_rx u_uart (.clk(clk), .rst(rst), .rxd(uline), .data(ud), .valid(uv), .frame_err(ufe), .sample(usmp));

    task automatic mbit(input b);
        begin
            line = ~b; #(BIT_NS * SKEW / 2.0);
            line =  b; #(BIT_NS * SKEW / 2.0);
        end
    endtask
    task automatic msend(input [7:0] c);
        integer k;
        begin
            mbit(1'b1);
            for (k = 0; k < 8; k = k + 1) mbit(c[k]);
            line = 1'b0; #(3.0 * BIT_NS * SKEW);       // 3 ビットぶん 0 で待つ
        end
    endtask
    task automatic usend(input [7:0] c);
        integer k;
        begin
            uline = 1'b0; #(BIT_NS * SKEW);
            for (k = 0; k < 8; k = k + 1) begin uline = c[k]; #(BIT_NS * SKEW); end
            uline = 1'b1; #(3.0 * BIT_NS * SKEW);
        end
    endtask

    integer nrx = 0, nback = 0, nuart = 0, expv = 0, expb = 0, expu = 0;
    always @(posedge clk) begin
        if (dut.v)  begin if (dut.d == expv[7:0]) nrx   = nrx + 1;   expv = expv + 1; end
        if (ev)     begin if (ed    == expb[7:0]) nback = nback + 1; expb = expb + 1; end
        if (uv)     begin if (ud    == expu[7:0]) nuart = nuart + 1; expu = expu + 1; end
    end

    // 最初の字 (0xA5) の変わり目
    reg rec = 1'b0;
    realtime t0;
    always @(line or txd) if (rec) $display("  edge %9.1f us line=%b txd=%b", ($realtime - t0) / 1000.0, line, txd);

    integer i;
    initial begin
        line = 1'b0; uline = 1'b1; rst = 1'b1;
        #26000 rst = 1'b0;
        #1003300;
        if (SKEW == 1.0) begin
            t0 = $realtime; rec = 1'b1;
            expv = 165; expb = 165;
            msend(8'hA5);
            #(10 * BIT_NS);
            rec = 1'b0;
            nrx = 0; nback = 0; expv = 0; expb = 0;
        end
        fork
            for (i = 0; i < 256; i = i + 1) msend(i[7:0]);
            begin : u
                integer j;
                for (j = 0; j < 256; j = j + 1) usend(j[7:0]);
            end
        join
        #(20 * BIT_NS);
        $display("SKEW %5.2f: マンチェスタ 受けた %3d 字・送り返し %3d 字 (256 字中)、LED = %b | UART %3d 字",
                 SKEW, nrx, nback, led, nuart);
        $finish;
    end
endmodule
