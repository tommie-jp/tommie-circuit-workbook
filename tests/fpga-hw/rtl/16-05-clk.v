// 16-5 の受信・返事・送信に、別の水晶 (MS5351。15-9) で動く相手から ping を送り続け、返事を 1 クロックずつ期待値と比べて数える。
// 合否はここで決めない。数だけを 1 秒に 1 回送り、cases/16-05-clk.py が比べる

// フレームは、線に出る順に下のビットから並べた 86 バイト (プリアンブルと SFD 8・中身 74・FCS 4)。
// 値は Python で組み立てた物。test_hw_eth.py が cases/16-05.py の ping と返事に等しいことを見る
module ping_words (output [687:0] ping_a, ping_b, pong_a, pong_b);
    assign ping_a = 688'hf0f1b50069686766656463626177767574737271706f6e6d6c6b6a6968676665646362610100efbe6b8e0008fb01a8c00a01a8c037a40140004034123c0000450008100000000002020000000002d555555555555555;      // 本文の ping
    assign ping_b = 688'h34b10b7269686766656463626177767574737271706f6e6d6c6b6a6968676665646362616d8eefbefeff0008fb01a8c00a01a8c037a40140004034123c0000450008100000000002020000000002d555555555555555;      // 検査和があふれる ping
    assign pong_a = 688'h785ef97469686766656463626177767574737271706f6e6d6c6b6a6968676665646362610100efbe6b9600000a01a8c0fb01a8c037a40140004034123c0000450008020000000002100000000002d555555555555555;
    assign pong_b = 688'h9a62ff5a69686766656463626177767574737271706f6e6d6c6b6a6968676665646362616d8eefbeff0700000a01a8c0fb01a8c037a40140004034123c0000450008020000000002100000000002d555555555555555;
endmodule

// 相手の役。clk は MS5351 の約 60 MHz で、題の回路の 60 MHz とは無関係。
// 4 回で 1 組: a・b・FCS の壊れた a・b。どの返事も直前と中身が違うので、前のフレームの残りを返せば分かる
module eth_peer #(parameter PERIOD = 14'd9600) (      // 160 us。ping・間・返事を合わせて約 8,900 クロック
    input             clk,
    output reg        line,                           // 題の RXD へ。クロックの変わり目でだけ変わる
    output reg        on,                             // フレームを出している間 1
    output reg        slot,                           // 1 回ごとに裏返る
    output reg [1:0]  kind                            // slot が裏返ったあと 1 回の間、変わらない
);
    localparam [10:0] BITS_END = 11'd1376, ALL_END = 11'd1382;       // 半ビットの数。終わりに 1 を 6 つ (TP_IDL)
    wire [687:0] ping_a, ping_b;
    ping_words u_w (.ping_a(ping_a), .ping_b(ping_b), .pong_a(), .pong_b());
    reg [13:0]  n;
    reg [1:0]   phase;
    reg [10:0]  half;
    reg [687:0] sr;
    initial begin n = 0; phase = 0; half = ALL_END; sr = 0; line = 0; on = 0; slot = 0; kind = 0; end
    wire [1:0] kind_next = kind + 2'd1;
    always @(posedge clk) begin
        on   <= (half < ALL_END);
        line <= (half < BITS_END) ? sr[0] ^ ~half[0] : (half < ALL_END);     // 1 は L→H、0 は H→L
        if (n >= PERIOD - 1) begin
            n <= 14'd0; phase <= 2'd0; half <= 11'd0; slot <= ~slot; kind <= kind_next;
            sr <= kind_next[0] ? ping_b : ping_a ^ {kind_next[1], 687'd0};   // 2 番は FCS の最後の 1 ビットが逆
        end else begin
            n <= n + 14'd1;
            phase <= (phase >= 2'd2) ? 2'd0 : phase + 2'd1;
            if (phase == 2'd2 && half < ALL_END) begin
                half <= half + 11'd1;
                if (half[0]) sr <= sr >> 1;
            end
        end
    end
endmodule

// 返事を 1 クロックずつ期待値と比べ、1 回ごとに 4 つのどれか 1 つに数える
module reply_count (
    input             clk, rst,
    input             tx_p, tx_m,
    input             line, on, slot,                 // 相手のクロックで変わる。2 段以上で受ける
    input      [1:0]  kind,                           // 段を通さない。slot と同時に変わり、そのあと 160 us 変わらないので、slot を受けてから読む
    output reg [31:0] ok,                             // 正しい返事が 1 個
    output reg [31:0] silent,                         // 返事が来ない
    output reg [31:0] ignored,                        // 壊れたフレームに答えなかった (正しい)
    output reg [31:0] wrong,                          // 波形が違う・2 個来た・壊れたフレームに答えた
    output reg [31:0] stamp,                          // 最後に数えた瞬間のクロックの番号
    output reg [31:0] gap_min, gap_max,               // 直前の 1 秒の、受け終わりから返事までのクロック数
    output reg [31:0] odd                             // 相手の線の変わり目の間隔が、3 でも 6 でもなく見えた回数 (位相がずれた跡)
);
    localparam [10:0] BITS_END = 11'd1376, ALL_END = 11'd1382;
    wire [687:0] pong_a, pong_b;
    ping_words u_w (.ping_a(), .ping_b(), .pong_a(pong_a), .pong_b(pong_b));

    reg [2:0] slots, ons, lines;
    reg       p, m;
    always @(posedge clk) begin
        slots <= {slots[1:0], slot}; ons <= {ons[1:0], on}; lines <= {lines[1:0], line};
        p <= tx_p; m <= tx_m;
    end
    wire tick = slots[2] != slots[1];

    // ---- 返事の波形。出始めてから、終わりの印 (TP_IDL) までの全部のクロックを比べる
    reg         comparing, is_bad, is_valid;
    reg [1:0]   phase, kind_now, bursts;
    reg [10:0]  half;
    reg [687:0] sr;
    wire        act     = p | m;
    wire        begins  = act && !comparing;
    wire [687:0] word   = kind_now[0] ? pong_b : pong_a;
    wire        want    = begins ? ~word[0] : (half < BITS_END) ? sr[0] ^ ~half[0] : 1'b1;
    wire        differs = (begins || comparing) && {p, m} != {want, ~want};
    always @(posedge clk)
        if (rst || tick) begin
            comparing <= 1'b0; phase <= 2'd0; half <= 11'd0; bursts <= 2'd0; is_bad <= 1'b0;
        end else begin
            if (differs) is_bad <= 1'b1;
            if (begins) begin
                comparing <= 1'b1; phase <= 2'd1; half <= 11'd0; sr <= word;
                if (bursts != 2'd3) bursts <= bursts + 2'd1;
            end else if (comparing) begin
                phase <= (phase == 2'd2) ? 2'd0 : phase + 2'd1;
                if (phase == 2'd2) begin
                    half <= half + 11'd1;
                    if (half[0]) sr <= sr >> 1;
                    if (half == ALL_END - 11'd1) comparing <= 1'b0;
                end
            end
        end

    // ---- 1 回の終わりに数える。途中で切れた返事 (comparing のまま) も wrong
    reg [31:0] now;
    wire is_one = (bursts == 2'd1) && !is_bad && !comparing;
    always @(posedge clk)
        if (rst) begin
            ok <= 0; silent <= 0; ignored <= 0; wrong <= 0; stamp <= 0; now <= 0; is_valid <= 1'b0; kind_now <= 2'd0;
        end else begin
            now <= now + 32'd1;
            if (tick) begin
                kind_now <= kind; is_valid <= 1'b1; stamp <= now;       // kind は、slot が 2 段を通る間に落ち着いている
                if (is_valid) begin
                    if (kind_now == 2'd2) begin
                        if (bursts == 2'd0) ignored <= ignored + 32'd1; else wrong <= wrong + 32'd1;
                    end else if (bursts == 2'd0) silent <= silent + 32'd1;
                    else if (is_one) ok <= ok + 32'd1;
                    else wrong <= wrong + 32'd1;
                end
            end
        end

    // ---- 受け終わりから返事まで。1 秒ごとに控えて数え直す (クロックを替えた瞬間の乱れを残さない)
    reg [15:0] gap, low, high;
    reg [25:0] sec;
    always @(posedge clk)
        if (rst) begin
            gap <= 16'd0; low <= 16'hFFFF; high <= 16'd0; sec <= 26'd0; gap_min <= 0; gap_max <= 0;
        end else begin
            gap <= ons[1] ? 16'd0 : (&gap) ? gap : gap + 16'd1;
            if (sec == 26'd59_999_999) begin
                sec <= 26'd0; gap_min <= low; gap_max <= high; low <= 16'hFFFF; high <= 16'd0;
            end else begin
                sec <= sec + 26'd1;
                if (begins && gap < low)  low  <= gap;
                if (begins && gap > high) high <= gap;
            end
        end

    // ---- 変わり目の間隔。クロックが同じなら 3 か 6 にしかならない
    reg [3:0] since;
    always @(posedge clk)
        if (rst) begin since <= 4'd15; odd <= 0; end
        else if (lines[2] != lines[1]) begin
            since <= 4'd1;
            if (since < 4'd12 && since != 4'd3 && since != 4'd6) odd <= odd + 32'd1;
        end else if (since != 4'd15) since <= since + 4'd1;
endmodule

module hw_top (input clk, clk1, output txd);
    wire clk60, locked;
`ifdef SYNTHESIS
    pll60 u_pll (.clock_in(clk), .clock_out(clk60), .locked(locked));
`else
    assign clk60 = clk, locked = 1'b1;                // 試験台が 60 MHz を入れる
`endif
    reg [1:0] lock;
    reg [7:0] por;
    initial begin lock = 0; por = 0; end
    wire rst = !por[7];
    always @(posedge clk60) begin
        lock <= {lock[0], locked};
        por  <= !lock[1] ? 8'd0 : por[7] ? por : por + 8'd1;
    end

    wire       line, on, slot, tx_p, tx_m;
    wire [1:0] kind;
    eth_peer u_peer (.clk(clk1), .line(line), .on(on), .slot(slot), .kind(kind));

    // ここから 3 つは 06-fpga/16-ethernet-10base-t/sim/05-arp-ping-20k.v と同じつなぎ方
    wire        rx_sof, rx_valid, rx_eof, tx_start, tx_busy;
    wire [7:0]  rx_data, rd_data;
    wire [10:0] tx_len, rd_idx;
    eth_rx u_rx (.clk(clk60), .rst(rst), .rxd(line), .rx_active(), .rx_sof(rx_sof),
        .rx_data(rx_data), .rx_valid(rx_valid), .rx_eof(rx_eof));
    eth_reply u_reply (.clk(clk60), .rst(rst), .rx_sof(rx_sof), .rx_data(rx_data), .rx_valid(rx_valid), .rx_eof(rx_eof),
        .tx_start(tx_start), .tx_len(tx_len), .rd_idx(rd_idx), .rd_data(rd_data), .tx_busy(tx_busy), .replied());
    eth_tx u_tx (.clk(clk60), .rst(rst), .start(tx_start), .len(tx_len),
        .rd_idx(rd_idx), .rd_data(rd_data), .tx_p(tx_p), .tx_m(tx_m), .busy(tx_busy));

    wire [31:0] ok, silent, ignored, wrong, stamp, gap_min, gap_max, odd;
    reply_count u_count (.clk(clk60), .rst(rst), .tx_p(tx_p), .tx_m(tx_m), .line(line), .on(on), .slot(slot), .kind(kind),
        .ok(ok), .silent(silent), .ignored(ignored), .wrong(wrong), .stamp(stamp), .gap_min(gap_min), .gap_max(gap_max), .odd(odd));
    hw_report #(.ID_LEN(8), .ID("16-5-clk"), .N(9), .CLK_HZ(60_000_000), .EVERY(60_000_000),
                .NAMES({"     odd", "  gapmax", "  gapmin", "   stamp", "   wrong", " ignored", "  silent", "      ok", "   build"})) u_rep (
        .clk(clk60), .values({odd, gap_max, gap_min, stamp, wrong, ignored, silent, ok, `HW_BUILD}), .txd(txd), .busy());
endmodule
