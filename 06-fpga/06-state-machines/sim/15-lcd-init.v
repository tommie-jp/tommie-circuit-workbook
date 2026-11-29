// 文字の LCD (HD44780 互換) を 4 ビットの接続で初期化し、HELLO を書く。
// 手順は ROM の表 (6-12)。1 語 = {RS, 送る 4 ビット, 送った後に待つ ms}。クロックは 1 kHz
module lcd_init #(
    parameter POWER_MS = 50            // 電源を入れてから最初に送るまで (資料は 40 ms 以上)
) (
    input            clk,              // 1 kHz (5-7 で固定)
    input            rst,
    output reg       rs,               // 0 = 命令、1 = 字
    output reg       e,                // 立ち下がりで LCD が取り込む
    output reg [3:0] d,                // D7〜D4
    output           done
);
    localparam N = 24;                 // 手順の数
    reg [10:0] rom [0:N-1];
    initial begin
        //           RS  4 ビット  待つ ms
        rom[ 0] = {1'b0, 4'h3, 6'd5};  // 8 ビットの接続にする (1 回目)。4.1 ms 以上待つ
        rom[ 1] = {1'b0, 4'h3, 6'd1};  // 同 (2 回目)。100 µs 以上
        rom[ 2] = {1'b0, 4'h3, 6'd1};  // 同 (3 回目)
        rom[ 3] = {1'b0, 4'h2, 6'd1};  // 4 ビットの接続にする
        rom[ 4] = {1'b0, 4'h2, 6'd1};  // 0x28: 4 ビット・2 行・5x8 ドット
        rom[ 5] = {1'b0, 4'h8, 6'd1};
        rom[ 6] = {1'b0, 4'h0, 6'd1};  // 0x08: 表示を消す
        rom[ 7] = {1'b0, 4'h8, 6'd1};
        rom[ 8] = {1'b0, 4'h0, 6'd1};  // 0x01: 画面を消す。1.52 ms 以上待つ
        rom[ 9] = {1'b0, 4'h1, 6'd5};
        rom[10] = {1'b0, 4'h0, 6'd1};  // 0x06: 書いたら右へ進む
        rom[11] = {1'b0, 4'h6, 6'd1};
        rom[12] = {1'b0, 4'h0, 6'd1};  // 0x0C: 表示を点ける (カーソルなし)
        rom[13] = {1'b0, 4'hC, 6'd1};
        rom[14] = {1'b1, 4'h4, 6'd1};  // 'H' = 0x48
        rom[15] = {1'b1, 4'h8, 6'd1};
        rom[16] = {1'b1, 4'h4, 6'd1};  // 'E' = 0x45
        rom[17] = {1'b1, 4'h5, 6'd1};
        rom[18] = {1'b1, 4'h4, 6'd1};  // 'L' = 0x4C
        rom[19] = {1'b1, 4'hC, 6'd1};
        rom[20] = {1'b1, 4'h4, 6'd1};  // 'L'
        rom[21] = {1'b1, 4'hC, 6'd1};
        rom[22] = {1'b1, 4'h4, 6'd1};  // 'O' = 0x4F
        rom[23] = {1'b1, 4'hF, 6'd1};
    end

    localparam [2:0] POWER = 3'd0,     // 電源を入れた直後の待ち
                     SETUP = 3'd1,     // RS と D を出す (E = 0)
                     PULSE = 3'd2,     // E = 1
                     HOLD  = 3'd3,     // E = 0 にして待つ
                     DONE  = 3'd4;
    reg [2:0]  st;
    reg [4:0]  step;
    reg [5:0]  wait_ms;
    reg [5:0]  t;
    wire [10:0] w = rom[step];

    always @(posedge clk)
        if (rst) begin
            st <= POWER; step <= 5'd0; t <= 6'd0; wait_ms <= 6'd0;
            rs <= 1'b0; e <= 1'b0; d <= 4'h0;
        end else
            case (st)
                POWER: if (t == POWER_MS - 1) begin t <= 6'd0; st <= SETUP; end
                       else t <= t + 6'd1;
                SETUP: begin rs <= w[10]; d <= w[9:6]; wait_ms <= w[5:0]; st <= PULSE; end
                PULSE: begin e <= 1'b1; st <= HOLD; t <= 6'd0; end
                HOLD:  begin
                           e <= 1'b0;
                           if (t == wait_ms) begin
                               t <= 6'd0;
                               if (step == N - 1) st <= DONE;
                               else begin step <= step + 5'd1; st <= SETUP; end
                           end else t <= t + 6'd1;
                       end
                default: ;                     // DONE: 止まる
            endcase

    assign done = (st == DONE);
endmodule
