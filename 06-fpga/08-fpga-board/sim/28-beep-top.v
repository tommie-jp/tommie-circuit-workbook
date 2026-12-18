// Tang Nano 20K の最上位。書き込むと、ボードのアンプ (MAX98357A) につないだスピーカーから約 440 Hz の「ピー」が鳴り続ける。
// 音は矩形波: +AMP を HALF 標本、-AMP を HALF 標本、を繰り返す。標本は 46 875 Hz (27 MHz ÷ 18 ÷ 32) なので
// 46 875 ÷ (2 × 53) = 442.2 Hz。アンプへは I2S (BCLK・LRCLK・DIN の 3 本) で、左右に同じ値を送る。
// I2S の枠の決まりは 15-10 (06-fpga/15-tang-nano/10-i2s-audio.md) に書いた
module top #(
    parameter [5:0]  HALF = 6'd53,     // 矩形波の半周期の標本の数
    parameter [15:0] AMP  = 16'd2048   // 振幅。一杯 (32 767) の 1/16。大きくすると音が大きくなる
) (
    input  clk,                        // 4 番ピン。ボードの 27 MHz
    output pa_en,                      // 51 番ピン。アンプを動かす (1 で動く)
    output bclk,                       // 56 番ピン。ビットのクロック 1.5 MHz
    output lrclk,                      // 55 番ピン。0 が左・1 が右。1 周期が 1 標本
    output din                         // 54 番ピン。音の値。最上位ビットから
);
    reg [4:0] cnt;                     // BCLK の 1 周期の中のクロック 0〜17
    reg [4:0] slot;                    // 1 標本 (フレーム) の中の BCLK の番号 0〜31
    reg [5:0] nfr;                     // 半周期の中の標本の番号 0〜HALF-1
    reg       hi;                      // 矩形波の上の半分か
    reg       bq, lr, d;
    initial begin cnt = 5'd0; slot = 5'd0; nfr = 6'd0; hi = 1'b0; bq = 1'b0; lr = 1'b0; d = 1'b0; end

    wire [15:0] value = hi ? AMP : -AMP;           // 2 の補数
    wire [4:0]  ncnt  = (cnt == 5'd17) ? 5'd0 : cnt + 5'd1;
    wire [4:0]  nslot = slot + 5'd1;
    wire [3:0]  bitno = ~(nslot[3:0] - 4'd1);      // スロット 1 で 15 番 (最上位)、16 で 0 番 (最下位)

    always @(posedge clk) begin
        bq <= (ncnt >= 5'd9);                      // BCLK: 9 クロック 0、9 クロック 1。FF から出す (下の注)
        if (cnt == 5'd17) begin                    // BCLK の立ち下がり。次のスロットへ
            cnt  <= 5'd0;
            slot <= nslot;
            lr   <= nslot[4];                      // スロット 0〜15 が左、16〜31 が右
            d    <= value[bitno];                  // 最上位ビットは LRCLK が変わった 1 BCLK 後
            if (nslot == 5'd0) begin               // フレームの頭。半周期を数える
                if (nfr == HALF - 6'd1) begin
                    nfr <= 6'd0;
                    hi  <= ~hi;
                end else
                    nfr <= nfr + 6'd1;
            end
        end else
            cnt <= cnt + 5'd1;
    end

    assign bclk  = bq;
    assign lrclk = lr;
    assign din   = d;
    assign pa_en = 1'b1;
endmodule
