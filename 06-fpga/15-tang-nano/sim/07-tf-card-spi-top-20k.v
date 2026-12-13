// Tang Nano 20K に載せる最上位。ボードの TF カードのブロック 0 を読んで PC へ送る
// 9K の top と違うのは、ボタンの向き (押すと 1) とピンの番号 (制約ファイル) だけ。sd_read は同じ
module top_20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  btn,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)。離すと読み直す
    input  tf_miso,    // 84 番ピン。カード → FPGA (DAT0)
    output tf_sclk,    // 83 番ピン (CLK)
    output tf_cs_n,    // 81 番ピン (DAT3)
    output tf_mosi,    // 82 番ピン。FPGA → カード (CMD)
    output txd,        // 69 番ピン。FPGA → PC (ボードの USB シリアル)
    output fin_n,      // 15 番ピン。ボードの LED (0 で点く)。読み終えたら点く
    output err_n       // 16 番ピン。ボードの LED (0 で点く)。カードが期待と違う答えをしたら点く
);
    // 電源を入れた直後の 15 クロックと、ボタンを押している間をリセットにする (12-4 と同じ形)
    reg [3:0] por;
    initial por = 4'd0;        // FPGA は書き込んだ直後にこの初期値から始まる (2-18)
    always @(posedge clk)
        if (por != 4'd15) por <= por + 4'd1;
    wire rst = (por != 4'd15) || btn;

    wire fin, err;
    sd_read u (
        .clk(clk), .rst(rst), .miso(tf_miso), .sck(tf_sclk), .mosi(tf_mosi),
        .cs_n(tf_cs_n), .txd(txd), .fin(fin), .err(err));

    assign fin_n = ~fin;
    assign err_n = ~err;
endmodule
