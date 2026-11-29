// 4 x 4 のキーパッドを走査する。1 クロック (1 ms) に 1 行ずつ L にし、列を読む。
// 同じキーが 5 回の走査 (20 ms) 続いたら押したと認め、離したのも 5 回続いたら認める
module keypad_scan #(
    parameter STABLE = 5               // 何回続いたら認めるか (1 回の走査 = 4 クロック)
) (
    input            clk,              // 1 kHz (5-7 で固定)
    input            rst,
    input      [3:0] col_n,            // 列 C0〜C3。押したキーの列だけ L (Pico 2 の中でプルアップ)
    output     [3:0] row_n,            // 行 R0〜R3。0 = L に引く、1 = 放す (ハイインピーダンス)
    output reg [3:0] code,             // 押したキーの番号 = 行 x 4 + 列
    output           pressed,          // 押している間 1
    output reg       valid             // 押したと認めたクロックだけ 1
);
    reg  [1:0] r;                      // いま L にしている行
    always @(posedge clk)
        if (rst) r <= 2'd0;
        else     r <= r + 2'd1;
    assign row_n = ~(4'b0001 << r);

    // この行で押されている列 (いちばん若い列)
    wire       any = ~&col_n;
    wire [1:0] c   = !col_n[0] ? 2'd0 : !col_n[1] ? 2'd1 : !col_n[2] ? 2'd2 : 2'd3;

    // 1 回の走査 (R0〜R3) で見つけたキー。最初に見つけた物を残す
    reg        hit;
    reg  [3:0] key;
    wire       scan_hit = hit | any;
    wire [3:0] scan_key = hit ? key : {r, c};
    always @(posedge clk)
        if (rst || r == 2'd3) begin hit <= 1'b0; key <= 4'd0; end
        else if (any && !hit) begin hit <= 1'b1; key <= {r, c}; end

    // 走査の結果が何回続いたか
    reg        last_hit;
    reg  [3:0] last_key;
    reg  [2:0] same;
    wire       repeat_now = (scan_hit == last_hit) && (!scan_hit || scan_key == last_key);
    wire [2:0] same_next  = repeat_now ? ((same == STABLE - 1) ? same : same + 3'd1) : 3'd0;
    wire       settled    = (same_next == STABLE - 1);   // この走査で STABLE 回続いた
    always @(posedge clk)
        if (rst) begin
            last_hit <= 1'b0; last_key <= 4'd0; same <= 3'd0;
        end else if (r == 2'd3) begin
            last_hit <= scan_hit; last_key <= scan_key; same <= same_next;
        end

    // 状態機械: 離している (UP) と押している (DOWN)
    localparam UP = 1'b0, DOWN = 1'b1;
    reg st;
    always @(posedge clk)
        if (rst) begin
            st <= UP; code <= 4'd0; valid <= 1'b0;
        end else begin
            valid <= 1'b0;
            if (r == 2'd3 && settled)
                case (st)
                    UP:   if (scan_hit)  begin st <= DOWN; code <= scan_key; valid <= 1'b1; end
                    DOWN: if (!scan_hit) st <= UP;
                endcase
        end
    assign pressed = (st == DOWN);
endmodule
