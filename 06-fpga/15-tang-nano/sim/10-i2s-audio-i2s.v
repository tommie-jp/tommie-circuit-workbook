// I2S の送信 (16 ビット × 2 チャンネル、1 フレーム 32 BCLK)。clk を DIV で割って BCLK を作る。
// LRCLK は BCLK の立ち下がりで変わり、0 が左・1 が右。各チャンネルの最上位ビットは、LRCLK が変わった 1 BCLK 後に出す。
// DIN は BCLK の立ち下がりで変え、受け手 (MAX98357A) は立ち上がりで読む
module i2s_tx #(
    parameter DIV = 18                 // 1 BCLK のクロック数 (27 MHz ÷ 18 = 1.5 MHz。32 BCLK で 46 875 Hz)
) (
    input             clk,
    input      [15:0] left,            // tick の次のスロットで取り込む
    input      [15:0] right,
    output reg        bclk,
    output reg        lrclk,
    output reg        din,
    output reg        tick             // フレームの頭 (スロット 0 に入るクロック) だけ 1。次の標本を用意させる
);
    localparam integer W = $clog2(DIV);
    reg [W-1:0] cnt;                   // BCLK の中のクロックを数える。前半が 0、後半が 1
    reg [4:0]   slot;                  // フレームの中の BCLK の番号 0〜31
    reg [31:0]  sh;
    initial begin cnt = {W{1'b0}}; slot = 5'd0; sh = 32'd0; bclk = 1'b0; lrclk = 1'b0; din = 1'b0; tick = 1'b0; end

    wire [W-1:0] ncnt  = (cnt == DIV[W-1:0] - 1'b1) ? {W{1'b0}} : cnt + 1'b1;
    wire [4:0]   nslot = slot + 5'd1;
    always @(posedge clk) begin
        bclk <= (ncnt >= DIV[W-1:0] / 2);           // FF から出す。比較の組み合わせ回路をピンに直に出すと、変わり目にひげが出る
        tick <= 1'b0;
        if (cnt == DIV[W-1:0] - 1'b1) begin          // BCLK の立ち下がり。次のスロットへ
            cnt   <= {W{1'b0}};
            slot  <= nslot;
            lrclk <= nslot[4];                       // スロット 0〜15 が左、16〜31 が右
            tick  <= (nslot == 5'd0);
            if (nslot == 5'd1) begin                 // 左の最上位ビットは LRCLK が 0 になった 1 BCLK 後
                din <= left[15];
                sh  <= {left[14:0], right, 1'b0};
            end else begin
                din <= sh[31];
                sh  <= {sh[30:0], 1'b0};
            end
        end else
            cnt <= cnt + 1'b1;
    end
endmodule
