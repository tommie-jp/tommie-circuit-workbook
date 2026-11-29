`timescale 1ns / 1ps
// 送り手の 1 ビットを (OS × 13 us) × (1 + ずれ) にして 0x00〜0xFF を字の間をあけずに送り、uart_rx_os が正しく受けた字を数える。
// ずれを SKEW0 から SKEW1 まで SKEWD ずつ (単位 0.01 %) 変える。字ごとに送り手の時刻をクロックと関係なくずらす
module tb_os;
    parameter integer OS    = 16;
    parameter integer SKEW0 = -800;
    parameter integer SKEW1 = 800;
    parameter integer SKEWD = 25;
    reg clk;
    initial begin
        clk = 1'b0;
        forever #6500 clk = ~clk;              // 13 us
    end
    reg rst, line;
    wire [7:0] data;
    wire valid, ferr;
    uart_rx_os #(.OS(OS)) dut (.clk(clk), .rst(rst), .rxd(line), .data(data), .valid(valid), .frame_err(ferr));

    real bit_ns;
    task automatic send(input [7:0] b);
        integer k;
        begin
            line = 1'b0; #(bit_ns);
            for (k = 0; k < 8; k = k + 1) begin line = b[k]; #(bit_ns); end
            line = 1'b1; #(bit_ns);
        end
    endtask

    integer nok, expv;
    always @(posedge clk) if (valid) begin if (data == expv[7:0]) nok = nok + 1; expv = {24'd0, data} + 1; end

    integer s, i;
    initial begin
        $display("OS %0d (ボーレート %0.0f bps)", OS, 1.0e9 / (OS * 13000.0));
        for (s = SKEW0; s <= SKEW1; s = s + SKEWD) begin
            bit_ns = OS * 13000.0 * (1.0 + s / 10000.0);
            line = 1'b1; rst = 1'b1; nok = 0; expv = 0;
            #26000 rst = 1'b0;
            #(3000.0 + 1300.0 * ((s / SKEWD) % 7));           // クロックと関係のない時刻から始める
            for (i = 0; i < 256; i = i + 1) send(i[7:0]);
            #(20.0 * bit_ns);
            $display("  ずれ %6.2f %%: %3d 字", s / 100.0, nok);
        end
        $finish;
    end
endmodule
