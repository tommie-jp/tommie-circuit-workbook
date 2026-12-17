"""第 7 章: シリアル。UART は 1 ビットを 16 クロックまで速くして、数行が記録に入るようにする"""
from hw_table import case, hold, uart_rows

SIM = "06-fpga/07-serial/sim/"
CLR = ("clr", 1)
RARE = {"clr": 0.005}
TX, RX = SIM + "01-uart-tx.v", SIM + "02-uart-rx.v"
HELLO = SIM + "01-uart-tx-hello.v"


def ir_rows():
    """赤外線のリモコン (NEC)。光っている間 0。窓の下の端に近い長さで送り、記録に 1 フレームとリピートを入れる"""
    def pulses(*lengths):
        return [row for n, length in enumerate(lengths) for row in hold(length, ir=n % 2)]

    def lead_and_bits(word, count):
        return pulses(620, 312) + [r for k in range(count) for r in pulses(25, 102 if word >> k & 1 else 25)]

    addr, cmd = 0x35, 0xC6
    word = addr | (addr ^ 0xFF) << 8 | cmd << 16 | (cmd ^ 0xFF) << 24
    return (hold(20, ir=1) + lead_and_bits(word, 32) + pulses(25) + hold(60, ir=1)      # 正しいフレーム
            + pulses(692, 173, 43) + hold(60, ir=1)                                     # リピート
            + lead_and_bits(word, 5) + pulses(25, 200) + hold(40, ir=1))                # 途中で 1 が長過ぎる


CASES = [
    case("7-1", [HELLO, TX], [CLR], [("txd", 1)],
         "hello_top #(.CLK_HZ(400), .BAUD(100)) u (.clk(clk), .rst(rst | clr), .txd(txd));",
         (0, 'msg = "i"', 'msg = "j"'), rates={"clr": 0.0}, rows=hold(500) + hold(1, clr=1)),
    case("7-3", [SIM + "03-uart-protocol.v", TX], [CLR], [("txd", 1)],
         "count_top #(.CLK_HZ(640), .BAUD(160)) u (.clk(clk), .rst(rst | clr), .txd(txd));",
         (0, "(n == 4'd9) ? 4'd0", "(n == 4'd7) ? 4'd0"), rates={"clr": 0.0}, rows=hold(30) + hold(1, clr=1), depth=4096),
    case("7-4", [SIM + "04-spi-master.v"], [("start", 1), ("d", 8), ("miso", 1)],
         [("sck", 1), ("mosi", 1), ("cs_n", 1), ("busy", 1), ("done", 1), ("q", 8)],
         """spi_master #(.HALF(2)) u (.clk(clk), .rst(rst), .start(start), .tx_data(d), .miso(miso),
                .sck(sck), .mosi(mosi), .cs_n(cs_n), .busy(busy), .done(done), .rx_data(q));""",
         (0, "tx_sh <= {tx_sh[6:0], 1'b0};", "tx_sh <= {tx_sh[6:0], 1'b1}; rx_sh[0] <= 1'b0;"), rates={"start": 0.2}),
    case("7-5", [SIM + "05-i2c-master-temperature.v"], [("start", 1), ("pull", 1)],
         [("sda", 1), ("scl", 1), ("busy", 1), ("done", 1), ("nack", 1), ("hi", 8), ("lo", 8)],
         """wire sda_low, scl_low;                       // 相手の代わりに、pull が SDA をでたらめに引く
            assign sda = ~(sda_low | pull); assign scl = ~scl_low;
            i2c_read #(.QTR(1)) u (.clk(clk), .rst(rst), .start(start), .sda_in(sda), .sda_low(sda_low), .scl_low(scl_low),
                .busy(busy), .done(done), .nack(nack), .data_hi(hi), .data_lo(lo));""",
         (0, "if (is_ackin && sda_in) nack_acc <= 1'b1;", "if (is_ackin) nack_acc <= sda_in;"), rates={"start": 0.2}, depth=4096),
    case("7-6", [HELLO, TX, RX], [CLR],
         [("line", 3), ("valid", 3), ("err", 3), ("d15", 8), ("d16", 8), ("d17", 8)],
         """hello_top #(.CLK_HZ(1500), .BAUD(100)) t0 (.clk(clk), .rst(rst | clr), .txd(line[0]));
            hello_top #(.CLK_HZ(1600), .BAUD(100)) t1 (.clk(clk), .rst(rst | clr), .txd(line[1]));
            hello_top #(.CLK_HZ(1700), .BAUD(100)) t2 (.clk(clk), .rst(rst | clr), .txd(line[2]));
            uart_rx #(.CLK_HZ(1600), .BAUD(100)) r0 (.clk(clk), .rst(rst | clr), .rxd(line[0]), .data(d15), .valid(valid[0]), .frame_err(err[0]), .sample());
            uart_rx #(.CLK_HZ(1600), .BAUD(100)) r1 (.clk(clk), .rst(rst | clr), .rxd(line[1]), .data(d16), .valid(valid[1]), .frame_err(err[1]), .sample());
            uart_rx #(.CLK_HZ(1600), .BAUD(100)) r2 (.clk(clk), .rst(rst | clr), .rxd(line[2]), .data(d17), .valid(valid[2]), .frame_err(err[2]), .sample());""",
         (0, 'msg = "i"', 'msg = "j"'), rows=hold(20) + hold(1, clr=1) + hold(1800) + hold(1, clr=1), rates={"clr": 0.0},
         depth=4096, steady=("err", "d17")),  # 17 クロックの送り手の字は、フレームエラーになって届かない
    case("7-7", [SIM + "07-echo.v", TX, RX], [("line", 1)], [("txd", 1), ("smp", 1), ("err", 1)],
         "echo_top #(.CLK_HZ(1600), .BAUD(100)) u (.clk(clk), .rst(rst), .rxd(line), .txd(txd), .smp(smp), .err(err));",
         (0, "pend   <= rdata;", "pend   <= {rdata[7:1], 1'b0};"), rows=uart_rows(b"FPGA 20K!", 16) + hold(200, line=0) + hold(40, line=1) + uart_rows(b"ok\r\n", 16, idle=2),
         rates={"line": 1}, depth=4096),
    case("7-8", [SIM + "04-spi-master.v", SIM + "08-spi-slave-595.v"], [("start", 1), ("d", 8)],
         [("sck", 1), ("mosi", 1), ("cs_n", 1), ("miso", 1), ("busy", 1), ("done", 1), ("back", 8), ("q", 8)],
         """spi_master #(.HALF(4)) u (.clk(clk), .rst(rst), .start(start), .tx_data(d), .miso(miso),
                .sck(sck), .mosi(mosi), .cs_n(cs_n), .busy(busy), .done(done), .rx_data(back));
            spi_slave595 v (.clk(clk), .rst(rst), .sck(sck), .mosi(mosi), .cs_n(cs_n), .miso(miso), .q(q));""",
         (1, "if (sck_s && !sck_d)", "if (!sck_s && sck_d)"), rates={"start": 0.2}, depth=2048),
    case("7-9", [SIM + "05-i2c-master-temperature.v", SIM + "09-i2c-slave.v"], [("start", 1), CLR],
         [("sda", 1), ("scl", 1), ("low_m", 1), ("low_s", 1), ("done", 1), ("nack", 1), ("hi", 8), ("lo", 8), ("r", 8)],
         """wire scl_low; assign scl = ~scl_low; assign sda = ~(low_m | low_s);   // 外のプルアップが 1 を作る代わり
            i2c_read #(.ADDR(7'h42), .PTR(8'hA5), .QTR(4)) u (.clk(clk), .rst(rst | clr), .start(start), .sda_in(sda),
                .sda_low(low_m), .scl_low(scl_low), .busy(), .done(done), .nack(nack), .data_hi(hi), .data_lo(lo));
            i2c_slave #(.ADDR(7'h42)) v (.clk(clk), .rst(rst | clr), .scl(scl), .sda_in(sda), .sda_low(low_s), .r(r));""",
         (1, "mack <= !sda_s;", "mack <= sda_s;"), rates={"start": 0.1, "clr": 0.001}, depth=4096, steady=("nack",)),
    case("7-11", [SIM + "11-rup.v", TX, RX], [("line", 1)], [("txd", 1), ("smp", 1), ("led", 1), ("col", 3), ("row", 3)],
         """rup_top #(.CLK_HZ(6400), .BAUD(400)) u (.clk(clk), .rst(rst), .rxd(line), .txd(txd), .smp(smp), .led(led),
                .mo_col(col), .mo_row(row));""",
         (0, 'c3 <= "8"', 'c3 <= "2"'), depth=8192, rates={"line": 1},
         # 最後の PI は、1 字目のあとで 100 ms (ここでは 640 クロック) を超えて空くので、読み飛ばされる
         rows=uart_rows(b"PI\r\nVE\r\nMOd3\r\nMOz9\r\npi\r\nQQ\r\nPI\n", 16, idle=2)
         + uart_rows(b"P", 16, idle=2) + hold(700, line=1) + uart_rows(b"I\r\nMOa1\r\n", 16, idle=2)),
    case("7-12", [SIM + "12-ws2812.v"], [("start", 1), ("grb", 24)], [("dout", 1), ("busy", 1), ("done", 1)],
         """ws2812_tx #(.T(10), .T0H(3), .T1H(6), .RES(40)) u (.clk(clk), .rst(rst), .start(start), .grb(grb),
                .dout(dout), .busy(busy), .done(done));""",
         (0, "nbit <= 5'd24", "nbit <= 5'd23"), rates={"start": 0.05}, depth=2048),
    case("7-13", [SIM + "13-ir-nec.v"], [("ir", 1)], [("addr", 8), ("cmd", 8), ("valid", 1), ("rep", 1), ("led", 1)],
         "ir_nec u (.clk(clk), .rst(rst), .ir_n(ir), .addr(addr), .cmd(cmd), .valid(valid), .rep(rep), .led(led));",
         (0, "cmd <= sh[23:16]", "cmd <= sh[31:24]"), rows=ir_rows(), rates={"ir": 1}, depth=8192),
    case("7-15", [SIM + "15-manchester.v"], [("start", 1), ("d", 8), ("hurt", 1)],
         [("line", 1), ("busy", 1), ("q", 8), ("valid", 1), ("err", 1)],
         """manch_tx #(.H(8), .IDLE(2)) u (.clk(clk), .rst(rst), .start(start), .data(d), .line(line), .busy(busy));
            manch_rx #(.H(8)) v (.clk(clk), .rst(rst), .line_in(line & ~hurt), .data(q), .valid(valid), .err(err));""",
         (0, "line <= ~sh[1];", "line <= sh[1];"), rates={"start": 0.1, "hurt": 0.01}, depth=4096,
         rows=(hold(1, start=1, d=0x5A) + hold(100) + hold(30, hurt=1) + hold(150)) * 2),
    case("7-16", [SIM + "16-crc8.v"], [CLR, ("en", 1), ("din", 1), ("d", 8)], [("c1", 8), ("c8", 8)],
         """crc8_serial u (.clk(clk), .clr(rst | clr), .en(en), .din(din), .crc(c1));
            crc8_byte   v (.clk(clk), .clr(rst | clr), .en(en), .d(d), .crc(c8));""",
         (0, "8'h07", "8'h05"), rates={"clr": 0.02}),
    case("7-17", [SIM + "17-uart-rx-os.v"], [("line", 1)], [("q", 8), ("valid", 1), ("err", 1)],
         "uart_rx_os #(.OS(16)) u (.clk(clk), .rst(rst), .rxd(line), .data(q), .valid(valid), .frame_err(err));",
         (0, "OS / 2 - 1", "OS - 1"), rates={"line": 1}, depth=4096,
         # 1 ビットの長さを 16 クロックから少しずつ変える。短い 0 (雑音) と、ストップビットの無い字も入れる
         rows=uart_rows(b"U\x00\xff", 16) + uart_rows(b"Az", 15.4) + uart_rows(b"Az", 16.7) + hold(5, line=0)
         + hold(60, line=1) + hold(200, line=0) + uart_rows(b"9", 16) + uart_rows(b"QR", 17.4)),
]
