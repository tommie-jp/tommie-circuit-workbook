"""第 16 章: イーサネット。クロックは 27 MHz のままで、1 ビットを題と同じ 6 クロックにして回す"""
import importlib.util
import os

from hw_table import case, hold, hw
import hw_eth as eth

SIM = "06-fpga/16-ethernet-10base-t/sim/"
UART_TX = "06-fpga/07-serial/sim/01-uart-tx.v"
CLR = ("clr", 1)
MY_MAC, PC_MAC, OTHER = (bytes.fromhex(m) for m in ("020000000002", "020000000001", "020000000003"))


def load_frames():
    """題の sim/ にある、フレームを一から組み立てる部品"""
    spec = importlib.util.spec_from_file_location("arp_ping_frames", os.path.join(hw.ROOT, SIM, "05-arp-ping-frames.py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


frames = load_frames()


def line(*sent, gap=200):
    """(フレーム, 相手のクロックの速さ, FCS が正しいか) の列を、RXD の値の列にする"""
    rows = hold(40)
    for body, speed, is_good in sent:
        rows = rows + [{"rxd": level} for level in eth.frame_wave(body, speed, is_good)] + hold(gap)
    return rows


def received(body, is_good=True, gap=3):
    """16-3 の受信回路の出力の形 (1 クロックに 1 バイト)"""
    return (hold(1, sof=1) + [{"valid": 1, "d": byte} for byte in eth.with_fcs(body, is_good)] + hold(1, eof=1) + hold(gap))


def short(to, size=46):
    return to + PC_MAC + b"\x08\x00" + bytes((7 * n + size) & 255 for n in range(size))


CASES = [
    case("16-1", [SIM + "01-link-pulse-nlp.v"], [CLR], [("p", 1), ("m", 1), ("beat", 1)],
         "nlp_tx #(.INTERVAL_SYM(20)) u (.clk(clk), .rst(rst | clr), .tx_p(p), .tx_m(m), .beat(beat));",
         (0, "(sym < 19'd2)", "(sym < 19'd3)"), rows=hold(50) + hold(1, clr=1), rates={"clr": 0.0}, depth=8192, steady=("m",)),
    case("16-2", [SIM + "02-tx-frame-eth-tx.v"], [("start", 1), CLR], [("p", 1), ("m", 1), ("busy", 1), ("idx", 11)],
         """eth_tx #(.INTERVAL_SYM(400)) u (.clk(clk), .rst(rst | clr), .start(start), .len(11'd20), .rd_idx(idx),
                .rd_data({idx[3:0], idx[4:1]} ^ 8'h35), .tx_p(p), .tx_m(m), .busy(busy));""",
         (0, "32'hEDB88320", "32'hEDB88321"), rows=hold(1500) + hold(1, start=1) + hold(3500) + hold(1, start=1),
         rates={"start": 0.0, "clr": 0.0005}, depth=8192),
    # 相手のクロックが 1 % ずれても読めること
    case("16-3", [SIM + "03-rx-manchester-eth-rx.v"], [("rxd", 1)],
         [("active", 1), ("sof", 1), ("d", 8), ("valid", 1), ("eof", 1)],
         """eth_rx u (.clk(clk), .rst(rst), .rxd(rxd), .rx_active(active), .rx_sof(sof), .rx_data(d), .rx_valid(valid), .rx_eof(eof));""",
         (0, "next_shift == 8'hD5", "next_shift == 8'h55"), rates={"rxd": 0.0}, depth=8192,
         rows=line((short(MY_MAC, 8), 1.0, True), (short(OTHER, 9), 1.01, True), (short(MY_MAC, 10), 0.99, True), (short(PC_MAC, 11), 1.0, True))),
    # 自分宛て・FCS の誤り・よその MAC・ブロードキャスト。FCS まで 64 バイトそろったフレームだけが good になる
    case("16-4", [SIM + "04-rx-header-eth-hdr.v", UART_TX], [("sof", 1), ("valid", 1), ("d", 8), ("eof", 1)], [("txd", 1), ("good", 1)],
         """eth_hdr #(.CLK_HZ(800), .BAUD(100)) u (.clk(clk), .rst(rst), .rx_sof(sof), .rx_data(d), .rx_valid(valid), .rx_eof(eof),
                .txd(txd), .good(good));""",
         (0, "(count >= 11'd64)", "(count >= 11'd65)"), rates={"sof": 0, "valid": 0, "eof": 0}, depth=8192,
         rows=hold(5) + received(short(OTHER)) + received(short(MY_MAC), gap=4000) + received(short(MY_MAC), False)
         + received(short(MY_MAC, 20)) + received(short(b"\xff" * 6))),
    # よそのポート宛ての UDP のあとに、自分のポート宛ての UDP。返事が 1 つだけ出る
    case("16-6", [SIM + "06-udp-echo-eth-reply.v", SIM + "03-rx-manchester-eth-rx.v", SIM + "02-tx-frame-eth-tx.v"], [("rxd", 1)],
         [("p", 1), ("m", 1), ("busy", 1), ("replied", 1), ("active", 1)],
         """wire sof, valid, eof, start; wire [7:0] rx, tx; wire [10:0] len, idx;
            eth_rx u (.clk(clk), .rst(rst), .rxd(rxd), .rx_active(active), .rx_sof(sof), .rx_data(rx), .rx_valid(valid), .rx_eof(eof));
            eth_reply v (.clk(clk), .rst(rst), .rx_sof(sof), .rx_data(rx), .rx_valid(valid), .rx_eof(eof), .tx_start(start), .tx_len(len),
                .rd_idx(idx), .rd_data(tx), .tx_busy(busy), .replied(replied));
            eth_tx w (.clk(clk), .rst(rst), .start(start), .len(len), .rd_idx(idx), .rd_data(tx), .tx_p(p), .tx_m(m), .busy(busy));""",
         (0, "if (rx_data != UDP_PORT[7:0])", "if (rx_data != UDP_PORT[15:8])"), rows=line((frames.FRAMES["udp9999"], 1.0, True), (frames.FRAMES["udp"], 1.0, True), gap=700),
         rates={"rxd": 0.0}, depth=16384),
    # 2 つの回路を向かい合わせにして、最後まで交渉させる。片方は全二重ができない。パルスは途中の数だけ数える。
    # バーストの間隔は題の 16 ms より短い 7.25 ms (27 MHz で 16.1 ms)。受ける側の「長く黙った」の境より長い
    case("16-7", [SIM + "07-flp-autoneg-flp-an.v"], [CLR],
         [("done", 3), ("fd", 3), ("a", 16), ("b", 16), ("c", 16), ("pulses", 12)],
         """wire pa, pb, pc; reg pa_d; reg [11:0] n; assign pulses = n;
            always @(posedge clk) begin pa_d <= pa; if (rst | clr) n <= 0; else if (pa & ~pa_d) n <= n + 1'b1; end
            flp_an #(.BREAK_SYM(22'd1000), .BURST_SYM(19'd145000)) u (.clk(clk), .rst(rst | clr), .rxd(pb), .tx_p(pa),
                .done(done[0]), .full_duplex(fd[0]), .partner(a));
            flp_an #(.BREAK_SYM(22'd3000), .BURST_SYM(19'd146000), .MY_WORD(16'h0021)) v (.clk(clk), .rst(rst | clr), .rxd(pa), .tx_p(pb),
                .done(done[1]), .full_duplex(fd[1]), .partner(b));
            flp_an #(.BREAK_SYM(22'd2000), .BURST_SYM(19'd147000)) w (.clk(clk), .rst(rst | clr), .rxd(pa), .tx_p(pc),
                .done(done[2]), .full_duplex(fd[2]), .partner(c));""",
         (0, "word <= MY_WORD | ACK;", "word <= MY_WORD;"), rates={"clr": 0.0}, rows=hold(2) + hold(1, clr=1), depth=1024, every=8192),
]
