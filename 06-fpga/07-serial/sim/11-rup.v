// RUP (リバーシ UART プロトコル) の行を解いて応答する。Pico 2 に載せる最上位 (ピンは 7-7 と同じ)。
// 受けた字を 1 行ずつ見て、行の終わり (CR LF) で次の応答を 1 つ選び、送信へ 1 字ずつ渡す。
//   PI → +PI   VE → +VE02   MOxy (x = a〜h、y = 1〜8) → 応答なし、mo_col・mo_row に置く
//   SB SW PA EB EW ED と BO… → 応答なし (通知)        空行 → 応答なし
//   座標の誤り → -04   小文字 → -02   CR LF でない改行 → -03   知らない 2 字 → -01   長すぎる行 → -00
// 行の途中で 100 ms 字が来なければ、次の LF まで読み飛ばす (応答なし)
module rup_top #(
    parameter CLK_HZ = 76_923,
    parameter BAUD   = 4800
) (
    input        clk,
    input        rst,
    input        rxd,          // GP14
    output       txd,          // GP15
    output       smp,          // GP16 受信が線を読んだ直後だけ 1 (7-2 の sample)
    output       led,          // GP25 正しい MO を受けたら 1、エラーを返したら 0
    output [2:0] mo_col,       // 0 = a … 7 = h (シミュレーションで見るだけ)
    output [2:0] mo_row        // 0 = 1 … 7 = 8
);
    localparam integer TMO = CLK_HZ / 10;                 // 100 ms のクロック数
    localparam [7:0] CR = 8'h0D, LF = 8'h0A;
    // 応答の番号
    localparam [2:0] R_NONE = 3'd0, R_PI = 3'd1, R_VE = 3'd2, R_E00 = 3'd3,
                     R_E01 = 3'd4, R_E02 = 3'd5, R_E03 = 3'd6, R_E04 = 3'd7;

    wire [7:0] rdata;
    wire       valid;
    /* verilator lint_off PINCONNECTEMPTY */
    uart_rx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_rx (
        .clk(clk), .rst(rst), .rxd(rxd),
        .data(rdata), .valid(valid), .frame_err(), .sample(smp));   // フレームエラーの字は valid にならない
    /* verilator lint_on PINCONNECTEMPTY */

    // ---- 行を集める
    reg [7:0] c0, c1, c2, c3;     // 行の頭の 4 字
    reg [2:0] n;                  // CR より前の字の数 (5 で頭打ち = 長すぎる)
    reg       cr;                 // 直前の字が CR
    reg       bad_eol;            // CR の後に LF 以外が来た
    reg       skip;               // 100 ms の切れ目の後。次の LF まで読み飛ばす
    reg [12:0] idle;              // 行の途中で字が来ないクロック数
    reg [2:0] col_r, row_r;
    reg       led_r;

    function is_low(input [7:0] c);  is_low = (c >= "a" && c <= "z"); endfunction
    function is_up (input [7:0] c);  is_up  = (c >= "A" && c <= "Z"); endfunction
    function is_cmd(input [7:0] a, input [7:0] b, input [15:0] w); is_cmd = ({a, b} == w); endfunction

    // 行が終わったときの応答を決める (組み合わせ回路)
    reg [2:0] verdict;
    reg       mo_ok;
    always @* begin
        verdict = R_NONE;
        mo_ok   = 1'b0;
        if (!cr || bad_eol)                                  verdict = R_E03;   // LF だけ・CR の後に別の字
        else if (n == 3'd0)                                  verdict = R_NONE;  // 空行
        else if (n == 3'd1)                                  verdict = R_E01;   // 1 字だけ
        else if (is_cmd(c0, c1, "BO"))                       verdict = R_NONE;  // 盤面は読み捨てる
        else if (n == 3'd5)                                  verdict = R_E00;   // 長すぎる
        else if (n >= 3'd2 && (is_low(c0) || is_low(c1)) &&
                 (is_low(c0) || is_up(c0)) && (is_low(c1) || is_up(c1)))
                                                             verdict = R_E02;   // 小文字のコマンド
        else if (n == 3'd2 && is_cmd(c0, c1, "PI"))          verdict = R_PI;
        else if (n == 3'd2 && is_cmd(c0, c1, "VE"))          verdict = R_VE;
        else if (n == 3'd2 && (is_cmd(c0, c1, "SB") || is_cmd(c0, c1, "SW") || is_cmd(c0, c1, "PA") ||
                               is_cmd(c0, c1, "EB") || is_cmd(c0, c1, "EW") || is_cmd(c0, c1, "ED")))
                                                             verdict = R_NONE;  // 通知
        else if (is_cmd(c0, c1, "MO")) begin
            if (n == 3'd4 && c2 >= "a" && c2 <= "h" && c3 >= "1" && c3 <= "8") mo_ok = 1'b1;
            else                                             verdict = R_E04;
        end else                                             verdict = R_E01;   // 知らないコマンド
    end

    // ---- 応答を 1 字ずつ送る
    reg  [2:0] reply, pend;       // 送っている応答・次に送る応答
    reg  [2:0] ri;                // 応答の中の何字目か
    reg  [7:0] tx_data;
    reg        tx_start;
    wire       tx_busy;
    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(tx_data), .start(tx_start), .txd(txd), .busy(tx_busy));

    // 応答 r の i 字目。CR の後の LF を送ったら終わり (0 を返す)
    function [7:0] rchar(input [2:0] r, input [2:0] i);
        reg [7:0] d;
        begin
            d = (r == R_E00) ? "0" : (r == R_E01) ? "1" : (r == R_E02) ? "2" : (r == R_E03) ? "3" : "4";
            case (r)
                R_PI:    case (i) 0: rchar = "+"; 1: rchar = "P"; 2: rchar = "I"; 3: rchar = CR; 4: rchar = LF;
                                  default: rchar = 8'h00; endcase
                R_VE:    case (i) 0: rchar = "+"; 1: rchar = "V"; 2: rchar = "E"; 3: rchar = "0"; 4: rchar = "2";
                                  5: rchar = CR; 6: rchar = LF; default: rchar = 8'h00; endcase
                R_NONE:  rchar = 8'h00;
                default: case (i) 0: rchar = "-"; 1: rchar = "0"; 2: rchar = d; 3: rchar = CR; 4: rchar = LF;
                                  default: rchar = 8'h00; endcase
            endcase
        end
    endfunction

    wire [7:0] next_c = rchar(reply, ri);

    always @(posedge clk)
        if (rst) begin
            c0 <= 8'h00; c1 <= 8'h00; c2 <= 8'h00; c3 <= 8'h00;
            n <= 3'd0; cr <= 1'b0; bad_eol <= 1'b0; skip <= 1'b0; idle <= 13'd0;
            col_r <= 3'd0; row_r <= 3'd0; led_r <= 1'b0;
            reply <= R_NONE; pend <= R_NONE; ri <= 3'd0; tx_data <= 8'h00; tx_start <= 1'b0;
        end else begin
            tx_start <= 1'b0;
            // 100 ms の切れ目: 行の途中 (何か字を受けた後) で字が来なければ、次の LF まで読み飛ばす
            if (valid || (n == 3'd0 && !cr)) idle <= 13'd0;
            else if (idle == TMO[12:0] - 1'b1) begin
                idle <= 13'd0; skip <= 1'b1;
            end else idle <= idle + 1'b1;

            if (valid) begin
                if (rdata == LF) begin
                    if (!skip) begin
                        if (mo_ok) begin col_r <= c2[2:0] - 3'd1; row_r <= c3[2:0] - 3'd1; led_r <= 1'b1; end
                        if (verdict != R_NONE) begin
                            if (verdict != R_PI && verdict != R_VE) led_r <= 1'b0;
                            if (reply == R_NONE) begin reply <= verdict; ri <= 3'd0; end
                            else pend <= verdict;               // 送っている途中なら 1 つだけ待たせる
                        end
                    end
                    n <= 3'd0; cr <= 1'b0; bad_eol <= 1'b0; skip <= 1'b0;
                end else if (rdata == CR) cr <= 1'b1;
                else begin
                    if (cr) bad_eol <= 1'b1;                      // CR の後に LF 以外
                    case (n)
                        3'd0: c0 <= rdata;
                        3'd1: c1 <= rdata;
                        3'd2: c2 <= rdata;
                        3'd3: c3 <= rdata;
                        default: ;
                    endcase
                    if (n != 3'd5) n <= n + 3'd1;
                end
            end

            // 送信が空いたら、応答の次の字を渡す
            if (reply != R_NONE && !tx_busy && !tx_start) begin
                if (next_c == 8'h00) begin
                    reply <= pend; pend <= R_NONE; ri <= 3'd0;
                end else begin
                    tx_data <= next_c; tx_start <= 1'b1; ri <= ri + 3'd1;
                end
            end
        end

    assign led    = led_r;
    assign mo_col = col_r;
    assign mo_row = row_r;
endmodule
