"""第 15 章: Tang Nano 20K のボードの部品。線の先の部品は動かさず、線に出る波形を見る"""
from hw_table import GATED, GATED_BUF, case, hold, latched, retimed, write_generated

SIM, HDMI = "06-fpga/15-tang-nano/sim/", "06-fpga/08-fpga-board/sim/"
CLR = ("clr", 1)
IMAGE = "04-framebuffer-image.hex"


def card_hex():
    """7 の TF カードの役。命令の列は決まっているので、カードが返すバイトも 1 本の列になる。返すのは、その名前"""
    block = [0] * 512
    block[:16], block[510:] = b"TF card block 0!", (0x55, 0xAA)
    answers = [[0x01], [0x01, 0x00, 0x00, 0x01, 0xAA], [0x01], [0x01], [0x01], [0x00], [0x00, 0xC0, 0xFF, 0x80, 0x00],
               [0x00, 0xFF, 0xFF, 0xFE, *block, 0x12, 0x34]]         # CMD0・8・55・41 (まだ)・55・41・58・17
    sent = [0xFF] * 10
    for answer in answers:
        sent = sent + [0xFF] * 7 + answer + [0xFF]                    # 命令の 6 バイトと、答えの前の 1 バイトの間は 0xFF
    return write_generated("15-07-card.hex", "".join(f"{byte:02x}\n" for byte in (sent + [0xFF] * 1024)[:1024]))


CASES = [
    # ボードの LED までの 1 本の線。5 クロックに 1 回の記録で、9 回ぶんの送信を見る
    case("15-1", [SIM + "01-ws2812-onboard-top.v", "06-fpga/07-serial/sim/12-ws2812.v"], [("hold", 1)], [("din", 1)],
         "top #(.STEP(1000)) u (.clk(clk), .rst(rst), .hold(hold), .din(din));",
         (0, "5'd31 - lvl", "5'd30 - lvl"), rows=hold(12000) + hold(4383, hold=1), rates={}, depth=16384, every=5),
    # ペンが画像の RAM に書くのは 1 画面の表示の終わり (384000 クロックめ)。書くと次の再生の期待値が変わるので、その手前で終える
    case("15-4", [SIM + "04-framebuffer-core.v", SIM + "04-framebuffer-ram.v", HDMI + "19-hdmi-timing.v", HDMI + "19-hdmi-tmds.v"],
         [("go", 1)], [("blue", 10), ("green", 10), ("red", 10), ("de", 1), ("hs", 1), ("vs", 1)],
         """fb_core #(.INIT("04-framebuffer-image.hex")) u (.clk(clk), .rst(rst | ~go), .tmds0(blue), .tmds1(green), .tmds2(red),
                .de_q(de), .hsync_q(hs), .vsync_q(vs));""",
         (0, "assign {vsync_a, hsync_a, de_a} = (ALIGN != 0)", "assign {vsync_a, hsync_a, de_a} = (ALIGN == 0)"),
         rows=hold(4094, go=1) + hold(1), rates={}, depth=4096, every=91, steady=("vs",), data={IMAGE: SIM + IMAGE}),
    case("15-5", [SIM + "05-rgb-lcd-timing.v"], [CLR],
         [("tick", 1), ("dclk", 1), ("x", 10), ("y", 10), ("de", 1), ("hs", 1), ("vs", 1)],
         """lcd_timing u (.clk(clk), .rst(rst | clr), .tick(tick), .lcd_clk(dclk), .x(x), .y(y), .de(de), .hsync(hs), .vsync(vs));""",
         (0, "(y < V_BP + V_VIS)", "(y <= V_BP + V_VIS)"), rows=hold(3) + hold(1, clr=1), rates={"clr": 0.0}, depth=4096, every=127),
    case("15-7", [SIM + "07-tf-card-spi.v", SIM + "06-spi-flash-read-spi-byte.v", "06-fpga/07-serial/sim/01-uart-tx.v"], [CLR],
         [("sck", 1), ("mosi", 1), ("miso", 1), ("cs_n", 1), ("txd", 1), ("fin", 1), ("err", 1)],
         """reg [7:0] card [0:1023]; initial $readmemh("card.hex", card);      // カードの役。SCK の立ち上がりを数えて、次のビットを出す
            reg [12:0] at; reg sck_d; wire [7:0] now = card[at[12:3]]; assign miso = now[~at[2:0]];
            always @(posedge clk) begin
                sck_d <= sck;
                if (rst | clr) at <= 0; else if (sck & ~sck_d) at <= at + 1'b1;
            end
            sd_read #(.CLK_HZ(200), .BAUD(100), .HALF(1), .WAIT_CK(50), .RETRY(5), .TOKEN(20)) u (.clk(clk), .rst(rst | clr),
                .miso(miso), .sck(sck), .mosi(mosi), .cs_n(cs_n), .txd(txd), .fin(fin), .err(err));""",
         (0, "48'h69_40000000_77", "48'h69_00000000_77"), rows=hold(700) + hold(2, clr=1), rates={"clr": 0.0}, depth=16384,
         steady=("err",), data={"card.hex": card_hex()}),
    case("15-10", [SIM + "10-i2s-audio-top.v", SIM + "10-i2s-audio-i2s.v", HDMI + "29-level-meter.v", "06-fpga/07-serial/sim/12-ws2812.v"], [("go", 1), ("s1", 1), ("s2", 1)],
         [("pa_en", 1), ("bclk", 1), ("lrclk", 1), ("din", 1), ("rgb", 1)],
         # RGB LED のレベルメーターは 8-29 の物 (送り手は 7-12)。始めの状態へ戻せないので、書き込んだ直後の 1 回だけを比べる (runs=1)。
         # 包みは 8-29 からあとの音の題と同じ BUFG の物。1 フレームは 576 クロック = 記録の 230.4 語。35 フレームで 8064 語
         GATED_BUF + latched([("s1", 1), ("s2", 1)]) + retimed([("pa_en", 1), ("bclk", 1), ("lrclk", 1), ("din", 1), ("rgb", 1)])
         + "top u (.clk(ck), .s1(s1_q), .s2(s2_q), .pa_en(pa_en_w), .bclk(bclk_w), .lrclk(lrclk_w), .din(din_w), .rgb(rgb_w));",
         (1, "sh  <= {left[14:0], right, 1'b0};", "sh  <= {left[14:0], right[15:1], 2'b0};"),
         rows=hold(3600, go=1, s1=1) + hold(3500, go=1, s2=1) + hold(964, go=1), rates={"go": 0, "s1": 0, "s2": 0}, depth=8192, every=10,
         data={"29-level-meter.hex": HDMI + "29-level-meter.hex"}, runs=1),
]
