// 実機テストの報告回路。EVERY クロックごとに 1 行を UART で送る。
//   @T id=2-7 build=0x3fa91c20 period=0x019bfcc0 high=0x00cdfe60
// 合否はここで決めない。数だけ送り、PC の run.py が期待値と比べる
module hw_report #(
    parameter         ID_LEN = 3,
    parameter [8*ID_LEN-1:0] ID = "0-0",
    parameter         N      = 1,               // 送る数の個数
    parameter [64*N-1:0] NAMES = "build",       // 名前。1 つ 8 字で、足りない分は左を空ける (送らない)。0 番が一番右
    parameter         CLK_HZ = 27_000_000,
    parameter         BAUD   = 115_200,
    parameter         EVERY  = 27_000_000
) (
    input             clk,
    input  [32*N-1:0] values,                   // 0 番が一番下の 32 ビット。行の頭でまとめて控える
    output            txd,
    output            busy                      // 行を送っている間 1
);
    localparam HEAD_LEN = 6 + ID_LEN;
    localparam [8*HEAD_LEN-1:0] HEAD = {"@T id=", ID};
    localparam [2:0] P_HEAD = 3'd0, P_SPACE = 3'd1, P_NAME = 3'd2, P_EQ = 3'd3, P_HEX = 3'd4, P_END = 3'd5, P_IDLE = 3'd6;

    // ボタンを押さなくても始まるように、書き込んだ直後の 8 クロックをリセットにする
    reg [3:0] por;
    initial por = 4'd0;
    wire rst = !por[3];
    always @(posedge clk) if (rst) por <= por + 1'b1;

    reg [31:0]     timer;
    reg [2:0]      phase;
    reg [7:0]      pos, k;
    reg [32*N-1:0] hold;
    reg [64*N-1:0] names;
    reg            start;
    reg [7:0]      data;
    wire           tx_busy;
    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(data), .start(start), .txd(txd), .busy(tx_busy));
    assign busy = (phase != P_IDLE) || start || tx_busy;

    wire [3:0] nib = hold[31 - 4*pos[2:0] -: 4];
    reg  [7:0] c;                               // 今の字。0 は送らずに飛ばす
    reg  [7:0] last;                            // この区切りの最後の pos
    always @(*) begin
        c = 8'h00; last = 8'd0;
        case (phase)
            P_HEAD:  begin c = HEAD[8*(HEAD_LEN - 1 - pos) +: 8]; last = HEAD_LEN - 1; end
            P_SPACE: c = " ";
            P_NAME:  begin c = names[63 - 8*pos[2:0] -: 8]; last = 8'd7; if (c == " ") c = 8'h00; end
            P_EQ:    begin c = (pos == 0) ? "=" : (pos == 1) ? "0" : "x"; last = 8'd2; end
            P_HEX:   begin c = (nib < 4'd10) ? 8'h30 + nib : 8'h57 + nib; last = 8'd7; end
            P_END:   begin c = (pos == 0) ? 8'h0D : 8'h0A; last = 8'd1; end
            default: ;
        endcase
    end

    always @(posedge clk)
        if (rst) begin
            timer <= 32'd0; phase <= P_IDLE; pos <= 8'd0; k <= 8'd0;
            hold <= 0; names <= 0; start <= 1'b0; data <= 8'h00;
        end else begin
            start <= 1'b0;
            timer <= (timer == EVERY - 1) ? 32'd0 : timer + 32'd1;
            if (phase == P_IDLE) begin
                if (timer == EVERY - 1) begin
                    phase <= P_HEAD; pos <= 8'd0; k <= 8'd0; hold <= values; names <= NAMES;
                end
            end else if (!tx_busy && !start) begin
                data  <= c;
                start <= (c != 8'h00);
                pos   <= (pos == last) ? 8'd0 : pos + 8'd1;
                if (pos == last)
                    case (phase)
                        P_HEX: begin
                            hold <= hold >> 32; names <= names >> 64; k <= k + 8'd1;
                            phase <= (k == N - 1) ? P_END : P_SPACE;
                        end
                        P_END:   phase <= P_IDLE;
                        default: phase <= phase + 3'd1;
                    endcase
            end
        end
endmodule

// もともと UART で話す回路のための取り次ぎ。初めは名乗りの行 (id と build) を送り、
// PC から 1 字届いたら、以後は試験する回路の txd をそのまま外へ出す。
// 名乗りが来れば UART の道と書き込みは無事なので、そのあとの無言は「測れない」でなく「不合格」と言える。
// 壊れた回路が字を流し続けると、ボードの USB シリアル (BL616) が USB を挿し直すまで黙る (2026-12-15)。
// そこで、試験する回路の txd の立ち下がりが LIMIT 回を超えるか、0 が LOW_MAX クロック続いたら、線を 1 に戻して切る
module hw_handover #(
    parameter ID_LEN = 3,
    parameter [8*ID_LEN-1:0] ID = "0-0",
    parameter [31:0] BUILD = 32'd0,
    parameter CLK_HZ = 27_000_000,
    parameter EVERY  = 27_000_000,
    parameter LIMIT  = 4096,
    parameter LOW_MAX = 27_000                  // 1 ms。115 200 bps の 1 字は 0.087 ms
) (
    input  clk,
    input  rxd,
    input  dut_txd,
    output txd
);
    wire rep_txd, rep_busy;
    hw_report #(.ID_LEN(ID_LEN), .ID(ID), .N(1), .NAMES("build"), .CLK_HZ(CLK_HZ), .EVERY(EVERY)) u_rep (
        .clk(clk), .values(BUILD), .txd(rep_txd), .busy(rep_busy));
    reg [1:0] rx;
    reg       handed;
    initial begin rx = 2'b11; handed = 1'b0; end
    always @(posedge clk) begin
        rx <= {rx[0], rxd};
        if (!rx[1] && !rep_busy) handed <= 1'b1;
    end

    reg        prev, cut;
    reg [15:0] falls, low;
    initial begin prev = 1'b1; cut = 1'b0; falls = 16'd0; low = 16'd0; end
    always @(posedge clk)
        if (handed) begin
            prev <= dut_txd;
            if (prev && !dut_txd) falls <= falls + 16'd1;
            low <= dut_txd ? 16'd0 : low + 16'd1;
            if (falls == LIMIT || low == LOW_MAX) cut <= 1'b1;
        end
    assign txd = !handed ? rep_txd : (dut_txd | cut);
endmodule
