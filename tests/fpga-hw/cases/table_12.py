"""第 12 章: 作品"""
import random

from hw_table import case, hold, uart_rows

SIM = "06-fpga/12-projects/sim/"
CLR = ("clr", 1)
TX, RX = "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v"     # 題の uart_tx・uart_rx と同じ物


def boards(count):
    """リバーシの盤 (128 ビット) を 16 クロックで送り込み、探させて 18 クロック待つ。その間も move は毎クロック変える"""
    rnd, rows = random.Random("12-1"), []
    for _ in range(count):
        rows += [{"shift": 1, "d": rnd.getrandbits(8), "move": rnd.getrandbits(6)} for _ in range(16)]
        rows += [{"start": int(n == 0), "move": rnd.getrandbits(6)} for n in range(18)]
    return rows


def la_rows():
    """PC の役。'A' と設定 7 バイト (分周 3、D0 の立ち上がり、前に 9 個) を送り、しばらくして 'F' (強制) も送る"""
    setup = uart_rows(b"A\x00\x03\x00\x00\x80\x00\x09", 16, name="rxd", idle=3)
    return [{"din": (n // 7 + n * n // 50) & 255, **row} for n, row in enumerate(setup + hold(6400, rxd=1))]


CASES = [
    case("12-1", [SIM + "01-reversi-accel.v", SIM + "01-reversi-accel-legal.v", SIM + "01-reversi-accel-flip.v"],
         [("shift", 1), ("d", 8), ("start", 1), ("move", 6)],
         [("legal", 64), ("flip", 64), ("busy", 1), ("done", 1), ("found", 1), ("best", 6), ("gain", 5)],
         """reg [127:0] x; always @(posedge clk) if (rst) x <= 0; else if (shift) x <= {x[119:0], d};
            reversi_accel u (.clk(clk), .rst(rst), .own(x[63:0] & x[127:64]), .opp(x[63:0] & ~x[127:64]), .move(move), .start(start),
                .legal(legal), .flip(flip), .busy(busy), .done(done), .found(found), .best(best), .best_gain(gain));""",
         (0, "if (score > best_score)", "if (score >= best_score)"), rows=boards(60), rates={"shift": 0, "start": 0}, depth=2048),
    # 1 画面は 19200 クロック。293 クロックに 1 回記録するので、記録は 125 画面ぶん。球とラケットの動きが見える
    case("12-3", [SIM + "03-pong.v"], [("up_l", 1), ("dn_l", 1), ("auto_r", 1)],
         [("h", 8), ("v", 7), ("pixel", 1), ("sl", 4), ("sr", 4), ("sound", 1), ("kind", 2)],
         """pong u (.clk(clk), .rst(rst), .up_l(up_l), .dn_l(dn_l), .up_r(1'b0), .dn_r(1'b0), .auto_l(1'b0), .auto_r(auto_r),
                .hpos(h), .vpos(v), .pixel(pixel), .line_end(), .frame_end(), .score_l(sl), .score_r(sr), .sound(sound), .snd_kind(kind));""",
         (0, "bx <= left ? bx - 8'd2 : bx + 8'd2;", "bx <= left ? bx - 8'd1 : bx + 8'd1;"), depth=8192, every=293,
         rows=hold(3000, up_l=1) + hold(5191, dn_l=1, auto_r=1), rates={}, steady=("sl",)),
    case("12-4", [SIM + "04-clock.v", SIM + "04-clock-tick.v", SIM + "04-clock-button.v", SIM + "04-clock-digit.v", SIM + "04-clock-seg7dec.v"],
         [("hour_n", 1), ("min_n", 1), ("sync_n", 1)], [("seg", 8), ("dig", 4), ("sec", 1), ("now", 24)],
         """clock #(.CLK_HZ(8), .SCAN_HZ(4), .BTN_HZ(8)) u (.clk(clk), .rst(rst), .btn_hour_n(hour_n), .btn_min_n(min_n), .sync_n(sync_n),
                .seg(seg), .dig(dig), .sec(sec), .now(now));""",
         (0, "(h10 == 4'd2) ? 4'd3 : 4'd9", "(h10 == 4'd2) ? 4'd4 : 4'd9"), rates={"hour_n": 0.9, "min_n": 0.97, "sync_n": 0.98}, depth=8192),
    case("12-5", [SIM + "05-dds.v", SIM + "05-dds-ftw-cmd.v", TX, RX], [("rxd", 1), ("next", 1)], [("ftw", 32), ("dac", 8), ("sync", 1)],
         """wire [7:0] c; wire v;
            uart_rx #(.CLK_HZ(1600), .BAUD(100)) r (.clk(clk), .rst(rst), .rxd(rxd), .data(c), .valid(v), .frame_err(), .sample());
            ftw_cmd w (.clk(clk), .rst(rst), .rx_data(c), .rx_valid(v), .next(next), .ftw(ftw));
            dds u (.clk(clk), .rst(rst), .ftw(ftw), .dac(dac), .sync(sync));""",
         (1, "rx_data[3:0] + 4'd9;", "rx_data[3:0] + 4'd8;"), depth=8192, rates={"rxd": 1, "next": 0.0},
         # プリセットを 3 回進めてから、正しい設定・桁の足りない設定・小文字の設定を送る
         rows=(hold(1, rxd=1, next=1) + hold(300, rxd=1)) * 3 + uart_rows(b"04A0C3F1\n", 16, name="rxd", idle=3) + hold(500, rxd=1)
         + uart_rows(b"123\n0031beef\r\n", 16, name="rxd", idle=3), data={"sine.hex": SIM + "05-dds-sine.hex"}),
    case("12-6", [SIM + "06-la.v", SIM + "06-la-capture.v", TX, RX], [("rxd", 1), ("din", 8)], [("txd", 1), ("waiting", 1), ("sending", 1)],
         """la #(.CLK_HZ(1600), .BAUD(100), .AW(5)) u (.clk(clk), .rst(rst), .din(din), .rxd(rxd), .txd(txd),
                .waiting(waiting), .sending(sending));""",
         (1, "start <= wa - pre;", "start <= wa - pre + 1'b1;"), rows=la_rows(), rates={"rxd": 1}, depth=8192),
]
