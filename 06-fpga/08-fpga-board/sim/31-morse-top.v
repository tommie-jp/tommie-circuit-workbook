// Tang Nano 20K の最上位。USB シリアル (115 200 bps) で受けた字を、モールス符号にしてスピーカーで鳴らす。
//   - 速さは 15 WPM (1 単位 = 短点 = 80 ms)、音は約 710 Hz
//   - 短点 1・長点 3 単位、符号の中の間 1・字の間 3・語の間 7 単位 (国際モールス符号、ITU-R M.1677)
//   - 受けた字は 16 字の FIFO にためる。鳴らし始めた字を PC へ送り返す (どこまで鳴ったかが端末で分かる)
//   - A〜Z (小文字も)・0〜9・? - /・空白と、略符号 BK ([)・SK (]) を鳴らす。ほかの字は読み飛ばす
//   - 動き出すとすぐ、例 (有名な電文とアマチュア無線の交信) を 1 番から順に鳴らす。例の間は 1 秒あけ、最後の次は 1 番へ。
//     S2 を押すと止まり、シリアルの字を鳴らす (例を鳴らしている間に受けた字は FIFO にたまっていて、その後に鳴る)。
//     もう一度押すと、例を 1 番から鳴らし直す
//   - LED0 は実行中の印で点滅。LED1〜LED5 は鳴らしている例の番号を 2 進数で出す (LED1 が最下位)
//   - RGB LED (WS2812) は、音が出ている間だけ赤く点く。S1 で始めの状態に戻る
// 部品: uart_rx (7-2)・uart_tx (7-1)・fifo8 (7-10)・ws2812_tx (7-12)・i2s_tx (15-10)。矩形波は 8-29 と同じ
module top #(
    parameter [13:0] UNIT  = 14'd3750,  // 1 単位の標本の数。3 750 ÷ 46 875 = 80 ms (15 WPM)
    parameter [5:0]  HALF  = 6'd33,     // 音の半周期の標本の数。46 875 ÷ (2 × 33) = 710.2 Hz
    parameter [14:0] BLINK = 15'd23438, // LED0 の点滅の半周期。0.5 秒
    parameter [15:0] PAUSE = 16'd46875, // 例の間に足す休み。1 秒
    parameter [8:0]  DEB   = 9'd469,    // S2 を読む間隔。0.01 秒 (チャタリングをまたぐ)
    parameter        EXAMPLES = "examples.hex",   // 例の表のファイル
    parameter        CLK_HZ = 27_000_000, // クロックの周波数と UART の速さ (実機テストで UART を速めるため)
    parameter        BAUD   = 115_200
) (
    input        clk,                   // 4 番ピン。ボードの 27 MHz
    input        s1,                    // 88 番ピン。ボタン S1 (押すと 1)。始めの状態に戻る
    input        s2,                    // 87 番ピン。ボタン S2 (押すと 1)。例を止める・鳴らし直す
    input        rxd,                   // 70 番ピン。PC → FPGA (ボードの USB シリアル)
    output       txd,                   // 69 番ピン。FPGA → PC
    output       pa_en,                 // 51 番ピン
    output       bclk,                  // 56 番ピン
    output       lrclk,                 // 55 番ピン
    output       din,                   // 54 番ピン
    output       rgb,                   // 79 番ピン。ボードの RGB LED (WS2812) の DIN
    output [5:0] led_n                  // 15〜20 番ピン。ボードの LED (0 で点く)
);
    // 字から符号: {長さ 3 ビット, 符号 7 ビット}。符号は左詰めで、1 つめの要素が 6 番。0 が短点、1 が長点。長さ 0 は表に無い字
    // BK・SK は字の間をあけずに続けて送る略符号なので、1 字として表に入れる ([ と ])
    function [9:0] morse(input [7:0] c);
        case (c)
            "A": morse = {3'd2, 7'b0100000};  "B": morse = {3'd4, 7'b1000000};  "C": morse = {3'd4, 7'b1010000};
            "D": morse = {3'd3, 7'b1000000};  "E": morse = {3'd1, 7'b0000000};  "F": morse = {3'd4, 7'b0010000};
            "G": morse = {3'd3, 7'b1100000};  "H": morse = {3'd4, 7'b0000000};  "I": morse = {3'd2, 7'b0000000};
            "J": morse = {3'd4, 7'b0111000};  "K": morse = {3'd3, 7'b1010000};  "L": morse = {3'd4, 7'b0100000};
            "M": morse = {3'd2, 7'b1100000};  "N": morse = {3'd2, 7'b1000000};  "O": morse = {3'd3, 7'b1110000};
            "P": morse = {3'd4, 7'b0110000};  "Q": morse = {3'd4, 7'b1101000};  "R": morse = {3'd3, 7'b0100000};
            "S": morse = {3'd3, 7'b0000000};  "T": morse = {3'd1, 7'b1000000};  "U": morse = {3'd3, 7'b0010000};
            "V": morse = {3'd4, 7'b0001000};  "W": morse = {3'd3, 7'b0110000};  "X": morse = {3'd4, 7'b1001000};
            "Y": morse = {3'd4, 7'b1011000};  "Z": morse = {3'd4, 7'b1100000};  "0": morse = {3'd5, 7'b1111100};
            "1": morse = {3'd5, 7'b0111100};  "2": morse = {3'd5, 7'b0011100};  "3": morse = {3'd5, 7'b0001100};
            "4": morse = {3'd5, 7'b0000100};  "5": morse = {3'd5, 7'b0000000};  "6": morse = {3'd5, 7'b1000000};
            "7": morse = {3'd5, 7'b1100000};  "8": morse = {3'd5, 7'b1110000};  "9": morse = {3'd5, 7'b1111000};
            "?": morse = {3'd6, 7'b0011000};  "-": morse = {3'd6, 7'b1000010};  "/": morse = {3'd5, 7'b1001000};
            "[": morse = {3'd7, 7'b1000101};  "]": morse = {3'd6, 7'b0001010};
            default: morse = 10'd0;
        endcase
    endfunction

    localparam EWORDS = 338;              // 例の表の語の数 (表の終わりの 00 を含む)
    // 例の表。1 語 8 ビットで 1 字 (ASCII)。0A で例の終わり、00 で表の終わり
    reg [7:0] erom [0:511];
    initial $readmemh(EXAMPLES, erom, 0, EWORDS - 1);

    // 書き込んだ直後の 8 クロックはリセット (8-26 と同じ。uart_rx を決まった状態から始める)。S1 もリセット
    reg [3:0] por;
    reg [1:0] b1, b2;
    initial begin por = 4'd0; b1 = 2'b00; b2 = 2'b00; end
    always @(posedge clk) begin
        if (!por[3]) por <= por + 4'd1;
        b1 <= {b1[0], s1};
        b2 <= {b2[0], s2};
    end
    wire rst = !por[3] || b1[1];

    // PC から受けて FIFO へ
    wire [7:0] rx_data, q;
    wire       rx_valid, rx_err, rx_smp, full, empty;
    wire [4:0] level;
    wire       pop;
    uart_rx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_rx (
        .clk(clk), .rst(rst), .rxd(rxd), .data(rx_data), .valid(rx_valid), .frame_err(rx_err), .sample(rx_smp));
    fifo8 #(.AW(4)) u_fifo (
        .clk(clk), .rst(rst), .push(rx_valid), .din(rx_data), .pop(pop), .dout(q), .full(full), .empty(empty), .count(level));

    // 次に鳴らす字: 例を鳴らしている間は例の表から、ほかは FIFO から
    reg        demo;                    // 1 で例を鳴らしている (動き出した時は 1)
    reg [8:0]  eaddr;                   // 例の表の番地
    reg [7:0]  ech;                     // 例の表から読んだ字 (クロックで読む)
    reg [4:0]  ex;                      // 例の番号 (1〜)
    always @(posedge clk) ech <= erom[eaddr];

    wire [7:0] c     = demo ? ech : q;
    wire       have  = demo ? 1'b1 : !empty;
    wire [7:0] up    = (c >= "a" && c <= "z") ? c - 8'd32 : c;
    wire [9:0] code  = morse(up);
    wire       space = (c == " ");
    wire       known = (code[9:7] != 3'd0) || space;
    wire       eol   = demo && (ech == 8'h0A);     // 例の終わり

    localparam [1:0] IDLE = 2'd0, ON = 2'd1, OFF = 2'd2, REST = 2'd3;
    reg [1:0]  state;
    reg [2:0]  len, idx;                // 符号の長さと、次に鳴らす要素の番号
    reg [6:0]  pat;                     // 符号 (左詰め)
    reg [13:0] rem_lo;                  // 1 単位の中の残り
    reg [2:0]  rem_u;                   // 残りの単位の数 - 1
    reg [15:0] rest;                    // 例の間の休みの残り
    reg [5:0]  nfr;
    reg        hi;
    reg [8:0]  env;                     // キークリックフィルタの包絡線 (0〜256)。音の大きさは shape(env)
    reg [15:0] sample;
    reg [14:0] bcnt;
    reg        blink;
    reg [8:0]  dcnt;                    // S2 を読む間隔を数える
    reg        btn, press;              // 10 ms ごとに読んだ S2、押した瞬間
    reg [7:0]  tx_ch;                   // PC へ送り返す字
    reg        tx_go;
    wire       tick;
    initial begin
        state = IDLE; len = 3'd0; idx = 3'd0; pat = 7'd0; rem_lo = 14'd0; rem_u = 3'd0; rest = 16'd0;
        nfr = 6'd0; hi = 1'b0; env = 9'd0; sample = 16'd0; bcnt = 15'd0; blink = 1'b1;
        dcnt = 9'd0; btn = 1'b0; press = 1'b0; demo = 1'b1; eaddr = 9'd0; ech = 8'd0; ex = 5'd1; tx_ch = 8'd0; tx_go = 1'b0;
    end

    assign pop = tick && !demo && !press && (state == IDLE) && !empty;   // FIFO から 1 標本に 1 回まで取り出す
    wire   take = tick && !press && (state == IDLE) && have;             // 次の字を取る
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
        tx_go <= 1'b0;
        if (rst) begin
            state <= IDLE; len <= 3'd0; idx <= 3'd0; pat <= 7'd0; rem_lo <= 14'd0; rem_u <= 3'd0; rest <= 16'd0;
            nfr <= 6'd0; hi <= 1'b0; env <= 9'd0; sample <= 16'd0; bcnt <= 15'd0; blink <= 1'b1;
            dcnt <= 9'd0; btn <= 1'b0; press <= 1'b0; demo <= 1'b1; eaddr <= 9'd0; ex <= 5'd1;
        end else if (tick) begin
            if (bcnt == BLINK - 15'd1) begin bcnt <= 15'd0; blink <= ~blink; end
            else bcnt <= bcnt + 15'd1;

            // S2 は 10 ms ごとに読む。前に読んだ値が 0 で今が 1 なら、押した瞬間
            press <= 1'b0;
            if (dcnt == DEB - 9'd1) begin
                dcnt  <= 9'd0;
                btn   <= b2[1];
                press <= b2[1] & ~btn;
            end else
                dcnt <= dcnt + 9'd1;

            if (press) begin                              // 例を止める・1 番から鳴らし直す。鳴りかけの字は止める
                demo  <= ~demo;
                eaddr <= 9'd0; ex <= 5'd1;
                state <= IDLE; rem_lo <= 14'd0; rem_u <= 3'd0;
            end else case (state)
                IDLE: if (take) begin
                    if (demo) eaddr <= eaddr + 9'd1;      // 次の字へ (表の字はクロックで読むので、次の標本までに届く)
                    rem_lo <= UNIT - 14'd1;
                    if (eol) begin                        // 例の終わり: 改行を送り返し、1 秒休む
                        tx_ch <= 8'h0A; tx_go <= 1'b1;
                        rest  <= PAUSE - 16'd1; state <= REST;
                    end else if (known) begin
                        tx_ch <= up; tx_go <= 1'b1;
                        if (space) begin                  // 語の間: 前の字の後の 3 単位に 4 単位を足して 7
                            rem_u <= 3'd3; state <= OFF; len <= 3'd0; idx <= 3'd0;
                        end else begin                    // 1 つめの要素を鳴らす
                            len <= code[9:7]; pat <= code[6:0]; idx <= 3'd1;
                            rem_u <= code[6] ? 3'd2 : 3'd0;   // 長点 3 単位、短点 1 単位
                            state <= ON;
                        end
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
                OFF: if (done) begin                      // 間を置き終えた
                    if (idx == len) state <= IDLE;        // 字の終わり (語の間も len = idx = 0)
                    else begin                            // 次の要素
                        rem_lo <= UNIT - 14'd1;
                        rem_u  <= pat[3'd6 - idx] ? 3'd2 : 3'd0;
                        idx    <= idx + 3'd1;
                        state  <= ON;
                    end
                end else if (rem_lo == 14'd0) begin
                    rem_lo <= UNIT - 14'd1; rem_u <= rem_u - 3'd1;
                end else
                    rem_lo <= rem_lo - 14'd1;
                default: if (rest == 16'd0) begin         // REST: 例の間の休みが終わった。次の例へ
                    state <= IDLE;
                    if (ech == 8'h00) begin eaddr <= 9'd0; ex <= 5'd1; end   // 表の終わり: 1 番へ
                    else ex <= ex + 5'd1;
                end else
                    rest <= rest - 16'd1;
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

    // 鳴らし始めた字を PC へ送り返す (小文字は大文字にして。例の終わりは改行)
    wire tx_busy;
    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(tx_ch), .start(tx_go), .txd(txd), .busy(tx_busy));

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
    assign led_n = ~{demo ? ex : 5'd0, blink};

    wire unused = &{1'b0, rx_err, rx_smp, full, level, tx_busy, ws_done};
endmodule
