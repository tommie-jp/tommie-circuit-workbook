// div8_seq.v  引き戻し法 (筆算と同じ) で 1 クロックに 1 桁ずつ。8 ビット ÷ 8 ビット (符号なし)
module div8_seq (
    input  wire       clk,
    input  wire       rst,
    input  wire       start,    // 1 クロックだけ 1 にする。そのとき a と b を取り込む
    input  wire [7:0] a,        // 割られる数
    input  wire [7:0] b,        // 割る数
    output reg  [7:0] q,        // 商。done のときに正しい
    output reg  [7:0] r,        // 余り
    output reg        busy,
    output reg        done,     // 1 クロックだけ 1
    output reg        dz        // 0 で割った (q = FF、r = a にして 1 クロックで終える)
);
    reg  [7:0] dv;              // 割る数を持っておく
    reg  [3:0] n;               // 残りの桁の数
    wire [8:0] t = {r, q[7]};             // 余りを 1 桁左へずらし、割られる数の次の桁を下ろす
    wire [8:0] d = t - {1'b0, dv};        // 引いてみる
    wire       ge = ~d[8];                // 借りが無ければ、引ける (t >= dv)

    always @(posedge clk) begin
        done <= 1'b0;
        if (rst) begin
            q <= 8'd0; r <= 8'd0; dv <= 8'd0; n <= 4'd0;
            busy <= 1'b0; dz <= 1'b0;
        end else if (start && !busy) begin
            dz <= (b == 8'd0);
            if (b == 8'd0) begin
                q <= 8'hFF; r <= a; done <= 1'b1;
            end else begin
                q <= a; r <= 8'd0; dv <= b; n <= 4'd8; busy <= 1'b1;
            end
        end else if (busy) begin
            r <= ge ? d[7:0] : t[7:0];            // 引けたら引いた残り、引けなければそのまま
            q <= {q[6:0], ge};                    // 商の桁を下から入れる (q は割られる数の桁と入れ替わる)
            n <= n - 4'd1;
            if (n == 4'd1) begin
                busy <= 1'b0;
                done <= 1'b1;
            end
        end
    end
endmodule
