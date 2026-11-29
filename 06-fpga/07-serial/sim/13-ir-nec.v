// 赤外線リモコン (NEC フォーマット) の受信。受光モジュールの出力 (光が来ると 0) の 0 と 1 の長さを数えて読む。
//   リーダー: 0 が 9 ms、1 が 4.5 ms → 32 ビット (アドレス・その反転・コマンド・その反転、下位ビットから)
//   ビット  : 0 が 0.56 ms の後、1 が 0.56 ms なら 0、1.69 ms なら 1
//   リピート: 0 が 9 ms、1 が 2.25 ms、0 が 0.56 ms (ボタンを押し続けている)
// 長さは 13 µs のクロックで数え、幅を持たせて見分ける。Pico 2 に載せる最上位
module ir_nec (
    input            clk,
    input            rst,
    input            ir_n,       // GP14 受光モジュールの OUT (光が来ている間 0)
    output reg [7:0] addr,
    output reg [7:0] cmd,
    output reg       valid,      // 1 フレームを読み終え、反転の照合も合ったクロックだけ 1
    output reg       rep,        // リピートを読んだクロックだけ 1
    output reg       led         // GP25 正しいフレームのたびに反転
);
    // 13 µs のクロックでの長さの窓 (下限・上限)
    localparam [9:0] LEAD_LO = 10'd615, LEAD_HI = 10'd769;   // 9 ms   (8〜10 ms)
    localparam [9:0] SP45_LO = 10'd308, SP45_HI = 10'd385;   // 4.5 ms (4〜5 ms)
    localparam [9:0] SP22_LO = 10'd154, SP22_HI = 10'd192;   // 2.25 ms (2〜2.5 ms)
    localparam [9:0] BIT_LO  = 10'd23,  BIT_HI  = 10'd62;    // 0.56 ms (0.3〜0.8 ms)
    localparam [9:0] ONE_LO  = 10'd100, ONE_HI  = 10'd154;   // 1.69 ms (1.3〜2.0 ms)

    localparam [2:0] S_IDLE = 3'd0, S_LEAD = 3'd1, S_DATA = 3'd2, S_LAST = 3'd3, S_REP = 3'd4;

    reg [1:0]  sync;
    wire       ir = sync[1];
    reg        ir_d;
    reg [9:0]  len;              // いまの 0 か 1 の長さ (1023 で頭打ち)
    reg [2:0]  state;
    reg [5:0]  nbit;
    reg [31:0] sh;

    function in(input [9:0] x, input [9:0] lo, input [9:0] hi); in = (x >= lo) && (x <= hi); endfunction

    always @(posedge clk)
        if (rst) begin
            sync <= 2'b11; ir_d <= 1'b1; len <= 10'd0; state <= S_IDLE; nbit <= 6'd0; sh <= 32'd0;
            addr <= 8'd0; cmd <= 8'd0; valid <= 1'b0; rep <= 1'b0; led <= 1'b0;
        end else begin
            sync  <= {sync[0], ir_n};
            ir_d  <= ir;
            valid <= 1'b0;
            rep   <= 1'b0;
            if (ir != ir_d) begin
                len <= 10'd1;
                if (ir) begin                                   // 0 (光) が終わった: len は 0 の長さ
                    case (state)
                        S_IDLE: state <= in(len, LEAD_LO, LEAD_HI) ? S_LEAD : S_IDLE;
                        S_DATA: if (!in(len, BIT_LO, BIT_HI)) state <= S_IDLE;
                        S_LAST: begin                           // 32 ビットの後の最後の 0
                            state <= S_IDLE;
                            if (in(len, BIT_LO, BIT_HI) && sh[7:0] == ~sh[15:8] && sh[23:16] == ~sh[31:24]) begin
                                addr <= sh[7:0]; cmd <= sh[23:16]; valid <= 1'b1; led <= ~led;
                            end
                        end
                        S_REP: begin
                            state <= S_IDLE;
                            if (in(len, BIT_LO, BIT_HI)) rep <= 1'b1;
                        end
                        default: state <= S_IDLE;
                    endcase
                end else begin                                  // 1 (光なし) が終わった: len は 1 の長さ
                    case (state)
                        S_LEAD:
                            if (in(len, SP45_LO, SP45_HI)) begin state <= S_DATA; nbit <= 6'd0; end
                            else if (in(len, SP22_LO, SP22_HI)) state <= S_REP;
                            else state <= S_IDLE;
                        S_DATA:
                            if (in(len, BIT_LO, BIT_HI) || in(len, ONE_LO, ONE_HI)) begin
                                sh   <= {in(len, ONE_LO, ONE_HI), sh[31:1]};   // 下位ビットから来るので右へ送る
                                nbit <= nbit + 6'd1;
                                if (nbit == 6'd31) state <= S_LAST;
                            end else state <= S_IDLE;
                        default: ;
                    endcase
                end
            end else if (len != 10'h3FF) len <= len + 10'd1;
            else state <= S_IDLE;                               // 13 ms 変わらなければ待ちに戻る
        end
endmodule
