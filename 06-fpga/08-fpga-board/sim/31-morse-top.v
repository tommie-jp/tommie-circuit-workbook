// Tang Nano 20K の最上位。USB シリアル (115 200 bps) で受けた字を、モールス符号にしてスピーカーで鳴らす。
//   - 速さは 15 WPM (1 単位 = 短点 = 80 ms)、音は約 710 Hz
//   - 短点 1・長点 3 単位、符号の中の間 1・字の間 3・語の間 7 単位 (国際モールス符号、ITU-R M.1677)
//   - 受けた字は 16 字の FIFO にためる。鳴らし始めた字を PC へ送り返す (どこまで鳴ったかが端末で分かる)
//   - A〜Z (小文字も)・0〜9・空白を鳴らす。ほかの字は読み飛ばす
//   - キークリックフィルタ: 音の大きさを 256 標本 (5.46 ms) かけて滑らかに上げ下げする
//   - LED0 は実行中の印で点滅、LED1 は鳴らす字が残っている間、LED2 は音が出ている間に点く。S2 で始めの状態に戻る
//   - ボードの RGB LED は送信ランプ: 音が出ている間は赤 (8-32 と同じ)
// 部品: uart_rx (7-2)・uart_tx (7-1)・fifo8 (7-10)・ws2812_tx (7-12)・i2s_tx (15-10)。矩形波は 8-29 と同じ
module top #(
    parameter [13:0] UNIT  = 14'd3750,  // 1 単位の標本の数。3 750 ÷ 46 875 = 80 ms (15 WPM)
    parameter [5:0]  HALF  = 6'd33,     // 音の半周期の標本の数。46 875 ÷ (2 × 33) = 710.2 Hz
    parameter [14:0] BLINK = 15'd23438, // LED0 の点滅の半周期。0.5 秒
    parameter        CLK_HZ = 27_000_000, // クロックの周波数と UART の速さ (実機テストで UART を速めるため)
    parameter        BAUD   = 115_200
) (
    input        clk,                   // 4 番ピン。ボードの 27 MHz
    input        s2,                    // 87 番ピン。ボタン S2 (押すと 1)。始めの状態に戻る
    input        rxd,                   // 70 番ピン。PC → FPGA (ボードの USB シリアル)
    output       txd,                   // 69 番ピン。FPGA → PC
    output       pa_en,                 // 51 番ピン
    output       bclk,                  // 56 番ピン
    output       lrclk,                 // 55 番ピン
    output       din,                   // 54 番ピン
    output       rgb,                   // 79 番ピン。ボードの RGB LED (WS2812) の DIN
    output [5:0] led_n                  // 15〜20 番ピン。ボードの LED (0 で点く)
);
    // 字から符号: {長さ 3 ビット, 符号 5 ビット}。符号は左詰めで、1 つめの要素が 4 番。0 が短点、1 が長点。長さ 0 は表に無い字
    function [7:0] morse(input [7:0] c);
        case (c)
            "A": morse = {3'd2, 5'b01000};  "B": morse = {3'd4, 5'b10000};  "C": morse = {3'd4, 5'b10100};
            "D": morse = {3'd3, 5'b10000};  "E": morse = {3'd1, 5'b00000};  "F": morse = {3'd4, 5'b00100};
            "G": morse = {3'd3, 5'b11000};  "H": morse = {3'd4, 5'b00000};  "I": morse = {3'd2, 5'b00000};
            "J": morse = {3'd4, 5'b01110};  "K": morse = {3'd3, 5'b10100};  "L": morse = {3'd4, 5'b01000};
            "M": morse = {3'd2, 5'b11000};  "N": morse = {3'd2, 5'b10000};  "O": morse = {3'd3, 5'b11100};
            "P": morse = {3'd4, 5'b01100};  "Q": morse = {3'd4, 5'b11010};  "R": morse = {3'd3, 5'b01000};
            "S": morse = {3'd3, 5'b00000};  "T": morse = {3'd1, 5'b10000};  "U": morse = {3'd3, 5'b00100};
            "V": morse = {3'd4, 5'b00010};  "W": morse = {3'd3, 5'b01100};  "X": morse = {3'd4, 5'b10010};
            "Y": morse = {3'd4, 5'b10110};  "Z": morse = {3'd4, 5'b11000};
            "0": morse = {3'd5, 5'b11111};  "1": morse = {3'd5, 5'b01111};  "2": morse = {3'd5, 5'b00111};
            "3": morse = {3'd5, 5'b00011};  "4": morse = {3'd5, 5'b00001};  "5": morse = {3'd5, 5'b00000};
            "6": morse = {3'd5, 5'b10000};  "7": morse = {3'd5, 5'b11000};  "8": morse = {3'd5, 5'b11100};
            "9": morse = {3'd5, 5'b11110};
            default: morse = 8'h00;
        endcase
    endfunction

    // 書き込んだ直後の 8 クロックはリセット (8-26 と同じ。uart_rx を決まった状態から始める)。S2 もリセット
    reg [3:0] por;
    reg [1:0] b2;
    initial begin por = 4'd0; b2 = 2'b00; end
    always @(posedge clk) begin
        if (!por[3]) por <= por + 4'd1;
        b2 <= {b2[0], s2};
    end
    wire rst = !por[3] || b2[1];

    // PC から受けて FIFO へ
    wire [7:0] rx_data, q;
    wire       rx_valid, rx_err, rx_smp, full, empty;
    wire [4:0] level;
    wire       pop;
    uart_rx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_rx (
        .clk(clk), .rst(rst), .rxd(rxd), .data(rx_data), .valid(rx_valid), .frame_err(rx_err), .sample(rx_smp));
    fifo8 #(.AW(4)) u_fifo (
        .clk(clk), .rst(rst), .push(rx_valid), .din(rx_data), .pop(pop), .dout(q), .full(full), .empty(empty), .count(level));

    // 字の大文字・符号・空白か
    wire [7:0] up    = (q >= "a" && q <= "z") ? q - 8'd32 : q;
    wire [7:0] code  = morse(up);
    wire       space = (q == " ");
    wire       known = (code[7:5] != 3'd0) || space;

    localparam [1:0] IDLE = 2'd0, ON = 2'd1, OFF = 2'd2;
    reg [1:0]  state;
    reg [2:0]  len, idx;                // 符号の長さと、次に鳴らす要素の番号
    reg [4:0]  pat;                     // 符号 (左詰め)
    reg [13:0] rem_lo;                  // 1 単位の中の残り
    reg [2:0]  rem_u;                   // 残りの単位の数 - 1
    reg [5:0]  nfr;
    reg        hi;
    reg [8:0]  env;                     // キークリックフィルタの包絡線 (0〜256)。音の大きさは amp
    reg [15:0] sample;
    reg [14:0] bcnt;
    reg        blink;
    wire       tick;
    initial begin
        state = IDLE; len = 3'd0; idx = 3'd0; pat = 5'd0; rem_lo = 14'd0; rem_u = 3'd0;
        nfr = 6'd0; hi = 1'b0; env = 9'd0; sample = 16'd0; bcnt = 15'd0; blink = 1'b1;
    end

    assign pop = tick && (state == IDLE) && !empty;   // 1 標本に 1 回まで取り出す
    wire   tone = (state == ON);

    // 包絡線から音の大きさ: 2048 × (3t² − 2t³)、t = env ÷ 256。二乗余弦 (1 − cos πt) ÷ 2 とほぼ同じ形で、両端の傾きが 0
    wire [17:0] e2  = env * env;
    wire [26:0] e3  = e2 * env;
    /* verilator lint_off UNUSEDSIGNAL */
    wire [27:0] s3  = 28'd768 * e2 - {e3, 1'b0};  // 2^24 × (3t² − 2t³)。下の 13 ビットは捨てる
    /* verilator lint_on UNUSEDSIGNAL */
    wire [11:0] amp = s3[24:13];                   // ÷ 2^13 で 0〜2048
    wire   done = (rem_lo == 14'd0) && (rem_u == 3'd0);  // 今の要素か間が終わった

    // n 単位を待つ: rem_u = n - 1、rem_lo = UNIT - 1 から数え下げる
    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE; len <= 3'd0; idx <= 3'd0; pat <= 5'd0; rem_lo <= 14'd0; rem_u <= 3'd0;
            nfr <= 6'd0; hi <= 1'b0; env <= 9'd0; sample <= 16'd0; bcnt <= 15'd0; blink <= 1'b1;
        end else if (tick) begin
            if (bcnt == BLINK - 15'd1) begin bcnt <= 15'd0; blink <= ~blink; end
            else bcnt <= bcnt + 15'd1;

            case (state)
                IDLE: if (!empty && known) begin
                    rem_lo <= UNIT - 14'd1;
                    if (space) begin                      // 語の間: 前の字の後の 3 単位に 4 単位を足して 7
                        rem_u <= 3'd3; state <= OFF; len <= 3'd0; idx <= 3'd0;
                    end else begin                        // 1 つめの要素を鳴らす
                        len <= code[7:5]; pat <= code[4:0]; idx <= 3'd1;
                        rem_u <= code[4] ? 3'd2 : 3'd0;   // 長点 3 単位、短点 1 単位
                        state <= ON;
                    end
                end
                ON: if (done) begin                       // 要素を鳴らし終えた。間を置く
                    rem_lo <= UNIT - 14'd1;
                    rem_u  <= (idx == len) ? 3'd2 : 3'd0; // 字の終わりなら 3 単位、途中なら 1 単位
                    state  <= OFF;
                end else if (rem_lo == 14'd0) begin
                    rem_lo <= UNIT - 14'd1; rem_u <= rem_u - 3'd1;
                end else
                    rem_lo <= rem_lo - 14'd1;
                default: if (done) begin                  // OFF: 間を置き終えた
                    if (idx == len) state <= IDLE;        // 字の終わり (語の間も len = idx = 0)
                    else begin                            // 次の要素
                        rem_lo <= UNIT - 14'd1;
                        rem_u  <= pat[3'd4 - idx] ? 3'd2 : 3'd0;
                        idx    <= idx + 3'd1;
                        state  <= ON;
                    end
                end else if (rem_lo == 14'd0) begin
                    rem_lo <= UNIT - 14'd1; rem_u <= rem_u - 3'd1;
                end else
                    rem_lo <= rem_lo - 14'd1;
            endcase

            // キークリックフィルタ: 音を急に入り切りすると「プチッ」と鳴り、帯域も広がる。
            // 包絡線 env を 1 標本に 1 ずつ上げ下げし、256 標本 (5.46 ms) かけて大きさを 0 と 2048 の間で滑らかに変える
            if (tone) begin if (env != 9'd256) env <= env + 9'd1; end
            else if (env != 9'd0) env <= env - 9'd1;
            if (tone || env != 9'd0) begin                // 矩形波 (8-29 と同じ)。止まり際は包絡線が 0 になるまで鳴らす
                sample <= hi ? {4'd0, amp} : -{4'd0, amp};
                if (nfr == HALF - 6'd1) begin nfr <= 6'd0; hi <= ~hi; end
                else nfr <= nfr + 6'd1;
            end else begin
                nfr <= 6'd0; hi <= 1'b0; sample <= 16'd0;
            end
        end
    end

    // 鳴らし始めた字を PC へ送り返す (小文字は大文字にして)
    wire tx_busy;
    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(up), .start(pop && known), .txd(txd), .busy(tx_busy));

    // RGB LED: 音が出ている間は赤 (明るさは 255 の約 1/8。15-1 と同じ)、ほかは消す。送り終えたら今の色を送り直す (約 331 µs ごと)
    wire ws_busy, ws_done;
    reg  ws_start;
    initial ws_start = 1'b0;
    always @(posedge clk) ws_start <= !rst && !ws_busy && !ws_start;
    ws2812_tx u_ws (.clk(clk), .rst(rst), .start(ws_start), .grb({8'd0, tone ? 8'd31 : 8'd0, 8'd0}),
                    .dout(rgb), .busy(ws_busy), .done(ws_done));

    i2s_tx u_i2s (.clk(clk), .left(sample), .right(sample),
                  .bclk(bclk), .lrclk(lrclk), .din(din), .tick(tick));

    assign pa_en = 1'b1;
    assign led_n = ~{3'b000, tone, (state != IDLE) || !empty, blink};

    wire unused = &{1'b0, rx_err, rx_smp, full, level, tx_busy, ws_done};
endmodule
