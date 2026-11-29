// マンチェスタ符号の送信。1 ビットを 2 つの半分に分け、ビットの真ん中で必ず線を変える。
//   0 = 1 → 0 (真ん中で立ち下がる)、1 = 0 → 1 (真ん中で立ち上がる) (IEEE 802.3 の向き)
// 1 フレーム = スタートの 1 + データ 8 ビット (下位ビットから)。送り終えたら 0 に戻し、IDLE ビットぶん待つ
module manch_tx #(
    parameter H    = 8,        // 半ビットのクロック数。8 なら 1 ビット 16 クロック = 208 µs (13 µs のクロック)
    parameter IDLE = 2         // フレームの後の 0 のビット数
) (
    input        clk,
    input        rst,
    input        start,
    input  [7:0] data,
    output reg   line,
    output       busy
);
    reg [8:0] sh;              // {データ, スタートの 1}。下位から出す
    reg [3:0] nbit;            // 残りのビット数 (データ + スタート + 待ち)
    reg       half;            // 0: 前半、1: 後半
    reg [3:0] cnt;

    assign busy = (nbit != 4'd0);

    always @(posedge clk)
        if (rst) begin
            sh <= 9'd0; nbit <= 4'd0; half <= 1'b0; cnt <= 4'd0; line <= 1'b0;
        end else if (!busy) begin
            line <= 1'b0;
            if (start) begin
                sh <= {data, 1'b1}; nbit <= 4'd9 + IDLE[3:0]; half <= 1'b0; cnt <= 4'd0;
                line <= 1'b0;                              // スタートの 1 の前半は 0
            end
        end else if (cnt == H[3:0] - 1'b1) begin
            cnt <= 4'd0;
            if (!half) begin
                half <= 1'b1;
                if (nbit > IDLE[3:0]) line <= sh[0];      // 真ん中: ビットの値へ変わる
            end else begin
                half <= 1'b0;
                sh   <= {1'b0, sh[8:1]};
                nbit <= nbit - 4'd1;
                if (nbit - 4'd1 > IDLE[3:0]) line <= ~sh[1];   // 次のビットの前半はその反転
                else                         line <= 1'b0;     // 送り終えた: 0 に戻す
            end
        end else
            cnt <= cnt + 1'b1;
endmodule

// マンチェスタ符号の受信。ビットの真ん中の変わり目に合わせ直しながら読む (送り手のクロックを線から取り出す)。
// 待ち (0) で立ち上がりを見たら、それをスタートの 1 の真ん中とする。そこから 3/4 ビット (12 クロック) の間の
// 変わり目は境目なので見ない。12〜20 クロックの間に来た変わり目を次のビットの真ん中とし、向きでビットを決める
module manch_rx #(
    parameter H = 8
) (
    input            clk,
    input            rst,
    input            line_in,
    output reg [7:0] data,
    output reg       valid,
    output reg       err          // 窓の中に変わり目が来なかった
);
    localparam [5:0] WLO = (3 * H) / 2;         // 3/4 ビット = 12
    localparam [5:0] WHI = (5 * H) / 2;         // 5/4 ビット = 20
    reg [1:0] sync;
    wire      x = sync[1];
    reg       x_d;
    reg       busy;
    reg [5:0] cnt;
    reg [3:0] nbit;
    reg [6:0] sh;

    always @(posedge clk)
        if (rst) begin
            sync <= 2'b00; x_d <= 1'b0; busy <= 1'b0; cnt <= 6'd0; nbit <= 4'd0; sh <= 7'd0;
            data <= 8'd0; valid <= 1'b0; err <= 1'b0;
        end else begin
            sync  <= {sync[0], line_in};
            x_d   <= x;
            valid <= 1'b0;
            err   <= 1'b0;
            if (!busy) begin
                if (x && !x_d) begin busy <= 1'b1; cnt <= 6'd1; nbit <= 4'd0; end   // スタートの真ん中
            end else if (x != x_d && cnt >= WLO) begin          // 次のビットの真ん中
                sh   <= {x, sh[6:1]};                          // 立ち上がり (x = 1) なら 1。下位ビットから
                cnt  <= 6'd1;
                nbit <= nbit + 4'd1;
                if (nbit == 4'd7) begin
                    busy <= 1'b0; data <= {x, sh}; valid <= 1'b1;
                end
            end else if (cnt == WHI) begin
                busy <= 1'b0; err <= 1'b1;                     // 真ん中の変わり目が来ない
            end else
                cnt <= cnt + 6'd1;
        end
endmodule

// 受けた字をマンチェスタ符号で送り返す。Pico 2 に載せる最上位
module manch_echo_top (
    input  clk,
    input  rst,
    input  rxd,              // GP14
    output txd,              // GP15
    output led               // GP25 受信の誤りか取りこぼしがあれば 1 のまま
);
    wire [7:0] d;
    wire       v, e, busy;
    reg        led_r;
    manch_rx #(.H(8)) u_rx (.clk(clk), .rst(rst), .line_in(rxd), .data(d), .valid(v), .err(e));
    manch_tx #(.H(8), .IDLE(1)) u_tx (.clk(clk), .rst(rst), .start(v), .data(d), .line(txd), .busy(busy));
    always @(posedge clk)
        if (rst) led_r <= 1'b0;
        else if (e || (v && busy)) led_r <= 1'b1;
    assign led = led_r;
endmodule
