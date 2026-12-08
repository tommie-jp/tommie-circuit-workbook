// オートネゴシエーション。FLP バーストで「10BASE-T の半二重と全二重ができる」と名乗り、相手の FLP を読んで Ack まで進める。
//   FLP バースト: 62.5 µs おきの 33 か所。偶数番 (0, 2, … 32) の 17 か所はいつも出すクロックのパルス、
//   奇数番の 16 か所は語のビットが 1 のときだけ出すデータのパルス (D0 が先)。バーストは 16 ms ごと。
//   手順: 同じ語を 3 回続けて受けたら Ack を立てて送る → Ack の立った語を 3 回続けて受けたら、あと 7 回送って終わり。
//   相手がリンクパルス (NLP) しか出さないときは、10BASE-T の半二重の相手とみなす (並列検出)。
module flp_an #(
    parameter [15:0] MY_WORD   = 16'h0061,     // D0 = 1 (802.3)、D5 = 10BASE-T、D6 = 10BASE-T 全二重
    parameter [21:0] BREAK_SYM = 22'd4_000_000, // はじめに黙る長さ。4,000,000 シンボル = 200 ms
    parameter [18:0] BURST_SYM = 19'd320_000,  // バーストの間隔。16 ms
    parameter [10:0] SLOT_SYM  = 11'd1250      // 1 か所の長さ。62.5 µs
) (
    input             clk,          // PLL の 60 MHz
    input             rst,
    input             rxd,          // 受信回路の出力。相手のパルスは立ち上がりで数える
    output reg        tx_p,         // ネゴシエーション中の TX+ (TX- はいつも L)
    output reg        done,         // 終わった。以後はふつうのリンクパルスとフレーム (eth_tx) に替える
    output reg        full_duplex,  // 相手も 10BASE-T の全二重ができる
    output reg [15:0] partner       // 相手の語 (並列検出のときは 0)
);
    localparam S_BREAK = 3'd0, S_ABILITY = 3'd1, S_ACK = 3'd2, S_COMPLETE = 3'd3, S_DONE = 3'd4;
    localparam [15:0] ACK = 16'h4000;                 // D14
    // 受ける側の時間の物差し (60 MHz のクロック数)。62.5 µs = 3,750、125 µs = 7,500
    localparam [19:0] T_MIN = 20'd1875, T_MID = 20'd5625, T_MAX = 20'd9375, T_BURST = 20'd300_000;

    // ---- 送る側: バーストを作る ----
    reg [1:0]  phase;
    reg [21:0] quiet;        // S_BREAK で黙った長さ
    reg [18:0] sym;          // バーストの中の何シンボルめか
    reg [10:0] off;          // 1 か所の中の何シンボルめか
    reg [5:0]  slot;         // 何か所めか (0〜32 がバースト。それより先は黙る)
    reg [15:0] word;         // 今のバーストで送っている語
    reg [2:0]  state;
    reg [2:0]  left;         // S_COMPLETE で残っているバーストの数

    wire sym_en    = (phase == 2'd2);
    wire burst_end = (sym == BURST_SYM - 19'd1);
    wire in_burst  = (slot <= 6'd32);
    wire is_clock  = !slot[0];
    wire pulse     = in_burst && (off < 11'd2) && (is_clock || word[slot[4:1]]);

    // ---- 受ける側: 相手のパルスの間隔から語を組み立てる ----
    reg [2:0]  sync;
    reg [19:0] dt;           // 前のパルスからのクロック数 (上で止まる)
    reg        was_clock;    // 前のパルスはクロックのパルスだった
    reg [4:0]  nbit;         // 受けたビットの数
    reg [15:0] shift;
    reg        word_valid;   // 語を 1 つ受け終えた (1 クロック)
    reg [15:0] rx_word;
    reg        lone;         // バーストにならなかった 1 発 (リンクパルス) を見た (1 クロック)
    reg        open;         // バーストの途中

    reg [15:0] last_word;    // 直前に受けた語 (Ack を除く)
    reg [1:0]  same;         // 同じ語が続いた回数
    reg [1:0]  acks;         // Ack の立った語が続いた回数
    reg [1:0]  lones;        // リンクパルスが続いた回数

    wire rise    = sync[1] && !sync[2];
    wire [15:0] rx_ability = rx_word & ~ACK;

    always @(posedge clk)
        if (rst) begin
            phase <= 2'd0; quiet <= 22'd0; sym <= 19'd0; off <= 11'd0; slot <= 6'd0;
            word <= MY_WORD; state <= S_BREAK; left <= 3'd0; tx_p <= 1'b0;
            done <= 1'b0; full_duplex <= 1'b0; partner <= 16'd0;
            sync <= 3'd0; dt <= T_BURST; was_clock <= 1'b0; nbit <= 5'd0; shift <= 16'd0;
            word_valid <= 1'b0; rx_word <= 16'd0; lone <= 1'b0; open <= 1'b0;
            last_word <= 16'd0; same <= 2'd0; acks <= 2'd0; lones <= 2'd0;
        end else begin
            // -------- 受ける側 --------
            sync       <= {sync[1:0], rxd};
            word_valid <= 1'b0;
            lone       <= 1'b0;
            if (rise) begin
                dt <= 20'd0;
                if (dt >= T_BURST) begin                       // 長く黙った後の 1 発め = バーストの頭のクロックのパルス
                    open <= 1'b1; was_clock <= 1'b1; nbit <= 5'd0; shift <= 16'd0;
                end else if (open && dt >= T_MIN && dt < T_MID) begin      // 62.5 µs 後
                    if (was_clock) begin                       // データのパルス: このビットは 1
                        shift[nbit[3:0]] <= 1'b1;
                        was_clock <= 1'b0;
                    end else begin                             // データの後のクロックのパルス
                        was_clock <= 1'b1;
                        nbit <= nbit + 5'd1;
                    end
                end else if (open && was_clock && dt >= T_MID && dt < T_MAX) begin   // 125 µs 後: 間のビットは 0
                    nbit <= nbit + 5'd1;
                end else begin
                    open <= 1'b0;                              // 間隔が合わない (フレームなど)
                end
            end else begin
                if (dt != T_BURST) dt <= dt + 20'd1;
                if (open && nbit == 5'd16) begin               // 17 発めのクロックのパルスまで来た
                    open <= 1'b0; word_valid <= 1'b1; rx_word <= shift;
                end else if (open && dt == T_MAX) begin        // 続きが来なかった
                    open <= 1'b0;
                    if (nbit == 5'd0 && was_clock) lone <= 1'b1;
                end
            end

            // 受けた語を数える
            if (word_valid) begin
                lones     <= 2'd0;
                last_word <= rx_ability;
                same      <= (rx_ability == last_word) ? ((same == 2'd3) ? 2'd3 : same + 2'd1) : 2'd1;
                acks      <= (rx_ability == last_word && (rx_word & ACK) != 16'd0) ? ((acks == 2'd3) ? 2'd3 : acks + 2'd1) : 2'd0;
            end
            if (lone) lones <= (lones == 2'd3) ? 2'd3 : lones + 2'd1;

            // -------- 送る側と手順 --------
            phase <= sym_en ? 2'd0 : phase + 2'd1;
            if (sym_en) begin
                tx_p <= (state != S_BREAK) && (state != S_DONE) && pulse;
                if (state == S_BREAK) begin
                    quiet <= quiet + 22'd1;
                    if (quiet == BREAK_SYM) begin
                        state <= S_ABILITY; sym <= 19'd0; off <= 11'd0; slot <= 6'd0; word <= MY_WORD;
                        same <= 2'd0; acks <= 2'd0; lones <= 2'd0;
                    end
                end else begin
                    sym <= burst_end ? 19'd0 : sym + 19'd1;
                    if (burst_end) begin
                        off <= 11'd0; slot <= 6'd0;
                    end else if (off == SLOT_SYM - 11'd1) begin
                        off <= 11'd0;
                        if (slot != 6'd63) slot <= slot + 6'd1;
                    end else begin
                        off <= off + 11'd1;
                    end
                    // 語と状態は、バーストの切れ目でだけ変える
                    if (burst_end)
                        case (state)
                            S_ABILITY:
                                if (same == 2'd3) begin
                                    state <= S_ACK; word <= MY_WORD | ACK; partner <= last_word;
                                end else if (lones == 2'd3) begin           // 並列検出
                                    state <= S_DONE; done <= 1'b1; full_duplex <= 1'b0; partner <= 16'd0;
                                end
                            S_ACK:
                                if (acks == 2'd3) begin
                                    state <= S_COMPLETE; left <= 3'd7;
                                end
                            S_COMPLETE: begin
                                left <= left - 3'd1;
                                if (left == 3'd1) begin
                                    state <= S_DONE; done <= 1'b1;
                                    full_duplex <= partner[6] && MY_WORD[6];
                                end
                            end
                            default: ;
                        endcase
                end
            end
        end
endmodule
