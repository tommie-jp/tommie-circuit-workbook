"""第 9 章: タイミング。1 つのクロックで動く部分だけを見る"""
import random

from hw_table import case, hold

SIM = "06-fpga/09-timing/sim/"


def hc595_rows():
    """でたらめに送ってから、0 を 2 回送って終える。hc595_tx にはリセットが無く、読み戻した値が次の再生まで残るため"""
    rnd = random.Random("9-13")
    return ([{"start": int(rnd.random() < 0.1), "d": rnd.getrandbits(8)} for _ in range(3500)] + hold(160)
            + (hold(1, start=1) + hold(200)) * 2)


CASES = [
    case("9-2", [SIM + "02-sync-two-ff.v"], [("d", 1)], [("q1", 1), ("q", 1)],
         "sync2 u (.clk(clk), .d_async(d), .q1(q1), .q(q));",
         (0, "r2 <= r1;", "r2 <= d_async;")),
    # クロック B は、クロック A を 6 分周して立ち下がりで作る。2 つの縁が重ならないので、期待値が 1 つに決まる
    case("9-7", [SIM + "07-cdc-bit.v"], [("pulse", 1)], [("clk_b", 1), ("tog", 1), ("naive", 1), ("n_tog", 8), ("n_naive", 8)],
         """reg [1:0] div; reg b; assign clk_b = b;
            always @(negedge clk) if (rst) begin div <= 0; b <= 0; end else if (div == 2) begin div <= 0; b <= ~b; end else div <= div + 1;
            pulse_sync u (.clk_a(clk), .pulse_a(pulse), .clk_b(b), .pulse_b(tog));
            naive_sync v (.pulse_a(pulse), .clk_b(b), .pulse_b(naive));
            reg [7:0] ct, cn; assign n_tog = ct; assign n_naive = cn;
            reg b_d; always @(posedge clk) begin
                b_d <= b;
                if (rst) begin ct <= 0; cn <= 0; end else if (b & ~b_d) begin ct <= ct + tog; cn <= cn + naive; end
            end""",
         (0, "s_b[2] ^ s_b[1]", "s_b[2] & ~s_b[1]"), rates={"pulse": 0.0},
         rows=[{"pulse": int(n % 17 == 0)} for n in range(1023)]),
    case("9-10", [SIM + "10-pipeline.v"], [("d", 32)], [("flat", 32), ("pipe", 32)],
         """reg [255:0] x; initial x = 0; always @(posedge clk) x <= {x[223:0], d};
            sum8 u (.clk(clk), .x(x), .y(flat)); sum8_pipe v (.clk(clk), .x(x), .y(pipe));""",
         (0, "s2[1] <= s1[2] + s1[3];", "s2[1] <= s1[2];")),
    case("9-11", [SIM + "11-reset-sync.v"], [("ok", 1), ("en", 1)], [("rst_n", 1), ("ring", 4)],
         """reg ok_q; always @(posedge clk) ok_q <= ok & ~rst;      // 非同期のリセットへは FF から渡す (2-3 と同じ)
            rst_sync u (.clk(clk), .arst_n(ok_q), .rst_n(rst_n));
            ring4    v (.clk(clk), .en(en), .rst_n({4{rst_n}}), .q(ring));""",
         (0, "r2 <= r1;", "r2 <= 1'b1;"), rates={"ok": 0.93, "en": 0.6}),
    case("9-13", [SIM + "13-io-delay.v"], [("start", 1), ("d", 8)],
         [("ser", 1), ("srclk", 1), ("rclk", 1), ("busy", 1), ("rx", 8), ("q", 8)],
         """reg [7:0] sr, qr; reg s_d, r_d; assign q = qr;            // 74HC595 の代わり (遅れは無い)
            always @(posedge clk) if (rst) begin sr <= 0; qr <= 0; s_d <= 0; r_d <= 0; end else begin
                s_d <= srclk; r_d <= rclk;
                if (srclk & ~s_d) sr <= {sr[6:0], ser};
                if (rclk & ~r_d)  qr <= sr;
            end
            hc595_tx #(.EARLY(1)) u (.clk(clk), .start(start), .data(d), .qh(sr[7]), .ser(ser), .srclk(srclk), .rclk(rclk),
                .rx(rx), .busy(busy));""",
         (0, "sh <= {sh[6:0], 1'b0};", "sh <= {1'b0, sh[7:1]};"), rates={"start": 0.0, "d": 0}, rows=hc595_rows(), depth=4096),
]
