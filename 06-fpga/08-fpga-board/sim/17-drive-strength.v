// 同じ 50 kHz の方形波を 2 本のピンに出す。2 本の違いは制約ファイルの DRIVE (駆動の強さ) だけ
module top_drive (
    input  clk,        // ボードの 27 MHz (20K は 4 番、9K は 52 番ピン)
    input  rst_n,      // 0 でリセット (20K は最上位でボタンを反転して渡す)
    output sq_4ma,     // DRIVE=4 のピン (20K は IO73、9K は IO38)
    output sq_24ma     // DRIVE=24 のピン (20K は IO31、9K は IO57)
);
    localparam [8:0] HALF = 9'd270;   // 270 クロックごとに反転 → 27 MHz ÷ 540 = 50 kHz

    reg [8:0] cnt;
    reg       q;

    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin cnt = 9'd0; q = 1'b0; end

    always @(posedge clk)
        if (!rst_n) begin
            cnt <= 9'd0;
            q   <= 1'b0;
        end else if (cnt == HALF - 9'd1) begin
            cnt <= 9'd0;
            q   <= ~q;
        end else begin
            cnt <= cnt + 9'd1;
        end

    assign sq_4ma  = q;
    assign sq_24ma = q;
endmodule
