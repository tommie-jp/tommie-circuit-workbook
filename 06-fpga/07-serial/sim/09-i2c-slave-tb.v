`timescale 1ns / 1ps
// AD3 の Protocol (I2C のマスタ) の代わりに、SCL_HZ の速さで i2c_slave に書いて読む。
// SDA は線どうしの AND (どちらかが 0 を引けば 0、誰も引かなければプルアップで 1)。
// マスタは SCL の立ち下がりから 1/4 周期後に SDA を変え、立ち上がりで SDA を読む (仮定)。
// (1) 0x00〜0xFF を書いて読み返し、違いと NACK を数える。(2) 違うアドレス 0x43 が NACK になるか。
// 1 回目の書き込み (0x42 に 0x5A) と読み出しの変わり目を edge の行に書く
module tb_i2c_slave;
    parameter real SCL_HZ = 5000.0;
    localparam real Q = 1.0e9 / SCL_HZ / 4.0;       // SCL の 1/4 周期 (ns)

    reg clk;
    initial begin
        clk = 1'b0;
        forever #6500 clk = ~clk;                     // 13 us
    end
    reg  rst;
    reg  m_scl_low, m_sda_low;                        // マスタが 0 を引く
    wire s_sda_low;
    wire [7:0] r;
    tri1 scl_line, sda_line;                          // 誰も引かなければ 1 (プルアップ)
    assign scl_line = m_scl_low ? 1'b0 : 1'bz;
    assign sda_line = m_sda_low ? 1'b0 : 1'bz;
    assign sda_line = s_sda_low ? 1'b0 : 1'bz;

    i2c_slave #(.ADDR(7'h42)) dut (.clk(clk), .rst(rst), .scl(scl_line), .sda_in(sda_line),
                                   .sda_low(s_sda_low), .r(r));

    // ---- マスタ
    task automatic bit_out(input b);                  // SCL = 0 から始まり 0 で終わる 1 ビット
        begin
            #(Q) m_sda_low = !b;
            #(Q) m_scl_low = 1'b0;
            #(2.0 * Q) m_scl_low = 1'b1;
        end
    endtask
    task automatic bit_in(output b);
        begin
            #(Q) m_sda_low = 1'b0;
            #(Q) m_scl_low = 1'b0; b = sda_line;
            #(2.0 * Q) m_scl_low = 1'b1;
        end
    endtask
    task automatic start_c;
        begin
            m_sda_low = 1'b0; m_scl_low = 1'b0;
            #(Q) m_sda_low = 1'b1;                     // SCL = 1 の間に SDA を 1 → 0
            #(Q) m_scl_low = 1'b1;
        end
    endtask
    task automatic stop_c;
        begin
            #(Q) m_sda_low = 1'b1;
            #(Q) m_scl_low = 1'b0;
            #(Q) m_sda_low = 1'b0;                     // SCL = 1 の間に SDA を 0 → 1
            #(2.0 * Q);
        end
    endtask
    task automatic wbyte(input [7:0] b, output ack);
        integer k;
        reg a;
        begin
            for (k = 7; k >= 0; k = k - 1) bit_out(b[k]);
            bit_in(a);
            ack = !a;
        end
    endtask
    task automatic rbyte(input give_ack, output [7:0] b);
        integer k;
        reg x;
        begin
            for (k = 7; k >= 0; k = k - 1) begin bit_in(x); b[k] = x; end
            bit_out(!give_ack);
        end
    endtask

    reg ack1, ack2;
    reg [7:0] got;
    task automatic write_reg(input [6:0] a, input [7:0] d);
        begin start_c; wbyte({a, 1'b0}, ack1); if (ack1) wbyte(d, ack2); stop_c; end
    endtask
    task automatic read_reg(input [6:0] a);
        begin start_c; wbyte({a, 1'b1}, ack1); if (ack1) rbyte(1'b0, got); stop_c; end
    endtask

    // ---- 記録 (最初の書き込みと読み出し)
    integer  phase = 0;
    realtime t0;
    always @(scl_line or sda_line)
        if (!rst && (phase == 1 || phase == 2))
            $display("  edge %9.1f us  scl=%b sda=%b (slave_low=%b)", ($realtime - t0) / 1000.0,
                     scl_line, sda_line, s_sda_low);

    integer i, nbad = 0, nnack = 0;
    initial begin
        rst = 1'b1; m_scl_low = 1'b0; m_sda_low = 1'b0;
        #26000 rst = 1'b0;
        #103300;
        t0 = $realtime; phase = 1;
        write_reg(7'h42, 8'h5A);
        $display("書き込み 0x5A: アドレスの ACK %b、データの ACK %b、r = 0x%02h (%0.1f us)",
                 ack1, ack2, r, ($realtime - t0) / 1000.0);
        #(4.0 * Q);
        phase = 2;
        read_reg(7'h42);
        phase = 0;
        $display("読み出し: アドレスの ACK %b、読んだ字 0x%02h", ack1, got);
        for (i = 0; i < 256; i = i + 1) begin
            #(4.0 * Q);
            write_reg(7'h42, i[7:0]);
            if (!ack1 || !ack2) nnack = nnack + 1;
            #(4.0 * Q);
            read_reg(7'h42);
            if (!ack1) nnack = nnack + 1;
            if (got != i[7:0]) nbad = nbad + 1;
        end
        #(4.0 * Q);
        write_reg(7'h43, 8'hFF);
        $display("SCL %6.0f Hz: 256 回書いて読み返し、違い %0d、NACK %0d。0x43 宛ての ACK %b、r = 0x%02h",
                 SCL_HZ, nbad, nnack, ack1, r);
        $finish;
    end
endmodule
