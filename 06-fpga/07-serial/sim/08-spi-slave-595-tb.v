`timescale 1ns / 1ps
// AD3 の Protocol (SPI のマスタ、モード 0、MSB 先) の代わりに、SCK_HZ の速さで 1 字ずつ送る。
// 0x5A・0xA5 の後に 0x00〜0xFF を送り、(1) CS の立ち上がりの後に q (QA〜QH) が送った字か、
// (2) MISO から 1 つ前に送った字が返るかを数える。2 回目の送り (0xA5) の変わり目を edge の行に書く
module tb_spi_slave;
    parameter real SCK_HZ = 5000.0;
    localparam real HALF_NS = 1.0e9 / SCK_HZ / 2.0;

    reg clk;
    initial begin
        clk = 1'b0;
        forever #6500 clk = ~clk;                 // 13 us
    end
    reg  rst, sck, mosi, cs_n;
    wire miso;
    wire [7:0] q;
    spi_slave595 dut (.clk(clk), .rst(rst), .sck(sck), .mosi(mosi), .cs_n(cs_n), .miso(miso), .q(q));

    integer   nx = 0;             // 送った字の数
    realtime  tcs;
    reg [7:0] got;                // MISO から読んだ字

    task automatic xfer(input [7:0] b);
        integer k;
        begin
            cs_n = 1'b0; tcs = $realtime;
            for (k = 7; k >= 0; k = k - 1) begin
                mosi = b[k];
                #(HALF_NS);
                sck = 1'b1; got[k] = miso;          // 立ち上がりで MISO を読む
                #(HALF_NS);
                sck = 1'b0;
            end
            #(HALF_NS);
            cs_n = 1'b1;
            nx = nx + 1;
            #(2.0 * HALF_NS);                        // 次の字まで 1 周期あける
        end
    endtask

    always @(sck or mosi or cs_n or miso or q[3:0])
        if (!rst && (nx == 1 || (nx == 2 && cs_n)) && $realtime - tcs < 1.9e6)
            $display("  edge %8.1f us  cs_n=%b sck=%b mosi=%b miso=%b q[3:0]=%h",
                     ($realtime - tcs) / 1000.0, cs_n, sck, mosi, miso, q[3:0]);

    // CS の立ち上がりから 5 クロック (65 us) 後の q を、その字の結果にする
    reg [7:0] q_at;
    always @(posedge cs_n) if (!rst) begin #65000; q_at = q; end

    integer i, bad_q = 0, bad_miso = 0;
    reg [7:0] prev;
    initial begin
        rst = 1'b1; sck = 1'b0; mosi = 1'b0; cs_n = 1'b1;
        #26000 rst = 1'b0;
        #3300;                                       // クロックと関係のない時刻から始める
        xfer(8'h5A);
        xfer(8'hA5);
        #70000;
        if (q_at != 8'hA5 || got != 8'h5A) $display("  2 回目: q = %h, MISO = %h", q, got);
        prev = 8'hA5;
        for (i = 0; i < 256; i = i + 1) begin
            xfer(i[7:0]);
            #70000;
            if (q_at != i[7:0]) bad_q    = bad_q + 1;
            if (got != prev)   bad_miso = bad_miso + 1;
            prev = i[7:0];
        end
        $display("SCK %6.0f Hz (1 周期 %0.0f クロック): 256 字のうち q の違い %0d、MISO の違い %0d",
                 SCK_HZ, 2.0 * HALF_NS / 13000.0, bad_q, bad_miso);
        $finish;
    end
endmodule
