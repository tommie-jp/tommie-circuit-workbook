// WS2812 (WS2812B) へ 24 ビット (G・R・B の順、上位ビットから) を送る。
// 1 ビットは T クロック。0 は T0H クロックだけ 1、1 は T1H クロックだけ 1、残りは 0。
// 24 ビットを送り終えたら RES クロックのあいだ 0 にして (リセット)、done を 1 クロック出す
module ws2812_tx #(
    parameter T   = 34,        // 1 ビット 34 クロック = 1.259 µs (27 MHz)
    parameter T0H = 11,        // 0 の 1 の時間 0.407 µs
    parameter T1H = 22,        // 1 の 1 の時間 0.815 µs
    parameter RES = 8100       // リセット 300 µs
) (
    input         clk,
    input         rst,
    input         start,       // 1 クロック 1 で grb を送り始める
    input  [23:0] grb,
    output reg    dout,
    output        busy,
    output reg    done
);
    localparam integer CW = $clog2(RES);
    reg  [23:0]   sh;
    reg  [4:0]    nbit;        // 残りのビット数
    reg  [CW-1:0] cnt;
    reg           in_res;      // リセットの 0 を出している
    wire [CW-1:0] th = sh[23] ? T1H[CW-1:0] : T0H[CW-1:0];

    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin
        sh = 24'd0; nbit = 5'd0; cnt = {CW{1'b0}}; in_res = 1'b0; dout = 1'b0; done = 1'b0;
    end

    assign busy = (nbit != 5'd0) || in_res;

    always @(posedge clk)
        if (rst) begin
            sh <= 24'd0; nbit <= 5'd0; cnt <= {CW{1'b0}}; in_res <= 1'b0; dout <= 1'b0; done <= 1'b0;
        end else begin
            done <= 1'b0;
            if (!busy) begin
                dout <= 1'b0;
                if (start) begin
                    sh <= grb; nbit <= 5'd24; cnt <= {CW{1'b0}}; dout <= 1'b1;   // 最初のビットの 1 から
                end
            end else if (!in_res) begin
                // ビットの中: cnt = 0 で 1 を出し始め、th で 0 に下げ、T - 1 で次のビットへ
                if (cnt == th - 1'b1) dout <= 1'b0;
                if (cnt == T[CW-1:0] - 1'b1) begin
                    cnt  <= {CW{1'b0}};
                    sh   <= {sh[22:0], 1'b0};
                    nbit <= nbit - 5'd1;
                    if (nbit == 5'd1) in_res <= 1'b1;   // 24 ビット目が終わった
                    else              dout   <= 1'b1;   // 次のビットの 1
                end else
                    cnt <= cnt + 1'b1;
            end else begin
                if (cnt == RES[CW-1:0] - 1'b1) begin
                    cnt <= {CW{1'b0}}; in_res <= 1'b0; done <= 1'b1;
                end else
                    cnt <= cnt + 1'b1;
            end
        end
endmodule

// Tang Nano 9K の最上位。WS2812B 1 個を、0.5 秒ごとに赤 → 緑 → 青と替えて光らせる (明るさは 255 の 1/8)
module top_ws2812 #(
    parameter HALF_S = 13_500_000      // 0.5 秒のクロック数 (27 MHz)
) (
    input  clk,                        // 52 番ピン。ボードの 27 MHz
    input  rst_n,                      // 4 番ピン。ボードの押しボタン (押すと 0)
    output din                         // IO38。74HCT125 で 5 V にして WS2812B の DIN へ
);
    wire rst = ~rst_n;
    localparam integer W = $clog2(HALF_S);
    reg  [W-1:0] tcnt;
    reg  [1:0]   color;                // 0 赤、1 緑、2 青
    reg          start;
    wire         busy;
    wire [23:0]  grb = (color == 2'd0) ? 24'h00_20_00 :   // G R B
                       (color == 2'd1) ? 24'h20_00_00 : 24'h00_00_20;

    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin tcnt = {W{1'b0}}; color = 2'd0; start = 1'b0; end

    /* verilator lint_off PINCONNECTEMPTY */
    ws2812_tx u_tx (.clk(clk), .rst(rst), .start(start), .grb(grb), .dout(din), .busy(busy), .done());
    /* verilator lint_on PINCONNECTEMPTY */

    always @(posedge clk)
        if (rst) begin
            tcnt <= {W{1'b0}}; color <= 2'd0; start <= 1'b0;
        end else begin
            start <= !busy && !start;              // 送り終えたら同じ色を送り直す (リセットの 300 µs ごと)
            if (tcnt == HALF_S[W-1:0] - 1'b1) begin
                tcnt  <= {W{1'b0}};
                color <= (color == 2'd2) ? 2'd0 : color + 2'd1;
            end else
                tcnt <= tcnt + 1'b1;
        end
endmodule
