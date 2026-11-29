// I2C のスレーブ。アドレス ADDR (7 ビット) に 1 バイトのレジスタ r を 1 つ持つ。Pico 2 に載せる最上位。
//   書き込み: START, ADDR+W, (ACK), データ, (ACK), ..., STOP → 最後に受けたデータを r に置く
//   読み出し: START, ADDR+R, (ACK), r を送る, マスタの ACK なら r をもう一度, NACK で終わり
// SCL と SDA はクロックと関係なく変わるので 2 段の FF で受ける。SDA は「0 を引く」か「放す」だけ (オープンドレイン)。
// SCL の立ち上がりで SDA を読み、立ち下がりで SDA を変える。クロックストレッチ (SCL を引き延ばす) はしない
module i2c_slave #(
    parameter [6:0] ADDR = 7'h42
) (
    input        clk,
    input        rst,
    input        scl,        // GP5 の線の値
    input        sda_in,     // GP4 の線の値
    output       sda_low,    // GP4 1 のとき 0 を出し、0 のとき入力にする (外のプルアップが 1 を作る)
    output [7:0] r           // レジスタ。r[0] を GP25 (Pico 2 の基板の LED) に出す
);
    localparam [1:0] S_IDLE = 2'd0, S_ADDR = 2'd1, S_WR = 2'd2, S_RD = 2'd3;

    reg [1:0] s1, s2;                 // 2 段の同期 {sda, scl}
    reg       scl_d, sda_d;
    wire      scl_s = s2[0];
    wire      sda_s = s2[1];
    wire      rise  =  scl_s && !scl_d;
    wire      fall  = !scl_s &&  scl_d;
    wire      start =  scl_s && scl_d && sda_d && !sda_s;   // SCL が 1 の間に SDA が 1 → 0
    wire      stop  =  scl_s && scl_d && !sda_d && sda_s;   // SCL が 1 の間に SDA が 0 → 1

    reg [1:0] state;
    reg       ackph;                  // ACK のビットの間
    reg [3:0] cnt;                    // 読んだ (送った) ビット数
    reg [7:0] sh;                     // 受けたビット
    reg [7:0] tx;                     // 送るビット (上から出す)
    reg       mack;                   // 読み出しでマスタが ACK を返した
    reg       low_r;
    reg [7:0] r_r;

    assign sda_low = low_r;
    assign r       = r_r;

    always @(posedge clk)
        if (rst) begin
            s1 <= 2'b11; s2 <= 2'b11; scl_d <= 1'b1; sda_d <= 1'b1;
            state <= S_IDLE; ackph <= 1'b0; cnt <= 4'd0;
            sh <= 8'h00; tx <= 8'h00; mack <= 1'b0; low_r <= 1'b0; r_r <= 8'h00;
        end else begin
            s1    <= {sda_in, scl};
            s2    <= s1;
            scl_d <= scl_s;
            sda_d <= sda_s;
            if (start) begin
                state <= S_ADDR; ackph <= 1'b0; cnt <= 4'd0; low_r <= 1'b0;
            end else if (stop) begin
                state <= S_IDLE; low_r <= 1'b0;
            end else if (rise) begin
                if ((state == S_ADDR || state == S_WR) && !ackph) begin
                    sh  <= {sh[6:0], sda_s};
                    cnt <= cnt + 4'd1;
                end
                if (state == S_RD && ackph) mack <= !sda_s;      // マスタが 0 を出せば ACK
            end else if (fall)
                case (state)
                    S_ADDR:
                        if (!ackph && cnt == 4'd8) begin
                            if (sh[7:1] == ADDR) begin ackph <= 1'b1; low_r <= 1'b1; end   // 自分宛て: ACK
                            else state <= S_IDLE;                                          // 他所宛て: 黙る
                        end else if (ackph) begin
                            ackph <= 1'b0;
                            cnt   <= 4'd1;
                            if (sh[0]) begin                       // 読み出し: 最上位ビットを出す
                                state <= S_RD;
                                tx    <= {r_r[6:0], 1'b0};
                                low_r <= !r_r[7];
                            end else begin
                                state <= S_WR;
                                cnt   <= 4'd0;
                                low_r <= 1'b0;
                            end
                        end
                    S_WR:
                        if (!ackph && cnt == 4'd8) begin
                            r_r <= sh; ackph <= 1'b1; low_r <= 1'b1;   // データを受けて ACK
                        end else if (ackph) begin
                            ackph <= 1'b0; cnt <= 4'd0; low_r <= 1'b0;
                        end
                    S_RD:
                        if (!ackph) begin
                            if (cnt == 4'd8) begin ackph <= 1'b1; low_r <= 1'b0; end   // 放してマスタの ACK を待つ
                            else begin low_r <= !tx[7]; tx <= {tx[6:0], 1'b0}; cnt <= cnt + 4'd1; end
                        end else begin
                            ackph <= 1'b0;
                            if (mack) begin tx <= {r_r[6:0], 1'b0}; low_r <= !r_r[7]; cnt <= 4'd1; end
                            else begin state <= S_IDLE; low_r <= 1'b0; end
                        end
                    default: ;
                endcase
        end
endmodule
