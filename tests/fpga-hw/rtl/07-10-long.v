// 7-10 の echo_fifo_top に、字の間をあけずに 2000 字を送り、返った字と、あふれ始める字を数える。7-2 の受信も同じ字で試す。
// クロックは 27 MHz で、本文の 13 us のクロックより 351 倍速い。1 ビットのクロック数 (16) は本文と同じなので、字の数も同じになる

// 送り手。1 ビットの長さを 100 分の 1 クロック単位で決め、0x00, 0x01, … を COUNT 字送る
module long_sender #(
    parameter integer BIT100 = 1600,          // 1 ビットの長さ。1600 = 16 クロック
    parameter integer COUNT  = 2000
) (
    input             clk, rst,
    output reg        line,
    output reg [11:0] sent                    // ストップビットまで送り終えた字の数
);
    reg [6:0]  wait_cnt;                      // 始めるまでの休み (5 ビットぶん)
    reg [11:0] acc;                           // 今のビットの残り (100 分の 1 クロック)
    reg [3:0]  nbit;                          // 今のビット (0 = スタート、1〜8 = 字、9 = ストップ)
    reg        is_on;
    wire       is_end  = acc < 12'd100;       // このクロックで今のビットが終わる
    wire [3:0] next_bit = (nbit == 4'd9) ? 4'd0 : nbit + 4'd1;
    always @(posedge clk)
        if (rst) begin
            line <= 1'b1; sent <= 12'd0; wait_cnt <= 7'd0; acc <= 12'd0; nbit <= 4'd9; is_on <= 1'b0;
        end else if (!is_on) begin
            wait_cnt <= wait_cnt + 7'd1;
            if (wait_cnt == 7'd80) begin
                is_on <= 1'b1; nbit <= 4'd0; line <= 1'b0; acc <= BIT100[11:0] - 12'd100;
            end
        end else if (sent != COUNT[11:0]) begin
            acc <= is_end ? acc + BIT100[11:0] - 12'd100 : acc - 12'd100;
            if (is_end) begin
                nbit <= next_bit;
                if (nbit == 4'd9) sent <= sent + 12'd1;
                if (nbit == 4'd9) line <= (sent == COUNT[11:0] - 12'd1);
                else              line <= (next_bit == 4'd9) ? 1'b1 : sent[nbit[2:0]];
            end
        end
endmodule

// 送り手 → 題の回路 → 返った字の照合。飛んだ字は落とした字として数える (sim/10-fifo-echo-tb.v と同じ数え方)
module long_echo #(
    parameter integer BIT100 = 1600,
    parameter integer COUNT  = 2000,
    parameter integer AW     = 4
) (
    input             clk, rst,
    output     [31:0] counts,                 // {落とした字, 返った字}
    output     [31:0] marks                   // {FIFO の最大, err が立ったときに送り終えていた字。立たなければ 0xFFFF}
);
    wire        line, txd, err;
    wire [AW:0] level;
    wire [11:0] sent;
    long_sender #(.BIT100(BIT100), .COUNT(COUNT)) u_send (.clk(clk), .rst(rst), .line(line), .sent(sent));
    echo_fifo_top #(.CLK_HZ(16), .BAUD(1), .AW(AW)) u_dut (
        .clk(clk), .rst(rst), .rxd(line), .txd(txd), .smp(), .err(err), .level(level));

    wire [7:0] data;
    wire       valid;
    uart_rx #(.CLK_HZ(16), .BAUD(1)) u_back (
        .clk(clk), .rst(rst), .rxd(txd), .data(data), .valid(valid), .frame_err(), .sample());
    reg [15:0] back, drop, first, top_level;
    reg [7:0]  want;
    wire [7:0] gap = data - want;
    always @(posedge clk)
        if (rst) begin
            back <= 16'd0; drop <= 16'd0; first <= 16'hFFFF; top_level <= 16'd0; want <= 8'd0;
        end else begin
            if (valid) begin
                back <= back + 16'd1; drop <= drop + {8'd0, gap}; want <= data + 8'd1;
            end
            if (err && first == 16'hFFFF) first <= {4'd0, sent};
            if ({{(15 - AW){1'b0}}, level} > top_level) top_level <= {{(15 - AW){1'b0}}, level};
        end
    assign counts = {drop, back};
    assign marks  = {top_level, first};
endmodule

// 7-2 の受信だけ。本文の「27 MHz で 9600 bps」のとおりの速さで、7-1 の uart_tx から 256 字を受ける
module long_rx (
    input             clk, rst,
    output reg [31:0] result                  // {違った字とフレームエラー, 受けた字}
);
    wire       txd, busy, valid, frame_err;
    wire [7:0] data;
    reg        start;
    reg [8:0]  n;
    uart_tx #(.CLK_HZ(27_000_000), .BAUD(9600)) u_tx (
        .clk(clk), .rst(rst), .data(n[7:0]), .start(start), .txd(txd), .busy(busy));
    uart_rx #(.CLK_HZ(27_000_000), .BAUD(9600)) u_rx (
        .clk(clk), .rst(rst), .rxd(txd), .data(data), .valid(valid), .frame_err(frame_err), .sample());
    reg was_busy;
    always @(posedge clk)
        if (rst) begin
            start <= 1'b0; n <= 9'd0; was_busy <= 1'b0; result <= 32'd0;
        end else begin
            was_busy <= busy;
            start    <= !busy && !start && !was_busy && !n[8];
            if (was_busy && !busy) n <= n + 9'd1;
            if (valid) result <= {result[31:16] + {15'd0, frame_err || data != result[7:0]}, result[15:0] + 16'd1};
        end
endmodule

module hw_top (input clk, output txd);
    reg [3:0] por;
    initial por = 4'd0;
    wire rst = !por[3];
    always @(posedge clk) if (rst) por <= por + 4'd1;

    wire [31:0] c0, m0, c1, m1, c2, m2, c3, m3, c4, m4, rx;
    long_echo #(.BIT100(1600)) u0 (.clk(clk), .rst(rst), .counts(c0), .marks(m0));                    // ずれ 0
    long_echo #(.BIT100(1584)) u1 (.clk(clk), .rst(rst), .counts(c1), .marks(m1));                    // 1 % 速い
    long_echo #(.BIT100(1536)) u2 (.clk(clk), .rst(rst), .counts(c2), .marks(m2));                    // 4 % 速い
    long_echo #(.BIT100(1664)) u3 (.clk(clk), .rst(rst), .counts(c3), .marks(m3));                    // 4 % 遅い
    long_echo #(.BIT100(1600), .COUNT(256), .AW(1)) u4 (.clk(clk), .rst(rst), .counts(c4), .marks(m4));  // FIFO 2 字
    long_rx u5 (.clk(clk), .rst(rst), .result(rx));
    hw_report #(.ID_LEN(9), .ID("7-10-long"), .N(12),
                .NAMES({"      rx", "  m_tiny", "  c_tiny", "  m_slow", "  c_slow", " m_fast4", " c_fast4",
                        " m_fast1", " c_fast1", "  m_even", "  c_even", "   build"})) u_rep (
        .clk(clk), .values({rx, m4, c4, m3, c3, m2, c2, m1, c1, m0, c0, `HW_BUILD}), .txd(txd), .busy());
endmodule
